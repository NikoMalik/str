from . import mir
from .mir import Reg, Mem, Imm, Ins, Sym, VEC

RED_ZONE = 128


def layout_slots(mf):
    slots = sorted(mf.slots, key=lambda s: -s.align)
    offset = 0
    for s in slots:
        offset = (offset + s.align - 1) & -s.align
        s.offset = offset
        offset += s.size
    align = max([s.align for s in slots] + [8])
    return (offset + align - 1) & -align, align


ALIGNED_STACK_OPS = frozenset({
    'movdqa', 'vmovdqa', 'vmovdqa64', 'movaps', 'vmovaps', 'movapd', 'vmovapd', 'movntdq', 'vmovntdq',
})


def frame(mf, align_call=True):
    saved = [r for r in mir.abi.callee_saved if r in mf.used]
    calls = any(i.kind == 'call' for b in mf.blocks for i in b.ins)
    total, align = layout_slots(mf)
    need_slot_align = align > 8 and mir.abi.stack_align > 8
    need_call_align = calls and align_call and mir.abi.stack_align > 8
    rsp_mod16 = (8 + 8 * len(saved)) % 16 if (need_slot_align or need_call_align) else 0
    leaf = not calls and total + rsp_mod16 <= RED_ZONE
    if leaf:
        adjust = 0
        if total:
            base_disp = -(rsp_mod16 + total)
        else:
            base_disp = 0
    else:
        adjust = total + rsp_mod16
        base_disp = 0
    for b in mf.blocks:
        for i in b.ins:
            for o in i.ops:
                if isinstance(o, Mem) and o.slot is not None:
                    o.disp += base_disp + o.slot.offset
                    o.slot = None
                    if o.base is None:
                        o.base = 'rsp'
                    elif o.index is None:
                        o.index, o.base = o.base, 'rsp'
                    else:
                        raise ValueError('%s: a stack slot addressed with two registers' % mf.name)
    prologue = [Ins('push', [Reg(r, 64)], 'r', kind='push') for r in saved]
    if adjust:
        prologue.append(Ins('sub', [Reg('rsp', 64), Imm(adjust, 32)], 'rw r'))
    epilogue = []
    if adjust:
        epilogue.append(Ins('add', [Reg('rsp', 64), Imm(adjust, 32)], 'rw r'))
    epilogue.extend(Ins('pop', [Reg(r, 64)], 'w', kind='pop') for r in reversed(saved))
    mf.entry.ins[0:0] = prologue
    for b in mf.blocks:
        out = []
        for i in b.ins:
            if i.kind in ('ret', 'tail'):
                out.extend(Ins(e.op, list(e.ops), list(e.acc), kind=e.kind) for e in epilogue)
            out.append(i)
        b.ins = out
    mf.frame_size = adjust
    mf.saved = saved
    mf.needs_align16 = bool(need_slot_align) or any(
        i.op in ALIGNED_STACK_OPS and any(isinstance(o, Mem) and (o.base == 'rsp' or o.index == 'rsp') for o in i.ops)
        for b in mf.blocks for i in b.ins
    )


def stack_changes(mf):
    body = 8 * len(mf.saved) + mf.frame_size
    below, out = 0, []
    for end, i in mf.ends:
        now = below
        if i is None:
            pass
        elif i.op == 'push':
            now += 8
        elif i.op == 'pop':
            now -= 8
        elif i.op in ('sub', 'add') and isinstance(i.ops[0], Reg) and i.ops[0].r == 'rsp':
            if not isinstance(i.ops[1], Imm):
                raise ValueError('%s: rsp changed by a register' % mf.name)
            now += i.ops[1].value if i.op == 'sub' else -i.ops[1].value
        elif i.kind in ('ret', 'tail'):
            now = body
        elif 'rsp' in i.defs():
            raise ValueError('%s: %s writes rsp' % (mf.name, i))
        if now != below:
            out.append((end, now))
            below = now
    return out


def dirties(i):
    for o, a in zip(i.ops, i.acc):
        if isinstance(o, Reg) and 'w' in a and isinstance(o.r, str) and o.r[0] == 'v' and int(o.r[1:]) < 16 and o.bits >= 256:
            return True
    return False


def always_cleans_ymm(mf):
    if mf.isa not in ('avx2', 'evex', 'evex512'):
        return False
    clean_in = {mf.entry}
    todo = [mf.entry]
    while todo:
        b = todo.pop()
        d = False
        for i in b.ins:
            if i.kind in ('call', 'ret', 'tail'):
                return False
            if dirties(i):
                d = True
                break
        if not d:
            for s in b.succs:
                if s not in clean_in:
                    clean_in.add(s)
                    todo.append(s)
    return True


def vzeroupper(mf, clean_tails=()):
    if mf.isa not in ('avx2', 'evex', 'evex512'):
        return
    dirty_out = {b: False for b in mf.blocks}
    dirty_in = {b: False for b in mf.blocks}
    preds = {b: [] for b in mf.blocks}
    for b in mf.blocks:
        for s in b.succs:
            preds[s].append(b)
    changed = True
    while changed:
        changed = False
        for b in mf.blocks:
            d = any(dirty_out[p] for p in preds[b])
            for i in b.ins:
                if i.kind in ('call', 'ret', 'tail'):
                    d = False
                elif dirties(i):
                    d = True
            if d != dirty_out[b] or any(dirty_out[p] for p in preds[b]) != dirty_in[b]:
                dirty_out[b], dirty_in[b] = d, any(dirty_out[p] for p in preds[b])
                changed = True
    for b in mf.blocks:
        d = dirty_in[b]
        out = []
        for i in b.ins:
            if i.kind in ('call', 'ret', 'tail'):
                skip = (i.kind == 'tail' and i.ops and isinstance(i.ops[0], Sym) and i.ops[0].name in clean_tails)
                if d and not skip:
                    at = len(out)
                    while at and out[at - 1].kind in ('pop',) or at and out[at - 1].op == 'add' and out[at - 1].ops and isinstance(out[at - 1].ops[0], Reg) and out[at - 1].ops[0].r == 'rsp':
                        at -= 1
                    out.insert(at, Ins('vzeroupper', kind='vzeroupper'))
                d = False
            elif dirties(i):
                d = True
            out.append(i)
        b.ins = out
