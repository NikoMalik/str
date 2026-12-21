.subsection 0
.globl str_memcpy
.type str_memcpy, @function
str_memcpy:
.Llocal_str_memcpy:
    cmp rdx, 32
    ja .Lstr_memcpy_0
    cmp rdx, 8
    jb .Lstr_memcpy_1
    cmp rdx, 16
    jb .Lstr_memcpy_2
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lstr_memcpy_0:
    cmp rdx, 64
    jbe .Lstr_memcpy_pair
    jmp qword ptr [rip + .Lslot_memcpy]
.Lstr_memcpy_1:
    cmp rdx, 4
    jb .Lstr_memcpy_3
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lstr_memcpy_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lstr_memcpy_3:
    .balign 32
    cmp rdx, 2
    jb .Lstr_memcpy_4
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lstr_memcpy_4:
    test rdx, rdx
    je .Lstr_memcpy_5
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lstr_memcpy_5:
    mov rax, rdi
    ret
.Lstr_memcpy_pair:
    movdqu xmm3, xmmword ptr [rsi]
    movdqu xmm2, xmmword ptr [rsi + 16]
    movdqu xmm1, xmmword ptr [rsi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm3
    movdqu xmmword ptr [rdi + 16], xmm2
    movdqu xmmword ptr [rdi + rdx - 32], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.size str_memcpy, . - str_memcpy

.subsection 12
.balign 4096, 0xcc
.type base.memcpy_sse2, @function
base.memcpy_sse2:
    cmp rdx, 64
    ja .Lbase.memcpy_sse2_3
    cmp rdx, 32
    ja .Lbase.memcpy_sse2_0
    cmp rdx, 8
    jb .Lbase.memcpy_sse2_1
    cmp rdx, 16
    jb .Lbase.memcpy_sse2_2
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_0:
    cmp rdx, 64
    ja .Lbase.memcpy_sse2_3
    movdqu xmm3, xmmword ptr [rsi]
    movdqu xmm2, xmmword ptr [rsi + 16]
    movdqu xmm1, xmmword ptr [rsi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm3
    movdqu xmmword ptr [rdi + 16], xmm2
    movdqu xmmword ptr [rdi + rdx - 32], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_1:
    cmp rdx, 4
    {disp32} jb .Lbase.memcpy_sse2_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_3:
    cmp rdx, 128
    ja .Lbase.memcpy_sse2_5
    movdqu xmm7, xmmword ptr [rsi]
    movdqu xmm6, xmmword ptr [rsi + 16]
    movdqu xmm5, xmmword ptr [rsi + 32]
    movdqu xmm4, xmmword ptr [rsi + 48]
    movdqu xmm3, xmmword ptr [rsi + rdx - 64]
    movdqu xmm2, xmmword ptr [rsi + rdx - 48]
    movdqu xmm1, xmmword ptr [rsi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm7
    movdqu xmmword ptr [rdi + 16], xmm6
    movdqu xmmword ptr [rdi + 32], xmm5
    movdqu xmmword ptr [rdi + 48], xmm4
    movdqu xmmword ptr [rdi + rdx - 64], xmm3
    movdqu xmmword ptr [rdi + rdx - 48], xmm2
    movdqu xmmword ptr [rdi + rdx - 32], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_4:
    cmp rdx, 2
    jb .Lbase.memcpy_sse2_8
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_5:
    cmp rdx, 512
    ja .Lbase.memcpy_sse2_9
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
    jae .Lbase.memcpy_sse2_7
    .balign 32
.Lbase.memcpy_sse2_6:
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
    jb .Lbase.memcpy_sse2_6
.Lbase.memcpy_sse2_7:
    movdqu xmmword ptr [rdx], xmm7
    movdqu xmmword ptr [r8 - 48], xmm6
    movdqu xmmword ptr [r8 - 32], xmm5
    movdqu xmmword ptr [r8 - 16], xmm4
    movdqu xmmword ptr [rdi], xmm8
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_8:
    test rdx, rdx
    je .Lbase.memcpy_sse2_10
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_9:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lbase.memcpy_sse2_11
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Lbase.memcpy_sse2_10:
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_11:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Lbase.memcpy_sse2_12
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Lbase.memcpy_sse2_12:
    jmp qword ptr [rip + .Lslot_copy_no_2]
.size base.memcpy_sse2, . - base.memcpy_sse2

.subsection 24
.balign 4096, 0xcc
.type sse42.memcpy_sse2, @function
sse42.memcpy_sse2:
    cmp rdx, 64
    ja .Lsse42.memcpy_sse2_3
    cmp rdx, 32
    ja .Lsse42.memcpy_sse2_0
    cmp rdx, 8
    jb .Lsse42.memcpy_sse2_1
    cmp rdx, 16
    jb .Lsse42.memcpy_sse2_2
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_0:
    cmp rdx, 64
    ja .Lsse42.memcpy_sse2_3
    movdqu xmm3, xmmword ptr [rsi]
    movdqu xmm2, xmmword ptr [rsi + 16]
    movdqu xmm1, xmmword ptr [rsi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm3
    movdqu xmmword ptr [rdi + 16], xmm2
    movdqu xmmword ptr [rdi + rdx - 32], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_1:
    cmp rdx, 4
    {disp32} jb .Lsse42.memcpy_sse2_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_3:
    cmp rdx, 128
    ja .Lsse42.memcpy_sse2_5
    movdqu xmm7, xmmword ptr [rsi]
    movdqu xmm6, xmmword ptr [rsi + 16]
    movdqu xmm5, xmmword ptr [rsi + 32]
    movdqu xmm4, xmmword ptr [rsi + 48]
    movdqu xmm3, xmmword ptr [rsi + rdx - 64]
    movdqu xmm2, xmmword ptr [rsi + rdx - 48]
    movdqu xmm1, xmmword ptr [rsi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm7
    movdqu xmmword ptr [rdi + 16], xmm6
    movdqu xmmword ptr [rdi + 32], xmm5
    movdqu xmmword ptr [rdi + 48], xmm4
    movdqu xmmword ptr [rdi + rdx - 64], xmm3
    movdqu xmmword ptr [rdi + rdx - 48], xmm2
    movdqu xmmword ptr [rdi + rdx - 32], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_4:
    cmp rdx, 2
    jb .Lsse42.memcpy_sse2_8
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_5:
    cmp rdx, 512
    ja .Lsse42.memcpy_sse2_9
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
    jae .Lsse42.memcpy_sse2_7
    .balign 32
.Lsse42.memcpy_sse2_6:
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
    jb .Lsse42.memcpy_sse2_6
.Lsse42.memcpy_sse2_7:
    movdqu xmmword ptr [rdx], xmm7
    movdqu xmmword ptr [r8 - 48], xmm6
    movdqu xmmword ptr [r8 - 32], xmm5
    movdqu xmmword ptr [r8 - 16], xmm4
    movdqu xmmword ptr [rdi], xmm8
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_8:
    test rdx, rdx
    je .Lsse42.memcpy_sse2_10
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_9:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lsse42.memcpy_sse2_11
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Lsse42.memcpy_sse2_10:
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_11:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Lsse42.memcpy_sse2_12
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Lsse42.memcpy_sse2_12:
    jmp qword ptr [rip + .Lslot_copy_no_2]
.size sse42.memcpy_sse2, . - sse42.memcpy_sse2

.subsection 36
.balign 4096, 0xcc
.type avx2.memcpy_avx2, @function
avx2.memcpy_avx2:
    cmp rdx, 64
    ja .Lavx2.memcpy_avx2_3
    cmp rdx, 32
    ja .Lavx2.memcpy_avx2_0
    cmp rdx, 8
    jb .Lavx2.memcpy_avx2_1
    cmp rdx, 16
    jb .Lavx2.memcpy_avx2_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2.memcpy_avx2_0:
    cmp rdx, 64
    ja .Lavx2.memcpy_avx2_3
    vmovdqu xmm3, xmmword ptr [rsi]
    vmovdqu xmm2, xmmword ptr [rsi + 16]
    vmovdqu xmm1, xmmword ptr [rsi + rdx - 32]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm3
    vmovdqu xmmword ptr [rdi + 16], xmm2
    vmovdqu xmmword ptr [rdi + rdx - 32], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2.memcpy_avx2_1:
    cmp rdx, 4
    jb .Lavx2.memcpy_avx2_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lavx2.memcpy_avx2_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lavx2.memcpy_avx2_3:
    mov rax, rdi
.Lavx2.memcpy_avx2_13:
    cmp rdx, 128
    ja .Lavx2.memcpy_avx2_5
    vmovdqu ymm3, ymmword ptr [rsi]
    vmovdqu ymm2, ymmword ptr [rsi + 32]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm3
    vmovdqu ymmword ptr [rdi + 32], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    vzeroupper
    ret
.Lavx2.memcpy_avx2_4:
    cmp rdx, 2
    jb .Lavx2.memcpy_avx2_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lavx2.memcpy_avx2_5:
    cmp rdx, 256
    ja .Lavx2.memcpy_avx2_7
    vmovdqu ymm7, ymmword ptr [rsi]
    vmovdqu ymm6, ymmword ptr [rsi + 32]
    vmovdqu ymm5, ymmword ptr [rsi + 64]
    vmovdqu ymm4, ymmword ptr [rsi + 96]
    vmovdqu ymm3, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm2, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm7
    vmovdqu ymmword ptr [rdi + 32], ymm6
    vmovdqu ymmword ptr [rdi + 64], ymm5
    vmovdqu ymmword ptr [rdi + 96], ymm4
    vmovdqu ymmword ptr [rdi + rdx - 128], ymm3
    vmovdqu ymmword ptr [rdi + rdx - 96], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    vzeroupper
    ret
.Lavx2.memcpy_avx2_6:
    test rdx, rdx
    je .Lavx2.memcpy_avx2_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lavx2.memcpy_avx2_7:
    cmp rdx, 512
    ja .Lavx2.memcpy_avx2_9
    vmovdqu ymm15, ymmword ptr [rsi]
    vmovdqu ymm14, ymmword ptr [rsi + 32]
    vmovdqu ymm13, ymmword ptr [rsi + 64]
    vmovdqu ymm12, ymmword ptr [rsi + 96]
    vmovdqu ymm11, ymmword ptr [rsi + 128]
    vmovdqu ymm10, ymmword ptr [rsi + 160]
    vmovdqu ymm9, ymmword ptr [rsi + 192]
    vmovdqu ymm8, ymmword ptr [rsi + 224]
    vmovdqu ymm7, ymmword ptr [rsi + rdx - 256]
    vmovdqu ymm6, ymmword ptr [rsi + rdx - 224]
    vmovdqu ymm5, ymmword ptr [rsi + rdx - 192]
    vmovdqu ymm4, ymmword ptr [rsi + rdx - 160]
    vmovdqu ymm3, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm2, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm15
    vmovdqu ymmword ptr [rdi + 32], ymm14
    vmovdqu ymmword ptr [rdi + 64], ymm13
    vmovdqu ymmword ptr [rdi + 96], ymm12
    vmovdqu ymmword ptr [rdi + 128], ymm11
    vmovdqu ymmword ptr [rdi + 160], ymm10
    vmovdqu ymmword ptr [rdi + 192], ymm9
    vmovdqu ymmword ptr [rdi + 224], ymm8
    vmovdqu ymmword ptr [rdi + rdx - 256], ymm7
    vmovdqu ymmword ptr [rdi + rdx - 224], ymm6
    vmovdqu ymmword ptr [rdi + rdx - 192], ymm5
    vmovdqu ymmword ptr [rdi + rdx - 160], ymm4
    vmovdqu ymmword ptr [rdi + rdx - 128], ymm3
    vmovdqu ymmword ptr [rdi + rdx - 96], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    vzeroupper
    ret
.Lavx2.memcpy_avx2_8:
    mov rax, rdi
    ret
.Lavx2.memcpy_avx2_9:
    cmp rax, rdi
    jne .Lmempcpy_big_avx2
.Lavx2.memcpy_avx2_12:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lavx2.memcpy_avx2_10
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Lavx2.memcpy_avx2_10:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Lavx2.memcpy_avx2_11
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Lavx2.memcpy_avx2_11:
    jmp qword ptr [rip + .Lslot_copy_no_2]
    .p2align 4
.Lmempcpy_avx2:
    lea rax, [rdi + rdx]
    jmp .Lavx2.memcpy_avx2_13
.Lmempcpy_big_avx2:
    push rax
    call .Lavx2.memcpy_avx2_12
    pop rax
    ret
.size avx2.memcpy_avx2, . - avx2.memcpy_avx2

.subsection 48
.balign 4096, 0xcc
.type avx2_jcc.memcpy_avx2_jcc, @function
avx2_jcc.memcpy_avx2_jcc:
    cmp rdx, 64
    ja .Lavx2_jcc.memcpy_avx2_jcc_3
    cmp rdx, 32
    ja .Lavx2_jcc.memcpy_avx2_jcc_0
    cmp rdx, 8
    jb .Lavx2_jcc.memcpy_avx2_jcc_1
    cmp rdx, 16
    jb .Lavx2_jcc.memcpy_avx2_jcc_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2_jcc.memcpy_avx2_jcc_0:
    cmp rdx, 64
    ja .Lavx2_jcc.memcpy_avx2_jcc_3
    vmovdqu xmm3, xmmword ptr [rsi]
    vmovdqu xmm2, xmmword ptr [rsi + 16]
    vmovdqu xmm1, xmmword ptr [rsi + rdx - 32]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm3
    vmovdqu xmmword ptr [rdi + 16], xmm2
    vmovdqu xmmword ptr [rdi + rdx - 32], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2_jcc.memcpy_avx2_jcc_1:
    .balign 32
    cmp rdx, 4
    jb .Lavx2_jcc.memcpy_avx2_jcc_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lavx2_jcc.memcpy_avx2_jcc_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lavx2_jcc.memcpy_avx2_jcc_3:
    mov rax, rdi
.Lavx2_jcc.memcpy_avx2_jcc_13:
    cmp rdx, 128
    ja .Lavx2_jcc.memcpy_avx2_jcc_5
    vmovdqu ymm3, ymmword ptr [rsi]
    vmovdqu ymm2, ymmword ptr [rsi + 32]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm3
    vmovdqu ymmword ptr [rdi + 32], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    vzeroupper
    ret
.Lavx2_jcc.memcpy_avx2_jcc_4:
    cmp rdx, 2
    jb .Lavx2_jcc.memcpy_avx2_jcc_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lavx2_jcc.memcpy_avx2_jcc_5:
    .balign 32
    cmp rdx, 256
    ja .Lavx2_jcc.memcpy_avx2_jcc_7
    vmovdqu ymm7, ymmword ptr [rsi]
    vmovdqu ymm6, ymmword ptr [rsi + 32]
    vmovdqu ymm5, ymmword ptr [rsi + 64]
    vmovdqu ymm4, ymmword ptr [rsi + 96]
    vmovdqu ymm3, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm2, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm7
    vmovdqu ymmword ptr [rdi + 32], ymm6
    vmovdqu ymmword ptr [rdi + 64], ymm5
    vmovdqu ymmword ptr [rdi + 96], ymm4
    vmovdqu ymmword ptr [rdi + rdx - 128], ymm3
    vmovdqu ymmword ptr [rdi + rdx - 96], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    vzeroupper
    ret
.Lavx2_jcc.memcpy_avx2_jcc_6:
    test rdx, rdx
    je .Lavx2_jcc.memcpy_avx2_jcc_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lavx2_jcc.memcpy_avx2_jcc_7:
    .balign 32
    cmp rdx, 512
    ja .Lavx2_jcc.memcpy_avx2_jcc_9
    vmovdqu ymm15, ymmword ptr [rsi]
    vmovdqu ymm14, ymmword ptr [rsi + 32]
    vmovdqu ymm13, ymmword ptr [rsi + 64]
    vmovdqu ymm12, ymmword ptr [rsi + 96]
    vmovdqu ymm11, ymmword ptr [rsi + 128]
    vmovdqu ymm10, ymmword ptr [rsi + 160]
    vmovdqu ymm9, ymmword ptr [rsi + 192]
    vmovdqu ymm8, ymmword ptr [rsi + 224]
    vmovdqu ymm7, ymmword ptr [rsi + rdx - 256]
    vmovdqu ymm6, ymmword ptr [rsi + rdx - 224]
    vmovdqu ymm5, ymmword ptr [rsi + rdx - 192]
    vmovdqu ymm4, ymmword ptr [rsi + rdx - 160]
    vmovdqu ymm3, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm2, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm15
    vmovdqu ymmword ptr [rdi + 32], ymm14
    vmovdqu ymmword ptr [rdi + 64], ymm13
    vmovdqu ymmword ptr [rdi + 96], ymm12
    vmovdqu ymmword ptr [rdi + 128], ymm11
    vmovdqu ymmword ptr [rdi + 160], ymm10
    vmovdqu ymmword ptr [rdi + 192], ymm9
    vmovdqu ymmword ptr [rdi + 224], ymm8
    vmovdqu ymmword ptr [rdi + rdx - 256], ymm7
    vmovdqu ymmword ptr [rdi + rdx - 224], ymm6
    vmovdqu ymmword ptr [rdi + rdx - 192], ymm5
    vmovdqu ymmword ptr [rdi + rdx - 160], ymm4
    vmovdqu ymmword ptr [rdi + rdx - 128], ymm3
    vmovdqu ymmword ptr [rdi + rdx - 96], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    vzeroupper
    ret
.Lavx2_jcc.memcpy_avx2_jcc_8:
    mov rax, rdi
    ret
.Lavx2_jcc.memcpy_avx2_jcc_9:
    cmp rax, rdi
    jne .Lmempcpy_big_avx2_jcc
    .p2align 5
.Lavx2_jcc.memcpy_avx2_jcc_12:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lavx2_jcc.memcpy_avx2_jcc_10
    .balign 32
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Lavx2_jcc.memcpy_avx2_jcc_10:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Lavx2_jcc.memcpy_avx2_jcc_11
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Lavx2_jcc.memcpy_avx2_jcc_11:
    jmp qword ptr [rip + .Lslot_copy_no_2]
    .p2align 4
.Lmempcpy_avx2_jcc:
    lea rax, [rdi + rdx]
    jmp .Lavx2_jcc.memcpy_avx2_jcc_13
.Lmempcpy_big_avx2_jcc:
    push rax
    call .Lavx2_jcc.memcpy_avx2_jcc_12
    pop rax
    ret
.size avx2_jcc.memcpy_avx2_jcc, . - avx2_jcc.memcpy_avx2_jcc

.subsection 60
.balign 4096, 0xcc
.type evex.memcpy_evex, @function
evex.memcpy_evex:
    cmp rdx, 64
    ja .Levex.memcpy_evex_3
    cmp rdx, 32
    ja .Levex.memcpy_evex_0
    cmp rdx, 8
    jb .Levex.memcpy_evex_1
    cmp rdx, 16
    jb .Levex.memcpy_evex_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Levex.memcpy_evex_0:
    cmp rdx, 64
    ja .Levex.memcpy_evex_3
    vmovdqu64 ymm17, ymmword ptr [rsi]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex.memcpy_evex_1:
    cmp rdx, 4
    jb .Levex.memcpy_evex_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Levex.memcpy_evex_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Levex.memcpy_evex_3:
    mov rax, rdi
.Levex.memcpy_evex_13:
    cmp rdx, 128
    ja .Levex.memcpy_evex_5
    vmovdqu64 ymm19, ymmword ptr [rsi]
    vmovdqu64 ymm18, ymmword ptr [rsi + 32]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm19
    vmovdqu64 ymmword ptr [rdi + 32], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    ret
.Levex.memcpy_evex_4:
    cmp rdx, 2
    jb .Levex.memcpy_evex_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Levex.memcpy_evex_5:
    cmp rdx, 256
    {disp32} ja .Levex.memcpy_evex_7
    vmovdqu64 ymm23, ymmword ptr [rsi]
    vmovdqu64 ymm22, ymmword ptr [rsi + 32]
    vmovdqu64 ymm21, ymmword ptr [rsi + 64]
    vmovdqu64 ymm20, ymmword ptr [rsi + 96]
    vmovdqu64 ymm19, ymmword ptr [rsi + rdx - 128]
    vmovdqu64 ymm18, ymmword ptr [rsi + rdx - 96]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm23
    vmovdqu64 ymmword ptr [rdi + 32], ymm22
    vmovdqu64 ymmword ptr [rdi + 64], ymm21
    vmovdqu64 ymmword ptr [rdi + 96], ymm20
    vmovdqu64 ymmword ptr [rdi + rdx - 128], ymm19
    vmovdqu64 ymmword ptr [rdi + rdx - 96], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    ret
.Levex.memcpy_evex_6:
    test rdx, rdx
    je .Levex.memcpy_evex_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Levex.memcpy_evex_7:
    cmp rdx, 512
    ja .Levex.memcpy_evex_9
    vmovdqu64 ymm31, ymmword ptr [rsi]
    vmovdqu64 ymm30, ymmword ptr [rsi + 32]
    vmovdqu64 ymm29, ymmword ptr [rsi + 64]
    vmovdqu64 ymm28, ymmword ptr [rsi + 96]
    vmovdqu64 ymm27, ymmword ptr [rsi + 128]
    vmovdqu64 ymm26, ymmword ptr [rsi + 160]
    vmovdqu64 ymm25, ymmword ptr [rsi + 192]
    vmovdqu64 ymm24, ymmword ptr [rsi + 224]
    vmovdqu64 ymm23, ymmword ptr [rsi + rdx - 256]
    vmovdqu64 ymm22, ymmword ptr [rsi + rdx - 224]
    vmovdqu64 ymm21, ymmword ptr [rsi + rdx - 192]
    vmovdqu64 ymm20, ymmword ptr [rsi + rdx - 160]
    vmovdqu64 ymm19, ymmword ptr [rsi + rdx - 128]
    vmovdqu64 ymm18, ymmword ptr [rsi + rdx - 96]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm31
    vmovdqu64 ymmword ptr [rdi + 32], ymm30
    vmovdqu64 ymmword ptr [rdi + 64], ymm29
    vmovdqu64 ymmword ptr [rdi + 96], ymm28
    vmovdqu64 ymmword ptr [rdi + 128], ymm27
    vmovdqu64 ymmword ptr [rdi + 160], ymm26
    vmovdqu64 ymmword ptr [rdi + 192], ymm25
    vmovdqu64 ymmword ptr [rdi + 224], ymm24
    vmovdqu64 ymmword ptr [rdi + rdx - 256], ymm23
    vmovdqu64 ymmword ptr [rdi + rdx - 224], ymm22
    vmovdqu64 ymmword ptr [rdi + rdx - 192], ymm21
    vmovdqu64 ymmword ptr [rdi + rdx - 160], ymm20
    vmovdqu64 ymmword ptr [rdi + rdx - 128], ymm19
    vmovdqu64 ymmword ptr [rdi + rdx - 96], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    ret
.Levex.memcpy_evex_8:
    mov rax, rdi
    ret
.Levex.memcpy_evex_9:
    cmp rax, rdi
    jne .Lmempcpy_big_evex
.Levex.memcpy_evex_12:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Levex.memcpy_evex_10
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Levex.memcpy_evex_10:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Levex.memcpy_evex_11
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Levex.memcpy_evex_11:
    jmp qword ptr [rip + .Lslot_copy_no_2]
    .p2align 4
.Lmempcpy_evex:
    lea rax, [rdi + rdx]
    jmp .Levex.memcpy_evex_13
.Lmempcpy_big_evex:
    push rax
    call .Levex.memcpy_evex_12
    pop rax
    ret
.size evex.memcpy_evex, . - evex.memcpy_evex

.subsection 72
.balign 4096, 0xcc
.type evex_jcc.memcpy_evex_jcc, @function
evex_jcc.memcpy_evex_jcc:
    cmp rdx, 64
    ja .Levex_jcc.memcpy_evex_jcc_3
    cmp rdx, 32
    ja .Levex_jcc.memcpy_evex_jcc_0
    cmp rdx, 8
    jb .Levex_jcc.memcpy_evex_jcc_1
    cmp rdx, 16
    jb .Levex_jcc.memcpy_evex_jcc_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Levex_jcc.memcpy_evex_jcc_0:
    cmp rdx, 64
    ja .Levex_jcc.memcpy_evex_jcc_3
    vmovdqu64 ymm17, ymmword ptr [rsi]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
    .p2align 4
.Levex_jcc.memcpy_evex_jcc_1:
    cmp rdx, 4
    jb .Levex_jcc.memcpy_evex_jcc_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Levex_jcc.memcpy_evex_jcc_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Levex_jcc.memcpy_evex_jcc_3:
    mov rax, rdi
.Levex_jcc.memcpy_evex_jcc_13:
    .balign 32
    cmp rdx, 128
    ja .Levex_jcc.memcpy_evex_jcc_5
    vmovdqu64 ymm19, ymmword ptr [rsi]
    vmovdqu64 ymm18, ymmword ptr [rsi + 32]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm19
    vmovdqu64 ymmword ptr [rdi + 32], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    ret
.Levex_jcc.memcpy_evex_jcc_4:
    cmp rdx, 2
    jb .Levex_jcc.memcpy_evex_jcc_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Levex_jcc.memcpy_evex_jcc_5:
    cmp rdx, 256
    {disp32} ja .Levex_jcc.memcpy_evex_jcc_7
    vmovdqu64 ymm23, ymmword ptr [rsi]
    vmovdqu64 ymm22, ymmword ptr [rsi + 32]
    vmovdqu64 ymm21, ymmword ptr [rsi + 64]
    vmovdqu64 ymm20, ymmword ptr [rsi + 96]
    vmovdqu64 ymm19, ymmword ptr [rsi + rdx - 128]
    vmovdqu64 ymm18, ymmword ptr [rsi + rdx - 96]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm23
    vmovdqu64 ymmword ptr [rdi + 32], ymm22
    vmovdqu64 ymmword ptr [rdi + 64], ymm21
    vmovdqu64 ymmword ptr [rdi + 96], ymm20
    vmovdqu64 ymmword ptr [rdi + rdx - 128], ymm19
    vmovdqu64 ymmword ptr [rdi + rdx - 96], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    ret
.Levex_jcc.memcpy_evex_jcc_6:
    test rdx, rdx
    je .Levex_jcc.memcpy_evex_jcc_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Levex_jcc.memcpy_evex_jcc_7:
    .balign 32
    cmp rdx, 512
    ja .Levex_jcc.memcpy_evex_jcc_9
    vmovdqu64 ymm31, ymmword ptr [rsi]
    vmovdqu64 ymm30, ymmword ptr [rsi + 32]
    vmovdqu64 ymm29, ymmword ptr [rsi + 64]
    vmovdqu64 ymm28, ymmword ptr [rsi + 96]
    vmovdqu64 ymm27, ymmword ptr [rsi + 128]
    vmovdqu64 ymm26, ymmword ptr [rsi + 160]
    vmovdqu64 ymm25, ymmword ptr [rsi + 192]
    vmovdqu64 ymm24, ymmword ptr [rsi + 224]
    vmovdqu64 ymm23, ymmword ptr [rsi + rdx - 256]
    vmovdqu64 ymm22, ymmword ptr [rsi + rdx - 224]
    vmovdqu64 ymm21, ymmword ptr [rsi + rdx - 192]
    vmovdqu64 ymm20, ymmword ptr [rsi + rdx - 160]
    vmovdqu64 ymm19, ymmword ptr [rsi + rdx - 128]
    vmovdqu64 ymm18, ymmword ptr [rsi + rdx - 96]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm31
    vmovdqu64 ymmword ptr [rdi + 32], ymm30
    vmovdqu64 ymmword ptr [rdi + 64], ymm29
    vmovdqu64 ymmword ptr [rdi + 96], ymm28
    vmovdqu64 ymmword ptr [rdi + 128], ymm27
    vmovdqu64 ymmword ptr [rdi + 160], ymm26
    vmovdqu64 ymmword ptr [rdi + 192], ymm25
    vmovdqu64 ymmword ptr [rdi + 224], ymm24
    vmovdqu64 ymmword ptr [rdi + rdx - 256], ymm23
    vmovdqu64 ymmword ptr [rdi + rdx - 224], ymm22
    vmovdqu64 ymmword ptr [rdi + rdx - 192], ymm21
    vmovdqu64 ymmword ptr [rdi + rdx - 160], ymm20
    vmovdqu64 ymmword ptr [rdi + rdx - 128], ymm19
    vmovdqu64 ymmword ptr [rdi + rdx - 96], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    ret
    .p2align 4
.Levex_jcc.memcpy_evex_jcc_8:
    mov rax, rdi
    ret
.Levex_jcc.memcpy_evex_jcc_9:
    cmp rax, rdi
    jne .Lmempcpy_big_evex_jcc
    .p2align 5
.Levex_jcc.memcpy_evex_jcc_12:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Levex_jcc.memcpy_evex_jcc_10
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Levex_jcc.memcpy_evex_jcc_10:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Levex_jcc.memcpy_evex_jcc_11
    .balign 32
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Levex_jcc.memcpy_evex_jcc_11:
    jmp qword ptr [rip + .Lslot_copy_no_2]
    .p2align 4
.Lmempcpy_evex_jcc:
    lea rax, [rdi + rdx]
    jmp .Levex_jcc.memcpy_evex_jcc_13
.Lmempcpy_big_evex_jcc:
    push rax
    call .Levex_jcc.memcpy_evex_jcc_12
    pop rax
    ret
.size evex_jcc.memcpy_evex_jcc, . - evex_jcc.memcpy_evex_jcc

.subsection 84
.balign 4096, 0xcc
.type evex512.memcpy_evex512, @function
evex512.memcpy_evex512:
    cmp rdx, 64
    ja .Levex512.memcpy_evex512_3
    cmp rdx, 32
    ja .Levex512.memcpy_evex512_0
    cmp rdx, 8
    jb .Levex512.memcpy_evex512_1
    cmp rdx, 16
    jb .Levex512.memcpy_evex512_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Levex512.memcpy_evex512_0:
    cmp rdx, 64
    ja .Levex512.memcpy_evex512_3
    vmovdqu64 ymm17, ymmword ptr [rsi]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex512.memcpy_evex512_1:
    cmp rdx, 4
    jb .Levex512.memcpy_evex512_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Levex512.memcpy_evex512_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Levex512.memcpy_evex512_3:
    mov rax, rdi
.Levex512.memcpy_evex512_13:
    cmp rdx, 128
    ja .Levex512.memcpy_evex512_5
    vmovdqu64 zmm17, zmmword ptr [rsi]
    vmovdqu64 zmm16, zmmword ptr [rsi + rdx - 64]
    vmovdqu64 zmmword ptr [rdi], zmm17
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm16
    ret
.Levex512.memcpy_evex512_4:
    cmp rdx, 2
    jb .Levex512.memcpy_evex512_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Levex512.memcpy_evex512_5:
    cmp rdx, 256
    ja .Levex512.memcpy_evex512_7
    vmovdqu64 zmm19, zmmword ptr [rsi]
    vmovdqu64 zmm18, zmmword ptr [rsi + 64]
    vmovdqu64 zmm17, zmmword ptr [rsi + rdx - 128]
    vmovdqu64 zmm16, zmmword ptr [rsi + rdx - 64]
    vmovdqu64 zmmword ptr [rdi], zmm19
    vmovdqu64 zmmword ptr [rdi + 64], zmm18
    vmovdqu64 zmmword ptr [rdi + rdx - 128], zmm17
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm16
    ret
.Levex512.memcpy_evex512_6:
    test rdx, rdx
    {disp32} je .Levex512.memcpy_evex512_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Levex512.memcpy_evex512_7:
    cmp rdx, 512
    ja .Levex512.memcpy_evex512_9
    vmovdqu64 zmm23, zmmword ptr [rsi]
    vmovdqu64 zmm22, zmmword ptr [rsi + 64]
    vmovdqu64 zmm21, zmmword ptr [rsi + 128]
    vmovdqu64 zmm20, zmmword ptr [rsi + 192]
    vmovdqu64 zmm19, zmmword ptr [rsi + rdx - 256]
    vmovdqu64 zmm18, zmmword ptr [rsi + rdx - 192]
    vmovdqu64 zmm17, zmmword ptr [rsi + rdx - 128]
    vmovdqu64 zmm16, zmmword ptr [rsi + rdx - 64]
    vmovdqu64 zmmword ptr [rdi], zmm23
    vmovdqu64 zmmword ptr [rdi + 64], zmm22
    vmovdqu64 zmmword ptr [rdi + 128], zmm21
    vmovdqu64 zmmword ptr [rdi + 192], zmm20
    vmovdqu64 zmmword ptr [rdi + rdx - 256], zmm19
    vmovdqu64 zmmword ptr [rdi + rdx - 192], zmm18
    vmovdqu64 zmmword ptr [rdi + rdx - 128], zmm17
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm16
    ret
.Levex512.memcpy_evex512_8:
    mov rax, rdi
    ret
.Levex512.memcpy_evex512_9:
    cmp rdx, 1024
    ja 1f
    lea ecx, [rdx + 2]
    test cl, 60
    jne .Lcopy_evex512_513_1024
    test dil, 63
    je .Lcopy_evex512_513_1024
1:
    cmp rax, rdi
    jne .Lmempcpy_big_evex512
.Lcopy_evex512_no_overlap:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lcopy_evex512_bulk
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Lcopy_evex512_bulk:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Lcopy_evex512_stream
    lea rcx, [rip + copy_no_rep_avx2]
    cmp qword ptr [rip + .Lslot_copy_no_1], rcx
    jne .Lcopy_evex512_other
    mov ecx, edi
    sub ecx, esi
    dec ecx
    cmp ecx, 255
    jb copy_ob_loop_evex512
.Lcopy_evex512_rep:
    mov rax, rdi
    test edi, 63
    je .Lcopy_evex512_aligned
    vmovdqu64 zmm16, zmmword ptr [rsi]
    mov rcx, rdi
    or rcx, -64
    sub rdi, rcx
    sub rsi, rcx
    add rcx, rdx
    rep movsb
    vmovdqu64 zmmword ptr [rax], zmm16
    ret
.Lcopy_evex512_aligned:
    mov rcx, rdx
    rep movsb
    ret
.Lcopy_evex512_other:
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Lcopy_evex512_stream:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_2]
    ja 1f
    jmp qword ptr [rip + .Lslot_copy_no_2]
1:
    jmp qword ptr [rip + .Lslot_copy_no_3]
    .p2align 4
.Lmempcpy_evex512:
    lea rax, [rdi + rdx]
    jmp .Levex512.memcpy_evex512_13
.Lmempcpy_big_evex512:
    push rax
    call .Lcopy_evex512_no_overlap
    pop rax
    ret
.size evex512.memcpy_evex512, . - evex512.memcpy_evex512

.pushsection .data.str_mempcpy, "aw", @progbits
.balign 8
.Lslot_mempcpy:
mempcpy_slot:
    .quad mempcpy_large
.popsection
.pushsection .data.rel.ro.str_mempcpy, "aw", @progbits
.balign 8
.Lmempcpy_entries:
mempcpy_entries:
    .quad mempcpy_large, mempcpy_large, .Lmempcpy_avx2, .Lmempcpy_avx2_jcc
    .quad .Lmempcpy_evex, .Lmempcpy_evex_jcc, .Lmempcpy_evex512
mempcpy_entries_end:
.popsection
.irp family, copy_no, copy_of
.pushsection .data.str_\family, "aw", @progbits
.balign 8
.Lslot_\family\()_3:
\family\()_slot_3:
    .quad \family\()_rep_sse2
.Lslot_\family\()_cut_2:
\family\()_cut_2:
    .quad -1
.ifc \family,copy_of
copy_of_slot_4:
    .quad copy_of_loop_sse2
copy_of_cut_3:
    .quad -1
.endif
.popsection
.endr
