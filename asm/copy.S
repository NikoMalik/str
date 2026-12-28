.subsection 98
.balign 64, 0xcc
.type copy_no_rep_sse2, @function
copy_no_rep_sse2:
    mov rax, rdi
    cmp rdx, 2048
    jb .Lcopy_no_rep_sse2_1
    movdqu xmm3, xmmword ptr [rsi]
    movdqu xmm2, xmmword ptr [rsi + 16]
    movdqu xmm1, xmmword ptr [rsi + 32]
    movdqu xmm0, xmmword ptr [rsi + 48]
    mov rcx, rax
    sub rcx, rsi
    test ecx, 3584
    je .Lcopy_no_rep_sse2_2
    mov rcx, rax
.Lcopy_no_rep_sse2_0:
    and ecx, 63
    mov r8d, 64
    sub r8, rcx
    lea rdi, [rax + r8]
    lea rsi, [rsi + r8]
    mov rcx, rdx
    sub rcx, r8
    rep movsb
    movdqu xmmword ptr [rax], xmm3
    movdqu xmmword ptr [rax + 16], xmm2
    movdqu xmmword ptr [rax + 32], xmm1
    movdqu xmmword ptr [rax + 48], xmm0
    ret
.Lcopy_no_rep_sse2_1:
    mov rcx, rdx
    rep movsb
    ret
.Lcopy_no_rep_sse2_2:
    mov rcx, rsi
    jmp .Lcopy_no_rep_sse2_0
.size copy_no_rep_sse2, . - copy_no_rep_sse2

.subsection 99
.balign 64, 0xcc
.type copy_of_rep_sse2, @function
copy_of_rep_sse2:
    mov rax, rdi
    mov rcx, rsi
    sub rcx, rax
    cmp rcx, 64
    jb copy_of_loop_sse2
    mov rcx, rdx
    rep movsb
    ret
.size copy_of_rep_sse2, . - copy_of_rep_sse2

.subsection 100
.balign 64, 0xcc
.type copy_no_loop_sse2, @function
copy_no_loop_sse2:
    /* Only the disjoint entry may repeat stores to the last word.
       The forward overlap entry skips this check entirely. */
    cmp rdx, 65536
    jb copy_of_loop_sse2
    mov ecx, edi
    xor ecx, esi
    test ecx, 4095
    jz .Lcopy_bulk_quad

.type copy_of_loop_sse2, @function
copy_of_loop_sse2:
    mov eax, edi
    and eax, 15
    mov ecx, 16
    sub rcx, rax
    lea rax, [rdi + rcx]
    movdqu xmm8, xmmword ptr [rsi]
    movdqu xmm7, xmmword ptr [rsi + rdx - 64]
    movdqu xmm6, xmmword ptr [rsi + rdx - 48]
    movdqu xmm5, xmmword ptr [rsi + rdx - 32]
    movdqu xmm4, xmmword ptr [rsi + rdx - 16]
    lea r8, [rdi + rdx]
    lea rdx, [r8 - 64]
    lea rcx, [rsi + rcx]
    cmp rax, rdx
    jae .Lcopy_no_loop_sse2_1
    .balign 32
.Lcopy_no_loop_sse2_0:
    movdqu xmm3, xmmword ptr [rcx]
    movdqu xmm2, xmmword ptr [rcx + 16]
    movdqu xmm1, xmmword ptr [rcx + 32]
    movdqu xmm0, xmmword ptr [rcx + 48]
    movdqa xmmword ptr [rax], xmm3
    movdqa xmmword ptr [rax + 16], xmm2
    movdqa xmmword ptr [rax + 32], xmm1
    movdqa xmmword ptr [rax + 48], xmm0
    add rax, 64
    add rcx, 64
    cmp rax, rdx
    jb .Lcopy_no_loop_sse2_0
.Lcopy_no_loop_sse2_1:
    movdqu xmmword ptr [rdx], xmm7
    movdqu xmmword ptr [r8 - 48], xmm6
    movdqu xmmword ptr [r8 - 32], xmm5
    movdqu xmmword ptr [r8 - 16], xmm4
    movdqu xmmword ptr [rdi], xmm8
    mov rax, rdi
    ret
.size copy_no_loop_sse2, . - copy_no_loop_sse2
.size copy_of_loop_sse2, . - copy_of_loop_sse2

.subsection 101
.balign 64, 0xcc
.Lcopy_bulk_quad:
    lea rcx, [rdx - 65536]
    cmp rcx, 262144 - 65536
    jb .Lcopy_quad_split
    /* Copy whole words, then cover the final 0..7 bytes with a single
       in-bounds store. MOVSQ itself does not require ERMS. */
    mov rax, rdi
    mov rcx, rdx
    mov r8, qword ptr [rsi + rdx - 8]
    shr rcx, 3
    rep movsq
    mov qword ptr [rax + rdx - 8], r8
    ret

.balign 32, 0xcc
.type copy_ob_loop_sse2, @function
copy_ob_loop_sse2:
    lea rax, [rdi + rdx]
    lea rcx, [rax - 1]
    and rcx, -16
    mov r8, rcx
    sub r8, rdi
    movdqu xmm8, xmmword ptr [rsi]
    movdqu xmm7, xmmword ptr [rsi + 16]
    movdqu xmm6, xmmword ptr [rsi + 32]
    movdqu xmm5, xmmword ptr [rsi + 48]
    movdqu xmm4, xmmword ptr [rsi + rdx - 16]
    lea rax, [rdi + 64]
    lea rsi, [rsi + r8]
    cmp rcx, rax
    jbe .Lcopy_ob_loop_sse2_1
    .balign 32
.Lcopy_ob_loop_sse2_0:
    lea r8, [rcx - 64]
    movdqu xmm3, xmmword ptr [rsi - 16]
    movdqu xmm2, xmmword ptr [rsi - 32]
    movdqu xmm1, xmmword ptr [rsi - 48]
    movdqu xmm0, xmmword ptr [rsi - 64]
    movdqa xmmword ptr [rcx - 16], xmm3
    movdqa xmmword ptr [rcx - 32], xmm2
    movdqa xmmword ptr [rcx - 48], xmm1
    movdqa xmmword ptr [r8], xmm0
    add rsi, -64
    mov rcx, r8
    cmp r8, rax
    ja .Lcopy_ob_loop_sse2_0
.Lcopy_ob_loop_sse2_1:
    movdqu xmmword ptr [rdi + rdx - 16], xmm4
    movdqu xmmword ptr [rdi + 48], xmm5
    movdqu xmmword ptr [rdi + 32], xmm6
    movdqu xmmword ptr [rdi + 16], xmm7
    movdqu xmmword ptr [rdi], xmm8
    mov rax, rdi
    ret
.size copy_ob_loop_sse2, . - copy_ob_loop_sse2

.subsection 102
.balign 64, 0xcc
.space 32, 0xcc
.type copy_no_nt_sse2, @function
copy_no_nt_sse2:
    mov ecx, edi
    and ecx, 63
    mov eax, 64
    sub rax, rcx
    lea rcx, [rdi + rax]
    lea r9, [rdi + rdx]
    lea r8, [r9 - 64]
    movdqu xmm3, xmmword ptr [rsi]
    movdqu xmm2, xmmword ptr [rsi + 16]
    movdqu xmm1, xmmword ptr [rsi + 32]
    movdqu xmm0, xmmword ptr [rsi + 48]
    movdqu xmmword ptr [rdi], xmm3
    movdqu xmmword ptr [rdi + 16], xmm2
    movdqu xmmword ptr [rdi + 32], xmm1
    movdqu xmmword ptr [rdi + 48], xmm0
    lea rax, [rsi + rax]
    cmp rcx, r8
    jae .Lcopy_no_nt_sse2_1
    .balign 16
.Lcopy_no_nt_sse2_0:
    movdqu xmm3, xmmword ptr [rax]
    movdqu xmm2, xmmword ptr [rax + 16]
    movdqu xmm1, xmmword ptr [rax + 32]
    movdqu xmm0, xmmword ptr [rax + 48]
    movntdq xmmword ptr [rcx], xmm3
    movntdq xmmword ptr [rcx + 16], xmm2
    movntdq xmmword ptr [rcx + 32], xmm1
    movntdq xmmword ptr [rcx + 48], xmm0
    add rcx, 64
    add rax, 64
    cmp rcx, r8
    jb .Lcopy_no_nt_sse2_0
.Lcopy_no_nt_sse2_1:
    sfence
    movdqu xmm3, xmmword ptr [rsi + rdx - 64]
    movdqu xmm2, xmmword ptr [rsi + rdx - 48]
    movdqu xmm1, xmmword ptr [rsi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [r8], xmm3
    movdqu xmmword ptr [r9 - 48], xmm2
    movdqu xmmword ptr [r9 - 32], xmm1
    movdqu xmmword ptr [r9 - 16], xmm0
    mov rax, rdi
    ret
.size copy_no_nt_sse2, . - copy_no_nt_sse2

.subsection 122
.balign 64, 0xcc
.type copy_no_rep_avx2, @function
copy_no_rep_avx2:
.type jcc.copy_no_rep_avx2, @function
jcc.copy_no_rep_avx2:
    mov rax, rdi
    cmp rdx, 2048
    jb .Lcopy_no_rep_avx2_1
    /* Check for page aliasing before loading the head. Only the
       aligned MOVSB path needs to keep those bytes in registers. */
    mov ecx, edi
    sub ecx, esi
    and ecx, 4095
    cmp ecx, 512
    jb .Lrep_avx_near
    mov rcx, rdi
.Lcopy_no_rep_avx2_0:
    vmovdqu xmm3, xmmword ptr [rsi]
    vmovdqu xmm2, xmmword ptr [rsi + 16]
    vmovdqu xmm1, xmmword ptr [rsi + 32]
    vmovdqu xmm0, xmmword ptr [rsi + 48]
    /* Negative distance to the next cache line of the chosen pointer. */
    or rcx, -64
    sub rdi, rcx
    sub rsi, rcx
    add rcx, rdx
    rep movsb
    vmovdqu xmmword ptr [rax], xmm3
    vmovdqu xmmword ptr [rax + 16], xmm2
    vmovdqu xmmword ptr [rax + 32], xmm1
    vmovdqu xmmword ptr [rax + 48], xmm0
    ret
.Lcopy_no_rep_avx2_1:
    mov rcx, rdx
    rep movsb
    ret
.balign 32, 0xcc
.Lrep_avx_near:
    test ecx, ecx
    jnz .Lrep_avx_shift
    lea rcx, [rdx - 65536]
    cmp rcx, 262144 - 65536
    jb .Lcopy_quad_split
    jmp .Lrep_avx_src
.Lrep_avx_shift:
    lea rcx, [rdx - 8192]
    cmp rcx, 65536 - 8192
    jb .Lcopy_avx2_pipe
.Lrep_avx_src:
    mov rcx, rsi
    jmp .Lcopy_no_rep_avx2_0
.size jcc.copy_no_rep_avx2, . - jcc.copy_no_rep_avx2
.size copy_no_rep_avx2, . - copy_no_rep_avx2

.subsection 123
.balign 64, 0xcc
.type copy_of_rep_avx2, @function
copy_of_rep_avx2:
.type jcc.copy_of_rep_avx2, @function
jcc.copy_of_rep_avx2:
    mov rax, rdi
    mov rcx, rsi
    sub rcx, rax
    cmp rcx, 64
    jb copy_of_loop_avx2
    mov rcx, rdx
    rep movsb
    ret
.size copy_of_rep_avx2, . - copy_of_rep_avx2
.size jcc.copy_of_rep_avx2, . - jcc.copy_of_rep_avx2

.subsection 124
.balign 64, 0xcc
.type copy_no_loop_avx2, @function
copy_no_loop_avx2:
.type jcc.copy_no_loop_avx2, @function
jcc.copy_no_loop_avx2:
    /* Matching page offsets use MOVSQ. With a small positive page
       offset difference, put one block of loads ahead of stores.
       Overlapping moves always enter the original forward loop. */
    cmp rdx, 8192
    jb copy_of_loop_avx2
    mov ecx, edi
    sub ecx, esi
    test ecx, 4095
    jz .Lcopy_bulk_quad
    .balign 32
    test ecx, 4096 - 512
    jz .Lcopy_avx2_pipe
    .balign 32
.type copy_of_loop_avx2, @function
copy_of_loop_avx2:
.type jcc.copy_of_loop_avx2, @function
jcc.copy_of_loop_avx2:
    mov eax, edi
    and eax, 31
    mov ecx, 32
    sub rcx, rax
    lea rax, [rdi + rcx]
    vmovdqu ymm8, ymmword ptr [rsi]
    vmovdqu ymm7, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm6, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm5, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm4, ymmword ptr [rsi + rdx - 32]
    lea r8, [rdi + rdx]
    lea rdx, [r8 - 128]
    lea rcx, [rsi + rcx]
    cmp rax, rdx
    jae .Lcopy_no_loop_avx2_1
    .balign 32
.Lcopy_no_loop_avx2_0:
    vmovdqu ymm3, ymmword ptr [rcx]
    vmovdqu ymm2, ymmword ptr [rcx + 32]
    vmovdqu ymm1, ymmword ptr [rcx + 64]
    vmovdqu ymm0, ymmword ptr [rcx + 96]
    vmovdqa ymmword ptr [rax], ymm3
    vmovdqa ymmword ptr [rax + 32], ymm2
    vmovdqa ymmword ptr [rax + 64], ymm1
    vmovdqa ymmword ptr [rax + 96], ymm0
    sub rax, -128
    sub rcx, -128
    cmp rax, rdx
    jb .Lcopy_no_loop_avx2_0
.Lcopy_no_loop_avx2_1:
    vmovdqu ymmword ptr [rdx], ymm7
    vmovdqu ymmword ptr [r8 - 96], ymm6
    vmovdqu ymmword ptr [r8 - 64], ymm5
    vmovdqu ymmword ptr [r8 - 32], ymm4
    vmovdqu ymmword ptr [rdi], ymm8
    mov rax, rdi
    vzeroupper
    ret
.size copy_no_loop_avx2, . - copy_no_loop_avx2
.size copy_of_loop_avx2, . - copy_of_loop_avx2
.size jcc.copy_no_loop_avx2, . - jcc.copy_no_loop_avx2
.size jcc.copy_of_loop_avx2, . - jcc.copy_of_loop_avx2

.subsection 125
.balign 64, 0xcc
.space 32, 0xcc
.type copy_ob_loop_avx2, @function
copy_ob_loop_avx2:
.type jcc.copy_ob_loop_avx2, @function
jcc.copy_ob_loop_avx2:
    lea rcx, [rdi + rdx - 1]
    and rcx, -32
    .irp reg, 4, 5, 6, 7, 8, 9, 10, 11
        vmovdqu ymm\reg, ymmword ptr [rsi + (\reg - 4) * 32]
    .endr
    vmovdqu ymm12, ymmword ptr [rsi + rdx - 32]
    sub rsi, rdi
    lea rax, [rdi + 256]
    .balign 32
.Lcopy_ob_loop_avx2_0:
    .rept 2
        vmovdqu ymm3, ymmword ptr [rcx + rsi - 32]
        vmovdqu ymm2, ymmword ptr [rcx + rsi - 64]
        vmovdqu ymm1, ymmword ptr [rcx + rsi - 96]
        vmovdqu ymm0, ymmword ptr [rcx + rsi - 128]
        vmovdqa ymmword ptr [rcx - 32], ymm3
        vmovdqa ymmword ptr [rcx - 64], ymm2
        vmovdqa ymmword ptr [rcx - 96], ymm1
        vmovdqa ymmword ptr [rcx - 128], ymm0
        add rcx, -128
    .endr
    cmp rcx, rax
    ja .Lcopy_ob_loop_avx2_0
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm12
    .irp reg, 11, 10, 9, 8, 7, 6, 5, 4
        vmovdqu ymmword ptr [rdi + (\reg - 4) * 32], ymm\reg
    .endr
    mov rax, rdi
    vzeroupper
    ret
.size copy_ob_loop_avx2, . - copy_ob_loop_avx2
.size jcc.copy_ob_loop_avx2, . - jcc.copy_ob_loop_avx2

.subsection 126
.balign 64, 0xcc
.type copy_no_nt_avx2, @function
copy_no_nt_avx2:
    mov ecx, edi
    and ecx, 63
    mov eax, 64
    sub rax, rcx
    lea rcx, [rdi + rax]
    lea r9, [rdi + rdx]
    lea r8, [r9 - 128]
    vmovdqu ymm1, ymmword ptr [rsi]
    vmovdqu ymm0, ymmword ptr [rsi + 32]
    vmovdqu ymmword ptr [rdi], ymm1
    vmovdqu ymmword ptr [rdi + 32], ymm0
    lea rax, [rsi + rax]
    cmp rcx, r8
    jae .Lcopy_no_nt_avx2_1
    .balign 32
.Lcopy_no_nt_avx2_0:
    vmovdqu ymm3, ymmword ptr [rax]
    vmovdqu ymm2, ymmword ptr [rax + 32]
    vmovdqu ymm1, ymmword ptr [rax + 64]
    vmovdqu ymm0, ymmword ptr [rax + 96]
    vmovntdq ymmword ptr [rcx], ymm3
    vmovntdq ymmword ptr [rcx + 32], ymm2
    vmovntdq ymmword ptr [rcx + 64], ymm1
    vmovntdq ymmword ptr [rcx + 96], ymm0
    sub rcx, -128
    sub rax, -128
    cmp rcx, r8
    jb .Lcopy_no_nt_avx2_0
.Lcopy_no_nt_avx2_1:
    sfence
    vmovdqu ymm3, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm2, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [r8], ymm3
    vmovdqu ymmword ptr [r9 - 96], ymm2
    vmovdqu ymmword ptr [r9 - 64], ymm1
    vmovdqu ymmword ptr [r9 - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.size copy_no_nt_avx2, . - copy_no_nt_avx2

.subsection 127
.balign 64, 0xcc
.space 32, 0xcc
.type copy_no_nt2_avx2, @function
copy_no_nt2_avx2:
    mov eax, edi
    and eax, 63
    mov r11d, 64
    sub r11, rax
    lea rax, [rdi + r11]
    lea r10, [rdi + rdx]
    lea r9, [r10 - 128]
    vmovdqu ymm1, ymmword ptr [rsi]
    vmovdqu ymm0, ymmword ptr [rsi + 32]
    vmovdqu ymmword ptr [rdi], ymm1
    vmovdqu ymmword ptr [rdi + 32], ymm0
    mov r8, rdi
    sub r8, rsi
    lea rcx, [r10 - 0x2080]
    test r8d, 3584
    je .Lcopy_no_nt2_avx2_1
    cmp rdx, 0x4000
    jb .Lcopy_no_nt2_avx2_1
    cmp rax, rcx
    ja .Lcopy_no_nt2_avx2_1
    lea r8, [rsi + r11]
    mov r11d, 32
    .balign 16
.Lcopy_no_nt2_avx2_0:
    prefetcht0 byte ptr [r8 + 256]
    prefetcht0 byte ptr [r8 + 320]
    prefetcht0 byte ptr [r8 + 0x1100]
    prefetcht0 byte ptr [r8 + 0x1140]
    vmovdqu ymm7, ymmword ptr [r8]
    vmovdqu ymm6, ymmword ptr [r8 + 32]
    vmovdqu ymm5, ymmword ptr [r8 + 64]
    vmovdqu ymm4, ymmword ptr [r8 + 96]
    vmovdqu ymm3, ymmword ptr [r8 + 4096]
    vmovdqu ymm2, ymmword ptr [r8 + 0x1020]
    vmovdqu ymm1, ymmword ptr [r8 + 0x1040]
    vmovdqu ymm0, ymmword ptr [r8 + 0x1060]
    vmovntdq ymmword ptr [rax], ymm7
    vmovntdq ymmword ptr [rax + 32], ymm6
    vmovntdq ymmword ptr [rax + 64], ymm5
    vmovntdq ymmword ptr [rax + 96], ymm4
    vmovntdq ymmword ptr [rax + 4096], ymm3
    vmovntdq ymmword ptr [rax + 0x1020], ymm2
    vmovntdq ymmword ptr [rax + 0x1040], ymm1
    vmovntdq ymmword ptr [rax + 0x1060], ymm0
    dec r11
    {disp32} je .Lcopy_no_nt2_avx2_5
    sub r8, -128
    sub rax, -128
    jmp .Lcopy_no_nt2_avx2_0
.Lcopy_no_nt2_avx2_1:
    lea rcx, [rsi + r11]
.Lcopy_no_nt2_avx2_2:
    cmp rax, r9
    jae .Lcopy_no_nt2_avx2_4
    .balign 32
.Lcopy_no_nt2_avx2_3:
    vmovdqu ymm3, ymmword ptr [rcx]
    vmovdqu ymm2, ymmword ptr [rcx + 32]
    vmovdqu ymm1, ymmword ptr [rcx + 64]
    vmovdqu ymm0, ymmword ptr [rcx + 96]
    vmovntdq ymmword ptr [rax], ymm3
    vmovntdq ymmword ptr [rax + 32], ymm2
    vmovntdq ymmword ptr [rax + 64], ymm1
    vmovntdq ymmword ptr [rax + 96], ymm0
    sub rax, -128
    sub rcx, -128
    cmp rax, r9
    jb .Lcopy_no_nt2_avx2_3
.Lcopy_no_nt2_avx2_4:
    sfence
    vmovdqu ymm3, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm2, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [r9], ymm3
    vmovdqu ymmword ptr [r10 - 96], ymm2
    vmovdqu ymmword ptr [r10 - 64], ymm1
    vmovdqu ymmword ptr [r10 - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lcopy_no_nt2_avx2_5:
    add rax, 0x1080
    cmp rax, rcx
    ja .Lcopy_no_nt2_avx2_6
    add r8, 0x1080
    mov r11d, 32
    jmp .Lcopy_no_nt2_avx2_0
.Lcopy_no_nt2_avx2_6:
    lea rcx, [r8 + 0x1080]
    jmp .Lcopy_no_nt2_avx2_2
.size copy_no_nt2_avx2, . - copy_no_nt2_avx2

.subsection 139
.balign 64, 0xcc
.type copy_of_rep_evex, @function
copy_of_rep_evex:
.type jcc.copy_of_rep_evex, @function
jcc.copy_of_rep_evex:
    mov rax, rdi
    mov rcx, rsi
    sub rcx, rax
    cmp rcx, 64
    jb .Lcopy_of_rep_evex_0
    mov rcx, rdx
    rep movsb
    ret
.Lcopy_of_rep_evex_0:
    {disp32} jmp copy_no_loop_evex
.size copy_of_rep_evex, . - copy_of_rep_evex
.size jcc.copy_of_rep_evex, . - jcc.copy_of_rep_evex

.subsection 140
.balign 64, 0xcc
.type copy_no_loop_evex, @function
copy_no_loop_evex:
.type copy_of_loop_evex, @function
copy_of_loop_evex:
.type jcc.copy_no_loop_evex, @function
jcc.copy_no_loop_evex:
.type jcc.copy_of_loop_evex, @function
jcc.copy_of_loop_evex:
    mov eax, edi
    and eax, 31
    mov ecx, 32
    sub rcx, rax
    lea rax, [rdi + rcx]
    vmovdqu64 ymm24, ymmword ptr [rsi]
    vmovdqu64 ymm23, ymmword ptr [rsi + rdx - 128]
    vmovdqu64 ymm22, ymmword ptr [rsi + rdx - 96]
    vmovdqu64 ymm21, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm20, ymmword ptr [rsi + rdx - 32]
    lea r8, [rdi + rdx]
    lea rdx, [r8 - 128]
    lea rcx, [rsi + rcx]
    cmp rax, rdx
    jae .Lcopy_no_loop_evex_1
    .balign 16
.Lcopy_no_loop_evex_0:
    vmovdqu64 ymm19, ymmword ptr [rcx]
    vmovdqu64 ymm18, ymmword ptr [rcx + 32]
    vmovdqu64 ymm17, ymmword ptr [rcx + 64]
    vmovdqu64 ymm16, ymmword ptr [rcx + 96]
    vmovdqa64 ymmword ptr [rax], ymm19
    vmovdqa64 ymmword ptr [rax + 32], ymm18
    vmovdqa64 ymmword ptr [rax + 64], ymm17
    vmovdqa64 ymmword ptr [rax + 96], ymm16
    sub rax, -128
    sub rcx, -128
    cmp rax, rdx
    jb .Lcopy_no_loop_evex_0
.Lcopy_no_loop_evex_1:
    vmovdqu64 ymmword ptr [rdx], ymm23
    vmovdqu64 ymmword ptr [r8 - 96], ymm22
    vmovdqu64 ymmword ptr [r8 - 64], ymm21
    vmovdqu64 ymmword ptr [r8 - 32], ymm20
    vmovdqu64 ymmword ptr [rdi], ymm24
    mov rax, rdi
    ret
.size copy_no_loop_evex, . - copy_no_loop_evex
.size copy_of_loop_evex, . - copy_of_loop_evex
.size jcc.copy_no_loop_evex, . - jcc.copy_no_loop_evex
.size jcc.copy_of_loop_evex, . - jcc.copy_of_loop_evex

.subsection 141
.balign 64, 0xcc
.type copy_ob_loop_evex, @function
copy_ob_loop_evex:
.type jcc.copy_ob_loop_evex, @function
jcc.copy_ob_loop_evex:
    lea rcx, [rdi + rdx - 1]
    and rcx, -32
    .irp reg, 20, 21, 22, 23, 24, 25, 26, 27
        vmovdqu64 ymm\reg, ymmword ptr [rsi + (\reg - 20) * 32]
    .endr
    vmovdqu64 ymm28, ymmword ptr [rsi + rdx - 32]
    sub rsi, rdi
    lea rax, [rdi + 256]
    .balign 32
.Lcopy_ob_loop_evex_0:
    .rept 2
        vmovdqu64 ymm19, ymmword ptr [rcx + rsi - 32]
        vmovdqu64 ymm18, ymmword ptr [rcx + rsi - 64]
        vmovdqu64 ymm17, ymmword ptr [rcx + rsi - 96]
        vmovdqu64 ymm16, ymmword ptr [rcx + rsi - 128]
        vmovdqa64 ymmword ptr [rcx - 32], ymm19
        vmovdqa64 ymmword ptr [rcx - 64], ymm18
        vmovdqa64 ymmword ptr [rcx - 96], ymm17
        vmovdqa64 ymmword ptr [rcx - 128], ymm16
        add rcx, -128
    .endr
    cmp rcx, rax
    ja .Lcopy_ob_loop_evex_0
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm28
    .irp reg, 27, 26, 25, 24, 23, 22, 21, 20
        vmovdqu64 ymmword ptr [rdi + (\reg - 20) * 32], ymm\reg
    .endr
    mov rax, rdi
    ret
.size copy_ob_loop_evex, . - copy_ob_loop_evex
.size jcc.copy_ob_loop_evex, . - jcc.copy_ob_loop_evex

.subsection 142
.balign 64, 0xcc
.space 32, 0xcc
.type copy_no_nt_evex, @function
copy_no_nt_evex:
    mov ecx, edi
    and ecx, 63
    mov eax, 64
    sub rax, rcx
    lea rcx, [rdi + rax]
    lea r9, [rdi + rdx]
    lea r8, [r9 - 128]
    vmovdqu64 ymm17, ymmword ptr [rsi]
    vmovdqu64 ymm16, ymmword ptr [rsi + 32]
    vmovdqu64 ymmword ptr [rdi], ymm17
    vmovdqu64 ymmword ptr [rdi + 32], ymm16
    lea rax, [rsi + rax]
    cmp rcx, r8
    jae .Lcopy_no_nt_evex_1
    .balign 32
.Lcopy_no_nt_evex_0:
    vmovdqu64 ymm19, ymmword ptr [rax]
    vmovdqu64 ymm18, ymmword ptr [rax + 32]
    vmovdqu64 ymm17, ymmword ptr [rax + 64]
    vmovdqu64 ymm16, ymmword ptr [rax + 96]
    vmovntdq ymmword ptr [rcx], ymm19
    vmovntdq ymmword ptr [rcx + 32], ymm18
    vmovntdq ymmword ptr [rcx + 64], ymm17
    vmovntdq ymmword ptr [rcx + 96], ymm16
    sub rcx, -128
    sub rax, -128
    cmp rcx, r8
    jb .Lcopy_no_nt_evex_0
.Lcopy_no_nt_evex_1:
    sfence
    vmovdqu64 ymm19, ymmword ptr [rsi + rdx - 128]
    vmovdqu64 ymm18, ymmword ptr [rsi + rdx - 96]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [r8], ymm19
    vmovdqu64 ymmword ptr [r9 - 96], ymm18
    vmovdqu64 ymmword ptr [r9 - 64], ymm17
    vmovdqu64 ymmword ptr [r9 - 32], ymm16
    mov rax, rdi
    ret
.size copy_no_nt_evex, . - copy_no_nt_evex

.subsection 147
.balign 64, 0xcc
.type copy_of_rep_evex512, @function
copy_of_rep_evex512:
    mov rax, rdi
    mov rcx, rsi
    sub rcx, rax
    cmp rcx, 64
    jb copy_of_loop_evex512
    mov rcx, rdx
    rep movsb
    ret
.size copy_of_rep_evex512, . - copy_of_rep_evex512

.subsection 148
.balign 64, 0xcc
.type copy_no_loop_evex512, @function
copy_no_loop_evex512:
.type copy_of_loop_evex512, @function
/* For n > 512 the 256-byte loop always runs at least once in either
   direction, even after adjusting either pointer by up to 64 bytes. */
copy_of_loop_evex512:
    cmp rdx, 1024
    jbe .Lcopy_evex512_513_1024
    /* Align loads through 16 KiB, then align stores. Negating the
       selected address with all but its low six bits set gives the
       distance to the next cache line, in the range 1..64. */
    mov eax, edi
    cmp rdx, 16384
    cmovbe eax, esi
    or rax, -64
    neg rax
    vmovdqu64 zmm24, zmmword ptr [rsi]
    vmovdqu64 zmm23, zmmword ptr [rsi + rdx - 256]
    vmovdqu64 zmm22, zmmword ptr [rsi + rdx - 192]
    vmovdqu64 zmm21, zmmword ptr [rsi + rdx - 128]
    vmovdqu64 zmm20, zmmword ptr [rsi + rdx - 64]
    lea rdx, [rdi + rdx - 256]
    lea rcx, [rsi + rax]
    add rax, rdi
    .balign 16
.Lcopy_of_loop_evex512_0:
    vmovdqu64 zmm19, zmmword ptr [rcx]
    vmovdqu64 zmm18, zmmword ptr [rcx + 64]
    vmovdqu64 zmm17, zmmword ptr [rcx + 128]
    vmovdqu64 zmm16, zmmword ptr [rcx + 192]
    vmovdqu64 zmmword ptr [rax], zmm19
    vmovdqu64 zmmword ptr [rax + 64], zmm18
    vmovdqu64 zmmword ptr [rax + 128], zmm17
    vmovdqu64 zmmword ptr [rax + 192], zmm16
    add rax, 256
    add rcx, 256
    cmp rax, rdx
    jb .Lcopy_of_loop_evex512_0
    vmovdqu64 zmmword ptr [rdx], zmm23
    vmovdqu64 zmmword ptr [rdx + 64], zmm22
    vmovdqu64 zmmword ptr [rdx + 128], zmm21
    vmovdqu64 zmmword ptr [rdx + 192], zmm20
    vmovdqu64 zmmword ptr [rdi], zmm24
    mov rax, rdi
    ret
    .balign 32, 0xcc
.Lcopy_evex512_513_1024:
    /* The first and last 512 bytes cover the entire range. Capture
       both before any store so either direction of overlap is safe. */
    .irp reg, 16, 17, 18, 19, 20, 21, 22, 23
        vmovdqu64 zmm\reg, zmmword ptr [rsi + (\reg - 16) * 64]
    .endr
    .irp reg, 24, 25, 26, 27, 28, 29, 30, 31
        vmovdqu64 zmm\reg, zmmword ptr [rsi + rdx - (32 - \reg) * 64]
    .endr
    .irp reg, 16, 17, 18, 19, 20, 21, 22, 23
        vmovdqu64 zmmword ptr [rdi + (\reg - 16) * 64], zmm\reg
    .endr
    .irp reg, 24, 25, 26, 27, 28, 29, 30, 31
        vmovdqu64 zmmword ptr [rdi + rdx - (32 - \reg) * 64], zmm\reg
    .endr
    mov rax, rdi
    ret
.size copy_of_loop_evex512, . - copy_of_loop_evex512
.size copy_no_loop_evex512, . - copy_no_loop_evex512

.subsection 149
.balign 64, 0xcc
.type copy_ob_loop_evex512, @function
copy_ob_loop_evex512:
    cmp rdx, 1024
    jbe .Lcopy_evex512_513_1024
    /* Align the source end through 1 MiB and the destination end
       for larger moves. Subtract the same offset from both ends.
       Each pair of loads precedes its stores. With d >= s for overlap,
       those stores cannot reach the next pair of source lines. */
    mov r8, rdi
    sub r8, rsi
    lea rcx, [rsi + rdx - 1]
    lea rax, [rdx + rdi - 1]
    cmp rdx, 1048576
    cmovbe rax, rcx
    and eax, 63
    sub rcx, rax
    vmovdqu64 zmm24, zmmword ptr [rsi]
    vmovdqu64 zmm23, zmmword ptr [rsi + 64]
    vmovdqu64 zmm22, zmmword ptr [rsi + 128]
    vmovdqu64 zmm21, zmmword ptr [rsi + 192]
    vmovdqu64 zmm20, zmmword ptr [rsi + rdx - 64]
    lea rax, [rdi + 256]
    mov rsi, rcx
    add rcx, r8
    .balign 16
.Lcopy_ob_loop_evex512_0:
    vmovdqu64 zmm19, zmmword ptr [rsi - 64]
    vmovdqu64 zmm18, zmmword ptr [rsi - 128]
    vmovdqu64 zmmword ptr [rcx - 64], zmm19
    vmovdqu64 zmmword ptr [rcx - 128], zmm18
    vmovdqu64 zmm17, zmmword ptr [rsi - 192]
    vmovdqu64 zmm16, zmmword ptr [rsi - 256]
    vmovdqu64 zmmword ptr [rcx - 192], zmm17
    vmovdqu64 zmmword ptr [rcx - 256], zmm16
    add rsi, -256
    sub rcx, 256
    cmp rcx, rax
    ja .Lcopy_ob_loop_evex512_0
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm20
    vmovdqu64 zmmword ptr [rdi + 192], zmm21
    vmovdqu64 zmmword ptr [rdi + 128], zmm22
    vmovdqu64 zmmword ptr [rdi + 64], zmm23
    vmovdqu64 zmmword ptr [rdi], zmm24
    mov rax, rdi
    ret
.size copy_ob_loop_evex512, . - copy_ob_loop_evex512

.balign 64, 0xcc
.type copy_no_nt_evex512, @function
copy_no_nt_evex512:
    mov ecx, edi
    and ecx, 63
    mov eax, 64
    sub rax, rcx
    lea rcx, [rdi + rax]
    lea r9, [rdi + rdx]
    lea r8, [r9 - 256]
    vmovdqu64 zmm16, zmmword ptr [rsi]
    vmovdqu64 zmmword ptr [rdi], zmm16
    lea rax, [rsi + rax]
    cmp rcx, r8
    jae .Lcopy_no_nt_evex512_1
    .balign 32
.Lcopy_no_nt_evex512_0:
    vmovdqu64 zmm19, zmmword ptr [rax]
    vmovdqu64 zmm18, zmmword ptr [rax + 64]
    vmovdqu64 zmm17, zmmword ptr [rax + 128]
    vmovdqu64 zmm16, zmmword ptr [rax + 192]
    vmovntdq zmmword ptr [rcx], zmm19
    vmovntdq zmmword ptr [rcx + 64], zmm18
    vmovntdq zmmword ptr [rcx + 128], zmm17
    vmovntdq zmmword ptr [rcx + 192], zmm16
    add rcx, 256
    add rax, 256
    cmp rcx, r8
    jb .Lcopy_no_nt_evex512_0
.Lcopy_no_nt_evex512_1:
    sfence
    vmovdqu64 zmm19, zmmword ptr [rsi + rdx - 256]
    vmovdqu64 zmm18, zmmword ptr [rsi + rdx - 192]
    vmovdqu64 zmm17, zmmword ptr [rsi + rdx - 128]
    vmovdqu64 zmm16, zmmword ptr [rsi + rdx - 64]
    vmovdqu64 zmmword ptr [r8], zmm19
    vmovdqu64 zmmword ptr [r9 - 192], zmm18
    vmovdqu64 zmmword ptr [r9 - 128], zmm17
    vmovdqu64 zmmword ptr [r9 - 64], zmm16
    mov rax, rdi
    ret
.size copy_no_nt_evex512, . - copy_no_nt_evex512

.subsection 150
.balign 64, 0xcc
.space 32, 0xcc
.type copy_no_nt2_evex512, @function
copy_no_nt2_evex512:
    mov eax, edi
    and eax, 63
    mov r11d, 64
    sub r11, rax
    lea rax, [rdi + r11]
    lea r10, [rdi + rdx]
    lea r9, [r10 - 256]
    vmovdqu64 zmm16, zmmword ptr [rsi]
    vmovdqu64 zmmword ptr [rdi], zmm16
    mov r8, rdi
    sub r8, rsi
    lea rcx, [r10 - 0x2100]
    test r8d, 3584
    je .Lcopy_no_nt2_evex512_1
    cmp rdx, 0x4000
    jb .Lcopy_no_nt2_evex512_1
    cmp rax, rcx
    ja .Lcopy_no_nt2_evex512_1
    lea r8, [rsi + r11]
    mov r11d, 16
    .balign 16
.Lcopy_no_nt2_evex512_0:
    prefetcht0 byte ptr [r8 + 256]
    prefetcht0 byte ptr [r8 + 320]
    prefetcht0 byte ptr [r8 + 0x1100]
    prefetcht0 byte ptr [r8 + 0x1140]
    prefetcht0 byte ptr [r8 + 384]
    prefetcht0 byte ptr [r8 + 448]
    prefetcht0 byte ptr [r8 + 0x1180]
    prefetcht0 byte ptr [r8 + 0x11c0]
    vmovdqu64 zmm23, zmmword ptr [r8]
    vmovdqu64 zmm22, zmmword ptr [r8 + 64]
    vmovdqu64 zmm21, zmmword ptr [r8 + 128]
    vmovdqu64 zmm20, zmmword ptr [r8 + 192]
    vmovdqu64 zmm19, zmmword ptr [r8 + 4096]
    vmovdqu64 zmm18, zmmword ptr [r8 + 0x1040]
    vmovdqu64 zmm17, zmmword ptr [r8 + 0x1080]
    vmovdqu64 zmm16, zmmword ptr [r8 + 0x10c0]
    vmovntdq zmmword ptr [rax], zmm23
    vmovntdq zmmword ptr [rax + 64], zmm22
    vmovntdq zmmword ptr [rax + 128], zmm21
    vmovntdq zmmword ptr [rax + 192], zmm20
    vmovntdq zmmword ptr [rax + 4096], zmm19
    vmovntdq zmmword ptr [rax + 0x1040], zmm18
    vmovntdq zmmword ptr [rax + 0x1080], zmm17
    vmovntdq zmmword ptr [rax + 0x10c0], zmm16
    dec r11
    je .Lcopy_no_nt2_evex512_5
    add r8, 256
    add rax, 256
    jmp .Lcopy_no_nt2_evex512_0
.Lcopy_no_nt2_evex512_1:
    lea rcx, [rsi + r11]
.Lcopy_no_nt2_evex512_2:
    cmp rax, r9
    jae .Lcopy_no_nt2_evex512_4
    .balign 16
.Lcopy_no_nt2_evex512_3:
    vmovdqu64 zmm19, zmmword ptr [rcx]
    vmovdqu64 zmm18, zmmword ptr [rcx + 64]
    vmovdqu64 zmm17, zmmword ptr [rcx + 128]
    vmovdqu64 zmm16, zmmword ptr [rcx + 192]
    vmovntdq zmmword ptr [rax], zmm19
    vmovntdq zmmword ptr [rax + 64], zmm18
    vmovntdq zmmword ptr [rax + 128], zmm17
    vmovntdq zmmword ptr [rax + 192], zmm16
    add rax, 256
    add rcx, 256
    cmp rax, r9
    jb .Lcopy_no_nt2_evex512_3
.Lcopy_no_nt2_evex512_4:
    sfence
    vmovdqu64 zmm19, zmmword ptr [rsi + rdx - 256]
    vmovdqu64 zmm18, zmmword ptr [rsi + rdx - 192]
    vmovdqu64 zmm17, zmmword ptr [rsi + rdx - 128]
    vmovdqu64 zmm16, zmmword ptr [rsi + rdx - 64]
    vmovdqu64 zmmword ptr [r9], zmm19
    vmovdqu64 zmmword ptr [r10 - 192], zmm18
    vmovdqu64 zmmword ptr [r10 - 128], zmm17
    vmovdqu64 zmmword ptr [r10 - 64], zmm16
    mov rax, rdi
    ret
.Lcopy_no_nt2_evex512_5:
    add rax, 0x1100
    cmp rax, rcx
    ja .Lcopy_no_nt2_evex512_6
    add r8, 0x1100
    mov r11d, 16
    jmp .Lcopy_no_nt2_evex512_0
.Lcopy_no_nt2_evex512_6:
    lea rcx, [r8 + 0x1100]
    jmp .Lcopy_no_nt2_evex512_2
.size copy_no_nt2_evex512, . - copy_no_nt2_evex512

.subsection 165
.balign 64, 0xcc
.space 32, 0xcc
.type jcc.copy_no_nt2_avx2, @function
jcc.copy_no_nt2_avx2:
    mov eax, edi
    and eax, 63
    mov r11d, 64
    sub r11, rax
    lea rax, [rdi + r11]
    lea r10, [rdi + rdx]
    lea r9, [r10 - 128]
    vmovdqu ymm1, ymmword ptr [rsi]
    vmovdqu ymm0, ymmword ptr [rsi + 32]
    vmovdqu ymmword ptr [rdi], ymm1
    vmovdqu ymmword ptr [rdi + 32], ymm0
    mov r8, rdi
    sub r8, rsi
    lea rcx, [r10 - 0x2080]
    .balign 32
    test r8d, 3584
    je .Ljcc.copy_no_nt2_avx2_1
    cmp rdx, 0x4000
    jb .Ljcc.copy_no_nt2_avx2_1
    .balign 32
    cmp rax, rcx
    ja .Ljcc.copy_no_nt2_avx2_1
    lea r8, [rsi + r11]
    mov r11d, 32
    .balign 32
.Ljcc.copy_no_nt2_avx2_0:
    prefetcht0 byte ptr [r8 + 256]
    prefetcht0 byte ptr [r8 + 320]
    prefetcht0 byte ptr [r8 + 0x1100]
    prefetcht0 byte ptr [r8 + 0x1140]
    vmovdqu ymm7, ymmword ptr [r8]
    vmovdqu ymm6, ymmword ptr [r8 + 32]
    vmovdqu ymm5, ymmword ptr [r8 + 64]
    vmovdqu ymm4, ymmword ptr [r8 + 96]
    vmovdqu ymm3, ymmword ptr [r8 + 4096]
    vmovdqu ymm2, ymmword ptr [r8 + 0x1020]
    vmovdqu ymm1, ymmword ptr [r8 + 0x1040]
    vmovdqu ymm0, ymmword ptr [r8 + 0x1060]
    vmovntdq ymmword ptr [rax], ymm7
    vmovntdq ymmword ptr [rax + 32], ymm6
    vmovntdq ymmword ptr [rax + 64], ymm5
    vmovntdq ymmword ptr [rax + 96], ymm4
    vmovntdq ymmword ptr [rax + 4096], ymm3
    vmovntdq ymmword ptr [rax + 0x1020], ymm2
    vmovntdq ymmword ptr [rax + 0x1040], ymm1
    vmovntdq ymmword ptr [rax + 0x1060], ymm0
    dec r11
    {disp32} je .Ljcc.copy_no_nt2_avx2_5
    sub r8, -128
    sub rax, -128
    .balign 32
    jmp .Ljcc.copy_no_nt2_avx2_0
.Ljcc.copy_no_nt2_avx2_1:
    lea rcx, [rsi + r11]
.Ljcc.copy_no_nt2_avx2_2:
    cmp rax, r9
    jae .Ljcc.copy_no_nt2_avx2_4
    .balign 16
.Ljcc.copy_no_nt2_avx2_3:
    vmovdqu ymm3, ymmword ptr [rcx]
    vmovdqu ymm2, ymmword ptr [rcx + 32]
    vmovdqu ymm1, ymmword ptr [rcx + 64]
    vmovdqu ymm0, ymmword ptr [rcx + 96]
    vmovntdq ymmword ptr [rax], ymm3
    vmovntdq ymmword ptr [rax + 32], ymm2
    vmovntdq ymmword ptr [rax + 64], ymm1
    vmovntdq ymmword ptr [rax + 96], ymm0
    sub rax, -128
    sub rcx, -128
    .balign 32
    cmp rax, r9
    jb .Ljcc.copy_no_nt2_avx2_3
.Ljcc.copy_no_nt2_avx2_4:
    sfence
    vmovdqu ymm3, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm2, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [r9], ymm3
    vmovdqu ymmword ptr [r10 - 96], ymm2
    vmovdqu ymmword ptr [r10 - 64], ymm1
    vmovdqu ymmword ptr [r10 - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Ljcc.copy_no_nt2_avx2_5:
    add rax, 0x1080
    cmp rax, rcx
    ja .Ljcc.copy_no_nt2_avx2_6
    add r8, 0x1080
    mov r11d, 32
    jmp .Ljcc.copy_no_nt2_avx2_0
.Ljcc.copy_no_nt2_avx2_6:
    lea rcx, [r8 + 0x1080]
    jmp .Ljcc.copy_no_nt2_avx2_2
.size jcc.copy_no_nt2_avx2, . - jcc.copy_no_nt2_avx2

.subsection 166
.balign 64, 0xcc
.space 32, 0xcc
.type jcc.copy_no_nt2_evex512, @function
jcc.copy_no_nt2_evex512:
    mov eax, edi
    and eax, 63
    mov r11d, 64
    sub r11, rax
    lea rax, [rdi + r11]
    lea r10, [rdi + rdx]
    lea r9, [r10 - 256]
    vmovdqu64 zmm16, zmmword ptr [rsi]
    vmovdqu64 zmmword ptr [rdi], zmm16
    mov r8, rdi
    sub r8, rsi
    lea rcx, [r10 - 0x2100]
    .balign 32
    test r8d, 3584
    je .Ljcc.copy_no_nt2_evex512_1
    cmp rdx, 0x4000
    jb .Ljcc.copy_no_nt2_evex512_1
    .balign 32
    cmp rax, rcx
    ja .Ljcc.copy_no_nt2_evex512_1
    lea r8, [rsi + r11]
    mov r11d, 16
    .balign 32
.Ljcc.copy_no_nt2_evex512_0:
    prefetcht0 byte ptr [r8 + 256]
    prefetcht0 byte ptr [r8 + 320]
    prefetcht0 byte ptr [r8 + 0x1100]
    prefetcht0 byte ptr [r8 + 0x1140]
    prefetcht0 byte ptr [r8 + 384]
    prefetcht0 byte ptr [r8 + 448]
    prefetcht0 byte ptr [r8 + 0x1180]
    prefetcht0 byte ptr [r8 + 0x11c0]
    vmovdqu64 zmm23, zmmword ptr [r8]
    vmovdqu64 zmm22, zmmword ptr [r8 + 64]
    vmovdqu64 zmm21, zmmword ptr [r8 + 128]
    vmovdqu64 zmm20, zmmword ptr [r8 + 192]
    vmovdqu64 zmm19, zmmword ptr [r8 + 4096]
    vmovdqu64 zmm18, zmmword ptr [r8 + 0x1040]
    vmovdqu64 zmm17, zmmword ptr [r8 + 0x1080]
    vmovdqu64 zmm16, zmmword ptr [r8 + 0x10c0]
    vmovntdq zmmword ptr [rax], zmm23
    vmovntdq zmmword ptr [rax + 64], zmm22
    vmovntdq zmmword ptr [rax + 128], zmm21
    vmovntdq zmmword ptr [rax + 192], zmm20
    vmovntdq zmmword ptr [rax + 4096], zmm19
    vmovntdq zmmword ptr [rax + 0x1040], zmm18
    vmovntdq zmmword ptr [rax + 0x1080], zmm17
    vmovntdq zmmword ptr [rax + 0x10c0], zmm16
    dec r11
    je .Ljcc.copy_no_nt2_evex512_5
    add r8, 256
    add rax, 256
    jmp .Ljcc.copy_no_nt2_evex512_0
.Ljcc.copy_no_nt2_evex512_1:
    lea rcx, [rsi + r11]
.Ljcc.copy_no_nt2_evex512_2:
    cmp rax, r9
    jae .Ljcc.copy_no_nt2_evex512_4
    .balign 32
.Ljcc.copy_no_nt2_evex512_3:
    vmovdqu64 zmm19, zmmword ptr [rcx]
    vmovdqu64 zmm18, zmmword ptr [rcx + 64]
    vmovdqu64 zmm17, zmmword ptr [rcx + 128]
    vmovdqu64 zmm16, zmmword ptr [rcx + 192]
    vmovntdq zmmword ptr [rax], zmm19
    vmovntdq zmmword ptr [rax + 64], zmm18
    vmovntdq zmmword ptr [rax + 128], zmm17
    vmovntdq zmmword ptr [rax + 192], zmm16
    add rax, 256
    add rcx, 256
    cmp rax, r9
    jb .Ljcc.copy_no_nt2_evex512_3
.Ljcc.copy_no_nt2_evex512_4:
    sfence
    vmovdqu64 zmm19, zmmword ptr [rsi + rdx - 256]
    vmovdqu64 zmm18, zmmword ptr [rsi + rdx - 192]
    vmovdqu64 zmm17, zmmword ptr [rsi + rdx - 128]
    vmovdqu64 zmm16, zmmword ptr [rsi + rdx - 64]
    vmovdqu64 zmmword ptr [r9], zmm19
    vmovdqu64 zmmword ptr [r10 - 192], zmm18
    vmovdqu64 zmmword ptr [r10 - 128], zmm17
    vmovdqu64 zmmword ptr [r10 - 64], zmm16
    mov rax, rdi
    ret
.Ljcc.copy_no_nt2_evex512_5:
    add rax, 0x1100
    cmp rax, rcx
    ja .Ljcc.copy_no_nt2_evex512_6
    add r8, 0x1100
    mov r11d, 16
    jmp .Ljcc.copy_no_nt2_evex512_0
.Ljcc.copy_no_nt2_evex512_6:
    lea rcx, [r8 + 0x1100]
    jmp .Ljcc.copy_no_nt2_evex512_2
.size jcc.copy_no_nt2_evex512, . - jcc.copy_no_nt2_evex512

.subsection 248
.balign 64, 0xcc
.type avx2_copy_page, @function
avx2_copy_page:
.Lcopy_avx2_pipe:
    /* Only disjoint copies of at least 8 KiB can reach this point.
       Write the edges first so the loop can align the destination
       and stop after the last complete block. */
    mov rax, rdi
    lea r10, [rdi + rdx - 512]
    vmovdqu ymm15, ymmword ptr [rsi]
    vmovdqu ymmword ptr [rdi], ymm15
    .irp reg, 0, 1, 2, 3, 4, 5, 6, 7
        vmovdqu ymm\reg, ymmword ptr [rsi + rdx - 256 + \reg * 32]
    .endr
    .irp reg, 0, 1, 2, 3, 4, 5, 6, 7
        vmovdqu ymmword ptr [rdi + rdx - 256 + \reg * 32], ymm\reg
    .endr

    /* Use the last complete block as the upper bound for prefetch.
       Even the last hint stays within the source buffer. */
    lea r11, [rsi + rdx - (4096 + 256)]
    sub rsi, rdi
    add rdi, 32
    and rdi, -32
    add rsi, rdi
    .irp reg, 0, 1, 2, 3, 4, 5, 6, 7
        vmovdqu ymm\reg, ymmword ptr [rsi + \reg * 32]
    .endr
    .balign 32
.Lcopy_avx2_next:
    mov r8, rsi
    cmp rsi, r11
    cmova r8, r11
    /* Every iteration stores the current 256 bytes and loads the
       next block before reaching those offsets in the destination. */
    .irp reg, 0, 1, 2, 3, 4, 5, 6, 7
        vmovdqa ymmword ptr [rdi + \reg * 32], ymm\reg
        .if \reg % 2 == 0
            prefetcht0 byte ptr [r8 + 4096 + \reg * 32]
        .endif
        vmovdqu ymm\reg, ymmword ptr [rsi + 256 + \reg * 32]
    .endr
    add rdi, 256
    add rsi, 256
    cmp rdi, r10
    jbe .Lcopy_avx2_next
    .irp reg, 0, 1, 2, 3, 4, 5, 6, 7
        vmovdqa ymmword ptr [rdi + \reg * 32], ymm\reg
    .endr
    vzeroupper
    ret
.size avx2_copy_page, . - avx2_copy_page

.subsection 247
.balign 32, 0xcc
.Lcopy_quad_split:
    /* Disjoint, equal page offsets, 64 KiB <= n < 256 KiB. Cover
       the fractional word, then copy the last 24 KiB of whole words,
       the middle, and the first 24 KiB for forward reuse. */
    mov rax, rdi
    mov r8, rsi
    mov r9, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi + rdx - 8], r9
    and rdx, -8
    lea rdi, [rdi + rdx - 24576]
    lea rsi, [rsi + rdx - 24576]
    mov ecx, 3072
    rep movsq
    lea rdi, [rax + 24576]
    lea rsi, [r8 + 24576]
    lea rcx, [rdx - 49152]
    shr rcx, 3
    rep movsq
    mov rdi, rax
    mov rsi, r8
    mov ecx, 3072
    rep movsq
    ret
