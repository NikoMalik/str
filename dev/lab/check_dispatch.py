#!/usr/bin/env python3
"""Compare the compiled dispatch table to the model without calling foreign ISA kernels."""
import argparse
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
from opt.lang import parse_file
from opt.library import Config, slot_target


def check(obj, probe, table, src, model, bundles, picker):
    caches = (
        (14, 17, 21, 19),
        (15, 18, 24, 20),
        (15, 19, 23, 20),
        (16, 20, 24, 21),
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
    names = {text + value: name for name, value in symbols.items()}
    offsets = {name: off for name, _, off in table.fields}
    rows = struct.iter_unpack(f'<I{table.size // 8}Q', data[8:])
    for host, (idx, *words) in zip(hosts, rows, strict=True):
        if idx != int(picker.predict(host)):
            raise ValueError(f'{host}: unexpected bundle index {idx}')
        config = Config(bundles[idx]['name'], (), rules.predict_host(src, model, host))
        for slot, expected in config.slots.items():
            field, _, k = slot.partition('.')
            actual = words[offsets[field] // 8 + int(k or 0)]
            if slot in src.params:
                expected = (1 << 64) - 1 if expected == 'SIZE_MAX' else int(expected)
            else:
                actual = names.get(actual, hex(actual))
                expected = slot_target(config, slot)
            if actual != expected:
                raise ValueError(f'{host}: {slot} expected {expected}, found {actual}')
    print(f'checked {len(hosts)} CPU and cache combinations, {len(config.slots)} decisions each')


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
    deps = ['configs']
    if not args.sysroot and not host_headers():
        deps.append('lab_sysroot')
        args.sysroot = ROOT / '.build/lab/sysroot'
    subprocess.run([ROOT / 'build', *deps], cwd=ROOT, check=True)
    src, _, _, model, bundles, picker = rules.decide(ROOT)
    records = parse_file(ROOT / 'common.sk').records
    flags = ['-DSTR_TEST', f'-DBUNDLE_SIZE={records["str_bundle"].size}', f'-DBUNDLE_COUNT={len(bundles)}']
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp)
        archive, probe = out / 'libstr.a', out / 'probe'
        source = Path(__file__).with_suffix('.c')
        subprocess.run([sys.executable, ROOT / 'dev/strcc.py', ROOT, '-D', 'STR_TEST', '-I', ROOT / '.build/configs.sk',
                        '--out', out, '-o', archive], check=True)
        if args.sysroot:
            import lab
            lab.link_static(lab.resolve_sysroot(args.sysroot), probe, source, archive, flags)
        else:
            subprocess.run(['cc', *flags, source, archive, '-o', probe], check=True)
        check(out / 'libstr.o', probe, records['str_table'], src, model, bundles, picker)


if __name__ == '__main__':
    main()
