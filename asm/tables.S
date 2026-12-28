.section .data.str_table, "aw", @progbits
.balign 64
.globl str_table
.type str_table, @object
str_table:
.Lslot_memcpy:
    .quad base.memcpy_sse2
.Lslot_memmove:
    .quad base.memmove_sse2
.Lslot_memset:
    .quad base.memset_sse2
.Lslot_memcmp:
    .quad base.memcmp_sse2
.Lslot_strlen:
    .quad base.strlen_sse2
.Lslot_strcpy:
    .quad base.strcpy_sse2
.Lslot_strcat:
    .quad base.strcat_sse2
.Lslot_strcmp:
    .quad base.strcmp_sse2
.Lslot_strspn:
    .quad base.strspn_sse2
.Lslot_strcspn:
    .quad base.strcspn_sse2
.Lslot_memchr:
    .quad base.memchr_sse2
.Lslot_strnlen:
    .quad base.strnlen_sse2
.Lslot_strlen_tail:
    .quad strlen_tail_sse2
.Lslot_strcmp_tail:
    .quad strcmp_tail_sse2
.Lslot_strcpy_long:
    .quad strcpy_long_sse2
.Lslot_strnlen_large:
    .quad strnlen_large_sse2
.Lslot_strspn_1:
    .quad strspn_1_sse2
.Lslot_strspn_2:
    .quad strspn_2_sse2
.Lslot_strcspn_1:
    .quad strcspn_1_sse2
.Lslot_strcspn_2:
    .quad strcspn_2_sse2
.Lslot_copy_no_0:
    .quad copy_no_loop_sse2
.Lslot_copy_no_1:
    .quad copy_no_loop_sse2
.Lslot_copy_no_2:
    .quad copy_no_loop_sse2
.Lslot_copy_of_0:
    .quad copy_of_loop_sse2
.Lslot_copy_of_1:
    .quad copy_of_loop_sse2
.Lslot_copy_of_2:
    .quad copy_of_loop_sse2
.Lslot_copy_ob_0:
    .quad copy_ob_loop_sse2
.Lslot_copy_ob_1:
    .quad copy_ob_loop_sse2
.Lslot_copy_ob_2:
    .quad copy_ob_loop_sse2
.Lslot_fill_0:
    .quad fill_loop_sse2
.Lslot_fill_1:
    .quad fill_nt_sse2
.Lslot_fill_2:
    .quad fill_nt_sse2
.Lslot_cmp_0:
    .quad cmp_loop_sse2
.Lslot_cmp_1:
    .quad cmp_loop_sse2
.Lslot_cmp_2:
    .quad cmp_loop_sse2
.Lslot_chr_0:
    .quad chr_loop_sse2
.Lslot_chr_1:
    .quad chr_loop_sse2
.Lslot_chr_2:
    .quad chr_loop_sse2
.Lslot_copy_no_cut_0:
    .quad -1
.Lslot_copy_no_cut_1:
    .quad -1
.Lslot_copy_of_cut_0:
    .quad -1
.Lslot_copy_of_cut_1:
    .quad -1
.Lslot_copy_ob_cut_0:
    .quad -1
.Lslot_copy_ob_cut_1:
    .quad -1
.Lslot_fill_cut_0:
    .quad 2097152
.Lslot_fill_cut_1:
    .quad -1
.Lslot_cmp_cut_0:
    .quad -1
.Lslot_cmp_cut_1:
    .quad -1
.Lslot_chr_cut_0:
    .quad -1
.Lslot_chr_cut_1:
    .quad -1
.Lslot_scan_tables:
    .quad -1
.size str_table, . - str_table

.section .rodata.str1.1, "aMS", @progbits, 1
.Lname_base:
    .asciz "base"
.Lname_sse42:
    .asciz "sse42"
.Lname_avx2:
    .asciz "avx2"
.Lname_avx2_jcc:
    .asciz "avx2_jcc"
.Lname_evex:
    .asciz "evex"
.Lname_evex_jcc:
    .asciz "evex_jcc"
.Lname_evex512:
    .asciz "evex512"

.section .data.rel.ro.str_bundles, "aw", @progbits
.balign 16
.type str_bundles, @object
str_bundles:
    /* The two 32-bit fields after the name are the required ISA
       flags and the masked copy width in bytes. */
    .quad .Lname_base
    .long 0, 0
    .quad base.memcpy_sse2
    .quad base.memmove_sse2
    .quad base.memset_sse2
    .quad base.memcmp_sse2
    .quad base.strlen_sse2
    .quad base.strcpy_sse2
    .quad base.strcat_sse2
    .quad base.strcmp_sse2
    .quad base.strspn_sse2
    .quad base.strcspn_sse2
    .quad base.memchr_sse2
    .quad base.strnlen_sse2
    .quad strlen_tail_sse2
    .quad strcmp_tail_sse2
    .quad strcpy_long_sse2
    .quad strnlen_large_sse2
    .quad strspn_1_sse2
    .quad strspn_2_sse2
    .quad strcspn_1_sse2
    .quad strcspn_2_sse2
    .quad -1
    .quad cmp_loop_sse2
    .quad chr_loop_sse2

    .quad .Lname_sse42
    .long 1, 0
    .quad sse42.memcpy_sse2
    .quad sse42.memmove_sse2
    .quad sse42.memset_sse42
    .quad sse42.memcmp_sse2
    .quad sse42.strlen_sse2
    .quad sse42.strcpy_sse2
    .quad sse42.strcat_sse2
    .quad sse42.strcmp_sse2
    .quad sse42.strspn_sse42
    .quad sse42.strcspn_sse42
    .quad sse42.memchr_sse42
    .quad sse42.strnlen_sse2
    .quad strlen_tail_sse2
    .quad strcmp_tail_sse2
    .quad strcpy_long_sse2
    .quad strnlen_large_sse2
    .quad strspn_1_sse42
    .quad strspn_2_sse42
    .quad strcspn_1_sse42
    .quad strcspn_2_sse42
    .quad -1
    .quad cmp_loop_sse2
    .quad chr_loop_sse2

    .quad .Lname_avx2
    .long 3, 0
    .quad avx2.memcpy_avx2
    .quad avx2.memmove_avx2
    .quad avx2.memset_avx2
    .quad avx2.memcmp_avx2
    .quad avx2.strlen_avx2
    .quad avx2.strcpy_avx2
    .quad avx2.strcat_avx2
    .quad avx2.strcmp_avx2
    .quad avx2.strspn_avx2
    .quad avx2.strcspn_avx2_flags
    .quad avx2.memchr_avx2
    .quad avx2.strnlen_avx2
    .quad strlen_tail_avx2
    .quad strcmp_tail_avx2
    .quad strcpy_long_avx2
    .quad strnlen_large_avx2
    .quad strspn_1_avx2
    .quad strspn_2_avx2
    .quad strcspn_1_avx2
    .quad strcspn_2_avx2
    .quad -1
    .quad cmp_loop_avx2
    .quad chr_loop_avx2

    .quad .Lname_avx2_jcc
    .long 3, 0
    .quad avx2_jcc.memcpy_avx2_jcc
    .quad avx2_jcc.memmove_avx2_jcc
    .quad avx2_jcc.memset_avx2_jcc
    .quad avx2_jcc.memcmp_avx2_jcc
    .quad avx2_jcc.strlen_avx2_jcc
    .quad avx2_jcc.strcpy_avx2_jcc
    .quad avx2_jcc.strcat_avx2_jcc
    .quad avx2_jcc.strcmp_avx2_jcc
    .quad avx2_jcc.strspn_avx2_jcc
    .quad avx2_jcc.strcspn_avx2_flags_jcc
    .quad avx2_jcc.memchr_avx2_jcc
    .quad avx2_jcc.strnlen_avx2_jcc
    .quad jcc.strlen_tail_avx2
    .quad jcc.strcmp_tail_avx2
    .quad jcc.strcpy_long_avx2
    .quad jcc.strnlen_large_avx2
    .quad jcc.strspn_1_avx2
    .quad jcc.strspn_2_avx2
    .quad jcc.strcspn_1_avx2
    .quad jcc.strcspn_2_avx2
    .quad -1
    .quad jcc.cmp_loop_avx2
    .quad jcc.chr_loop_avx2

    .quad .Lname_evex
    .long 7, 32
    .quad evex.memcpy_evex
    .quad evex.memmove_evex
    .quad evex.memset_evex
    .quad evex.memcmp_evex512
    .quad evex.strlen_evex512
    .quad evex.strcpy_evex
    .quad evex.strcat_evex
    .quad evex.strcmp_evex512
    .quad evex.strspn_evex
    .quad evex.strcspn_evex
    .quad evex.memchr_evex512
    .quad evex.strnlen_evex512
    .quad strlen_tail_evex512
    .quad strcmp_tail_evex512
    .quad strcpy_long_evex
    .quad strnlen_large_evex512
    .quad strspn_1_evex512
    .quad strspn_2_evex512
    .quad strcspn_1_evex512
    .quad strcspn_2_evex512
    .quad -1
    .quad cmp_loop_evex512
    .quad 0

    .quad .Lname_evex_jcc
    .long 7, 32
    .quad evex_jcc.memcpy_evex_jcc
    .quad evex_jcc.memmove_evex_jcc
    .quad evex_jcc.memset_evex_jcc
    .quad evex_jcc.memcmp_evex512_jcc
    .quad evex_jcc.strlen_evex512_jcc
    .quad evex_jcc.strcpy_evex_jcc
    .quad evex_jcc.strcat_evex_jcc
    .quad evex_jcc.strcmp_evex512_jcc
    .quad evex_jcc.strspn_evex_jcc
    .quad evex_jcc.strcspn_evex_jcc
    .quad evex_jcc.memchr_evex512_jcc
    .quad evex_jcc.strnlen_evex512_jcc
    .quad jcc.strlen_tail_evex512
    .quad jcc.strcmp_tail_evex512
    .quad jcc.strcpy_long_evex
    .quad jcc.strnlen_large_evex512
    .quad jcc.strspn_1_evex512
    .quad jcc.strspn_2_evex512
    .quad jcc.strcspn_1_evex512
    .quad jcc.strcspn_2_evex512
    .quad -1
    .quad jcc.cmp_loop_evex512
    .quad 0

    .quad .Lname_evex512
    .long 7, 64
    .quad evex512.memcpy_evex512
    .quad evex512.memmove_evex512
    .quad evex512.memset_evex512
    .quad evex512.memcmp_evex512
    .quad evex512.strlen_evex512
    .quad evex512.strcpy_evex512
    .quad evex512.strcat_evex512
    .quad evex512.strcmp_evex512
    .quad evex512.strspn_evex
    .quad evex512.strcspn_evex
    .quad evex512.memchr_evex512
    .quad evex512.strnlen_evex512
    .quad strlen_tail_evex512
    .quad strcmp_tail_evex512
    .quad strcpy_long_evex512
    .quad strnlen_large_evex512
    .quad strspn_1_evex512
    .quad strspn_2_evex512
    .quad strcspn_1_evex512
    .quad strcspn_2_evex512
    .quad -1
    .quad cmp_loop_evex512
    .quad 0
.size str_bundles, . - str_bundles

.section .rodata.jcc_erratum, "a", @progbits
.balign 16
.type jcc_erratum, @object
jcc_erratum:
    .long 0x406e3, 0x506e3, 0x50654, 0x50657
    .long 0x806e9, 0x806ea, 0x806eb, 0x806ec
    .long 0x906e9, 0x906ea, 0x906eb, 0x906ec
    .long 0x906ed, 0xa0652, 0xa0653, 0xa0660
.size jcc_erratum, . - jcc_erratum

.section .bss.chosen_cfg, "aw", @nobits
.balign 8
.type chosen_cfg, @object
chosen_cfg:
    .zero 424
.size chosen_cfg, . - chosen_cfg

.section .bss.chosen_ready, "aw", @nobits
.balign 4
.type chosen_ready, @object
chosen_ready:
    .zero 4
.size chosen_ready, . - chosen_ready

.section .init_array, "aw", @init_array
.balign 8
    .quad .Llocal_str_dispatch

.section .bss.strtok_last, "aw", @nobits
.balign 8
.type strtok_last, @object
strtok_last:
    .zero 8
.size strtok_last, . - strtok_last

.section .rodata.cst16, "aM", @progbits, 16
.balign 16
.LCPI0:
    .byte 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
.LCPI1:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
.LCPI2:
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
.LCPI5:
    .byte 1, 2, 4, 8, 16, 32, 64, 128, 0, 0, 0, 0, 0, 0, 0, 0

.section .rodata.cst32, "aM", @progbits, 32
.balign 32
.LCPI3:
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
    .byte 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15
.LCPI4:
    .byte 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16
    .byte 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16
.LCPI6:
    .byte 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7
    .byte 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7
.LCPI7:
    .byte 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
    .byte 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31
.LCPI8:
    .byte 128, 128, 128, 128, 128, 128, 128, 128, 128, 128, 128, 128, 128, 128, 128, 128
    .byte 128, 128, 128, 128, 128, 128, 128, 128, 128, 128, 128, 128, 128, 128, 128, 128

.section .note.GNU-stack, "", @progbits
