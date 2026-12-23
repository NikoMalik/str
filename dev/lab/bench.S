#define STR_BENCH
#include "../../str.S"

.globl str_bundles
.section .data.rel.ro.str_bundles, "aw", @progbits
.set bundle_count, (. - str_bundles) / 200

.section .rodata
.globl str_ncandidates
str_ncandidates:
    .long bundle_count

.macro kernel symbol, name, needs, family, first, slot
.ifdef \symbol
    .pushsection .rodata
.Lkernel_\@:
    .asciz "\name"
    .popsection
    .quad .Lkernel_\@
    .long \needs, \first, 63, \family
    .fill \slot, 8, 0
    .quad \symbol
    .fill (3 - \slot), 8, 0
.endif
.endm

.macro variants name, needs, family, first, slot
    kernel \name, \name, \needs, \family, \first, \slot
    kernel jcc.\name, \name\()_jcc, \needs, \family, \first, \slot
.endm

.section .data.rel.ro.str_kernels, "aw", @progbits
.balign 8
.globl str_kernels
str_kernels:
    variants fill_rep, 0, 3, 9, 1
.macro level isa, needs
    variants copy_no_rep_\isa, \needs, 0, 9, 0
    variants copy_no_loop_\isa, \needs, 0, 9, 0
    variants copy_no_nt_\isa, \needs, 0, 9, 0
    variants copy_no_nt2_\isa, \needs, 0, 9, 0
    variants copy_no_ntb_\isa, \needs, 0, 9, 0
    variants copy_of_rep_\isa, \needs, 1, 9, 0
    variants copy_of_loop_\isa, \needs, 1, 9, 0
    variants copy_of_nt_\isa, \needs, 1, 9, 0
    variants copy_ob_loop_\isa, \needs, 2, 9, 0
    variants copy_ob_nt_\isa, \needs, 2, 9, 0
    variants fill_loop_\isa, \needs, 3, 9, 1
    variants fill_nt_\isa, \needs, 3, 9, 1
    variants cmp_loop_\isa, \needs, 4, 7, 2
    variants chr_loop_\isa, \needs, 5, 4, 3
.endm
level sse2, 0
level sse42, STR_SSE42
level avx2, STR_SSE42|STR_AVX2
level evex, STR_SSE42|STR_AVX2|STR_AVX512
level evex512, STR_SSE42|STR_AVX2|STR_AVX512
.set kernel_count, (. - str_kernels) / 56
.section .rodata
.globl str_nkernels
str_nkernels:
    .long kernel_count
