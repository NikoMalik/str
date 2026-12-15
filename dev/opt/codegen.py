from .asm import assemble, order_blocks
from .frame import frame, stack_changes, vzeroupper
from .isel import select
from .mir import GPR, VEC, Label, Reg, Imm, Mem, FLAGS, FLAG_WRITERS
from .profile import normalize as normalize_profile
from .simplify import dead_code as ir_dead_code
from .regalloc import allocate, dead_code, liveness

FLAG_READERS = {'cmov', 'set', 'adc', 'sbb', 'j'}
CF_CC = {'b', 'ae', 'a', 'be'}


def peephole(mf, inc_dec=True):
    for b in mf.blocks:
        live = b.flags_out
        cf_live = b.flags_out
        for i in reversed(b.ins):
            if i.op in FLAG_READERS or i.cc is not None and i.op != 'j' and i.kind != 'jcc':
                live = True
                if i.op in ('adc', 'sbb') or i.cc in CF_CC:
                    cf_live = True
            if i.kind == 'jcc':
                live = True
                if i.cc in CF_CC:
                    cf_live = True
            if i.op == 'mov' and not live and len(i.ops) == 2 and isinstance(i.ops[0], Reg) and isinstance(i.ops[1], Imm) \
                    and i.ops[1].value == 0 and i.ops[0].bits == 32:
                i.op, i.ops, i.acc, i.kind = 'xor', [i.ops[0], Reg(i.ops[0].r, 32)], ['w', 'r'], 'zero'
            if i.op == 'lea' and not live and len(i.ops) == 2 and isinstance(i.ops[0], Reg) and isinstance(i.ops[1], Mem):
                m = i.ops[1]
                if m.index is None and m.sym is None and m.slot is None and m.base == i.ops[0].r and -(1 << 31) <= m.disp < (1 << 31) and m.disp != 0:
                    i.op, i.ops, i.acc, i.kind = 'add', [i.ops[0], Imm(m.disp, 32)], ['rw', 'r'], None
            if i.op == 'add' and not cf_live and len(i.ops) == 2 and isinstance(i.ops[0], Reg) and isinstance(i.ops[1], Imm) and i.ops[0].bits in (32, 64):
                v = i.ops[1].value
                if v == 128:
                    i.op, i.ops = 'sub', [i.ops[0], Imm(-128, 32)]
                elif inc_dec and v == -1:
                    i.op, i.ops, i.acc = 'dec', [i.ops[0]], ['rw']
                elif inc_dec and v == 1:
                    i.op, i.ops, i.acc = 'inc', [i.ops[0]], ['rw']
            if i.op in FLAG_WRITERS or FLAGS in i.imp_def:
                if i.op not in ('inc', 'dec'):
                    cf_live = False
                if not cf_live:
                    live = False


def redundant_zeros(mf):
    preds = {b: [] for b in mf.blocks}
    for b in mf.blocks:
        for s in b.succs:
            if s in preds:
                preds[s].append(b)
    def_count = {}
    pure_zero = set(VEC)
    has_call = False
    for b in mf.blocks:
        for i in b.ins:
            if i.kind == 'call':
                has_call = True
            is_vzero = i.kind == 'zero' and i.op in ('pxor', 'vpxor') and i.ops and isinstance(i.ops[0], Reg) and i.ops[0].r in VEC
            for r in i.defs():
                if r in VEC:
                    def_count[r] = def_count.get(r, 0) + 1
                    if not is_vzero:
                        pure_zero.discard(r)
    zeros_out = {b: set(VEC) for b in mf.blocks}
    zeros_out[mf.entry] = set()
    changed = True
    while changed:
        changed = False
        for b in mf.blocks:
            cur = set() if b is mf.entry or not preds[b] else set.intersection(*(zeros_out[p] for p in preds[b]))
            for i in b.ins:
                if i.kind == 'call':
                    cur.clear()
                elif i.kind == 'zero' and i.op in ('pxor', 'vpxor') and i.ops and isinstance(i.ops[0], Reg) and i.ops[0].r in VEC:
                    cur.add(i.ops[0].r)
                else:
                    cur.difference_update(i.defs())
            if cur != zeros_out[b]:
                zeros_out[b] = cur
                changed = True
    rename = {}
    for b in mf.blocks:
        cur = set() if b is mf.entry or not preds[b] else set.intersection(*(zeros_out[p] for p in preds[b]))
        kept = []
        for i in b.ins:
            if i.kind == 'call':
                cur.clear()
                kept.append(i)
            elif i.kind == 'zero' and i.op in ('pxor', 'vpxor') and i.ops and isinstance(i.ops[0], Reg) and i.ops[0].r in VEC:
                d = rename.get(i.ops[0].r, i.ops[0].r)
                if d in cur:
                    continue
                z_cands = [z for z in sorted(cur) if z in pure_zero] if not has_call and def_count.get(d, 0) == 1 else []
                if z_cands:
                    rename[d] = z_cands[0]
                    continue
                cur.add(d)
                kept.append(i)
            else:
                cur.difference_update(i.defs())
                kept.append(i)
        b.ins = kept
    if rename:
        for b in mf.blocks:
            for i in b.ins:
                i.ops = [Reg(rename[o.r], o.bits) if isinstance(o, Reg) and o.r in rename else o for o in i.ops]


def redundant_copies(mf):
    preds = {}
    for b in mf.blocks:
        for s in b.succs:
            preds.setdefault(s, []).append(b)
    at_end = {}
    for b in mf.blocks:
        p = preds.get(b, [])
        same = dict(at_end[p[0]]) if len(p) == 1 and p[0] in at_end else {}
        kept = []
        for i in b.ins:
            if i.kind == 'copy' and i.op == 'mov' and all(isinstance(o, Reg) and o.bits == 64 and o.r in GPR for o in i.ops):
                d, s = i.ops[0].r, i.ops[1].r
                if d in same and same.get(s) is same[d]:
                    continue
                same[d] = same.setdefault(s, object())
            else:
                for r in i.defs():
                    same.pop(r, None)
            kept.append(i)
        b.ins = kept
        at_end[b] = same


def thread_jumps(mf):
    target = {}
    for b in mf.blocks:
        if b is not mf.entry and len(b.ins) == 1 and b.ins[0].kind == 'jmp':
            target[b] = b.ins[0].ops[0].block

    def final(b):
        seen = set()
        while b in target and b not in seen:
            seen.add(b)
            b = target[b]
        return b

    for b in mf.blocks:
        for i in b.ins:
            for o in i.ops:
                if isinstance(o, Label):
                    o.block = final(o.block)
        b.succs = [final(s) for s in b.succs]
    for b in target:
        if b.loop_header:
            final(b).loop_header = True
    reached, todo = {mf.entry}, [mf.entry]
    while todo:
        b = todo.pop()
        for s in b.succs:
            if s not in reached:
                reached.add(s)
                todo.append(s)
    mf.blocks = [b for b in mf.blocks if b in reached]


def hoist_latch_copies(mf):
    preds = {b: 0 for b in mf.blocks}
    for b in mf.blocks:
        for s in b.succs:
            preds[s] += 1
    live_in, _ = liveness(mf)

    def safe_nonflag(i):
        if i.mask is not None or i.imp_def - {FLAGS} or i.imp_use:
            return False
        if i.kind in ('copy', 'copy32') and all(isinstance(o, Reg) for o in i.ops):
            return True
        if i.op == 'lea' and len(i.ops) == 2 and isinstance(i.ops[0], Reg) and isinstance(i.ops[1], Mem):
            return True
        if i.op in ('mov', 'movabs') and len(i.ops) == 2 and isinstance(i.ops[0], Reg) and isinstance(i.ops[1], (Reg, Imm)):
            return True
        return False

    def safe_before_cmp(i):
        if safe_nonflag(i):
            return True
        if i.mask is not None or i.imp_def - {FLAGS} or i.imp_use:
            return False
        if i.op in ('add', 'sub') and len(i.ops) == 2 and isinstance(i.ops[0], Reg) and isinstance(i.ops[1], (Reg, Imm)):
            return True
        return False

    for b in mf.blocks:
        if len(b.ins) < 2 or b.ins[-1].kind != 'jcc':
            continue
        jcc = b.ins[-1]
        targets = [o.block for o in jcc.ops if isinstance(o, Label)]
        for latch in targets:
            other = targets[1] if latch is targets[0] else targets[0]
            if latch is b or latch is other or preds[latch] != 1 or not latch.ins or latch.ins[-1].kind != 'jmp':
                continue
            copies = latch.ins[:-1]
            if not copies or len(copies) > 4:
                continue
            defs = {d for i in copies for d in i.defs() if d != FLAGS}
            if defs & live_in[other]:
                continue
            has_cmp = b.ins[-2].kind == 'cmp'
            before_cmp = has_cmp and not (defs & set(b.ins[-2].uses()))
            if before_cmp:
                if not all(safe_before_cmp(i) for i in copies):
                    continue
                at = len(b.ins) - 2
            else:
                if not all(safe_nonflag(i) for i in copies):
                    continue
                # Avoid splitting cmp+jcc macro-fusion unless latch is a loop backedge.
                if has_cmp and latch.ins[-1].ops[0].block not in b.loops:
                    continue
                at = len(b.ins) - 1
            b.ins[at:at] = copies
            latch.ins = latch.ins[-1:]
            break


def merge_cold_returns(mf):
    def op_key(o):
        if isinstance(o, Reg):
            return ('R', o.r, o.bits)
        if isinstance(o, Imm):
            return ('I', o.value, o.bits)
        if isinstance(o, Mem):
            return ('M', o.size, o.base, o.index, o.scale, o.disp, o.sym, o.slot)
        return repr(o)

    def ret_sig(b):
        if b is mf.entry or not b.ins or b.ins[-1].kind != 'ret' or len(b.ins) > 8:
            return None
        if len(b.ins) < 2:
            return None
        allowed = {'mov', 'movabs', 'xor', 'pop', 'add', 'vzeroupper', 'ret'}
        for i in b.ins:
            if i.op not in allowed or any(isinstance(o, Mem) for o in i.ops):
                return None
        # Only merge non-trivial epilogues (>= 3 insns, or containing vzeroupper/pop) so jmp saves bytes.
        if len(b.ins) < 3 and not any(i.op in ('vzeroupper', 'pop') for i in b.ins):
            return None
        return tuple((i.op, tuple(op_key(o) for o in i.ops), i.cc) for i in b.ins)

    preds = {b: [] for b in mf.blocks}
    for b in mf.blocks:
        for s in b.succs:
            preds[s].append(b)
    by_sig = {}
    for b in mf.blocks:
        sig = ret_sig(b)
        if sig is not None:
            by_sig.setdefault(sig, []).append(b)
    remap = {}
    for sig, group in by_sig.items():
        if len(group) < 2:
            continue
        canon = group[0]
        for dup in group[1:]:
            # Keep hot 2-insn fallthrough returns separate if explicitly weighted hot.
            hot = False
            for p in preds[dup]:
                w = getattr(p, 'weights', None)
                if w and len(p.succs) == 2 and dup in p.succs:
                    idx = p.succs.index(dup)
                    if w[idx] > w[1 - idx]:
                        hot = True
                        break
            if hot and len(dup.ins) <= 2:
                continue
            remap[dup] = canon
    if not remap:
        return
    for b in mf.blocks:
        if b in remap:
            continue
        for i in b.ins:
            for o in i.ops:
                if isinstance(o, Label) and o.block in remap:
                    o.block = remap[o.block]
        b.succs = [remap.get(s, s) for s in b.succs]
    mf.blocks = [b for b in mf.blocks if b not in remap]


def strip_assumes(fn):
    removed = False
    for b in fn.blocks:
        for op in list(b.ops):
            if op.kind == 'assume':
                op.detach()
                b.remove(op)
                removed = True
    if removed:
        ir_dead_code(fn)


def prepare_function(fn, isa, profile=None, call_clobbers=None, table_slots=None, call_align16=None):
    p = normalize_profile(profile)
    target_fn = fn.attrs['pre_merge_ivs'] if not p.get('merge_ivs', True) and 'pre_merge_ivs' in fn.attrs else fn
    strip_assumes(target_fn)
    mf = select(target_fn, isa, profile=p, call_clobbers=call_clobbers, table_slots=table_slots)
    allocate(mf)
    dead_code(mf)
    hoist_latch_copies(mf)
    thread_jumps(mf)
    redundant_zeros(mf)
    redundant_copies(mf)
    peephole(mf, inc_dec=p['inc_dec'])
    if call_align16 is None:
        align_call = True
    else:
        align_call = any(call_align16.get(i.call_key, True) for b in mf.blocks for i in b.ins if i.kind == 'call')
    frame(mf, align_call=align_call)
    return mf


def finish_function(mf, phase=None, jcc_align=False, clean_tails=(), profile=None):
    p = normalize_profile(profile)
    if phase is not None:
        p['phase'] = phase
    vzeroupper(mf, clean_tails=clean_tails)
    if p['merge_ret']:
        merge_cold_returns(mf)
    order_blocks(mf)
    code, relocs, labels = assemble(mf, phase=p['phase'], jcc_align=jcc_align, loop_align=p['loop_align'], jcc64=p['jcc64'])
    mf.entry_offset = labels[mf.entry]
    mf.stack = stack_changes(mf)
    return mf, code, relocs


def compile_function(fn, isa, phase=None, jcc_align=False, clean_tails=(), profile=None, call_clobbers=None, table_slots=None, call_align16=None):
    mf = prepare_function(fn, isa, profile=profile, call_clobbers=call_clobbers, table_slots=table_slots, call_align16=call_align16)
    return finish_function(mf, phase=phase, jcc_align=jcc_align, clean_tails=clean_tails, profile=profile)
