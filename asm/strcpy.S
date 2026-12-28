.subsection 5
.balign 64, 0xcc
.globl str_strcpy
.type str_strcpy, @function
str_strcpy:
    jmp qword ptr [rip + .Lslot_strcpy]
.size str_strcpy, . - str_strcpy

.subsection 17
.balign 64, 0xcc
.space 32, 0xcc
.type base.strcpy_sse2, @function
base.strcpy_sse2:
    pxor xmm0, xmm0
    mov rdx, rsi
    and rdx, -16
    pcmpeqb xmm0, xmmword ptr [rdx]
    pmovmskb eax, xmm0
    mov ecx, esi
    and ecx, 15
    shr eax, cl
    test eax, eax
    je .Lbase.strcpy_sse2_0
    tzcnt ecx, eax
    cmp ecx, 7
    jb .Lbase.strcpy_sse2_1
    cmp ecx, 15
    jb .Lbase.strcpy_sse2_2
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rcx - 15]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rcx - 15], xmm0
    mov rax, rdi
    ret
.Lbase.strcpy_sse2_0:
    lea rax, [rdx]
    lea rdx, [rax + 16]
    jmp strcpy_long_sse2
.Lbase.strcpy_sse2_1:
    cmp ecx, 3
    jb .Lbase.strcpy_sse2_3
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 3]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 3], edx
    mov rax, rdi
    ret
.Lbase.strcpy_sse2_2:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 7]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 7], rdx
    mov rax, rdi
    ret
.Lbase.strcpy_sse2_3:
    test ecx, ecx
    je .Lbase.strcpy_sse2_4
    movzx eax, word ptr [rsi]
    movzx edx, byte ptr [rsi + rcx]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rcx], dl
    mov rax, rdi
    ret
.Lbase.strcpy_sse2_4:
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.size base.strcpy_sse2, . - base.strcpy_sse2

.subsection 29
.balign 64, 0xcc
.space 32, 0xcc
.type sse42.strcpy_sse2, @function
sse42.strcpy_sse2:
    pxor xmm0, xmm0
    mov rdx, rsi
    and rdx, -16
    pcmpeqb xmm0, xmmword ptr [rdx]
    pmovmskb eax, xmm0
    mov ecx, esi
    and ecx, 15
    shr eax, cl
    test eax, eax
    je .Lsse42.strcpy_sse2_0
    tzcnt ecx, eax
    cmp ecx, 7
    jb .Lsse42.strcpy_sse2_1
    cmp ecx, 15
    jb .Lsse42.strcpy_sse2_2
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rcx - 15]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rcx - 15], xmm0
    mov rax, rdi
    ret
.Lsse42.strcpy_sse2_0:
    lea rax, [rdx]
    lea rdx, [rax + 16]
    jmp strcpy_long_sse2
.Lsse42.strcpy_sse2_1:
    cmp ecx, 3
    jb .Lsse42.strcpy_sse2_3
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 3]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 3], edx
    mov rax, rdi
    ret
.Lsse42.strcpy_sse2_2:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 7]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 7], rdx
    mov rax, rdi
    ret
.Lsse42.strcpy_sse2_3:
    test ecx, ecx
    je .Lsse42.strcpy_sse2_4
    movzx eax, word ptr [rsi]
    movzx edx, byte ptr [rsi + rcx]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rcx], dl
    mov rax, rdi
    ret
.Lsse42.strcpy_sse2_4:
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.size sse42.strcpy_sse2, . - sse42.strcpy_sse2

.subsection 41
.balign 64, 0xcc
.space 16, 0xcc
.type avx2.strcpy_avx2, @function
avx2.strcpy_avx2:
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2.strcpy_avx2_1
    vpxor xmm2, xmm2, xmm2
    vmovdqu xmm1, xmmword ptr [rsi]
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb ecx, xmm0
    test ecx, ecx
    je .Lavx2.strcpy_avx2_3
    tzcnt eax, ecx
    test ecx, 255
    je .Lavx2.strcpy_avx2_4
    test ecx, 7
    je .Lavx2.strcpy_avx2_5
    test eax, eax
    je .Lavx2.strcpy_avx2_0
    vmovd ecx, xmm1
    mov word ptr [rdi], cx
.Lavx2.strcpy_avx2_0:
    mov byte ptr [rdi + rax], 0
    mov rax, rdi
    ret
.Lavx2.strcpy_avx2_1:
    vpxor xmm0, xmm0, xmm0
    mov rax, rsi
    and rax, -16
    vpcmpeqb xmm0, xmm0, xmmword ptr [rax]
    vpmovmskb ecx, xmm0
    mov eax, esi
    and eax, 15
    shrx eax, ecx, eax
    test eax, eax
    je .Lavx2.strcpy_avx2_6
    tzcnt eax, eax
    lea rcx, [rax + 1]
    cmp eax, 7
    jb .Lavx2.strcpy_avx2_7
    cmp eax, 15
    {disp32} jb .Lavx2.strcpy_avx2_9
.Lavx2.strcpy_avx2_2:
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rcx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rcx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2.strcpy_avx2_3:
    cmp eax, 4064
    ja .Lavx2.strcpy_avx2_10
    vpcmpeqb xmm0, xmm2, xmmword ptr [rsi + 16]
    vpmovmskb eax, xmm0
    test eax, eax
    je .Lavx2.strcpy_avx2_6
    tzcnt eax, eax
    vmovdqu xmm0, xmmword ptr [rsi + rax + 1]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rax + 1], xmm0
    mov rax, rdi
    ret
.Lavx2.strcpy_avx2_4:
    mov rcx, qword ptr [rsi + rax - 7]
    vmovq qword ptr [rdi], xmm1
    mov qword ptr [rdi + rax - 7], rcx
    mov rax, rdi
    ret
.Lavx2.strcpy_avx2_5:
    mov ecx, dword ptr [rsi + rax - 3]
    vmovd dword ptr [rdi], xmm1
    mov dword ptr [rdi + rax - 3], ecx
    mov rax, rdi
    ret
.Lavx2.strcpy_avx2_6:
    jmp avx2.strcpy_wide
.Lavx2.strcpy_avx2_7:
    cmp eax, 3
    jb .Lavx2.strcpy_avx2_11
.Lavx2.strcpy_avx2_8:
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 4], edx
    mov rax, rdi
    ret
.Lavx2.strcpy_avx2_9:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 8], rdx
    mov rax, rdi
    ret
.Lavx2.strcpy_avx2_10:
    mov rax, rsi
    and rax, -32
    lea rcx, [rax + 16]
    vpcmpeqb xmm0, xmm2, xmmword ptr [rcx]
    vpmovmskb eax, xmm0
    test eax, eax
    je .Lavx2.strcpy_avx2_6
    sub rcx, rsi
    tzcnt eax, eax
    lea rax, [rcx + rax]
    lea rcx, [rax + 1]
    cmp rcx, 8
    jb .Lavx2.strcpy_avx2_13
    cmp rcx, 16
    jae .Lavx2.strcpy_avx2_2
    jmp .Lavx2.strcpy_avx2_9
.Lavx2.strcpy_avx2_11:
    test eax, eax
    je .Lavx2.strcpy_avx2_14
.Lavx2.strcpy_avx2_12:
    movzx ecx, word ptr [rsi]
    movzx edx, byte ptr [rsi + rax]
    mov word ptr [rdi], cx
    mov byte ptr [rdi + rax], dl
    mov rax, rdi
    ret
.Lavx2.strcpy_avx2_13:
    cmp rcx, 4
    jae .Lavx2.strcpy_avx2_8
    cmp rcx, 2
    jae .Lavx2.strcpy_avx2_12
    test rcx, rcx
    je .Lavx2.strcpy_avx2_15
.Lavx2.strcpy_avx2_14:
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lavx2.strcpy_avx2_15:
    mov rax, rdi
    ret
.size avx2.strcpy_avx2, . - avx2.strcpy_avx2

.subsection 53
.balign 64, 0xcc
.type avx2_jcc.strcpy_avx2_jcc, @function
avx2_jcc.strcpy_avx2_jcc:
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2_jcc.strcpy_avx2_jcc_1
    vpxor xmm2, xmm2, xmm2
    vmovdqu xmm1, xmmword ptr [rsi]
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb ecx, xmm0
    .balign 32
    test ecx, ecx
    {disp32} je .Lavx2_jcc.strcpy_avx2_jcc_3
    tzcnt eax, ecx
    test ecx, 255
    je .Lavx2_jcc.strcpy_avx2_jcc_4
    .balign 32
    test ecx, 7
    je .Lavx2_jcc.strcpy_avx2_jcc_5
    test eax, eax
    je .Lavx2_jcc.strcpy_avx2_jcc_0
    vmovd ecx, xmm1
    mov word ptr [rdi], cx
.Lavx2_jcc.strcpy_avx2_jcc_0:
    mov byte ptr [rdi + rax], 0
    mov rax, rdi
    ret
.Lavx2_jcc.strcpy_avx2_jcc_1:
    vpxor xmm0, xmm0, xmm0
    mov rax, rsi
    and rax, -16
    vpcmpeqb xmm0, xmm0, xmmword ptr [rax]
    vpmovmskb ecx, xmm0
    mov eax, esi
    and eax, 15
    shrx eax, ecx, eax
    .balign 32
    test eax, eax
    je .Lavx2_jcc.strcpy_avx2_jcc_6
    tzcnt eax, eax
    lea rcx, [rax + 1]
    cmp eax, 7
    jb .Lavx2_jcc.strcpy_avx2_jcc_7
    cmp eax, 15
    {disp32} jb .Lavx2_jcc.strcpy_avx2_jcc_9
.Lavx2_jcc.strcpy_avx2_jcc_2:
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rcx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rcx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2_jcc.strcpy_avx2_jcc_3:
    cmp eax, 4064
    ja .Lavx2_jcc.strcpy_avx2_jcc_10
    vpcmpeqb xmm0, xmm2, xmmword ptr [rsi + 16]
    vpmovmskb eax, xmm0
    test eax, eax
    je .Lavx2_jcc.strcpy_avx2_jcc_6
    tzcnt eax, eax
    vmovdqu xmm0, xmmword ptr [rsi + rax + 1]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rax + 1], xmm0
    mov rax, rdi
    ret
.Lavx2_jcc.strcpy_avx2_jcc_4:
    mov rcx, qword ptr [rsi + rax - 7]
    vmovq qword ptr [rdi], xmm1
    mov qword ptr [rdi + rax - 7], rcx
    mov rax, rdi
    ret
.Lavx2_jcc.strcpy_avx2_jcc_5:
    mov ecx, dword ptr [rsi + rax - 3]
    vmovd dword ptr [rdi], xmm1
    mov dword ptr [rdi + rax - 3], ecx
    mov rax, rdi
    .balign 32
    ret
.Lavx2_jcc.strcpy_avx2_jcc_6:
    jmp avx2_jcc.strcpy_wide_jcc
.Lavx2_jcc.strcpy_avx2_jcc_7:
    cmp eax, 3
    jb .Lavx2_jcc.strcpy_avx2_jcc_11
.Lavx2_jcc.strcpy_avx2_jcc_8:
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 4], edx
    mov rax, rdi
    ret
.Lavx2_jcc.strcpy_avx2_jcc_9:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 8], rdx
    mov rax, rdi
    ret
.Lavx2_jcc.strcpy_avx2_jcc_10:
    mov rax, rsi
    and rax, -32
    lea rcx, [rax + 16]
    vpcmpeqb xmm0, xmm2, xmmword ptr [rcx]
    vpmovmskb eax, xmm0
    test eax, eax
    je .Lavx2_jcc.strcpy_avx2_jcc_6
    sub rcx, rsi
    tzcnt eax, eax
    lea rax, [rcx + rax]
    lea rcx, [rax + 1]
    cmp rcx, 8
    jb .Lavx2_jcc.strcpy_avx2_jcc_13
    .balign 32
    cmp rcx, 16
    jae .Lavx2_jcc.strcpy_avx2_jcc_2
    jmp .Lavx2_jcc.strcpy_avx2_jcc_9
.Lavx2_jcc.strcpy_avx2_jcc_11:
    test eax, eax
    je .Lavx2_jcc.strcpy_avx2_jcc_14
.Lavx2_jcc.strcpy_avx2_jcc_12:
    movzx ecx, word ptr [rsi]
    movzx edx, byte ptr [rsi + rax]
    mov word ptr [rdi], cx
    mov byte ptr [rdi + rax], dl
    mov rax, rdi
    ret
.Lavx2_jcc.strcpy_avx2_jcc_13:
    cmp rcx, 4
    jae .Lavx2_jcc.strcpy_avx2_jcc_8
    cmp rcx, 2
    jae .Lavx2_jcc.strcpy_avx2_jcc_12
    test rcx, rcx
    je .Lavx2_jcc.strcpy_avx2_jcc_15
.Lavx2_jcc.strcpy_avx2_jcc_14:
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lavx2_jcc.strcpy_avx2_jcc_15:
    mov rax, rdi
    ret
.size avx2_jcc.strcpy_avx2_jcc, . - avx2_jcc.strcpy_avx2_jcc

.subsection 65
.balign 64, 0xcc
.type evex.strcpy_evex, @function
evex.strcpy_evex:
    mov eax, esi
    and eax, 4095
    cmp eax, 4064
    ja .Levex.strcpy_evex_1
    vmovdqu64 ymm16, ymmword ptr [rsi]
    vptestnmb k0, ymm16, ymm16
    kmovd ecx, k0
    test ecx, ecx
    {disp32} je .Levex.strcpy_evex_3
    tzcnt eax, ecx
    test ecx, 0xffff
    je .Levex.strcpy_evex_4
    test ecx, 255
    je .Levex.strcpy_evex_5
    test ecx, 7
    je .Levex.strcpy_evex_2
    test eax, eax
    je .Levex.strcpy_evex_0
    vmovd ecx, xmm16
    mov word ptr [rdi], cx
.Levex.strcpy_evex_0:
    mov byte ptr [rdi + rax], 0
    mov rax, rdi
    ret
.Levex.strcpy_evex_1:
    cmp eax, 4080
    ja .Levex.strcpy_evex_6
    vmovdqu64 xmm16, xmmword ptr [rsi]
    vptestnmb k0, xmm16, xmm16
    kmovw ecx, k0
    test ecx, ecx
    je .Levex.strcpy_evex_6
    tzcnt eax, ecx
    test ecx, 255
    je .Levex.strcpy_evex_5
    test ecx, 7
    jne .Levex.strcpy_evex_7
.Levex.strcpy_evex_2:
    mov ecx, dword ptr [rsi + rax - 3]
    vmovd dword ptr [rdi], xmm16
    mov dword ptr [rdi + rax - 3], ecx
    mov rax, rdi
    ret
.Levex.strcpy_evex_3:
    vmovdqu64 ymmword ptr [rdi], ymm16
    mov rdx, rsi
    and rdx, -32
    lea rcx, [rdx + 32]
    vmovdqa64 ymm16, ymmword ptr [rcx]
    vptestnmb k0, ymm16, ymm16
    kmovd eax, k0
    sub rcx, rsi
    test eax, eax
    {disp32} jne .Levex.strcpy_evex_8
    vmovdqu64 ymmword ptr [rdi + rcx], ymm16
    lea rcx, [rdx + 64]
    vmovdqa64 ymm16, ymmword ptr [rcx]
    vptestnmb k0, ymm16, ymm16
    kmovd eax, k0
    sub rcx, rsi
    test eax, eax
    jne .Levex.strcpy_evex_8
    vmovdqu64 ymmword ptr [rdi + rcx], ymm16
    lea rcx, [rdx + 96]
    vmovdqa64 ymm16, ymmword ptr [rcx]
    vptestnmb k0, ymm16, ymm16
    kmovd eax, k0
    sub rcx, rsi
    test eax, eax
    jne .Levex.strcpy_evex_8
    vmovdqu64 ymmword ptr [rdi + rcx], ymm16
    sub rdx, -128
    jmp strcpy_long_evex
.Levex.strcpy_evex_4:
    vmovdqu xmm0, xmmword ptr [rsi + rax - 15]
    vmovdqu64 xmmword ptr [rdi], xmm16
    vmovdqu xmmword ptr [rdi + rax - 15], xmm0
    mov rax, rdi
    ret
.Levex.strcpy_evex_5:
    mov rcx, qword ptr [rsi + rax - 7]
    vmovq qword ptr [rdi], xmm16
    mov qword ptr [rdi + rax - 7], rcx
    mov rax, rdi
    ret
.Levex.strcpy_evex_6:
    jmp evex.simd_strcpy_long_tail
.Levex.strcpy_evex_7:
    test eax, eax
    je .Levex.strcpy_evex_0
    jmp .Levex.strcpy_evex_9
.Levex.strcpy_evex_8:
    tzcnt eax, eax
    lea rdx, [rsi + rcx]
    vmovdqu64 ymm16, ymmword ptr [rdx + rax - 31]
    lea rcx, [rdi + rcx]
    vmovdqu64 ymmword ptr [rcx + rax - 31], ymm16
    mov rax, rdi
    ret
.Levex.strcpy_evex_9:
    vmovd ecx, xmm16
    mov word ptr [rdi], cx
    jmp .Levex.strcpy_evex_0
.size evex.strcpy_evex, . - evex.strcpy_evex

.subsection 77
.balign 64, 0xcc
.type evex_jcc.strcpy_evex_jcc, @function
evex_jcc.strcpy_evex_jcc:
    mov eax, esi
    and eax, 4095
    cmp eax, 4064
    ja .Levex_jcc.strcpy_evex_jcc_1
    vmovdqu64 ymm16, ymmword ptr [rsi]
    vptestnmb k0, ymm16, ymm16
    kmovd ecx, k0
    .balign 32
    test ecx, ecx
    {disp32} je .Levex_jcc.strcpy_evex_jcc_3
    tzcnt eax, ecx
    test ecx, 0xffff
    je .Levex_jcc.strcpy_evex_jcc_4
    .balign 32
    test ecx, 255
    je .Levex_jcc.strcpy_evex_jcc_5
    test ecx, 7
    je .Levex_jcc.strcpy_evex_jcc_2
    test eax, eax
    je .Levex_jcc.strcpy_evex_jcc_0
    vmovd ecx, xmm16
    mov word ptr [rdi], cx
.Levex_jcc.strcpy_evex_jcc_0:
    mov byte ptr [rdi + rax], 0
    mov rax, rdi
    ret
.Levex_jcc.strcpy_evex_jcc_1:
    cmp eax, 4080
    ja .Levex_jcc.strcpy_evex_jcc_6
    vmovdqu64 xmm16, xmmword ptr [rsi]
    vptestnmb k0, xmm16, xmm16
    kmovw ecx, k0
    test ecx, ecx
    je .Levex_jcc.strcpy_evex_jcc_6
    tzcnt eax, ecx
    test ecx, 255
    je .Levex_jcc.strcpy_evex_jcc_5
    .balign 32
    test ecx, 7
    jne .Levex_jcc.strcpy_evex_jcc_7
.Levex_jcc.strcpy_evex_jcc_2:
    mov ecx, dword ptr [rsi + rax - 3]
    vmovd dword ptr [rdi], xmm16
    mov dword ptr [rdi + rax - 3], ecx
    mov rax, rdi
    ret
.Levex_jcc.strcpy_evex_jcc_3:
    vmovdqu64 ymmword ptr [rdi], ymm16
    mov rdx, rsi
    and rdx, -32
    lea rcx, [rdx + 32]
    vmovdqa64 ymm16, ymmword ptr [rcx]
    vptestnmb k0, ymm16, ymm16
    kmovd eax, k0
    sub rcx, rsi
    test eax, eax
    {disp32} jne .Levex_jcc.strcpy_evex_jcc_8
    vmovdqu64 ymmword ptr [rdi + rcx], ymm16
    lea rcx, [rdx + 64]
    vmovdqa64 ymm16, ymmword ptr [rcx]
    vptestnmb k0, ymm16, ymm16
    kmovd eax, k0
    sub rcx, rsi
    test eax, eax
    jne .Levex_jcc.strcpy_evex_jcc_8
    vmovdqu64 ymmword ptr [rdi + rcx], ymm16
    lea rcx, [rdx + 96]
    vmovdqa64 ymm16, ymmword ptr [rcx]
    vptestnmb k0, ymm16, ymm16
    kmovd eax, k0
    sub rcx, rsi
    test eax, eax
    jne .Levex_jcc.strcpy_evex_jcc_8
    vmovdqu64 ymmword ptr [rdi + rcx], ymm16
    sub rdx, -128
    jmp jcc.strcpy_long_evex
.Levex_jcc.strcpy_evex_jcc_4:
    vmovdqu xmm0, xmmword ptr [rsi + rax - 15]
    vmovdqu64 xmmword ptr [rdi], xmm16
    vmovdqu xmmword ptr [rdi + rax - 15], xmm0
    mov rax, rdi
    ret
.Levex_jcc.strcpy_evex_jcc_5:
    mov rcx, qword ptr [rsi + rax - 7]
    vmovq qword ptr [rdi], xmm16
    mov qword ptr [rdi + rax - 7], rcx
    mov rax, rdi
    ret
.Levex_jcc.strcpy_evex_jcc_6:
    jmp evex_jcc.simd_strcpy_long_tail_jcc
.Levex_jcc.strcpy_evex_jcc_7:
    test eax, eax
    je .Levex_jcc.strcpy_evex_jcc_0
    jmp .Levex_jcc.strcpy_evex_jcc_9
.Levex_jcc.strcpy_evex_jcc_8:
    tzcnt eax, eax
    lea rdx, [rsi + rcx]
    vmovdqu64 ymm16, ymmword ptr [rdx + rax - 31]
    lea rcx, [rdi + rcx]
    vmovdqu64 ymmword ptr [rcx + rax - 31], ymm16
    mov rax, rdi
    ret
.Levex_jcc.strcpy_evex_jcc_9:
    vmovd ecx, xmm16
    mov word ptr [rdi], cx
    jmp .Levex_jcc.strcpy_evex_jcc_0
.size evex_jcc.strcpy_evex_jcc, . - evex_jcc.strcpy_evex_jcc

/* RCX marks NUL bytes in ZMM16. RDX includes the first NUL and
   all preceding bytes. Keep only the interior in the masked store. */
.macro store_short_string dst
    vmovd r9d, xmm16
    shr rdx, 1
    and rdx, -2
    tzcnt rcx, rcx
    kmovq k1, rdx
    vmovdqu8 zmmword ptr [\dst]{k1}, zmm16
    mov byte ptr [\dst], r9b
    mov byte ptr [\dst + rcx], 0
.endm

.subsection 89
.balign 64, 0xcc
.space 16, 0xcc
.type evex512.strcpy_evex512, @function
evex512.strcpy_evex512:
    mov eax, esi
    and eax, 4095
    cmp eax, 4032
    ja .Levex512.strcpy_evex512_0
    vmovdqu64 zmm16, zmmword ptr [rsi]
    vptestnmb k0, zmm16, zmm16
    kmovq rcx, k0
    blsmsk rdx, rcx
    jc .Levex512.strcpy_evex512_1
    mov eax, edi
    and eax, 4095
    cmp eax, 4032
    ja .Levex512.strcpy_evex512_2
    store_short_string rdi
    mov rax, rdi
    ret
.Levex512.strcpy_evex512_0:
    jmp evex512.simd_strcpy_long_tail
.Levex512.strcpy_evex512_1:
    vmovdqu64 zmmword ptr [rdi], zmm16
    mov rdx, rsi
    and rdx, -64
    lea rcx, [rdx + 64]
    vmovdqa64 zmm16, zmmword ptr [rcx]
    vptestnmb k0, zmm16, zmm16
    kmovq rax, k0
    sub rcx, rsi
    test rax, rax
    {disp32} jne .Levex512.strcpy_evex512_3
    vmovdqu64 zmmword ptr [rdi + rcx], zmm16
    lea rcx, [rdx + 128]
    vmovdqa64 zmm16, zmmword ptr [rcx]
    vptestnmb k0, zmm16, zmm16
    kmovq rax, k0
    sub rcx, rsi
    test rax, rax
    jne .Levex512.strcpy_evex512_3
    vmovdqu64 zmmword ptr [rdi + rcx], zmm16
    lea rcx, [rdx + 192]
    vmovdqa64 zmm16, zmmword ptr [rcx]
    vptestnmb k0, zmm16, zmm16
    kmovq rax, k0
    sub rcx, rsi
    test rax, rax
    jne .Levex512.strcpy_evex512_3
    vmovdqu64 zmmword ptr [rdi + rcx], zmm16
    add rdx, 256
    jmp strcpy_long_evex512
.Levex512.strcpy_evex512_2:
    tzcnt rax, rcx
    lea rcx, [rax + 1]
    mov eax, 64
    sub rax, rcx
    shlx rax, rdx, rax
    kmovq k1, rax
    vmovdqu8 zmm16{k1}{z}, zmmword ptr [rsi + rcx - 64]
    vmovdqu8 zmmword ptr [rdi + rcx - 64]{k1}, zmm16
    mov rax, rdi
    ret
.Levex512.strcpy_evex512_3:
    tzcnt rax, rax
    lea rdx, [rsi + rcx]
    vmovdqu64 zmm16, zmmword ptr [rdx + rax - 63]
    lea rcx, [rdi + rcx]
    vmovdqu64 zmmword ptr [rcx + rax - 63], zmm16
    mov rax, rdi
    ret
.size evex512.strcpy_evex512, . - evex512.strcpy_evex512

.subsection 106
.balign 64, 0xcc
.space 32, 0xcc
.type strcpy_long_sse2, @function
strcpy_long_sse2:
    pxor xmm3, xmm3
    mov rax, rsi
    and rax, -16
    lea rdx, [rax + 16]
    movdqa xmm2, xmmword ptr [rdx]
    movdqa xmm0, xmm2
    pcmpeqb xmm0, xmm3
    pmovmskb eax, xmm0
    test eax, eax
    je .Lstrcpy_long_sse2_1
    sub rdx, rsi
    tzcnt eax, eax
    lea rcx, [rdx + rax]
    cmp rcx, 7
    jb .Lstrcpy_long_sse2_3
    cmp rcx, 15
    jb .Lstrcpy_long_sse2_4
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rcx - 15]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rcx - 15], xmm0
.Lstrcpy_long_sse2_0:
    mov rax, rdi
    ret
.Lstrcpy_long_sse2_1:
    movdqu xmm0, xmmword ptr [rsi]
    movdqu xmmword ptr [rdi], xmm0
    mov rax, rdx
    sub rax, rsi
.Lstrcpy_long_sse2_2:
    add rdx, 16
    movdqa xmm1, xmmword ptr [rdx]
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmm3
    pmovmskb ecx, xmm0
    movdqu xmmword ptr [rdi + rax], xmm2
    add rax, 16
    movdqa xmm2, xmm1
    test ecx, ecx
    je .Lstrcpy_long_sse2_2
    tzcnt ecx, ecx
    lea rax, [rdx + rcx]
    sub rax, rsi
    movdqu xmm0, xmmword ptr [rdx + rcx - 15]
    movdqu xmmword ptr [rdi + rax - 15], xmm0
    mov rax, rdi
    ret
.Lstrcpy_long_sse2_3:
    cmp rcx, 3
    jb .Lstrcpy_long_sse2_5
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 3]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 3], edx
    jmp .Lstrcpy_long_sse2_0
.Lstrcpy_long_sse2_4:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 7]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 7], rdx
    jmp .Lstrcpy_long_sse2_0
.Lstrcpy_long_sse2_5:
    movzx eax, word ptr [rsi]
    movzx edx, byte ptr [rsi + rcx]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rcx], dl
    {disp32} jmp .Lstrcpy_long_sse2_0
.size strcpy_long_sse2, . - strcpy_long_sse2

.subsection 131
.balign 64, 0xcc
.space 32, 0xcc
.type strcpy_long_avx2, @function
strcpy_long_avx2:
    test edx, 31
    je .Lstrcpy_long_avx2_1
    vpxor xmm0, xmm0, xmm0
    vpcmpeqb xmm0, xmm0, xmmword ptr [rdx]
    vpmovmskb eax, xmm0
    test eax, eax
    je .Lstrcpy_long_avx2_2
    sub rdx, rsi
    tzcnt eax, eax
    lea rax, [rdx + rax]
    lea rcx, [rax + 1]
    cmp rcx, 8
    jb .Lstrcpy_long_avx2_3
    cmp rcx, 16
    {disp32} jb .Lstrcpy_long_avx2_5
.Lstrcpy_long_avx2_0:
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rcx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rcx - 16], xmm0
    mov rax, rdi
    vzeroupper
    ret
.Lstrcpy_long_avx2_1:
    vpxor xmm10, xmm10, xmm10
    vmovdqa ymm1, ymmword ptr [rdx]
    {vex3} vpcmpeqb ymm0, ymm1, ymm10
    vpmovmskb eax, ymm0
    mov rcx, rdx
    sub rcx, rsi
    test eax, eax
    je .Lstrcpy_long_avx2_6
    tzcnt eax, eax
    lea rax, [rcx + rax]
    lea rcx, [rax + 1]
    cmp rcx, 32
    ja .Lstrcpy_long_avx2_10
    cmp rcx, 8
    jb .Lstrcpy_long_avx2_12
    cmp rcx, 16
    jae .Lstrcpy_long_avx2_0
    jmp .Lstrcpy_long_avx2_5
.Lstrcpy_long_avx2_2:
    add rdx, 16
    jmp .Lstrcpy_long_avx2_1
.Lstrcpy_long_avx2_3:
    cmp rcx, 4
    jb .Lstrcpy_long_avx2_14
.Lstrcpy_long_avx2_4:
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 4], edx
    mov rax, rdi
    vzeroupper
    ret
.Lstrcpy_long_avx2_5:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 8], rdx
    mov rax, rdi
    vzeroupper
    ret
.Lstrcpy_long_avx2_6:
    xor eax, eax
    test rcx, rcx
    je .Lstrcpy_long_avx2_8
    .balign 32
.Lstrcpy_long_avx2_7:
    vmovdqu ymm0, ymmword ptr [rsi + rax]
    vmovdqu ymmword ptr [rdi + rax], ymm0
    add rax, 32
    cmp rax, rcx
    jb .Lstrcpy_long_avx2_7
    .balign 32
.Lstrcpy_long_avx2_8:
    vmovdqu ymmword ptr [rdi + rcx], ymm1
    lea rax, [rdx + 32]
    add rcx, 32
    test eax, 127
    je .Lstrcpy_long_avx2_16
    vmovdqa ymm1, ymmword ptr [rax]
    {vex3} vpcmpeqb ymm0, ymm1, ymm10
    vpmovmskb r8d, ymm0
    mov rdx, rax
    test r8d, r8d
    je .Lstrcpy_long_avx2_8
.Lstrcpy_long_avx2_9:
    tzcnt edx, r8d
    lea rcx, [rax + rdx]
    sub rcx, rsi
    vmovdqu ymm0, ymmword ptr [rax + rdx - 31]
    vmovdqu ymmword ptr [rdi + rcx - 31], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lstrcpy_long_avx2_10:
    mov eax, 32
    .balign 32
.Lstrcpy_long_avx2_11:
    vmovdqu ymm0, ymmword ptr [rsi + rax - 32]
    vmovdqu ymmword ptr [rdi + rax - 32], ymm0
    add rax, 32
    cmp rax, rcx
    jb .Lstrcpy_long_avx2_11
    vmovdqu ymm0, ymmword ptr [rsi + rcx - 32]
    vmovdqu ymmword ptr [rdi + rcx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lstrcpy_long_avx2_12:
    cmp rcx, 4
    jae .Lstrcpy_long_avx2_4
    cmp rcx, 2
    jb .Lstrcpy_long_avx2_18
.Lstrcpy_long_avx2_13:
    movzx ecx, word ptr [rsi]
    movzx edx, byte ptr [rsi + rax]
    mov word ptr [rdi], cx
    mov byte ptr [rdi + rax], dl
    mov rax, rdi
    vzeroupper
    ret
.Lstrcpy_long_avx2_14:
    cmp rcx, 2
    jae .Lstrcpy_long_avx2_13
    test rcx, rcx
    je .Lstrcpy_long_avx2_19
.Lstrcpy_long_avx2_15:
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    vzeroupper
    ret
.Lstrcpy_long_avx2_16:
    vmovdqa ymm2, ymmword ptr [rdx + 128]
    vmovdqa ymm3, ymmword ptr [rdx + 96]
    vmovdqa ymm4, ymmword ptr [rdx + 64]
    vmovdqa ymm5, ymmword ptr [rax]
    vpminub ymm1, ymm5, ymm4
    vpminub ymm0, ymm3, ymm2
    vpminub ymm0, ymm1, ymm0
    {vex3} vpcmpeqb ymm0, ymm0, ymm10
    vpmovmskb r8d, ymm0
    test r8d, r8d
    {disp32} je .Lstrcpy_long_avx2_21
.Lstrcpy_long_avx2_17:
    {vex3} vpcmpeqb ymm0, ymm5, ymm10
    vpmovmskb edx, ymm0
    test edx, edx
    je .Lstrcpy_long_avx2_22
    mov r8d, edx
    jmp .Lstrcpy_long_avx2_9
.Lstrcpy_long_avx2_18:
    test rcx, rcx
    jne .Lstrcpy_long_avx2_15
    mov rax, rdi
    vzeroupper
    ret
.Lstrcpy_long_avx2_19:
    mov rax, rdi
    ret
.Lstrcpy_long_avx2_20:
    vmovdqa ymm5, ymmword ptr [rax + 256]
    vmovdqa ymm4, ymmword ptr [rax + 288]
    vmovdqa ymm3, ymmword ptr [rax + 320]
    vmovdqa ymm2, ymmword ptr [rax + 352]
    vpminub ymm1, ymm5, ymm4
    vpminub ymm0, ymm3, ymm2
    vpminub ymm0, ymm1, ymm0
    {vex3} vpcmpeqb ymm0, ymm0, ymm10
    vpmovmskb r8d, ymm0
    vmovdqu ymmword ptr [rdi + rdx], ymm9
    vmovdqu ymmword ptr [rdi + rdx + 32], ymm8
    vmovdqu ymmword ptr [rdi + rdx + 64], ymm7
    vmovdqu ymmword ptr [rdi + rdx + 96], ymm6
    add rcx, 256
    test r8d, r8d
    jne .Lstrcpy_long_avx2_23
    add rax, 256
.Lstrcpy_long_avx2_21:
    vmovdqa ymm9, ymmword ptr [rax + 128]
    vmovdqa ymm8, ymmword ptr [rax + 160]
    vmovdqa ymm7, ymmword ptr [rax + 192]
    vmovdqa ymm6, ymmword ptr [rax + 224]
    vpminub ymm1, ymm9, ymm8
    vpminub ymm0, ymm7, ymm6
    vpminub ymm0, ymm1, ymm0
    {vex3} vpcmpeqb ymm0, ymm0, ymm10
    vpmovmskb r8d, ymm0
    vmovdqu ymmword ptr [rdi + rcx], ymm5
    vmovdqu ymmword ptr [rdi + rcx + 32], ymm4
    vmovdqu ymmword ptr [rdi + rcx + 64], ymm3
    vmovdqu ymmword ptr [rdi + rcx + 96], ymm2
    lea rdx, [rcx + 128]
    test r8d, r8d
    je .Lstrcpy_long_avx2_20
    sub rax, -128
    vmovdqa ymm3, ymm7
    vmovdqa ymm4, ymm8
    vmovdqa ymm5, ymm9
    mov rcx, rdx
    jmp .Lstrcpy_long_avx2_17
.Lstrcpy_long_avx2_22:
    vmovdqu ymmword ptr [rdi + rcx], ymm5
    {vex3} vpcmpeqb ymm0, ymm4, ymm10
    vpmovmskb edx, ymm0
    test edx, edx
    je .Lstrcpy_long_avx2_24
    add rax, 32
    mov r8d, edx
    jmp .Lstrcpy_long_avx2_9
.Lstrcpy_long_avx2_23:
    add rax, 256
    jmp .Lstrcpy_long_avx2_17
.Lstrcpy_long_avx2_24:
    vmovdqu ymmword ptr [rdi + rcx + 32], ymm4
    {vex3} vpcmpeqb ymm0, ymm3, ymm10
    vpmovmskb edx, ymm0
    test edx, edx
    je .Lstrcpy_long_avx2_25
    add rax, 64
    mov r8d, edx
    jmp .Lstrcpy_long_avx2_9
.Lstrcpy_long_avx2_25:
    vmovdqu ymmword ptr [rdi + rcx + 64], ymm3
    add rax, 96
    jmp .Lstrcpy_long_avx2_9
.size strcpy_long_avx2, . - strcpy_long_avx2

.subsection 144
.balign 64, 0xcc
.space 32, 0xcc
.type strcpy_long_evex, @function
strcpy_long_evex:
    test edx, 31
    je .Lstrcpy_long_evex_1
    vpxor xmm0, xmm0, xmm0
    vpcmpeqb xmm0, xmm0, xmmword ptr [rdx]
    vpmovmskb eax, xmm0
    test eax, eax
    je .Lstrcpy_long_evex_2
    sub rdx, rsi
    tzcnt eax, eax
    lea rax, [rdx + rax]
    lea rcx, [rax + 1]
    cmp rcx, 8
    jb .Lstrcpy_long_evex_3
    cmp rcx, 16
    jb .Lstrcpy_long_evex_5
.Lstrcpy_long_evex_0:
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rcx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rcx - 16], xmm0
    mov rax, rdi
    ret
.Lstrcpy_long_evex_1:
    vmovdqa64 ymm16, ymmword ptr [rdx]
    vptestnmb k0, ymm16, ymm16
    kmovd eax, k0
    mov rcx, rdx
    sub rcx, rsi
    test eax, eax
    je .Lstrcpy_long_evex_6
    tzcnt eax, eax
    lea rax, [rcx + rax]
    lea rcx, [rax + 1]
    cmp rcx, 32
    ja .Lstrcpy_long_evex_10
    cmp rcx, 8
    jb .Lstrcpy_long_evex_12
    cmp rcx, 16
    jae .Lstrcpy_long_evex_0
    jmp .Lstrcpy_long_evex_5
.Lstrcpy_long_evex_2:
    add rdx, 16
    jmp .Lstrcpy_long_evex_1
.Lstrcpy_long_evex_3:
    cmp rcx, 4
    jb .Lstrcpy_long_evex_14
.Lstrcpy_long_evex_4:
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 4], edx
    mov rax, rdi
    ret
.Lstrcpy_long_evex_5:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 8], rdx
    mov rax, rdi
    ret
.Lstrcpy_long_evex_6:
    xor eax, eax
    test rcx, rcx
    je .Lstrcpy_long_evex_8
    .balign 16
.Lstrcpy_long_evex_7:
    vmovdqu64 ymm17, ymmword ptr [rsi + rax]
    vmovdqu64 ymmword ptr [rdi + rax], ymm17
    add rax, 32
    cmp rax, rcx
    jb .Lstrcpy_long_evex_7
    .balign 16
.Lstrcpy_long_evex_8:
    vmovdqu64 ymmword ptr [rdi + rcx], ymm16
    add rdx, 32
    add rcx, 32
    test edx, 127
    je .Lstrcpy_long_evex_17
    vmovdqa64 ymm16, ymmword ptr [rdx]
    vptestnmb k0, ymm16, ymm16
    kortestd k0, k0
    je .Lstrcpy_long_evex_8
    kmovd eax, k0
.Lstrcpy_long_evex_9:
    tzcnt ecx, eax
    lea rax, [rdx + rcx]
    sub rax, rsi
    vmovdqu64 ymm16, ymmword ptr [rdx + rcx - 31]
    vmovdqu64 ymmword ptr [rdi + rax - 31], ymm16
    mov rax, rdi
    ret
.Lstrcpy_long_evex_10:
    mov eax, 32
    .balign 16
.Lstrcpy_long_evex_11:
    vmovdqu64 ymm16, ymmword ptr [rsi + rax - 32]
    vmovdqu64 ymmword ptr [rdi + rax - 32], ymm16
    add rax, 32
    cmp rax, rcx
    jb .Lstrcpy_long_evex_11
    vmovdqu64 ymm16, ymmword ptr [rsi + rcx - 32]
    vmovdqu64 ymmword ptr [rdi + rcx - 32], ymm16
    mov rax, rdi
    ret
.Lstrcpy_long_evex_12:
    cmp rcx, 4
    jae .Lstrcpy_long_evex_4
    cmp rcx, 2
    jb .Lstrcpy_long_evex_18
.Lstrcpy_long_evex_13:
    movzx ecx, word ptr [rsi]
    movzx edx, byte ptr [rsi + rax]
    mov word ptr [rdi], cx
    mov byte ptr [rdi + rax], dl
    mov rax, rdi
    ret
.Lstrcpy_long_evex_14:
    cmp rcx, 2
    jae .Lstrcpy_long_evex_13
    test rcx, rcx
    je .Lstrcpy_long_evex_19
.Lstrcpy_long_evex_15:
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
    .balign 32
.Lstrcpy_long_evex_16:
    vmovdqu64 ymmword ptr [rdi + rcx], ymm21
    vmovdqu64 ymmword ptr [rdi + rcx + 32], ymm20
    vmovdqu64 ymmword ptr [rdi + rcx + 64], ymm19
    vmovdqu64 ymmword ptr [rdi + rcx + 96], ymm18
    sub rcx, -128
    sub rdx, -128
.Lstrcpy_long_evex_17:
    vmovdqa64 ymm21, ymmword ptr [rdx]
    vmovdqa64 ymm20, ymmword ptr [rdx + 32]
    vmovdqa64 ymm19, ymmword ptr [rdx + 64]
    vmovdqa64 ymm18, ymmword ptr [rdx + 96]
    vpminub ymm17, ymm21, ymm20
    vpminub ymm16, ymm19, ymm18
    vpminub ymm16, ymm17, ymm16
    vptestnmb k0, ymm16, ymm16
    kortestd k0, k0
    je .Lstrcpy_long_evex_16
    vptestnmb k0, ymm21, ymm21
    kmovd eax, k0
    test eax, eax
    jne .Lstrcpy_long_evex_9
    vmovdqu64 ymmword ptr [rdi + rcx], ymm21
    vptestnmb k0, ymm20, ymm20
    kmovd eax, k0
    test eax, eax
    je .Lstrcpy_long_evex_20
    add rdx, 32
    jmp .Lstrcpy_long_evex_9
.Lstrcpy_long_evex_18:
    test rcx, rcx
    jne .Lstrcpy_long_evex_15
    mov rax, rdi
    ret
.Lstrcpy_long_evex_19:
    mov rax, rdi
    ret
.Lstrcpy_long_evex_20:
    vmovdqu64 ymmword ptr [rdi + rcx + 32], ymm20
    vptestnmb k0, ymm19, ymm19
    kmovd eax, k0
    test eax, eax
    je .Lstrcpy_long_evex_21
    add rdx, 64
    jmp .Lstrcpy_long_evex_9
.Lstrcpy_long_evex_21:
    vmovdqu64 ymmword ptr [rdi + rcx + 64], ymm19
    vptestnmb k0, ymm18, ymm18
    kmovd eax, k0
    add rdx, 96
    jmp .Lstrcpy_long_evex_9
.size strcpy_long_evex, . - strcpy_long_evex

.subsection 154
.balign 64, 0xcc
.type strcpy_long_evex512, @function
strcpy_long_evex512:
    mov rax, rdx
    and rax, -64
    vmovdqa64 zmm17, zmmword ptr [rax]
    vptestnmb k0, zmm17, zmm17
    kmovq rcx, k0
    shrx rcx, rcx, rdx
    test rcx, rcx
    je .Lstrcpy_long_evex512_1
    sub rdx, rsi
    tzcnt rax, rcx
    lea rax, [rdx + rax]
    lea rdx, [rax + 1]
    cmp rdx, 128
    {disp32} ja .Lstrcpy_long_evex512_2
    cmp rdx, 64
    ja .Lstrcpy_long_evex512_3
    mov eax, edi
    and eax, 4095
    cmp eax, 4032
    ja .Lstrcpy_long_evex512_4
.Lstrcpy_long_evex512_0:
    mov rax, -1
    bzhi rax, rax, rdx
    kmovq k1, rax
    vmovdqu8 zmm16{k1}{z}, zmmword ptr [rsi]
    vmovdqu8 zmmword ptr [rdi]{k1}, zmm16
    mov rax, rdi
    ret
.Lstrcpy_long_evex512_1:
    cmp rax, rsi
    jae .Lstrcpy_long_evex512_5
    add rax, 64
    vmovdqa64 zmm17, zmmword ptr [rax]
    vptestnmb k0, zmm17, zmm17
    kmovq rcx, k0
    test rcx, rcx
    je .Lstrcpy_long_evex512_10
    sub rax, rsi
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    lea rdx, [rax + 1]
    cmp rdx, 64
    ja .Lstrcpy_long_evex512_3
    mov eax, edi
    and eax, 4095
    cmp eax, 4032
    jbe .Lstrcpy_long_evex512_0
    jmp .Lstrcpy_long_evex512_4
.Lstrcpy_long_evex512_2:
    vmovdqu64 zmm16, zmmword ptr [rsi]
    vmovdqu64 zmmword ptr [rdi], zmm16
    vmovdqu64 zmm16, zmmword ptr [rsi + 64]
    vmovdqu64 zmmword ptr [rdi + 64], zmm16
    vmovdqu64 zmm16, zmmword ptr [rsi + rdx - 64]
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm16
    mov rax, rdi
    ret
.Lstrcpy_long_evex512_3:
    vmovdqu64 zmm17, zmmword ptr [rsi]
    vmovdqu64 zmm16, zmmword ptr [rsi + rdx - 64]
    vmovdqu64 zmmword ptr [rdi], zmm17
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm16
    mov rax, rdi
    ret
.Lstrcpy_long_evex512_4:
    mov ecx, 64
    sub rcx, rdx
    mov rax, -1
    bzhi rax, rax, rcx
    not rax
    kmovq k1, rax
    vmovdqu8 zmm16{k1}{z}, zmmword ptr [rsi + rdx - 64]
    vmovdqu8 zmmword ptr [rdi + rdx - 64]{k1}, zmm16
    mov rax, rdi
    ret
.Lstrcpy_long_evex512_5:
    mov rdx, rax
    sub rdx, rsi
    mov ecx, 0
    je .Lstrcpy_long_evex512_7
    .balign 32
.Lstrcpy_long_evex512_6:
    vmovdqu64 zmm16, zmmword ptr [rsi + rcx]
    vmovdqu64 zmmword ptr [rdi + rcx], zmm16
    add rcx, 64
    cmp rcx, rdx
    jb .Lstrcpy_long_evex512_6
.Lstrcpy_long_evex512_7:
    mov rcx, rax
    sub rcx, rsi
    vmovdqu64 zmmword ptr [rdi + rcx], zmm17
    lea rdx, [rax + 64]
    mov rcx, rdx
    mov rax, rdx
    test edx, 255
    je .Lstrcpy_long_evex512_9
    .balign 32
.Lstrcpy_long_evex512_8:
    vmovdqa64 zmm16, zmmword ptr [rdx]
    vptestnmb k0, zmm16, zmm16
    kortestq k0, k0
    jne .Lstrcpy_long_evex512_11
    sub rax, rsi
    vmovdqu64 zmmword ptr [rdi + rax], zmm16
    add rdx, 64
    mov rcx, rdx
    mov rax, rdx
    test edx, 255
    jne .Lstrcpy_long_evex512_8
    .balign 32
.Lstrcpy_long_evex512_9:
    vmovdqa64 zmm21, zmmword ptr [rdx]
    vmovdqa64 zmm20, zmmword ptr [rdx + 64]
    vmovdqa64 zmm19, zmmword ptr [rdx + 128]
    vmovdqa64 zmm18, zmmword ptr [rdx + 192]
    vpminub zmm17, zmm21, zmm20
    vpminub zmm16, zmm19, zmm18
    vpminub zmm16, zmm17, zmm16
    vptestnmb k0, zmm16, zmm16
    mov rcx, rdx
    sub rcx, rsi
    kortestq k0, k0
    jne .Lstrcpy_long_evex512_13
    vmovdqu64 zmmword ptr [rdi + rcx], zmm21
    vmovdqu64 zmmword ptr [rdi + rcx + 64], zmm20
    vmovdqu64 zmmword ptr [rdi + rcx + 128], zmm19
    vmovdqu64 zmmword ptr [rdi + rcx + 192], zmm18
    add rdx, 256
    jmp .Lstrcpy_long_evex512_9
.Lstrcpy_long_evex512_10:
    vmovdqu64 zmm16, zmmword ptr [rsi]
    vmovdqu64 zmmword ptr [rdi], zmm16
    jmp .Lstrcpy_long_evex512_7
.Lstrcpy_long_evex512_11:
    kmovq rax, k0
    mov rdx, rcx
.Lstrcpy_long_evex512_12:
    tzcnt rcx, rax
    lea rax, [rdx + rcx]
    sub rax, rsi
    vmovdqu64 zmm16, zmmword ptr [rdx + rcx - 63]
    vmovdqu64 zmmword ptr [rdi + rax - 63], zmm16
    mov rax, rdi
    ret
.Lstrcpy_long_evex512_13:
    vptestnmb k0, zmm21, zmm21
    kmovq rax, k0
    test rax, rax
    jne .Lstrcpy_long_evex512_12
    vmovdqu64 zmmword ptr [rdi + rcx], zmm21
    vptestnmb k0, zmm20, zmm20
    kmovq rax, k0
    test rax, rax
    je .Lstrcpy_long_evex512_14
    add rdx, 64
    jmp .Lstrcpy_long_evex512_12
.Lstrcpy_long_evex512_14:
    vmovdqu64 zmmword ptr [rdi + rcx + 64], zmm20
    vptestnmb k0, zmm19, zmm19
    kmovq rax, k0
    test rax, rax
    je .Lstrcpy_long_evex512_15
    sub rdx, -128
    jmp .Lstrcpy_long_evex512_12
.Lstrcpy_long_evex512_15:
    vmovdqu64 zmmword ptr [rdi + rcx + 128], zmm19
    vptestnmb k0, zmm18, zmm18
    kmovq rax, k0
    add rdx, 192
    {disp32} jmp .Lstrcpy_long_evex512_12
.size strcpy_long_evex512, . - strcpy_long_evex512

.subsection 171
.balign 64, 0xcc
.space 32, 0xcc
.type jcc.strcpy_long_avx2, @function
jcc.strcpy_long_avx2:
    test edx, 31
    je .Ljcc.strcpy_long_avx2_1
    vpxor xmm0, xmm0, xmm0
    vpcmpeqb xmm0, xmm0, xmmword ptr [rdx]
    vpmovmskb eax, xmm0
    test eax, eax
    {disp32} je .Ljcc.strcpy_long_avx2_2
    sub rdx, rsi
    tzcnt eax, eax
    lea rax, [rdx + rax]
    lea rcx, [rax + 1]
    cmp rcx, 8
    jb .Ljcc.strcpy_long_avx2_3
    cmp rcx, 16
    {disp32} jb .Ljcc.strcpy_long_avx2_5
.Ljcc.strcpy_long_avx2_0:
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rcx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rcx - 16], xmm0
    mov rax, rdi
    vzeroupper
    ret
.Ljcc.strcpy_long_avx2_1:
    vpxor xmm10, xmm10, xmm10
    vmovdqa ymm1, ymmword ptr [rdx]
    {vex3} vpcmpeqb ymm0, ymm1, ymm10
    vpmovmskb eax, ymm0
    mov rcx, rdx
    sub rcx, rsi
    test eax, eax
    je .Ljcc.strcpy_long_avx2_6
    tzcnt eax, eax
    lea rax, [rcx + rax]
    lea rcx, [rax + 1]
    .balign 32
    cmp rcx, 32
    ja .Ljcc.strcpy_long_avx2_10
    cmp rcx, 8
    jb .Ljcc.strcpy_long_avx2_12
    cmp rcx, 16
    jae .Ljcc.strcpy_long_avx2_0
    jmp .Ljcc.strcpy_long_avx2_5
.Ljcc.strcpy_long_avx2_2:
    add rdx, 16
    jmp .Ljcc.strcpy_long_avx2_1
.Ljcc.strcpy_long_avx2_3:
    cmp rcx, 4
    jb .Ljcc.strcpy_long_avx2_14
.Ljcc.strcpy_long_avx2_4:
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 4], edx
    mov rax, rdi
    vzeroupper
    ret
.Ljcc.strcpy_long_avx2_5:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 8], rdx
    mov rax, rdi
    vzeroupper
    ret
.Ljcc.strcpy_long_avx2_6:
    xor eax, eax
    test rcx, rcx
    je .Ljcc.strcpy_long_avx2_8
    .balign 32
.Ljcc.strcpy_long_avx2_7:
    vmovdqu ymm0, ymmword ptr [rsi + rax]
    vmovdqu ymmword ptr [rdi + rax], ymm0
    add rax, 32
    cmp rax, rcx
    jb .Ljcc.strcpy_long_avx2_7
    .balign 32
.Ljcc.strcpy_long_avx2_8:
    vmovdqu ymmword ptr [rdi + rcx], ymm1
    lea rax, [rdx + 32]
    add rcx, 32
    test eax, 127
    je .Ljcc.strcpy_long_avx2_16
    vmovdqa ymm1, ymmword ptr [rax]
    {vex3} vpcmpeqb ymm0, ymm1, ymm10
    vpmovmskb r8d, ymm0
    mov rdx, rax
    test r8d, r8d
    je .Ljcc.strcpy_long_avx2_8
.Ljcc.strcpy_long_avx2_9:
    tzcnt edx, r8d
    lea rcx, [rax + rdx]
    sub rcx, rsi
    vmovdqu ymm0, ymmword ptr [rax + rdx - 31]
    vmovdqu ymmword ptr [rdi + rcx - 31], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Ljcc.strcpy_long_avx2_10:
    mov eax, 32
    .balign 32
.Ljcc.strcpy_long_avx2_11:
    vmovdqu ymm0, ymmword ptr [rsi + rax - 32]
    vmovdqu ymmword ptr [rdi + rax - 32], ymm0
    add rax, 32
    cmp rax, rcx
    jb .Ljcc.strcpy_long_avx2_11
    vmovdqu ymm0, ymmword ptr [rsi + rcx - 32]
    vmovdqu ymmword ptr [rdi + rcx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Ljcc.strcpy_long_avx2_12:
    cmp rcx, 4
    jae .Ljcc.strcpy_long_avx2_4
    cmp rcx, 2
    jb .Ljcc.strcpy_long_avx2_18
.Ljcc.strcpy_long_avx2_13:
    movzx ecx, word ptr [rsi]
    movzx edx, byte ptr [rsi + rax]
    mov word ptr [rdi], cx
    mov byte ptr [rdi + rax], dl
    mov rax, rdi
    vzeroupper
    ret
.Ljcc.strcpy_long_avx2_14:
    cmp rcx, 2
    jae .Ljcc.strcpy_long_avx2_13
    test rcx, rcx
    je .Ljcc.strcpy_long_avx2_19
.Ljcc.strcpy_long_avx2_15:
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    vzeroupper
    ret
.Ljcc.strcpy_long_avx2_16:
    vmovdqa ymm2, ymmword ptr [rdx + 128]
    vmovdqa ymm3, ymmword ptr [rdx + 96]
    vmovdqa ymm4, ymmword ptr [rdx + 64]
    vmovdqa ymm5, ymmword ptr [rax]
    vpminub ymm1, ymm5, ymm4
    vpminub ymm0, ymm3, ymm2
    vpminub ymm0, ymm1, ymm0
    {vex3} vpcmpeqb ymm0, ymm0, ymm10
    vpmovmskb r8d, ymm0
    test r8d, r8d
    je .Ljcc.strcpy_long_avx2_21
.Ljcc.strcpy_long_avx2_17:
    {vex3} vpcmpeqb ymm0, ymm5, ymm10
    vpmovmskb edx, ymm0
    test edx, edx
    je .Ljcc.strcpy_long_avx2_22
    mov r8d, edx
    jmp .Ljcc.strcpy_long_avx2_9
.Ljcc.strcpy_long_avx2_18:
    test rcx, rcx
    jne .Ljcc.strcpy_long_avx2_15
    mov rax, rdi
    vzeroupper
    ret
.Ljcc.strcpy_long_avx2_19:
    mov rax, rdi
    .balign 32
    ret
    .balign 16
.Ljcc.strcpy_long_avx2_20:
    vmovdqa ymm5, ymmword ptr [rax + 256]
    vmovdqa ymm4, ymmword ptr [rax + 288]
    vmovdqa ymm3, ymmword ptr [rax + 320]
    vmovdqa ymm2, ymmword ptr [rax + 352]
    vpminub ymm1, ymm5, ymm4
    vpminub ymm0, ymm3, ymm2
    vpminub ymm0, ymm1, ymm0
    {vex3} vpcmpeqb ymm0, ymm0, ymm10
    vpmovmskb r8d, ymm0
    vmovdqu ymmword ptr [rdi + rdx], ymm9
    vmovdqu ymmword ptr [rdi + rdx + 32], ymm8
    vmovdqu ymmword ptr [rdi + rdx + 64], ymm7
    vmovdqu ymmword ptr [rdi + rdx + 96], ymm6
    add rcx, 256
    test r8d, r8d
    jne .Ljcc.strcpy_long_avx2_23
    add rax, 256
.Ljcc.strcpy_long_avx2_21:
    vmovdqa ymm9, ymmword ptr [rax + 128]
    vmovdqa ymm8, ymmword ptr [rax + 160]
    vmovdqa ymm7, ymmword ptr [rax + 192]
    vmovdqa ymm6, ymmword ptr [rax + 224]
    vpminub ymm1, ymm9, ymm8
    vpminub ymm0, ymm7, ymm6
    vpminub ymm0, ymm1, ymm0
    {vex3} vpcmpeqb ymm0, ymm0, ymm10
    vpmovmskb r8d, ymm0
    vmovdqu ymmword ptr [rdi + rcx], ymm5
    vmovdqu ymmword ptr [rdi + rcx + 32], ymm4
    vmovdqu ymmword ptr [rdi + rcx + 64], ymm3
    vmovdqu ymmword ptr [rdi + rcx + 96], ymm2
    lea rdx, [rcx + 128]
    test r8d, r8d
    je .Ljcc.strcpy_long_avx2_20
    sub rax, -128
    vmovdqa ymm3, ymm7
    vmovdqa ymm4, ymm8
    vmovdqa ymm5, ymm9
    mov rcx, rdx
    jmp .Ljcc.strcpy_long_avx2_17
.Ljcc.strcpy_long_avx2_22:
    vmovdqu ymmword ptr [rdi + rcx], ymm5
    {vex3} vpcmpeqb ymm0, ymm4, ymm10
    vpmovmskb edx, ymm0
    test edx, edx
    je .Ljcc.strcpy_long_avx2_24
    add rax, 32
    mov r8d, edx
    jmp .Ljcc.strcpy_long_avx2_9
.Ljcc.strcpy_long_avx2_23:
    add rax, 256
    jmp .Ljcc.strcpy_long_avx2_17
.Ljcc.strcpy_long_avx2_24:
    vmovdqu ymmword ptr [rdi + rcx + 32], ymm4
    {vex3} vpcmpeqb ymm0, ymm3, ymm10
    vpmovmskb edx, ymm0
    .balign 32
    test edx, edx
    je .Ljcc.strcpy_long_avx2_25
    add rax, 64
    mov r8d, edx
    jmp .Ljcc.strcpy_long_avx2_9
.Ljcc.strcpy_long_avx2_25:
    vmovdqu ymmword ptr [rdi + rcx + 64], ymm3
    add rax, 96
    jmp .Ljcc.strcpy_long_avx2_9
.size jcc.strcpy_long_avx2, . - jcc.strcpy_long_avx2

.subsection 172
.balign 64, 0xcc
.space 32, 0xcc
.type jcc.strcpy_long_evex, @function
jcc.strcpy_long_evex:
    test edx, 31
    je .Ljcc.strcpy_long_evex_1
    vpxor xmm0, xmm0, xmm0
    vpcmpeqb xmm0, xmm0, xmmword ptr [rdx]
    vpmovmskb eax, xmm0
    test eax, eax
    je .Ljcc.strcpy_long_evex_2
    sub rdx, rsi
    tzcnt eax, eax
    lea rax, [rdx + rax]
    lea rcx, [rax + 1]
    cmp rcx, 8
    jb .Ljcc.strcpy_long_evex_3
    cmp rcx, 16
    {disp32} jb .Ljcc.strcpy_long_evex_5
.Ljcc.strcpy_long_evex_0:
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rcx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rcx - 16], xmm0
    mov rax, rdi
    ret
.Ljcc.strcpy_long_evex_1:
    vmovdqa64 ymm16, ymmword ptr [rdx]
    vptestnmb k0, ymm16, ymm16
    kmovd eax, k0
    mov rcx, rdx
    sub rcx, rsi
    test eax, eax
    je .Ljcc.strcpy_long_evex_6
    tzcnt eax, eax
    lea rax, [rcx + rax]
    lea rcx, [rax + 1]
    cmp rcx, 32
    ja .Ljcc.strcpy_long_evex_10
    .balign 32
    cmp rcx, 8
    jb .Ljcc.strcpy_long_evex_12
    cmp rcx, 16
    jae .Ljcc.strcpy_long_evex_0
    jmp .Ljcc.strcpy_long_evex_5
.Ljcc.strcpy_long_evex_2:
    add rdx, 16
    jmp .Ljcc.strcpy_long_evex_1
.Ljcc.strcpy_long_evex_3:
    .balign 32
    cmp rcx, 4
    jb .Ljcc.strcpy_long_evex_14
.Ljcc.strcpy_long_evex_4:
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 4], edx
    mov rax, rdi
    ret
.Ljcc.strcpy_long_evex_5:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 8], rdx
    mov rax, rdi
    ret
.Ljcc.strcpy_long_evex_6:
    xor eax, eax
    test rcx, rcx
    je .Ljcc.strcpy_long_evex_8
    .balign 32
.Ljcc.strcpy_long_evex_7:
    vmovdqu64 ymm17, ymmword ptr [rsi + rax]
    vmovdqu64 ymmword ptr [rdi + rax], ymm17
    add rax, 32
    cmp rax, rcx
    jb .Ljcc.strcpy_long_evex_7
    .balign 32
.Ljcc.strcpy_long_evex_8:
    vmovdqu64 ymmword ptr [rdi + rcx], ymm16
    add rdx, 32
    add rcx, 32
    test edx, 127
    je .Ljcc.strcpy_long_evex_17
    vmovdqa64 ymm16, ymmword ptr [rdx]
    vptestnmb k0, ymm16, ymm16
    kortestd k0, k0
    je .Ljcc.strcpy_long_evex_8
    kmovd eax, k0
.Ljcc.strcpy_long_evex_9:
    tzcnt ecx, eax
    lea rax, [rdx + rcx]
    sub rax, rsi
    vmovdqu64 ymm16, ymmword ptr [rdx + rcx - 31]
    vmovdqu64 ymmword ptr [rdi + rax - 31], ymm16
    mov rax, rdi
    ret
.Ljcc.strcpy_long_evex_10:
    mov eax, 32
    .balign 32
.Ljcc.strcpy_long_evex_11:
    vmovdqu64 ymm16, ymmword ptr [rsi + rax - 32]
    vmovdqu64 ymmword ptr [rdi + rax - 32], ymm16
    add rax, 32
    cmp rax, rcx
    jb .Ljcc.strcpy_long_evex_11
    vmovdqu64 ymm16, ymmword ptr [rsi + rcx - 32]
    vmovdqu64 ymmword ptr [rdi + rcx - 32], ymm16
    mov rax, rdi
    ret
.Ljcc.strcpy_long_evex_12:
    cmp rcx, 4
    jae .Ljcc.strcpy_long_evex_4
    .balign 32
    cmp rcx, 2
    jb .Ljcc.strcpy_long_evex_18
.Ljcc.strcpy_long_evex_13:
    movzx ecx, word ptr [rsi]
    movzx edx, byte ptr [rsi + rax]
    mov word ptr [rdi], cx
    mov byte ptr [rdi + rax], dl
    mov rax, rdi
    ret
.Ljcc.strcpy_long_evex_14:
    .balign 32
    cmp rcx, 2
    jae .Ljcc.strcpy_long_evex_13
    test rcx, rcx
    je .Ljcc.strcpy_long_evex_19
.Ljcc.strcpy_long_evex_15:
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
    .balign 32
.Ljcc.strcpy_long_evex_16:
    vmovdqu64 ymmword ptr [rdi + rcx], ymm21
    vmovdqu64 ymmword ptr [rdi + rcx + 32], ymm20
    vmovdqu64 ymmword ptr [rdi + rcx + 64], ymm19
    vmovdqu64 ymmword ptr [rdi + rcx + 96], ymm18
    sub rcx, -128
    sub rdx, -128
.Ljcc.strcpy_long_evex_17:
    vmovdqa64 ymm21, ymmword ptr [rdx]
    vmovdqa64 ymm20, ymmword ptr [rdx + 32]
    vmovdqa64 ymm19, ymmword ptr [rdx + 64]
    vmovdqa64 ymm18, ymmword ptr [rdx + 96]
    vpminub ymm17, ymm21, ymm20
    vpminub ymm16, ymm19, ymm18
    vpminub ymm16, ymm17, ymm16
    vptestnmb k0, ymm16, ymm16
    kortestd k0, k0
    .balign 32
    je .Ljcc.strcpy_long_evex_16
    vptestnmb k0, ymm21, ymm21
    kmovd eax, k0
    test eax, eax
    jne .Ljcc.strcpy_long_evex_9
    vmovdqu64 ymmword ptr [rdi + rcx], ymm21
    vptestnmb k0, ymm20, ymm20
    kmovd eax, k0
    test eax, eax
    je .Ljcc.strcpy_long_evex_20
    add rdx, 32
    jmp .Ljcc.strcpy_long_evex_9
.Ljcc.strcpy_long_evex_18:
    test rcx, rcx
    jne .Ljcc.strcpy_long_evex_15
    mov rax, rdi
    ret
.Ljcc.strcpy_long_evex_19:
    mov rax, rdi
    ret
.Ljcc.strcpy_long_evex_20:
    vmovdqu64 ymmword ptr [rdi + rcx + 32], ymm20
    vptestnmb k0, ymm19, ymm19
    kmovd eax, k0
    test eax, eax
    je .Ljcc.strcpy_long_evex_21
    add rdx, 64
    .balign 32
    jmp .Ljcc.strcpy_long_evex_9
.Ljcc.strcpy_long_evex_21:
    vmovdqu64 ymmword ptr [rdi + rcx + 64], ymm19
    vptestnmb k0, ymm18, ymm18
    kmovd eax, k0
    add rdx, 96
    .balign 32
    jmp .Ljcc.strcpy_long_evex_9
.size jcc.strcpy_long_evex, . - jcc.strcpy_long_evex

.subsection 182
.balign 64, 0xcc
.space 32, 0xcc
.type avx2.strcpy_wide, @function
avx2.strcpy_wide:
    vpxor xmm2, xmm2, xmm2
    mov rdx, rsi
    and rdx, -32
    lea rcx, [rdx + 32]
    vmovdqa ymm1, ymmword ptr [rcx]
    vpcmpeqb ymm0, ymm1, ymm2
    vpmovmskb eax, ymm0
    test eax, eax
    je .Lavx2.strcpy_wide_0
    sub rcx, rsi
    tzcnt eax, eax
    lea rcx, [rcx + rax]
    cmp rcx, 31
    {disp32} ja .Lavx2.strcpy_wide_1
    cmp rcx, 7
    {disp32} jb .Lavx2.strcpy_wide_2
    cmp rcx, 15
    jb .Lavx2.strcpy_wide_3
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rcx - 15]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rcx - 15], xmm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.strcpy_wide_0:
    vmovdqu ymm0, ymmword ptr [rsi]
    vmovdqu ymmword ptr [rdi], ymm0
    sub rcx, rsi
    vmovdqu ymmword ptr [rdi + rcx], ymm1
    lea rcx, [rdx + 64]
    vmovdqa ymm1, ymmword ptr [rcx]
    vpcmpeqb ymm0, ymm1, ymm2
    vpmovmskb eax, ymm0
    sub rcx, rsi
    test eax, eax
    jne .Lavx2.strcpy_wide_4
    vmovdqu ymmword ptr [rdi + rcx], ymm1
    lea rcx, [rdx + 96]
    vmovdqa ymm0, ymmword ptr [rcx]
    vpcmpeqb ymm1, ymm0, ymm2
    vpmovmskb eax, ymm1
    sub rcx, rsi
    test eax, eax
    jne .Lavx2.strcpy_wide_4
    vmovdqu ymmword ptr [rdi + rcx], ymm0
    sub rdx, -128
    vzeroupper
    jmp strcpy_long_avx2
.Lavx2.strcpy_wide_1:
    vmovdqu ymm1, ymmword ptr [rsi]
    vmovdqu ymm0, ymmword ptr [rsi + rcx - 31]
    vmovdqu ymmword ptr [rdi], ymm1
    vmovdqu ymmword ptr [rdi + rcx - 31], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.strcpy_wide_2:
    cmp rcx, 3
    jb .Lavx2.strcpy_wide_5
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 3]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 3], edx
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.strcpy_wide_3:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 7]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 7], rdx
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.strcpy_wide_4:
    tzcnt eax, eax
    lea rdx, [rsi + rcx]
    vmovdqu ymm0, ymmword ptr [rdx + rax - 31]
    lea rcx, [rdi + rcx]
    vmovdqu ymmword ptr [rcx + rax - 31], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.strcpy_wide_5:
    movzx eax, word ptr [rsi]
    movzx edx, byte ptr [rsi + rcx]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rcx], dl
    mov rax, rdi
    vzeroupper
    ret
.size avx2.strcpy_wide, . - avx2.strcpy_wide

.subsection 189
.balign 64, 0xcc
.type avx2_jcc.strcpy_wide_jcc, @function
avx2_jcc.strcpy_wide_jcc:
    vpxor xmm2, xmm2, xmm2
    mov rdx, rsi
    and rdx, -32
    lea rcx, [rdx + 32]
    vmovdqa ymm1, ymmword ptr [rcx]
    vpcmpeqb ymm0, ymm1, ymm2
    vpmovmskb eax, ymm0
    test eax, eax
    je .Lavx2_jcc.strcpy_wide_jcc_0
    sub rcx, rsi
    tzcnt eax, eax
    lea rcx, [rcx + rax]
    cmp rcx, 31
    {disp32} ja .Lavx2_jcc.strcpy_wide_jcc_1
    cmp rcx, 7
    {disp32} jb .Lavx2_jcc.strcpy_wide_jcc_2
    .balign 32
    cmp rcx, 15
    jb .Lavx2_jcc.strcpy_wide_jcc_3
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rcx - 15]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rcx - 15], xmm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.strcpy_wide_jcc_0:
    vmovdqu ymm0, ymmword ptr [rsi]
    vmovdqu ymmword ptr [rdi], ymm0
    sub rcx, rsi
    vmovdqu ymmword ptr [rdi + rcx], ymm1
    lea rcx, [rdx + 64]
    vmovdqa ymm1, ymmword ptr [rcx]
    vpcmpeqb ymm0, ymm1, ymm2
    vpmovmskb eax, ymm0
    sub rcx, rsi
    test eax, eax
    jne .Lavx2_jcc.strcpy_wide_jcc_4
    vmovdqu ymmword ptr [rdi + rcx], ymm1
    lea rcx, [rdx + 96]
    vmovdqa ymm0, ymmword ptr [rcx]
    vpcmpeqb ymm1, ymm0, ymm2
    vpmovmskb eax, ymm1
    sub rcx, rsi
    test eax, eax
    jne .Lavx2_jcc.strcpy_wide_jcc_4
    vmovdqu ymmword ptr [rdi + rcx], ymm0
    sub rdx, -128
    vzeroupper
    jmp jcc.strcpy_long_avx2
.Lavx2_jcc.strcpy_wide_jcc_1:
    vmovdqu ymm1, ymmword ptr [rsi]
    vmovdqu ymm0, ymmword ptr [rsi + rcx - 31]
    vmovdqu ymmword ptr [rdi], ymm1
    vmovdqu ymmword ptr [rdi + rcx - 31], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.strcpy_wide_jcc_2:
    cmp rcx, 3
    jb .Lavx2_jcc.strcpy_wide_jcc_5
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 3]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 3], edx
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.strcpy_wide_jcc_3:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 7]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 7], rdx
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.strcpy_wide_jcc_4:
    tzcnt eax, eax
    lea rdx, [rsi + rcx]
    vmovdqu ymm0, ymmword ptr [rdx + rax - 31]
    lea rcx, [rdi + rcx]
    vmovdqu ymmword ptr [rcx + rax - 31], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.strcpy_wide_jcc_5:
    movzx eax, word ptr [rsi]
    movzx edx, byte ptr [rsi + rcx]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rcx], dl
    mov rax, rdi
    vzeroupper
    ret
.size avx2_jcc.strcpy_wide_jcc, . - avx2_jcc.strcpy_wide_jcc

.subsection 196
.balign 64, 0xcc
.space 32, 0xcc
.type evex.simd_strcpy_long_tail, @function
evex.simd_strcpy_long_tail:
    vpxor xmm0, xmm0, xmm0
    mov rdx, rsi
    and rdx, -16
    vpcmpeqb xmm0, xmm0, xmmword ptr [rdx]
    vpmovmskb ecx, xmm0
    mov eax, esi
    and eax, 15
    shrx eax, ecx, eax
    test eax, eax
    je .Levex.simd_strcpy_long_tail_0
    tzcnt ecx, eax
    cmp ecx, 7
    jb .Levex.simd_strcpy_long_tail_1
    cmp ecx, 15
    jb .Levex.simd_strcpy_long_tail_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rcx - 15]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rcx - 15], xmm0
    mov rax, rdi
    ret
.Levex.simd_strcpy_long_tail_0:
    lea rax, [rdx]
    lea rdx, [rax + 16]
    jmp strcpy_long_evex
.Levex.simd_strcpy_long_tail_1:
    cmp ecx, 3
    jb .Levex.simd_strcpy_long_tail_3
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 3]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 3], edx
    mov rax, rdi
    ret
.Levex.simd_strcpy_long_tail_2:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 7]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 7], rdx
    mov rax, rdi
    ret
.Levex.simd_strcpy_long_tail_3:
    test ecx, ecx
    je .Levex.simd_strcpy_long_tail_4
    movzx eax, word ptr [rsi]
    movzx edx, byte ptr [rsi + rcx]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rcx], dl
    mov rax, rdi
    ret
.Levex.simd_strcpy_long_tail_4:
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.size evex.simd_strcpy_long_tail, . - evex.simd_strcpy_long_tail

.subsection 201
.balign 64, 0xcc
.space 32, 0xcc
.type evex_jcc.simd_strcpy_long_tail_jcc, @function
evex_jcc.simd_strcpy_long_tail_jcc:
    vpxor xmm0, xmm0, xmm0
    mov rdx, rsi
    and rdx, -16
    vpcmpeqb xmm0, xmm0, xmmword ptr [rdx]
    vpmovmskb ecx, xmm0
    mov eax, esi
    and eax, 15
    shrx eax, ecx, eax
    .balign 32
    test eax, eax
    je .Levex_jcc.simd_strcpy_long_tail_jcc_0
    tzcnt ecx, eax
    cmp ecx, 7
    jb .Levex_jcc.simd_strcpy_long_tail_jcc_1
    cmp ecx, 15
    jb .Levex_jcc.simd_strcpy_long_tail_jcc_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rcx - 15]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rcx - 15], xmm0
    mov rax, rdi
    ret
.Levex_jcc.simd_strcpy_long_tail_jcc_0:
    lea rax, [rdx]
    lea rdx, [rax + 16]
    jmp jcc.strcpy_long_evex
.Levex_jcc.simd_strcpy_long_tail_jcc_1:
    cmp ecx, 3
    jb .Levex_jcc.simd_strcpy_long_tail_jcc_3
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 3]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 3], edx
    mov rax, rdi
    ret
.Levex_jcc.simd_strcpy_long_tail_jcc_2:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 7]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 7], rdx
    mov rax, rdi
    ret
.Levex_jcc.simd_strcpy_long_tail_jcc_3:
    .balign 32
    test ecx, ecx
    je .Levex_jcc.simd_strcpy_long_tail_jcc_4
    movzx eax, word ptr [rsi]
    movzx edx, byte ptr [rsi + rcx]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rcx], dl
    mov rax, rdi
    ret
.Levex_jcc.simd_strcpy_long_tail_jcc_4:
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.size evex_jcc.simd_strcpy_long_tail_jcc, . - evex_jcc.simd_strcpy_long_tail_jcc

.subsection 205
.balign 64, 0xcc
.space 16, 0xcc
.type evex512.simd_strcpy_long_tail, @function
evex512.simd_strcpy_long_tail:
    vpxor xmm0, xmm0, xmm0
    mov rdx, rsi
    and rdx, -16
    vpcmpeqb xmm0, xmm0, xmmword ptr [rdx]
    vpmovmskb ecx, xmm0
    mov eax, esi
    and eax, 15
    shrx eax, ecx, eax
    test eax, eax
    je .Levex512.simd_strcpy_long_tail_0
    tzcnt ecx, eax
    cmp ecx, 7
    jb .Levex512.simd_strcpy_long_tail_1
    cmp ecx, 15
    jb .Levex512.simd_strcpy_long_tail_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rcx - 15]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rcx - 15], xmm0
    mov rax, rdi
    ret
.Levex512.simd_strcpy_long_tail_0:
    lea rax, [rdx]
    lea rdx, [rax + 16]
    jmp strcpy_long_evex512
.Levex512.simd_strcpy_long_tail_1:
    cmp ecx, 3
    jb .Levex512.simd_strcpy_long_tail_3
    mov eax, dword ptr [rsi]
    mov edx, dword ptr [rsi + rcx - 3]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx - 3], edx
    mov rax, rdi
    ret
.Levex512.simd_strcpy_long_tail_2:
    mov rax, qword ptr [rsi]
    mov rdx, qword ptr [rsi + rcx - 7]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rcx - 7], rdx
    mov rax, rdi
    ret
.Levex512.simd_strcpy_long_tail_3:
    test ecx, ecx
    je .Levex512.simd_strcpy_long_tail_4
    movzx eax, word ptr [rsi]
    movzx edx, byte ptr [rsi + rcx]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rcx], dl
    mov rax, rdi
    ret
.Levex512.simd_strcpy_long_tail_4:
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.size evex512.simd_strcpy_long_tail, . - evex512.simd_strcpy_long_tail
