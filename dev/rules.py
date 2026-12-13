#!/usr/bin/env python3
"""Induce a regularized, capability-safe runtime if-tree dispatch solver from dev/lab/fleet/.

Invoked automatically by ./build to produce .build/configs.sk.

Instead of emitting one static 371-slot table per observed host bitmask, this module
learns shallow, cost-sensitive decision trees over causal CPUID predicates (ISA tiers,
ERMS/FSRM/FSRS, L1D/L2/L3 cache sizes, and vendor) using:
  - LCB-regret loss from per-machine 1/SE^2 WLS (zero regret inside measurement noise),
  - hard ISA/ERMS capability safety at every leaf,
  - counterfactual ISA-downgrade recursion on unmeasured False branches,
  - structured complexity penalties (preferring ISA & cache-relative laws over vendor bits),
  - scaling min-machine / complexity regularization as more hosts are added to fleet/.

At startup, str_dispatch() runs the generated if-trees (~2 us, zero syscalls) to build
str_table on the fly; compile-time specialization only clones the small set of reachable
scalar entry bundles (str_bundles[]).

Usage:
    python3 dev/rules.py                     # print configs.sk to stdout
    python3 dev/rules.py .build/configs.sk   # write configs.sk
    python3 dev/rules.py --why               # print induced trees, in-sample & LOMO-CV regret
    python3 dev/rules.py --fleet DIR ...     # use an alternate fleet directory
"""
import argparse
import collections
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'dev'))
sys.path.insert(0, str(ROOT / 'dev/lab'))
import objective  # noqa: E402
from opt.lang import parse_file  # noqa: E402

UNITS = {
    'sse2': (),
    'sse42': ('SSE42',),
    'avx2': ('SSE42', 'AVX2'),
    'evex': ('SSE42', 'AVX2', 'AVX512'),
    'evex512': ('SSE42', 'AVX2', 'AVX512'),
}
FAMILIES = ('copy_no', 'copy_of', 'copy_ob', 'fill', 'cmp', 'chr')
FAMILY_TYPE = {
    'copy_no': 'copy_fn',
    'copy_of': 'copy_fn',
    'copy_ob': 'copy_fn',
    'fill': 'fill_fn',
    'cmp': 'cmp_fn',
    'chr': 'chr_fn',
}
ROWS = (4, 4, 4, 4, 4)
SETTINGS = {
    'scan_tables': ['0', '256', '512', '1024', '2048', '4096', str(objective.NEVER)],
    'fill_probe': ['2048', '4096', '8192', '16384'],
    'copy_probe': ['2048', '4096', '8192', '16384'],
}
SETTING_DEFAULTS = {'scan_tables': str(objective.NEVER), 'fill_probe': '4096', 'copy_probe': '4096'}

# Capability hierarchy: ISA bits strictly unlock kernel families.
ISA_BITS = ('SSE42', 'AVX2', 'AVX512', 'ERMS')
ISA_IMPLIES = {
    'SSE42': frozenset({'SSE42'}),
    'AVX2': frozenset({'SSE42', 'AVX2'}),
    'AVX512': frozenset({'SSE42', 'AVX2', 'AVX512'}),
    'ERMS': frozenset({'ERMS'}),
}
ISA_FORBIDS = {
    'SSE42': frozenset({'SSE42', 'AVX2', 'AVX512'}),
    'AVX2': frozenset({'AVX2', 'AVX512'}),
    'AVX512': frozenset({'AVX512'}),
    'ERMS': frozenset({'ERMS'}),
}
MICROARCH_BITS = ('ZMM', 'FSRM', 'FSRS', 'AMD')
FEAT_PENALTY = {
    'SSE42': 0.01, 'AVX2': 0.01, 'AVX512': 0.01, 'ERMS': 0.60,
    'ZMM': 0.80, 'FSRM': 0.90, 'FSRS': 0.90,
    'AMD': 1.50,
}

BASE_LAM_SCALAR = 0.008
BASE_LAM_PARAM = 0.012
BASE_LAM_CLASS = 0.075


class Sources:
    """Discover all declared slots, candidates, class kernels, and STR_* bits from the .sk package."""

    def __init__(self, root):
        self.root = Path(root)
        disp = (self.root / 'dispatch.sk').read_text()
        self.bits = {k: int(v, 0) for k, v in re.findall(r'STR_(\w+)\s*=\s*(\d+|0x[0-9a-fA-F]+)', disp)}
        common = (self.root / 'common.sk').read_text()
        tbody = re.search(r'struct str_table \{(.*?)\n\}', common, re.S).group(1)
        self.slots = []
        self.params = []
        for line in tbody.splitlines():
            m = re.match(r'\s*(\w+)\s*:\s*fn\((.*?)\)\s*->\s*([^,\n]+)', line)
            if m:
                self.slots.append(m.group(1))
                continue
            m = re.match(r'\s*(\w+)\s*:\s*usize\s*,?', line)
            if m:
                self.params.append(m.group(1))

        self.unit = {}
        self.candidates = {s: [] for s in self.slots}
        self.kernels = {f: [] for f in FAMILIES}
        longest = sorted(self.slots, key=len, reverse=True)
        seen_kernels = set()
        seen_cands = set()

        for unit in UNITS:
            u_ast = parse_file(self.root / (unit + '.sk'), defines={'STR_TEST': '1'}, isa=unit)
            for d in u_ast.definitions:
                if d.body is None or 'static' in d.storage or 'extern' in d.storage or d.attrs.get('spec'):
                    continue
                name = d.name
                if 'kernel' in d.attrs:
                    fam, lo, hi = d.attrs['kernel']
                    assert fam in FAMILIES, 'unknown kernel family %s for %s' % (fam, name)
                    if (fam, name) not in seen_kernels:
                        seen_kernels.add((fam, name))
                        self.kernels[fam].append((name, int(lo), int(hi)))
                        self.unit[name] = unit
                slot = next((s for s in longest if re.fullmatch(r'%s_(%s|rep)(_[a-z0-9]+)?' % (s, '|'.join(UNITS)), name)), None)
                if slot and not name.endswith('_jcc') and (slot, name) not in seen_cands:
                    seen_cands.add((slot, name))
                    self.candidates[slot].append(name)
                    self.unit[name] = unit

        self.base_needs = {}
        for name, unit in self.unit.items():
            needs = set(UNITS[unit])
            if '_rep' in name:
                needs.add('ERMS')
            self.base_needs[name] = frozenset(needs)

        # Every candidate & kernel also has a _jcc twin (synthesized by compiler & library.py)
        for fns in self.candidates.values():
            for name in list(fns):
                tw = name + '_jcc'
                fns.append(tw)
                self.unit[tw] = self.unit[name]
        for ks in self.kernels.values():
            for name, lo, hi in list(ks):
                tw = name + '_jcc'
                ks.append((tw, lo, hi))
                self.unit[tw] = self.unit[name]

        rank_u = list(UNITS)
        for slot, fns in self.candidates.items():
            assert fns, 'no candidate for slot %s' % slot
            fns.sort(key=lambda fn: (fn.endswith('_jcc'), -rank_u.index(self.unit[fn]), len(fn), fn))

    def family_structure(self, fam):
        """Split a kernel family into fixed single-bucket unrolls (lo==hi) and general range."""
        base_ks = [(name, lo, hi) for name, lo, hi in self.kernels[fam] if not name.endswith('_jcc')]
        fixed_ks = sorted({lo for _, lo, hi in base_ks if lo == hi})
        min_lo = min(lo for _, lo, _ in base_ks)
        gen_lo = max(fixed_ks) + 1 if fixed_ks else min_lo
        cand_ranges = {}
        for name, lo, hi in base_ks:
            cand_ranges[name] = (min(cand_ranges[name][0], lo), max(cand_ranges[name][1], hi)) if name in cand_ranges else (lo, hi)
        return fixed_ks, gen_lo, cand_ranges


class Node:
    """Decision tree node returning either a kernel/param string or branching on a predicate."""

    def __init__(self, pred=None, yes=None, no=None, choice=None, loss=0.0,
                 known_isa=frozenset(), forbidden_isa=frozenset(), known_bits=frozenset(), stats=''):
        self.pred = pred
        self.yes = yes
        self.no = no
        self.choice = choice
        self.loss = loss
        self.known_isa = known_isa
        self.forbidden_isa = forbidden_isa
        self.known_bits = known_bits
        self.stats = stats

    def predict(self, host, k=None):
        if self.choice is not None:
            return self.choice
        return self.yes.predict(host, k) if eval_pred(self.pred, host, k) else self.no.predict(host, k)

    def n_leaves(self):
        return 1 if self.choice is not None else self.yes.n_leaves() + self.no.n_leaves()

    def dump_why(self, indent=''):
        if self.choice is not None:
            return '%sreturn %s  # %s' % (indent, self.choice, self.stats)
        return '\n'.join([
            '%sif %s:' % (indent, fmt_pred_why(self.pred)),
            self.yes.dump_why(indent + '  '),
            '%selse:' % indent,
            self.no.dump_why(indent + '  '),
        ])

    def emit_sk(self, indent, jcc_mode=False, fmt_val=None):
        """Emit clean .sk statements for this decision tree."""
        if self.choice is not None:
            val = fmt_val(self.choice) if fmt_val else self.choice
            if jcc_mode:
                # JCC erratum only affects Intel AVX2+ CPUs without fast ZMM and without AMD.
                can_jcc = (
                    'AMD' not in self.known_bits
                    and 'ZMM' not in self.known_bits
                    and 'AVX2' not in self.forbidden_isa
                    and 'SSE42' not in self.forbidden_isa
                )
                if can_jcc:
                    return '\n'.join([
                        '%sif f.bits & u32(STR_JCC) {' % indent,
                        '%s    return %s_jcc' % (indent, val),
                        '%s}' % indent,
                        '',
                        '%sreturn %s' % (indent, val),
                    ])
            return '%sreturn %s' % (indent, val)
        return '\n'.join([
            '%sif %s {' % (indent, fmt_pred_sk(self.pred)),
            self.yes.emit_sk(indent + '    ', jcc_mode=jcc_mode, fmt_val=fmt_val),
            '%s} else {' % indent,
            self.no.emit_sk(indent + '    ', jcc_mode=jcc_mode, fmt_val=fmt_val),
            '%s}' % indent,
        ])


def eval_pred(pred, host, k=None):
    kind = pred[0]
    if kind == 'bit':
        return pred[1] in host['bits']
    if kind == 'k_ge':
        return k >= pred[1]
    if kind == 'cache_ge':
        return k >= host[pred[1]] + pred[2]
    raise ValueError(pred)


def fmt_pred_why(pred):
    kind = pred[0]
    if kind == 'bit':
        return pred[1]
    if kind == 'k_ge':
        return 'k >= %d (%dB)' % (pred[1], 1 << pred[1])
    if kind == 'cache_ge':
        return 'k >= %s' % pred[1] if pred[2] == 0 else 'k >= %s%+d' % (pred[1], pred[2])
    return str(pred)


def fmt_pred_sk(pred):
    kind = pred[0]
    if kind == 'bit':
        return 'f.bits & u32(STR_%s)' % pred[1]
    if kind == 'k_ge':
        return 'k >= %du32' % pred[1]
    if kind == 'cache_ge':
        field, off = pred[1], pred[2]
        if off == 0:
            return 'k >= f.%s' % field
        if off > 0:
            return 'k >= f.%s + %du32' % (field, off)
        return 'k + %du32 >= f.%s' % (-off, field)
    raise ValueError(pred)


def pred_penalty(pred, lam):
    if pred[0] == 'bit':
        return lam * FEAT_PENALTY.get(pred[1], 1.0)
    if pred[0] == 'cache_ge':
        return lam * 0.85
    return lam


def prior_key(cand, known_bits, is_param=False, param_name=None):
    if is_param:
        default = SETTING_DEFAULTS.get(param_name, '4096')
        return (cand != default, 0 if cand == str(objective.NEVER) else 1, int(cand))
    return objective.rank(cand, known_bits, [])


def leaf_best(samples, legal_cands, known_bits, is_param=False, param_name=None):
    """Select best legal candidate minimizing LCB-regret (ties broken by raw regret, then prior)."""
    if not legal_cands:
        return None, 1e9
    best = None
    best_loss = 1e9
    for c in legal_cands:
        loss, raw, ok = 0.0, 0.0, True
        for m, k, w, tbl in samples:
            if c in tbl:
                loss += w * tbl[c][2]
                raw += w * tbl[c][0]
            else:
                ok = False
                break
        if not ok:
            continue
        key = (round(loss, 6), round(raw, 6), prior_key(c, known_bits, is_param=is_param, param_name=param_name))
        if best is None or key < best[0]:
            best = (key, c)
            best_loss = loss
    if best is not None:
        return best[1], best_loss
    # No candidate covered all samples (e.g. unmeasured ISA tier) -> pick safe domain prior
    c = min(legal_cands, key=lambda x: prior_key(x, known_bits, is_param=is_param, param_name=param_name))
    return c, (0.0 if not samples else 1e9)


def legal_cands_for(all_cands, cand_needs, known_isa, forbidden_isa):
    return [
        c for c in all_cands
        if cand_needs.get(c, frozenset()) <= known_isa and not (cand_needs.get(c, frozenset()) & forbidden_isa)
    ]


def prior_capability_tree(all_cands, cand_needs, known_isa=frozenset(), forbidden_isa=frozenset(), known_bits=frozenset()):
    """Fallback ISA ladder when a fixed single-bucket slot has 0 fleet measurements."""
    # Try highest available ISA bit first (AVX512 -> AVX2 -> SSE42)
    for bit in ('AVX512', 'AVX2', 'SSE42'):
        if bit in known_isa or bit in forbidden_isa:
            continue
        if any(bit in cand_needs.get(c, ()) for c in all_cands):
            yn = prior_capability_tree(all_cands, cand_needs, known_isa | ISA_IMPLIES[bit], forbidden_isa, known_bits | {bit})
            nn = prior_capability_tree(all_cands, cand_needs, known_isa, forbidden_isa | ISA_FORBIDS[bit], known_bits)
            if yn.choice is not None and nn.choice is not None and yn.choice == nn.choice:
                return yn
            return Node(pred=('bit', bit), yes=yn, no=nn, known_isa=known_isa, forbidden_isa=forbidden_isa, known_bits=known_bits)
    legal = legal_cands_for(all_cands, cand_needs, known_isa, forbidden_isa) or all_cands
    c = min(legal, key=lambda x: prior_key(x, known_bits | known_isa))
    return Node(choice=c, loss=0.0, known_isa=known_isa, forbidden_isa=forbidden_isa, known_bits=known_bits, stats='prior')


def fit_scalar_optimal(samples, hosts, all_cands, cand_needs, lam, max_depth=4,
                       is_param=False, param_name=None, min_vendor_machines=1):
    """Exact memoized globally-optimal regularized tree for a scalar slot, parameter, or fixed k."""
    if not samples and not is_param:
        return prior_capability_tree(all_cands, cand_needs)
    memo = {}

    def solve(sub_idx, depth, known_isa, forbidden_isa, known_bits, used):
        key = (sub_idx, depth, known_isa, forbidden_isa, known_bits)
        if key in memo:
            return memo[key]
        sub = [samples[i] for i in sub_idx]
        legal = legal_cands_for(all_cands, cand_needs, known_isa, forbidden_isa)
        choice, base_loss = leaf_best(sub, legal, known_bits | known_isa, is_param=is_param, param_name=param_name)
        if choice is None:
            fb = legal or all_cands
            choice = min(fb, key=lambda x: prior_key(x, known_bits | known_isa, is_param=is_param, param_name=param_name))
        # Tiny raw-regret tie-breaker (1% weight) so pure ISA upgrades win when LCB is tied on both sides
        raw_tie = 0.15 * sum(w * tbl[choice][0] for _, _, w, tbl in sub if choice in tbl)
        best_node = Node(
            choice=choice, loss=base_loss + raw_tie, known_isa=known_isa, forbidden_isa=forbidden_isa,
            known_bits=known_bits, stats='loss=%.4f n=%d' % (base_loss, len(sub)),
        )
        if depth >= max_depth or not sub:
            memo[key] = best_node
            return best_node

        preds = []
        for bit in ISA_BITS:
            if bit in known_isa or bit in forbidden_isa or ('bit', bit) in used:
                continue
            if any(bit in cand_needs.get(c, ()) for c in all_cands) or (is_param and any(bit in hosts[s[0]]['bits'] for s in sub) and any(bit not in hosts[s[0]]['bits'] for s in sub)):
                preds.append((('bit', bit), not is_param))
        for bit in MICROARCH_BITS:
            p = ('bit', bit)
            if p in used:
                continue
            ym = {samples[i][0] for i in sub_idx if bit in hosts[samples[i][0]]['bits']}
            nm = {samples[i][0] for i in sub_idx if bit not in hosts[samples[i][0]]['bits']}
            if ym and nm:
                if bit == 'AMD' and (len(ym) < min_vendor_machines or len(nm) < min_vendor_machines):
                    continue
                preds.append((p, False))

        for pred, is_cap in preds:
            y_idx = tuple(i for i in sub_idx if eval_pred(pred, hosts[samples[i][0]]))
            n_idx = tuple(i for i in sub_idx if not eval_pred(pred, hosts[samples[i][0]]))
            if not is_cap and (not y_idx or not n_idx):
                continue
            if is_cap and not y_idx:
                continue

            bit = pred[1]
            y_isa = known_isa | (ISA_IMPLIES[bit] if bit in ISA_IMPLIES else frozenset())
            n_forb = forbidden_isa | (ISA_FORBIDS[bit] if bit in ISA_FORBIDS else frozenset())
            y_bits = known_bits | {bit}

            yes_node = solve(y_idx, depth + 1, y_isa, forbidden_isa, y_bits, used | {pred})
            if n_idx:
                no_node = solve(n_idx, depth + 1, known_isa, n_forb, known_bits, used | {pred})
                tot = yes_node.loss + no_node.loss + pred_penalty(pred, lam)
            else:
                # Counterfactual ISA downgrade on unmeasured False branch
                no_node = solve(y_idx, depth + 1, known_isa, n_forb, known_bits, used | {pred})
                tot = yes_node.loss + pred_penalty(pred, lam)

            if yes_node.choice is not None and no_node.choice is not None and yes_node.choice == no_node.choice:
                continue
            if tot < best_node.loss - 1e-6:
                best_node = Node(
                    pred=pred, yes=yes_node, no=no_node, loss=tot,
                    known_isa=known_isa, forbidden_isa=forbidden_isa, known_bits=known_bits,
                )

        memo[key] = best_node
        return best_node

    return solve(tuple(range(len(samples))), 0, frozenset(), frozenset(), frozenset(), frozenset())


def fit_class_tree(samples, hosts, all_cands, cand_needs, lam, max_depth=5,
                   min_k_support=2, min_vendor_machines=1):
    """Regularized 2-ply lookahead tree for a size-class family pick_<fam>(f, k)."""

    def candidate_preds(sub, known_isa, forbidden_isa, used):
        preds = []
        ks_present = sorted({k for _, k, _, _ in sub})
        for bit in ISA_BITS:
            if bit in known_isa or bit in forbidden_isa or ('bit', bit) in used:
                continue
            if any(bit in cand_needs.get(c, ()) for c in all_cands):
                preds.append((('bit', bit), True))
        for bit in MICROARCH_BITS:
            p = ('bit', bit)
            if p in used:
                continue
            ym = {m for m, _, _, _ in sub if bit in hosts[m]['bits']}
            nm = {m for m, _, _, _ in sub if bit not in hosts[m]['bits']}
            if ym and nm:
                if bit == 'AMD' and (len(ym) < min_vendor_machines or len(nm) < min_vendor_machines):
                    continue
                preds.append((p, False))
        for t in ks_present[1:]:
            p = ('k_ge', t)
            if p not in used:
                preds.append((p, False))
        for ckey in ('l1_log2', 'l2_log2', 'l3_log2'):
            for off in range(-4, 3):
                p = ('cache_ge', ckey, off)
                if p not in used:
                    preds.append((p, False))
        return preds

    def eval_leaf(sub, isa_set, forb_set, bits_set):
        if not sub:
            return None, 0.0
        leg = legal_cands_for(all_cands, cand_needs, isa_set, forb_set)
        return leaf_best(sub, leg, bits_set | isa_set)

    def quick_score(sub, known_isa, forbidden_isa, known_bits, used, lookahead=1):
        _, base = eval_leaf(sub, known_isa, forbidden_isa, known_bits)
        if lookahead <= 0 or not sub:
            return base
        best = base
        for pred, is_cap in candidate_preds(sub, known_isa, forbidden_isa, used):
            yes_s = [s for s in sub if eval_pred(pred, hosts[s[0]], s[1])]
            no_s = [s for s in sub if not eval_pred(pred, hosts[s[0]], s[1])]
            if not is_cap:
                if not yes_s or not no_s:
                    continue
                if pred[0] in ('k_ge', 'cache_ge') and (len(yes_s) < min_k_support or len(no_s) < min_k_support):
                    continue
            elif not yes_s:
                continue
            bit = pred[1] if pred[0] == 'bit' else None
            y_isa = known_isa | (ISA_IMPLIES[bit] if bit in ISA_IMPLIES else frozenset())
            n_forb = forbidden_isa | (ISA_FORBIDS[bit] if bit in ISA_FORBIDS else frozenset())
            y_bits = known_bits | ({bit} if bit else frozenset())
            _, yl = eval_leaf(yes_s, y_isa, forbidden_isa, y_bits)
            _, nl = eval_leaf(no_s, known_isa, n_forb, known_bits) if no_s else (None, 0.0)
            sc = yl + nl + pred_penalty(pred, lam)
            if sc < best:
                best = sc
        return best

    memo = {}

    def build(sub_idx, depth, known_isa, forbidden_isa, known_bits, used):
        mkey = (sub_idx, depth, known_isa, forbidden_isa)
        if mkey in memo:
            return memo[mkey]
        sub = [samples[i] for i in sub_idx]
        leg = legal_cands_for(all_cands, cand_needs, known_isa, forbidden_isa)
        choice, base_loss = leaf_best(sub, leg, known_bits | known_isa)
        if choice is None:
            fb = leg or all_cands
            choice = min(fb, key=lambda x: prior_key(x, known_bits | known_isa))
            base_loss = 1e9
        leaf = Node(
            choice=choice, loss=base_loss, known_isa=known_isa, forbidden_isa=forbidden_isa,
            known_bits=known_bits, stats='loss=%.3f n=%d' % (base_loss, len(sub)),
        )
        if depth >= max_depth or not sub:
            memo[mkey] = leaf
            return leaf

        ranked = []
        for pred, is_cap in candidate_preds(sub, known_isa, forbidden_isa, used):
            y_idx = tuple(i for i in sub_idx if eval_pred(pred, hosts[samples[i][0]], samples[i][1]))
            n_idx = tuple(i for i in sub_idx if not eval_pred(pred, hosts[samples[i][0]], samples[i][1]))
            yes_s = [samples[i] for i in y_idx]
            no_s = [samples[i] for i in n_idx]
            if not is_cap:
                if not yes_s or not no_s:
                    continue
                if pred[0] in ('k_ge', 'cache_ge') and (len(yes_s) < min_k_support or len(no_s) < min_k_support):
                    continue
            elif not yes_s:
                continue

            bit = pred[1] if pred[0] == 'bit' else None
            y_isa = known_isa | (ISA_IMPLIES[bit] if bit in ISA_IMPLIES else frozenset())
            n_forb = forbidden_isa | (ISA_FORBIDS[bit] if bit in ISA_FORBIDS else frozenset())
            y_bits = known_bits | ({bit} if bit else frozenset())

            la = 1 if (depth <= 2 and depth + 1 < max_depth) else 0
            yl = quick_score(yes_s, y_isa, forbidden_isa, y_bits, used | {pred}, lookahead=la)
            nl = quick_score(no_s, known_isa, n_forb, known_bits, used | {pred}, lookahead=la) if no_s else 0.0
            sc = yl + nl + pred_penalty(pred, lam)
            if sc < base_loss - 1e-6:
                ranked.append((sc, pred, y_idx, n_idx, y_isa, n_forb, y_bits))

        if not ranked:
            memo[mkey] = leaf
            return leaf

        ranked.sort(key=lambda x: x[0])
        beam = 2 if depth <= 1 else 1
        best_node = leaf
        for _, pred, y_idx, n_idx, y_isa, n_forb, y_bits in ranked[:beam]:
            yes_node = build(y_idx, depth + 1, y_isa, forbidden_isa, y_bits, used | {pred})
            if n_idx:
                no_node = build(n_idx, depth + 1, known_isa, n_forb, known_bits, used | {pred})
                tot = yes_node.loss + no_node.loss + pred_penalty(pred, lam)
            else:
                no_node = build(y_idx, depth + 1, known_isa, n_forb, known_bits, used | {pred})
                tot = yes_node.loss + pred_penalty(pred, lam)

            if yes_node.choice is not None and no_node.choice is not None and yes_node.choice == no_node.choice:
                continue
            if tot < best_node.loss - 1e-6:
                best_node = Node(
                    pred=pred, yes=yes_node, no=no_node, loss=tot,
                    known_isa=known_isa, forbidden_isa=forbidden_isa, known_bits=known_bits,
                )

        memo[mkey] = best_node
        return best_node

    return build(tuple(range(len(samples))), 0, frozenset(), frozenset(), frozenset(), frozenset())


def fit_model(src, hosts, wls, train_machines):
    """Induce all scalar, parameter, fixed-unroll, and size-class if-trees on train_machines."""
    n_m = max(1, len(train_machines))
    # Gentle MDL scaling as fleet grows; require >= 2 machines per side on vendor splits once fleet >= 5.
    scale = math.sqrt(n_m / 3.0) if n_m > 3 else 1.0
    min_vendor = 2 if n_m >= 5 else 1

    scalar_trees = {}
    for slot in src.slots:
        cands = sorted({objective.strip_jcc(c) for c in src.candidates[slot]})
        samples = [(m, None, 1.0, wls[m][slot]) for m in train_machines if slot in wls[m]]
        scalar_trees[slot] = fit_scalar_optimal(
            samples, hosts, cands, src.base_needs,
            lam=BASE_LAM_SCALAR * scale, max_depth=4, min_vendor_machines=min_vendor,
        )

    param_trees = {}
    for p in src.params:
        cands = list(SETTINGS[p])
        samples = [(m, None, 1.0, wls[m][p]) for m in train_machines if p in wls[m]]
        param_trees[p] = fit_scalar_optimal(
            samples, hosts, cands, {},
            lam=BASE_LAM_PARAM * scale, max_depth=3, is_param=True, param_name=p,
            min_vendor_machines=min_vendor,
        )

    fixed_trees = {}
    class_trees = {}
    family_meta = {}
    for fam in FAMILIES:
        fixed_ks, gen_lo, cand_ranges = src.family_structure(fam)
        family_meta[fam] = (fixed_ks, gen_lo, cand_ranges)
        for kf in fixed_ks:
            kcands = sorted(c for c, (lo, hi) in cand_ranges.items() if lo <= kf <= hi)
            samples = [(m, kf, 1.0, wls[m]['%s.%d' % (fam, kf)]) for m in train_machines if '%s.%d' % (fam, kf) in wls[m]]
            fixed_trees[(fam, kf)] = fit_scalar_optimal(
                samples, hosts, kcands, src.base_needs,
                lam=BASE_LAM_SCALAR * scale, max_depth=4, min_vendor_machines=min_vendor,
            )
        # General range k >= gen_lo (every candidate covers [gen_lo, 63])
        gcands = sorted(c for c, (lo, hi) in cand_ranges.items() if lo <= gen_lo and hi >= 63)
        samples = [
            (m, k, 1.0, wls[m]['%s.%d' % (fam, k)])
            for m in train_machines for k in range(gen_lo, 26)
            if '%s.%d' % (fam, k) in wls[m]
        ]
        class_trees[fam] = fit_class_tree(
            samples, hosts, gcands, src.base_needs,
            lam=BASE_LAM_CLASS * scale, max_depth=5, min_k_support=2, min_vendor_machines=min_vendor,
        )

    return {
        'scalar': scalar_trees,
        'param': param_trees,
        'fixed': fixed_trees,
        'class': class_trees,
        'family_meta': family_meta,
    }


def valid_cpu_bitsets():
    """All physically valid x86-64 CPUID feature combinations for bundle enumeration."""
    tiers = [
        frozenset(),
        frozenset({'SSE42'}),
        frozenset({'SSE42', 'AVX2'}),
        frozenset({'SSE42', 'AVX2', 'AVX512'}),
        frozenset({'SSE42', 'AVX2', 'AVX512', 'ZMM'}),
    ]
    out = []
    for tier in tiers:
        # On x86-64, AVX512 without ZMM only exists on Intel Skylake/Cascade Lake (never AMD).
        amd_opts = (False,) if ('AVX512' in tier and 'ZMM' not in tier) else (False, True)
        for amd in amd_opts:
            jcc_opts = (False, True) if (not amd and 'AVX2' in tier and 'ZMM' not in tier) else (False,)
            for jcc in jcc_opts:
                for erms in (False, True):
                    fsrm_opts = (False, True) if erms else (False,)
                    for fsrm in fsrm_opts:
                        fsrs_opts = (False, True) if erms else (False,)
                        for fsrs in fsrs_opts:
                            b = set(tier)
                            if amd:
                                b.add('AMD')
                            if jcc:
                                b.add('JCC')
                            if erms:
                                b.add('ERMS')
                            if fsrm:
                                b.add('FSRM')
                            if fsrs:
                                b.add('FSRS')
                            out.append(frozenset(b))
    return out


def bundle_name_of(bits, amd_align):
    """Canonical architectural bundle name (compact, stable, human-readable)."""
    if 'AVX512' in bits:
        base = 'evex512' if 'ZMM' in bits else 'evex'
    elif 'AVX2' in bits:
        base = 'avx2'
    elif 'SSE42' in bits:
        base = 'sse42'
    else:
        base = 'base'
    if 'JCC' in bits:
        return base + '_jcc'
    if amd_align:
        return base + '_amd'
    return base


def extract_bundles(src, model):
    """Enumerate all reachable scalar entry bundles and build an exact minimal selector tree."""
    bundles = []
    by_key = {}
    bit_to_bundle = {}
    # Order bitsets from lowest tier to highest so base is ALWAYS index 0 and names are canonical!
    all_bitsets = sorted(
        valid_cpu_bitsets(),
        key=lambda b: (
            'AVX512' in b, 'ZMM' in b, 'AVX2' in b, 'SSE42' in b,
            'JCC' in b, 'AMD' in b, 'ERMS' in b, 'FSRM' in b, 'FSRS' in b,
        ),
    )
    for bits in all_bitsets:
        host = {'bits': bits, 'l1_log2': 15, 'l2_log2': 18, 'l3_log2': 24}
        jcc = 'JCC' in bits
        fns = tuple(
            model['scalar'][s].predict(host) + ('_jcc' if jcc else '')
            for s in src.slots
        )
        params = tuple(model['param'][p].predict(host) for p in src.params)
        amd_align = ('AMD' in bits and 'AVX2' in bits)
        key = (fns, params, amd_align, jcc)
        if key not in by_key:
            bname = bundle_name_of(bits, amd_align)
            # Ensure uniqueness if a feature like ERMS/FSRM ever splits a scalar slot
            if any(b['name'] == bname for b in bundles):
                suffix = '_'.join(sorted(x.lower() for x in bits - {'SSE42', 'AVX2', 'AVX512', 'ZMM', 'AMD', 'JCC'})) or str(len(bundles))
                bname = bname + '_' + suffix
            needs = set()
            for fn in fns:
                needs |= set(UNITS[src.unit[fn]])
            idx = len(bundles)
            by_key[key] = idx
            bundles.append({
                'name': bname,
                'needs': sorted(needs, key=src.bits.get),
                'table': dict(zip(src.slots, fns)),
                'params': dict(zip(src.params, params)),
                'jcc': jcc,
                'amd': amd_align,
            })
        bit_to_bundle[bits] = by_key[key]

    # Exact minimal decision tree for str_pick_bundle(f) -> u32
    # Fixed capability-safe split order guarantees safety even for arbitrary synthetic bitmasks.
    split_order = ('AVX512', 'ZMM', 'AVX2', 'SSE42', 'AMD', 'JCC', 'ERMS', 'FSRM', 'FSRS')

    def build_picker(bsets, used=frozenset()):
        targets = {bit_to_bundle[b] for b in bsets}
        if len(targets) == 1:
            return Node(choice=str(next(iter(targets))))
        # Pick the first capability-safe predicate in split_order that actually separates targets
        best = None
        for feat in split_order:
            if feat in used:
                continue
            ys = [b for b in bsets if feat in b]
            ns = [b for b in bsets if feat not in b]
            if not ys or not ns:
                continue
            # Always guard higher ISA by lower ISA (e.g. don't test ZMM before AVX512)
            if feat == 'ZMM' and 'AVX512' not in used:
                continue
            if feat == 'JCC' and 'AVX2' not in used and 'AVX512' not in used:
                continue
            yt = {bit_to_bundle[b] for b in ys}
            nt = {bit_to_bundle[b] for b in ns}
            if yt == targets and nt == targets:
                continue
            yn = build_picker(ys, used | {feat})
            nn = build_picker(ns, used | {feat})
            node = Node(pred=('bit', feat), yes=yn, no=nn)
            if best is None or node.n_leaves() < best.n_leaves():
                best = node
            if node.n_leaves() == len(targets):
                break
        if best is None:
            # Fallback pick most common safe bundle
            c = min(targets)
            return Node(choice=str(c))
        return best

    picker = build_picker(all_bitsets)
    return bundles, picker


def predict_host(src, model, host):
    """Predict full 371-slot table + params for any host facts dict."""
    jcc = 'JCC' in host['bits']
    suf = '_jcc' if jcc else ''
    out = {}
    for s in src.slots:
        out[s] = model['scalar'][s].predict(host) + suf
    for p in src.params:
        v = model['param'][p].predict(host)
        out[p] = 'SIZE_MAX' if str(v) == str(objective.NEVER) else str(v)
    for fam in FAMILIES:
        fixed_ks, gen_lo, _ = model['family_meta'][fam]
        for kf in fixed_ks:
            out['%s.%d' % (fam, kf)] = model['fixed'][(fam, kf)].predict(host) + suf
        for k in range(gen_lo, 64):
            out['%s.%d' % (fam, k)] = model['class'][fam].predict(host, k) + suf
    return out


def decide(root=ROOT, fleet_dir=None):
    root = Path(root).resolve()
    src = Sources(root)
    fdir = Path(fleet_dir) if fleet_dir else (root / 'dev/lab/fleet')
    runs = objective.load_fleet(fdir)
    hosts, wls = objective.machine_wls(runs, src.bits)
    train_machines = sorted(hosts.keys())
    model = fit_model(src, hosts, wls, train_machines)
    bundles, picker = extract_bundles(src, model)
    return src, hosts, wls, model, bundles, picker


def make(root=ROOT, fleet_dir=None):
    src, hosts, wls, model, bundles, picker = decide(root, fleet_dir)
    mask = lambda needs: ' | '.join('STR_' + f for f in needs) if needs else '0'

    def fmt_param(v):
        return 'SIZE_MAX' if str(v) in (str(objective.NEVER), 'SIZE_MAX', 'never') else str(int(v))

    def fmt_bundle_fields(bundle, indent):
        fns = ['.%s = %s,' % (slot, bundle['table'][slot]) for slot in src.slots]
        out, at = [], 0
        for n in ROWS:
            out.append(indent + ' '.join(fns[at:at + n]))
            at += n
        for s in src.params:
            out.append(indent + '.%s = %s,' % (s, fmt_param(bundle['params'][s])))
        return '\n'.join(out)

    # Initial safe SSE2 str_table (used before @ctor runs)
    base_host = {'bits': frozenset(), 'l1_log2': 15, 'l2_log2': 18, 'l3_log2': 24}
    base_pred = predict_host(src, model, base_host)

    def fmt_initial_table(indent):
        fns = ['.%s = %s,' % (slot, base_pred[slot]) for slot in src.slots]
        out, at = [], 0
        for n in ROWS:
            out.append(indent + ' '.join(fns[at:at + n]))
            at += n
        for fam in FAMILIES:
            row = [base_pred.get('%s.%d' % (fam, k), 'null') for k in range(64)]
            out.append(indent + '.%s = {' % fam)
            out += [indent + '    ' + ', '.join(row[i:i + 8]) + ',' for i in range(0, 64, 8)]
            out.append(indent + '},')
        for s in src.params:
            out.append(indent + '.%s = %s,' % (s, fmt_param(base_pred[s])))
        return '\n'.join(out)

    text = [
        'pub var str_table: str_table = {',
        fmt_initial_table('    '),
        '}',
        '',
        '@internal',
        'const str_bundles: []str_bundle = {',
    ]
    for b in bundles:
        text += [
            '    {"%s", %s,' % (b['name'], mask(b['needs'])),
            fmt_bundle_fields(b, '        '),
            '    },',
        ]
    text += ['}', '']

    # Emit exact bundle picker if-tree
    text += [
        '@internal',
        'fn str_pick_bundle(f: *const str_facts) -> u32 {',
        picker.emit_sk('    ', fmt_val=lambda v: '%su32' % v),
        '}',
        '',
    ]

    # Emit fixed single-bucket unroll pickers + general size-class regime if-trees
    for fam in FAMILIES:
        fty = FAMILY_TYPE[fam]
        fixed_ks, gen_lo, _ = model['family_meta'][fam]
        for kf in fixed_ks:
            text += [
                'fn pick_%s_%d(f: *const str_facts) -> %s {' % (fam, kf, fty),
                model['fixed'][(fam, kf)].emit_sk('    ', jcc_mode=True),
                '}',
                '',
            ]
        text += [
            'fn pick_%s(f: *const str_facts, k: u32) -> %s {' % (fam, fty),
            model['class'][fam].emit_sk('    ', jcc_mode=True),
            '}',
            '',
        ]

    # Emit str_build_table(t, f, b): populates scalar slots from bundle + size classes on the fly!
    text += [
        '@internal',
        'fn str_build_table(t: *str_table, f: *const str_facts, b: *const str_bundle) {',
    ]
    for slot in src.slots:
        text.append('    t.%s = b.%s' % (slot, slot))
    for s in src.params:
        text.append('    t.%s = b.%s' % (s, s))
    for fam in FAMILIES:
        fixed_ks, _, _ = model['family_meta'][fam]
        for kf in fixed_ks:
            text.append('    t.%s[%d] = pick_%s_%d(f)' % (fam, kf, fam, kf))
    # Group families with the same gen_lo into compact loops
    by_lo = collections.defaultdict(list)
    for fam in FAMILIES:
        _, gen_lo, _ = model['family_meta'][fam]
        by_lo[gen_lo].append(fam)
    for gen_lo in sorted(by_lo):
        text.append('')
        text.append('    for var k: u32 = %du32; k < 64u32; k += 1 {' % gen_lo)
        for fam in by_lo[gen_lo]:
            text.append('        t.%s[k] = pick_%s(f, k)' % (fam, fam))
        text.append('    }')
    text += ['}', '']

    # Test-only candidate & kernel discovery tables for dev/lab/bench.c
    text += [
        'when STR_TEST {',
        '    pub const str_candidates: []str_config = {',
    ]
    for unit, facts in UNITS.items():
        mine = {slot: [fn for fn in fns if src.unit[fn] == unit] for slot, fns in src.candidates.items()}
        for r in range(max(len(fns) for fns in mine.values())):
            row = ['.%s = %s,' % (slot, fns[r]) for slot, fns in mine.items() if len(fns) > r]
            lines = [' '.join(row[i:i + 4]) for i in range(0, len(row), 4)]
            text += ['        {"%s", %s, {' % (unit, mask(facts))] + ['            ' + line for line in lines] + ['        }},']
    text += [
        '    }',
        '',
        '    pub const str_ncandidates: u32 = u32(len(str_candidates))',
        '',
        '    pub const str_kernels: []str_kernel = {',
    ]
    for i, fam in enumerate(FAMILIES):
        for name, lo, hi in src.kernels[fam]:
            fns = ', '.join(name if f == ('copy' if fam.startswith('copy') else fam) else 'null' for f in ('copy', 'fill', 'cmp', 'chr'))
            text.append('        {"%s", %s, %d, %d, %d, %s},' % (name, mask(UNITS[src.unit[name]]), lo, hi, i, fns))
    text += [
        '    }',
        '',
        '    pub const str_nkernels: u32 = u32(len(str_kernels))',
        '}',
    ]
    return '\n'.join(text + [''])


def _eval_model_on_host(src, model, host, host_wls):
    s_reg = []
    for s in src.slots:
        if s in host_wls:
            p = model['scalar'][s].predict(host)
            s_reg.append((s, p, host_wls[s][p][0] if p in host_wls[s] else 0.5))
    c_reg = collections.defaultdict(list)
    for fam in FAMILIES:
        fixed_ks, gen_lo, _ = model['family_meta'][fam]
        for kf in fixed_ks:
            slot = '%s.%d' % (fam, kf)
            if slot in host_wls:
                p = model['fixed'][(fam, kf)].predict(host)
                c_reg[fam].append((kf, p, host_wls[slot][p][0] if p in host_wls[slot] else 0.5))
        for k in range(gen_lo, 26):
            slot = '%s.%d' % (fam, k)
            if slot in host_wls:
                p = model['class'][fam].predict(host, k)
                c_reg[fam].append((k, p, host_wls[slot][p][0] if p in host_wls[slot] else 0.5))
    return s_reg, c_reg


def why(root=ROOT, fleet_dir=None):
    src, hosts, wls, model, bundles, picker = decide(root, fleet_dir)
    lines = []
    say = lines.append
    say('machines (%d): %s' % (
        len(hosts),
        '; '.join('%s (L1=%dK L2=%dK L3=%dK bits=%s)' % (
            m, h['l1d_kb'], h['l2_kb'], h['l3_kb'], ','.join(sorted(h['bits']))
        ) for m, h in hosts.items()),
    ))
    say('reachable entry bundles (%d): %s' % (len(bundles), ', '.join(b['name'] for b in bundles)))
    say('')
    say('=== BUNDLE PICKER ===')
    say(picker.dump_why('  '))
    say('')
    say('=== SIZE-CLASS TREES ===')
    for fam in FAMILIES:
        fixed_ks, gen_lo, _ = model['family_meta'][fam]
        say('--- %s (gen k >= %d, leaves=%d) ---' % (fam, gen_lo, model['class'][fam].n_leaves()))
        for kf in fixed_ks:
            say('  [k == %d] %s' % (kf, model['fixed'][(fam, kf)].dump_why('  ').replace('\n', ' | ')))
        say(model['class'][fam].dump_why('  '))
    say('')
    say('=== SCALAR & PARAM TREES ===')
    for s in src.slots:
        say('  %-15s (%d leaves): %s' % (s, model['scalar'][s].n_leaves(), model['scalar'][s].dump_why('').replace('\n', ' ; ')))
    for p in src.params:
        say('  %-15s (%d leaves): %s' % (p, model['param'][p].n_leaves(), model['param'][p].dump_why('').replace('\n', ' ; ')))
    say('')
    say('=== IN-SAMPLE REGRET (vs per-machine WLS oracle) ===')
    for m, h in hosts.items():
        sr, cr = _eval_model_on_host(src, model, h, wls[m])
        sm = 100.0 * sum(r for _, _, r in sr) / max(1, len(sr))
        fs = '  '.join('%s=%.2f%%' % (f, 100.0 * sum(r for _, _, r in cr[f]) / max(1, len(cr[f]))) for f in FAMILIES)
        say('  %-30s: scalar=%.2f%% | %s' % (m, sm, fs))
    if len(hosts) >= 2:
        say('')
        say('=== LEAVE-ONE-MACHINE-OUT (LOMO-CV) GENERALIZATION ===')
        all_m = sorted(hosts.keys())
        for test_m in all_m:
            train_m = [m for m in all_m if m != test_m]
            lm = fit_model(src, hosts, wls, train_m)
            sr, cr = _eval_model_on_host(src, lm, hosts[test_m], wls[test_m])
            sm = 100.0 * sum(r for _, _, r in sr) / max(1, len(sr))
            cm = 100.0 * sum(r for f in FAMILIES for _, _, r in cr[f]) / max(1, sum(len(cr[f]) for f in FAMILIES))
            fs = '  '.join('%s=%.2f%%' % (f, 100.0 * sum(r for _, _, r in cr[f]) / max(1, len(cr[f]))) for f in FAMILIES)
            say('  held out %-26s: scalar=%.2f%%  class=%.2f%%  (%s)' % (test_m, sm, cm, fs))
    return '\n'.join(lines) + '\n'


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('out', nargs='?', help='output path (default stdout)')
    ap.add_argument('--why', action='store_true')
    ap.add_argument('--fleet', default='', help='fleet directory (default dev/lab/fleet)')
    args = ap.parse_args()
    fdir = args.fleet or None
    if args.why:
        sys.stdout.write(why(ROOT, fdir))
        return
    text = make(ROOT, fdir)
    if args.out:
        Path(args.out).write_text(text)
    else:
        sys.stdout.write(text)


if __name__ == '__main__':
    main()
