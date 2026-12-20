.set STR_SSE42, 1
.set STR_AVX2, 2
.set STR_AVX512, 4
.set STR_ZMM, 8
.set STR_ERMS, 16
.set STR_AMD, 32
.set STR_JCC, 64
.set STR_FSRM, 128
.set STR_FSRS, 256
.set STR_FZRM, 512
.set STR_L3_INCL, 1024
.set STR_FAST_REP, 2048
.set WIDE_INCLUSIVE, STR_ZMM|STR_ERMS|STR_FSRM|STR_L3_INCL

/* Local to pick_walk. The AMD machines in the fleet have the same ISA
   flags as the 9800X3D, but a smaller L3 share relative to L2. */
.set LARGE_L3_SHARE, 1 << 31
.set WIDE_L3, STR_ZMM|STR_ERMS|LARGE_L3_SHARE
.set AMD_WIDE_L3, STR_AMD|STR_FAST_REP|STR_ZMM|STR_ERMS|STR_FSRM|LARGE_L3_SHARE
.set AMD_FAST_ZMM, STR_AMD|STR_FAST_REP|STR_ZMM|STR_ERMS

.set F_NONE, -1
.set F_L1, 4
.set F_L2, 8
.set F_L3, 12
.set F_L3_SHARE, 16

.macro RULE flags, f1, d1, f2, d2, kernels
    .long \flags
    .byte \f1, \d1, \f2, \d2
    .quad \kernels
.endm

.subsection 211
.balign 64, 0xcc
.type pick_walk, @function
pick_walk:
    mov r8d, dword ptr [rdi]
    mov eax, dword ptr [rdi + F_L2]
    add eax, 3
    cmp dword ptr [rdi + F_L3_SHARE], eax
    jb .Lpick_try
    or r8d, LARGE_L3_SHARE
    jmp .Lpick_try
.Lpick_next:
    add rdx, 16
.Lpick_try:
    mov eax, r8d
    and eax, dword ptr [rdx]
    cmp eax, dword ptr [rdx]
    jne .Lpick_next
    movsx ecx, byte ptr [rdx + 4]
    movsx eax, byte ptr [rdx + 5]
    test ecx, ecx
    js 1f
    add eax, dword ptr [rdi + rcx]
1:
    cmp esi, eax
    jl .Lpick_next
    movsx ecx, byte ptr [rdx + 6]
    movsx eax, byte ptr [rdx + 7]
    test ecx, ecx
    js 2f
    add eax, dword ptr [rdi + rcx]
2:
    cmp esi, eax
    jl .Lpick_next
    mov rdx, qword ptr [rdx + 8]
    mov eax, 4
    mov ecx, 3
    test r8d, STR_SSE42
    cmovnz eax, ecx
    mov ecx, 2
    test r8d, STR_AVX2
    cmovnz eax, ecx
    test r8d, STR_AVX512
    jz 3f
    mov eax, 1
    test r8d, STR_ZMM
    jz 3f
    xor eax, eax
3:
    shr r8d, 6
    and r8d, 1
    lea eax, [r8 + rax*2]
    mov rax, qword ptr [rdx + rax*8]
    pop r8
    pop rdx
    ret
.size pick_walk, . - pick_walk

.irp fam, copy_no, copy_of, copy_ob, fill, chr
.type pick_\fam, @function
pick_\fam:
    push rdx
    push r8
    lea rdx, [rip + pick_rules_\fam]
    jmp pick_walk
.size pick_\fam, . - pick_\fam
.endr

.pushsection .data.rel.ro.str_pick, "aw", @progbits
.balign 8
pick_rules_copy_no:
    RULE AMD_WIDE_L3, F_L3_SHARE, 1, F_NONE, 0, .Lpick_copy_no_0
    RULE AMD_WIDE_L3, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_5
    RULE AMD_FAST_ZMM, F_L2, -6, F_NONE, 0, .Lpick_copy_no_3
    RULE AMD_FAST_ZMM, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_5
    RULE STR_ERMS|STR_AMD|STR_FSRM, F_L3_SHARE, 2, F_NONE, 0, .Lpick_copy_no_0
    RULE STR_ERMS|STR_AMD|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_1
    RULE STR_ERMS|STR_AMD, F_L3_SHARE, 1, F_NONE, 0, .Lpick_copy_no_0
    RULE STR_ERMS|STR_AMD, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_1
    RULE WIDE_INCLUSIVE, F_L3_SHARE, 1, F_NONE, 0, .Lpick_copy_no_2
    RULE WIDE_INCLUSIVE, F_L3_SHARE, 0, F_NONE, 0, .Lpick_copy_no_5
    RULE STR_ERMS|STR_FSRM, F_L3_SHARE, 2, F_NONE, 0, .Lpick_copy_no_2
    RULE WIDE_INCLUSIVE, F_L2, -6, F_NONE, 0, .Lpick_copy_no_3
    RULE WIDE_INCLUSIVE, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_5
    RULE WIDE_L3|STR_FSRM, F_L2, -8, F_NONE, 0, .Lpick_copy_no_3
    RULE WIDE_L3, F_L3_SHARE, 0, F_NONE, 0, .Lpick_copy_no_2
    RULE WIDE_L3, F_L2, -8, F_NONE, 0, .Lpick_copy_no_3
    RULE WIDE_L3, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_5
    RULE STR_ERMS|STR_FSRM, F_L2, -7, F_NONE, 0, .Lpick_copy_no_3
    RULE STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_5
    RULE STR_ERMS, F_L3_SHARE, 0, F_NONE, 0, .Lpick_copy_no_2
    RULE STR_ERMS|STR_L3_INCL, F_L2, -6, F_NONE, 0, .Lpick_copy_no_3
    RULE STR_ERMS|STR_L3_INCL, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_4
    RULE STR_ERMS, F_L1, 2, F_NONE, 0, .Lpick_copy_no_3
    RULE STR_ERMS, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_4
    RULE STR_AMD, F_L3_SHARE, 1, F_NONE, 0, .Lpick_copy_no_0
    RULE STR_AMD, F_L3_SHARE, 0, F_NONE, 0, .Lpick_copy_no_1
    RULE 0, F_L3_SHARE, 0, F_NONE, 0, .Lpick_copy_no_2
    RULE 0, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_4
.Lpick_copy_no_0:
    .quad copy_no_nt_evex, copy_no_nt_evex
    .quad copy_no_nt_evex512, copy_no_nt_evex512
    .quad copy_no_nt_avx2, copy_no_nt_avx2
    .quad copy_no_nt_sse2, copy_no_nt_sse2
    .quad copy_no_nt_sse2, copy_no_nt_sse2
.Lpick_copy_no_1:
    .quad copy_no_loop_evex, copy_no_loop_evex
    .quad copy_no_loop_evex, copy_no_loop_evex
    .quad copy_no_loop_avx2, copy_no_loop_avx2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
.Lpick_copy_no_2:
    .quad copy_no_nt2_evex512, jcc.copy_no_nt2_evex512
    .quad copy_no_nt2_evex512, jcc.copy_no_nt2_evex512
    .quad copy_no_nt2_avx2, jcc.copy_no_nt2_avx2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
.Lpick_copy_no_3:
    .quad copy_no_rep_avx2, jcc.copy_no_rep_avx2
    .quad copy_no_rep_avx2, jcc.copy_no_rep_avx2
    .quad copy_no_rep_avx2, jcc.copy_no_rep_avx2
    .quad copy_no_rep_sse2, copy_no_rep_sse2
    .quad copy_no_rep_sse2, copy_no_rep_sse2
.Lpick_copy_no_4:
    .quad copy_no_loop_evex, jcc.copy_no_loop_evex
    .quad copy_no_loop_evex, jcc.copy_no_loop_evex
    .quad copy_no_loop_avx2, jcc.copy_no_loop_avx2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
.Lpick_copy_no_5:
    .quad copy_no_loop_evex512, copy_no_loop_evex512
    .quad copy_no_loop_evex, jcc.copy_no_loop_evex
    .quad copy_no_loop_avx2, jcc.copy_no_loop_avx2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
.balign 8
pick_rules_copy_of:
    RULE AMD_WIDE_L3, F_L3_SHARE, 2, F_NONE, 0, .Lpick_copy_of_0
    RULE AMD_WIDE_L3, F_L3_SHARE, -1, F_NONE, 0, .Lpick_copy_of_4
    RULE AMD_WIDE_L3, F_L2, -7, F_NONE, 0, .Lpick_copy_of_0
    RULE AMD_WIDE_L3, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_4
    RULE AMD_FAST_ZMM, F_L2, -5, F_NONE, 0, .Lpick_copy_of_2
    RULE AMD_FAST_ZMM, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_4
    RULE STR_ERMS|STR_AMD, F_L3_SHARE, 2, F_NONE, 0, .Lpick_copy_of_0
    RULE STR_ERMS|STR_AMD, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_1
    RULE WIDE_INCLUSIVE, F_L3_SHARE, 2, F_NONE, 0, .Lpick_copy_of_2
    RULE WIDE_INCLUSIVE, F_L2, -3, F_NONE, 0, .Lpick_copy_of_4
    RULE WIDE_INCLUSIVE, F_L2, -7, F_NONE, 0, .Lpick_copy_of_2
    RULE WIDE_INCLUSIVE, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_4
    RULE WIDE_L3, F_L2, -9, F_NONE, 0, .Lpick_copy_of_2
    RULE WIDE_L3, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_4
    RULE STR_ERMS|STR_FSRM, F_L3_SHARE, 3, F_NONE, 0, .Lpick_copy_of_2
    RULE STR_ERMS|STR_FSRM, F_L2, -4, F_NONE, 0, .Lpick_copy_of_4
    RULE STR_ERMS|STR_FSRM, F_L2, -7, F_NONE, 0, .Lpick_copy_of_2
    RULE STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_4
    RULE STR_ERMS, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_2
    RULE 0, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_3
.Lpick_copy_of_0:
    .quad copy_of_rep_evex512, copy_of_rep_evex512
    .quad copy_of_rep_evex, copy_of_rep_evex
    .quad copy_of_rep_avx2, copy_of_rep_avx2
    .quad copy_of_rep_sse2, copy_of_rep_sse2
    .quad copy_of_rep_sse2, copy_of_rep_sse2
.Lpick_copy_of_1:
    .quad copy_of_loop_evex, copy_of_loop_evex
    .quad copy_of_loop_evex, copy_of_loop_evex
    .quad copy_of_loop_avx2, copy_of_loop_avx2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
.Lpick_copy_of_2:
    .quad copy_of_rep_evex512, copy_of_rep_evex512
    .quad copy_of_rep_evex, jcc.copy_of_rep_evex
    .quad copy_of_rep_avx2, jcc.copy_of_rep_avx2
    .quad copy_of_rep_sse2, copy_of_rep_sse2
    .quad copy_of_rep_sse2, copy_of_rep_sse2
.Lpick_copy_of_3:
    .quad copy_of_loop_evex, jcc.copy_of_loop_evex
    .quad copy_of_loop_evex, jcc.copy_of_loop_evex
    .quad copy_of_loop_avx2, jcc.copy_of_loop_avx2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
.Lpick_copy_of_4:
    .quad copy_of_loop_evex512, copy_of_loop_evex512
    .quad copy_of_loop_evex, jcc.copy_of_loop_evex
    .quad copy_of_loop_avx2, jcc.copy_of_loop_avx2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
.balign 8
pick_rules_copy_ob:
    RULE STR_AMD|STR_FAST_REP|STR_ZMM, F_NONE, 0, F_NONE, 0, .Lpick_copy_ob_wide
    RULE STR_AMD, F_NONE, 0, F_NONE, 0, .Lpick_copy_ob_0
    RULE STR_ZMM, F_NONE, 0, F_NONE, 0, .Lpick_copy_ob_wide
    RULE 0, F_NONE, 0, F_NONE, 0, .Lpick_copy_ob_0
.Lpick_copy_ob_wide:
    .rept 5
        .quad copy_ob_loop_evex512, copy_ob_loop_evex512
    .endr
.Lpick_copy_ob_0:
    .quad copy_ob_loop_evex, jcc.copy_ob_loop_evex
    .quad copy_ob_loop_evex, jcc.copy_ob_loop_evex
    .quad copy_ob_loop_avx2, jcc.copy_ob_loop_avx2
    .quad copy_ob_loop_sse2, copy_ob_loop_sse2
    .quad copy_ob_loop_sse2, copy_ob_loop_sse2
.balign 8
pick_rules_fill:
    RULE WIDE_INCLUSIVE, F_L3, -1, F_NONE, 0, .Lpick_fill_2
    RULE STR_ERMS|STR_FSRM, F_NONE, 12, F_NONE, 0, .Lpick_fill_0
    RULE STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_fill_1
    RULE STR_ERMS|STR_FZRM, F_L3_SHARE, 2, F_NONE, 0, .Lpick_fill_2
    RULE STR_ERMS|STR_FZRM, F_L3_SHARE, -2, F_NONE, 0, .Lpick_fill_0
    RULE STR_ERMS|STR_FZRM, F_L2, -3, F_NONE, 0, .Lpick_fill_1
    RULE STR_ERMS|STR_FZRM, F_NONE, 12, F_NONE, 0, .Lpick_fill_0
    RULE STR_ERMS, F_L3_SHARE, 2, F_NONE, 0, .Lpick_fill_2
    RULE STR_ERMS, F_L3_SHARE, -2, F_NONE, 0, .Lpick_fill_0
    RULE STR_ERMS|STR_L3_INCL, F_L2, -6, F_NONE, 0, .Lpick_fill_0
    RULE STR_ERMS|STR_L3_INCL, F_NONE, 0, F_NONE, 0, .Lpick_fill_1
    RULE STR_ERMS, F_NONE, 0, F_NONE, 0, .Lpick_fill_1
    RULE STR_AMD, F_L1, 3, F_L3_SHARE, 1, .Lpick_fill_3
    RULE 0, F_L1, 3, F_L3_SHARE, 1, .Lpick_fill_2
    RULE 0, F_L1, 3, F_NONE, 0, .Lpick_fill_1
    RULE 0, F_NONE, 0, F_NONE, 0, .Lpick_fill_1
.Lpick_fill_0:
    .quad fill_rep, jcc.fill_rep
    .quad fill_rep, jcc.fill_rep
    .quad fill_rep, jcc.fill_rep
    .quad fill_rep, jcc.fill_rep
    .quad fill_rep, jcc.fill_rep
.Lpick_fill_1:
    .quad fill_loop_evex512, fill_loop_evex512
    .quad fill_loop_evex, jcc.fill_loop_evex
    .quad fill_loop_avx2, jcc.fill_loop_avx2
    .quad fill_loop_sse42, fill_loop_sse42
    .quad fill_loop_sse2, fill_loop_sse2
.Lpick_fill_2:
    .quad fill_nt_evex512, jcc.fill_nt_evex512
    .quad fill_nt_evex512, jcc.fill_nt_evex512
    .quad fill_nt_avx2, jcc.fill_nt_avx2
    .quad fill_nt_sse42, fill_nt_sse42
    .quad fill_nt_sse2, fill_nt_sse2
.Lpick_fill_3:
    .quad fill_loop_evex512, fill_loop_evex512
    .quad fill_loop_evex, fill_loop_evex
    .quad fill_loop_avx2, fill_loop_avx2
    .quad fill_loop_sse42, fill_loop_sse42
    .quad fill_loop_sse2, fill_loop_sse2
.balign 8
pick_rules_chr:
    RULE WIDE_INCLUSIVE, F_L3, 0, F_NONE, 0, .Lpick_chr_0
    RULE WIDE_INCLUSIVE, F_NONE, 0, F_NONE, 0, .Lpick_chr_1
    RULE STR_AVX512, F_L3, -1, F_NONE, 0, .Lpick_chr_0
    RULE STR_AVX512, F_NONE, 0, F_NONE, 0, .Lpick_chr_1
    RULE 0, F_NONE, 0, F_NONE, 0, .Lpick_chr_2
.Lpick_chr_0:
    .quad chr_loop_evex, jcc.chr_loop_evex
    .quad chr_loop_evex, jcc.chr_loop_evex
    .quad chr_loop_evex, jcc.chr_loop_evex
    .quad chr_loop_evex, jcc.chr_loop_evex
    .quad chr_loop_evex, jcc.chr_loop_evex
.Lpick_chr_1:
    .quad chr_loop_evex512, jcc.chr_loop_evex512
    .quad chr_loop_evex512, jcc.chr_loop_evex512
    .quad chr_loop_evex512, jcc.chr_loop_evex512
    .quad chr_loop_evex512, jcc.chr_loop_evex512
    .quad chr_loop_evex512, jcc.chr_loop_evex512
.Lpick_chr_2:
    .quad chr_loop_avx2, jcc.chr_loop_avx2
    .quad chr_loop_avx2, jcc.chr_loop_avx2
    .quad chr_loop_avx2, jcc.chr_loop_avx2
    .quad chr_loop_sse2, chr_loop_sse2
    .quad chr_loop_sse2, chr_loop_sse2
.popsection
