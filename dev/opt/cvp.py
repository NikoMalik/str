from .facts import Facts
from .ir import Dominators, I1, INVERT
from .simplify import decide

SIGNED = {'slt': 'ult', 'sle': 'ule', 'sgt': 'ugt', 'sge': 'uge'}


def bound(pred, c, bits):
    mask = (1 << bits) - 1
    if pred == 'eq':
        return c, c
    if pred == 'ult':
        return (0, c - 1) if c > 0 else (1, 0)
    if pred == 'ule':
        return 0, c
    if pred == 'ugt':
        return (c + 1, mask) if c < mask else (1, 0)
    if pred == 'uge':
        return c, mask
    if pred == 'ne':
        if c == 0:
            return 1, mask
        if c == mask:
            return 0, mask - 1
    return None


def _add_bits(bits, v, z, o):
    mask = v.ty.mask
    oz, oo = bits.get(v, (0, 0))
    nz, no = (oz | z) & mask, (oo | o) & mask
    if (nz & no) == 0:
        bits[v] = (nz, no)
    if v.op.kind in ('p2i', 'i2p') and v.op.args[0].ty.bits == v.ty.bits:
        p = v.op.args[0]
        pz, po = bits.get(p, (0, 0))
        if ((pz | z) & (po | o)) == 0:
            bits[p] = ((pz | z) & p.ty.mask, (po | o) & p.ty.mask)


def _add_range(assume, x, interval):
    old = assume.get(x, (0, x.ty.mask))
    lo, hi = max(old[0], interval[0]), min(old[1], interval[1])
    if lo <= hi:
        assume[x] = (lo, hi)
    if x.op.kind in ('p2i', 'i2p') and x.op.args[0].ty.bits == x.ty.bits:
        p = x.op.args[0]
        pold = assume.get(p, (0, p.ty.mask))
        plo, phi = max(pold[0], interval[0]), min(pold[1], interval[1])
        if plo <= phi:
            assume[p] = (plo, phi)
    if x.op.kind in ('add', 'sub') and x.op.args[1].const is not None:
        y, k = x.op.args[0], x.op.args[1].const
        k = k if x.op.kind == 'add' else -k
        ylo, yhi = (interval[0] - k) & x.ty.mask, (interval[1] - k) & x.ty.mask
        if ylo <= yhi:
            yold = assume.get(y, (0, y.ty.mask))
            if max(yold[0], ylo) <= min(yold[1], yhi):
                assume[y] = (max(yold[0], ylo), min(yold[1], yhi))


def learn_cond(cond, positive, facts, assume, bits):
    op = cond.op
    if op.kind == 'xor' and cond.ty is I1 and op.args[1].const == 1:
        learn_cond(op.args[0], not positive, facts, assume, bits)
        return
    if op.kind == 'and' and cond.ty is I1 and positive:
        learn_cond(op.args[0], True, facts, assume, bits)
        learn_cond(op.args[1], True, facts, assume, bits)
        return
    if op.kind == 'or' and cond.ty is I1 and not positive:
        learn_cond(op.args[0], False, facts, assume, bits)
        learn_cond(op.args[1], False, facts, assume, bits)
        return
    if op.kind != 'icmp':
        return
    x, c = op.args
    if c.const is None or x.ty.kind not in ('i', 'p'):
        return
    pred = op.attrs['pred'] if positive else INVERT[op.attrs['pred']]
    if pred in SIGNED:
        _, hi = facts.range(x)
        pred = SIGNED[pred] if hi < 1 << (x.ty.bits - 1) and c.const < 1 << (x.ty.bits - 1) else None
    if not pred:
        return
    interval = bound(pred, c.const, x.ty.bits)
    if interval is not None:
        _add_range(assume, x, interval)
    if pred == 'eq':
        _add_bits(bits, x, ~c.const & x.ty.mask, c.const & x.ty.mask)
        if x.op.kind == 'and' and x.op.args[1].const is not None:
            m = x.op.args[1].const
            _add_bits(bits, x.op.args[0], m & ~c.const, m & c.const)
    elif pred == 'ne' and c.const == 0 and x.op.kind == 'and' and x.op.args[1].const is not None:
        m = x.op.args[1].const
        if m > 0 and (m & (m - 1)) == 0:
            _add_bits(bits, x.op.args[0], 0, m)


def cvp(fn):
    dom = Dominators(fn)
    preds = fn.preds()
    changed = False
    stack = [(fn.entry, {}, {})]
    while stack:
        b, assume_in, bits_in = stack.pop()
        assume = dict(assume_in)
        bits = dict(bits_in)
        facts = Facts(fn, assume, bits)
        for op in list(b.ops):
            if op.kind == 'assume':
                c = op.args[0]
                if c.const == 1:
                    op.detach()
                    b.remove(op)
                    changed = True
                    continue
                learn_cond(c, True, facts, assume, bits)
                facts = Facts(fn, assume, bits)
                continue
            if op.kind in ('load', 'store') and not op.attrs.get('volatile'):
                req = op.attrs.get('explicit_align', 1)
                if req > 1 and (facts.bits(op.args[0])[1] & (req - 1)):
                    raise ValueError('%s: provably misaligned %s (requires %d-byte alignment)' % (fn.name, op.kind, req))
                al = min(64, facts.align(op.args[0]))
                if al > op.attrs.get('align', 1):
                    op.attrs['align'] = al
                    changed = True
            elif op.kind == 'icmp':
                a, c = op.args
                pred = op.attrs['pred']
                lo1, hi1 = facts.range(a)
                lo2, hi2 = facts.range(c)
                half = 1 << (a.ty.bits - 1)
                if pred in SIGNED and hi1 < half and hi2 < half:
                    pred = SIGNED[pred]
                verdict = decide(pred, lo1, hi1, lo2, hi2)
                if verdict is not None:
                    fn.replace_all_uses(op.result, fn.const(I1, int(verdict)))
                    op.detach()
                    b.remove(op)
                    changed = True
            elif op.kind == 'select' and op.args[0].const is not None:
                fn.replace_all_uses(op.result, op.args[1] if op.args[0].const else op.args[2])
                op.detach()
                b.remove(op)
                changed = True
        for child in dom.children[b]:
            extra_a, extra_b = dict(assume), dict(bits)
            if preds[child] == [b] and b.term.kind == 'br':
                learn_cond(b.term.args[0], child is b.term.targets[0], facts, extra_a, extra_b)
            stack.append((child, extra_a, extra_b))
    return changed
