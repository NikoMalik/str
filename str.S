.intel_syntax noprefix
.text
.balign 4096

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
