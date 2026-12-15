#!/usr/bin/env python3
"""Trace-free procedural workload emulator and fidelity evaluator.

Synthesizes realistic x86-64 string/memory call streams WITHOUT reading any
recorded trace files, modeling three core microarchitectural properties of real
systems software that IID synthetic generators miss:

  1. Two-level memory locality (4 KiB page working sets + 64B L1d cache-line
     hot rings + bounded L3-resident streaming IO ring buffers).
  2. Call-site size & branch autocorrelation (slab-grouped pages by object size
     class and temporally coherent loop bursts so branch predictors train like
     real C loops).
  3. Six canonical systems-software behavioral archetypes executed in steady
     macro-phases (db_btree, shell_text, sort_scan, parser_dom, codec_stream,
     libc_text).

CLI usage:
    python3 dev/lab/emu.py --eval                  # structural + per-program metrics
    python3 dev/lab/emu.py --eval-hw               # hardware ranking & cycle fidelity
"""
import argparse
import collections
import lzma
import math
import random
import struct
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent

PAGE = 4096
OPS = [
    'memcpy', 'memmove', 'memmove_overlap', 'memset', 'memcmp', 'strlen',
    'strcpy', 'strcat', 'strcmp', 'strspn', 'strcspn', 'memchr', 'strnlen',
    'strstr', 'memmem', 'strpbrk', 'strlcpy', 'mempcpy', 'strlcat', 'strncat',
    'strsep', 'strtok', 'strtok_r', 'bcmp', 'bzero', 'bcopy',
]
OP_IDX = {op: i for i, op in enumerate(OPS)}
LETTERS = b'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_'
PATH_CHARS = b'abcdefghijklmnopqrstuvwxyz0123456789_.-'

# Balanced systems-workload barycenter across the 6 procedural archetypes:
# 95% primary application workloads + 5% general C/POSIX stdlib tail.
DEFAULT_WEIGHTS = {
    'db_btree': 0.28,
    'shell_text': 0.30,
    'sort_scan': 0.12,
    'parser_dom': 0.16,
    'codec_stream': 0.09,
    'libc_text': 0.05,
}
ARCHETYPES = tuple(DEFAULT_WEIGHTS.keys())
EMU_RECORDS = 1 << 18
# 16K-call macro-phases keep each archetype warm in L1d/L2 during its window
# while still cycling cleanly across all 6 archetypes over 262,144 calls.
EMU_PHASE_LEN = 16384

SIZE_BUCKETS = ('0', '1..4', '5..8', '9..16', '17..32', '33..64', '65..256', '257..4K', '4K..64K', '>64K')
REUSE_BUCKETS = ('<=8', '9..64', '65..512', '513..4K', '>4K', 'cold')
ALIGN_BUCKETS = ('64', '16', '8', 'u')
MEMCHR_BUCKETS = ('0..16', '17..64', '65..256', '>256', 'miss')
MEMCMP_BUCKETS = ('0..8', '9..32', '>32', 'eq')


def _size_bucket(n):
    if n == 0:
        return 0
    if n <= 4:
        return 1
    if n <= 8:
        return 2
    if n <= 16:
        return 3
    if n <= 32:
        return 4
    if n <= 64:
        return 5
    if n <= 256:
        return 6
    if n <= 4096:
        return 7
    if n <= 65536:
        return 8
    return 9


def _align_class(off):
    if (off & 63) == 0:
        return 0
    if (off & 15) == 0:
        return 1
    if (off & 7) == 0:
        return 2
    return 3


def _draw_align(rng, weights):
    """Pick an alignment offset in [0, 63] from (p64, p16, p8, p_unaligned)."""
    r = rng.random()
    p64, p16, p8, _ = weights
    if r < p64:
        return 0
    r -= p64
    if r < p16:
        return rng.choice((16, 32, 48))
    r -= p16
    if r < p8:
        return rng.choice((8, 24, 40, 56))
    while True:
        a = rng.randrange(64)
        if a & 7:
            return a


def _draw_lognorm(rng, median, sigma, lo=1, hi=4096):
    val = int(round(math.exp(rng.gauss(math.log(max(1.0, median)), sigma))))
    return max(lo, min(hi, val))


def _draw_power_tail(rng, lo=4096, hi=262144, alpha=1.10):
    u = rng.random()
    val = int(lo / max(1e-6, (1.0 - u)) ** (1.0 / alpha))
    return max(lo, min(hi, val))


def _rand_text(rng, n, alphabet=LETTERS):
    return bytes(rng.choices(alphabet, k=n))


class _PageRing:
    """Two-level simulated working set: LRU hot 4 KiB pages + warm pool +
    optional linear cold arrival, plus a hot-item index per page for realistic
    64B L1d cache-line reuse."""

    def __init__(self, pages, hot=5, p_hot=0.86, p_same=0.52, p_cold=0.0):
        self.pages = list(pages)
        self.hot_n = max(1, min(hot, len(self.pages)))
        self.lru = list(self.pages[:self.hot_n])
        self.warm = list(self.pages[self.hot_n:])
        self.p_hot = p_hot
        self.p_same = p_same
        self.p_cold = p_cold
        self.cur_idx = 0
        self.last = self.lru[0]
        self.hot_item = {}

    def pick(self, rng):
        if self.p_cold > 0.0 and rng.random() < self.p_cold:
            self.cur_idx = (self.cur_idx + 1) % len(self.pages)
            p = self.pages[self.cur_idx]
            self.last = p
            return p
        r = rng.random()
        if r < self.p_same:
            return self.last
        if r < self.p_hot or not self.warm:
            idx = min(len(self.lru) - 1, int(rng.expovariate(0.75)))
            p = self.lru.pop(idx)
            self.lru.insert(0, p)
            self.last = p
            return p
        wi = rng.randrange(len(self.warm))
        p = self.warm[wi]
        evict = self.lru.pop()
        self.warm[wi] = evict
        self.lru.insert(0, p)
        self.last = p
        return p

    def pick_item(self, rng, page, items, p_hot_line=0.68):
        """Select an object on `page` with L1d cache-line locality (reusing a
        small MRU window of nearby slots on the page rather than scattering
        uniformly over all 64 cache lines)."""
        n = len(items)
        if n <= 1:
            return items[0]
        cur = self.hot_item.get(page, 0)
        u = rng.random()
        if u < p_hot_line * 0.55:
            idx = cur % n
        elif u < p_hot_line:
            # Nearby slot (usually same or adjacent 64B cache line)
            idx = (cur + rng.randrange(-2, 3)) % n
            self.hot_item[page] = idx
        else:
            idx = rng.randrange(n)
            self.hot_item[page] = idx
        return items[idx]


class _SrcArena:
    """Page-aligned allocator inside workload's src pool."""

    def __init__(self, src_pool, max_bytes=3 << 20):
        self.pool = src_pool
        start = (src_pool.pos + PAGE - 1) // PAGE * PAGE
        src_pool.pos = start
        self.start = start
        self.limit = min(len(src_pool.data) - PAGE, start + max_bytes)
        self.next_page = start

    def alloc_pages(self, count):
        need = count * PAGE
        if self.next_page + need > self.limit:
            raise SystemExit('emu src arena exhausted (%d bytes needed, %d left)' % (need, self.limit - self.next_page))
        base = self.next_page
        self.next_page += need
        self.pool.pos = max(self.pool.pos, self.next_page)
        return [base + i * PAGE for i in range(count)]

    def write_in_page(self, page_base, cur_off, blob, align64):
        need = align64 & 63
        pad = (need - (cur_off & 63)) & 63
        off = cur_off + pad
        if off + len(blob) > PAGE:
            return None, cur_off
        self.pool.data[page_base + off:page_base + off + len(blob)] = blob
        return page_base + off, off + len(blob)


class _BigMapper:
    """Maps simulated (page_id, alignment, length) into BIG_POOL with real
    64B L1d cache-line reuse on small/medium pages AND a bounded L3-resident
    streaming ring buffer (~2.5 MiB) for large codec/IO transfers."""

    def __init__(self, base, big_pool, ring_bytes=(1 << 19)):
        self.base = base
        self.big_pool = big_pool
        self.npages = max(1, (big_pool // PAGE) - 2)
        # Per-page hot 64B cache-line offsets (4 active lines per page)
        self.hot_lines = {}
        self.page_cursor = {}
        # Bounded streaming IO ring buffer in upper portion of BIG_POOL
        self.ring_bytes = min(ring_bytes, big_pool // 2)
        self.ring_base = max(0, (big_pool - self.ring_bytes - PAGE) & ~(PAGE - 1))
        self.ring_off = 0
        self.cold_off = 0

    def at_page(self, rng, pid, n, align_w, p_hot_line=0.68):
        if n >= self.big_pool - PAGE:
            return self.base
        max_start = self.big_pool - n - 64
        p_off = ((pid % self.npages) * PAGE) % max(PAGE, max_start)
        p_off &= ~(PAGE - 1)
        align64 = _draw_align(rng, align_w)

        lines = self.hot_lines.get(pid)
        if lines is None:
            lines = [0, 64, 128, 192]
            self.hot_lines[pid] = lines

        u = rng.random()
        if u < p_hot_line * 0.65:
            # Hit MRU cache line on this page (L1d hot!)
            line = lines[0]
            cand = line + align64
        elif u < p_hot_line:
            idx = rng.randrange(len(lines))
            line = lines.pop(idx)
            lines.insert(0, line)
            cand = line + align64
        else:
            # Advance streaming cursor within this 4 KiB page and promote line
            cur = self.page_cursor.get(pid, 256)
            line = (cur & ~63) % max(64, PAGE - min(n, 256))
            self.page_cursor[pid] = (cur + max(64, min(n, 256))) & (PAGE - 1)
            lines.pop()
            lines.insert(0, line)
            cand = line + align64

        if cand >= PAGE:
            cand = align64
        addr = p_off + cand
        if addr + n > self.big_pool:
            addr = max(0, (max_start & ~63) | align64)
            if addr + n > self.big_pool:
                addr = 0
        return self.base + addr

    def stream(self, rng, n, align_w, p_cold_pool=0.14):
        """Streaming copy/fill inside a realistic 512 KiB per-side active IO
        ring buffer (1 MiB src+dst, L2/L3-boundary like real codec/pager
        buffers) with occasional cold BIG_POOL sweeps for L3/DRAM pressure."""
        if n + 128 >= self.ring_bytes:
            return self.base
        align64 = _draw_align(rng, align_w)
        if rng.random() < p_cold_pool and n + 128 < self.ring_base:
            if self.cold_off + n + 128 >= self.ring_base:
                self.cold_off = 0
            off = (self.cold_off & ~63) | align64
            if off < self.cold_off:
                off += 64
            self.cold_off = (off + max(PAGE, n)) % max(PAGE, self.ring_base - PAGE)
            return self.base + off
        if self.ring_off + n + 128 >= self.ring_bytes:
            self.ring_off = 0
        off = (self.ring_off & ~63) | align64
        if off < self.ring_off:
            off += 64
        if off + n > self.ring_bytes:
            off = align64
        self.ring_off = (off + max(PAGE, n)) % max(PAGE, self.ring_bytes - PAGE)
        return self.base + self.ring_base + off


def _pack_slab_strings(rng, arena, pages, page_len_fns, align_w, alphabet=LETTERS):
    """Pack NUL-terminated strings onto slab pages grouped by size class
    (matching real malloc/arena size classes so calls on the same page share
    consistent length regimes and cache-line locality)."""
    by_page = {}
    for idx, p in enumerate(pages):
        draw_len = page_len_fns[idx % len(page_len_fns)]
        cur = 0
        items = []
        for _ in range(96):
            n = draw_len(rng)
            blob = _rand_text(rng, n, alphabet) + b'\0'
            off, cur = arena.write_in_page(p, cur, blob, _draw_align(rng, align_w))
            if off is None:
                break
            items.append((n, off))
        if not items:
            n = min(16, draw_len(rng))
            off, _ = arena.write_in_page(p, 0, _rand_text(rng, n, alphabet) + b'\0', 0)
            items.append((n, off))
        by_page[p] = items
    return by_page


def _pack_slab_memcmp(rng, arena, pages, page_len_fns, p_diff, draw_diff_pos, align_w_a, align_w_b):
    by_page = {}
    for pair_i, i in enumerate(range(0, len(pages) - 1, 2)):
        pa, pb = pages[i], pages[i + 1]
        draw_len = page_len_fns[pair_i % len(page_len_fns)]
        ca = cb = 0
        items = []
        for _ in range(96):
            n = draw_len(rng)
            ab = rng.randbytes(n)
            bb = bytearray(ab)
            if n > 0 and rng.random() < p_diff:
                at = min(n - 1, draw_diff_pos(rng, n))
                bb[at] ^= 1 + rng.randrange(255)
            oa, ca2 = arena.write_in_page(pa, ca, ab, _draw_align(rng, align_w_a))
            ob, cb2 = arena.write_in_page(pb, cb, bytes(bb), _draw_align(rng, align_w_b))
            if oa is None or ob is None:
                break
            ca, cb = ca2, cb2
            items.append((n, oa, ob))
        if not items:
            ab = rng.randbytes(16)
            oa, _ = arena.write_in_page(pa, 0, ab, 0)
            ob, _ = arena.write_in_page(pb, 0, ab, 0)
            items.append((16, oa, ob))
        by_page[pa] = items
    return by_page


def _pack_slab_strcmp(rng, arena, pages, page_len_fns, p_diff, align_w_a, align_w_b):
    by_page = {}
    for pair_i, i in enumerate(range(0, len(pages) - 1, 2)):
        pa, pb = pages[i], pages[i + 1]
        draw_len = page_len_fns[pair_i % len(page_len_fns)]
        ca = cb = 0
        items = []
        for _ in range(96):
            n = draw_len(rng)
            a = _rand_text(rng, n)
            if rng.random() < p_diff:
                at = min(n, int(rng.expovariate(0.35))) if n > 0 else 0
                if at < n:
                    b = a[:at] + bytes([a[at] ^ 1]) + _rand_text(rng, rng.randrange(1, 6))
                else:
                    b = a + b'x'
            else:
                b = a
            oa, ca2 = arena.write_in_page(pa, ca, a + b'\0', _draw_align(rng, align_w_a))
            ob, cb2 = arena.write_in_page(pb, cb, b + b'\0', _draw_align(rng, align_w_b))
            if oa is None or ob is None:
                break
            ca, cb = ca2, cb2
            items.append((n, oa, ob))
        if not items:
            oa, _ = arena.write_in_page(pa, 0, b'key\0', 0)
            ob, _ = arena.write_in_page(pb, 0, b'key\0', 0)
            items.append((3, oa, ob))
        by_page[pa] = items
    return by_page


def _pack_span_into_pages(rng, arena, pages, sets_by_name, draw_len, op_kind, align_w):
    by_page = {}
    names = list(sets_by_name.keys())
    for p in pages:
        cur = 0
        items = []
        for _ in range(64):
            sname = rng.choice(names)
            sbytes, set_off = sets_by_name[sname]
            n = draw_len(rng)
            if op_kind == 'strspn':
                stop = next(b for b in LETTERS if b not in sbytes)
                blob = bytes(rng.choices(sbytes, k=n)) + bytes([stop]) + _rand_text(rng, rng.randrange(1, 8)) + b'\0'
            else:
                others = [b for b in LETTERS if b not in sbytes] or [ord('A')]
                hit = rng.random() < 0.75
                tail = (bytes([rng.choice(sbytes)]) + b'x\0') if hit else b'\0'
                blob = bytes(rng.choices(others, k=n)) + tail
            off, cur = arena.write_in_page(p, cur, blob, _draw_align(rng, align_w))
            if off is None:
                break
            items.append((n, off, set_off))
        if not items:
            sname = names[0]
            sbytes, set_off = sets_by_name[sname]
            blob = b'abc' + bytes([sbytes[0]]) + b'\0' if op_kind != 'strspn' else bytes([sbytes[0]]) + b'a\0'
            off, _ = arena.write_in_page(p, 0, blob, 0)
            items.append((3 if op_kind != 'strspn' else 1, off, set_off))
        by_page[p] = items
    return by_page


class _EmuWorld:
    """Holds all six procedural software archetypes and their memory arenas."""

    def __init__(self, rng, src_pool, dst_pool, src_size, dst_size, big_pool):
        self.rng = rng
        self.src_size = src_size
        self.dst_size = dst_size
        self.big_pool = big_pool
        self.arena = _SrcArena(src_pool, max_bytes=3 << 20)
        self.big_src = _BigMapper(src_size, big_pool, ring_bytes=(1 << 19))
        self.big_dst = _BigMapper(dst_size, big_pool, ring_bytes=(1 << 19))

        # Shared realistic delimiter sets on 1 dedicated page
        set_page = self.arena.alloc_pages(1)[0]
        sc = 0
        self.sets = {}
        for name, sbytes in (
            ('ws', b' \t\r\n'),
            ('csv', b',;\n'),
            ('path', b'/:'),
            ('xml', b'<>&"\''),
            ('kv', b'=: '),
            ('glob', b'*?['),
            ('comma', b','),
        ):
            off, sc = self.arena.write_in_page(set_page, sc, sbytes + b'\0', 0)
            self.sets[name] = (sbytes, off)

        # 1. db_btree: slab-grouped B-tree key pages + tuple string pages
        db_str_p = self.arena.alloc_pages(24)
        db_cmp_p = self.arena.alloc_pages(32)
        db_spn_p = self.arena.alloc_pages(4)
        self.db_str = _pack_slab_strings(
            rng, self.arena, db_str_p,
            [
                lambda r: 1 + r.randrange(4),
                lambda r: 1 + r.randrange(8),
                lambda r: _draw_lognorm(r, 16, 0.30, 8, 32),
                lambda r: _draw_lognorm(r, 32, 0.35, 16, 64),
                lambda r: _draw_lognorm(r, 160, 0.45, 64, 384),
            ],
            (0.07, 0.06, 0.35, 0.52),
        )
        self.db_cmp = _pack_slab_memcmp(
            rng, self.arena, db_cmp_p,
            [
                lambda r: _draw_lognorm(r, 15, 0.20, 8, 24),
                lambda r: _draw_lognorm(r, 18, 0.22, 12, 30),
                lambda r: _draw_lognorm(r, 24, 0.25, 16, 40),
                lambda r: _draw_lognorm(r, 40, 0.30, 24, 96),
            ],
            0.90, lambda r, n: min(n - 1, int(n * r.uniform(0.15, 0.72))),
            (0.05, 0.08, 0.32, 0.55), (0.05, 0.08, 0.30, 0.57),
        )
        self.db_spn = _pack_span_into_pages(
            rng, self.arena, db_spn_p,
            {'kv': self.sets['kv'], 'csv': self.sets['csv'], 'ws': self.sets['ws']},
            lambda r: _draw_lognorm(r, 12, 0.45, 4, 48), 'strcspn', (0.05, 0.10, 0.20, 0.65),
        )
        self.db_str_ring = _PageRing(db_str_p, hot=4, p_hot=0.88, p_same=0.58)
        self.db_cmp_ring = _PageRing(list(self.db_cmp.keys()), hot=4, p_hot=0.90, p_same=0.62)
        self.db_spn_ring = _PageRing(db_spn_p, hot=2, p_hot=0.92, p_same=0.68)
        self.db_big_s = _PageRing(range(0, 48), hot=5, p_hot=0.90, p_same=0.58)
        self.db_big_d = _PageRing(range(0, 48), hot=5, p_hot=0.90, p_same=0.58)

        # 2. shell_text: slab-grouped L1-hot tokens, paths, identifiers
        sh_str_p = self.arena.alloc_pages(18)
        sh_cmp_p = self.arena.alloc_pages(16)
        sh_chr_p = self.arena.alloc_pages(8)
        sh_pbrk_p = self.arena.alloc_pages(4)
        self.sh_str = _pack_slab_strings(
            rng, self.arena, sh_str_p,
            [
                lambda r: 1 + r.randrange(4),
                lambda r: 1 + r.randrange(4),
                lambda r: 1 + r.randrange(8),
                lambda r: _draw_lognorm(r, 36, 0.16, 24, 52),
                lambda r: _draw_lognorm(r, 38, 0.18, 28, 60),
                lambda r: _draw_lognorm(r, 64, 0.35, 36, 192),
            ],
            (0.20, 0.32, 0.06, 0.42), PATH_CHARS,
        )
        self.sh_cmp = _pack_slab_strcmp(
            rng, self.arena, sh_cmp_p,
            [
                lambda r: 1 + r.randrange(4),
                lambda r: 1 + r.randrange(4),
                lambda r: _draw_lognorm(r, 12, 0.20, 9, 16),
                lambda r: _draw_lognorm(r, 14, 0.22, 9, 24),
            ],
            0.35, (0.15, 0.35, 0.05, 0.45), (0.12, 0.30, 0.05, 0.53),
        )
        self.sh_chr = {}
        for p in sh_chr_p:
            cur = 0
            items = []
            for _ in range(64):
                n = _draw_lognorm(rng, 24, 0.65, 4, 140)
                buf = bytearray(_rand_text(rng, n, PATH_CHARS))
                ch = ord('/')
                hit = rng.random() < 0.35
                if hit and n > 0:
                    buf[rng.randrange(n)] = ch
                else:
                    ch = 0x01
                off, cur = self.arena.write_in_page(p, cur, bytes(buf), _draw_align(rng, (0.10, 0.25, 0.05, 0.60)))
                if off is None:
                    break
                items.append((n, off, ch))
            self.sh_chr[p] = items
        self.sh_pbrk = _pack_span_into_pages(
            rng, self.arena, sh_pbrk_p,
            {'path': self.sets['path'], 'glob': self.sets['glob'], 'ws': self.sets['ws']},
            lambda r: _draw_lognorm(r, 5.0, 0.70, 0, 32), 'strpbrk', (0.10, 0.25, 0.10, 0.55),
        )
        self.sh_str_ring = _PageRing(sh_str_p, hot=4, p_hot=0.90, p_same=0.60)
        self.sh_cmp_ring = _PageRing(list(self.sh_cmp.keys()), hot=4, p_hot=0.90, p_same=0.58)
        self.sh_chr_ring = _PageRing(sh_chr_p, hot=3, p_hot=0.92, p_same=0.62)
        self.sh_pbrk_ring = _PageRing(sh_pbrk_p, hot=2, p_hot=0.94, p_same=0.65)
        self.sh_big_s = _PageRing(range(80, 120), hot=4, p_hot=0.90, p_same=0.60)
        self.sh_big_d = _PageRing(range(80, 120), hot=4, p_hot=0.90, p_same=0.60)

        # 3. sort_scan: real contiguous newline-delimited text buffer + slab key pairs
        sort_line_pages = self.arena.alloc_pages(64)
        self.sort_buf_base = sort_line_pages[0]
        self.sort_buf_len = 64 * PAGE
        buf = bytearray()
        while len(buf) < self.sort_buf_len:
            llen = _draw_lognorm(rng, 26, 0.48, 8, 120)
            buf.extend(_rand_text(rng, llen, PATH_CHARS))
            buf.append(ord('\n'))
        buf[self.sort_buf_len - 1] = ord('\n')
        src_pool.data[self.sort_buf_base:self.sort_buf_base + self.sort_buf_len] = buf[:self.sort_buf_len]
        self.sort_cursor = 0

        sort_cmp_p = self.arena.alloc_pages(48)
        self.sort_cmp = _pack_slab_memcmp(
            rng, self.arena, sort_cmp_p,
            [
                lambda r: _draw_lognorm(r, 14, 0.22, 8, 20),
                lambda r: _draw_lognorm(r, 24, 0.20, 17, 32),
                lambda r: _draw_lognorm(r, 26, 0.20, 17, 32),
                lambda r: _draw_lognorm(r, 44, 0.25, 33, 64),
                lambda r: _draw_lognorm(r, 76, 0.30, 56, 140),
            ],
            0.88, lambda r, n: min(n - 1, _draw_lognorm(r, 10, 0.55, 0, max(1, n - 1))),
            (0.02, 0.08, 0.06, 0.84), (0.02, 0.08, 0.06, 0.84),
        )
        self.sort_cmp_ring = _PageRing(list(self.sort_cmp.keys()), hot=5, p_hot=0.92, p_same=0.65)
        self.sort_big_s = _PageRing(range(120, 176), hot=5, p_hot=0.90, p_same=0.58)
        self.sort_big_d = _PageRing(range(120, 176), hot=5, p_hot=0.90, p_same=0.58)

        # 4. parser_dom: advancing markup stream + bump-allocated DOM structs
        par_str_p = self.arena.alloc_pages(24)
        par_cmp_p = self.arena.alloc_pages(8)
        par_spn_p = self.arena.alloc_pages(16)
        self.par_str = _pack_slab_strings(
            rng, self.arena, par_str_p,
            [
                lambda r: 1 + r.randrange(4),
                lambda r: _draw_lognorm(r, 5, 0.35, 2, 12),
                lambda r: _draw_lognorm(r, 16, 0.40, 8, 40),
            ],
            (0.04, 0.08, 0.12, 0.76),
        )
        self.par_cmp = _pack_slab_strcmp(
            rng, self.arena, par_cmp_p,
            [lambda r: 1 + r.randrange(4), lambda r: _draw_lognorm(r, 6, 0.35, 2, 16)],
            0.75, (0.04, 0.08, 0.10, 0.78), (0.04, 0.08, 0.10, 0.78),
        )
        self.par_spn = _pack_span_into_pages(
            rng, self.arena, par_spn_p,
            {'xml': self.sets['xml'], 'ws': self.sets['ws']},
            lambda r: _draw_lognorm(r, 14, 0.65, 2, 96), 'strcspn', (0.03, 0.06, 0.08, 0.83),
        )
        self.par_str_ring = _PageRing(par_str_p, hot=4, p_hot=0.90, p_same=0.60, p_cold=0.03)
        self.par_cmp_ring = _PageRing(list(self.par_cmp.keys()), hot=2, p_hot=0.92, p_same=0.62)
        self.par_spn_ring = _PageRing(par_spn_p, hot=4, p_hot=0.90, p_same=0.58, p_cold=0.03)
        self.par_big_s = _PageRing(range(176, 256), hot=5, p_hot=0.92, p_same=0.68, p_cold=0.04)
        self.par_big_d = _PageRing(range(176, 256), hot=5, p_hot=0.92, p_same=0.68, p_cold=0.04)

        # 5. codec_stream: L2-resident sliding window + bounded L2/L3 IO ring
        self.cod_win_s = _PageRing(range(256, 320), hot=6, p_hot=0.84, p_same=0.52, p_cold=0.04)
        self.cod_win_d = _PageRing(range(256, 320), hot=6, p_hot=0.84, p_same=0.52, p_cold=0.04)

        # 6. libc_text: complete stdlib tail (strcpy/strcat/strstr/strspn/strsep/...)
        lc_str_p = self.arena.alloc_pages(12)
        lc_spn_p = self.arena.alloc_pages(6)
        lc_hay_p = self.arena.alloc_pages(8)
        self.lc_str = _pack_slab_strings(
            rng, self.arena, lc_str_p,
            [
                lambda r: _draw_lognorm(r, 8, 0.35, 3, 16),
                lambda r: _draw_lognorm(r, 20, 0.35, 10, 40),
                lambda r: _draw_lognorm(r, 56, 0.45, 24, 160),
            ],
            (0.08, 0.20, 0.16, 0.56),
        )
        self.lc_spn = _pack_span_into_pages(
            rng, self.arena, lc_spn_p,
            {'ws': self.sets['ws']}, lambda r: min(16, int(r.expovariate(0.35))), 'strspn', (0.08, 0.20, 0.16, 0.56),
        )
        self.lc_hay = {}
        for p in lc_hay_p:
            cur = 0
            items = []
            for _ in range(32):
                hl = _draw_lognorm(rng, 48, 0.60, 12, 224)
                hay = _rand_text(rng, hl)
                nl = 1 + min(6, int(rng.expovariate(0.5)))
                if rng.random() < 0.55 and hl >= nl:
                    at = rng.randrange(hl - nl + 1)
                    nd = hay[at:at + nl]
                else:
                    nd = bytes(rng.choices(b'!#$%&*+-./:<>?@^~', k=nl))
                oh, cur2 = self.arena.write_in_page(p, cur, hay + b'\0', _draw_align(rng, (0.08, 0.20, 0.16, 0.56)))
                if oh is None:
                    break
                ond, cur3 = self.arena.write_in_page(p, cur2, nd + b'\0', 0)
                if ond is None:
                    break
                cur = cur3
                items.append((hl, nl, oh, ond))
            self.lc_hay[p] = items
        self.lc_str_ring = _PageRing(lc_str_p, hot=3, p_hot=0.88, p_same=0.55)
        self.lc_spn_ring = _PageRing(lc_spn_p, hot=2, p_hot=0.90, p_same=0.58)
        self.lc_hay_ring = _PageRing(lc_hay_p, hot=3, p_hot=0.88, p_same=0.55)
        self.lc_big_s = _PageRing(range(480, 520), hot=4, p_hot=0.88, p_same=0.55)
        self.lc_big_d = _PageRing(range(480, 520), hot=4, p_hot=0.88, p_same=0.55)

        self.lc_strcat = []
        self.lc_tok = []
        dst_pool.pos = max(dst_pool.pos, dst_size // 2)
        for _ in range(128):
            p = rng.choice(lc_str_p)
            n, a_off = rng.choice(self.lc_str[p])
            m = _draw_lognorm(rng, 10, 0.65, 1, 48)
            blob = _rand_text(rng, m) + b'\0' + bytes(n + 1)
            if dst_pool.pos + len(blob) + 64 < dst_size:
                slot = dst_pool.place(blob, rng)
                self.lc_strcat.append((n, m, a_off, slot))
        for _ in range(128):
            tok_len = _draw_lognorm(rng, 10, 0.65, 1, 48)
            blob = _rand_text(rng, tok_len) + b',' + _rand_text(rng, rng.randrange(1, 8)) + b'\0'
            if dst_pool.pos + len(blob) + 64 < dst_size:
                slot = dst_pool.place(blob, rng)
                self.lc_tok.append((tok_len, slot, self.sets['comma'][1]))

    def _emit_copy(self, op, n, s_ring, d_ring, s_align, d_align, streaming=False):
        r = self.rng
        if streaming or n >= 4096:
            a = self.big_src.stream(r, n, s_align)
            b = self.big_dst.stream(r, n, d_align)
        else:
            a = self.big_src.at_page(r, s_ring.pick(r), n, s_align)
            b = self.big_dst.at_page(r, d_ring.pick(r), n, d_align)
        return (op, n, 0, 0, a, b)

    def _emit_overlap(self, n, d_ring, d_align, p_neg=0.35, max_delta=None):
        r = self.rng
        n = max(2, min(n, 4096))
        hi_d = min(n - 1, max_delta if max_delta is not None else max(1, n // 2))
        delta = 1 + r.randrange(max(1, hi_d))
        base = self.big_dst.at_page(r, d_ring.pick(r), n + delta, d_align)
        if base - self.dst_size + n + delta > self.big_pool:
            base = self.dst_size
        if r.random() < p_neg:
            return ('memmove_overlap', n, 0, 0, base + delta, base)
        return ('memmove_overlap', n, 0, 0, base, base + delta)

    def _emit_memset(self, n, d_ring, d_align, p_zero=0.80, streaming=False):
        r = self.rng
        val = 0 if r.random() < p_zero else (1 + r.randrange(255))
        if streaming or n >= 4096:
            b = self.big_dst.stream(r, n, d_align)
        else:
            b = self.big_dst.at_page(r, d_ring.pick(r), n, d_align)
        return ('memset', n, val, 0, 0, b)

    def run_phase(self, arch, count):
        fn = getattr(self, '_phase_' + arch)
        out = []
        fn(out, count)
        return out[:count]

    def _phase_db_btree(self, out, count):
        r = self.rng
        s_al = (0.06, 0.06, 0.35, 0.53)
        d_al = (0.06, 0.08, 0.34, 0.52)
        while len(out) < count:
            u = r.random()
            if u < 0.12:
                # B-tree node key search: homogeneous burst on 1 hot key slab
                burst = r.randrange(5, 13)
                p = self.db_cmp_ring.pick(r)
                items = self.db_cmp[p]
                for _ in range(burst):
                    if len(out) >= count:
                        break
                    n, oa, ob = self.db_cmp_ring.pick_item(r, p, items, p_hot_line=0.72)
                    out.append(('memcmp', n, 0, 0, oa, ob))
            elif u < 0.62:
                # Tuple packing: strlen -> memcpy + call-site-coherent field burst
                p = self.db_str_ring.pick(r)
                n, oa = self.db_str_ring.pick_item(r, p, self.db_str[p], p_hot_line=0.70)
                out.append(('strlen', n, 0, 0, oa, 0))
                if len(out) < count:
                    out.append(self._emit_copy('memcpy', max(1, n), self.db_big_s, self.db_big_d, s_al, d_al))
                # Pick ONE field-copy size regime for this burst (call-site coherence)
                v = r.random()
                if v < 0.44:
                    regime = 0  # tiny 1..8B fields
                elif v < 0.80:
                    regime = 1  # 16..32B cell/header fields
                elif v < 0.96:
                    regime = 2  # 64..320B tuple payloads
                else:
                    regime = 3  # 512..4096B page/overflow copies
                for _ in range(r.randrange(2, 6)):
                    if len(out) >= count:
                        break
                    if regime == 0:
                        cn = 1 + r.randrange(8)
                    elif regime == 1:
                        cn = 16 + r.randrange(17)
                    elif regime == 2:
                        cn = _draw_lognorm(r, 160, 0.35, 64, 384)
                    else:
                        cn = r.choice((512, 1024, 2048, 4096))
                    out.append(self._emit_copy('memcpy', cn, self.db_big_s, self.db_big_d, s_al, d_al))
            elif u < 0.78:
                # Struct/page clear followed by record copy
                v = r.random()
                if v < 0.35:
                    mn = 0
                elif v < 0.82:
                    mn = r.choice((16, 24, 32, 48, 64))
                elif v < 0.96:
                    mn = _draw_lognorm(r, 160, 0.50, 64, 512)
                else:
                    mn = 4096
                out.append(self._emit_memset(mn, self.db_big_d, d_al, p_zero=0.95))
                if len(out) < count:
                    cn = _draw_lognorm(r, 24, 0.65, 4, 256)
                    out.append(self._emit_copy('memcpy', cn, self.db_big_s, self.db_big_d, s_al, d_al))
            elif u < 0.92:
                # Cell / slot shift on page (size-coherent burst)
                burst = r.randrange(2, 5)
                base_mn = 0 if r.random() < 0.25 else _draw_lognorm(r, 28, 0.60, 4, 256)
                for _ in range(burst):
                    if len(out) >= count:
                        break
                    if r.random() < 0.14:
                        on = _draw_lognorm(r, 64, 0.55, 12, 384)
                        out.append(self._emit_overlap(on, self.db_big_d, d_al, p_neg=0.30, max_delta=16))
                    else:
                        mn = 0 if base_mn == 0 else max(1, base_mn + r.randrange(-4, 5))
                        out.append(self._emit_copy('memmove', mn, self.db_big_s, self.db_big_d, s_al, d_al))
            else:
                p = self.db_spn_ring.pick(r)
                n, oa, set_off = self.db_spn_ring.pick_item(r, p, self.db_spn[p], p_hot_line=0.75)
                out.append(('strcspn', n, 0, 0, oa, set_off))

    def _phase_shell_text(self, out, count):
        r = self.rng
        s_al = (0.14, 0.26, 0.04, 0.56)
        d_al = (0.08, 0.20, 0.04, 0.68)
        while len(out) < count:
            u = r.random()
            if u < 0.48:
                # Tight strlen burst on ONE hot slab page (coherent string size)
                burst = r.randrange(3, 10)
                p = self.sh_str_ring.pick(r)
                items = self.sh_str[p]
                for _ in range(burst):
                    if len(out) >= count:
                        break
                    n, oa = self.sh_str_ring.pick_item(r, p, items, p_hot_line=0.72)
                    out.append(('strlen', n, 0, 0, oa, 0))
            elif u < 0.68:
                # Symbol / command strcmp burst on ONE hot slab page
                burst = r.randrange(3, 7)
                p = self.sh_cmp_ring.pick(r)
                items = self.sh_cmp[p]
                for _ in range(burst):
                    if len(out) >= count:
                        break
                    n, oa, ob = self.sh_cmp_ring.pick_item(r, p, items, p_hot_line=0.72)
                    out.append(('strcmp', n, 0, 0, oa, ob))
                if len(out) < count and r.random() < 0.7:
                    sp = self.sh_str_ring.pick(r)
                    n, oa = self.sh_str_ring.pick_item(r, sp, self.sh_str[sp], p_hot_line=0.72)
                    out.append(('strlen', n, 0, 0, oa, 0))
            elif u < 0.87:
                # Path / string assembly: strlen -> memcpy or strlen -> memmove
                sp = self.sh_str_ring.pick(r)
                n, oa = self.sh_str_ring.pick_item(r, sp, self.sh_str[sp], p_hot_line=0.72)
                out.append(('strlen', n, 0, 0, oa, 0))
                if len(out) < count:
                    op = 'memmove' if r.random() < 0.35 else 'memcpy'
                    out.append(self._emit_copy(op, max(1, n), self.sh_big_s, self.sh_big_d, s_al, d_al))
            elif u < 0.94:
                p = self.sh_chr_ring.pick(r)
                n, oa, ch = self.sh_chr_ring.pick_item(r, p, self.sh_chr[p], p_hot_line=0.72)
                out.append(('memchr', n, ch, 0, oa, 0))
            elif u < 0.975:
                sp = self.sh_str_ring.pick(r)
                n, oa = self.sh_str_ring.pick_item(r, sp, self.sh_str[sp], p_hot_line=0.72)
                lim = r.randrange(1, max(2, min(n, 16))) if (n > 0 and r.random() < 0.55) else (n + 1 + r.randrange(8))
                out.append(('strnlen', n, lim, 0, oa, 0))
            else:
                p = self.sh_pbrk_ring.pick(r)
                n, oa, set_off = self.sh_pbrk_ring.pick_item(r, p, self.sh_pbrk[p], p_hot_line=0.75)
                out.append(('strpbrk', n, 0, 0, oa, set_off))

    def _phase_sort_scan(self, out, count):
        r = self.rng
        s_al = (0.02, 0.08, 0.06, 0.84)
        d_al = (0.02, 0.08, 0.06, 0.84)
        src_data = self.arena.pool.data
        while len(out) < count:
            if r.random() < 0.18:
                # Advancing-cursor line splitting: real memchr(p, '\n', 4096)
                burst = r.randrange(24, 64)
                for _ in range(burst):
                    if len(out) >= count:
                        break
                    if self.sort_cursor + PAGE >= self.sort_buf_len:
                        self.sort_cursor = 0
                    rem = min(PAGE, self.sort_buf_len - self.sort_cursor)
                    a = self.sort_buf_base + self.sort_cursor
                    out.append(('memchr', rem, ord('\n'), 0, a, 0))
                    nl = src_data.find(b'\n', a, a + rem)
                    if nl < 0:
                        self.sort_cursor = 0
                    else:
                        self.sort_cursor = (nl - self.sort_buf_base) + 1
            else:
                # Long size-coherent comparator burst on slab key pages
                burst = r.randrange(24, 64)
                p = self.sort_cmp_ring.pick(r)
                items = self.sort_cmp[p]
                for _ in range(burst):
                    if len(out) >= count:
                        break
                    n, oa, ob = self.sort_cmp_ring.pick_item(r, p, items, p_hot_line=0.72)
                    out.append(('memcmp', n, 0, 0, oa, ob))
                    if r.random() < 0.08:
                        p = self.sort_cmp_ring.pick(r)
                        items = self.sort_cmp[p]
                if len(out) < count and r.random() < 0.45:
                    cn = r.choice((24, 32, 32, 48, 64, 96, 128))
                    out.append(self._emit_copy('memcpy', cn, self.sort_big_s, self.sort_big_d, s_al, d_al))

    def _phase_parser_dom(self, out, count):
        r = self.rng
        s_al = (0.03, 0.06, 0.06, 0.85)
        d_al = (0.04, 0.18, 0.60, 0.18)
        while len(out) < count:
            u = r.random()
            if u < 0.68:
                # Allocate DOM/AST node struct (memset) + burst of coherent token memcpy
                mn = r.choice((24, 32, 32, 32, 48, 64))
                out.append(self._emit_memset(mn, self.par_big_d, d_al, p_zero=0.35))
                burst = r.randrange(4, 10)
                v = r.random()
                regime = 0 if v < 0.76 else (1 if v < 0.95 else 2)
                for _ in range(burst):
                    if len(out) >= count:
                        break
                    if regime == 0:
                        cn = 1 + r.randrange(8)
                    elif regime == 1:
                        cn = 9 + r.randrange(24)
                    else:
                        cn = _draw_lognorm(r, 384, 0.60, 128, 2048)
                    out.append(self._emit_copy('memcpy', cn, self.par_big_s, self.par_big_d, s_al, d_al))
            elif u < 0.84:
                if r.random() < 0.28:
                    cn = r.choice((1024, 2048, 4096, 8192))
                    out.append(self._emit_copy('memcpy', cn, self.par_big_s, self.par_big_d, s_al, d_al, streaming=(cn >= 4096)))
                elif r.random() < 0.20:
                    on = _draw_lognorm(r, 80, 0.60, 16, 384)
                    out.append(self._emit_overlap(on, self.par_big_d, d_al, p_neg=0.70, max_delta=32))
                else:
                    mn = _draw_lognorm(r, 24, 0.95, 2, 320)
                    out.append(self._emit_copy('memmove', mn, self.par_big_s, self.par_big_d, s_al, d_al))
            elif u < 0.94:
                if r.random() < 0.65:
                    p = self.par_str_ring.pick(r)
                    n, oa = self.par_str_ring.pick_item(r, p, self.par_str[p], p_hot_line=0.72)
                    out.append(('strlen', n, 0, 0, oa, 0))
                else:
                    p = self.par_cmp_ring.pick(r)
                    n, oa, ob = self.par_cmp_ring.pick_item(r, p, self.par_cmp[p], p_hot_line=0.72)
                    out.append(('strcmp', n, 0, 0, oa, ob))
            else:
                p = self.par_spn_ring.pick(r)
                n, oa, set_off = self.par_spn_ring.pick_item(r, p, self.par_spn[p], p_hot_line=0.72)
                out.append(('strcspn', n, 0, 0, oa, set_off))

    def _phase_codec_stream(self, out, count):
        r = self.rng
        s_al = (0.02, 0.12, 0.07, 0.79)
        d_al = (0.02, 0.09, 0.06, 0.83)
        while len(out) < count:
            u = r.random()
            if u < 0.36:
                # LZ match/literal decode burst (coherent short unaligned memmove)
                burst = r.randrange(14, 36)
                for _ in range(burst):
                    if len(out) >= count:
                        break
                    if r.random() < 0.06:
                        on = _draw_lognorm(r, 32, 0.65, 4, 256)
                        out.append(self._emit_overlap(on, self.cod_win_d, d_al, p_neg=0.15, max_delta=8))
                    else:
                        mn = _draw_lognorm(r, 11, 0.48, 3, 64)
                        out.append(self._emit_copy('memmove', mn, self.cod_win_s, self.cod_win_d, s_al, d_al))
            elif u < 0.82:
                # Coherent literal-copy or block-flush bursts
                v = r.random()
                if v < 0.80:
                    # Short literal copies (warm sliding window)
                    for _ in range(r.randrange(10, 26)):
                        if len(out) >= count:
                            break
                        cn = _draw_lognorm(r, 20, 0.60, 4, 128)
                        out.append(self._emit_copy('memcpy', cn, self.cod_win_s, self.cod_win_d, s_al, d_al))
                elif v < 0.955:
                    # Medium chunk copies (4K..32K inside L3 streaming ring)
                    for _ in range(r.randrange(3, 8)):
                        if len(out) >= count:
                            break
                        cn = _draw_lognorm(r, 8192, 0.65, 1024, 32768)
                        out.append(self._emit_copy('memcpy', cn, self.cod_win_s, self.cod_win_d, s_al, d_al, streaming=(cn >= 4096)))
                else:
                    # Large frame copies (64K..256K inside L3 streaming ring)
                    for _ in range(r.randrange(2, 5)):
                        if len(out) >= count:
                            break
                        cn = _draw_power_tail(r, lo=65536, hi=262144, alpha=1.35)
                        out.append(self._emit_copy('memcpy', cn, self.cod_win_s, self.cod_win_d, s_al, d_al, streaming=True))
            else:
                # Hash / chain table reset (medium-to-large memset)
                v = r.random()
                if v < 0.75:
                    for _ in range(r.randrange(3, 8)):
                        if len(out) >= count:
                            break
                        mn = _draw_lognorm(r, 48, 0.75, 4, 512)
                        out.append(self._emit_memset(mn, self.cod_win_d, d_al, p_zero=0.75))
                else:
                    for _ in range(r.randrange(1, 3)):
                        if len(out) >= count:
                            break
                        mn = _draw_power_tail(r, lo=4096, hi=65536, alpha=1.25)
                        out.append(self._emit_memset(mn, self.cod_win_d, d_al, p_zero=0.88, streaming=True))

    def _phase_libc_text(self, out, count):
        r = self.rng
        s_al = (0.08, 0.20, 0.16, 0.56)
        d_al = (0.08, 0.20, 0.16, 0.56)
        while len(out) < count:
            u = r.random()
            if u < 0.28:
                p = self.lc_str_ring.pick(r)
                items = self.lc_str[p]
                for _ in range(r.randrange(3, 7)):
                    if len(out) >= count:
                        break
                    n, oa = self.lc_str_ring.pick_item(r, p, items, p_hot_line=0.72)
                    b = self.big_dst.at_page(r, self.lc_big_d.pick(r), n + 1, d_al)
                    if r.random() < 0.65:
                        out.append(('strcpy', n, 0, 0, oa, b))
                    else:
                        lim = r.randrange(n + 1) if r.random() < 0.30 else (n + 1 + r.randrange(8))
                        out.append(('strlcpy', n, lim, 0, oa, b))
            elif u < 0.48 and self.lc_strcat:
                op = r.choice(('strcat', 'strncat', 'strlcat'))
                for _ in range(r.randrange(2, 5)):
                    if len(out) >= count:
                        break
                    n, m, oa, slot = r.choice(self.lc_strcat)
                    if op == 'strcat':
                        out.append(('strcat', n, 0, m, oa, slot))
                    else:
                        room = r.randrange(n + 1) if r.random() < 0.30 else (n + 1 + r.randrange(8))
                        out.append((op, n, room if op == 'strncat' else m + room, m, oa, slot))
            elif u < 0.64:
                p = self.lc_hay_ring.pick(r)
                hl, nl, oh, ond = self.lc_hay_ring.pick_item(r, p, self.lc_hay[p], p_hot_line=0.72)
                if r.random() < 0.65:
                    out.append(('strstr', hl, 0, 0, oh, ond))
                else:
                    out.append(('memmem', hl, nl, 0, oh, ond))
            elif u < 0.76:
                p = self.lc_spn_ring.pick(r)
                n, oa, set_off = self.lc_spn_ring.pick_item(r, p, self.lc_spn[p], p_hot_line=0.75)
                out.append(('strspn', n, 0, 0, oa, set_off))
            elif u < 0.88 and self.lc_tok:
                tok_len, slot, set_off = r.choice(self.lc_tok)
                op = r.choice(('strsep', 'strtok', 'strtok_r'))
                out.append((op, tok_len, 0, 0, slot, set_off))
            else:
                v = r.random()
                if v < 0.30:
                    cn = _draw_lognorm(r, 24, 0.75, 4, 256)
                    out.append(self._emit_copy('mempcpy', cn, self.lc_big_s, self.lc_big_d, s_al, d_al))
                elif v < 0.55:
                    mn = _draw_lognorm(r, 48, 0.75, 8, 256)
                    b = self.big_dst.at_page(r, self.lc_big_d.pick(r), mn, d_al)
                    out.append(('bzero', mn, 0, 0, 0, b))
                elif v < 0.75:
                    cn = _draw_lognorm(r, 32, 0.75, 4, 256)
                    out.append(self._emit_copy('bcopy', cn, self.lc_big_s, self.lc_big_d, s_al, d_al))
                else:
                    on = _draw_lognorm(r, 128, 0.70, 16, 512)
                    out.append(self._emit_overlap(on, self.lc_big_d, d_al, p_neg=0.50))


def _phase_schedule(weights, total_calls, phase_len):
    """Build a deterministic macro-phase schedule matching `weights`."""
    names = [k for k in ARCHETYPES if weights.get(k, 0.0) > 0.0]
    wsum = sum(weights[k] for k in names)
    norm = {k: weights[k] / wsum for k in names}
    # Give each active archetype 2 warm macro-windows (or 1 if small share),
    # matching how real multi-program suites spend contiguous stretches per phase.
    slices = []
    for k in names:
        calls = int(round(norm[k] * total_calls))
        if calls <= 0:
            continue
        n_win = 2 if calls >= phase_len * 2 else 1
        base = calls // n_win
        for w in range(n_win):
            c = base + (calls - base * n_win if w == n_win - 1 else 0)
            slices.append((w, k, c))
    # Interleave pass 0 across archetypes, then pass 1
    slices.sort(key=lambda x: (x[0], ARCHETYPES.index(x[1])))
    sched = [(k, c) for _, k, c in slices]
    diff = total_calls - sum(c for _, c in sched)
    if diff != 0 and sched:
        k0, c0 = sched[-1]
        sched[-1] = (k0, max(1, c0 + diff))
    return sched


def generate_emu(src_pool, dst_pool, src_size, dst_size, big_pool, seed=2026,
                 total_calls=EMU_RECORDS, phase_len=EMU_PHASE_LEN, weights=None):
    """Generate a complete trace-free procedural workload compatible with
    dev/lab/workload.py and dev/lab/bench.c."""
    rng = random.Random(seed)
    w = DEFAULT_WEIGHTS if weights is None else weights
    world = _EmuWorld(rng, src_pool, dst_pool, src_size, dst_size, big_pool)
    out = []
    for arch, ncalls in _phase_schedule(w, total_calls, phase_len):
        out.extend(world.run_phase(arch, ncalls))
    return out


# ---- Quantitative Structural Fidelity Metrics ----


def _norm_hist(counts):
    tot = float(sum(counts))
    if tot <= 0.0:
        return [0.0] * len(counts)
    return [c / tot for c in counts]


def js_distance(p, q):
    """Square root of base-2 Jensen-Shannon divergence in [0, 1] (a true metric)."""
    sp, sq = sum(p), sum(q)
    if sp <= 0.0 and sq <= 0.0:
        return 0.0
    if sp <= 0.0 or sq <= 0.0:
        return 1.0
    div = 0.0
    for a, b in zip(p, q):
        pa = a / sp
        qb = b / sq
        m = 0.5 * (pa + qb)
        if pa > 0.0:
            div += 0.5 * pa * math.log2(pa / m)
        if qb > 0.0:
            div += 0.5 * qb * math.log2(qb / m)
    return math.sqrt(max(0.0, min(1.0, div)))


def extract_signature(records, src_data=None):
    """Compute a complete, normalized 6-axis behavioral signature (including
    both 4 KiB page reuse AND 64B cache-line reuse, plus intra-burst size
    autocorrelation) from a replayable STRL record stream."""
    nop = len(OPS)
    nbkt = len(SIZE_BUCKETS)
    op_cnt = [0.0] * nop
    tr_cnt = [0.0] * (nop * nop)
    sz_ac = [0.0, 0.0]  # [diff_16B_group, same_16B_group] | same_op
    sz_call = [0.0] * (nop * nbkt)
    sz_byte = [0.0] * (nop * nbkt)
    reuse_pg = [0.0] * len(REUSE_BUCKETS)
    reuse_cl = [0.0] * len(REUSE_BUCKETS)
    dst_al = [0.0] * 4
    src_al = [0.0] * 4
    chr_out = [0.0] * len(MEMCHR_BUCKETS)
    cmp_out = [0.0] * len(MEMCMP_BUCKETS)
    set_val = [0.0, 0.0]
    pg_cross = [0.0, 0.0]

    last_page = {}
    last_cl = {}
    prev_op = -1
    prev_n = -1
    same_op = 0
    total_bytes = 0

    for i, rec in enumerate(records):
        op_name, n, k, m, a, b = rec
        oi = OP_IDX[op_name] if isinstance(op_name, str) else op_name
        op = OPS[oi]
        op_cnt[oi] += 1.0
        if prev_op >= 0:
            tr_cnt[prev_op * nop + oi] += 1.0
            if oi == prev_op:
                same_op += 1
                sz_ac[1 if (n >> 4) == (prev_n >> 4) else 0] += 1.0
        prev_op = oi
        prev_n = n

        bk = _size_bucket(n)
        sz_call[oi * nbkt + bk] += 1.0

        eff = n
        if op == 'memchr':
            if src_data is not None and a + n <= len(src_data):
                pos = src_data.find(bytes([k & 0xff]), a, a + n)
                if pos < 0:
                    chr_out[4] += 1.0
                else:
                    hit = pos - a
                    eff = hit + 1
                    if hit <= 16:
                        chr_out[0] += 1.0
                    elif hit <= 64:
                        chr_out[1] += 1.0
                    elif hit <= 256:
                        chr_out[2] += 1.0
                    else:
                        chr_out[3] += 1.0
        elif op in ('memcmp', 'bcmp'):
            if src_data is not None and a + n <= len(src_data) and b + n <= len(src_data):
                sa = src_data[a:a + n]
                sb = src_data[b:b + n]
                if sa == sb:
                    cmp_out[3] += 1.0
                else:
                    at = 0
                    while at < n and sa[at] == sb[at]:
                        at += 1
                    eff = at + 1
                    if at <= 8:
                        cmp_out[0] += 1.0
                    elif at <= 32:
                        cmp_out[1] += 1.0
                    else:
                        cmp_out[2] += 1.0
        elif op in ('memset', 'bzero'):
            set_val[0 if (k & 0xff) == 0 else 1] += 1.0

        sz_byte[oi * nbkt + bk] += float(eff)
        total_bytes += eff

        addrs = []
        if op not in ('memset', 'bzero'):
            src_al[_align_class(a)] += 1.0
            addrs.append(('s', a))
            if eff > 0:
                pg_cross[1 if ((a & (PAGE - 1)) + min(eff, PAGE)) > PAGE else 0] += 1.0
        if op not in ('strlen', 'strnlen', 'memchr'):
            is_src_b = op in ('memcmp', 'strcmp', 'strspn', 'strcspn', 'strpbrk', 'strstr', 'memmem', 'bcmp')
            if not is_src_b:
                dst_al[_align_class(b)] += 1.0
            addrs.append(('s' if is_src_b else 'd', b))
        for tag, addr in addrs:
            pg = (tag, addr >> 12)
            prev = last_page.get(pg)
            if prev is None:
                reuse_pg[5] += 1.0
            else:
                d = i - prev
                reuse_pg[0 if d <= 8 else 1 if d <= 64 else 2 if d <= 512 else 3 if d <= 4096 else 4] += 1.0
            last_page[pg] = i

            cl = (tag, addr >> 6)
            prev_c = last_cl.get(cl)
            if prev_c is None:
                reuse_cl[5] += 1.0
            else:
                dc = i - prev_c
                reuse_cl[0 if dc <= 8 else 1 if dc <= 64 else 2 if dc <= 512 else 3 if dc <= 4096 else 4] += 1.0
            last_cl[cl] = i

    return {
        'n': len(records),
        'uniq_pages': len(last_page),
        'uniq_cl': len(last_cl),
        'self_trans': same_op / max(1, len(records) - 1),
        'eff_mb': total_bytes / 1e6,
        'totals': {
            'op': float(sum(op_cnt)),
            'markov': float(sum(tr_cnt)),
            'sz_ac': float(sum(sz_ac)),
            'size_call': float(sum(sz_call)),
            'size_byte': float(sum(sz_byte)),
            'locality': float(sum(reuse_pg)),
            'cl_locality': float(sum(reuse_cl)),
            'dst_al': float(sum(dst_al)),
            'src_al': float(sum(src_al)),
            'chr_out': float(sum(chr_out)),
            'cmp_out': float(sum(cmp_out)),
            'set_val': float(sum(set_val)),
            'pg_cross': float(sum(pg_cross)),
        },
        'op': _norm_hist(op_cnt),
        'markov': _norm_hist(tr_cnt),
        'sz_ac': _norm_hist(sz_ac),
        'size_call': _norm_hist(sz_call),
        'size_byte': _norm_hist(sz_byte),
        'locality': _norm_hist(reuse_pg),
        'cl_locality': _norm_hist(reuse_cl),
        'dst_al': _norm_hist(dst_al),
        'src_al': _norm_hist(src_al),
        'chr_out': _norm_hist(chr_out),
        'cmp_out': _norm_hist(cmp_out),
        'set_val': _norm_hist(set_val),
        'pg_cross': _norm_hist(pg_cross),
    }


def mix_signatures(sigs, weights):
    """Exact call-mixture combination of signatures weighted by per-call event rates."""
    keys = ('op', 'markov', 'sz_ac', 'size_call', 'size_byte', 'locality', 'cl_locality',
            'dst_al', 'src_al', 'chr_out', 'cmp_out', 'set_val', 'pg_cross')
    out = {'totals': {}}
    for k in keys:
        dim = len(sigs[0][k])
        acc = [0.0] * dim
        tot_w = 0.0
        for s, w in zip(sigs, weights):
            if w <= 0.0:
                continue
            rate = s['totals'][k] / max(1.0, float(s['n']))
            eff_w = w * rate
            tot_w += eff_w
            v = s[k]
            for j in range(dim):
                acc[j] += eff_w * v[j]
        out[k] = _norm_hist(acc)
        out['totals'][k] = tot_w
    out['n'] = 1.0
    out['self_trans'] = sum(s['self_trans'] * w for s, w in zip(sigs, weights))
    out['eff_mb'] = sum(s['eff_mb'] * w for s, w in zip(sigs, weights))
    return out


def structural_distance(sig_a, sig_b):
    """6-axis metric D_struct(A, B) in [0, 1] (0 = identical, lower = closer)."""
    d_op = js_distance(sig_a['op'], sig_b['op'])
    d_mk = 0.70 * js_distance(sig_a['markov'], sig_b['markov']) + 0.30 * js_distance(sig_a['sz_ac'], sig_b['sz_ac'])
    d_sc = js_distance(sig_a['size_call'], sig_b['size_call'])
    d_sb = js_distance(sig_a['size_byte'], sig_b['size_byte'])
    d_loc = 0.50 * js_distance(sig_a['locality'], sig_b['locality']) + 0.50 * js_distance(sig_a['cl_locality'], sig_b['cl_locality'])
    shape_parts = [
        js_distance(sig_a['dst_al'], sig_b['dst_al']),
        js_distance(sig_a['src_al'], sig_b['src_al']),
        js_distance(sig_a['pg_cross'], sig_b['pg_cross']),
    ]
    for k in ('chr_out', 'cmp_out', 'set_val'):
        if sum(sig_a[k]) > 0.0 and sum(sig_b[k]) > 0.0:
            shape_parts.append(js_distance(sig_a[k], sig_b[k]))
    d_sh = sum(shape_parts) / len(shape_parts)
    total = (d_op + d_mk + d_sc + d_sb + d_loc + d_sh) / 6.0
    return {
        'total': total,
        'op': d_op,
        'markov': d_mk,
        'size_call': d_sc,
        'size_byte': d_sb,
        'locality': d_loc,
        'shape': d_sh,
    }


def fit_simplex_mixture(basis_sigs, target_sig, steps=80):
    """Find convex weights alpha in Delta^K minimizing D_struct(sum alpha_k A_k, target)."""
    k = len(basis_sigs)
    best_i = min(range(k), key=lambda i: structural_distance(basis_sigs[i], target_sig)['total'])
    w = [0.0] * k
    w[best_i] = 1.0
    cur = structural_distance(basis_sigs[best_i], target_sig)['total']
    step = 0.25
    for _ in range(steps):
        improved = False
        for i in range(k):
            for j in range(k):
                if i == j or w[j] <= 1e-6:
                    continue
                delta = min(step, w[j])
                w2 = list(w)
                w2[i] += delta
                w2[j] -= delta
                d = structural_distance(mix_signatures(basis_sigs, w2), target_sig)['total']
                if d + 1e-6 < cur:
                    w = w2
                    cur = d
                    improved = True
        if not improved:
            step *= 0.5
            if step < 0.005:
                break
    return w, cur


def _unpack_real_programs(workload_mod):
    pack_path = HERE / 'real_calls.bin.xz'
    raw = lzma.decompress(pack_path.read_bytes())
    assert raw[:4] == b'STRR'
    _, count = struct.unpack_from('<II', raw, 4)
    pfmt = workload_mod.PACK_FMT
    psz = workload_mod.PACK_SZ
    recs = [struct.unpack_from(pfmt, raw, 12 + i * psz) for i in range(count)]

    names = ('sqlite3', 'bash', 'sort', 'xmllint', 'find', 'brotli', 'zstd')
    pmax, cur = [], 0
    for r in recs:
        for p in (r[7], r[8]):
            if p > cur:
                cur = p
        pmax.append(cur)
    smin = [0] * count
    cur = 10**9
    for i in range(count - 1, -1, -1):
        for p in (recs[i][7], recs[i][8]):
            if p and p < cur:
                cur = p
        smin[i] = cur
    bounds = [0]
    for i in range(1, count):
        if smin[i] > pmax[i - 1] and i - bounds[-1] > 1000:
            bounds.append(i)
    bounds.append(count)
    assert len(bounds) - 1 == len(names), f'expected {len(names)} programs, found {len(bounds) - 1}'

    out = {}
    for name, lo, hi in zip(names, bounds[:-1], bounds[1:]):
        sub = recs[lo:hi]
        src = workload_mod.Pool(16 << 20)
        rng = random.Random(1)
        replayed = _replay_packed_slice(sub, rng, src, workload_mod)
        out[name] = (replayed, bytes(src.data))
    return out


def _replay_packed_slice(sub, rng, src, wm):
    cache = {}
    out = []

    def place_aligned(blob, align64):
        need = align64 & 63
        pad = (need - (src.pos & 63)) & 63
        if src.pos + pad + len(blob) + 64 > len(src.data):
            return None
        src.pos += pad
        off = src.pos
        src.data[off:off + len(blob)] = blob
        src.pos += len(blob)
        return off

    def map_big(base, pid, off, n):
        max_start = wm.BIG_POOL - n - 64
        if max_start <= 0:
            return base
        p = ((pid * PAGE) + off) % max_start
        a = (p & ~63) | (off & 63)
        if a + n > wm.BIG_POOL:
            a = max(0, (max_start & ~63) | (off & 63))
            if a + n > wm.BIG_POOL:
                a = 0
        return base + a

    for op_i, flags, slen, _, n, k, m, dp, sp, doff, soff, samp in sub:
        op = OPS[op_i]
        align_s, align_d = soff & 63, doff & 63
        if op in ('memcpy', 'memmove', 'mempcpy'):
            out.append((op, n, 0, 0, map_big(wm.SRC_SIZE, sp, soff, n), map_big(wm.DST_SIZE, dp, doff, n)))
        elif op == 'memmove_overlap':
            neg = (m >> 31) & 1
            delta = m & 0x7fffffff
            if delta == 0 or delta >= n or n + delta + 64 >= wm.BIG_POOL:
                continue
            base = map_big(wm.DST_SIZE, dp, soff, n + delta)
            out.append(('memmove_overlap', n, 0, 0, base + delta, base) if neg else ('memmove_overlap', n, 0, 0, base, base + delta))
        elif op == 'memset':
            out.append(('memset', n, k & 0xff, 0, 0, map_big(wm.DST_SIZE, dp, doff, n)))
        elif op == 'strlen':
            n_cap = min(n, 4096)
            key = ('strlen', n_cap, sp, align_s)
            off = cache.get(key)
            if off is None:
                off = place_aligned(_rand_text(rng, n_cap) + b'\0', align_s) or cache.get(('strlen_fb', n_cap))
                if off is None:
                    continue
                cache[key] = off
                cache.setdefault(('strlen_fb', n_cap), off)
            out.append(('strlen', n_cap, 0, 0, off, 0))
        elif op == 'strnlen':
            n_cap = min(n, 4096)
            lim = min(k, 8192)
            s_len = n_cap + (16 if flags else 0)
            key = ('strnlen', s_len, sp, align_s)
            off = cache.get(key)
            if off is None:
                off = place_aligned(_rand_text(rng, s_len) + b'\0', align_s) or cache.get(('strnlen_fb', s_len))
                if off is None:
                    continue
                cache[key] = off
                cache.setdefault(('strnlen_fb', s_len), off)
            out.append(('strnlen', s_len, lim, 0, off, 0))
        elif op == 'memcmp':
            n_cap = min(n, 4096)
            at = min(k, n_cap) if flags else n_cap
            key = ('memcmp', n_cap, at, sp, align_s, align_d)
            pair = cache.get(key)
            if pair is None:
                ab = rng.randbytes(n_cap)
                bb = bytearray(ab)
                if at < n_cap:
                    bb[at] ^= 0x01
                oa = place_aligned(ab, align_s)
                ob = place_aligned(bytes(bb), align_d) if oa is not None else None
                pair = (oa, ob) if ob is not None else cache.get(('memcmp_fb', n_cap, at))
                if pair is None:
                    continue
                cache[key] = pair
                cache.setdefault(('memcmp_fb', n_cap, at), pair)
            out.append(('memcmp', n_cap, 0, 0, pair[0], pair[1]))
        elif op == 'strcmp':
            at = min(n, 4096)
            key = ('strcmp', at, flags, sp, align_s, align_d)
            pair = cache.get(key)
            if pair is None:
                pref = _rand_text(rng, at)
                if flags:
                    a_s, b_s, alen = pref + b'a' + _rand_text(rng, 4) + b'\0', pref + b'b' + _rand_text(rng, 4) + b'\0', at + 5
                else:
                    a_s, b_s, alen = pref + b'\0', pref + b'\0', at
                oa = place_aligned(a_s, align_s)
                ob = place_aligned(b_s, align_d) if oa is not None else None
                pair = (alen, oa, ob) if ob is not None else cache.get(('strcmp_fb', at, flags))
                if pair is None:
                    continue
                cache[key] = pair
                cache.setdefault(('strcmp_fb', at, flags), pair)
            out.append(('strcmp', pair[0], 0, 0, pair[1], pair[2]))
        elif op == 'memchr':
            n_cap = min(n, 4096)
            at = min(m, n_cap) if flags else n_cap
            ch = (k & 0xff) or 0x01
            fill = ord('z') if ch != ord('z') else ord('a')
            key = ('memchr', n_cap, at, ch, sp, align_s)
            off = cache.get(key)
            if off is None:
                buf = bytearray([fill] * n_cap)
                if at < n_cap:
                    buf[at] = ch
                off = place_aligned(bytes(buf), align_s) or cache.get(('memchr_fb', n_cap, at, ch))
                if off is None:
                    continue
                cache[key] = off
                cache.setdefault(('memchr_fb', n_cap, at, ch), off)
            out.append(('memchr', n_cap, ch, 0, off, 0))
        elif op in ('strspn', 'strcspn', 'strpbrk'):
            n_cap = min(n, 4096)
            sbytes = bytes(b for b in samp[:slen] if b != 0)[:7] or b','
            set_off = cache.get(('set', sbytes))
            if set_off is None:
                set_off = place_aligned(sbytes + b'\0', 0)
                if set_off is None:
                    continue
                cache[('set', sbytes)] = set_off
            key = (op, n_cap, sbytes, flags, sp, align_s)
            off = cache.get(key)
            if off is None:
                others = [b for b in LETTERS if b not in sbytes] or [ord('A')]
                tail = bytes([sbytes[0]]) + b'x\0' if flags else b'\0'
                s_data = bytes(rng.choices(others, k=n_cap)) + tail
                off = place_aligned(s_data, align_s) or cache.get((op + '_fb', n_cap, sbytes, flags))
                if off is None:
                    continue
                cache[key] = off
                cache.setdefault((op + '_fb', n_cap, sbytes, flags), off)
            out.append((op, n_cap, 0, 0, off, set_off))
    return out


def eval_structural(seed=2026):
    """Run full structural (including 64B cache-line reuse & burst size coherence),
    per-program spanning, and LOPO fidelity evaluation."""
    sys.path.insert(0, str(HERE))
    import workload as wm

    print('Building workload segments (cut, full, real, emu) ...', flush=True)
    src_b, dst_b, trace, calls, blocks, _ = wm.generate(seed=1)
    seg_map = {name: (first, count) for name, first, count, _, _ in blocks}
    cut_recs = trace[:calls]
    full_recs = trace[seg_map['full'][0]:seg_map['full'][0] + seg_map['full'][1]]
    real_recs = trace[seg_map['real'][0]:seg_map['real'][0] + seg_map['real'][1]]
    emu_recs = trace[seg_map['emu'][0]:seg_map['emu'][0] + seg_map['emu'][1]]

    sig_cut = extract_signature(cut_recs, src_b)
    sig_full = extract_signature(full_recs, src_b)
    sig_real = extract_signature(real_recs, src_b)
    sig_emu = extract_signature(emu_recs, src_b)

    progs = _unpack_real_programs(wm)
    prog_sigs = {name: extract_signature(recs, sdata) for name, (recs, sdata) in progs.items()}
    total_p = sum(s['n'] for s in prog_sigs.values())
    p_weights = [prog_sigs[k]['n'] / total_p for k in progs]
    sig_real_all = mix_signatures([prog_sigs[k] for k in progs], p_weights)
    sig_real_eq = mix_signatures([prog_sigs[k] for k in progs], [1.0 / len(progs)] * len(progs))

    print('\n=== 1. Aggregate Structural Fidelity D_struct (0 = identical, lower is better) ===')
    hdr = (f"{'workload':10s} | {'TOTAL':>6s} | {'op':>5s} {'mkov':>5s} {'sz_c':>5s} {'sz_b':>5s} {'loc':>5s} {'shp':>5s} "
           f"| {'self%':>5s} {'szAC%':>5s} {'pg<=8':>5s} {'cl<=8':>5s} {'effMB':>5s}")
    for target_name, target_sig in (('real (bench segment)', sig_real), ('real (all 7, weighted)', sig_real_all), ('real (all 7, equal-wt)', sig_real_eq)):
        print(f'\nTarget: {target_name}')
        print(hdr)
        print('-' * len(hdr))
        for label, sig in (('emu', sig_emu), ('full', sig_full), ('cut', sig_cut)):
            d = structural_distance(sig, target_sig)
            print(f"{label:10s} | {d['total']:6.3f} | {d['op']:5.3f} {d['markov']:5.3f} {d['size_call']:5.3f} "
                  f"{d['size_byte']:5.3f} {d['locality']:5.3f} {d['shape']:5.3f} | "
                  f"{sig['self_trans']*100:5.1f} {sig['sz_ac'][1]*100:5.1f} {sig['locality'][0]*100:5.1f} "
                  f"{sig['cl_locality'][0]*100:5.1f} {sig['eff_mb']:5.1f}")

    basis_sigs = []
    for arch in ARCHETYPES:
        asrc = wm.Pool(8 << 20)
        adst = wm.Pool(wm.DST_SIZE)
        arecs = generate_emu(asrc, adst, wm.SRC_SIZE, wm.DST_SIZE, wm.BIG_POOL, seed=seed,
                             total_calls=32768, phase_len=16384, weights={arch: 1.0})
        basis_sigs.append(extract_signature(arecs, bytes(asrc.data)))

    print('\n=== 2. Per-Program Spanning Fidelity (6 trace-free archetypes vs each real program) ===')
    print(f"{'program':10s} | {'D(span,P)':>9s} {'D(emu,P)':>8s} {'D(full,P)':>9s} | top archetype mixture")
    print('-' * 88)
    span_errs, emu_errs, full_errs = [], [], []
    for name in progs:
        psig = prog_sigs[name]
        w_fit, d_span = fit_simplex_mixture(basis_sigs, psig)
        d_emu = structural_distance(sig_emu, psig)['total']
        d_full = structural_distance(sig_full, psig)['total']
        span_errs.append(d_span)
        emu_errs.append(d_emu)
        full_errs.append(d_full)
        mix_str = ', '.join(f'{ARCHETYPES[i]}:{w_fit[i]*100:.0f}%' for i in sorted(range(len(w_fit)), key=lambda i: -w_fit[i]) if w_fit[i] >= 0.05)
        print(f'{name:10s} | {d_span:9.3f} {d_emu:8.3f} {d_full:9.3f} | {mix_str}')
    print('-' * 88)
    print(f"{'MEAN':10s} | {sum(span_errs)/len(span_errs):9.3f} {sum(emu_errs)/len(emu_errs):8.3f} {sum(full_errs)/len(full_errs):9.3f} |")

    print('\n=== 3. Leave-One-Program-Out (LOPO) Barycenter Distance ===')
    lopo_emu, lopo_full = [], []
    for hold in progs:
        kept = [k for k in progs if k != hold]
        tot = sum(prog_sigs[k]['n'] for k in kept)
        sub_sig = mix_signatures([prog_sigs[k] for k in kept], [prog_sigs[k]['n'] / tot for k in kept])
        de = structural_distance(sig_emu, sub_sig)['total']
        df = structural_distance(sig_full, sub_sig)['total']
        lopo_emu.append(de)
        lopo_full.append(df)
        print(f'  drop {hold:8s}: D(emu, real\\{hold}) = {de:.3f}  vs  D(full) = {df:.3f}  (ratio {df/de:.2f}x closer)')
    print(f'  LOPO mean:    emu = {sum(lopo_emu)/len(lopo_emu):.3f},  full = {sum(lopo_full)/len(lopo_full):.3f}')
    return {
        'emu_vs_real': structural_distance(sig_emu, sig_real)['total'],
        'full_vs_real': structural_distance(sig_full, sig_real)['total'],
        'cut_vs_real': structural_distance(sig_cut, sig_real)['total'],
        'emu_vs_real_all': structural_distance(sig_emu, sig_real_all)['total'],
        'full_vs_real_all': structural_distance(sig_full, sig_real_all)['total'],
        'span_mean': sum(span_errs) / len(span_errs),
    }


def _rankdata(xs):
    order = sorted(range(len(xs)), key=lambda i: xs[i])
    ranks = [0.0] * len(xs)
    i = 0
    while i < len(xs):
        j = i
        while j + 1 < len(xs) and xs[order[j + 1]] == xs[order[i]]:
            j += 1
        r = 0.5 * (i + j) + 1.0
        for k in range(i, j + 1):
            ranks[order[k]] = r
        i = j + 1
    return ranks


def _pearson(xs, ys):
    mx, my = sum(xs) / len(xs), sum(ys) / len(ys)
    num = sum((x - mx) * (y - my) for x, y in zip(xs, ys))
    dx = math.sqrt(sum((x - mx) ** 2 for x in xs))
    dy = math.sqrt(sum((y - my) ** 2 for y in ys))
    return num / (dx * dy) if dx > 0 and dy > 0 else 0.0


def _spearman(xs, ys):
    return _pearson(_rankdata(xs), _rankdata(ys))


def eval_hardware(binary=None, workload_path=None, cpu=2, workers='auto', presets=None, repeats=3, clock='hold'):
    """Measure hardware predictive fidelity across diverse library configs:
      1. Spearman rho, Pearson r, MAE(pp) of median net % vs glibc across `repeats` runs
         (emu vs real, full vs real, cut vs real) plus run-to-run spread stability.
      2. Hardware cycle-attribution cosine similarity from --diagnose (rdtsc per op x bucket)
    """
    binary = Path(binary or (ROOT / '.build/lab/bench'))
    workload_path = Path(workload_path or (ROOT / '.build/lab/workload.bin'))
    if presets is None:
        presets = ['auto', 'evex512', 'evex', 'avx2', 'sse42', 'base', 'no_nt', 'rep_copy', 'sse2_cmp', 'sse2_str', 'sse2_copy']

    freq_state = ROOT / '.lab/freq.state'
    freq_state.parent.mkdir(parents=True, exist_ok=True)
    fixed = False
    if clock == 'hold':
        r = subprocess.run(['sudo', sys.executable, str(HERE / 'freq.py'), 'fix', '--state', str(freq_state)],
                           capture_output=True, text=True)
        fixed = r.returncode == 0
    runs = collections.defaultdict(lambda: collections.defaultdict(list))
    diag_ticks = collections.defaultdict(lambda: collections.Counter())
    try:
        cmd = [str(binary), '--workload', str(workload_path), '--cpu', str(cpu), '--workers', workers, '--diagnose']
        out = subprocess.check_output(cmd, text=True)
        for ln in out.splitlines():
            if not ln.startswith('D '):
                continue
            kv = dict(p.split('=', 1) for p in ln.split()[1:])
            diag_ticks[kv['what']][(kv['op'], kv['bucket'])] += int(kv['glibc_ticks'])

        for rep in range(repeats):
            # Counterbalance preset order across repeats to cancel thermal/drift bias
            order = presets if (rep % 2 == 0) else list(reversed(presets))
            for preset in order:
                cmd = [str(binary), '--workload', str(workload_path), '--cpu', str(cpu), '--workers', workers,
                       '--preset', preset, '--accept']
                pout = subprocess.check_output(cmd, text=True)
                last = {}
                for ln in pout.splitlines():
                    if not ln.startswith('A '):
                        continue
                    kv = dict(p.split('=', 1) for p in ln.split()[1:])
                    last[kv['what']] = float(kv['net_ppm']) / 1e4
                for seg, val in last.items():
                    runs[preset][seg].append(val)
            print(f'  completed repeat {rep + 1}/{repeats}', flush=True)
    finally:
        if clock == 'hold' and (fixed or freq_state.exists()):
            subprocess.run(['sudo', sys.executable, str(HERE / 'freq.py'), 'restore', '--state', str(freq_state)],
                           capture_output=True, text=True)

    def med(vs):
        s = sorted(vs)
        return s[len(s) // 2]

    results = {p: {seg: med(vs) for seg, vs in segs.items()} for p, segs in runs.items()}
    print(f'\n=== Per-Preset Median Net % vs glibc ({repeats} counterbalanced repeats) ===')
    for preset in presets:
        row = results[preset]
        print(f"  preset={preset:10s}: " + '  '.join(f'{s}={row.get(s, float("nan")):+6.2f}%' for s in ('real', 'emu', 'full', 'cut')))

    if repeats > 1:
        print('\n=== Repeatability (mean & max run-to-run spread across presets, lower is better) ===')
        for seg in ('emu', 'real', 'full', 'cut'):
            spreads = [max(runs[p][seg]) - min(runs[p][seg]) for p in presets if seg in runs[p]]
            if spreads:
                print(f'  {seg:6s}: mean_spread={sum(spreads)/len(spreads):5.2f} pp, max_spread={max(spreads):5.2f} pp')

    print('\n=== Hardware Cycle-Share Fidelity (--diagnose rdtsc ticks per op x bucket) ===')
    keys = sorted(set().union(*(d.keys() for d in diag_ticks.values())))

    def vec_of(name):
        d = diag_ticks[name]
        tot = sum(d.values()) or 1.0
        return [d[k] / tot for k in keys]

    def cosine(u, v):
        nu = math.sqrt(sum(x * x for x in u))
        nv = math.sqrt(sum(x * x for x in v))
        return sum(x * y for x, y in zip(u, v)) / (nu * nv) if nu > 0 and nv > 0 else 0.0

    v_real = vec_of('real')
    for cand in ('emu', 'full'):
        if cand not in diag_ticks:
            continue
        vc = vec_of(cand)
        print(f'  {cand:6s} vs real: cosine={cosine(vc, v_real):.4f}, JSDist={js_distance(vc, v_real):.4f}')

    print('\n=== Cross-Config Hardware Ranking Fidelity (median net % vs glibc) ===')
    for cand in ('emu', 'full', 'cut'):
        xs = [results[p][cand] for p in presets if 'real' in results[p] and cand in results[p]]
        ys = [results[p]['real'] for p in presets if 'real' in results[p] and cand in results[p]]
        rho = _spearman(xs, ys)
        r_p = _pearson(xs, ys)
        mae = sum(abs(x - y) for x, y in zip(xs, ys)) / len(xs)
        bias = sum(x - y for x, y in zip(xs, ys)) / len(xs)
        cmae = sum(abs((x - bias) - y) for x, y in zip(xs, ys)) / len(xs)
        print(f'  {cand:6s} vs real: Spearman rho={rho:+.4f}, Pearson r={r_p:+.4f}, MAE={mae:5.2f} pp, centered_MAE={cmae:5.2f} pp, bias={bias:+5.2f} pp')


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--eval', action='store_true', help='evaluate structural, per-program spanning, and LOPO metrics')
    ap.add_argument('--eval-hw', action='store_true', help='evaluate hardware ranking & cycle-attribution fidelity')
    ap.add_argument('--seed', type=int, default=2026)
    ap.add_argument('--binary', default='')
    ap.add_argument('--workload', default='')
    ap.add_argument('--cpu', type=int, default=2)
    ap.add_argument('--workers', default='auto')
    ap.add_argument('--repeats', type=int, default=3)
    ap.add_argument('--clock', choices=('hold', 'free'), default='hold')
    args = ap.parse_args()

    if not args.eval and not args.eval_hw:
        args.eval = True
    if args.eval:
        eval_structural(seed=args.seed)
    if args.eval_hw:
        eval_hardware(binary=args.binary or None, workload_path=args.workload or None,
                      cpu=args.cpu, workers=args.workers, repeats=args.repeats, clock=args.clock)
    return 0


if __name__ == '__main__':
    sys.exit(main())
