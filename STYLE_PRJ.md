# Project style settings

Per-project settings that the shared [STYLE.md](STYLE.md) delegates here.

- **Language.** The System V implementation uses Intel syntax in `asm/*.S`
  and a single translation unit in `str.S`. The `.sk` package is the reference
  for verification, tuning and wasm2o
- **Namespace.** Exported C ABI symbols are `str_memcpy`, `str_strlen` and so
  on, renamed to the libc names by the build that embeds them.
- **Formatter.** `./dev/style.py` applies the mechanical part of STYLE.md
  this project takes and nothing else: attached braces, braces around every
  control-statement body, no braced body on one line, and blank lines as the
  std library places them (none right after `{` or before `}`, never two,
  one after a block's closing brace, one before a control statement that
  follows other code, one between definitions). `--check` is the CI gate.
  The Python under `dev/` is not formatted mechanically.

## Deviations

- Function, variable and type names are `snake_case` matching the C library it
  replaces; an implementation of a primitive is named by the primitive and the
  instruction set it uses as a suffix (`strlen_evex512`, `copy_no_loop_avx2`),
  or what the kernel does (`copy_no_rep`).
- `dev/x86.py` and `dev/encode.py` are instruction tables: their data lines
  are long on purpose and are not wrapped.
