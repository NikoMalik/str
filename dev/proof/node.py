#!/usr/bin/env python3
import argparse
import hashlib
import json
import os
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
import layout


def table_slots():
    out = []
    for fn, offset, _, count, function in layout.TABLE:
        if function:
            assert offset == 8 * len(out)
            out.extend([fn] * count)
    return out


def slot_implementations(img, slot):
    import targets

    offset = next(off for name, off, _, _, _ in layout.BUNDLE if name == slot)
    size = img.object_sizes['str_bundles']
    if size != len(targets.CONFIGS) * layout.BUNDLE_SIZE:
        raise ValueError('str_bundles does not match the str_bundle layout')
    for i, config in enumerate(targets.CONFIGS):
        at = img.symbols['str_bundles'] + i * layout.BUNDLE_SIZE + offset
        target = int.from_bytes(bytes(img.byte(at + j) for j in range(8)), 'little')
        # Several bundles may share code. The ELF reverse lookup has only
        # one name per address, but each proof uses its own bundle's name.
        alias = targets.FUNCS.get(slot, {}).get(config)
        yield alias if alias and img.symbols.get(alias) == target else img.names[target]


def slot_at(img, addr, mnemonic='jmp'):
    j = img.decode(addr)
    o = j['ops'][0] if j['ops'] else None
    if j['mnemonic'] != mnemonic or o is None or o['kind'] != 'Memory':
        return None
    if j.get('lock') or j.get('notrack'):
        return None
    mem = o['mem']
    if not mem.get('rip_rel') or mem.get('seg') or mem.get('size') != 8:
        return None
    k, r = divmod(j['offset'] + j['len'] + o['mem']['disp'] - img.symbols['str_table'], 8)
    return k if r == 0 else None


def entry_slot(img, addr):
    k = slot_at(img, addr)
    if k is not None:
        return k
    # Short entry paths (e.g. str_memcpy up to 64 bytes) handle small
    # inputs inline and tail-jump through one str_table slot for larger ones.
    seen, found, todo = set(), set(), [addr]
    while todo and len(seen) < 128:
        pc = todo.pop()
        if pc in seen:
            continue
        seen.add(pc)
        k = slot_at(img, pc)
        if k is not None:
            found.add(k)
            continue
        j = img.decode(pc)
        flow = j['flow']
        if flow == 'Next':
            todo.append(pc + j['len'])
        elif flow == 'ConditionalBranch':
            todo.append(pc + j['len'])
            if j.get('branch_target') is not None:
                todo.append(j['branch_target'])
        elif flow == 'UnconditionalBranch' and j.get('branch_target') is not None:
            todo.append(j['branch_target'])
    return next(iter(found)) if len(found) == 1 else None


def derived_requirements(img, spec, func):
    import prove
    import targets
    slots = table_slots()
    entry = img.symbols[func]
    callees = prove.contract_callees(spec, img, entry)
    if spec in ('bcmp', 'bzero', 'explicit_bzero'):
        # A direct jump through the table bypasses the primitive's entry.
        slot, = targets.DERIVED_DEPS[spec]
        k = entry_slot(img, entry)
        if k is None or not 0 <= k < len(slots) or slots[k] != slot:
            raise ValueError(f'{func}: expected the {slot} slot')
        callees.add(img.symbols['str_' + slot])
    for t in callees:
        n = img.names.get(t, hex(t))
        if spec == 'mempcpy' and n == 'copy_ob_loop_evex512':
            yield n, 'copy_no'
            continue
        k = entry_slot(img, t)
        if k is None or not 0 <= k < len(slots) or n != 'str_' + slots[k]:
            raise ValueError('%s: not the jump through its slot' % n)
        for impl in slot_implementations(img, slots[k]):
            for requirement in targets.SLOT_SPECS.get(slots[k], (slots[k],)):
                yield impl, requirement
    if spec == 'mempcpy':
        for impl in sorted(set(targets.FUNCS['copy_no'].values())):
            if img.symbols[impl] not in callees:
                yield impl, 'copy_no'


def derived_callees(img, spec, func, callees):
    results = (result_of(o) for o in callees)
    proved = {(r['func'], r['spec']) for r in results if complete(r)}
    return ['%s by %s' % pair for pair in derived_requirements(img, spec, func) if pair not in proved]


def result_of(path):
    for line in Path(path).read_text().splitlines():
        if line.startswith('RESULT '):
            return json.loads(line[7:])
    return None


def complete(r):
    """A bounded run, a path prefix or just one of several classes cannot supply a contract."""
    return (r and r.get('result') == 'proved' and r.get('max') == 'induct' and not r.get('prefix')
            and (r.get('classes') == 1 or 'align' not in r))


def prover_digest():
    h = hashlib.sha256()
    for p in sorted(HERE.glob('*.py')) + [HERE.parent / n for n in ('x86.py', 'elf.py', 'layout.py')]:
        h.update(str(p.relative_to(ROOT)).encode() + b'\0' + p.read_bytes() + b'\0')
    return h.hexdigest()


def cert_path(img, args, lo):
    if os.environ.get('STR_PROOF_CACHE', '1') == '0':
        return None
    import run
    key = [run.proof_key(img, args.spec, args.func), args.classes or 1, args.align, args.setmax, lo, prover_digest()]
    key = hashlib.sha256(json.dumps(key, default=str).encode()).hexdigest()
    return Path(os.environ.get('STR_PROOF_CERTS') or Path.home() / 'proof-cache' / 'certs') / key[:2] / (key + '.json')


def write(out, r, text=''):
    Path(out).parent.mkdir(parents=True, exist_ok=True)
    Path(out).write_text(text + 'RESULT ' + json.dumps(r) + '\n')


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--elf', required=True)
    ap.add_argument('--spec', required=True)
    ap.add_argument('--func', required=True)
    ap.add_argument('--out', required=True)
    ap.add_argument('--bin', help='the directory with z3 and bitwuzla')
    ap.add_argument('--classes', type=int)
    ap.add_argument('--align', type=int, default=0)
    ap.add_argument('--setmax', type=int, help='strspn and strcspn: the short spec\'s longest set (prove.py --setmax)')
    ap.add_argument('--of', nargs='+', default=[], help="the classes' outputs, or the other copy's")
    ap.add_argument('--same-as', help='the copy whose code this one has')
    ap.add_argument('--callee', nargs='+', default=[], help='the outputs of the proofs of the callees the spec takes by contract')
    args = ap.parse_args()
    import machine as X
    import prove
    import run
    import targets
    img = X.Image(args.elf)

    if not args.of and args.spec in targets.DERIVED:
        missing = derived_callees(img, args.spec, args.func, args.callee)
        if missing:
            sys.exit('%s: callees without a proof among the dependencies: %s' % (args.func, ', '.join(missing)))
    elif not args.of or args.same_as:
        proved = set()
        for o in args.callee:
            r = result_of(o)
            if complete(r) and r['func'] in img.symbols:
                proved.add(img.symbols[r['func']])
        names = {a: n for n, a in img.symbols.items()}
        need = prove.contract_callees(args.spec, img, img.symbols[args.func])
        missing = [names.get(t, hex(t)) for t in need if t not in proved]
        if missing:
            sys.exit('%s: callees without a proof among the dependencies: %s' % (args.func, ', '.join(missing)))

    if args.same_as:
        if run.proof_key(img, args.spec, args.func) != run.proof_key(img, args.spec, args.same_as):
            sys.exit('%s: code or contract differs from %s' % (args.func, args.same_as))
        r = result_of(args.of[0])
        if not complete(r) or (r['func'], r['spec']) != (args.same_as, args.spec):
            sys.exit('%s: %s is not proved' % (args.func, args.same_as))
        write(args.out, {**r, 'func': args.func, 'same_as': args.same_as}, 'the code of %s, proved with it\n' % args.same_as)
        return

    if args.of:
        rs = [result_of(o) for o in args.of]
        bad = [o for o, r in zip(args.of, rs) if not r or r.get('result') != 'proved' or r.get('max') != 'induct'
               or r.get('prefix') or r.get('setmax') != (args.setmax or prove.SETMAX)
               or (r['func'], r['spec'], r['classes']) != (args.func, args.spec, len(rs))]
        if not bad and {r['align'] for r in rs} != set(range(len(rs))):
            sys.exit('%s: duplicate or missing alignment classes' % args.func)
        if bad:
            sys.exit('%s: classes not proved: %s' % (args.func, ', '.join(bad)))
        write(args.out, {'func': args.func, 'spec': args.spec, 'classes': len(rs), 'result': 'proved',
                         'max': 'induct', 'setmax': args.setmax or prove.SETMAX,
                         'paths': sum(r['paths'] for r in rs), 'obligations': sum(r['obligations'] for r in rs),
                         'seconds': round(sum(r['seconds'] for r in rs), 1)})
        return

    lo = targets.KERNEL_LO.get(args.func.removeprefix('jcc.'))
    cert = cert_path(img, args, lo)
    if cert is not None and cert.is_file():
        r = {**json.loads(cert.read_text()), 'func': args.func}
        write(args.out, r, 'the certificate %s, proved with the same code\n' % cert.stem[:16])
        print('%s %s class %s/%s: %s (certificate)' % (args.spec, args.func, args.align, args.classes or 1, r['result']), flush=True)
        return

    env = dict(os.environ, PROVE_TIMEOUT=os.environ.get('STR_PROOF_TIMEOUT', '1800'), PROVE_MEMORY=os.environ.get('STR_PROOF_MEMORY', '3000'))
    status = Path.home() / 'proof-status'
    try:
        status.mkdir(exist_ok=True)
        env['PROVE_STATUS'] = str(status)
    except OSError:
        pass
    if os.environ.get('STR_PROOF_CACHE', '1') != '0':
        try:
            cache = Path.home() / 'proof-cache'
            cache.mkdir(exist_ok=True)
            env['PROVE_CACHE'] = str(cache)
        except OSError:
            pass
    if args.bin:
        env['PATH'] = str(Path(args.bin).resolve()) + os.pathsep + env.get('PATH', '')
        if (Path(args.bin) / 'bitwuzla').exists():
            env['PROVE_BITWUZLA'] = str((Path(args.bin) / 'bitwuzla').resolve())
    cmd = [sys.executable, str(HERE / 'prove.py'), '--elf', args.elf, '--func', args.func, '--spec', args.spec, '--induct',
           '--classes', str(args.classes or 1), '--align', str(args.align), '--workers', os.environ.get('STR_PROOF_WORKERS', '1')] + \
        (['--setmax', str(args.setmax)] if args.setmax else [])
    if lo is not None:
        cmd += ['--class-lo', str(lo)]
    limit = int(os.environ.get('STR_PROOF_NODE_TIMEOUT') or 0) or None
    p = subprocess.Popen(cmd, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    try:
        out = p.communicate(timeout=limit)[0]
    except subprocess.TimeoutExpired:
        p.terminate()
        out = p.communicate()[0] + '\nkilled after %d s' % limit
    lines = out.splitlines()
    r = next((json.loads(x[7:]) for x in lines if x.startswith('RESULT ')), None)
    tail = '\n'.join(x for x in lines[-20:] if not x.startswith('RESULT ')) + '\n'
    if r is None:
        r = {'func': args.func, 'spec': args.spec, 'classes': args.classes or 1, 'align': args.align, 'result': 'error',
             'detail': (lines[-1] if lines else 'rc=%d' % p.returncode)}
    write(args.out, r, tail)
    if cert is not None and r['result'] == 'proved':
        try:
            cert.parent.mkdir(parents=True, exist_ok=True)
            tmp = cert.with_name('.%s.%d' % (cert.name, os.getpid()))
            tmp.write_text(json.dumps(r) + '\n')
            os.replace(tmp, cert)
        except OSError:
            pass
    print('%s %s class %s/%s: %s' % (args.spec, args.func, args.align, args.classes or 1, r['result']), flush=True)
    if r['result'] != 'proved':
        sys.exit('%s %s class %s/%s: %s' % (args.spec, args.func, args.align, args.classes or 1, r.get('detail', '')[:300]))


if __name__ == '__main__':
    main()
