#!/usr/bin/env python3
"""Record real dynamic programs inside the hermetic Arch chroot ($(B)/lab/arch)
via LD_PRELOAD=record.so and pack a compact, deterministic real-program call
trace (real_calls.bin.xz) preserving real call mix, bursts, alignments,
overlaps, page-level locality, mismatch/match offsets, and delimiter sets.
"""
import argparse
import collections
import lzma
import shutil
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
BUILD = ROOT / '.build' / 'lab'
DEFAULT_TRACES = BUILD / 'traces'
DEFAULT_OUT = HERE / 'real_calls.bin.xz'

sys.path.insert(0, str(HERE))
import lab

OPS = ['memcpy', 'memmove', 'memmove_overlap', 'memset', 'memcmp', 'strlen', 'strcpy', 'strcat', 'strcmp', 'strspn', 'strcspn', 'memchr', 'strnlen',
       'strstr', 'memmem', 'strpbrk', 'strlcpy', 'mempcpy', 'strlcat', 'strncat', 'strsep', 'strtok', 'strtok_r', 'bcmp', 'bzero', 'bcopy']

REC_FMT = '<BBHIIIQQ32s'
REC_SZ = struct.calcsize(REC_FMT)

# Compact packed format: op(B), flags(B), slen(B), pad(B), n(I), k(I), m(I), dst_id(I), src_id(I), dst_off(H), src_off(H), sample(16s)
PACK_FMT = '<BBBBIIIIIHH16s'
PACK_SZ = struct.calcsize(PACK_FMT)


def build_record_so(sysroot, out_so):
    sysroot_dir = lab.resolve_sysroot(str(sysroot) if sysroot else '')
    out_so = Path(out_so)
    out_so.parent.mkdir(parents=True, exist_ok=True)
    cmd = [
        lab.clang(), '-O2', '-shared', '-fPIC', '-std=gnu11',
        '-fno-builtin', '-fno-stack-protector', '-Wall', '-Wextra', '-Wno-unused-parameter',
        '-nostdinc',
        '-isystem', str(lab.clang_includes()),
        '-isystem', str(sysroot_dir / 'usr' / 'include'),
        '-nostdlib', '-fuse-ld=lld',
        str(HERE / 'record.c'),
        str(sysroot_dir / 'usr' / 'lib' / 'libc.so.6'),
        '-o', str(out_so),
    ]
    subprocess.run(cmd, check=True)
    return out_so


def record_all(chroot_dir, arch_exec, record_so, traces_dir):
    traces_dir = Path(traces_dir)
    if traces_dir.exists():
        shutil.rmtree(traces_dir)
    traces_dir.mkdir(parents=True, exist_ok=True)
    work = Path(tempfile.mkdtemp(prefix='.trace_inputs.', dir=str(traces_dir.parent)))
    try:
        # 1. sqlite3 corpus
        sql_lines = [
            'CREATE TABLE t(id INTEGER PRIMARY KEY, name TEXT, path TEXT, body TEXT, val INTEGER);',
            'BEGIN;',
        ]
        for i in range(12000):
            body = 'abcdef0123456789' * ((i % 20) + 1)
            sql_lines.append(f"INSERT INTO t VALUES({i}, 'sym_{i:06d}_name', '/src/mod_{i % 97}/file_{i % 313}.c', '{body}', {(i * 7919) % 10000});")
        sql_lines += [
            'COMMIT;',
            'CREATE INDEX idx_name ON t(name);',
            'CREATE INDEX idx_path ON t(path);',
            "SELECT count(*) FROM t WHERE name LIKE 'sym_00%' AND body LIKE '%4567%';",
            'SELECT a.id, b.name FROM t a JOIN t b ON a.val = b.val WHERE a.id < 500 ORDER BY b.path, a.name LIMIT 100;',
        ]
        sql_in = work / 'sql.in'
        sql_in.write_text('\n'.join(sql_lines) + '\n')

        # 2. XML corpus
        xml_lines = ['<?xml version="1.0" encoding="UTF-8"?><root>']
        for i in range(8000):
            desc = 'The quick brown fox jumps over the lazy dog. ' * ((i % 5) + 1)
            xml_lines.append(f'  <entry id="{i}" kind="mod_{i % 37}" tag="alpha_{i % 101}"><name>function_name_{i:05d}</name><desc>{desc}</desc></entry>')
        xml_lines.append('</root>')
        (traces_dir / 'doc.xml').write_text('\n'.join(xml_lines) + '\n')

        # 3. Text corpus for sort and brotli/zstd
        txt_lines = [f'/pkg/mod_{(i * 37) % 521}/sub_{(i * 91) % 1024}/symbol_{(i * 7919) % 65536:05d}.sk\t{i}' for i in range(30000)]
        corpus_txt = '\n'.join(txt_lines) + '\n'
        (traces_dir / 'corpus.txt').write_text(corpus_txt)
        (traces_dir / 'big.txt').write_text(corpus_txt * 6)

        # 4. Bash script
        (traces_dir / 'trace.sh').write_text(r'''
LC_ALL=C
declare -A seen
total=0
for ((i=0; i<8000; i++)); do
    p="/usr/local/lib/module_$((i % 64))/entry_${i}_alpha_beta.so"
    d="${p%/*}"
    b="${p##*/}"
    r="${b//_/-}"
    seen["$((i % 128))"]="$r"
    ((total += ${#d} + ${#r}))
done
printf '%d\n' "$total"
''')

        def run_traced(rec_name, argv, stdin_file=None):
            cmd = [
                str(arch_exec), '--root', str(chroot_dir), '--work', str(traces_dir),
                '--preload', str(record_so),
                '--env', f'STR_TRACE_OUT=/work/{rec_name}',
                '--', *argv,
            ]
            fin = open(stdin_file, 'rb') if stdin_file else subprocess.DEVNULL
            try:
                subprocess.run(cmd, stdin=fin, stdout=subprocess.DEVNULL, check=True)
            finally:
                if fin is not subprocess.DEVNULL:
                    fin.close()

        run_traced('sqlite3.rec', ['/usr/bin/sqlite3', ':memory:'], stdin_file=sql_in)
        run_traced('xmllint.rec', ['/usr/bin/xmllint', '--noout', '/work/doc.xml'])
        run_traced('sort.rec', ['/usr/bin/sort', '/work/corpus.txt'])
        run_traced('bash.rec', ['/usr/bin/bash', '/work/trace.sh'])
        run_traced('find.rec', ['/usr/bin/find', '/usr', '-name', '*.so*'])
        run_traced('brotli.rec', ['/usr/bin/brotli', '-q', '3', '-f', '/work/big.txt', '-o', '/work/big.br'])
        run_traced('brotli.rec', ['/usr/bin/brotli', '-d', '-f', '/work/big.br', '-o', '/work/big.out'])
        run_traced('zstd.rec', ['/usr/bin/zstd', '-q', '-f', '-1', '/work/big.txt', '-o', '/work/big.zst'])
        run_traced('zstd.rec', ['/usr/bin/zstd', '-q', '-f', '-d', '/work/big.zst', '-o', '/work/big.out2'])

        for temp_name in ('doc.xml', 'corpus.txt', 'big.txt', 'trace.sh', 'big.br', 'big.out', 'big.zst', 'big.out2'):
            (traces_dir / temp_name).unlink(missing_ok=True)
    finally:
        shutil.rmtree(work, ignore_errors=True)


def sample_windows(path, target_calls, window=4096):
    data = path.read_bytes()
    nrec = len(data) // REC_SZ
    if nrec == 0:
        return []
    recs = [struct.unpack_from(REC_FMT, data, i * REC_SZ) for i in range(nrec)]
    keep = []
    for r in recs:
        op, flags, slen, n, k, m, dst, src, samp = r
        if op >= len(OPS):
            continue
        if op in (13, 14):
            if k == 0 or k > 15 or n > 4096:
                continue
        if op in (9, 10, 15):
            if k == 0 or k > 15 or n > 4096:
                continue
        if op in (4, 5, 6, 7, 8, 12, 19) and n > 4096:
            continue
        if op == 11 and n > 1 << 20:
            continue
        if n > (4 << 20):
            continue
        keep.append(r)
    if len(keep) <= target_calls:
        return keep
    nwin = max(1, target_calls // window)
    step = max(window, (len(keep) - window) // max(1, nwin - 1)) if nwin > 1 else 0
    out = []
    for w in range(nwin):
        start = min(len(keep) - window, w * step)
        out.extend(keep[start:start + window])
    return out[:target_calls]


def compact_program(recs, base_id):
    """Compact raw virtual page numbers into small dense IDs per program while
    preserving exact 4 KiB page offsets, page identity, and overlap deltas."""
    page_map = {}
    next_id = base_id
    packed = []
    for op, flags, slen, n, k, m, dst, src, samp in recs:
        def page_id(addr):
            nonlocal next_id
            if not addr:
                return 0
            p = addr >> 12
            pid = page_map.get(p)
            if pid is None:
                pid = next_id
                page_map[p] = pid
                next_id += 1
            return pid

        if op == 2:
            delta = dst - src
            if delta == 0 or abs(delta) >= n or n <= 1:
                continue
            neg = 1 if delta < 0 else 0
            m_enc = (abs(delta) & 0x7fffffff) | (neg << 31)
            dp = page_id(min(dst, src))
            packed.append(struct.pack(PACK_FMT, op, flags, min(slen, 16), 0, n, k, m_enc, dp, dp,
                                      dst & 4095, src & 4095, samp[:16]))
        else:
            dp = page_id(dst)
            sp = page_id(src)
            packed.append(struct.pack(PACK_FMT, op, flags, min(slen, 16), 0, n, k, m, dp, sp,
                                      dst & 4095, src & 4095, samp[:16]))
    return packed, next_id


def pack_traces(traces_dir, out_path):
    traces_dir = Path(traces_dir)
    out_path = Path(out_path)
    plan = [
        ('sqlite3.rec', 73728),
        ('bash.rec', 57344),
        ('sort.rec', 40960),
        ('xmllint.rec', 40960),
        ('find.rec', 24576),
        ('brotli.rec', 8192),
        ('zstd.rec', 8192),
    ]
    all_packed = []
    next_id = 1
    cnt = collections.Counter()
    for fname, quota in plan:
        p = traces_dir / fname
        if not p.exists():
            raise SystemExit(f'missing recorded trace {p}')
        recs = sample_windows(p, quota)
        pk, next_id = compact_program(recs, next_id)
        all_packed.extend(pk)
        for r in recs:
            cnt[OPS[r[0]]] += 1
        print('%-14s -> %6d calls (pages so far: %d)' % (fname, len(pk), next_id - 1))

    raw = b'STRR' + struct.pack('<II', 1, len(all_packed)) + b''.join(all_packed)
    comp = lzma.compress(raw, preset=6)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_bytes(comp)
    print('%s: %d calls, %.1f KB raw -> %.1f KB xz' % (out_path, len(all_packed), len(raw) / 1e3, len(comp) / 1e3))
    print('  mix: ' + ', '.join('%s %.1f%%' % (k, v * 100 / len(all_packed)) for k, v in cnt.most_common(12)))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--build-record-so', action='store_true', help='compile record.so and exit')
    ap.add_argument('--sysroot', default='', help='Arch glibc sysroot for --build-record-so')
    ap.add_argument('--record', action='store_true', help='record traces inside Arch chroot before packing')
    ap.add_argument('--chroot', default=str(BUILD / 'arch'), help='Arch chroot directory')
    ap.add_argument('--exec', dest='arch_exec', default=str(BUILD / 'arch_exec'), help='arch_exec chroot launcher')
    ap.add_argument('--record-so', default=str(BUILD / 'record.so'), help='compiled record.so path')
    ap.add_argument('--traces', default=str(DEFAULT_TRACES), help='directory for .rec trace files')
    ap.add_argument('--out', default=str(DEFAULT_OUT), help='output path (default dev/lab/real_calls.bin.xz or --out)')
    args = ap.parse_args()

    if args.build_record_so:
        build_record_so(args.sysroot, args.out)
        return 0
    if args.record:
        record_all(args.chroot, args.arch_exec, args.record_so, args.traces)
    pack_traces(args.traces, args.out)
    return 0


if __name__ == '__main__':
    sys.exit(main())
