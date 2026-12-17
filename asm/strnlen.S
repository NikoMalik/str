.subsection 11
.balign 64, 0xcc
.globl str_strnlen
.type str_strnlen, @function
str_strnlen:
.Llocal_str_strnlen:
    jmp qword ptr [rip + .Lslot_strnlen]
.size str_strnlen, . - str_strnlen

.subsection 23
.balign 64, 0xcc
.space 32, 0xcc
.type base.strnlen_sse2, @function
base.strnlen_sse2:
    test rsi, rsi
    je .Lbase.strnlen_sse2_2
    mov edx, edi
    and edx, 4095
    cmp edx, 4080
    ja .Lbase.strnlen_sse2_3
    pxor xmm2, xmm2
    movdqu xmm1, xmmword ptr [rdi]
    pcmpeqb xmm1, xmm2
    pmovmskb eax, xmm1
    test eax, eax
    je .Lbase.strnlen_sse2_4
.Lbase.strnlen_sse2_0:
    tzcnt ecx, eax
.Lbase.strnlen_sse2_1:
    mov rax, rsi
    cmp rcx, rsi
    cmovb rax, rcx
    ret
.Lbase.strnlen_sse2_2:
    xor eax, eax
    ret
.Lbase.strnlen_sse2_3:
    pxor xmm1, xmm1
    mov rax, rdi
    and rax, -16
    pcmpeqb xmm1, xmmword ptr [rax]
    pmovmskb eax, xmm1
    mov ecx, edi
    and ecx, 15
    shr eax, cl
    test eax, eax
    jne .Lbase.strnlen_sse2_0
    mov eax, 4096
    sub rax, rdx
    cmp rsi, rax
    ja .Lbase.strnlen_sse2_5
    mov rax, rsi
    ret
.Lbase.strnlen_sse2_4:
    cmp rsi, 16
    ja .Lbase.strnlen_sse2_5
    mov rax, rsi
    ret
.Lbase.strnlen_sse2_5:
    pxor xmm0, xmm0
    mov rax, rdi
    and rax, -16
    lea rcx, [rax + 16]
    pcmpeqb xmm0, xmmword ptr [rcx]
    pmovmskb eax, xmm0
    sub rcx, rdi
    test eax, eax
    je .Lbase.strnlen_sse2_6
    tzcnt eax, eax
    lea rcx, [rcx + rax]
    jmp .Lbase.strnlen_sse2_1
.Lbase.strnlen_sse2_6:
    lea rax, [rcx + 16]
    cmp rax, rsi
    jb .Lbase.strnlen_sse2_7
    mov rax, rsi
    ret
.Lbase.strnlen_sse2_7:
    mov rdx, rsi
    mov rsi, rdi
    jmp strnlen_large_sse2
.size base.strnlen_sse2, . - base.strnlen_sse2

.subsection 35
.balign 64, 0xcc
.space 32, 0xcc
.type sse42.strnlen_sse2, @function
sse42.strnlen_sse2:
    test rsi, rsi
    je .Lsse42.strnlen_sse2_2
    mov edx, edi
    and edx, 4095
    cmp edx, 4080
    ja .Lsse42.strnlen_sse2_3
    pxor xmm2, xmm2
    movdqu xmm1, xmmword ptr [rdi]
    pcmpeqb xmm1, xmm2
    pmovmskb eax, xmm1
    test eax, eax
    je .Lsse42.strnlen_sse2_4
.Lsse42.strnlen_sse2_0:
    tzcnt ecx, eax
.Lsse42.strnlen_sse2_1:
    mov rax, rsi
    cmp rcx, rsi
    cmovb rax, rcx
    ret
.Lsse42.strnlen_sse2_2:
    xor eax, eax
    ret
.Lsse42.strnlen_sse2_3:
    pxor xmm1, xmm1
    mov rax, rdi
    and rax, -16
    pcmpeqb xmm1, xmmword ptr [rax]
    pmovmskb eax, xmm1
    mov ecx, edi
    and ecx, 15
    shr eax, cl
    test eax, eax
    jne .Lsse42.strnlen_sse2_0
    mov eax, 4096
    sub rax, rdx
    cmp rsi, rax
    ja .Lsse42.strnlen_sse2_5
    mov rax, rsi
    ret
.Lsse42.strnlen_sse2_4:
    cmp rsi, 16
    ja .Lsse42.strnlen_sse2_5
    mov rax, rsi
    ret
.Lsse42.strnlen_sse2_5:
    pxor xmm0, xmm0
    mov rax, rdi
    and rax, -16
    lea rcx, [rax + 16]
    pcmpeqb xmm0, xmmword ptr [rcx]
    pmovmskb eax, xmm0
    sub rcx, rdi
    test eax, eax
    je .Lsse42.strnlen_sse2_6
    tzcnt eax, eax
    lea rcx, [rcx + rax]
    jmp .Lsse42.strnlen_sse2_1
.Lsse42.strnlen_sse2_6:
    lea rax, [rcx + 16]
    cmp rax, rsi
    jb .Lsse42.strnlen_sse2_7
    mov rax, rsi
    ret
.Lsse42.strnlen_sse2_7:
    mov rdx, rsi
    mov rsi, rdi
    jmp strnlen_large_sse2
.size sse42.strnlen_sse2, . - sse42.strnlen_sse2

.subsection 47
.type avx2.strnlen_avx2, @function
avx2.strnlen_avx2:
    test rsi, rsi
    je .Lavx2.strnlen_avx2_0
    mov eax, edi
    and eax, 4095
    cmp eax, 4064
    ja .Lavx2.strnlen_avx2_1
    vpxor xmm1, xmm1, xmm1
    vpcmpeqb ymm1, ymm1, ymmword ptr [rdi]
    vpmovmskb eax, ymm1
    cmp rsi, 32
    jae .Lavx2.strnlen_avx2_3
    bts rax, rsi
    tzcnt rax, rax
    vzeroupper
    ret
.Lavx2.strnlen_avx2_0:
    xor eax, eax
    ret
.Lavx2.strnlen_avx2_1:
    vpxor xmm2, xmm2, xmm2
    mov rcx, rdi
    and rcx, -32
    vpcmpeqb ymm1, ymm2, ymmword ptr [rcx]
    vpmovmskb ecx, ymm1
    shrx ecx, ecx, edi
    test ecx, ecx
    je .Lavx2.strnlen_avx2_4
    tzcnt ecx, ecx
.Lavx2.strnlen_avx2_2:
    mov rax, rsi
    cmp rcx, rsi
    cmovb rax, rcx
    vzeroupper
    ret
.Lavx2.strnlen_avx2_3:
    test eax, eax
    je .Lavx2.strnlen_avx2_6
    tzcnt eax, eax
    vzeroupper
    ret
.Lavx2.strnlen_avx2_4:
    mov r8d, 4096
    sub r8, rax
    cmp rsi, r8
    ja .Lavx2.strnlen_avx2_7
.Lavx2.strnlen_avx2_5:
    mov rax, rsi
    vzeroupper
    ret
.Lavx2.strnlen_avx2_6:
    cmp rsi, 32
    jne .Lavx2.strnlen_avx2_9
    mov eax, 32
    vzeroupper
    ret
.Lavx2.strnlen_avx2_7:
    vpcmpeqb ymm1, ymm2, ymmword ptr [rdi + r8]
    vpmovmskb ecx, ymm1
    test ecx, ecx
    {disp32} je .Lavx2.strnlen_avx2_11
.Lavx2.strnlen_avx2_8:
    tzcnt eax, ecx
    lea rcx, [r8 + rax]
    jmp .Lavx2.strnlen_avx2_2
.Lavx2.strnlen_avx2_9:
    mov rax, rdi
    and rax, -32
    add rax, 32
.Lavx2.strnlen_avx2_10:
    vpxor xmm0, xmm0, xmm0
    mov r8, rax
    sub r8, rdi
    mov rdx, rsi
    sub rdx, r8
    vpcmpeqb ymm1, ymm0, ymmword ptr [rax]
    vpmovmskb ecx, ymm1
    cmp rdx, 128
    jbe .Lavx2.strnlen_avx2_12
    test ecx, ecx
    jne .Lavx2.strnlen_avx2_13
    vpcmpeqb ymm1, ymm0, ymmword ptr [rax + 32]
    vpmovmskb ecx, ymm1
    test ecx, ecx
    jne .Lavx2.strnlen_avx2_14
    vpcmpeqb ymm1, ymm0, ymmword ptr [rax + 64]
    vpmovmskb ecx, ymm1
    test ecx, ecx
    jne .Lavx2.strnlen_avx2_15
    add rax, 96
    vpcmpeqb ymm0, ymm0, ymmword ptr [rax]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2.strnlen_avx2_13
    mov rdx, rsi
    mov rsi, rax
    vzeroupper
    jmp strnlen_large_avx2
.Lavx2.strnlen_avx2_11:
    mov ecx, 0x1020
    sub rcx, rax
    lea rax, [rdi + r8 + 32]
    cmp rsi, rcx
    jbe .Lavx2.strnlen_avx2_5
    {disp32} jmp .Lavx2.strnlen_avx2_10
.Lavx2.strnlen_avx2_12:
    test ecx, ecx
    jne .Lavx2.strnlen_avx2_8
    lea rcx, [r8 + 32]
    cmp rcx, rsi
    jae .Lavx2.strnlen_avx2_5
    lea r8, [rax + 32]
    vpcmpeqb ymm1, ymm0, ymmword ptr [r8]
    vpmovmskb ecx, ymm1
    sub r8, rdi
    test ecx, ecx
    jne .Lavx2.strnlen_avx2_8
    lea rcx, [r8 + 32]
    cmp rcx, rsi
    jae .Lavx2.strnlen_avx2_5
    lea r8, [rax + 64]
    vpcmpeqb ymm1, ymm0, ymmword ptr [r8]
    vpmovmskb ecx, ymm1
    sub r8, rdi
    test ecx, ecx
    jne .Lavx2.strnlen_avx2_8
    lea rcx, [r8 + 32]
    cmp rcx, rsi
    jae .Lavx2.strnlen_avx2_5
    lea r8, [rax + 96]
    vpcmpeqb ymm0, ymm0, ymmword ptr [r8]
    vpmovmskb ecx, ymm0
    sub r8, rdi
    test ecx, ecx
    je .Lavx2.strnlen_avx2_5
    jmp .Lavx2.strnlen_avx2_8
.Lavx2.strnlen_avx2_13:
    sub rax, rdi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
.Lavx2.strnlen_avx2_14:
    add rax, 32
    jmp .Lavx2.strnlen_avx2_13
.Lavx2.strnlen_avx2_15:
    add rax, 64
    jmp .Lavx2.strnlen_avx2_13
.size avx2.strnlen_avx2, . - avx2.strnlen_avx2

.subsection 59
.balign 64, 0xcc
.type avx2_jcc.strnlen_avx2_jcc, @function
avx2_jcc.strnlen_avx2_jcc:
    test rsi, rsi
    je .Lavx2_jcc.strnlen_avx2_jcc_0
    mov eax, edi
    and eax, 4095
    cmp eax, 4064
    ja .Lavx2_jcc.strnlen_avx2_jcc_1
    vpxor xmm1, xmm1, xmm1
    vpcmpeqb ymm1, ymm1, ymmword ptr [rdi]
    vpmovmskb eax, ymm1
    .balign 32
    cmp rsi, 32
    jae .Lavx2_jcc.strnlen_avx2_jcc_3
    bts rax, rsi
    tzcnt rax, rax
    vzeroupper
    ret
.Lavx2_jcc.strnlen_avx2_jcc_0:
    xor eax, eax
    ret
.Lavx2_jcc.strnlen_avx2_jcc_1:
    vpxor xmm2, xmm2, xmm2
    mov rcx, rdi
    and rcx, -32
    vpcmpeqb ymm1, ymm2, ymmword ptr [rcx]
    vpmovmskb ecx, ymm1
    shrx ecx, ecx, edi
    test ecx, ecx
    je .Lavx2_jcc.strnlen_avx2_jcc_4
    tzcnt ecx, ecx
.Lavx2_jcc.strnlen_avx2_jcc_2:
    mov rax, rsi
    cmp rcx, rsi
    cmovb rax, rcx
    vzeroupper
    ret
.Lavx2_jcc.strnlen_avx2_jcc_3:
    test eax, eax
    je .Lavx2_jcc.strnlen_avx2_jcc_6
    tzcnt eax, eax
    vzeroupper
    ret
.Lavx2_jcc.strnlen_avx2_jcc_4:
    mov r8d, 4096
    sub r8, rax
    cmp rsi, r8
    ja .Lavx2_jcc.strnlen_avx2_jcc_7
.Lavx2_jcc.strnlen_avx2_jcc_5:
    mov rax, rsi
    vzeroupper
    ret
.Lavx2_jcc.strnlen_avx2_jcc_6:
    cmp rsi, 32
    jne .Lavx2_jcc.strnlen_avx2_jcc_9
    mov eax, 32
    vzeroupper
    ret
.Lavx2_jcc.strnlen_avx2_jcc_7:
    vpcmpeqb ymm1, ymm2, ymmword ptr [rdi + r8]
    vpmovmskb ecx, ymm1
    .balign 32
    test ecx, ecx
    {disp32} je .Lavx2_jcc.strnlen_avx2_jcc_11
.Lavx2_jcc.strnlen_avx2_jcc_8:
    tzcnt eax, ecx
    lea rcx, [r8 + rax]
    jmp .Lavx2_jcc.strnlen_avx2_jcc_2
.Lavx2_jcc.strnlen_avx2_jcc_9:
    mov rax, rdi
    and rax, -32
    add rax, 32
.Lavx2_jcc.strnlen_avx2_jcc_10:
    vpxor xmm0, xmm0, xmm0
    mov r8, rax
    sub r8, rdi
    mov rdx, rsi
    sub rdx, r8
    vpcmpeqb ymm1, ymm0, ymmword ptr [rax]
    vpmovmskb ecx, ymm1
    cmp rdx, 128
    jbe .Lavx2_jcc.strnlen_avx2_jcc_12
    .balign 32
    test ecx, ecx
    jne .Lavx2_jcc.strnlen_avx2_jcc_13
    vpcmpeqb ymm1, ymm0, ymmword ptr [rax + 32]
    vpmovmskb ecx, ymm1
    test ecx, ecx
    jne .Lavx2_jcc.strnlen_avx2_jcc_14
    vpcmpeqb ymm1, ymm0, ymmword ptr [rax + 64]
    vpmovmskb ecx, ymm1
    test ecx, ecx
    jne .Lavx2_jcc.strnlen_avx2_jcc_15
    add rax, 96
    vpcmpeqb ymm0, ymm0, ymmword ptr [rax]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2_jcc.strnlen_avx2_jcc_13
    mov rdx, rsi
    mov rsi, rax
    vzeroupper
    jmp jcc.strnlen_large_avx2
.Lavx2_jcc.strnlen_avx2_jcc_11:
    mov ecx, 0x1020
    sub rcx, rax
    lea rax, [rdi + r8 + 32]
    .balign 32
    cmp rsi, rcx
    jbe .Lavx2_jcc.strnlen_avx2_jcc_5
    {disp32} jmp .Lavx2_jcc.strnlen_avx2_jcc_10
.Lavx2_jcc.strnlen_avx2_jcc_12:
    test ecx, ecx
    jne .Lavx2_jcc.strnlen_avx2_jcc_8
    lea rcx, [r8 + 32]
    .balign 32
    cmp rcx, rsi
    jae .Lavx2_jcc.strnlen_avx2_jcc_5
    lea r8, [rax + 32]
    vpcmpeqb ymm1, ymm0, ymmword ptr [r8]
    vpmovmskb ecx, ymm1
    sub r8, rdi
    .balign 32
    test ecx, ecx
    jne .Lavx2_jcc.strnlen_avx2_jcc_8
    lea rcx, [r8 + 32]
    cmp rcx, rsi
    jae .Lavx2_jcc.strnlen_avx2_jcc_5
    lea r8, [rax + 64]
    vpcmpeqb ymm1, ymm0, ymmword ptr [r8]
    vpmovmskb ecx, ymm1
    sub r8, rdi
    test ecx, ecx
    jne .Lavx2_jcc.strnlen_avx2_jcc_8
    lea rcx, [r8 + 32]
    cmp rcx, rsi
    jae .Lavx2_jcc.strnlen_avx2_jcc_5
    lea r8, [rax + 96]
    vpcmpeqb ymm0, ymm0, ymmword ptr [r8]
    vpmovmskb ecx, ymm0
    sub r8, rdi
    test ecx, ecx
    je .Lavx2_jcc.strnlen_avx2_jcc_5
    jmp .Lavx2_jcc.strnlen_avx2_jcc_8
.Lavx2_jcc.strnlen_avx2_jcc_13:
    sub rax, rdi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
.Lavx2_jcc.strnlen_avx2_jcc_14:
    add rax, 32
    jmp .Lavx2_jcc.strnlen_avx2_jcc_13
.Lavx2_jcc.strnlen_avx2_jcc_15:
    add rax, 64
    jmp .Lavx2_jcc.strnlen_avx2_jcc_13
.size avx2_jcc.strnlen_avx2_jcc, . - avx2_jcc.strnlen_avx2_jcc

.subsection 71
.balign 64, 0xcc
.type evex.strnlen_evex512, @function
evex.strnlen_evex512:
    test rsi, rsi
    je .Levex.strnlen_evex512_0
    mov eax, edi
    and eax, 4095
    cmp eax, 4032
    ja .Levex.strnlen_evex512_1
    vpxord xmm17, xmm17, xmm17
    vpcmpeqb k0, zmm17, zmmword ptr [rdi]
    kmovq rax, k0
    cmp rsi, 64
    jae .Levex.strnlen_evex512_3
    bts rax, rsi
    tzcnt rax, rax
    ret
.Levex.strnlen_evex512_0:
    xor eax, eax
    ret
.Levex.strnlen_evex512_1:
    vpxord xmm17, xmm17, xmm17
    mov rcx, rdi
    and rcx, -64
    vpcmpeqb k0, zmm17, zmmword ptr [rcx]
    kmovq rcx, k0
    shrx rcx, rcx, rdi
    test rcx, rcx
    je .Levex.strnlen_evex512_4
    tzcnt rcx, rcx
.Levex.strnlen_evex512_2:
    mov rax, rsi
    cmp rcx, rsi
    cmovb rax, rcx
    ret
.Levex.strnlen_evex512_3:
    test rax, rax
    je .Levex.strnlen_evex512_5
    tzcnt rax, rax
    ret
.Levex.strnlen_evex512_4:
    mov r8d, 4096
    sub r8, rax
    cmp rsi, r8
    ja .Levex.strnlen_evex512_6
    mov rax, rsi
    ret
.Levex.strnlen_evex512_5:
    cmp rsi, 64
    jne .Levex.strnlen_evex512_8
    mov eax, 64
    ret
.Levex.strnlen_evex512_6:
    vpcmpeqb k0, zmm17, zmmword ptr [rdi + r8]
    kmovq rcx, k0
    test rcx, rcx
    {disp32} je .Levex.strnlen_evex512_10
.Levex.strnlen_evex512_7:
    tzcnt rax, rcx
    lea rcx, [r8 + rax]
    jmp .Levex.strnlen_evex512_2
.Levex.strnlen_evex512_8:
    mov rax, rdi
    and rax, -64
    add rax, 64
.Levex.strnlen_evex512_9:
    mov r8, rax
    sub r8, rdi
    mov rdx, rsi
    sub rdx, r8
    vpcmpeqb k0, zmm17, zmmword ptr [rax]
    kmovq rcx, k0
    cmp rdx, 256
    jbe .Levex.strnlen_evex512_11
    test rcx, rcx
    jne .Levex.strnlen_evex512_12
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 64]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex.strnlen_evex512_13
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 128]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex.strnlen_evex512_14
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 192]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex.strnlen_evex512_15
    mov rdx, rsi
    lea rsi, [rax + 224]
    jmp strnlen_large_evex512
.Levex.strnlen_evex512_10:
    mov ecx, 0x1040
    sub rcx, rax
    lea rax, [rdi + r8 + 64]
    cmp rsi, rcx
    {disp32} ja .Levex.strnlen_evex512_9
    mov rax, rsi
    ret
.Levex.strnlen_evex512_11:
    test rcx, rcx
    jne .Levex.strnlen_evex512_7
    lea rcx, [r8 + 64]
    cmp rcx, rsi
    {disp32} jae .Levex.strnlen_evex512_16
    lea r8, [rax + 64]
    vpcmpeqb k0, zmm17, zmmword ptr [r8]
    kmovq rcx, k0
    sub r8, rdi
    test rcx, rcx
    jne .Levex.strnlen_evex512_7
    lea rcx, [r8 + 64]
    cmp rcx, rsi
    jae .Levex.strnlen_evex512_17
    lea r8, [rax + 128]
    vpcmpeqb k0, zmm17, zmmword ptr [r8]
    kmovq rcx, k0
    sub r8, rdi
    test rcx, rcx
    jne .Levex.strnlen_evex512_7
    lea rcx, [r8 + 64]
    cmp rcx, rsi
    jae .Levex.strnlen_evex512_18
    lea r8, [rax + 192]
    vpcmpeqb k0, zmm17, zmmword ptr [r8]
    kmovq rcx, k0
    sub r8, rdi
    test rcx, rcx
    jne .Levex.strnlen_evex512_7
    mov rax, rsi
    ret
.Levex.strnlen_evex512_12:
    sub rax, rdi
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    ret
.Levex.strnlen_evex512_13:
    add rax, 64
    jmp .Levex.strnlen_evex512_12
.Levex.strnlen_evex512_14:
    sub rax, -128
    jmp .Levex.strnlen_evex512_12
.Levex.strnlen_evex512_15:
    add rax, 192
    jmp .Levex.strnlen_evex512_12
.Levex.strnlen_evex512_16:
    mov rax, rsi
    ret
.Levex.strnlen_evex512_17:
    mov rax, rsi
    ret
.Levex.strnlen_evex512_18:
    mov rax, rsi
    ret
.size evex.strnlen_evex512, . - evex.strnlen_evex512

.subsection 83
.balign 64, 0xcc
.type evex_jcc.strnlen_evex512_jcc, @function
evex_jcc.strnlen_evex512_jcc:
    test rsi, rsi
    je .Levex_jcc.strnlen_evex512_jcc_0
    mov eax, edi
    and eax, 4095
    cmp eax, 4032
    ja .Levex_jcc.strnlen_evex512_jcc_1
    vpxord xmm17, xmm17, xmm17
    vpcmpeqb k0, zmm17, zmmword ptr [rdi]
    kmovq rax, k0
    cmp rsi, 64
    jae .Levex_jcc.strnlen_evex512_jcc_3
    bts rax, rsi
    tzcnt rax, rax
    ret
.Levex_jcc.strnlen_evex512_jcc_0:
    xor eax, eax
    ret
.Levex_jcc.strnlen_evex512_jcc_1:
    vpxord xmm17, xmm17, xmm17
    mov rcx, rdi
    and rcx, -64
    vpcmpeqb k0, zmm17, zmmword ptr [rcx]
    kmovq rcx, k0
    shrx rcx, rcx, rdi
    test rcx, rcx
    je .Levex_jcc.strnlen_evex512_jcc_4
    tzcnt rcx, rcx
.Levex_jcc.strnlen_evex512_jcc_2:
    mov rax, rsi
    cmp rcx, rsi
    cmovb rax, rcx
    ret
.Levex_jcc.strnlen_evex512_jcc_3:
    test rax, rax
    je .Levex_jcc.strnlen_evex512_jcc_5
    tzcnt rax, rax
    ret
.Levex_jcc.strnlen_evex512_jcc_4:
    mov r8d, 4096
    sub r8, rax
    .balign 32
    cmp rsi, r8
    ja .Levex_jcc.strnlen_evex512_jcc_6
    mov rax, rsi
    ret
.Levex_jcc.strnlen_evex512_jcc_5:
    cmp rsi, 64
    jne .Levex_jcc.strnlen_evex512_jcc_8
    mov eax, 64
    ret
.Levex_jcc.strnlen_evex512_jcc_6:
    vpcmpeqb k0, zmm17, zmmword ptr [rdi + r8]
    kmovq rcx, k0
    test rcx, rcx
    je .Levex_jcc.strnlen_evex512_jcc_10
.Levex_jcc.strnlen_evex512_jcc_7:
    tzcnt rax, rcx
    lea rcx, [r8 + rax]
    jmp .Levex_jcc.strnlen_evex512_jcc_2
.Levex_jcc.strnlen_evex512_jcc_8:
    mov rax, rdi
    and rax, -64
    add rax, 64
.Levex_jcc.strnlen_evex512_jcc_9:
    mov r8, rax
    sub r8, rdi
    mov rdx, rsi
    sub rdx, r8
    vpcmpeqb k0, zmm17, zmmword ptr [rax]
    kmovq rcx, k0
    .balign 32
    cmp rdx, 256
    jbe .Levex_jcc.strnlen_evex512_jcc_11
    test rcx, rcx
    jne .Levex_jcc.strnlen_evex512_jcc_12
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 64]
    kmovq rcx, k0
    .balign 32
    test rcx, rcx
    jne .Levex_jcc.strnlen_evex512_jcc_13
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 128]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex_jcc.strnlen_evex512_jcc_14
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 192]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex_jcc.strnlen_evex512_jcc_15
    mov rdx, rsi
    lea rsi, [rax + 224]
    .balign 32
    jmp jcc.strnlen_large_evex512
.Levex_jcc.strnlen_evex512_jcc_10:
    mov ecx, 0x1040
    sub rcx, rax
    lea rax, [rdi + r8 + 64]
    cmp rsi, rcx
    ja .Levex_jcc.strnlen_evex512_jcc_9
    mov rax, rsi
    ret
.Levex_jcc.strnlen_evex512_jcc_11:
    .balign 32
    test rcx, rcx
    jne .Levex_jcc.strnlen_evex512_jcc_7
    lea rcx, [r8 + 64]
    cmp rcx, rsi
    jae .Levex_jcc.strnlen_evex512_jcc_16
    lea r8, [rax + 64]
    vpcmpeqb k0, zmm17, zmmword ptr [r8]
    kmovq rcx, k0
    sub r8, rdi
    test rcx, rcx
    jne .Levex_jcc.strnlen_evex512_jcc_7
    lea rcx, [r8 + 64]
    cmp rcx, rsi
    jae .Levex_jcc.strnlen_evex512_jcc_17
    lea r8, [rax + 128]
    vpcmpeqb k0, zmm17, zmmword ptr [r8]
    kmovq rcx, k0
    sub r8, rdi
    test rcx, rcx
    jne .Levex_jcc.strnlen_evex512_jcc_7
    lea rcx, [r8 + 64]
    .nops 4
    cmp rcx, rsi
    jae .Levex_jcc.strnlen_evex512_jcc_18
    lea r8, [rax + 192]
    vpcmpeqb k0, zmm17, zmmword ptr [r8]
    kmovq rcx, k0
    sub r8, rdi
    .nops 6
    test rcx, rcx
    jne .Levex_jcc.strnlen_evex512_jcc_7
    mov rax, rsi
    ret
.Levex_jcc.strnlen_evex512_jcc_12:
    sub rax, rdi
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    ret
.Levex_jcc.strnlen_evex512_jcc_13:
    add rax, 64
    .nops 2
    jmp .Levex_jcc.strnlen_evex512_jcc_12
.Levex_jcc.strnlen_evex512_jcc_14:
    sub rax, -128
    jmp .Levex_jcc.strnlen_evex512_jcc_12
.Levex_jcc.strnlen_evex512_jcc_15:
    add rax, 192
    jmp .Levex_jcc.strnlen_evex512_jcc_12
.Levex_jcc.strnlen_evex512_jcc_16:
    mov rax, rsi
    ret
.Levex_jcc.strnlen_evex512_jcc_17:
    mov rax, rsi
    ret
.Levex_jcc.strnlen_evex512_jcc_18:
    mov rax, rsi
    ret
.size evex_jcc.strnlen_evex512_jcc, . - evex_jcc.strnlen_evex512_jcc

.subsection 95
.balign 64, 0xcc
.type evex512.strnlen_evex512, @function
evex512.strnlen_evex512:
    test rsi, rsi
    je .Levex512.strnlen_evex512_0
    mov eax, edi
    and eax, 4095
    cmp eax, 4032
    ja .Levex512.strnlen_evex512_1
    vpxord xmm17, xmm17, xmm17
    vpcmpeqb k0, zmm17, zmmword ptr [rdi]
    kmovq rax, k0
    cmp rsi, 64
    jae .Levex512.strnlen_evex512_3
    bts rax, rsi
    tzcnt rax, rax
    ret
.Levex512.strnlen_evex512_0:
    xor eax, eax
    ret
.Levex512.strnlen_evex512_1:
    vpxord xmm17, xmm17, xmm17
    mov rcx, rdi
    and rcx, -64
    vpcmpeqb k0, zmm17, zmmword ptr [rcx]
    kmovq rcx, k0
    shrx rcx, rcx, rdi
    test rcx, rcx
    je .Levex512.strnlen_evex512_4
    tzcnt rcx, rcx
.Levex512.strnlen_evex512_2:
    mov rax, rsi
    cmp rcx, rsi
    cmovb rax, rcx
    ret
.Levex512.strnlen_evex512_3:
    test rax, rax
    je .Levex512.strnlen_evex512_5
    tzcnt rax, rax
    ret
.Levex512.strnlen_evex512_4:
    mov r8d, 4096
    sub r8, rax
    cmp rsi, r8
    ja .Levex512.strnlen_evex512_6
    mov rax, rsi
    ret
.Levex512.strnlen_evex512_5:
    cmp rsi, 64
    jne .Levex512.strnlen_evex512_8
    mov eax, 64
    ret
.Levex512.strnlen_evex512_6:
    vpcmpeqb k0, zmm17, zmmword ptr [rdi + r8]
    kmovq rcx, k0
    test rcx, rcx
    {disp32} je .Levex512.strnlen_evex512_10
.Levex512.strnlen_evex512_7:
    tzcnt rax, rcx
    lea rcx, [r8 + rax]
    jmp .Levex512.strnlen_evex512_2
.Levex512.strnlen_evex512_8:
    mov rax, rdi
    and rax, -64
    add rax, 64
.Levex512.strnlen_evex512_9:
    mov r8, rax
    sub r8, rdi
    mov rdx, rsi
    sub rdx, r8
    vpcmpeqb k0, zmm17, zmmword ptr [rax]
    kmovq rcx, k0
    cmp rdx, 256
    jbe .Levex512.strnlen_evex512_11
    test rcx, rcx
    jne .Levex512.strnlen_evex512_12
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 64]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex512.strnlen_evex512_13
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 128]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex512.strnlen_evex512_14
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 192]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex512.strnlen_evex512_15
    mov rdx, rsi
    lea rsi, [rax + 224]
    jmp strnlen_large_evex512
.Levex512.strnlen_evex512_10:
    mov ecx, 0x1040
    sub rcx, rax
    lea rax, [rdi + r8 + 64]
    cmp rsi, rcx
    {disp32} ja .Levex512.strnlen_evex512_9
    mov rax, rsi
    ret
.Levex512.strnlen_evex512_11:
    test rcx, rcx
    jne .Levex512.strnlen_evex512_7
    lea rcx, [r8 + 64]
    cmp rcx, rsi
    {disp32} jae .Levex512.strnlen_evex512_16
    lea r8, [rax + 64]
    vpcmpeqb k0, zmm17, zmmword ptr [r8]
    kmovq rcx, k0
    sub r8, rdi
    test rcx, rcx
    jne .Levex512.strnlen_evex512_7
    lea rcx, [r8 + 64]
    cmp rcx, rsi
    jae .Levex512.strnlen_evex512_17
    lea r8, [rax + 128]
    vpcmpeqb k0, zmm17, zmmword ptr [r8]
    kmovq rcx, k0
    sub r8, rdi
    test rcx, rcx
    jne .Levex512.strnlen_evex512_7
    lea rcx, [r8 + 64]
    cmp rcx, rsi
    jae .Levex512.strnlen_evex512_18
    lea r8, [rax + 192]
    vpcmpeqb k0, zmm17, zmmword ptr [r8]
    kmovq rcx, k0
    sub r8, rdi
    test rcx, rcx
    jne .Levex512.strnlen_evex512_7
    mov rax, rsi
    ret
.Levex512.strnlen_evex512_12:
    sub rax, rdi
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    ret
.Levex512.strnlen_evex512_13:
    add rax, 64
    jmp .Levex512.strnlen_evex512_12
.Levex512.strnlen_evex512_14:
    sub rax, -128
    jmp .Levex512.strnlen_evex512_12
.Levex512.strnlen_evex512_15:
    add rax, 192
    jmp .Levex512.strnlen_evex512_12
.Levex512.strnlen_evex512_16:
    mov rax, rsi
    ret
.Levex512.strnlen_evex512_17:
    mov rax, rsi
    ret
.Levex512.strnlen_evex512_18:
    mov rax, rsi
    ret
.size evex512.strnlen_evex512, . - evex512.strnlen_evex512

.subsection 108
.balign 64, 0xcc
.space 32, 0xcc
.type strnlen_large_sse2, @function
strnlen_large_sse2:
    push rbx
    push rbp
    pxor xmm6, xmm6
    mov rax, 0x7fffffffffffffff
    cmp rdx, rax
    cmovb rax, rdx
    lea rcx, [rdi + rax]
    lea rbx, [rsi + 32]
    and rbx, -16
    lea rbp, [rdi + rax]
    .balign 16
.Lstrnlen_large_sse2_0:
    mov rdx, rbp
    sub rdx, rbx
    test ebx, 63
    je .Lstrnlen_large_sse2_1
    cmp rdx, 16
    jb .Lstrnlen_large_sse2_1
    movdqa xmm0, xmm6
    pcmpeqb xmm0, xmmword ptr [rbx]
    pmovmskb edx, xmm0
    mov r8, rbx
    test edx, edx
    jne .Lstrnlen_large_sse2_7
    add rbx, 16
    jmp .Lstrnlen_large_sse2_0
.Lstrnlen_large_sse2_1:
    mov rsi, rbx
    cmp rdx, 64
    jb .Lstrnlen_large_sse2_3
    .balign 16
.Lstrnlen_large_sse2_2:
    movdqa xmm5, xmmword ptr [rbx]
    movdqa xmm4, xmmword ptr [rbx + 16]
    movdqa xmm3, xmmword ptr [rbx + 32]
    movdqa xmm2, xmmword ptr [rbx + 48]
    movdqa xmm1, xmm5
    pminub xmm1, xmm4
    movdqa xmm0, xmm3
    pminub xmm0, xmm2
    pminub xmm1, xmm0
    pcmpeqb xmm1, xmm6
    pmovmskb edx, xmm1
    test edx, edx
    {disp32} jne .Lstrnlen_large_sse2_8
    add rbx, 64
    mov rdx, rbp
    sub rdx, rbx
    mov rsi, rbx
    cmp rdx, 64
    jae .Lstrnlen_large_sse2_2
.Lstrnlen_large_sse2_3:
    mov rsi, rbp
    sub rsi, rbx
    mov r8, rbx
    cmp rsi, 16
    jb .Lstrnlen_large_sse2_9
    .balign 16
.Lstrnlen_large_sse2_4:
    movdqa xmm0, xmm6
    pcmpeqb xmm0, xmmword ptr [rbx]
    pmovmskb edx, xmm0
    test edx, edx
    jne .Lstrnlen_large_sse2_7
    add rbx, 16
    mov rsi, rbp
    sub rsi, rbx
    mov r8, rbx
    cmp rsi, 16
    jae .Lstrnlen_large_sse2_4
.Lstrnlen_large_sse2_5:
    cmp rbx, rcx
    jae .Lstrnlen_large_sse2_6
    movdqu xmm0, xmmword ptr [rcx - 16]
    pcmpeqb xmm0, xmm6
    pmovmskb edx, xmm0
    mov ecx, 16
    sub rcx, rsi
    shr edx, cl
    test edx, edx
    jne .Lstrnlen_large_sse2_7
.Lstrnlen_large_sse2_6:
    pop rbp
    pop rbx
    ret
.Lstrnlen_large_sse2_7:
    sub r8, rdi
    tzcnt eax, edx
    lea rax, [r8 + rax]
    pop rbp
    pop rbx
    ret
.Lstrnlen_large_sse2_8:
    sub rsi, rdi
    pcmpeqb xmm5, xmm6
    pmovmskb eax, xmm5
    test eax, eax
    je .Lstrnlen_large_sse2_10
    tzcnt eax, eax
    lea rax, [rsi + rax]
    pop rbp
    pop rbx
    ret
.Lstrnlen_large_sse2_9:
    jmp .Lstrnlen_large_sse2_5
.Lstrnlen_large_sse2_10:
    pcmpeqb xmm4, xmm6
    pmovmskb eax, xmm4
    test eax, eax
    je .Lstrnlen_large_sse2_11
    tzcnt eax, eax
    add rax, 16
    lea rax, [rsi + rax]
    pop rbp
    pop rbx
    ret
.Lstrnlen_large_sse2_11:
    pcmpeqb xmm3, xmm6
    pmovmskb eax, xmm3
    test eax, eax
    je .Lstrnlen_large_sse2_12
    tzcnt eax, eax
    add rax, 32
    lea rax, [rsi + rax]
    pop rbp
    pop rbx
    ret
.Lstrnlen_large_sse2_12:
    pcmpeqb xmm2, xmm6
    pmovmskb eax, xmm2
    tzcnt eax, eax
    add rax, 48
    lea rax, [rsi + rax]
    pop rbp
    pop rbx
    ret
.size strnlen_large_sse2, . - strnlen_large_sse2

.subsection 133
.balign 64, 0xcc
.space 32, 0xcc
.type strnlen_large_avx2, @function
strnlen_large_avx2:
    push rbx
    vpxor xmm6, xmm6, xmm6
    mov rax, 0x7fffffffffffffff
    cmp rdx, rax
    cmovb rax, rdx
    lea rcx, [rdi + rax]
    lea rdx, [rsi + 32]
    and rdx, -32
    lea r8, [rdi + rax]
    .balign 16
.Lstrnlen_large_avx2_0:
    mov rsi, r8
    sub rsi, rdx
    test edx, 127
    je .Lstrnlen_large_avx2_1
    cmp rsi, 32
    jb .Lstrnlen_large_avx2_1
    vpcmpeqb ymm0, ymm6, ymmword ptr [rdx]
    vpmovmskb esi, ymm0
    mov rbx, rdx
    test esi, esi
    jne .Lstrnlen_large_avx2_7
    add rdx, 32
    jmp .Lstrnlen_large_avx2_0
.Lstrnlen_large_avx2_1:
    mov rbx, rdx
    cmp rsi, 128
    jb .Lstrnlen_large_avx2_3
    .balign 16
.Lstrnlen_large_avx2_2:
    vmovdqa ymm5, ymmword ptr [rdx]
    vmovdqa ymm4, ymmword ptr [rdx + 32]
    vmovdqa ymm3, ymmword ptr [rdx + 64]
    vmovdqa ymm2, ymmword ptr [rdx + 96]
    vpminub ymm1, ymm5, ymm4
    vpminub ymm0, ymm3, ymm2
    vpminub ymm0, ymm1, ymm0
    vpcmpeqb ymm0, ymm0, ymm6
    vpmovmskb esi, ymm0
    test esi, esi
    jne .Lstrnlen_large_avx2_8
    sub rdx, -128
    mov rsi, r8
    sub rsi, rdx
    mov rbx, rdx
    cmp rsi, 128
    jae .Lstrnlen_large_avx2_2
.Lstrnlen_large_avx2_3:
    mov rsi, r8
    sub rsi, rdx
    mov rbx, rdx
    cmp rsi, 32
    jb .Lstrnlen_large_avx2_9
.Lstrnlen_large_avx2_4:
    vpcmpeqb ymm0, ymm6, ymmword ptr [rdx]
    vpmovmskb esi, ymm0
    test esi, esi
    jne .Lstrnlen_large_avx2_7
    add rdx, 32
    mov rsi, r8
    sub rsi, rdx
    mov rbx, rdx
    cmp rsi, 32
    jae .Lstrnlen_large_avx2_4
.Lstrnlen_large_avx2_5:
    cmp rdx, rcx
    jae .Lstrnlen_large_avx2_6
    vpcmpeqb ymm0, ymm6, ymmword ptr [rcx - 32]
    vpmovmskb edx, ymm0
    mov ecx, 32
    sub rcx, rsi
    shrx esi, edx, ecx
    test esi, esi
    jne .Lstrnlen_large_avx2_7
.Lstrnlen_large_avx2_6:
    vzeroupper
    pop rbx
    ret
.Lstrnlen_large_avx2_7:
    sub rbx, rdi
    tzcnt eax, esi
    lea rax, [rbx + rax]
    vzeroupper
    pop rbx
    ret
.Lstrnlen_large_avx2_8:
    sub rbx, rdi
    vpcmpeqb ymm0, ymm5, ymm6
    vpmovmskb eax, ymm0
    test eax, eax
    je .Lstrnlen_large_avx2_10
    tzcnt eax, eax
    lea rax, [rbx + rax]
    vzeroupper
    pop rbx
    ret
.Lstrnlen_large_avx2_9:
    jmp .Lstrnlen_large_avx2_5
.Lstrnlen_large_avx2_10:
    vpcmpeqb ymm0, ymm4, ymm6
    vpmovmskb eax, ymm0
    test eax, eax
    je .Lstrnlen_large_avx2_11
    tzcnt eax, eax
    add rax, 32
    lea rax, [rbx + rax]
    vzeroupper
    pop rbx
    ret
.Lstrnlen_large_avx2_11:
    vpcmpeqb ymm0, ymm3, ymm6
    vpmovmskb eax, ymm0
    test eax, eax
    je .Lstrnlen_large_avx2_12
    tzcnt eax, eax
    add rax, 64
    lea rax, [rbx + rax]
    vzeroupper
    pop rbx
    ret
.Lstrnlen_large_avx2_12:
    vpcmpeqb ymm0, ymm2, ymm6
    vpmovmskb eax, ymm0
    tzcnt eax, eax
    add rax, 96
    lea rax, [rbx + rax]
    vzeroupper
    pop rbx
    ret
.size strnlen_large_avx2, . - strnlen_large_avx2

.subsection 156
.balign 64, 0xcc
.type strnlen_large_evex512, @function
strnlen_large_evex512:
    push rbx
    mov rax, 0x7fffffffffffffff
    cmp rdx, rax
    cmovb rax, rdx
    lea rcx, [rdi + rax]
    lea rdx, [rsi + 32]
    mov rbx, rdx
    and rbx, -32
    and rdx, -64
    cmp rbx, rdx
    jbe .Lstrnlen_large_evex512_1
    vpxord xmm16, xmm16, xmm16
    vpcmpeqb k0, zmm16, zmmword ptr [rdx]
    kmovq r8, k0
    mov rsi, rbx
    sub rsi, rdx
    shrx rsi, r8, rsi
    test rsi, rsi
    je .Lstrnlen_large_evex512_3
.Lstrnlen_large_evex512_0:
    sub rbx, rdi
    tzcnt rcx, rsi
    lea rcx, [rbx + rcx]
    cmp rcx, rax
    cmovb rax, rcx
    pop rbx
    ret
.Lstrnlen_large_evex512_1:
    vpxord xmm22, xmm22, xmm22
    lea r8, [rdi + rax]
    .balign 16
.Lstrnlen_large_evex512_2:
    mov rsi, r8
    sub rsi, rdx
    test edx, 255
    je .Lstrnlen_large_evex512_5
    cmp rsi, 64
    jb .Lstrnlen_large_evex512_5
    vpcmpeqb k0, zmm22, zmmword ptr [rdx]
    kortestq k0, k0
    jne .Lstrnlen_large_evex512_10
    add rdx, 64
    jmp .Lstrnlen_large_evex512_2
.Lstrnlen_large_evex512_3:
    add rdx, 64
    cmp rdx, rcx
    jb .Lstrnlen_large_evex512_1
.Lstrnlen_large_evex512_4:
    pop rbx
    ret
.Lstrnlen_large_evex512_5:
    cmp rsi, 256
    jb .Lstrnlen_large_evex512_7
    mov rsi, rdx
    .balign 32
.Lstrnlen_large_evex512_6:
    vmovdqa64 zmm21, zmmword ptr [rdx]
    vmovdqa64 zmm20, zmmword ptr [rdx + 64]
    vmovdqa64 zmm19, zmmword ptr [rdx + 128]
    vmovdqa64 zmm18, zmmword ptr [rdx + 192]
    vpminub zmm17, zmm21, zmm20
    vpminub zmm16, zmm19, zmm18
    vpminub zmm16, zmm17, zmm16
    vptestnmb k0, zmm16, zmm16
    kortestq k0, k0
    {disp32} jne .Lstrnlen_large_evex512_12
    add rdx, 256
    mov rsi, r8
    sub rsi, rdx
    cmp rsi, 256
    mov rsi, rdx
    jae .Lstrnlen_large_evex512_6
.Lstrnlen_large_evex512_7:
    mov rsi, r8
    sub rsi, rdx
    mov rbx, rdx
    cmp rsi, 64
    jb .Lstrnlen_large_evex512_9
    mov rsi, rdx
    .balign 16
.Lstrnlen_large_evex512_8:
    vpcmpeqb k0, zmm22, zmmword ptr [rdx]
    kortestq k0, k0
    jne .Lstrnlen_large_evex512_13
    add rdx, 64
    mov rsi, r8
    sub rsi, rdx
    cmp rsi, 64
    mov rsi, rdx
    jae .Lstrnlen_large_evex512_8
    mov rbx, rdx
.Lstrnlen_large_evex512_9:
    cmp rdx, rcx
    jae .Lstrnlen_large_evex512_4
    vpcmpeqb k0, zmm22, zmmword ptr [rdx]
    kmovq rsi, k0
    test rsi, rsi
    jne .Lstrnlen_large_evex512_0
    jmp .Lstrnlen_large_evex512_4
.Lstrnlen_large_evex512_10:
    kmovq rax, k0
    mov rsi, rdx
.Lstrnlen_large_evex512_11:
    sub rsi, rdi
    tzcnt rax, rax
    lea rax, [rsi + rax]
    pop rbx
    ret
.Lstrnlen_large_evex512_12:
    sub rsi, rdi
    vptestnmb k0, zmm21, zmm21
    kmovq rax, k0
    test rax, rax
    je .Lstrnlen_large_evex512_14
    tzcnt rax, rax
    lea rax, [rsi + rax]
    pop rbx
    ret
.Lstrnlen_large_evex512_13:
    kmovq rax, k0
    jmp .Lstrnlen_large_evex512_11
.Lstrnlen_large_evex512_14:
    vptestnmb k0, zmm20, zmm20
    kmovq rax, k0
    test rax, rax
    je .Lstrnlen_large_evex512_15
    tzcnt rax, rax
    add rax, 64
    lea rax, [rsi + rax]
    pop rbx
    ret
.Lstrnlen_large_evex512_15:
    vptestnmb k0, zmm19, zmm19
    kmovq rax, k0
    test rax, rax
    je .Lstrnlen_large_evex512_16
    tzcnt rax, rax
    sub rax, -128
    lea rax, [rsi + rax]
    pop rbx
    ret
.Lstrnlen_large_evex512_16:
    vptestnmb k0, zmm18, zmm18
    kmovq rax, k0
    tzcnt rax, rax
    add rax, 192
    lea rax, [rsi + rax]
    pop rbx
    ret
.size strnlen_large_evex512, . - strnlen_large_evex512

.subsection 176
.balign 64, 0xcc
.type jcc.strnlen_large_avx2, @function
jcc.strnlen_large_avx2:
    push rbx
    vpxor xmm6, xmm6, xmm6
    mov rax, 0x7fffffffffffffff
    cmp rdx, rax
    cmovb rax, rdx
    lea rcx, [rdi + rax]
    lea rdx, [rsi + 32]
    and rdx, -32
    lea r8, [rdi + rax]
    .balign 16
.Ljcc.strnlen_large_avx2_0:
    mov rsi, r8
    sub rsi, rdx
    test edx, 127
    je .Ljcc.strnlen_large_avx2_1
    .balign 32
    cmp rsi, 32
    jb .Ljcc.strnlen_large_avx2_1
    vpcmpeqb ymm0, ymm6, ymmword ptr [rdx]
    vpmovmskb esi, ymm0
    mov rbx, rdx
    test esi, esi
    jne .Ljcc.strnlen_large_avx2_7
    add rdx, 32
    jmp .Ljcc.strnlen_large_avx2_0
.Ljcc.strnlen_large_avx2_1:
    mov rbx, rdx
    cmp rsi, 128
    jb .Ljcc.strnlen_large_avx2_3
    .balign 16
.Ljcc.strnlen_large_avx2_2:
    vmovdqa ymm5, ymmword ptr [rdx]
    vmovdqa ymm4, ymmword ptr [rdx + 32]
    vmovdqa ymm3, ymmword ptr [rdx + 64]
    vmovdqa ymm2, ymmword ptr [rdx + 96]
    vpminub ymm1, ymm5, ymm4
    vpminub ymm0, ymm3, ymm2
    vpminub ymm0, ymm1, ymm0
    vpcmpeqb ymm0, ymm0, ymm6
    vpmovmskb esi, ymm0
    test esi, esi
    {disp32} jne .Ljcc.strnlen_large_avx2_8
    sub rdx, -128
    mov rsi, r8
    sub rsi, rdx
    mov rbx, rdx
    cmp rsi, 128
    jae .Ljcc.strnlen_large_avx2_2
.Ljcc.strnlen_large_avx2_3:
    mov rsi, r8
    sub rsi, rdx
    mov rbx, rdx
    .balign 32
    cmp rsi, 32
    jb .Ljcc.strnlen_large_avx2_9
    .balign 16
.Ljcc.strnlen_large_avx2_4:
    vpcmpeqb ymm0, ymm6, ymmword ptr [rdx]
    vpmovmskb esi, ymm0
    test esi, esi
    jne .Ljcc.strnlen_large_avx2_7
    add rdx, 32
    mov rsi, r8
    sub rsi, rdx
    mov rbx, rdx
    cmp rsi, 32
    jae .Ljcc.strnlen_large_avx2_4
.Ljcc.strnlen_large_avx2_5:
    cmp rdx, rcx
    jae .Ljcc.strnlen_large_avx2_6
    vpcmpeqb ymm0, ymm6, ymmword ptr [rcx - 32]
    vpmovmskb edx, ymm0
    mov ecx, 32
    sub rcx, rsi
    shrx esi, edx, ecx
    test esi, esi
    jne .Ljcc.strnlen_large_avx2_7
.Ljcc.strnlen_large_avx2_6:
    vzeroupper
    pop rbx
    ret
.Ljcc.strnlen_large_avx2_7:
    sub rbx, rdi
    tzcnt eax, esi
    lea rax, [rbx + rax]
    vzeroupper
    pop rbx
    ret
.Ljcc.strnlen_large_avx2_8:
    sub rbx, rdi
    vpcmpeqb ymm0, ymm5, ymm6
    vpmovmskb eax, ymm0
    test eax, eax
    je .Ljcc.strnlen_large_avx2_10
    tzcnt eax, eax
    lea rax, [rbx + rax]
    vzeroupper
    pop rbx
    ret
.Ljcc.strnlen_large_avx2_9:
    .balign 32
    jmp .Ljcc.strnlen_large_avx2_5
.Ljcc.strnlen_large_avx2_10:
    vpcmpeqb ymm0, ymm4, ymm6
    vpmovmskb eax, ymm0
    test eax, eax
    je .Ljcc.strnlen_large_avx2_11
    tzcnt eax, eax
    add rax, 32
    lea rax, [rbx + rax]
    vzeroupper
    pop rbx
    ret
.Ljcc.strnlen_large_avx2_11:
    vpcmpeqb ymm0, ymm3, ymm6
    vpmovmskb eax, ymm0
    test eax, eax
    je .Ljcc.strnlen_large_avx2_12
    tzcnt eax, eax
    add rax, 64
    lea rax, [rbx + rax]
    vzeroupper
    pop rbx
    ret
.Ljcc.strnlen_large_avx2_12:
    vpcmpeqb ymm0, ymm2, ymm6
    vpmovmskb eax, ymm0
    tzcnt eax, eax
    add rax, 96
    lea rax, [rbx + rax]
    vzeroupper
    pop rbx
    ret
.size jcc.strnlen_large_avx2, . - jcc.strnlen_large_avx2

.subsection 177
.balign 64, 0xcc
.type jcc.strnlen_large_evex512, @function
jcc.strnlen_large_evex512:
    push rbx
    mov rax, 0x7fffffffffffffff
    cmp rdx, rax
    cmovb rax, rdx
    lea rcx, [rdi + rax]
    lea rdx, [rsi + 32]
    mov rbx, rdx
    and rbx, -32
    and rdx, -64
    cmp rbx, rdx
    jbe .Ljcc.strnlen_large_evex512_1
    vpxord xmm16, xmm16, xmm16
    vpcmpeqb k0, zmm16, zmmword ptr [rdx]
    kmovq r8, k0
    mov rsi, rbx
    sub rsi, rdx
    shrx rsi, r8, rsi
    test rsi, rsi
    je .Ljcc.strnlen_large_evex512_3
.Ljcc.strnlen_large_evex512_0:
    sub rbx, rdi
    tzcnt rcx, rsi
    lea rcx, [rbx + rcx]
    cmp rcx, rax
    cmovb rax, rcx
    pop rbx
    .balign 32
    ret
.Ljcc.strnlen_large_evex512_1:
    vpxord xmm22, xmm22, xmm22
    lea r8, [rdi + rax]
    .balign 16
.Ljcc.strnlen_large_evex512_2:
    mov rsi, r8
    sub rsi, rdx
    test edx, 255
    je .Ljcc.strnlen_large_evex512_5
    .balign 32
    cmp rsi, 64
    jb .Ljcc.strnlen_large_evex512_5
    vpcmpeqb k0, zmm22, zmmword ptr [rdx]
    kortestq k0, k0
    jne .Ljcc.strnlen_large_evex512_10
    add rdx, 64
    jmp .Ljcc.strnlen_large_evex512_2
.Ljcc.strnlen_large_evex512_3:
    add rdx, 64
    cmp rdx, rcx
    jb .Ljcc.strnlen_large_evex512_1
.Ljcc.strnlen_large_evex512_4:
    pop rbx
    ret
.Ljcc.strnlen_large_evex512_5:
    cmp rsi, 256
    jb .Ljcc.strnlen_large_evex512_7
    mov rsi, rdx
    .balign 32
.Ljcc.strnlen_large_evex512_6:
    vmovdqa64 zmm21, zmmword ptr [rdx]
    vmovdqa64 zmm20, zmmword ptr [rdx + 64]
    vmovdqa64 zmm19, zmmword ptr [rdx + 128]
    vmovdqa64 zmm18, zmmword ptr [rdx + 192]
    vpminub zmm17, zmm21, zmm20
    vpminub zmm16, zmm19, zmm18
    vpminub zmm16, zmm17, zmm16
    vptestnmb k0, zmm16, zmm16
    kortestq k0, k0
    {disp32} jne .Ljcc.strnlen_large_evex512_12
    add rdx, 256
    mov rsi, r8
    sub rsi, rdx
    cmp rsi, 256
    mov rsi, rdx
    jae .Ljcc.strnlen_large_evex512_6
.Ljcc.strnlen_large_evex512_7:
    mov rsi, r8
    sub rsi, rdx
    mov rbx, rdx
    cmp rsi, 64
    jb .Ljcc.strnlen_large_evex512_9
    mov rsi, rdx
    .balign 16
.Ljcc.strnlen_large_evex512_8:
    vpcmpeqb k0, zmm22, zmmword ptr [rdx]
    kortestq k0, k0
    jne .Ljcc.strnlen_large_evex512_13
    add rdx, 64
    mov rsi, r8
    sub rsi, rdx
    cmp rsi, 64
    mov rsi, rdx
    jae .Ljcc.strnlen_large_evex512_8
    mov rbx, rdx
.Ljcc.strnlen_large_evex512_9:
    cmp rdx, rcx
    jae .Ljcc.strnlen_large_evex512_4
    vpcmpeqb k0, zmm22, zmmword ptr [rdx]
    kmovq rsi, k0
    test rsi, rsi
    jne .Ljcc.strnlen_large_evex512_0
    jmp .Ljcc.strnlen_large_evex512_4
.Ljcc.strnlen_large_evex512_10:
    kmovq rax, k0
    mov rsi, rdx
.Ljcc.strnlen_large_evex512_11:
    sub rsi, rdi
    tzcnt rax, rax
    lea rax, [rsi + rax]
    pop rbx
    ret
.Ljcc.strnlen_large_evex512_12:
    sub rsi, rdi
    vptestnmb k0, zmm21, zmm21
    kmovq rax, k0
    test rax, rax
    je .Ljcc.strnlen_large_evex512_14
    tzcnt rax, rax
    lea rax, [rsi + rax]
    pop rbx
    ret
.Ljcc.strnlen_large_evex512_13:
    kmovq rax, k0
    jmp .Ljcc.strnlen_large_evex512_11
.Ljcc.strnlen_large_evex512_14:
    vptestnmb k0, zmm20, zmm20
    kmovq rax, k0
    .balign 32
    test rax, rax
    je .Ljcc.strnlen_large_evex512_15
    tzcnt rax, rax
    add rax, 64
    lea rax, [rsi + rax]
    pop rbx
    ret
.Ljcc.strnlen_large_evex512_15:
    vptestnmb k0, zmm19, zmm19
    kmovq rax, k0
    .balign 32
    test rax, rax
    je .Ljcc.strnlen_large_evex512_16
    tzcnt rax, rax
    sub rax, -128
    lea rax, [rsi + rax]
    pop rbx
    ret
.Ljcc.strnlen_large_evex512_16:
    vptestnmb k0, zmm18, zmm18
    kmovq rax, k0
    tzcnt rax, rax
    add rax, 192
    lea rax, [rsi + rax]
    pop rbx
    ret
.size jcc.strnlen_large_evex512, . - jcc.strnlen_large_evex512
