#!/usr/bin/env python3
import argparse
import os
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import smt as S
from smt import const, var


def raw(op, w, *args):
    return S._mk(op, w, tuple(args))


def gen(rng, w, depth, leaves, steps):
    # Compare one rewrite at a time, using the checked children on both sides.
    # This also catches errors hidden by simplification of the parent.
    def child(bits=w):
        return gen(rng, bits, depth - 1, leaves, steps)

    def checked(f, r):
        if f is not r:
            steps.append((f, r))
        return f

    if depth == 0 or rng.random() < 0.25:
        k = rng.random()
        if k < 0.35 and w in leaves:
            return rng.choice(leaves[w])
        c = rng.choice([0, 1, 2, w - 1, 15, 16, 31, 32, 63, 64, 0x1f, 0x3f, 0xfff, 0xfc0, 0xffffffffffffffe0, rng.getrandbits(64)])
        return const(w, c)
    op = rng.choice(['add', 'sub', 'mul', 'and', 'or', 'xor', 'shl', 'lshr', 'neg', 'not', 'extract', 'concat', 'zext', 'ite', 'and_mask'])
    if op in ('add', 'sub', 'mul', 'and', 'or', 'xor', 'shl', 'lshr'):
        a = child()
        b = child()
        if op in ('shl', 'lshr'):
            b = const(w, rng.randrange(w + 2))
        f = {'add': S.add, 'sub': S.sub, 'mul': S.mul, 'and': S.band, 'or': S.bor, 'xor': S.bxor, 'shl': S.shl, 'lshr': S.lshr}[op]
        return checked(f(a, b), raw(op, w, a, b))
    if op == 'and_mask':
        a = child()
        j = rng.randrange(1, min(w, 13))
        m = const(w, -(1 << j) if rng.random() < 0.5 else (1 << j) - 1)
        return checked(S.band(a, m), raw('and', w, a, m))
    if op in ('neg', 'not'):
        a = child()
        return checked((S.neg if op == 'neg' else S.bnot)(a), raw(op, w, a))
    if op == 'extract' and w < 64:
        src = rng.choice([x for x in (8, 32, 64) if x >= w])
        a = child(src)
        lo = rng.randrange(src - w + 1)
        return checked(S.extract(a, lo + w - 1, lo), raw('extract', w, a, lo + w - 1, lo))
    if op == 'concat' and w >= 16:
        w1 = rng.choice([x for x in (8, 32) if x < w] or [w // 2])
        a = child(w - w1)
        b = child(w1)
        return checked(S.concat(a, b), raw('concat', w, a, b))
    if op == 'zext' and w > 8:
        src = rng.choice([x for x in (8, 32) if x < w])
        a = child(src)
        return checked(S.zext(a, w), raw('zext', w, a))
    if op == 'ite':
        a = child()
        b = child()
        x = child()
        y = child()
        cmp = rng.choice([(S.ult, 'ult'), (S.eq, 'eq'), (S.ule, 'ule'), (S.slt, 'slt'), (S.sle, 'sle')])
        test = checked(cmp[0](x, y), raw(cmp[1], S.BOOL, x, y))
        return checked(S.ite(test, a, b), raw('ite', w, test, a, b))
    return child()


def difference(solver, folded, original, free_base):
    diff = raw('not_b', S.BOOL, raw('eq', S.BOOL, folded, original))
    # With a free base Z3 can normalize arithmetic before splitting it into
    # bits. Only unsat transfers to the aligned base. Retry every other result.
    broad, = S.replace([diff], free_base)
    if broad is not diff and solver.check(broad) == 'unsat':
        return 'unsat'
    return solver.check(diff, keep=True)


def outside(term, interval):
    # S.slt consults S.interval and would fold the very bounds under test.
    lo, hi = interval
    return raw('or_b', S.BOOL, raw('slt', S.BOOL, term, const(term.w, lo)), raw('slt', S.BOOL, const(term.w, hi), term))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--n', type=int, default=3000)
    ap.add_argument('--seed', type=int, default=1)
    args = ap.parse_args()
    rng = random.Random(args.seed)
    base = S.concat(var('b_hi', 58), const(6, 0))
    free_base = {base.id: var('any_base', 64)}
    leaves = {64: [var('x', 64), var('y', 64), base, S.add(base, const(64, 37)), S.add(base, var('k', 64))], 32: [var('u', 32)], 8: [var('c', 8)]}
    # Check the term rewrites with Z3 even on hosts that also have Bitwuzla.
    S.INCREMENTAL = True
    S.TIMEOUT = int(os.environ.get('PROVE_TIMEOUT', '20'))
    solver = S.Solver()
    bad = undecided = bounded = rewrites = 0
    for k in range(args.n):
        w = rng.choice([64, 64, 32, 8])
        steps = []
        f = gen(rng, w, 4, leaves, steps)
        iv = S.interval(f)
        if iv is not None and w > 1:
            bounded += 1
            res = solver.check(outside(f, iv), keep=True)
            if res == 'sat':
                bad += 1
                print('OUTSIDE ITS INTERVAL [%d, %d] (case %d, %d bits): %s' % (iv[0], iv[1], k, w, ' '.join(solver.values([f]).split())))
            elif res == 'unknown':
                undecided += 1
        for folded, original in steps:
            rewrites += 1
            res = difference(solver, folded, original, free_base)
            if res == 'sat':
                bad += 1
                values = ' '.join(solver.values([folded, original]).split())
                print('DIFFERENT (case %d, %s): %s' % (k, original.op, values))
            elif res == 'unknown':
                undecided += 1
    solver.close()
    ok = not (bad or undecided)
    print('%d random expressions (%d with an interval), %d rewrites: %s, %d undecided' % (
        args.n, bounded, rewrites, 'the folding and the intervals agree with z3' if ok else '%d differ' % bad, undecided))
    sys.exit(0 if ok else 1)


if __name__ == '__main__':
    main()
