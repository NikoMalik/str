#!/usr/bin/env python3
"""Out-of-lab real-program benchmark: stock glibc vs LD_PRELOAD=libstr.so.

Builds a clean release PIC/RELRO libstr.so from libstr.a + preload.c and runs
real dynamically-linked Linux binaries (from ../arch/root via dynlib ld.so)
in paired, interleaved A/B trials at locked CPU frequency with exact SHA-256
output verification.

Usage:
    dev/lab/real_bench.py                 # build libstr.so + run all workloads
    dev/lab/real_bench.py --pairs 20      # more pairs for tighter SE
    dev/lab/real_bench.py --only sqlite3,sort,xmllint
"""
import argparse
import hashlib
import math
import os
import random
import statistics
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
BUILD = ROOT / '.build' / 'lab'
DATA = BUILD / 'real_data'
ARCH_ROOT = ROOT.parent / 'arch' / 'root'
DYNLIB = BUILD / 'dynlib' / 'usr' / 'lib'

sys.path.insert(0, str(HERE))
import lab

EXPORT_SYMS = [
    'memcpy', 'memmove', 'memset', 'memcmp', 'strlen', 'strcpy', 'strcat', 'strcmp',
    'strspn', 'strcspn', 'memchr', 'strnlen',
    'bcmp', 'bcopy', 'bzero', 'explicit_bzero', 'mempcpy', 'strncat', 'strlcpy', 'strlcat',
    'strpbrk', 'strsep', 'strtok_r', 'strtok', 'memmem', 'strstr',
]


def build_so(archive=None, out_so=None, direct_cfg=None):
    if archive is None:
        subprocess.run([str(ROOT / 'build'), 'libstr'], cwd=ROOT, check=True)
        archive = ROOT / '.build' / 'libstr.a'
    if out_so is None:
        out_so = BUILD / ('libstr_direct.so' if direct_cfg else 'libstr.so')
    out_so.parent.mkdir(parents=True, exist_ok=True)
    glibc = lab.unpack_glibc()
    if direct_cfg:
        sys.path.insert(0, str(ROOT / 'dev'))
        from opt.library import PUBLIC, read_configs, slot_target
        from opt.module import Module
        m = Module(ROOT / 'dispatch.sk', 'sse2', None)
        configs, _, _ = read_configs(m)
        cfg = next(c for c in configs if c.name == direct_cfg)
        dmap = {slot: slot_target(cfg, slot) for slot in PUBLIC}
        work = BUILD / 'so_work'
        work.mkdir(parents=True, exist_ok=True)
        subprocess.run(['llvm-ar', 'x', str(archive.resolve())], cwd=work, check=True)
        gobj = work / 'libstr_g.o'
        subprocess.run(['llvm-objcopy', *[a for s in set(dmap.values()) for a in ('--globalize-symbol', s)],
                        str(work / 'libstr.o'), str(gobj)], check=True)
        chk_c = work / 'preload_direct.c'
        chk_c.write_text(f'''
#include <stddef.h>
#include "str_abi.h"
extern void __chk_fail(void) __attribute__((noreturn));
extern void *real_memcpy(void *, const void *, size_t) __asm__("{dmap['memcpy']}");
extern void *real_memmove(void *, const void *, size_t) __asm__("{dmap['memmove']}");
extern void *real_memset(void *, int, size_t) __asm__("{dmap['memset']}");
void *__memcpy_chk(void *d, const void *s, size_t n, size_t dl) {{ if (__builtin_expect(n > dl, 0)) __chk_fail(); return real_memcpy(d, s, n); }}
void *__memmove_chk(void *d, const void *s, size_t n, size_t dl) {{ if (__builtin_expect(n > dl, 0)) __chk_fail(); return real_memmove(d, s, n); }}
void *__memset_chk(void *d, int c, size_t n, size_t dl) {{ if (__builtin_expect(n > dl, 0)) __chk_fail(); return real_memset(d, c, n); }}
void *__mempcpy_chk(void *d, const void *s, size_t n, size_t dl) {{ if (__builtin_expect(n > dl, 0)) __chk_fail(); return str_mempcpy(d, s, n); }}
''')
        derived = [s for s in EXPORT_SYMS if s not in dmap and s != 'bcmp']
        cmd = [
            lab.clang(), '-O2', '-std=gnu11', '-fPIC', '-fno-builtin', '-fno-stack-protector',
            '-Wall', '-Wextra', '-nostdinc',
            '-isystem', str(lab.clang_includes()),
            '-isystem', str(glibc / 'usr' / 'include'),
            '-I', str(HERE),
            '-shared', '-nostdlib', '-fuse-ld=lld',
            '-Wl,-Bsymbolic', '-Wl,-z,relro', '-Wl,-z,now', '-Wl,--allow-shlib-undefined',
            *[f'-Wl,--defsym={k}={v}' for k, v in dmap.items()],
            f'-Wl,--defsym=bcmp={dmap["memcmp"]}',
            *[f'-Wl,--defsym={s}=str_{s}' for s in derived],
            str(chk_c), str(gobj), '-o', str(out_so),
        ]
    else:
        cmd = [
            lab.clang(), '-O2', '-std=gnu11', '-fPIC', '-fno-builtin', '-fno-stack-protector',
            '-Wall', '-Wextra', '-nostdinc',
            '-isystem', str(lab.clang_includes()),
            '-isystem', str(glibc / 'usr' / 'include'),
            '-I', str(HERE),
            '-shared', '-nostdlib', '-fuse-ld=lld',
            '-Wl,-Bsymbolic', '-Wl,-z,relro', '-Wl,-z,now', '-Wl,--allow-shlib-undefined',
            *[f'-Wl,--defsym={s}=str_{s}' for s in EXPORT_SYMS],
            str(HERE / 'preload.c'),
            '-Wl,--whole-archive', str(archive), '-Wl,--no-whole-archive',
            '-o', str(out_so),
        ]
    subprocess.run(cmd, check=True)
    dyn = subprocess.check_output(['llvm-readelf', '-d', str(out_so)], text=True)
    if 'TEXTREL' in dyn:
        raise RuntimeError(f'{out_so} unexpectedly contains TEXTREL!')
    return out_so


def ensure_corpora():
    DATA.mkdir(parents=True, exist_ok=True)
    rng = random.Random(20261213)

    # 1. SQLite script: 80k mixed-length realistic rows, B-tree index, ORDER BY, GROUP BY, LIKE, REPLACE
    sql_path = DATA / 'bench.sql'
    if not sql_path.exists():
        prefixes = [
            '/api/v2/users/', '/srv/storage/objects/', 'com.example.service.auth.',
            'https://cdn.static.internal/assets/2026/', 'metric.cpu.host.',
            'org/kernel/x86/string/simd/', 'session:prod:eu-west-1:',
        ]
        words = ['alpha', 'beta', 'gamma', 'delta', 'epsilon', 'zeta', 'theta', 'omega',
                 'cache', 'index', 'worker', 'stream', 'packet', 'buffer', 'string', 'search',
                 'config', 'dispatch', 'aligned', 'vector', 'scalar', 'branch', 'kernel', 'table']
        lines = [
            'PRAGMA synchronous = OFF;',
            'PRAGMA journal_mode = MEMORY;',
            'CREATE TABLE items (id INTEGER PRIMARY KEY, k TEXT, tag TEXT, payload TEXT);',
            'BEGIN;',
        ]
        for i in range(60000):
            p = prefixes[i % len(prefixes)]
            w1 = words[rng.randrange(len(words))]
            w2 = words[rng.randrange(len(words))]
            w3 = words[rng.randrange(len(words))]
            k = f'{p}{w1}/{w2}_{i % 997:03d}/{w3}_{rng.randrange(100000):05d}'
            tag = f'{w1}-{w2}'
            n_rep = 1 + (i % 5)
            payload = (f'{w1}:{w2}:{w3}:{i};' * n_rep)
            lines.append(f"INSERT INTO items VALUES({i},'{k}','{tag}','{payload}');")
        lines += [
            'COMMIT;',
            'CREATE INDEX idx_k ON items(k);',
            'CREATE INDEX idx_tag ON items(tag);',
            "SELECT count(*), sum(length(k)), sum(length(replace(payload, 'cache', 'CACHE'))) FROM items WHERE k LIKE '%/buffer_%' OR payload LIKE '%vector%';",
            'SELECT tag, count(*) FROM items GROUP BY tag ORDER BY count(*) DESC, tag ASC LIMIT 10;',
            'SELECT substr(k, 1, 24), count(*) FROM items GROUP BY 1 ORDER BY 2 DESC, 1 ASC LIMIT 10;',
            'SELECT id, k FROM items ORDER BY k DESC LIMIT 5;',
        ]
        sql_path.write_text('\n'.join(lines) + '\n')

    # 2. Sort corpus: 220k mixed-length realistic lines with shared prefixes
    sort_path = DATA / 'sort.txt'
    if not sort_path.exists():
        dirs = ['src/core/runtime/', 'src/net/http2/frame/', 'usr/lib/python3/site-packages/',
                'var/log/nginx/access/', 'opt/db/shards/eu-central-1/', 'pkg/compiler/opt/pass/']
        exts = ['.c', '.h', '.py', '.sk', '.json', '.log', '.bin', '.txt']
        toks = ['dispatch', 'memory', 'vector', 'table', 'buffer', 'stream', 'parser', 'token',
                'record', 'worker', 'thread', 'socket', 'header', 'config', 'layout', 'branch']
        out = []
        for i in range(220000):
            d = dirs[rng.randrange(len(dirs))]
            t1 = toks[rng.randrange(len(toks))]
            t2 = toks[rng.randrange(len(toks))]
            e = exts[rng.randrange(len(exts))]
            num = rng.randrange(1000000)
            extra = '' if (i & 3) else f'_{toks[rng.randrange(len(toks))]}_{rng.randrange(9999):04d}'
            out.append(f'{d}{t1}/{t2}_{num:06d}{extra}{e}\n')
        sort_path.write_text(''.join(out))

    # 3. XML corpus: ~14 MB nested realistic XML for xmllint (libxml2) & xmlwf (libexpat)
    xml_path = DATA / 'corpus.xml'
    if not xml_path.exists():
        cats = ['compute', 'storage', 'network', 'security', 'telemetry', 'compiler']
        toks = ['fast', 'aligned', 'branchless', 'vectorized', 'streaming', 'indexed', 'compact', 'robust']
        parts = ['<?xml version="1.0" encoding="UTF-8"?>\n<catalog version="2.4" env="prod">\n']
        for i in range(45000):
            c = cats[i % len(cats)]
            t1 = toks[rng.randrange(len(toks))]
            t2 = toks[rng.randrange(len(toks))]
            parts.append(
                f'  <item id="item-{i:06d}" category="{c}" priority="{i % 5}">\n'
                f'    <name>{c}.{t1}.{t2}.{i % 1024}</name>\n'
                f'    <path>/srv/{c}/{t1}/shard-{i % 64:02d}/entry_{i:06d}.dat</path>\n'
                f'    <desc>Entry {i} with tags {t1} &amp; {t2}, payload=&quot;{t1}-{t2}-{i % 997}&quot;.</desc>\n'
                f'  </item>\n'
            )
        parts.append('</catalog>\n')
        xml_path.write_text(''.join(parts))

    # 4. Bash string-heavy script (pure builtins, zero external forks!)
    sh_path = DATA / 'bench.sh'
    if not sh_path.exists():
        sh_path.write_text(r'''
LC_ALL=C
declare -A map
acc=0
base="/srv/storage/eu-west-1/shard_042/objects/alpha_beta_gamma_delta"
for ((i=0; i<18000; i++)); do
    s="${base}/${i}/item_${i}_cache_vector_string.dat"
    dir="${s%/*}"
    leaf="${s##*/}"
    rep="${leaf//_/-}"
    key="k_$((i % 256))"
    map[$key]="$rep"
    case "$leaf" in
        *cache*vector*) ((acc += ${#dir} + ${#rep})) ;;
        *) ((acc += 1)) ;;
    esac
done
printf '%d %d\n' "$acc" "${#map[@]}"
''')

    # 5. Zstd corpus: ~24 MB compressible mixed text/code (repeat XML + sort)
    zstd_src = DATA / 'corpus.bin'
    zstd_zst = DATA / 'corpus.bin.zst'
    if not zstd_src.exists():
        raw = xml_path.read_bytes() + sort_path.read_bytes()
        zstd_src.write_bytes(raw)
    if not zstd_zst.exists():
        ld = str(DYNLIB / 'ld-linux-x86-64.so.2')
        lp = f'{DYNLIB}:{ARCH_ROOT / "usr" / "lib"}'
        subprocess.run([ld, '--library-path', lp, str(ARCH_ROOT / 'usr/bin/zstd'),
                        '-1', '-T1', '-q', '-f', str(zstd_src), '-o', str(zstd_zst)], check=True)

    # 6. Join corpus: two 180k-line sorted TSV tables
    j1_path = DATA / 'join_a.tsv'
    j2_path = DATA / 'join_b.tsv'
    if not j1_path.exists() or not j2_path.exists():
        a_lines, b_lines = [], []
        for i in range(180000):
            k = f'key_{i:07d}_prefix_segment'
            a_lines.append(f'{k}\tvalA_{i % 997}_{i}\tmeta_{i % 31}\n')
            if i % 3 != 0:
                b_lines.append(f'{k}\tvalB_{i % 503}_{i}\textra_field_{i % 19}\n')
        j1_path.write_text(''.join(a_lines))
        j2_path.write_text(''.join(b_lines))

    return {
        'sql': sql_path, 'sort': sort_path, 'xml': xml_path,
        'sh': sh_path, 'zstd_src': zstd_src, 'zstd_zst': zstd_zst,
        'j1': j1_path, 'j2': j2_path,
    }


def make_workloads(c):
    b = ARCH_ROOT / 'usr' / 'bin'
    return [
        ('sqlite3', [str(b / 'sqlite3'), ':memory:'], c['sql'], None),
        ('sort', [str(b / 'sort'), str(c['sort'])], None, {'LC_ALL': 'C'}),
        ('xmllint', [str(b / 'xmllint'), '--noout', str(c['xml'])], None, {'LC_ALL': 'C'}),
        ('xmlwf', [str(b / 'xmlwf'), str(c['xml'])], None, {'LC_ALL': 'C'}),
        ('bash', [str(b / 'bash'), str(c['sh'])], None, {'LC_ALL': 'C'}),
        ('zstd_c', [str(b / 'zstd'), '-1', '-T1', '-c', str(c['zstd_src'])], None, {'LC_ALL': 'C'}),
        ('zstd_d', [str(b / 'zstd'), '-d', '-T1', '-c', str(c['zstd_zst'])], None, {'LC_ALL': 'C'}),
        ('join', [str(b / 'join'), '-t', '\t', str(c['j1']), str(c['j2'])], None, {'LC_ALL': 'C'}),
    ]


def run_once(argv, stdin_path, extra_env, preload_so, capture_hash=False, cpu=None):
    ld = str(DYNLIB / 'ld-linux-x86-64.so.2')
    lp = f'{DYNLIB}:{ARCH_ROOT / "usr" / "lib"}'
    full_cmd = [ld, '--library-path', lp, *argv]
    env = {'PATH': '/usr/bin:/bin', 'LC_ALL': 'C'}
    if extra_env:
        env.update(extra_env)
    if preload_so is not None:
        env['LD_PRELOAD'] = str(preload_so)

    fin = open(stdin_path, 'rb') if stdin_path is not None else subprocess.DEVNULL
    try:
        if capture_hash:
            p = subprocess.run(full_cmd, stdin=fin, stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=env)
            if p.returncode != 0:
                raise RuntimeError(f'cmd failed rc={p.returncode}: {p.stderr.decode(errors="replace")[:400]}')
            return hashlib.sha256(p.stdout).hexdigest(), len(p.stdout)

        def preexec():
            if cpu is not None:
                os.sched_setaffinity(0, {cpu})

        t0 = time.perf_counter_ns()
        p = subprocess.Popen(full_cmd, stdin=fin, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE,
                             env=env, preexec_fn=preexec)
        _, status, ru = os.wait4(p.pid, 0)
        t1 = time.perf_counter_ns()
        stderr = p.stderr.read()
        p.stderr.close()
        if not os.WIFEXITED(status) or os.WEXITSTATUS(status) != 0:
            raise RuntimeError(f'cmd failed status={status}: {stderr.decode(errors="replace")[:400]}')
        wall_ns = t1 - t0
        cpu_ns = int(round((ru.ru_utime + ru.ru_stime) * 1e9))
        return wall_ns, cpu_ns
    finally:
        if fin is not subprocess.DEVNULL:
            fin.close()


def signflip_p(diffs, n_mc=50000):
    n = len(diffs)
    obs = abs(sum(diffs))
    if n <= 16:
        ge = 0
        total = 1 << n
        for mask in range(total):
            s = 0.0
            for i in range(n):
                s += diffs[i] if (mask & (1 << i)) else -diffs[i]
            if abs(s) >= obs - 1e-12:
                ge += 1
        return ge / total
    rng = random.Random(42)
    ge = 0
    for _ in range(n_mc):
        s = sum(d if rng.getrandbits(1) else -d for d in diffs)
        if abs(s) >= obs - 1e-12:
            ge += 1
    return (ge + 1) / (n_mc + 1)


def pick_quiet_cpu():
    # Default to CPU 2 (same physical core 2 used by lab on local)
    return 2


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--pairs', type=int, default=15, help='paired A/B trials per workload (default 15)')
    ap.add_argument('--only', default='', help='comma-separated subset of workloads')
    ap.add_argument('--cpu', type=int, default=pick_quiet_cpu(), help='CPU core to pin child processes to')
    ap.add_argument('--mode', choices=['direct', 'trampoline'], default='direct',
                    help='direct exports host config kernels directly (parity with glibc IFUNC); trampoline dispatches via str_table')
    ap.add_argument('--config', default='sse42_avx2_avx512_zmm_erms_amd', help='config name for --mode direct')
    ap.add_argument('--no-lock', action='store_true', help='do not lock CPU frequency via freq.py')
    ap.add_argument('--no-build', action='store_true', help='reuse existing .build/lab/libstr*.so')
    args = ap.parse_args()

    direct_cfg = args.config if args.mode == 'direct' else None
    so = (BUILD / ('libstr_direct.so' if direct_cfg else 'libstr.so')) if args.no_build else build_so(direct_cfg=direct_cfg)
    corpora = ensure_corpora()
    workloads = make_workloads(corpora)
    if args.only:
        want = {x.strip() for x in args.only.split(',') if x.strip()}
        workloads = [w for w in workloads if w[0] in want]

    state_file = BUILD / 'freq_state.json'
    locked = False
    if not args.no_lock:
        r = subprocess.run(['sudo', sys.executable, str(HERE / 'freq.py'), 'fix', '--state', str(state_file)],
                           capture_output=True, text=True)
        locked = (r.returncode == 0)
        if locked:
            print(f'freq: {r.stdout.strip()}')

    try:
        print(f'\n=== Real-world LD_PRELOAD benchmark ({args.mode}: {so.name} vs glibc 2.43, cpu={args.cpu}, pairs={args.pairs}) ===')
        print(f'{"workload":10s} {"glibc_ms":>9s} {"ours_ms":>9s} {"wall_%":>8s} {"se_%":>6s} {"cpu_%":>8s} {"p_val":>7s} {"sha256":>7s}')
        print('-' * 74)
        wall_deltas = []
        cpu_deltas = []
        rng = random.Random(1337)
        for name, argv, stdin_path, extra_env in workloads:
            # 1. Exact correctness check (SHA-256 of stdout)
            h_g, n_g = run_once(argv, stdin_path, extra_env, None, capture_hash=True)
            h_o, n_o = run_once(argv, stdin_path, extra_env, so, capture_hash=True)
            if h_g != h_o or n_g != n_o:
                raise RuntimeError(f'{name}: OUTPUT MISMATCH! glibc=({n_g},{h_g[:12]}) ours=({n_o},{h_o[:12]})')

            # Warmup 1 pair
            run_once(argv, stdin_path, extra_env, None, cpu=args.cpu)
            run_once(argv, stdin_path, extra_env, so, cpu=args.cpu)

            # 2. Paired interleaved A/B trials
            g_wall, o_wall = [], []
            g_cpu, o_cpu = [], []
            w_ratios, c_ratios = [], []
            for _ in range(args.pairs):
                if rng.getrandbits(1):
                    wg, cg = run_once(argv, stdin_path, extra_env, None, cpu=args.cpu)
                    wo, co = run_once(argv, stdin_path, extra_env, so, cpu=args.cpu)
                else:
                    wo, co = run_once(argv, stdin_path, extra_env, so, cpu=args.cpu)
                    wg, cg = run_once(argv, stdin_path, extra_env, None, cpu=args.cpu)
                g_wall.append(wg); o_wall.append(wo)
                g_cpu.append(cg); o_cpu.append(co)
                w_ratios.append((wo - wg) / wg * 100.0)
                c_ratios.append((co - cg) / cg * 100.0 if cg > 0 else 0.0)

            med_g = statistics.median(g_wall) / 1e6
            med_o = statistics.median(o_wall) / 1e6
            mean_w = statistics.mean(w_ratios)
            se_w = statistics.stdev(w_ratios) / math.sqrt(len(w_ratios)) if len(w_ratios) > 1 else 0.0
            mean_c = statistics.mean(c_ratios)
            pv = signflip_p(w_ratios)
            wall_deltas.append(mean_w)
            cpu_deltas.append(mean_c)
            mark = '*' if pv < 0.01 else ('~' if pv < 0.05 else ' ')
            print(f'{name:10s} {med_g:9.1f} {med_o:9.1f} {mean_w:+7.2f}% {se_w:5.2f}% {mean_c:+7.2f}% {pv:6.4f}{mark} {"OK":>6s}', flush=True)

        print('-' * 74)
        print(f'{"MEAN":10s} {"":9s} {"":9s} {statistics.mean(wall_deltas):+7.2f}% {"":6s} {statistics.mean(cpu_deltas):+7.2f}%')
    finally:
        if locked:
            subprocess.run(['sudo', sys.executable, str(HERE / 'freq.py'), 'restore', '--state', str(state_file)], check=False)


if __name__ == '__main__':
    main()
