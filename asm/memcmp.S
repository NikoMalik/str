.subsection 3
.balign 64, 0xcc
.globl str_memcmp
.type str_memcmp, @function
str_memcmp:
.Llocal_str_memcmp:
    jmp qword ptr [rip + .Lslot_memcmp]
.size str_memcmp, . - str_memcmp

.subsection 16
.balign 64, 0xcc
.type base.memcmp_sse2, @function
base.memcmp_sse2:
    lea r9, [rdx - 1]
    cmp r9, 32
    jae .Lbase.memcmp_sse2_4
    mov eax, edi
    mov ecx, esi
    and eax, 4095
    and ecx, 4095
    cmp eax, ecx
    cmovb eax, ecx
    cmp eax, 4064
    ja .Lbase.memcmp_sse2_6
    movdqu xmm1, xmmword ptr [rdi]
    movdqu xmm0, xmmword ptr [rsi]
    pcmpeqb xmm1, xmm0
    pmovmskb ecx, xmm1
    movdqu xmm1, xmmword ptr [rdi + 16]
    movdqu xmm0, xmmword ptr [rsi + 16]
    pcmpeqb xmm1, xmm0
    pmovmskb eax, xmm1
    shl eax, 16
    or eax, ecx
    not eax
.Lbase.memcmp_sse2_0:
    bts rax, r9
.Lbase.memcmp_sse2_1:
    tzcnt rcx, rax
.Lbase.memcmp_sse2_2:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
.Lbase.memcmp_sse2_3:
    sub eax, ecx
    ret
.Lbase.memcmp_sse2_4:
    test rdx, rdx
    je .Lbase.memcmp_sse2_8
    movdqu xmm1, xmmword ptr [rdi]
    movdqu xmm0, xmmword ptr [rsi]
    pcmpeqb xmm1, xmm0
    pmovmskb ecx, xmm1
    xor ecx, 0xffff
    movdqu xmm1, xmmword ptr [rdi + 16]
    movdqu xmm0, xmmword ptr [rsi + 16]
    pcmpeqb xmm1, xmm0
    pmovmskb eax, xmm1
    xor eax, 0xffff
    shl rax, 16
    lea rax, [rcx + rax]
    cmp rdx, 64
    {disp32} ja .Lbase.memcmp_sse2_9
    movdqu xmm1, xmmword ptr [rdi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 32]
    pcmpeqb xmm1, xmm0
    pmovmskb r8d, xmm1
    xor r8d, 0xffff
    movdqu xmm1, xmmword ptr [rdi + rdx - 16]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    pcmpeqb xmm1, xmm0
    pmovmskb ecx, xmm1
    xor ecx, 0xffff
    shl rcx, 16
    lea r8, [r8 + rcx]
    lea rcx, [rdx - 32]
.Lbase.memcmp_sse2_5:
    shl r8, cl
    or rax, r8
    jmp .Lbase.memcmp_sse2_0
.Lbase.memcmp_sse2_6:
    cmp rdx, 16
    ja .Lbase.memcmp_sse2_10
    xor ecx, ecx
    cmp eax, 4080
    jbe .Lbase.memcmp_sse2_11
    .balign 32
.Lbase.memcmp_sse2_7:
    movzx eax, byte ptr [rsi + rcx]
    cmp al, byte ptr [rdi + rcx]
    jne .Lbase.memcmp_sse2_12
    inc rcx
    cmp rcx, rdx
    jb .Lbase.memcmp_sse2_7
    xor eax, eax
    ret
.Lbase.memcmp_sse2_8:
    xor eax, eax
    ret
.Lbase.memcmp_sse2_9:
    movdqu xmm1, xmmword ptr [rdi + 32]
    movdqu xmm0, xmmword ptr [rsi + 32]
    pcmpeqb xmm1, xmm0
    pmovmskb r8d, xmm1
    xor r8d, 0xffff
    movdqu xmm1, xmmword ptr [rdi + 48]
    movdqu xmm0, xmmword ptr [rsi + 48]
    pcmpeqb xmm1, xmm0
    pmovmskb ecx, xmm1
    xor ecx, 0xffff
    shl rcx, 16
    lea rcx, [r8 + rcx]
    shl rcx, 32
    lea rax, [rax + rcx]
    cmp rdx, 128
    ja .Lbase.memcmp_sse2_13
    mov rcx, rax
    bts rcx, 63
    tzcnt r10, rcx
    lea r9, [rdx - 64]
    movdqu xmm1, xmmword ptr [rdi + rdx - 64]
    movdqu xmm0, xmmword ptr [rsi + rdx - 64]
    pcmpeqb xmm1, xmm0
    pmovmskb r8d, xmm1
    xor r8d, 0xffff
    movdqu xmm1, xmmword ptr [rdi + rdx - 48]
    movdqu xmm0, xmmword ptr [rsi + rdx - 48]
    pcmpeqb xmm1, xmm0
    pmovmskb ecx, xmm1
    xor ecx, 0xffff
    shl rcx, 16
    lea r8, [r8 + rcx]
    movdqu xmm1, xmmword ptr [rdi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 32]
    pcmpeqb xmm1, xmm0
    pmovmskb ecx, xmm1
    xor ecx, 0xffff
    movdqu xmm1, xmmword ptr [rdi + rdx - 16]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    pcmpeqb xmm1, xmm0
    pmovmskb edx, xmm1
    xor edx, 0xffff
    shl rdx, 16
    lea rcx, [rcx + rdx]
    shl rcx, 32
    lea rcx, [r8 + rcx]
    bts rcx, 63
    tzcnt rcx, rcx
    lea rcx, [r9 + rcx]
    test rax, rax
    cmovne rcx, r10
    jmp .Lbase.memcmp_sse2_2
.Lbase.memcmp_sse2_10:
    movdqu xmm1, xmmword ptr [rdi]
    movdqu xmm0, xmmword ptr [rsi]
    pcmpeqb xmm1, xmm0
    pmovmskb eax, xmm1
    xor eax, 0xffff
    movdqu xmm1, xmmword ptr [rdi + rdx - 16]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    pcmpeqb xmm1, xmm0
    pmovmskb r8d, xmm1
    xor r8d, 0xffff
    lea rcx, [rdx - 16]
    jmp .Lbase.memcmp_sse2_5
.Lbase.memcmp_sse2_11:
    movdqu xmm1, xmmword ptr [rdi]
    movdqu xmm0, xmmword ptr [rsi]
    pcmpeqb xmm1, xmm0
    pmovmskb eax, xmm1
    xor eax, 0xffff
    bts rax, r9
    tzcnt rcx, rax
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    jmp .Lbase.memcmp_sse2_3
.Lbase.memcmp_sse2_12:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    jmp .Lbase.memcmp_sse2_3
.Lbase.memcmp_sse2_13:
    test rax, rax
    jne .Lbase.memcmp_sse2_1
    jmp cmp_loop_sse2
.size base.memcmp_sse2, . - base.memcmp_sse2

.subsection 28
.balign 64, 0xcc
.type sse42.memcmp_sse2, @function
sse42.memcmp_sse2:
    lea r9, [rdx - 1]
    cmp r9, 32
    jae .Lsse42.memcmp_sse2_4
    mov eax, edi
    mov ecx, esi
    and eax, 4095
    and ecx, 4095
    cmp eax, ecx
    cmovb eax, ecx
    cmp eax, 4064
    ja .Lsse42.memcmp_sse2_6
    movdqu xmm1, xmmword ptr [rdi]
    movdqu xmm0, xmmword ptr [rsi]
    pcmpeqb xmm1, xmm0
    pmovmskb ecx, xmm1
    movdqu xmm1, xmmword ptr [rdi + 16]
    movdqu xmm0, xmmword ptr [rsi + 16]
    pcmpeqb xmm1, xmm0
    pmovmskb eax, xmm1
    shl eax, 16
    or eax, ecx
    not eax
.Lsse42.memcmp_sse2_0:
    bts rax, r9
.Lsse42.memcmp_sse2_1:
    tzcnt rcx, rax
.Lsse42.memcmp_sse2_2:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
.Lsse42.memcmp_sse2_3:
    sub eax, ecx
    ret
.Lsse42.memcmp_sse2_4:
    test rdx, rdx
    je .Lsse42.memcmp_sse2_8
    movdqu xmm1, xmmword ptr [rdi]
    movdqu xmm0, xmmword ptr [rsi]
    pcmpeqb xmm1, xmm0
    pmovmskb ecx, xmm1
    xor ecx, 0xffff
    movdqu xmm1, xmmword ptr [rdi + 16]
    movdqu xmm0, xmmword ptr [rsi + 16]
    pcmpeqb xmm1, xmm0
    pmovmskb eax, xmm1
    xor eax, 0xffff
    shl rax, 16
    lea rax, [rcx + rax]
    cmp rdx, 64
    {disp32} ja .Lsse42.memcmp_sse2_9
    movdqu xmm1, xmmword ptr [rdi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 32]
    pcmpeqb xmm1, xmm0
    pmovmskb r8d, xmm1
    xor r8d, 0xffff
    movdqu xmm1, xmmword ptr [rdi + rdx - 16]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    pcmpeqb xmm1, xmm0
    pmovmskb ecx, xmm1
    xor ecx, 0xffff
    shl rcx, 16
    lea r8, [r8 + rcx]
    lea rcx, [rdx - 32]
.Lsse42.memcmp_sse2_5:
    shl r8, cl
    or rax, r8
    jmp .Lsse42.memcmp_sse2_0
.Lsse42.memcmp_sse2_6:
    cmp rdx, 16
    ja .Lsse42.memcmp_sse2_10
    xor ecx, ecx
    cmp eax, 4080
    jbe .Lsse42.memcmp_sse2_11
    .balign 32
.Lsse42.memcmp_sse2_7:
    movzx eax, byte ptr [rsi + rcx]
    cmp al, byte ptr [rdi + rcx]
    jne .Lsse42.memcmp_sse2_12
    inc rcx
    cmp rcx, rdx
    jb .Lsse42.memcmp_sse2_7
    xor eax, eax
    ret
.Lsse42.memcmp_sse2_8:
    xor eax, eax
    ret
.Lsse42.memcmp_sse2_9:
    movdqu xmm1, xmmword ptr [rdi + 32]
    movdqu xmm0, xmmword ptr [rsi + 32]
    pcmpeqb xmm1, xmm0
    pmovmskb r8d, xmm1
    xor r8d, 0xffff
    movdqu xmm1, xmmword ptr [rdi + 48]
    movdqu xmm0, xmmword ptr [rsi + 48]
    pcmpeqb xmm1, xmm0
    pmovmskb ecx, xmm1
    xor ecx, 0xffff
    shl rcx, 16
    lea rcx, [r8 + rcx]
    shl rcx, 32
    lea rax, [rax + rcx]
    cmp rdx, 128
    ja .Lsse42.memcmp_sse2_13
    mov rcx, rax
    bts rcx, 63
    tzcnt r10, rcx
    lea r9, [rdx - 64]
    movdqu xmm1, xmmword ptr [rdi + rdx - 64]
    movdqu xmm0, xmmword ptr [rsi + rdx - 64]
    pcmpeqb xmm1, xmm0
    pmovmskb r8d, xmm1
    xor r8d, 0xffff
    movdqu xmm1, xmmword ptr [rdi + rdx - 48]
    movdqu xmm0, xmmword ptr [rsi + rdx - 48]
    pcmpeqb xmm1, xmm0
    pmovmskb ecx, xmm1
    xor ecx, 0xffff
    shl rcx, 16
    lea r8, [r8 + rcx]
    movdqu xmm1, xmmword ptr [rdi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 32]
    pcmpeqb xmm1, xmm0
    pmovmskb ecx, xmm1
    xor ecx, 0xffff
    movdqu xmm1, xmmword ptr [rdi + rdx - 16]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    pcmpeqb xmm1, xmm0
    pmovmskb edx, xmm1
    xor edx, 0xffff
    shl rdx, 16
    lea rcx, [rcx + rdx]
    shl rcx, 32
    lea rcx, [r8 + rcx]
    bts rcx, 63
    tzcnt rcx, rcx
    lea rcx, [r9 + rcx]
    test rax, rax
    cmovne rcx, r10
    jmp .Lsse42.memcmp_sse2_2
.Lsse42.memcmp_sse2_10:
    movdqu xmm1, xmmword ptr [rdi]
    movdqu xmm0, xmmword ptr [rsi]
    pcmpeqb xmm1, xmm0
    pmovmskb eax, xmm1
    xor eax, 0xffff
    movdqu xmm1, xmmword ptr [rdi + rdx - 16]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    pcmpeqb xmm1, xmm0
    pmovmskb r8d, xmm1
    xor r8d, 0xffff
    lea rcx, [rdx - 16]
    jmp .Lsse42.memcmp_sse2_5
.Lsse42.memcmp_sse2_11:
    movdqu xmm1, xmmword ptr [rdi]
    movdqu xmm0, xmmword ptr [rsi]
    pcmpeqb xmm1, xmm0
    pmovmskb eax, xmm1
    xor eax, 0xffff
    bts rax, r9
    tzcnt rcx, rax
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    jmp .Lsse42.memcmp_sse2_3
.Lsse42.memcmp_sse2_12:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    jmp .Lsse42.memcmp_sse2_3
.Lsse42.memcmp_sse2_13:
    test rax, rax
    jne .Lsse42.memcmp_sse2_1
    jmp cmp_loop_sse2
.size sse42.memcmp_sse2, . - sse42.memcmp_sse2

.subsection 40
.balign 64, 0xcc
.space 16, 0xcc
.type avx2.memcmp_avx2, @function
avx2.memcmp_avx2:
    lea r8, [rdx - 1]
    cmp r8, 32
    jae .Lavx2.memcmp_avx2_3
    mov eax, edi
    mov ecx, esi
    and eax, 4095
    and ecx, 4095
    cmp eax, ecx
    cmovb eax, ecx
    cmp eax, 4064
    ja .Lavx2.memcmp_avx2_5
    vmovdqu ymm0, ymmword ptr [rsi]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rdi]
    vpmovmskb eax, ymm0
    bzhi eax, eax, r8d
    inc eax
.Lavx2.memcmp_avx2_1:
    tzcnt rcx, rax
.Lavx2.memcmp_avx2_2:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    vzeroupper
    ret
.Lavx2.memcmp_avx2_3:
    test rdx, rdx
    je .Lavx2.memcmp_avx2_7
    vmovdqu ymm0, ymmword ptr [rdi]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi]
    vpmovmskb eax, ymm0
    not eax
    cmp rdx, 64
    ja .Lavx2.memcmp_avx2_8
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 32]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + rdx - 32]
    vpmovmskb ecx, ymm0
    not ecx
    add rdx, -32
.Lavx2.memcmp_avx2_4:
    shlx rcx, rcx, rdx
    or rax, rcx
    bts rax, r8
    jmp .Lavx2.memcmp_avx2_1
.Lavx2.memcmp_avx2_5:
    cmp rdx, 16
    ja .Lavx2.memcmp_avx2_9
    xor ecx, ecx
    cmp eax, 4080
    jbe .Lavx2.memcmp_avx2_10
    .balign 32
.Lavx2.memcmp_avx2_6:
    movzx eax, byte ptr [rsi + rcx]
    cmp al, byte ptr [rdi + rcx]
    jne .Lavx2.memcmp_avx2_12
    inc rcx
    cmp rcx, rdx
    jb .Lavx2.memcmp_avx2_6
    xor eax, eax
    ret
.Lavx2.memcmp_avx2_7:
    xor eax, eax
    ret
.Lavx2.memcmp_avx2_8:
    vmovdqu ymm0, ymmword ptr [rdi + 32]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + 32]
    vpmovmskb ecx, ymm0
    not ecx
    shl rcx, 32
    lea rax, [rax + rcx]
    cmp rdx, 128
    ja .Lavx2.memcmp_avx2_13
    mov rcx, rax
    bts rcx, 63
    tzcnt r9, rcx
    lea r8, [rdx - 64]
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 64]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + rdx - 64]
    vpmovmskb ecx, ymm0
    not ecx
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 32]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + rdx - 32]
    vpmovmskb edx, ymm0
    not edx
    shl rdx, 32
    lea rcx, [rcx + rdx]
    bts rcx, 63
    tzcnt rcx, rcx
    lea rcx, [r8 + rcx]
    test rax, rax
    cmovne rcx, r9
    jmp .Lavx2.memcmp_avx2_2
.Lavx2.memcmp_avx2_9:
    vmovdqu xmm0, xmmword ptr [rdi]
    vpcmpeqb xmm0, xmm0, xmmword ptr [rsi]
    vpmovmskb eax, xmm0
    xor eax, 0xffff
    vmovdqu xmm0, xmmword ptr [rdi + rdx - 16]
    vpcmpeqb xmm0, xmm0, xmmword ptr [rsi + rdx - 16]
    vpmovmskb ecx, xmm0
    xor ecx, 0xffff
    add rdx, -16
    jmp .Lavx2.memcmp_avx2_4
.Lavx2.memcmp_avx2_10:
    vmovdqu xmm0, xmmword ptr [rdi]
    vpcmpeqb xmm0, xmm0, xmmword ptr [rsi]
    vpmovmskb eax, xmm0
    xor eax, 0xffff
    bts rax, r8
    tzcnt rcx, rax
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
.Lavx2.memcmp_avx2_11:
    sub eax, ecx
    ret
.Lavx2.memcmp_avx2_12:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    jmp .Lavx2.memcmp_avx2_11
.Lavx2.memcmp_avx2_13:
    test rax, rax
    jne .Lavx2.memcmp_avx2_1
    jmp cmp_loop_avx2
.size avx2.memcmp_avx2, . - avx2.memcmp_avx2

.subsection 52
.balign 64, 0xcc
.space 32, 0xcc
.type avx2_jcc.memcmp_avx2_jcc, @function
avx2_jcc.memcmp_avx2_jcc:
    lea r8, [rdx - 1]
    cmp r8, 32
    jae .Lavx2_jcc.memcmp_avx2_jcc_3
    mov eax, edi
    mov ecx, esi
    and eax, 4095
    and ecx, 4095
    cmp eax, ecx
    cmovb eax, ecx
    .balign 32
    cmp eax, 4064
    ja .Lavx2_jcc.memcmp_avx2_jcc_5
    vmovdqu ymm0, ymmword ptr [rsi]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rdi]
    vpmovmskb eax, ymm0
    bzhi eax, eax, r8d
    inc eax
.Lavx2_jcc.memcmp_avx2_jcc_1:
    tzcnt rcx, rax
.Lavx2_jcc.memcmp_avx2_jcc_2:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    vzeroupper
    ret
.Lavx2_jcc.memcmp_avx2_jcc_3:
    .balign 32
    test rdx, rdx
    je .Lavx2_jcc.memcmp_avx2_jcc_7
    vmovdqu ymm0, ymmword ptr [rdi]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi]
    vpmovmskb eax, ymm0
    not eax
    cmp rdx, 64
    ja .Lavx2_jcc.memcmp_avx2_jcc_8
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 32]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + rdx - 32]
    vpmovmskb ecx, ymm0
    not ecx
    add rdx, -32
.Lavx2_jcc.memcmp_avx2_jcc_4:
    shlx rcx, rcx, rdx
    or rax, rcx
    bts rax, r8
    jmp .Lavx2_jcc.memcmp_avx2_jcc_1
.Lavx2_jcc.memcmp_avx2_jcc_5:
    .balign 32
    cmp rdx, 16
    ja .Lavx2_jcc.memcmp_avx2_jcc_9
    xor ecx, ecx
    cmp eax, 4080
    jbe .Lavx2_jcc.memcmp_avx2_jcc_10
    .balign 32
.Lavx2_jcc.memcmp_avx2_jcc_6:
    movzx eax, byte ptr [rsi + rcx]
    cmp al, byte ptr [rdi + rcx]
    jne .Lavx2_jcc.memcmp_avx2_jcc_12
    inc rcx
    cmp rcx, rdx
    jb .Lavx2_jcc.memcmp_avx2_jcc_6
    xor eax, eax
    ret
.Lavx2_jcc.memcmp_avx2_jcc_7:
    xor eax, eax
    ret
.Lavx2_jcc.memcmp_avx2_jcc_8:
    vmovdqu ymm0, ymmword ptr [rdi + 32]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + 32]
    vpmovmskb ecx, ymm0
    not ecx
    shl rcx, 32
    lea rax, [rax + rcx]
    .balign 32
    cmp rdx, 128
    ja .Lavx2_jcc.memcmp_avx2_jcc_13
    mov rcx, rax
    bts rcx, 63
    tzcnt r9, rcx
    lea r8, [rdx - 64]
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 64]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + rdx - 64]
    vpmovmskb ecx, ymm0
    not ecx
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 32]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + rdx - 32]
    vpmovmskb edx, ymm0
    not edx
    shl rdx, 32
    lea rcx, [rcx + rdx]
    bts rcx, 63
    tzcnt rcx, rcx
    lea rcx, [r8 + rcx]
    test rax, rax
    cmovne rcx, r9
    .balign 32
    jmp .Lavx2_jcc.memcmp_avx2_jcc_2
.Lavx2_jcc.memcmp_avx2_jcc_9:
    vmovdqu xmm0, xmmword ptr [rdi]
    vpcmpeqb xmm0, xmm0, xmmword ptr [rsi]
    vpmovmskb eax, xmm0
    xor eax, 0xffff
    vmovdqu xmm0, xmmword ptr [rdi + rdx - 16]
    vpcmpeqb xmm0, xmm0, xmmword ptr [rsi + rdx - 16]
    vpmovmskb ecx, xmm0
    xor ecx, 0xffff
    add rdx, -16
    jmp .Lavx2_jcc.memcmp_avx2_jcc_4
.Lavx2_jcc.memcmp_avx2_jcc_10:
    vmovdqu xmm0, xmmword ptr [rdi]
    vpcmpeqb xmm0, xmm0, xmmword ptr [rsi]
    vpmovmskb eax, xmm0
    xor eax, 0xffff
    bts rax, r8
    tzcnt rcx, rax
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
.Lavx2_jcc.memcmp_avx2_jcc_11:
    sub eax, ecx
    ret
.Lavx2_jcc.memcmp_avx2_jcc_12:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    jmp .Lavx2_jcc.memcmp_avx2_jcc_11
.Lavx2_jcc.memcmp_avx2_jcc_13:
    test rax, rax
    jne .Lavx2_jcc.memcmp_avx2_jcc_1
    jmp jcc.cmp_loop_avx2
.size avx2_jcc.memcmp_avx2_jcc, . - avx2_jcc.memcmp_avx2_jcc

.subsection 64
.balign 64, 0xcc
.space 32, 0xcc
.type evex.memcmp_evex512, @function
evex.memcmp_evex512:
    cmp rdx, 64
    ja .Levex.memcmp_evex512_2
    test rdx, rdx
    {disp32} je .Levex.memcmp_evex512_3
    mov rax, -1
    bzhi rax, rax, rdx
    kmovq k1, rax
    vmovdqu8 zmm16{k1}{z}, zmmword ptr [rsi]
    vpcmpnequb k0{k1}, zmm16, zmmword ptr [rdi]
    kmovq rax, k0
    lea rcx, [rdx - 1]
    bts rax, rcx
.Levex.memcmp_evex512_0:
    tzcnt rcx, rax
.Levex.memcmp_evex512_1:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    ret
.Levex.memcmp_evex512_2:
    vmovdqu64 zmm16, zmmword ptr [rdi]
    vpcmpnequb k0, zmm16, zmmword ptr [rsi]
    kmovq rax, k0
    cmp rdx, 128
    ja .Levex.memcmp_evex512_4
    mov rcx, rax
    bts rcx, 63
    tzcnt r8, rcx
    lea rcx, [rdx - 64]
    vmovdqu64 zmm16, zmmword ptr [rdi + rdx - 64]
    vpcmpnequb k0, zmm16, zmmword ptr [rsi + rdx - 64]
    kmovq rdx, k0
    bts rdx, 63
    tzcnt rdx, rdx
    lea rcx, [rcx + rdx]
    test rax, rax
    cmovne rcx, r8
    jmp .Levex.memcmp_evex512_1
.Levex.memcmp_evex512_3:
    xor eax, eax
    ret
.Levex.memcmp_evex512_4:
    test rax, rax
    jne .Levex.memcmp_evex512_0
    jmp cmp_loop_evex512
.size evex.memcmp_evex512, . - evex.memcmp_evex512

.subsection 76
.balign 64, 0xcc
.space 32, 0xcc
.type evex_jcc.memcmp_evex512_jcc, @function
evex_jcc.memcmp_evex512_jcc:
    cmp rdx, 64
    ja .Levex_jcc.memcmp_evex512_jcc_2
    test rdx, rdx
    je .Levex_jcc.memcmp_evex512_jcc_3
    mov rax, -1
    bzhi rax, rax, rdx
    kmovq k1, rax
    vmovdqu8 zmm16{k1}{z}, zmmword ptr [rsi]
    vpcmpnequb k0{k1}, zmm16, zmmword ptr [rdi]
    kmovq rax, k0
    lea rcx, [rdx - 1]
    bts rax, rcx
.Levex_jcc.memcmp_evex512_jcc_0:
    tzcnt rcx, rax
.Levex_jcc.memcmp_evex512_jcc_1:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    ret
.Levex_jcc.memcmp_evex512_jcc_2:
    vmovdqu64 zmm16, zmmword ptr [rdi]
    vpcmpnequb k0, zmm16, zmmword ptr [rsi]
    kmovq rax, k0
    .balign 32
    cmp rdx, 128
    ja .Levex_jcc.memcmp_evex512_jcc_4
    mov rcx, rax
    bts rcx, 63
    tzcnt r8, rcx
    lea rcx, [rdx - 64]
    vmovdqu64 zmm16, zmmword ptr [rdi + rdx - 64]
    vpcmpnequb k0, zmm16, zmmword ptr [rsi + rdx - 64]
    kmovq rdx, k0
    bts rdx, 63
    tzcnt rdx, rdx
    lea rcx, [rcx + rdx]
    test rax, rax
    cmovne rcx, r8
    jmp .Levex_jcc.memcmp_evex512_jcc_1
.Levex_jcc.memcmp_evex512_jcc_3:
    xor eax, eax
    ret
.Levex_jcc.memcmp_evex512_jcc_4:
    test rax, rax
    jne .Levex_jcc.memcmp_evex512_jcc_0
    jmp jcc.cmp_loop_evex512
.size evex_jcc.memcmp_evex512_jcc, . - evex_jcc.memcmp_evex512_jcc

.subsection 88
.balign 64, 0xcc
.space 32, 0xcc
.type evex512.memcmp_evex512, @function
evex512.memcmp_evex512:
    cmp rdx, 64
    ja .Levex512.memcmp_evex512_2
    test rdx, rdx
    {disp32} je .Levex512.memcmp_evex512_3
    mov rax, -1
    bzhi rax, rax, rdx
    kmovq k1, rax
    vmovdqu8 zmm16{k1}{z}, zmmword ptr [rsi]
    vpcmpnequb k0{k1}, zmm16, zmmword ptr [rdi]
    kmovq rax, k0
    lea rcx, [rdx - 1]
    bts rax, rcx
.Levex512.memcmp_evex512_0:
    tzcnt rcx, rax
.Levex512.memcmp_evex512_1:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    ret
.Levex512.memcmp_evex512_2:
    vmovdqu64 zmm16, zmmword ptr [rdi]
    vpcmpnequb k0, zmm16, zmmword ptr [rsi]
    kmovq rax, k0
    cmp rdx, 128
    ja .Levex512.memcmp_evex512_4
    mov rcx, rax
    bts rcx, 63
    tzcnt r8, rcx
    lea rcx, [rdx - 64]
    vmovdqu64 zmm16, zmmword ptr [rdi + rdx - 64]
    vpcmpnequb k0, zmm16, zmmword ptr [rsi + rdx - 64]
    kmovq rdx, k0
    bts rdx, 63
    tzcnt rdx, rdx
    lea rcx, [rcx + rdx]
    test rax, rax
    cmovne rcx, r8
    jmp .Levex512.memcmp_evex512_1
.Levex512.memcmp_evex512_3:
    xor eax, eax
    ret
.Levex512.memcmp_evex512_4:
    test rax, rax
    jne .Levex512.memcmp_evex512_0
    jmp cmp_loop_evex512
.size evex512.memcmp_evex512, . - evex512.memcmp_evex512

.subsection 97
.balign 64, 0xcc
.type cmp_loop_sse2, @function
cmp_loop_sse2:
    xor ecx, ecx
    jmp .Lcmp_loop_sse2_1
    .balign 16
.Lcmp_loop_sse2_0:
    movdqu xmm1, xmmword ptr [rdi + rcx]
    movdqu xmm0, xmmword ptr [rsi + rcx]
    pcmpeqb xmm1, xmm0
    pmovmskb eax, xmm1
    xor eax, 0xffff
    jne .Lcmp_loop_sse2_2
    mov rcx, r8
.Lcmp_loop_sse2_1:
    lea r8, [rcx + 16]
    cmp r8, rdx
    jb .Lcmp_loop_sse2_0
    movdqu xmm1, xmmword ptr [rdi + rdx - 16]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    pcmpeqb xmm1, xmm0
    pmovmskb eax, xmm1
    xor eax, 0xffff
    lea rcx, [rdx - 16]
    je .Lcmp_loop_sse2_3
.Lcmp_loop_sse2_2:
    tzcnt edx, eax
    lea rax, [rdi + rcx]
    movzx eax, byte ptr [rax + rdx]
    lea rcx, [rsi + rcx]
    movzx ecx, byte ptr [rcx + rdx]
    sub eax, ecx
    ret
.Lcmp_loop_sse2_3:
    xor eax, eax
    ret
.size cmp_loop_sse2, . - cmp_loop_sse2

.subsection 121
.balign 64, 0xcc
.space 32, 0xcc
.type cmp_loop_avx2, @function
cmp_loop_avx2:
    cmp rdx, 256
    ja .Lcmp_loop_avx2_2
    vmovdqu ymm0, ymmword ptr [rdi + 64]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + 64]
    vpmovmskb eax, ymm0
    inc eax
    je .Lcmp_loop_avx2_7
    tzcnt eax, eax
    lea rdx, [rax + 64]
.Lcmp_loop_avx2_0:
    mov rcx, rsi
    mov r11, rdi
.Lcmp_loop_avx2_1:
    movzx eax, byte ptr [r11 + rdx]
    movzx ecx, byte ptr [rcx + rdx]
    sub eax, ecx
    vzeroupper
    ret
.Lcmp_loop_avx2_2:
    mov ecx, edi
    and ecx, 31
    mov eax, 64
    sub rax, rcx
    lea r8, [rdi + rax]
    lea rcx, [rdi + rdx]
    lea r10, [rcx - 128]
    lea rax, [rsi + rax]
    mov r11, r8
    mov rcx, rax
    cmp r8, r10
    jae .Lcmp_loop_avx2_4
    .balign 16
.Lcmp_loop_avx2_3:
    vmovdqa ymm0, ymmword ptr [r8]
    vpcmpeqb ymm4, ymm0, ymmword ptr [rax]
    vmovdqa ymm0, ymmword ptr [r8 + 32]
    vpcmpeqb ymm3, ymm0, ymmword ptr [rax + 32]
    vmovdqa ymm0, ymmword ptr [r8 + 64]
    vpcmpeqb ymm2, ymm0, ymmword ptr [rax + 64]
    vmovdqa ymm0, ymmword ptr [r8 + 96]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rax + 96]
    vpand ymm1, ymm4, ymm3
    vpand ymm0, ymm2, ymm0
    vpand ymm0, ymm1, ymm0
    vpmovmskb r9d, ymm0
    inc r9d
    jne .Lcmp_loop_avx2_8
    sub r8, -128
    sub rax, -128
    mov r11, r8
    mov rcx, rax
    cmp r8, r10
    jb .Lcmp_loop_avx2_3
.Lcmp_loop_avx2_4:
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 128]
    vpcmpeqb ymm4, ymm0, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 96]
    vpcmpeqb ymm3, ymm0, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 64]
    vpcmpeqb ymm2, ymm0, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 32]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + rdx - 32]
    vpand ymm1, ymm4, ymm3
    vpand ymm0, ymm2, ymm0
    vpand ymm0, ymm1, ymm0
    vpmovmskb r9d, ymm0
    inc r9d
    lea r8, [rdx - 128]
    je .Lcmp_loop_avx2_9
    vpmovmskb eax, ymm4
    inc eax
    je .Lcmp_loop_avx2_10
.Lcmp_loop_avx2_5:
    mov r9d, eax
.Lcmp_loop_avx2_6:
    tzcnt eax, r9d
    lea rdx, [r8 + rax]
    jmp .Lcmp_loop_avx2_0
.Lcmp_loop_avx2_7:
    vmovdqu ymm0, ymmword ptr [rdi + 96]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + 96]
    vpmovmskb eax, ymm0
    inc eax
    je .Lcmp_loop_avx2_4
    tzcnt eax, eax
    lea rdx, [rax + 96]
    mov rcx, rsi
    mov r11, rdi
    jmp .Lcmp_loop_avx2_1
.Lcmp_loop_avx2_8:
    vpmovmskb eax, ymm4
    inc eax
    je .Lcmp_loop_avx2_11
    tzcnt edx, eax
    jmp .Lcmp_loop_avx2_1
.Lcmp_loop_avx2_9:
    xor eax, eax
    vzeroupper
    ret
.Lcmp_loop_avx2_10:
    vpmovmskb eax, ymm3
    inc eax
    lea r8, [rdx - 96]
    jne .Lcmp_loop_avx2_5
    vpmovmskb ecx, ymm2
    inc ecx
    lea rax, [rdx - 64]
    lea r8, [rdx - 32]
    cmovne r8, rax
    cmovne r9d, ecx
    jmp .Lcmp_loop_avx2_6
.Lcmp_loop_avx2_11:
    vpmovmskb eax, ymm3
    inc eax
    je .Lcmp_loop_avx2_12
    tzcnt eax, eax
    lea rdx, [rax + 32]
    jmp .Lcmp_loop_avx2_1
.Lcmp_loop_avx2_12:
    vpmovmskb eax, ymm2
    inc eax
    je .Lcmp_loop_avx2_13
    tzcnt eax, eax
    lea rdx, [rax + 64]
    jmp .Lcmp_loop_avx2_1
.Lcmp_loop_avx2_13:
    tzcnt eax, r9d
    lea rdx, [rax + 96]
    jmp .Lcmp_loop_avx2_1
.size cmp_loop_avx2, . - cmp_loop_avx2

.subsection 146
.balign 64, 0xcc
.type cmp_loop_evex512, @function
cmp_loop_evex512:
    cmp rdx, 256
    ja .Lcmp_loop_evex512_1
    vmovdqu64 zmm16, zmmword ptr [rdi + 64]
    vpcmpnequb k0, zmm16, zmmword ptr [rsi + 64]
    kmovq rax, k0
    test rax, rax
    je .Lcmp_loop_evex512_5
    tzcnt rax, rax
    lea rcx, [rax + 64]
.Lcmp_loop_evex512_0:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    ret
.Lcmp_loop_evex512_1:
    mov eax, edi
    and eax, 63
    mov ecx, 64
    sub rcx, rax
    lea rax, [rdx - 256]
    cmp rcx, rax
    jae .Lcmp_loop_evex512_3
    .balign 64
.Lcmp_loop_evex512_2:
    vmovdqu64 zmm16, zmmword ptr [rsi + rcx]
    vpxord zmm20, zmm16, zmmword ptr [rdi + rcx]
    vmovdqu64 zmm16, zmmword ptr [rsi + rcx + 64]
    vpxord zmm19, zmm16, zmmword ptr [rdi + rcx + 64]
    vmovdqu64 zmm16, zmmword ptr [rsi + rcx + 128]
    vpxord zmm18, zmm16, zmmword ptr [rdi + rcx + 128]
    vmovdqu64 zmm16, zmmword ptr [rsi + rcx + 192]
    vpxord zmm17, zmm16, zmmword ptr [rdi + rcx + 192]
    vpord zmm16, zmm18, zmm17
    vpternlogd zmm16, zmm19, zmm20, 254
    vptestmb k0, zmm16, zmm16
    kortestq k0, k0
    jne .Lcmp_loop_evex512_7
    add rcx, 256
    cmp rcx, rax
    jb .Lcmp_loop_evex512_2
.Lcmp_loop_evex512_3:
    vmovdqu64 zmm16, zmmword ptr [rsi + rax]
    vpxord zmm20, zmm16, zmmword ptr [rdi + rax]
    vmovdqu64 zmm16, zmmword ptr [rsi + rax + 64]
    vpxord zmm19, zmm16, zmmword ptr [rdi + rax + 64]
    vmovdqu64 zmm16, zmmword ptr [rsi + rax + 128]
    vpxord zmm18, zmm16, zmmword ptr [rdi + rax + 128]
    vmovdqu64 zmm16, zmmword ptr [rsi + rax + 192]
    vpxord zmm17, zmm16, zmmword ptr [rdi + rax + 192]
    vpord zmm16, zmm18, zmm17
    vpternlogd zmm16, zmm19, zmm20, 254
    vptestmb k0, zmm16, zmm16
    kortestq k0, k0
    je .Lcmp_loop_evex512_9
    vptestmb k0, zmm20, zmm20
    kmovq rcx, k0
    test rcx, rcx
    je .Lcmp_loop_evex512_10
    tzcnt rdx, rcx
.Lcmp_loop_evex512_4:
    lea rcx, [rax + rdx]
    jmp .Lcmp_loop_evex512_0
.Lcmp_loop_evex512_5:
    vmovdqu64 zmm16, zmmword ptr [rdi + rdx - 128]
    vpcmpnequb k0, zmm16, zmmword ptr [rsi + rdx - 128]
    kmovq rcx, k0
    lea rax, [rdx - 128]
    test rcx, rcx
    je .Lcmp_loop_evex512_11
.Lcmp_loop_evex512_6:
    tzcnt rdx, rcx
    jmp .Lcmp_loop_evex512_4
.Lcmp_loop_evex512_7:
    vptestmb k0, zmm20, zmm20
    kmovq rax, k0
    test rax, rax
    je .Lcmp_loop_evex512_12
    tzcnt rdx, rax
.Lcmp_loop_evex512_8:
    mov rax, rcx
    jmp .Lcmp_loop_evex512_4
.Lcmp_loop_evex512_9:
    xor eax, eax
    ret
.Lcmp_loop_evex512_10:
    vptestmb k0, zmm19, zmm19
    kmovq rcx, k0
    test rcx, rcx
    je .Lcmp_loop_evex512_13
    tzcnt rcx, rcx
    lea rdx, [rcx + 64]
    jmp .Lcmp_loop_evex512_4
.Lcmp_loop_evex512_11:
    vmovdqu64 zmm16, zmmword ptr [rdi + rdx - 64]
    vpcmpnequb k0, zmm16, zmmword ptr [rsi + rdx - 64]
    kmovq rcx, k0
    lea rax, [rdx - 64]
    test rcx, rcx
    jne .Lcmp_loop_evex512_6
    xor eax, eax
    ret
.Lcmp_loop_evex512_12:
    vptestmb k0, zmm19, zmm19
    kmovq rax, k0
    test rax, rax
    je .Lcmp_loop_evex512_14
    tzcnt rax, rax
    lea rdx, [rax + 64]
    jmp .Lcmp_loop_evex512_8
.Lcmp_loop_evex512_13:
    vptestmb k0, zmm18, zmm18
    kmovq rcx, k0
    test rcx, rcx
    je .Lcmp_loop_evex512_15
    tzcnt rcx, rcx
    lea rdx, [rcx + 128]
    jmp .Lcmp_loop_evex512_4
.Lcmp_loop_evex512_14:
    vptestmb k0, zmm18, zmm18
    kmovq rax, k0
    test rax, rax
    je .Lcmp_loop_evex512_16
    tzcnt rax, rax
    lea rdx, [rax + 128]
    jmp .Lcmp_loop_evex512_8
.Lcmp_loop_evex512_15:
    vptestmb k0, zmm17, zmm17
    kmovq rcx, k0
    tzcnt rcx, rcx
    lea rdx, [rcx + 192]
    jmp .Lcmp_loop_evex512_4
.Lcmp_loop_evex512_16:
    vptestmb k0, zmm17, zmm17
    kmovq rax, k0
    tzcnt rax, rax
    lea rdx, [rax + 192]
    jmp .Lcmp_loop_evex512_8
.size cmp_loop_evex512, . - cmp_loop_evex512

.subsection 163
.balign 64, 0xcc
.space 32, 0xcc
.type jcc.cmp_loop_avx2, @function
jcc.cmp_loop_avx2:
    cmp rdx, 256
    ja .Ljcc.cmp_loop_avx2_2
    vmovdqu ymm0, ymmword ptr [rdi + 64]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + 64]
    vpmovmskb eax, ymm0
    inc eax
    je .Ljcc.cmp_loop_avx2_7
    tzcnt eax, eax
    lea rdx, [rax + 64]
.Ljcc.cmp_loop_avx2_0:
    mov rcx, rsi
    mov r11, rdi
.Ljcc.cmp_loop_avx2_1:
    movzx eax, byte ptr [r11 + rdx]
    movzx ecx, byte ptr [rcx + rdx]
    sub eax, ecx
    vzeroupper
    ret
.Ljcc.cmp_loop_avx2_2:
    mov ecx, edi
    and ecx, 31
    mov eax, 64
    sub rax, rcx
    lea r8, [rdi + rax]
    lea rcx, [rdi + rdx]
    lea r10, [rcx - 128]
    lea rax, [rsi + rax]
    mov r11, r8
    mov rcx, rax
    .balign 32
    cmp r8, r10
    jae .Ljcc.cmp_loop_avx2_4
    .balign 16
.Ljcc.cmp_loop_avx2_3:
    vmovdqa ymm0, ymmword ptr [r8]
    vpcmpeqb ymm4, ymm0, ymmword ptr [rax]
    vmovdqa ymm0, ymmword ptr [r8 + 32]
    vpcmpeqb ymm3, ymm0, ymmword ptr [rax + 32]
    vmovdqa ymm0, ymmword ptr [r8 + 64]
    vpcmpeqb ymm2, ymm0, ymmword ptr [rax + 64]
    vmovdqa ymm0, ymmword ptr [r8 + 96]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rax + 96]
    vpand ymm1, ymm4, ymm3
    vpand ymm0, ymm2, ymm0
    vpand ymm0, ymm1, ymm0
    vpmovmskb r9d, ymm0
    inc r9d
    jne .Ljcc.cmp_loop_avx2_8
    sub r8, -128
    sub rax, -128
    mov r11, r8
    mov rcx, rax
    cmp r8, r10
    jb .Ljcc.cmp_loop_avx2_3
.Ljcc.cmp_loop_avx2_4:
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 128]
    vpcmpeqb ymm4, ymm0, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 96]
    vpcmpeqb ymm3, ymm0, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 64]
    vpcmpeqb ymm2, ymm0, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rdi + rdx - 32]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + rdx - 32]
    vpand ymm1, ymm4, ymm3
    vpand ymm0, ymm2, ymm0
    vpand ymm0, ymm1, ymm0
    vpmovmskb r9d, ymm0
    inc r9d
    lea r8, [rdx - 128]
    je .Ljcc.cmp_loop_avx2_9
    vpmovmskb eax, ymm4
    inc eax
    je .Ljcc.cmp_loop_avx2_10
.Ljcc.cmp_loop_avx2_5:
    mov r9d, eax
.Ljcc.cmp_loop_avx2_6:
    tzcnt eax, r9d
    lea rdx, [r8 + rax]
    jmp .Ljcc.cmp_loop_avx2_0
.Ljcc.cmp_loop_avx2_7:
    vmovdqu ymm0, ymmword ptr [rdi + 96]
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi + 96]
    vpmovmskb eax, ymm0
    inc eax
    je .Ljcc.cmp_loop_avx2_4
    tzcnt eax, eax
    lea rdx, [rax + 96]
    mov rcx, rsi
    mov r11, rdi
    jmp .Ljcc.cmp_loop_avx2_1
.Ljcc.cmp_loop_avx2_8:
    vpmovmskb eax, ymm4
    inc eax
    je .Ljcc.cmp_loop_avx2_11
    tzcnt edx, eax
    jmp .Ljcc.cmp_loop_avx2_1
.Ljcc.cmp_loop_avx2_9:
    xor eax, eax
    vzeroupper
    ret
.Ljcc.cmp_loop_avx2_10:
    vpmovmskb eax, ymm3
    inc eax
    lea r8, [rdx - 96]
    jne .Ljcc.cmp_loop_avx2_5
    vpmovmskb ecx, ymm2
    inc ecx
    lea rax, [rdx - 64]
    lea r8, [rdx - 32]
    cmovne r8, rax
    cmovne r9d, ecx
    jmp .Ljcc.cmp_loop_avx2_6
.Ljcc.cmp_loop_avx2_11:
    vpmovmskb eax, ymm3
    inc eax
    je .Ljcc.cmp_loop_avx2_12
    tzcnt eax, eax
    lea rdx, [rax + 32]
    jmp .Ljcc.cmp_loop_avx2_1
.Ljcc.cmp_loop_avx2_12:
    vpmovmskb eax, ymm2
    inc eax
    je .Ljcc.cmp_loop_avx2_13
    tzcnt eax, eax
    lea rdx, [rax + 64]
    jmp .Ljcc.cmp_loop_avx2_1
.Ljcc.cmp_loop_avx2_13:
    tzcnt eax, r9d
    lea rdx, [rax + 96]
    .balign 32
    jmp .Ljcc.cmp_loop_avx2_1
.size jcc.cmp_loop_avx2, . - jcc.cmp_loop_avx2

.subsection 164
.balign 64, 0xcc
.type jcc.cmp_loop_evex512, @function
jcc.cmp_loop_evex512:
    cmp rdx, 256
    ja .Ljcc.cmp_loop_evex512_1
    vmovdqu64 zmm16, zmmword ptr [rdi + 64]
    vpcmpnequb k0, zmm16, zmmword ptr [rsi + 64]
    kmovq rax, k0
    .balign 32
    test rax, rax
    je .Ljcc.cmp_loop_evex512_5
    tzcnt rax, rax
    lea rcx, [rax + 64]
.Ljcc.cmp_loop_evex512_0:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    ret
.Ljcc.cmp_loop_evex512_1:
    mov ecx, edi
    and ecx, 63
    mov eax, 64
    sub rax, rcx
    jmp .Ljcc.cmp_loop_evex512_3
    .balign 16
.Ljcc.cmp_loop_evex512_2:
    vmovdqa64 zmm16, zmmword ptr [rdi + rax]
    vpxord zmm20, zmm16, zmmword ptr [rsi + rax]
    vmovdqa64 zmm16, zmmword ptr [rdi + rax + 64]
    vpxord zmm19, zmm16, zmmword ptr [rsi + rax + 64]
    vmovdqa64 zmm16, zmmword ptr [rdi + rax + 128]
    vpxord zmm18, zmm16, zmmword ptr [rsi + rax + 128]
    vmovdqa64 zmm16, zmmword ptr [rdi + rax + 192]
    vpxord zmm17, zmm16, zmmword ptr [rsi + rax + 192]
    vpord zmm16, zmm18, zmm17
    vpternlogd zmm16, zmm19, zmm20, 254
    vptestmb k0, zmm16, zmm16
    kortestq k0, k0
    jne .Ljcc.cmp_loop_evex512_7
    mov rax, rcx
.Ljcc.cmp_loop_evex512_3:
    lea rcx, [rax + 256]
    cmp rcx, rdx
    jb .Ljcc.cmp_loop_evex512_2
    vmovdqu64 zmm16, zmmword ptr [rdi + rdx - 256]
    vpxord zmm20, zmm16, zmmword ptr [rsi + rdx - 256]
    vmovdqu64 zmm16, zmmword ptr [rdi + rdx - 192]
    vpxord zmm19, zmm16, zmmword ptr [rsi + rdx - 192]
    vmovdqu64 zmm16, zmmword ptr [rdi + rdx - 128]
    vpxord zmm18, zmm16, zmmword ptr [rsi + rdx - 128]
    vmovdqu64 zmm16, zmmword ptr [rdi + rdx - 64]
    vpxord zmm17, zmm16, zmmword ptr [rsi + rdx - 64]
    vpord zmm16, zmm18, zmm17
    vpternlogd zmm16, zmm19, zmm20, 254
    vptestmb k0, zmm16, zmm16
    lea rax, [rdx - 256]
    kortestq k0, k0
    je .Ljcc.cmp_loop_evex512_8
    vptestmb k0, zmm20, zmm20
    kmovq rcx, k0
    test rcx, rcx
    je .Ljcc.cmp_loop_evex512_9
    tzcnt rcx, rcx
.Ljcc.cmp_loop_evex512_4:
    lea rcx, [rax + rcx]
    jmp .Ljcc.cmp_loop_evex512_0
.Ljcc.cmp_loop_evex512_5:
    vmovdqu64 zmm16, zmmword ptr [rdi + rdx - 128]
    vpcmpnequb k0, zmm16, zmmword ptr [rsi + rdx - 128]
    kmovq rcx, k0
    lea rax, [rdx - 128]
    test rcx, rcx
    je .Ljcc.cmp_loop_evex512_10
.Ljcc.cmp_loop_evex512_6:
    tzcnt rcx, rcx
    .balign 32
    jmp .Ljcc.cmp_loop_evex512_4
.Ljcc.cmp_loop_evex512_7:
    vptestmb k0, zmm20, zmm20
    kmovq rcx, k0
    test rcx, rcx
    je .Ljcc.cmp_loop_evex512_11
    tzcnt rcx, rcx
    jmp .Ljcc.cmp_loop_evex512_4
.Ljcc.cmp_loop_evex512_8:
    xor eax, eax
    ret
.Ljcc.cmp_loop_evex512_9:
    vptestmb k0, zmm19, zmm19
    kmovq rcx, k0
    test rcx, rcx
    je .Ljcc.cmp_loop_evex512_12
    tzcnt rcx, rcx
    add rcx, 64
    jmp .Ljcc.cmp_loop_evex512_4
.Ljcc.cmp_loop_evex512_10:
    vmovdqu64 zmm16, zmmword ptr [rdi + rdx - 64]
    vpcmpnequb k0, zmm16, zmmword ptr [rsi + rdx - 64]
    kmovq rcx, k0
    lea rax, [rdx - 64]
    test rcx, rcx
    jne .Ljcc.cmp_loop_evex512_6
    xor eax, eax
    ret
.Ljcc.cmp_loop_evex512_11:
    vptestmb k0, zmm19, zmm19
    kmovq rcx, k0
    test rcx, rcx
    je .Ljcc.cmp_loop_evex512_13
    tzcnt rcx, rcx
    add rcx, 64
    jmp .Ljcc.cmp_loop_evex512_4
.Ljcc.cmp_loop_evex512_12:
    vptestmb k0, zmm18, zmm18
    kmovq rcx, k0
    test rcx, rcx
    je .Ljcc.cmp_loop_evex512_14
    tzcnt rcx, rcx
    sub rcx, -128
    jmp .Ljcc.cmp_loop_evex512_4
.Ljcc.cmp_loop_evex512_13:
    vptestmb k0, zmm18, zmm18
    kmovq rcx, k0
    test rcx, rcx
    je .Ljcc.cmp_loop_evex512_15
    tzcnt rcx, rcx
    sub rcx, -128
    jmp .Ljcc.cmp_loop_evex512_4
.Ljcc.cmp_loop_evex512_14:
    vptestmb k0, zmm17, zmm17
    kmovq rcx, k0
    tzcnt rcx, rcx
    add rcx, 192
    jmp .Ljcc.cmp_loop_evex512_4
.Ljcc.cmp_loop_evex512_15:
    vptestmb k0, zmm17, zmm17
    kmovq rcx, k0
    tzcnt rcx, rcx
    add rcx, 192
    jmp .Ljcc.cmp_loop_evex512_4
.size jcc.cmp_loop_evex512, . - jcc.cmp_loop_evex512
