# str

[![CI](https://github.com/NikoMalik/str/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/NikoMalik/str/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

x86-64 ELF string and memory functions with the System V C ABI, written in
Intel syntax for the GNU and Clang assemblers

## Use in another project

Copy `str.S`, the `asm/` directory and `LICENSE` together
Compile the top-level file once, the files under `asm/` share local symbols

```fish
cc -c str.S -o libstr.o
ar rcs libstr.a libstr.o
```

For a single portable source file, expand the includes before copying

```fish
cc -E -P str.S -o libstr.S
clang -c libstr.S -o libstr.o
```

The object has no undefined symbols and needs no CPU flags, Python or
generated configuration. It starts with an SSE2 table. The ELF constructor
selects a bundle and size thresholds using CPUID and cache information.
If the loader skips constructors, call `str_dispatch()` once before starting
threads. `str_choose()->name` gives the active bundle

The default symbols have the `str_` prefix, for example `str_memcpy`
and `str_strlen`. See [the C declarations](dev/lab/str_abi.h)

Every function is also exported under its libc name, so linking the object
replaces the libc versions in the program and in the shared libraries it
loads. Fortified calls such as `__memcpy_chk` still go to libc.
Assemble with `-DSTR_PREFIX_ONLY` to keep only the `str_` names

```fish
cc -DSTR_PREFIX_ONLY -c str.S -o libstr.o
```

- Memory operations include `memcpy`, `memmove`, `memset`, `memcmp`, `memchr`,
  `memmem`, `mempcpy`, `bcmp`, `bcopy`, `bzero` and `explicit_bzero`
- String operations include `strlen`, `strnlen`, `strcmp`, `strcpy`, `strcat`,
  `strncat`, `strlcpy`, `strlcat`, `strspn`, `strcspn`, `strpbrk`, `strsep`,
  `strtok`, `strtok_r` and `strstr`

For binary keys and values use the length-based memory operations.
Lengths use 64-bit `size_t`, including 4294967296 bytes. Zero bytes are data.
Use `memmove` when the source and destination overlap

## Layout

Each primitive lives in its own file under `asm/` with all its ISA variants.
The shared copy and fill loops live in `copy.S` and `fill.S`. The two-way
search for both `memmem` and `strstr` lives in `strstr.S`. The other wrappers
live in `derived.S`

`dispatch.S` selects the CPU bundle, `pick.S` selects size-dependent loops
with the rule tables that `dev/rules.py` generates into `pick_rules.S`,
and `tables.S` contains the dispatch table, bundles and constants.
The dispatcher computes the ISA index, cache profile and missing flags once for all
five families. Each rule has only lower bounds on the size class.
When a rule matches, it stays eligible for all larger sizes. The picker
also returns the earliest failed bound of any higher-priority rule
with matching CPU flags. The dispatcher can skip straight to that
class when building the next range.
Numbered assembler subsections keep the measured function order across
source files. The copy implementations start on 256-byte boundaries to
limit padding between bundles. The JCC variants keep their local alignment

EVEX, EVEX_JCC and EVEX512 share the implementations of `strlen`, `strnlen`,
`strcmp` and `memchr`. Their public entries check the selected pointer and
fall through to the shared code on a match. The jump through the slot for
other bundles and calls before dispatch sits just before the aligned entry.
The shared code keeps the JCC alignment and uses the same aligned tails
for long strings

The public entry points follow the System V ABI. The dispatch slots
are internal. A wrapper can keep arguments in caller-saved registers
across a call to a known implementation. For example, `strlcpy` keeps
arguments in R9 through R11 across `strlen`, and EVEX `strcat` keeps
its source in RDX. A replacement for such a slot must preserve those
registers too. Use `str_dispatch()` to select the complete configuration
including the short copy width

SSE2 and SSE4.2 `strlen` use four 16-byte loads when the first 64 bytes
fit on the page, and one aligned vector at a time near the page end.
AVX2, AVX2_JCC and all three EVEX bundles compare two 32-byte halves. A conditional
move selects the start of the string or, in the last cache line of the
page, the start of that line. A shift discards matches before the
string. A single bit scan on the combined mask gives the length for
short strings. The carry flag from `tzcnt` indicates an empty mask.
After a miss, EVEX `strlen` checks the next two aligned cache lines
together. If the second line would start a new page, the first line
is checked twice. The search then checks up to five more lines
individually before entering the long string loop.
All five bundles use the same initial window in `strnlen`.
They skip all loads for a zero limit, clamp a match to the limit
and check the remaining length before reading another cache line

AVX2 and AVX2_JCC share one `memchr` implementation. It uses the same
two 32-byte probes, shifting out matches before the input near a page
boundary. Subtracting the skipped prefix from the window size keeps the
length comparison safe even for `SIZE_MAX`

`strlcpy` and `strlcat` share a macro that measures the full source with
`strlen` and copies as many bytes as will fit. On truncation
it reserves the last byte for the NUL. The destination length from
`strnlen` gives `strlcat` both the append address and the remaining space.
EVEX512 copies up to 64 bytes with a scalar first byte and a
masked remainder, then adds a NUL. Both functions return the full
length even when no space remains

`strncat` finds the end of the destination with `strlen` and the number
of bytes to append with `strnlen`. On EVEX512 a single masked load
and store copy up to 64 bytes, followed by a scalar NUL. For longer
copies and other profiles the function writes the NUL first and
calls `memcpy`. The source can end at the limit without a terminator

On SSE2, SSE4.2, AVX2 and AVX2_JCC, `strcmp` and short `memcmp` check
the larger of the two page offsets before reading the first 32 bytes.
This avoids unnecessary slow paths when the two offsets have different
high bits. AVX2 and AVX2_JCC `strcmp` reuse this maximum for the 128-byte
check before continuing with the tail. The three EVEX bundles reuse
the maximum in `strcmp` for the 224-byte check and for masking a
partial first window at the page boundary

On AVX2 and AVX2_JCC, the short `memcmp` path keeps the first `n - 1`
bits of the equality mask for lengths 1 through 32. EVEX, EVEX_JCC
and EVEX512 use two masked 32-byte comparisons to produce a single
equality mask for the first `n - 1` bytes for lengths 1 through 64.
Incrementing the mask carries to the first mismatch or the last byte.
The function subtracts the two bytes at that position, giving zero
when the buffers match. For 65 through 128 bytes, the carry flag from
`tzcnt` selects the first mismatch across two 64-byte windows. For larger
buffers the first mask is tested directly in a mask register.
A zero length skips all loads. The `bcmp`
entry jumps directly through the same dispatch slot as `memcmp`

For inputs of at least 512 bytes, the non-JCC EVEX comparison loop
checks eight vectors at a time. It combines the differences in each
half and tests both masks together. On a mismatch, `tzcnt` and conditional
moves select the earliest differing byte. The final block ends at the
input limit and can overlap bytes already known to be equal

In the first 16-byte block of EVEX512 `strcspn`, the NUL search and
the set lookup run independently. A conditional move selects the
first set match when one precedes the NUL. For sets of one to three
bytes, a longer scan broadcasts each delimiter once and checks 64
bytes at a time for a delimiter or NUL. It keeps the 16-byte scan
if the next block starts in the last cache line of a page

`strpbrk`, `strsep`, `strtok` and `strtok_r` call the selected
`strcspn` implementation through its dispatch slot. Both tokenizers
also call `strspn` through its slot. This removes a jump through
each public entry. The internal implementations preserve R10 and
R11 so the callers can keep their arguments in registers. A shared
macro lets a new tokenization fall through to the span calls and
uses the token length directly to test and overwrite a delimiter.
The resume and end-of-string cases branch out of this path

For 1 through 64 bytes, `memcpy` and `memmove` share a short copy path.
An unsigned comparison of the last index `n - 1` excludes zero.
Each bundle supplies a masked copy width of 0, 32 or 64 bytes.
Dispatch copies it alongside the ISA requirements so the short path
can select the width with a single comparison. The 64-byte path
falls through, and the smaller widths reuse the comparison flags.
EVEX512 loads the two endpoints as bytes and uses a masked ZMM load
and store for the interior. For one or two bytes the mask is empty.
EVEX and EVEX_JCC use a masked YMM operation through 32 bytes and
two YMM loads and stores for 33 through 64 bytes.
All loads precede the stores, so either direction of overlap is safe
for `memmove`. A zero length returns without touching either buffer.
Above 64 bytes each entry jumps to its own dispatch slot

Before dispatch and on bundles without masked copies, lengths 1 through 3
copy bytes at indices 0, `n / 2` and `n - 1`. For disjoint buffers,
four loads cover lengths 4 through 15 with 4-byte words and 16 through
64 with XMM vectors. For a load of width `W` the offsets are 0, `q`,
`2 * q` and `n - W`, where `q` is the nearest integer to `(n - W) / 3`.
For overlapping buffers, lengths 4 through 8 use two 4-byte loads,
9 through 15 use two 8-byte loads, 16 through 32 use two XMM loads
and 33 through 64 use four XMM loads.

For disjoint copies of at least 64 KiB with matching page offsets,
the SSE2 loop uses `rep movsq` and an 8-byte store covering the remainder

For disjoint buffers, `memmove` can reuse the size checks in `memcpy`.
All bundles check the third size limit before selecting the fourth
copy loop. The AVX2 loop checks page offsets from 8 KiB onward.
Equal offsets use the same `rep movsq` path as SSE2. When the destination
is 1 to 511 bytes ahead of the source modulo 4096, the loop holds
256 bytes in registers while loading the next block. It prefetches up
to one page ahead and clamps the hints to the source buffer

The AVX2 `rep movsb` kernel checks the page offsets before loading
the first cache line. It uses the same pipelined loop for offsets
1 through 511 and sizes from 8 KiB up to but excluding 64 KiB.
For matching page offsets from 64 KiB up to but excluding 256 KiB,
the SSE2 and AVX2 loops and the AVX2 string kernel share a split
`rep movsq` path. It copies the last 24 KiB of whole words, the middle,
then the first 24 KiB to keep the start hot for a forward read

EVEX and EVEX512 `mempcpy` and `bcopy` share the scalar endpoints and
masked middle for 1 to 32 bytes. For 33 to 64 bytes they use two YMM
loads followed by two stores. On other bundles `mempcpy` also uses
the first, middle and last byte for lengths 1 through 3.
For lengths 65 through 512, EVEX512 `memcpy` and `mempcpy` load the
first and last 64 bytes before testing the 128-byte threshold. They
reuse both blocks on the longer paths and finish all loads before
writing the destination

For a short string whose first 64 source bytes and corresponding
destination window each fit on one page, EVEX512 `strcpy` and the
short path of `strcat` copy the interior with a masked ZMM store.
Scalar stores write the first byte and the terminating NUL. This lets
a caller read either end immediately after the copy

EVEX512 `memset` returns immediately for zero bytes. For 1 through 64
bytes it fills the middle with a masked ZMM store and writes both ends
with scalar stores. A masked store can be slow if its window reaches
an inaccessible page, even when the mask excludes that page. In the
lower half of a 4 KiB page the window starts at the destination.
In the upper half it ends at the end of the fill. Moving the window
back by `64 - n` bytes and shifting the mask left by the same number
of bits keeps the active bytes unchanged

For 65 to 512 bytes, EVEX512 `memset` fills the tail before the head.
The next three ranges use up to 17 ZMM stores for 513 to 1024 bytes,
33 for 1025 to 2048 and 65 for 2049 to 4096. The head starts at the
destination and continues at the next cache line. The tail starts at
the last 512, 1024 or 2048 bytes, rounded down to a cache line.
If the head and tail start in the same cache line, the head covers
the tail and the second set of stores is skipped. One final store
covers the last 64 bytes. Larger fills use the selected loop.
The EVEX512 vector loop writes one initial block, then four aligned
cache lines per iteration. It rounds the tail down to a cache line
and writes the last 64 bytes separately

Above 4096 bytes, if the first dispatch range selects `fill_rep`,
EVEX512 `memset` writes the last 64 bytes first. It rounds the end
address down to a cache line boundary and uses `rep stosb` from the
original destination to that boundary. Other ranges and kernels keep
their usual dispatch path

The EVEX512 forward and backward copy kernels share a path for
513 through 1024 bytes. Two 512-byte windows cover the whole input.
Loading both windows into ZMM registers before the first store
handles overlap in either direction without a loop

The EVEX512 forward copy loop processes 256 bytes per iteration. It
aligns the source for copies through 16 KiB and the destination for
larger copies. The backward loop aligns the source end through 1 MiB
and the destination end for larger moves. It moves two cache lines
at a time within each 256-byte block and loads each pair
before storing it. Both loops save the unaligned edges before the
first store so they also work with overlapping buffers

On CPUs with ZMM, ERMS, FSRM and an inclusive L3 cache, backward
overlapping moves above 512 bytes use 64-byte vectors. With a 512 KiB L2
and a 12 MiB L3, the following thresholds apply

- Non-overlapping copies on non-AMD CPUs use three ranges above 1024
  bytes. With a 1 MiB L3 share, the ZMM loop runs through 4 KiB, then
  `rep movsb` through 2 MiB and `copy_no_nt2` for all larger copies.
  The cuts are L2 / 128 and twice the L3 share. Fleet still benchmarks
  `copy_no_ntb` as a candidate. When the second slot selects
  `copy_no_rep_avx2`, EVEX512 shares this path across `memcpy`, `mempcpy`
  and non-overlapping `memmove`. If the low 32 bits of `dst - src` are
  in 1..255, it copies backwards with 64-byte vectors to avoid a slow
  `rep movsb` when the addresses are nearly 4 GiB apart or a multiple
  of that distance. Otherwise an aligned
  destination goes straight to `rep movsb`. For an unaligned destination,
  it saves the first 64 bytes in one ZMM register, copies from the next
  cache line and writes the saved bytes last
- Forward overlapping moves on non-AMD CPUs use five ranges above 1024
  bytes. With a 1 MiB L3 share, the ZMM loop runs through 4 KiB, then
  `rep movsb` through 64 KiB, the ZMM loop through 2 MiB and `rep movsb`
  through 8 MiB. Larger moves use streaming stores for gaps of at least
  256 bytes. The second range shares the destination alignment code with
  `memcpy` for gaps of at least 64 bytes
- `memchr` keeps 64-byte vectors for long scans even beyond the L3 cache
- Fills switch to `rep stosb` above 4 KiB and to streaming stores
  above 4 MiB, computed as `1 << (l3_log2 - 2)`

Other CPUs use rules from the GitHub runner measurements

- Dispatch sets `STR_FAST_REP` on AMD CPUs of family 0x1A and later,
  which is Zen 5. Zen 4 reports the same features and cache sizes, but
  its `rep movsb` is slow, so the rules below check this flag
- Zen 5 CPUs with ZMM copy without overlap with `rep movsb` from L2 / 64
  and forward overlapping moves from L2 / 32. Smaller copies use the ZMM
  loop. Zen 4 keeps the 32-byte loops
- Zen 5 CPUs with ZMM, ERMS, FSRM and an L3 share of at least 8 times the L2,
  such as the Ryzen 7 9800X3D, copy without overlap with the ZMM loop
  and use streaming stores above twice the L3 share. In the first range,
  disjoint copies of 8 to under 64 KiB keep loads 512 bytes ahead of
  stores when `(dst - src) mod 4096` is below 512. This avoids false
  dependencies between loads and stores with similar page offsets.
  The loop alternates two banks of eight ZMM registers and prefetches
  16 lines 3 KiB ahead while the full 1 KiB window fits in the
  source. It then copies seven aligned
  destination lines before the end and finishes the remaining full
  blocks without prefetching. The final 64 bytes are already in place.
  Disjoint copies of 64 through 512 KiB use the backward loop when the
  source and destination have different offsets within a cache line.
  At matching page offsets, copies of 64 to under 96 KiB use
  `rep movsb` for the last 24 KiB, then the middle and finally the
  first 24 KiB. From 96 through 512 KiB, the first 8 KiB plus up to
  63 bytes are reserved to align the middle to cache lines. A short
  suffix is copied first. The ZMM loop walks the middle backwards in
  8 KiB blocks. Each block copies two 4 KiB chunks in ascending order.
  Within each chunk it copies the four 1 KiB regions in order
  2, 1, 0, 3 and the four 256-byte groups in each region in order
  1, 0, 3, 2. This order keeps the beginning of the destination hot
  for immediate forward reads. The reserved prefix is copied last
  with `rep movsb`. At matching cache line offsets but different
  page offsets, copies of 256 through 512 KiB use `rep movsb` after
  aligning the destination.
  For disjoint copies above 512 KiB through 2 MiB, the ZMM loop
  handles `(dst - src) mod 4096` below 64. Other offsets use
  `rep movsb` after aligning the destination.
  Forward overlapping moves use `rep movsb`
  from L2 / 128 to half the L3 share and above 4 times the L3 share,
  and the ZMM loop elsewhere. The same CPUs fill with the ZMM loop
  through L2 / 64, then `rep stosb` through
  4 MiB. The YMM loop handles larger fills through twice the L3 share
  (16 MiB on the 9800X3D). Larger fills return to `rep stosb`
- AMD CPUs without `STR_FAST_REP` copy without overlap with the 32-byte
  loop and use streaming stores above 4 times the L3 share with FSRM and
  above twice the L3 share without. With ERMS, forward overlapping moves
  use `rep movsb` above 4 times the L3 share
- Intel CPUs with ZMM, ERMS, a non-inclusive L3 and an L3 share of at
  least 8 times the L2, such as the Xeon Platinum 8573C and 6975P, copy
  without overlap with `rep movsb` from L2 / 256 and forward overlapping
  moves from L2 / 512. Smaller copies use the ZMM loop. Non-overlapping
  copies use streaming stores above 4 times the L3 share with FSRM and
  above the L3 share without
- Intel CPUs with ZMM and Zen 5 use the ZMM loop for all backward
  overlapping moves
- Intel CPUs that report FZRM without FSRM fill with `rep stosb` from
  4 KiB to L2 / 8, then with the vector loop. From a quarter of the L3
  share they use `rep stosb` again and from 4 times the L3 share
  streaming stores, as other ERMS CPUs do

## Verification

```fish
nix develop
./build -j4 libstr
./build proof_large
./build proof_check_assembly
./build -j4 prove_symbolic
python3 dev/proof/report.py --check-smoke
./build -j4 prove
```

`libstr` assembles `.build/libstr.o` and archives it in `.build/libstr.a`.
`proof_large` checks the 4 GiB boundary on Linux with guard pages. The
middle of each mapping reuses a 2 MiB block. The first 2 MiB and the last
6 MiB have their own storage so tests around 4 MiB can use distinct data

Run the [built-in benchmarks](dev/lab/README.md) against the host static glibc

```fish
./build lab
python3 dev/lab/lab.py run --tag asm --only validate,accept,accept-prims
python3 dev/lab/lab.py report .lab/asm/out.txt
```

To collect results from other Linux x86-64 machines, run `./build lab_probe`
and share `.build/lab/str-probe.tar.xz`. The [Fleet instructions](dev/lab/README.md#portable-fleet-bench)
cover running the archive and importing the results

`proof_check_assembly` compares the kernel choice of `asm/pick.S` with a C
copy of the `dev/rules.py` model, `.build/proof/model.c`. It also checks both
ends of each size class against the assembled tables for copies, forward
and backward moves and fills, including the private slots.
`check_dispatch.py` runs the assembled dispatch on made-up CPU facts and
checks the published table against the selected configuration and the
model. `prove_symbolic` includes the comparison and the machine-code smoke
tests. `prove` also runs native replay, which needs AVX-512.
See [the proof guide](dev/proof/README.md) for coverage and limitations

```fish
python3 dev/style.py --check
python3 -m unittest discover -s dev
python3 dev/lab/check_dispatch.py
```

## License

MIT, see [LICENSE](LICENSE).
