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
Numbered assembler subsections keep the measured function order across
source files. Padding preserves entry alignment and the JCC workaround

`memcpy` handles up to 8 bytes before checking the vector ranges. It
skips memory accesses for zero, copies one byte for length 1 and uses
a word and the last byte for lengths 2 and 3. Lengths 4 through 8 use
the first and last 4 bytes, so at 8 bytes the two stores are adjacent.
Lengths 9 through 15 use the first and last 8 bytes, and lengths 16
through 32 use the first and last 16 bytes

EVEX512 `memmove` copies the first and last byte separately for lengths
1 through 32 and uses a masked YMM load and store for the middle. For
one or two bytes the mask is empty. A zero length returns without
touching either buffer. Before dispatch and on other bundles `memmove`
uses the same scalar and XMM code as `memcpy` for these lengths

For 33 to 64 bytes, `memcpy` and `memmove` share a block that loads both
ends before writing either one. EVEX and EVEX512 use two YMM registers.
Other bundles and calls before dispatch use four XMM registers. This
order preserves the source bytes for either direction of overlap.
Above 64 bytes each entry jumps to its own dispatch slot

EVEX512 `mempcpy` and `bcopy` use a masked load and store up to 32 bytes
and two YMM loads followed by two stores for 33 to 64 bytes

EVEX512 `memset` returns immediately for zero bytes and fills 32 bytes
with one YMM store. For other lengths up to 64 bytes it fills the middle
with a masked ZMM store and writes both ends with scalar stores. When
fewer than 64 bytes remain in the page, it uses one masked store ending
at the end of the requested range

For 65 to 512 bytes, EVEX512 `memset` fills the tail before the head.
For 513 to 1024 bytes it uses 17 ZMM stores, and for 1025 to 2048
it uses 33. The head starts at the destination and continues at the
next cache line. The tail starts at the last 512 or 1024 bytes,
rounded down to a cache line. When that is the cache line the
destination starts in, the head already covers the tail and it is
skipped. One final store covers the last 64 bytes

Above 2048 bytes, if the first dispatch range selects `fill_rep`,
EVEX512 `memset` writes the last 64 bytes first. It rounds the end
address down to a cache line boundary and uses `rep stosb` from the
original destination to that boundary. Other ranges and kernels keep
their usual dispatch path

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
- Zen 5 CPUs with ZMM, FSRM and an L3 share of at least 8 times the L2,
  such as the Ryzen 7 9800X3D, copy without overlap with the ZMM loop
  and use streaming stores above twice the L3 share. Forward overlapping
  moves use `rep movsb` from L2 / 128 to half the L3 share and above
  4 times the L3 share, and the ZMM loop elsewhere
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
ends of each size class against the assembled tables for non-overlapping
copies and forward moves, including their private fourth slots.
`check_dispatch.py` runs the assembled dispatch on made-up CPU facts and
compares the whole table with the model. `prove_symbolic` includes the
comparison and the machine-code smoke tests. `prove` also runs native replay, which needs AVX-512.
See [the proof guide](dev/proof/README.md) for coverage and limitations

```fish
python3 dev/style.py --check
python3 -m unittest discover -s dev
python3 dev/lab/check_dispatch.py
```

## License

MIT, see [LICENSE](LICENSE).
