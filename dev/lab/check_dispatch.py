#!/usr/bin/env python3
"""Compare the assembled dispatch table to the model without calling foreign ISA kernels."""
import argparse
from bisect import bisect_left
import shutil
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'dev'))
import elf
import rules

PUBLIC = ('memcpy', 'memmove', 'memset', 'memcmp', 'strlen', 'strcpy', 'strcat', 'strcmp', 'strspn', 'strcspn', 'memchr', 'strnlen')
NAME_SIZE = 32
# Extra (cut, slot) pairs follow the public table in the probe's output.
EXTRA = (('copy_no', 2), ('copy_of', 2), ('copy_of', 3), ('fill', 2))


def table_layout(src):
    fields = [*src.slots]
    fields += [f'{fam}.{i}' for fam in rules.FAMILIES for i in range(rules.STR_REGIMES)]
    fields += [f'{fam}_cut.{i}' for fam in rules.FAMILIES for i in range(rules.STR_CUTS)]
    fields += src.params
    return {name: i for i, name in enumerate(fields)}


def symbol_of(bundle, slot, fn):
    if slot in PUBLIC:
        return f'{bundle}.{fn}'
    return 'jcc.' + fn[:-4] if fn.endswith('_jcc') else fn


def check(obj, probe, src, model, bundles, picker):
    caches = (
        (14, 17, 21, 19),
        (15, 18, 24, 20),
        (15, 19, 23, 20),
        (16, 20, 24, 21),
        (16, 20, 27, 23),
        (15, 21, 23, 21),
        (16, 21, 26, 22),
        (15, 22, 27, 23),
    )
    hosts = [dict(bits=b, l1_log2=l1, l2_log2=l2, l3_log2=l3, l3_share_log2=l3s)
             for b in rules.valid_cpu_bitsets() for l1, l2, l3, l3s in caches]
    facts = b''.join(
        struct.pack('<5I', sum(src.bits[b] for b in h['bits']), h['l1_log2'], h['l2_log2'], h['l3_log2'], h['l3_share_log2'])
        for h in hosts
    )
    data = subprocess.check_output([probe], input=facts)
    symbols = {s.name: s.value for s in elf.read(obj).symbols if s.type == 'STT_FUNC'}
    text = struct.unpack_from('<Q', data)[0] - symbols['str_memcpy']
    names = {}
    for name, value in symbols.items():
        names.setdefault(text + value, []).append(name)
    offsets = table_layout(src)
    rows = struct.iter_unpack(f'<{NAME_SIZE}s{len(offsets) + 2 * len(EXTRA)}Q', data[8:])
    for host, (raw, *words) in zip(hosts, rows, strict=True):
        bundle = raw.rstrip(b'\0').decode()
        expected = bundles[int(picker.predict(host))]['name']
        if bundle != expected:
            raise ValueError(f'{host}: bundle {bundle}, expected {expected}')
        pred = rules.predict_host(src, model, host)
        for slot in src.slots:
            actual_ptr = words[offsets[slot]]
            want = symbol_of(bundle, slot, pred[slot])
            if want not in symbols or actual_ptr != text + symbols[want]:
                actual = names.get(actual_ptr, hex(actual_ptr))
                raise ValueError(f'{host}: {slot} expected {want}, found {actual}')
        for param in src.params:
            actual = words[offsets[param]]
            exp = pred[param]
            want = (1 << 64) - 1 if exp == 'SIZE_MAX' else int(exp)
            if actual != want:
                raise ValueError(f'{host}: {param} expected {want}, found {actual}')
        regimes = rules.predict_regimes(src, model, host)
        for fam in rules.FAMILIES:
            exp_fns, exp_cuts = regimes[fam]
            got_ptrs = [words[offsets[f'{fam}.{i}']] for i in range(rules.STR_REGIMES)]
            got_cuts = [words[offsets[f'{fam}_cut.{i}']] for i in range(rules.STR_CUTS)]
            exp_syms = [symbol_of(bundle, fam, f) for f in exp_fns]
            if any(s not in symbols for s in exp_syms) or got_ptrs != [text + symbols[s] for s in exp_syms] or got_cuts != exp_cuts:
                got_fns = [names.get(p, hex(p)) for p in got_ptrs]
                raise ValueError(f'{host}: {fam} expected fns={exp_syms} cuts={exp_cuts}, found fns={got_fns} cuts={got_cuts}')
            _, gen_lo, _ = model['family_meta'][fam]
            for i, (family, _) in enumerate(EXTRA):
                if family == fam:
                    pos = len(offsets) + 2 * i
                    got_cuts.append(words[pos])
                    got_ptrs.append(words[pos + 1])
            if got_cuts != sorted(got_cuts):
                raise ValueError(f'{host}: {fam} unordered size limits {got_cuts}')
            for k in range(gen_lo, 64):
                exp_k = symbol_of(bundle, fam, pred[f'{fam}.{k}'])
                hi_n = (1 << 64) - 1 if k == 63 else (1 << (k + 1))
                for n in ((1 << k) + 1, hi_n):
                    got_ptr = got_ptrs[bisect_left(got_cuts, n)]
                    if exp_k not in symbols or got_ptr != text + symbols[exp_k]:
                        got = names.get(got_ptr, hex(got_ptr))
                        raise ValueError(f'{host}: {fam} at k={k} n={n} expected {exp_k}, got {got}')
    print(f'checked {len(hosts)} CPU and cache combinations ({len(bundles)} bundles, {rules.STR_REGIMES} public slots per family)')


def host_headers():
    cc = shutil.which('cc')
    if not cc:
        return False
    test = subprocess.run([cc, '-fsyntax-only', '-x', 'c', '-'], input=b'#include <stdio.h>\n#include <stdint.h>\n',
                          stderr=subprocess.DEVNULL)
    return test.returncode == 0


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--sysroot', help='use the static lab sysroot instead of the host C compiler and libc')
    args = ap.parse_args()
    deps = ['libstr']
    if not args.sysroot and not host_headers():
        deps.append('lab_sysroot')
        args.sysroot = ROOT / '.build/lab/sysroot'
    subprocess.run([ROOT / 'build', *deps], cwd=ROOT, check=True)
    src, _, _, model, bundles, picker = rules.decide(ROOT)
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp)
        obj, probe = out / 'libstr.o', out / 'probe'
        extra = [name for fam, i in EXTRA for name in (f'{fam}_cut_{i}', f'{fam}_slot_{i + 1}')]
        subprocess.run(['objcopy', '--globalize-symbol=dispatch_facts', '--globalize-symbol=chosen_cfg',
                        *(f'--globalize-symbol={name}' for name in extra),
                        ROOT / '.build/libstr.o', obj], check=True)
        source = Path(__file__).with_suffix('.c')
        if args.sysroot:
            import lab
            lab.link_static(lab.resolve_sysroot(args.sysroot), probe, source, obj, [])
        else:
            subprocess.run(['cc', source, obj, '-o', probe], check=True)
        check(obj, probe, src, model, bundles, picker)


if __name__ == '__main__':
    main()
