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

The EVEX512 bundle uses a masked load and store for `mempcpy` and `bcopy`
up to 32 bytes. For 33 to 64 bytes it loads both ends before writing
either one, so `bcopy` also handles overlapping ranges

For 513 to 1024 bytes, EVEX512 `memcpy`, `mempcpy` and `memmove` share a
block that loads the first and last 512 bytes into 16 ZMM registers before
writing either half. Each entry sets its own return pointer. The load
order lets `memmove` handle overlap in both directions. When the
destination is not 64-byte aligned and the length modulo 64 is 62, 63,
0 or 1, `memcpy` and `memmove` take the selected loop instead

For lengths up to 64 bytes, EVEX512 `memset` checks for 0 and 32 together.
It returns immediately for 0, uses one unmasked YMM store for 32 and
uses a masked ZMM store for the remaining lengths

For 65 to 512 bytes, EVEX512 `memset` fills the tail before the head.
For 513 to 1024 bytes it uses 17 ZMM stores, and for 1025 to 2048
it uses 33. The head starts at the destination and continues at the
next cache line. The tail starts at the last 512 or 1024 bytes,
rounded down to a cache line. When that is the cache line the
destination starts in, the head already covers the tail and it is
skipped. One final store covers the last 64 bytes. Larger fills use the
selected loop

On CPUs with ZMM, ERMS, FSRM and an inclusive L3 cache, backward
overlapping moves above 512 bytes use 64-byte vectors. With a 512 KiB L2
and a 12 MiB L3, the following thresholds apply

- Non-overlapping copies on non-AMD CPUs use four ranges above 1024
  bytes. With a 1 MiB L3 share, the ZMM loop runs through 8 KiB, then
  `rep movsb` through 1 MiB, the ZMM loop through 2 MiB and streaming
  stores above 2 MiB. The cuts are L2 / 64, the L3 share and twice
  the L3 share. When the second slot selects
  `copy_no_rep_avx2`, EVEX512 shares this path across `memcpy`, `mempcpy`
  and non-overlapping `memmove`. If the low 32 bits of `dst - src` are
  in 1..255, it copies backwards with 64-byte vectors to avoid a slow
  `rep movsb` when the addresses are nearly 4 GiB apart or a multiple
  of that distance. Otherwise an aligned
  destination goes straight to `rep movsb`. For an unaligned destination,
  it saves the first 64 bytes in one ZMM register, copies from the next
  cache line and writes the saved bytes last
- Forward overlapping moves on non-AMD CPUs use four ranges above 1024
  bytes. With a 1 MiB L3 share, the ZMM loop runs through 4 KiB, then
  `rep movsb` through 64 KiB, the ZMM loop through 4 MiB and `rep movsb`
  above 4 MiB. The cuts are L2 / 128, L2 / 8 and 4 * the L3 share.
  The second range shares the destination alignment code with `memcpy`.
  Gaps below 64 bytes use the ZMM loop in both `rep movsb` ranges
- `memchr` switches to 32-byte vectors when the remaining scan exceeds
  16 MiB, computed as `1 << l3_log2`
- Fills switch to `rep stosb` above 4 KiB and to streaming stores
  above 8 MiB, computed as `1 << (l3_log2 - 1)`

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
middle of each mapping reuses a 2 MiB block, with separate first and last
blocks. This checks lengths and end accesses with little physical memory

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
