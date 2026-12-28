.intel_syntax noprefix
.text
.balign 4096

/* All three EVEX bundles use the same entry and JCC-aligned code.
   Keep the fallback before the 16-byte slot check. A match falls
   through to the implementation. Other bundles, including the initial
   SSE2 table, use the function selected in their slot. */
.macro evex_entry name
.set evex.\name\()_evex512, evex512.\name\()_evex512
.set evex_jcc.\name\()_evex512_jcc, evex512.\name\()_evex512
.L\name\()_dispatch:
    jmp qword ptr [rip + .Lslot_\name]
.balign 64, 0xcc
.globl str_\name
.type str_\name, @function
str_\name:
.Llocal_str_\name:
    lea rax, [rip + evex512.\name\()_evex512]
    cmp qword ptr [rip + .Lslot_\name], rax
    jne .L\name\()_dispatch
.size str_\name, . - str_\name
.endm

#include "asm/memcpy.S"
#include "asm/memmove.S"
#include "asm/memset.S"
#include "asm/memcmp.S"
#include "asm/strlen.S"
#include "asm/strcpy.S"
#include "asm/strcat.S"
#include "asm/strcmp.S"
#include "asm/strspn.S"
#include "asm/strcspn.S"
#include "asm/memchr.S"
#include "asm/strnlen.S"
#include "asm/copy.S"
#include "asm/copy_ntb.S"
#include "asm/move_nt.S"
#include "asm/fill.S"
#include "asm/truffle.S"
#include "asm/dispatch.S"
#include "asm/pick.S"
#include "asm/derived.S"
#include "asm/strstr.S"
#include "asm/tables.S"

#if !defined(STR_BENCH) && !defined(STR_PREFIX_ONLY)
.irp name, memcpy, memmove, memset, memcmp, memchr, memmem, mempcpy, bcmp, bcopy, bzero, explicit_bzero, strlen, strnlen, strcmp, strcpy, strcat, strncat, strlcpy, strlcat, strspn, strcspn, strpbrk, strsep, strtok, strtok_r, strstr
.globl \name
.type \name, @function
.set \name, str_\name
.endr
#endif
