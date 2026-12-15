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
    python3 dev/rules.py --bootstrap OUT     # emit capability-prior configs.sk without fleet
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
# ZMM guards non-NT 512-bit store kernels (which suffer downclocking/store splits on !ZMM CPUs).
ISA_BITS = ('SSE42', 'AVX2', 'AVX512', 'ZMM', 'ERMS')
ISA_IMPLIES = {
    'SSE42': frozenset({'SSE42'}),
    'AVX2': frozenset({'SSE42', 'AVX2'}),
    'AVX512': frozenset({'SSE42', 'AVX2', 'AVX512'}),
    'ZMM': frozenset({'SSE42', 'AVX2', 'AVX512', 'ZMM'}),
    'ERMS': frozenset({'ERMS'}),
}
ISA_FORBIDS = {
    'SSE42': frozenset({'SSE42', 'AVX2', 'AVX512', 'ZMM'}),
    'AVX2': frozenset({'AVX2', 'AVX512', 'ZMM'}),
    'AVX512': frozenset({'AVX512', 'ZMM'}),
    'ZMM': frozenset({'ZMM'}),
    'ERMS': frozenset({'ERMS'}),
}
MICROARCH_BITS = ('FSRM', 'FSRS', 'AMD')
FEAT_PENALTY = {
    'SSE42': 0.01, 'AVX2': 0.01, 'AVX512': 0.01, 'ZMM': 0.01, 'ERMS': 0.60,
    'FSRM': 0.90, 'FSRS': 0.90,
    'AMD': 1.50,
}

ZMM_STORE_PREFIXES = ('memcpy_', 'memmove_', 'memset_', 'strcpy_', 'copy_', 'fill_loop_', 'fill_256_')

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
            if unit == 'evex512' and name.startswith(ZMM_STORE_PREFIXES) and '_nt_' not in name:
                needs.add('ZMM')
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

        assert set(self.params) == set(SETTINGS), 'str_table params %s != SETTINGS %s' % (sorted(self.params), sorted(SETTINGS))

        self.grid_from = 9
        self.grid_to = 23
        self.param_kernels = {'fill_probe': 'fill_probe_avx2', 'copy_probe': 'copy_no_probe_avx2'}
        bench_c = self.root / 'dev/lab/bench.c'
        if bench_c.exists():
            btext = bench_c.read_text()
            m = re.search(r'GRID_FROM\s*=\s*(\d+)\s*,\s*GRID_TO\s*=\s*(\d+)', btext)
            assert m, 'could not parse GRID_FROM / GRID_TO from %s' % bench_c
            self.grid_from, self.grid_to = int(m.group(1)), int(m.group(2))
            vm = re.search(r'value_kernels\[\d+\]\s*=\s*\{([^}]+)\}', btext)
            if vm:
                kvals = [x.strip() for x in vm.group(1).split(',')]
                assert len(kvals) == len(self.params), 'value_kernels length mismatch in %s' % bench_c
                self.param_kernels = {
                    p: k.strip('"')
                    for p, k in zip(self.params, kvals)
                    if k not in ('0', 'NULL')
                }

    def expected_slots(self, host_bits):
        """Exact mapping slot -> set of expected base candidate names for a host CPUID bitset."""
        bits = frozenset(host_bits)
        exp = {}
        for s in self.slots:
            cs = {objective.strip_jcc(c) for c in self.candidates[s] if set(UNITS[self.unit[c]]) <= bits}
            if cs:
                exp[s] = cs
        for p in self.params:
            exp[p] = set(SETTINGS[p])
        for fam in FAMILIES:
            for k in range(0, self.grid_to + 1):
                cs = {
                    objective.strip_jcc(name)
                    for name, lo, hi in self.kernels[fam]
                    if lo <= k <= hi and set(UNITS[self.unit[name]]) <= bits
                }
                if cs:
                    exp['%s.%d' % (fam, k)] = cs
        return exp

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
    """Select best legal candidate minimizing tail-aware LCB-regret (ties inside noise resolved by ISA prior)."""
    if not legal_cands:
        return None, 1e9
    best = None
    best_loss = 1e9
    n_samp = max(1, len(samples))
    for c in legal_cands:
        loss, raw, ok = 0.0, 0.0, True
        by_m = {}
        for m, k, w, tbl in samples:
            if c in tbl:
                lcb = w * tbl[c][2]
                loss += lcb
                raw += w * tbl[c][0]
                by_m[m] = by_m.get(m, 0.0) + lcb
            else:
                ok = False
                break
        if not ok:
            continue
        max_m = max(by_m.values()) if by_m else 0.0
        eff_loss = loss + 0.25 * max_m
        # Inside LCB measurement noise, prefer the domain ISA prior unless raw differs by >= 2%/sample.
        raw_tier = max(0, int((raw / n_samp) / 0.02))
        key = (round(eff_loss, 4), raw_tier, prior_key(c, known_bits, is_param=is_param, param_name=param_name), round(raw, 6))
        if best is None or key < best[0]:
            best = (key, c)
            best_loss = eff_loss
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
    """Fallback ISA ladder for unmeasured capability branches or fixed slots with 0 fleet data."""
    # Try highest available ISA bit first (AVX512 -> ZMM -> AVX2 -> SSE42); ZMM always guarded by AVX512.
    for bit in ('AVX512', 'ZMM', 'AVX2', 'SSE42'):
        if bit in known_isa or bit in forbidden_isa:
            continue
        if bit == 'ZMM' and 'AVX512' not in known_isa:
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


def measured_uses_bit(node, sub_idx, samples, hosts, bit, cand_needs):
    """True iff at least one measured sample in sub_idx routes to a kernel requiring bit."""
    return any(bit in cand_needs.get(node.predict(hosts[samples[i][0]]), ()) for i in sub_idx)


def fit_scalar_optimal(samples, hosts, all_cands, cand_needs, lam, max_depth=4,
                       is_param=False, param_name=None, min_vendor_machines=1):
    """Exact memoized globally-optimal regularized tree for a scalar slot, parameter, or regime."""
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
        # Tiny raw-regret tie-breaker so pure ISA upgrades win when LCB is tied on both sides
        raw_tie = 0.05 * sum(w * tbl[choice][0] for _, _, w, tbl in sub if choice in tbl)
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
            if bit == 'ZMM' and 'AVX512' not in known_isa:
                continue
            if any(bit in cand_needs.get(c, ()) for c in all_cands) or (
                is_param and any(bit in hosts[s[0]]['bits'] for s in sub) and any(bit not in hosts[s[0]]['bits'] for s in sub)
            ):
                preds.append((('bit', bit), not is_param))
        for bit in MICROARCH_BITS:
            p = ('bit', bit)
            if p in used:
                continue
            if bit in ('FSRM', 'FSRS') and 'ERMS' not in known_isa:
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
            # Capability bits (SSE42/AVX2/AVX512/ZMM/ERMS) may only split when a measured sample
            # on the yes-branch actually routes to a kernel requiring that bit.
            if is_cap and not measured_uses_bit(yes_node, y_idx, samples, hosts, bit, cand_needs):
                continue
            # FSRM/FSRS strictly accelerate REP MOVSB/STOSB; never use them backwards to forbid REP.
            if bit in ('FSRM', 'FSRS') and not measured_uses_bit(yes_node, y_idx, samples, hosts, 'ERMS', cand_needs):
                continue
            if n_idx:
                no_node = solve(n_idx, depth + 1, known_isa, n_forb, known_bits, used | {pred})
                tot = yes_node.loss + no_node.loss + pred_penalty(pred, lam)
            else:
                # Safe domain-prior fallback on unmeasured ISA tiers (avoids projecting
                # AVX-512 vzeroupper penalties onto unmeasured !AVX512 / !ZMM / !ERMS CPUs).
                no_node = prior_capability_tree(all_cands, cand_needs, known_isa, n_forb, known_bits)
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


def fit_regime_tree(fam, samples, hosts, all_cands, cand_needs, gen_lo, lam, min_vendor_machines=1):
    """Globally-optimal monotonic physical regime tree for a size-class family pick_<fam>(f, k).

    Enforces memory-hierarchy monotonicity:
      - copy_no / fill: small_vec (< k_mid) -> mid (k_mid <= k < k_nt) -> large_nt (>= k_nt)
      - copy_of:        small_vec (< k_mid) -> mid (>= k_mid)
      - copy_ob/cmp/chr: at most one monotonic size split (< k_split vs >= k_split)
    Each regime selects its kernel via exact capability-safe fit_scalar_optimal().
    """
    if not samples:
        return prior_capability_tree(all_cands, cand_needs)

    all_idx = tuple(range(len(samples)))
    ks_present = sorted({k for _, k, _, _ in samples})
    regime_memo = {}

    def fit_regime(sub_idx, cands):
        ckey = (sub_idx, tuple(cands))
        if ckey not in regime_memo:
            sub = [samples[i] for i in sub_idx]
            regime_memo[ckey] = fit_scalar_optimal(
                sub, hosts, cands, cand_needs, lam=lam, max_depth=4,
                min_vendor_machines=min_vendor_machines,
            )
        return regime_memo[ckey]

    def wrap_if(pred, yes_node, no_node, loss):
        if yes_node.choice is not None and no_node.choice is not None and yes_node.choice == no_node.choice:
            return yes_node
        return Node(pred=pred, yes=yes_node, no=no_node, loss=loss)

    def monotone_pair(p_lo, p_hi):
        for h in hosts.values():
            for k in range(gen_lo, 26):
                if eval_pred(p_hi, h, k) and not eval_pred(p_lo, h, k):
                    return False
        return True

    if fam in ('copy_no', 'fill'):
        small_cands = [c for c in all_cands if '_rep' not in c and '_nt_' not in c and '_probe_' not in c] or list(all_cands)
        mid_cands = [c for c in all_cands if '_nt_' not in c] or list(all_cands)
        large_cands = list(all_cands)
        mid_preds = (
            [None]
            + [('k_ge', t) for t in range(max(gen_lo + 1, 10), 15) if t in ks_present]
            + [('cache_ge', 'l1_log2', off) for off in range(-4, 1)]
        )
        # NT streaming threshold depends on per-core L3 share under load, not total multi-core socket L3.
        nt_preds = [None] + [('k_ge', t) for t in (21, 22, 23) if t in ks_present]

        # Deduplicate predicates that induce identical partitions on samples (preferring lower penalty)
        def dedup_preds(preds):
            seen = {}
            out = [None] if None in preds else []
            for p in preds:
                if p is None:
                    continue
                mask = tuple(eval_pred(p, hosts[samples[i][0]], samples[i][1]) for i in all_idx)
                if not any(mask) or all(mask):
                    continue
                pen = pred_penalty(p, lam)
                if mask not in seen or pen < seen[mask][0]:
                    seen[mask] = (pen, p)
            out += [p for _, p in seen.values()]
            return out

        mid_preds = dedup_preds(mid_preds)
        nt_preds = dedup_preds(nt_preds)

        best = None
        for p_nt in nt_preds:
            if p_nt is not None:
                large_idx = tuple(i for i in all_idx if eval_pred(p_nt, hosts[samples[i][0]], samples[i][1]))
                below_nt = tuple(i for i in all_idx if not eval_pred(p_nt, hosts[samples[i][0]], samples[i][1]))
                if not large_idx or not below_nt:
                    continue
                t_large = fit_regime(large_idx, large_cands)
                nt_pen = pred_penalty(p_nt, lam)
            else:
                large_idx, below_nt, t_large, nt_pen = (), all_idx, None, 0.0

            for p_mid in mid_preds:
                if p_mid is not None:
                    if p_nt is not None and not monotone_pair(p_mid, p_nt):
                        continue
                    mid_idx = tuple(i for i in below_nt if eval_pred(p_mid, hosts[samples[i][0]], samples[i][1]))
                    small_idx = tuple(i for i in below_nt if not eval_pred(p_mid, hosts[samples[i][0]], samples[i][1]))
                    if not mid_idx or not small_idx:
                        continue
                    t_mid = fit_regime(mid_idx, mid_cands)
                    t_small = fit_regime(small_idx, small_cands)
                    mid_pen = pred_penalty(p_mid, lam)
                    sub_loss = t_mid.loss + t_small.loss + mid_pen
                    sub_node = wrap_if(p_mid, t_mid, t_small, sub_loss)
                else:
                    t_mid = fit_regime(below_nt, mid_cands)
                    sub_loss = t_mid.loss
                    sub_node = t_mid

                if p_nt is not None:
                    tot = t_large.loss + sub_loss + nt_pen
                    node = wrap_if(p_nt, t_large, sub_node, tot)
                else:
                    tot = sub_loss
                    node = sub_node

                if best is None or tot < best[0] - 1e-6:
                    best = (tot, node)
        return best[1]

    if fam == 'copy_of':
        small_cands = [c for c in all_cands if '_rep' not in c] or list(all_cands)
        mid_cands = list(all_cands)
        split_preds = (
            [None]
            + [('k_ge', t) for t in range(max(gen_lo + 1, 10), 17) if t in ks_present]
            + [('cache_ge', 'l1_log2', off) for off in range(-4, 1)]
        )
        best = None
        for p in split_preds:
            if p is None:
                node = fit_regime(all_idx, mid_cands)
                tot = node.loss
            else:
                hi_idx = tuple(i for i in all_idx if eval_pred(p, hosts[samples[i][0]], samples[i][1]))
                lo_idx = tuple(i for i in all_idx if not eval_pred(p, hosts[samples[i][0]], samples[i][1]))
                if not hi_idx or not lo_idx:
                    continue
                t_hi = fit_regime(hi_idx, mid_cands)
                t_lo = fit_regime(lo_idx, small_cands)
                tot = t_hi.loss + t_lo.loss + pred_penalty(p, lam)
                node = wrap_if(p, t_hi, t_lo, tot)
            if best is None or tot < best[0] - 1e-6:
                best = (tot, node)
        return best[1]

    # Pure vector families (copy_ob, cmp, chr): 1 regime or at most 1 clean size split.
    split_preds = (
        [None]
        + [('k_ge', t) for t in ks_present[1:]]
        + [('cache_ge', ck, off) for ck in ('l1_log2', 'l2_log2') for off in (-2, -1, 0, 1)]
    )
    best = None
    for p in split_preds:
        if p is None:
            node = fit_regime(all_idx, all_cands)
            tot = node.loss
        else:
            hi_idx = tuple(i for i in all_idx if eval_pred(p, hosts[samples[i][0]], samples[i][1]))
            lo_idx = tuple(i for i in all_idx if not eval_pred(p, hosts[samples[i][0]], samples[i][1]))
            if len(hi_idx) < 2 or len(lo_idx) < 2:
                continue
            t_hi = fit_regime(hi_idx, all_cands)
            t_lo = fit_regime(lo_idx, all_cands)
            tot = t_hi.loss + t_lo.loss + 2.0 * pred_penalty(p, lam)
            node = wrap_if(p, t_hi, t_lo, tot)
        if best is None or tot < best[0] - 1e-6:
            best = (tot, node)
    return best[1]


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
        class_trees[fam] = fit_regime_tree(
            fam, samples, hosts, gcands, src.base_needs, gen_lo,
            lam=BASE_LAM_CLASS * scale, min_vendor_machines=min_vendor,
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


def bundle_name_of(bits):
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
        key = (fns, params, jcc)
        if key not in by_key:
            # Only distinguish a vendor or REP feature if it changes the table.
            bname = bundle_name_of(bits)
            if any(b['name'] == bname for b in bundles):
                suffix = [x.lower() for x in ('AMD', 'ERMS', 'FSRM', 'FSRS') if x in bits]
                bname += '_' + ('_'.join(suffix) or str(len(bundles)))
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


def expected_fleet_slugs(root):
    """Canonical host slugs registered in dev/lab/run.py HOSTS (for strict canonical fleet checks)."""
    run_py = Path(root) / 'dev/lab/run.py'
    if not run_py.exists():
        return None
    slugs = re.findall(r"slug='([^']+)'", run_py.read_text())
    return set(slugs) if slugs else None


def validate_run(src, run, host_wls=None):
    """Return list of schema/completeness/correctness violations for a single fleet Run."""
    errors = []
    tag = run.path.name
    missing_meta = [k for k in objective.REQUIRED_META if k not in run.meta or run.meta[k] == '']
    if not run.facts:
        errors.append('%s: missing H header / non-zero facts' % tag)
    if missing_meta:
        errors.append('%s: missing required metadata: %s' % (tag, ', '.join(missing_meta)))
    else:
        try:
            l1d, l2, l3 = int(run.meta['l1d_kb']), int(run.meta['l2_kb']), int(run.meta['l3_kb'])
            fsrm, fsrs = int(run.meta['fsrm']), int(run.meta['fsrs'])
            if l1d <= 0 or l2 <= 0 or l3 <= 0 or fsrm not in (0, 1) or fsrs not in (0, 1):
                errors.append('%s: invalid metadata values l1d=%d l2=%d l3=%d fsrm=%d fsrs=%d' % (tag, l1d, l2, l3, fsrm, fsrs))
        except ValueError as exc:
            errors.append('%s: non-integer metadata: %s' % (tag, exc))

    if run.validate_errors:
        errors.append('%s: failed validation line(s): %s' % (tag, '; '.join(run.validate_errors[:3])))
    elif run.validate_done is None:
        errors.append('%s: missing validation summary ("V done bad=0"); run bench with --validate' % tag)

    if not run.facts:
        return errors

    bits = {name for name, val in src.bits.items() if run.facts & val}
    is_jcc = 'JCC' in bits
    exp_map = src.expected_slots(bits)

    if host_wls is None:
        try:
            _, wls_all = objective.machine_wls([run], src.bits)
            host_wls = wls_all.get(run.machine, {})
        except ValueError as exc:
            errors.append('%s: %s' % (tag, exc))
            host_wls = {}

    seen_slots = set(run.cands) | set(run.pairs) | set(run.winners) | set(run.skipped)
    extra_slots = sorted(seen_slots - set(exp_map))
    missing_slots = sorted(set(exp_map) - set(run.cands))
    if extra_slots:
        errors.append('%s: extra/obsolete slot(s) not in current sources (%d): %s' % (
            tag, len(extra_slots), ', '.join(extra_slots[:8]),
        ))
    if missing_slots:
        errors.append('%s: missing new slot(s) from C plan (%d): %s' % (
            tag, len(missing_slots), ', '.join(missing_slots[:8]),
        ))

    extra_cands = []
    missing_cands = []
    bad_jcc = []
    bad_skip = []
    missing_meas = []
    incomplete_wls = []

    for slot, exp in sorted(exp_map.items()):
        is_param = slot in src.params
        if slot in run.cands:
            raw_c = run.cands[slot]
            if not is_param:
                wrong_j = [c for c in raw_c if c.endswith('_jcc') != is_jcc]
                if wrong_j:
                    bad_jcc.append('%s(%s)' % (slot, ','.join(wrong_j[:3])))
            got_c = {objective.strip_jcc(c) for c in raw_c}
            ex = sorted(got_c - exp)
            mi = sorted(exp - got_c)
            if ex:
                extra_cands.append('%s:+[%s]' % (slot, ','.join(ex)))
            if mi:
                missing_cands.append('%s:-[%s]' % (slot, ','.join(mi)))

        if slot in run.winners:
            w = objective.strip_jcc(run.winners[slot])
            if w not in exp:
                extra_cands.append('%s:W=%s' % (slot, w))
        if slot in run.pairs:
            p_extra = sorted({objective.strip_jcc(x) for row in run.pairs[slot] for x in row[:2]} - exp)
            if p_extra:
                extra_cands.append('%s:T+[%s]' % (slot, ','.join(p_extra)))

        if len(exp) < 2:
            continue

        # Determine whether explicit S (skip) is allowed for this slot.
        can_skip = False
        if '.' in slot:
            _, ks = slot.split('.', 1)
            can_skip = ks.isdigit() and int(ks) < src.grid_from
        elif slot in src.param_kernels:
            kname = src.param_kernels[slot]
            can_skip = not (set(UNITS[src.unit[kname]]) <= bits)

        if slot in run.skipped:
            if not can_skip:
                bad_skip.append(slot)
            if slot in run.winners or slot in run.pairs:
                bad_skip.append('%s(both S and measured)' % slot)
            continue

        if slot not in run.winners or slot not in run.pairs:
            missing_meas.append(slot)
            continue

        swls = host_wls.get(slot, {})
        got_wls = set(swls)
        mi_wls = sorted(exp - got_wls)
        ex_wls = sorted(got_wls - exp)
        if mi_wls or ex_wls:
            parts = []
            if mi_wls:
                parts.append('-[%s]' % ','.join(mi_wls))
            if ex_wls:
                parts.append('+[%s]' % ','.join(ex_wls))
            incomplete_wls.append('%s:%s' % (slot, ''.join(parts)))

    if bad_jcc:
        errors.append('%s: JCC suffix mismatch (%d): %s' % (tag, len(bad_jcc), ', '.join(bad_jcc[:6])))
    if extra_cands:
        errors.append('%s: extra/obsolete candidate(s) (%d): %s' % (tag, len(extra_cands), ', '.join(extra_cands[:6])))
    if missing_cands:
        errors.append('%s: missing new candidate(s) (%d): %s' % (tag, len(missing_cands), ', '.join(missing_cands[:6])))
    if bad_skip:
        errors.append('%s: required slot(s) skipped (%d): %s' % (tag, len(bad_skip), ', '.join(bad_skip[:8])))
    if missing_meas:
        errors.append('%s: unmeasured slot(s) missing W/T (%d): %s' % (tag, len(missing_meas), ', '.join(missing_meas[:8])))
    if incomplete_wls:
        errors.append('%s: disconnected/incomplete T pairs (%d): %s' % (tag, len(incomplete_wls), ', '.join(incomplete_wls[:6])))
    return errors


def validate_fleet(src, runs, hosts, wls, expected_slugs=None):
    """Fail hard if fleet data contains anything extra/stale or misses any new host/slot/candidate."""
    errors = []
    if not runs:
        errors.append('fleet has no runs')
    if expected_slugs is not None:
        exp = set(expected_slugs)
        got = set(hosts)
        extra_h = sorted(got - exp)
        missing_h = sorted(exp - got)
        if extra_h:
            errors.append('extra host file(s) not in dev/lab/run.py HOSTS: %s' % ', '.join(extra_h))
        if missing_h:
            errors.append('missing fleet file(s) for host(s): %s' % ', '.join(missing_h))
    for r in runs:
        errors.extend(validate_run(src, r, wls.get(r.machine)))
    if errors:
        raise ValueError('fleet validation failed:\n  ' + '\n  '.join(errors))


def decide(root=ROOT, fleet_dir=None, exclude=(), bootstrap=False, expected_slugs='auto'):
    root = Path(root).resolve()
    src = Sources(root)
    if bootstrap:
        model = fit_model(src, {}, {}, [])
        bundles, picker = extract_bundles(src, model)
        return src, {}, {}, model, bundles, picker
    canon = (root / 'dev/lab/fleet').resolve()
    fdir = Path(fleet_dir).resolve() if fleet_dir else canon
    runs = objective.load_fleet(fdir)
    hosts, wls = objective.machine_wls(runs, src.bits)
    if expected_slugs == 'auto':
        exp_slugs = expected_fleet_slugs(root) if fdir == canon else None
    else:
        exp_slugs = expected_slugs
    validate_fleet(src, runs, hosts, wls, expected_slugs=exp_slugs)
    excl = set(exclude)
    unknown = excl - set(hosts)
    if unknown:
        raise ValueError('unknown --exclude machine(s): %s' % ', '.join(sorted(unknown)))
    train_machines = sorted(m for m in hosts if m not in excl)
    if not train_machines:
        raise ValueError('cannot exclude every machine in fleet')
    model = fit_model(src, hosts, wls, train_machines)
    bundles, picker = extract_bundles(src, model)
    return src, hosts, wls, model, bundles, picker


def diff_predictions(pred_a, pred_b):
    """Compact human-readable list of differing slots between two predict_host() dicts.

    Groups consecutive size classes of the same family with identical (a, b) pair,
    e.g. 'copy_no[12..21]: copy_no_rep -> copy_no_loop_avx2'.
    """
    diffs = []
    # Scalar & param slots first
    for k in pred_a:
        if '.' in k:
            continue
        va, vb = pred_a[k], pred_b.get(k)
        if va != vb:
            diffs.append('%s: %s -> %s' % (k, va, vb))
    # Size-class families grouped by contiguous k runs
    for fam in FAMILIES:
        runs = []
        for k in range(64):
            key = '%s.%d' % (fam, k)
            if key not in pred_a and key not in pred_b:
                continue
            va, vb = pred_a.get(key), pred_b.get(key)
            if va != vb:
                if runs and runs[-1][1] + 1 == k and runs[-1][2] == (va, vb):
                    runs[-1][1] = k
                else:
                    runs.append([k, k, (va, vb)])
        for lo, hi, (va, vb) in runs:
            span = '%d' % lo if lo == hi else '%d..%d' % (lo, hi)
            diffs.append('%s[%s]: %s -> %s' % (fam, span, va, vb))
    return diffs


def make(root=ROOT, fleet_dir=None, exclude=(), bootstrap=False):
    src, hosts, wls, model, bundles, picker = decide(root, fleet_dir, exclude=exclude, bootstrap=bootstrap)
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
    ap.add_argument('--bootstrap', action='store_true', help='emit capability-prior configs.sk without reading fleet')
    ap.add_argument('--fleet', default='', help='fleet directory (default dev/lab/fleet)')
    ap.add_argument('--exclude', default='', help='comma-separated machine slugs to hold out from training')
    args = ap.parse_args()
    fdir = args.fleet or None
    excl = tuple(x.strip() for x in args.exclude.split(',') if x.strip())
    if args.why:
        sys.stdout.write(why(ROOT, fdir))
        return
    text = make(ROOT, fdir, exclude=excl, bootstrap=args.bootstrap)
    if args.out:
        Path(args.out).write_text(text)
    else:
        sys.stdout.write(text)


if __name__ == '__main__':
    main()
