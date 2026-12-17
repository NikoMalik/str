.subsection 7
.balign 64, 0xcc
.globl str_strcmp
.type str_strcmp, @function
str_strcmp:
    jmp qword ptr [rip + .Lslot_strcmp]
.size str_strcmp, . - str_strcmp

.subsection 14
.balign 64, 0xcc
.space 32, 0xcc
.type base.strcmp_sse2, @function
base.strcmp_sse2:
    mov eax, edi
    or eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Lbase.strcmp_sse2_0
    pxor xmm2, xmm2
    movdqu xmm1, xmmword ptr [rdi]
    movdqu xmm0, xmmword ptr [rsi]
    pcmpeqb xmm0, xmm1
    pmovmskb ecx, xmm0
    xor ecx, 0xffff
    pcmpeqb xmm1, xmm2
    pmovmskb eax, xmm1
    or ecx, eax
    je .Lbase.strcmp_sse2_1
    tzcnt ecx, ecx
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    ret
.Lbase.strcmp_sse2_0:
    jmp strcmp_tail_sse2
.Lbase.strcmp_sse2_1:
    add rdi, 16
    add rsi, 16
    jmp .Lbase.strcmp_sse2_0
.size base.strcmp_sse2, . - base.strcmp_sse2

.subsection 26
.balign 64, 0xcc
.space 32, 0xcc
.type sse42.strcmp_sse2, @function
sse42.strcmp_sse2:
    mov eax, edi
    or eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Lsse42.strcmp_sse2_0
    pxor xmm2, xmm2
    movdqu xmm1, xmmword ptr [rdi]
    movdqu xmm0, xmmword ptr [rsi]
    pcmpeqb xmm0, xmm1
    pmovmskb ecx, xmm0
    xor ecx, 0xffff
    pcmpeqb xmm1, xmm2
    pmovmskb eax, xmm1
    or ecx, eax
    je .Lsse42.strcmp_sse2_1
    tzcnt ecx, ecx
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    ret
.Lsse42.strcmp_sse2_0:
    jmp strcmp_tail_sse2
.Lsse42.strcmp_sse2_1:
    add rdi, 16
    add rsi, 16
    jmp .Lsse42.strcmp_sse2_0
.size sse42.strcmp_sse2, . - sse42.strcmp_sse2

.subsection 38
.balign 64, 0xcc
.space 32, 0xcc
.type avx2.strcmp_avx2, @function
avx2.strcmp_avx2:
    mov ecx, edi
    or ecx, esi
    and ecx, 4095
    cmp ecx, 4064
    ja .Lavx2.strcmp_avx2_2
    vpxor xmm3, xmm3, xmm3
    vmovdqu xmm1, xmmword ptr [rdi]
    vpcmpeqb xmm2, xmm1, xmm3
    vpcmpeqb xmm1, xmm1, xmmword ptr [rsi]
    vpandn xmm1, xmm2, xmm1
    vpmovmskb eax, xmm1
    xor eax, 0xffff
    je .Lavx2.strcmp_avx2_3
.Lavx2.strcmp_avx2_0:
    tzcnt ecx, eax
.Lavx2.strcmp_avx2_1:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    ret
.Lavx2.strcmp_avx2_2:
    cmp ecx, 4080
    ja .Lavx2.strcmp_avx2_4
    vpxor xmm2, xmm2, xmm2
    vmovdqu xmm1, xmmword ptr [rdi]
    vpcmpeqb xmm0, xmm1, xmmword ptr [rsi]
    vpmovmskb eax, xmm0
    xor eax, 0xffff
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb ecx, xmm0
    or eax, ecx
    jne .Lavx2.strcmp_avx2_0
    jmp .Lavx2.strcmp_avx2_5
.Lavx2.strcmp_avx2_3:
    vmovdqu xmm1, xmmword ptr [rdi + 16]
    vpcmpeqb xmm2, xmm1, xmm3
    vpcmpeqb xmm1, xmm1, xmmword ptr [rsi + 16]
    vpandn xmm1, xmm2, xmm1
    vpmovmskb eax, xmm1
    xor eax, 0xffff
    je .Lavx2.strcmp_avx2_6
    tzcnt eax, eax
    lea rcx, [rax + 16]
    jmp .Lavx2.strcmp_avx2_1
.Lavx2.strcmp_avx2_4:
    jmp strcmp_tail_avx2
.Lavx2.strcmp_avx2_5:
    add rdi, 16
    add rsi, 16
    jmp .Lavx2.strcmp_avx2_4
.Lavx2.strcmp_avx2_6:
    cmp ecx, 3968
    ja .Lavx2.strcmp_avx2_8
    vpxor xmm0, xmm0, xmm0
    vmovdqu ymm1, ymmword ptr [rdi + 32]
    vpcmpeqb ymm2, ymm1, ymm0
    vpcmpeqb ymm1, ymm1, ymmword ptr [rsi + 32]
    vpandn ymm1, ymm2, ymm1
    vpmovmskb eax, ymm1
    inc eax
    je .Lavx2.strcmp_avx2_9
    tzcnt eax, eax
    lea rcx, [rax + 32]
.Lavx2.strcmp_avx2_7:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    vzeroupper
    ret
.Lavx2.strcmp_avx2_8:
    add rsi, 32
    lea rcx, [rdi + 32]
    mov rdi, rcx
    jmp strcmp_tail_avx2
.Lavx2.strcmp_avx2_9:
    vmovdqu ymm1, ymmword ptr [rdi + 64]
    vpcmpeqb ymm2, ymm1, ymm0
    vpcmpeqb ymm1, ymm1, ymmword ptr [rsi + 64]
    vpandn ymm1, ymm2, ymm1
    vpmovmskb eax, ymm1
    inc eax
    je .Lavx2.strcmp_avx2_10
    tzcnt eax, eax
    lea rcx, [rax + 64]
    jmp .Lavx2.strcmp_avx2_7
.Lavx2.strcmp_avx2_10:
    vmovdqu ymm1, ymmword ptr [rdi + 96]
    vpcmpeqb ymm0, ymm1, ymm0
    vpcmpeqb ymm1, ymm1, ymmword ptr [rsi + 96]
    vpandn ymm0, ymm0, ymm1
    vpmovmskb eax, ymm0
    inc eax
    je .Lavx2.strcmp_avx2_11
    tzcnt eax, eax
    lea rcx, [rax + 96]
    jmp .Lavx2.strcmp_avx2_7
.Lavx2.strcmp_avx2_11:
    lea rcx, [rdi + 128]
    and rcx, -32
    mov rax, rcx
    sub rax, rdi
    lea rsi, [rsi + rax]
    mov rdi, rcx
    vzeroupper
    jmp strcmp_tail_avx2
.size avx2.strcmp_avx2, . - avx2.strcmp_avx2

.subsection 50
.balign 64, 0xcc
.space 32, 0xcc
.type avx2_jcc.strcmp_avx2_jcc, @function
avx2_jcc.strcmp_avx2_jcc:
    mov ecx, edi
    or ecx, esi
    and ecx, 4095
    cmp ecx, 4064
    ja .Lavx2_jcc.strcmp_avx2_jcc_2
    vpxor xmm3, xmm3, xmm3
    vmovdqu xmm1, xmmword ptr [rdi]
    vpcmpeqb xmm2, xmm1, xmm3
    vpcmpeqb xmm1, xmm1, xmmword ptr [rsi]
    vpandn xmm1, xmm2, xmm1
    vpmovmskb eax, xmm1
    xor eax, 0xffff
    je .Lavx2_jcc.strcmp_avx2_jcc_3
.Lavx2_jcc.strcmp_avx2_jcc_0:
    tzcnt ecx, eax
.Lavx2_jcc.strcmp_avx2_jcc_1:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    .balign 32
    ret
.Lavx2_jcc.strcmp_avx2_jcc_2:
    cmp ecx, 4080
    ja .Lavx2_jcc.strcmp_avx2_jcc_4
    vpxor xmm2, xmm2, xmm2
    vmovdqu xmm1, xmmword ptr [rdi]
    vpcmpeqb xmm0, xmm1, xmmword ptr [rsi]
    vpmovmskb eax, xmm0
    xor eax, 0xffff
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb ecx, xmm0
    or eax, ecx
    jne .Lavx2_jcc.strcmp_avx2_jcc_0
    jmp .Lavx2_jcc.strcmp_avx2_jcc_5
.Lavx2_jcc.strcmp_avx2_jcc_3:
    vmovdqu xmm1, xmmword ptr [rdi + 16]
    vpcmpeqb xmm2, xmm1, xmm3
    vpcmpeqb xmm1, xmm1, xmmword ptr [rsi + 16]
    vpandn xmm1, xmm2, xmm1
    vpmovmskb eax, xmm1
    xor eax, 0xffff
    je .Lavx2_jcc.strcmp_avx2_jcc_6
    tzcnt eax, eax
    lea rcx, [rax + 16]
    jmp .Lavx2_jcc.strcmp_avx2_jcc_1
.Lavx2_jcc.strcmp_avx2_jcc_4:
    jmp jcc.strcmp_tail_avx2
.Lavx2_jcc.strcmp_avx2_jcc_5:
    add rdi, 16
    add rsi, 16
    jmp .Lavx2_jcc.strcmp_avx2_jcc_4
.Lavx2_jcc.strcmp_avx2_jcc_6:
    cmp ecx, 3968
    ja .Lavx2_jcc.strcmp_avx2_jcc_8
    vpxor xmm0, xmm0, xmm0
    vmovdqu ymm1, ymmword ptr [rdi + 32]
    vpcmpeqb ymm2, ymm1, ymm0
    vpcmpeqb ymm1, ymm1, ymmword ptr [rsi + 32]
    vpandn ymm1, ymm2, ymm1
    vpmovmskb eax, ymm1
    inc eax
    je .Lavx2_jcc.strcmp_avx2_jcc_9
    tzcnt eax, eax
    lea rcx, [rax + 32]
.Lavx2_jcc.strcmp_avx2_jcc_7:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    vzeroupper
    ret
.Lavx2_jcc.strcmp_avx2_jcc_8:
    add rsi, 32
    lea rcx, [rdi + 32]
    mov rdi, rcx
    jmp jcc.strcmp_tail_avx2
.Lavx2_jcc.strcmp_avx2_jcc_9:
    vmovdqu ymm1, ymmword ptr [rdi + 64]
    vpcmpeqb ymm2, ymm1, ymm0
    vpcmpeqb ymm1, ymm1, ymmword ptr [rsi + 64]
    vpandn ymm1, ymm2, ymm1
    vpmovmskb eax, ymm1
    inc eax
    je .Lavx2_jcc.strcmp_avx2_jcc_10
    tzcnt eax, eax
    lea rcx, [rax + 64]
    jmp .Lavx2_jcc.strcmp_avx2_jcc_7
.Lavx2_jcc.strcmp_avx2_jcc_10:
    vmovdqu ymm1, ymmword ptr [rdi + 96]
    vpcmpeqb ymm0, ymm1, ymm0
    vpcmpeqb ymm1, ymm1, ymmword ptr [rsi + 96]
    vpandn ymm0, ymm0, ymm1
    vpmovmskb eax, ymm0
    inc eax
    je .Lavx2_jcc.strcmp_avx2_jcc_11
    tzcnt eax, eax
    lea rcx, [rax + 96]
    jmp .Lavx2_jcc.strcmp_avx2_jcc_7
.Lavx2_jcc.strcmp_avx2_jcc_11:
    lea rcx, [rdi + 128]
    and rcx, -32
    mov rax, rcx
    sub rax, rdi
    lea rsi, [rsi + rax]
    mov rdi, rcx
    vzeroupper
    jmp jcc.strcmp_tail_avx2
.size avx2_jcc.strcmp_avx2_jcc, . - avx2_jcc.strcmp_avx2_jcc

.subsection 62
.balign 64, 0xcc
.space 32, 0xcc
.type evex.strcmp_evex512, @function
evex.strcmp_evex512:
    mov ecx, edi
    or ecx, esi
    and ecx, 4095
    cmp ecx, 4064
    ja .Levex.strcmp_evex512_1
    vmovdqu64 ymm16, ymmword ptr [rdi]
    vptestmb k1, ymm16, ymm16
    vpcmpeqb k0{k1}, ymm16, ymmword ptr [rsi]
    kmovd eax, k0
    inc eax
    je .Levex.strcmp_evex512_2
    tzcnt ecx, eax
.Levex.strcmp_evex512_0:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    ret
.Levex.strcmp_evex512_1:
    mov eax, edi
    and eax, 4095
    mov ecx, 4096
    mov rdx, rcx
    sub rdx, rax
    mov eax, esi
    and eax, 4095
    sub rcx, rax
    cmp rdx, rcx
    cmovb rcx, rdx
    mov eax, 32
    cmp rcx, 32
    cmovb rax, rcx
    mov ecx, 0xffffffff
    bzhi ecx, ecx, eax
    kmovd k2, ecx
    vmovdqu8 ymm17{k2}{z}, ymmword ptr [rdi]
    vptestmb k1, ymm17, ymm17
    vmovdqu8 ymm16{k2}{z}, ymmword ptr [rsi]
    vpcmpeqb k0{k1}, ymm17, ymm16
    kmovd ecx, k0
    inc ecx
    je .Levex.strcmp_evex512_3
    tzcnt ecx, ecx
    cmp rcx, rax
    jae .Levex.strcmp_evex512_3
    jmp .Levex.strcmp_evex512_0
.Levex.strcmp_evex512_2:
    cmp ecx, 3872
    ja .Levex.strcmp_evex512_4
    vmovdqu64 zmm16, zmmword ptr [rdi + 32]
    vptestmb k1, zmm16, zmm16
    vpcmpeqb k0{k1}, zmm16, zmmword ptr [rsi + 32]
    kmovq rax, k0
    inc rax
    je .Levex.strcmp_evex512_6
    tzcnt rax, rax
    lea rcx, [rax + 32]
    jmp .Levex.strcmp_evex512_0
.Levex.strcmp_evex512_3:
    lea rsi, [rsi + rax]
    lea rdi, [rdi + rax]
    jmp evex.strcmp_evex512
.Levex.strcmp_evex512_4:
    add rsi, 32
    lea rcx, [rdi + 32]
.Levex.strcmp_evex512_5:
    mov rdi, rcx
    jmp strcmp_tail_evex512
.Levex.strcmp_evex512_6:
    vmovdqu64 zmm16, zmmword ptr [rdi + 96]
    vptestmb k1, zmm16, zmm16
    vpcmpeqb k0{k1}, zmm16, zmmword ptr [rsi + 96]
    kmovq rax, k0
    inc rax
    je .Levex.strcmp_evex512_7
    tzcnt rax, rax
    lea rcx, [rax + 96]
    jmp .Levex.strcmp_evex512_0
.Levex.strcmp_evex512_7:
    vmovdqu64 zmm16, zmmword ptr [rdi + 160]
    vptestmb k1, zmm16, zmm16
    vpcmpeqb k0{k1}, zmm16, zmmword ptr [rsi + 160]
    kmovq rax, k0
    inc rax
    je .Levex.strcmp_evex512_8
    tzcnt rax, rax
    lea rcx, [rax + 160]
    jmp .Levex.strcmp_evex512_0
.Levex.strcmp_evex512_8:
    lea rcx, [rdi + 224]
    and rcx, -64
    mov rax, rcx
    sub rax, rdi
    lea rsi, [rsi + rax]
    {disp32} jmp .Levex.strcmp_evex512_5
.size evex.strcmp_evex512, . - evex.strcmp_evex512

.subsection 74
.balign 64, 0xcc
.space 32, 0xcc
.type evex_jcc.strcmp_evex512_jcc, @function
evex_jcc.strcmp_evex512_jcc:
    mov ecx, edi
    or ecx, esi
    and ecx, 4095
    cmp ecx, 4064
    ja .Levex_jcc.strcmp_evex512_jcc_1
    vmovdqu64 ymm16, ymmword ptr [rdi]
    vptestmb k1, ymm16, ymm16
    vpcmpeqb k0{k1}, ymm16, ymmword ptr [rsi]
    kmovd eax, k0
    inc eax
    je .Levex_jcc.strcmp_evex512_jcc_2
    tzcnt ecx, eax
.Levex_jcc.strcmp_evex512_jcc_0:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    ret
.Levex_jcc.strcmp_evex512_jcc_1:
    mov eax, edi
    and eax, 4095
    mov ecx, 4096
    mov rdx, rcx
    sub rdx, rax
    mov eax, esi
    and eax, 4095
    sub rcx, rax
    cmp rdx, rcx
    cmovb rcx, rdx
    mov eax, 32
    cmp rcx, 32
    cmovb rax, rcx
    mov ecx, 0xffffffff
    bzhi ecx, ecx, eax
    kmovd k2, ecx
    vmovdqu8 ymm17{k2}{z}, ymmword ptr [rdi]
    vptestmb k1, ymm17, ymm17
    vmovdqu8 ymm16{k2}{z}, ymmword ptr [rsi]
    vpcmpeqb k0{k1}, ymm17, ymm16
    kmovd ecx, k0
    inc ecx
    je .Levex_jcc.strcmp_evex512_jcc_3
    tzcnt ecx, ecx
    .balign 32
    cmp rcx, rax
    jae .Levex_jcc.strcmp_evex512_jcc_3
    jmp .Levex_jcc.strcmp_evex512_jcc_0
.Levex_jcc.strcmp_evex512_jcc_2:
    cmp ecx, 3872
    ja .Levex_jcc.strcmp_evex512_jcc_4
    vmovdqu64 zmm16, zmmword ptr [rdi + 32]
    vptestmb k1, zmm16, zmm16
    vpcmpeqb k0{k1}, zmm16, zmmword ptr [rsi + 32]
    kmovq rax, k0
    inc rax
    je .Levex_jcc.strcmp_evex512_jcc_6
    tzcnt rax, rax
    lea rcx, [rax + 32]
    .balign 32
    jmp .Levex_jcc.strcmp_evex512_jcc_0
.Levex_jcc.strcmp_evex512_jcc_3:
    lea rsi, [rsi + rax]
    lea rdi, [rdi + rax]
    jmp evex_jcc.strcmp_evex512_jcc
.Levex_jcc.strcmp_evex512_jcc_4:
    add rsi, 32
    lea rcx, [rdi + 32]
.Levex_jcc.strcmp_evex512_jcc_5:
    mov rdi, rcx
    .balign 32
    jmp jcc.strcmp_tail_evex512
.Levex_jcc.strcmp_evex512_jcc_6:
    vmovdqu64 zmm16, zmmword ptr [rdi + 96]
    vptestmb k1, zmm16, zmm16
    vpcmpeqb k0{k1}, zmm16, zmmword ptr [rsi + 96]
    kmovq rax, k0
    inc rax
    je .Levex_jcc.strcmp_evex512_jcc_7
    tzcnt rax, rax
    lea rcx, [rax + 96]
    jmp .Levex_jcc.strcmp_evex512_jcc_0
.Levex_jcc.strcmp_evex512_jcc_7:
    vmovdqu64 zmm16, zmmword ptr [rdi + 160]
    vptestmb k1, zmm16, zmm16
    vpcmpeqb k0{k1}, zmm16, zmmword ptr [rsi + 160]
    kmovq rax, k0
    inc rax
    je .Levex_jcc.strcmp_evex512_jcc_8
    tzcnt rax, rax
    lea rcx, [rax + 160]
    jmp .Levex_jcc.strcmp_evex512_jcc_0
.Levex_jcc.strcmp_evex512_jcc_8:
    lea rcx, [rdi + 224]
    and rcx, -64
    mov rax, rcx
    sub rax, rdi
    lea rsi, [rsi + rax]
    {disp32} jmp .Levex_jcc.strcmp_evex512_jcc_5
.size evex_jcc.strcmp_evex512_jcc, . - evex_jcc.strcmp_evex512_jcc

.subsection 86
.balign 64, 0xcc
.space 32, 0xcc
.type evex512.strcmp_evex512, @function
evex512.strcmp_evex512:
    mov ecx, edi
    or ecx, esi
    and ecx, 4095
    cmp ecx, 4064
    ja .Levex512.strcmp_evex512_1
    vmovdqu64 ymm16, ymmword ptr [rdi]
    vptestmb k1, ymm16, ymm16
    vpcmpeqb k0{k1}, ymm16, ymmword ptr [rsi]
    kmovd eax, k0
    inc eax
    je .Levex512.strcmp_evex512_2
    tzcnt ecx, eax
.Levex512.strcmp_evex512_0:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    ret
.Levex512.strcmp_evex512_1:
    mov eax, edi
    and eax, 4095
    mov ecx, 4096
    mov rdx, rcx
    sub rdx, rax
    mov eax, esi
    and eax, 4095
    sub rcx, rax
    cmp rdx, rcx
    cmovb rcx, rdx
    mov eax, 32
    cmp rcx, 32
    cmovb rax, rcx
    mov ecx, 0xffffffff
    bzhi ecx, ecx, eax
    kmovd k2, ecx
    vmovdqu8 ymm17{k2}{z}, ymmword ptr [rdi]
    vptestmb k1, ymm17, ymm17
    vmovdqu8 ymm16{k2}{z}, ymmword ptr [rsi]
    vpcmpeqb k0{k1}, ymm17, ymm16
    kmovd ecx, k0
    inc ecx
    je .Levex512.strcmp_evex512_3
    tzcnt ecx, ecx
    cmp rcx, rax
    jae .Levex512.strcmp_evex512_3
    jmp .Levex512.strcmp_evex512_0
.Levex512.strcmp_evex512_2:
    cmp ecx, 3872
    ja .Levex512.strcmp_evex512_4
    vmovdqu64 zmm16, zmmword ptr [rdi + 32]
    vptestmb k1, zmm16, zmm16
    vpcmpeqb k0{k1}, zmm16, zmmword ptr [rsi + 32]
    kmovq rax, k0
    inc rax
    je .Levex512.strcmp_evex512_6
    tzcnt rax, rax
    lea rcx, [rax + 32]
    jmp .Levex512.strcmp_evex512_0
.Levex512.strcmp_evex512_3:
    lea rsi, [rsi + rax]
    lea rdi, [rdi + rax]
    jmp evex512.strcmp_evex512
.Levex512.strcmp_evex512_4:
    add rsi, 32
    lea rcx, [rdi + 32]
.Levex512.strcmp_evex512_5:
    mov rdi, rcx
    jmp strcmp_tail_evex512
.Levex512.strcmp_evex512_6:
    vmovdqu64 zmm16, zmmword ptr [rdi + 96]
    vptestmb k1, zmm16, zmm16
    vpcmpeqb k0{k1}, zmm16, zmmword ptr [rsi + 96]
    kmovq rax, k0
    inc rax
    je .Levex512.strcmp_evex512_7
    tzcnt rax, rax
    lea rcx, [rax + 96]
    jmp .Levex512.strcmp_evex512_0
.Levex512.strcmp_evex512_7:
    vmovdqu64 zmm16, zmmword ptr [rdi + 160]
    vptestmb k1, zmm16, zmm16
    vpcmpeqb k0{k1}, zmm16, zmmword ptr [rsi + 160]
    kmovq rax, k0
    inc rax
    je .Levex512.strcmp_evex512_8
    tzcnt rax, rax
    lea rcx, [rax + 160]
    jmp .Levex512.strcmp_evex512_0
.Levex512.strcmp_evex512_8:
    lea rcx, [rdi + 224]
    and rcx, -64
    mov rax, rcx
    sub rax, rdi
    lea rsi, [rsi + rax]
    {disp32} jmp .Levex512.strcmp_evex512_5
.size evex512.strcmp_evex512, . - evex512.strcmp_evex512

.subsection 105
.balign 64, 0xcc
.type strcmp_tail_sse2, @function
strcmp_tail_sse2:
    push rbx
    pxor xmm2, xmm2
    mov rdx, 0xfefefefefefefeff
    mov rcx, 0x8080808080808080
    {disp32} jmp .Lstrcmp_tail_sse2_5
    .balign 32
.Lstrcmp_tail_sse2_0:
    mov r9d, 4096
    mov rax, r9
    sub rax, r10
    sub r9, r8
    cmp rax, r9
    cmovb r9, rax
    xor r8d, r8d
    jmp .Lstrcmp_tail_sse2_2
    .balign 32
.Lstrcmp_tail_sse2_1:
    mov r11, qword ptr [rdi + r8]
    mov r10, r11
    add r10, rdx
    mov rax, r11
    not rax
    and r10, rax
    and r10, rcx
    xor r11, qword ptr [rsi + r8]
    or r10, r11
    jne .Lstrcmp_tail_sse2_6
    mov r8, rbx
.Lstrcmp_tail_sse2_2:
    lea rbx, [r8 + 8]
    cmp rbx, r9
    jbe .Lstrcmp_tail_sse2_1
    cmp r8, r9
    jae .Lstrcmp_tail_sse2_4
    .balign 32
.Lstrcmp_tail_sse2_3:
    movzx eax, byte ptr [rdi + r8]
    cmp al, byte ptr [rsi + r8]
    {disp32} jne .Lstrcmp_tail_sse2_9
    test al, al
    {disp32} je .Lstrcmp_tail_sse2_10
    inc r8
    cmp r8, r9
    jb .Lstrcmp_tail_sse2_3
.Lstrcmp_tail_sse2_4:
    lea rsi, [rsi + r9]
    lea rdi, [rdi + r9]
    .balign 16
.Lstrcmp_tail_sse2_5:
    mov r10d, edi
    and r10d, 4095
    mov r8d, esi
    and r8d, 4095
    cmp r10d, 4080
    ja .Lstrcmp_tail_sse2_0
    cmp r8d, 4080
    ja .Lstrcmp_tail_sse2_0
    movdqu xmm1, xmmword ptr [rdi]
    movdqu xmm0, xmmword ptr [rsi]
    pcmpeqb xmm0, xmm1
    pmovmskb r8d, xmm0
    xor r8d, 0xffff
    pcmpeqb xmm1, xmm2
    pmovmskb eax, xmm1
    or r8d, eax
    jne .Lstrcmp_tail_sse2_11
    add rsi, 16
    add rdi, 16
    jmp .Lstrcmp_tail_sse2_5
.Lstrcmp_tail_sse2_6:
    tzcnt rax, r10
    shr rax, 3
    lea rcx, [r8 + rax]
.Lstrcmp_tail_sse2_7:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
.Lstrcmp_tail_sse2_8:
    sub eax, ecx
    pop rbx
    ret
.Lstrcmp_tail_sse2_9:
    movzx ecx, byte ptr [rsi + r8]
    jmp .Lstrcmp_tail_sse2_8
.Lstrcmp_tail_sse2_10:
    xor eax, eax
    pop rbx
    ret
.Lstrcmp_tail_sse2_11:
    tzcnt ecx, r8d
    jmp .Lstrcmp_tail_sse2_7
.size strcmp_tail_sse2, . - strcmp_tail_sse2

.subsection 130
.balign 64, 0xcc
.type strcmp_tail_avx2, @function
strcmp_tail_avx2:
    push rbx
    push rbp
    vpxor xmm8, xmm8, xmm8
    mov r10d, 4096
    mov rdx, 0xfefefefefefefeff
    mov rcx, 0x8080808080808080
    .balign 16
.Lstrcmp_tail_avx2_0:
    mov r11d, edi
    and r11d, 4095
    mov r8, r10
    sub r8, r11
    mov eax, esi
    and eax, 4095
    mov r9, r10
    sub r9, rax
    cmp r8, r9
    cmovb r9, r8
    cmp r9, 128
    {disp32} jb .Lstrcmp_tail_avx2_6
    shr r9, 7
    jmp .Lstrcmp_tail_avx2_2
    .balign 16
.Lstrcmp_tail_avx2_1:
    dec r9
    je .Lstrcmp_tail_avx2_12
    sub rsi, -128
    sub rdi, -128
.Lstrcmp_tail_avx2_2:
    vmovdqu ymm7, ymmword ptr [rdi]
    vmovdqu ymm6, ymmword ptr [rdi + 32]
    vmovdqu ymm5, ymmword ptr [rdi + 64]
    vmovdqu ymm4, ymmword ptr [rdi + 96]
    vpcmpeqb ymm3, ymm7, ymmword ptr [rsi]
    vpcmpeqb ymm2, ymm6, ymmword ptr [rsi + 32]
    vpcmpeqb ymm1, ymm5, ymmword ptr [rsi + 64]
    vpcmpeqb ymm0, ymm4, ymmword ptr [rsi + 96]
    vpand ymm3, ymm7, ymm3
    vpand ymm2, ymm6, ymm2
    vpand ymm1, ymm5, ymm1
    vpand ymm0, ymm4, ymm0
    vpminub ymm4, ymm3, ymm2
    vpminub ymm0, ymm1, ymm0
    vpminub ymm0, ymm4, ymm0
    {vex3} vpcmpeqb ymm0, ymm0, ymm8
    vpmovmskb eax, ymm0
    test eax, eax
    je .Lstrcmp_tail_avx2_1
    {vex3} vpcmpeqb ymm0, ymm3, ymm8
    vpmovmskb r8d, ymm0
    test r8d, r8d
    je .Lstrcmp_tail_avx2_13
.Lstrcmp_tail_avx2_3:
    tzcnt ecx, r8d
.Lstrcmp_tail_avx2_4:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
.Lstrcmp_tail_avx2_5:
    sub eax, ecx
    vzeroupper
    pop rbp
    pop rbx
    ret
.Lstrcmp_tail_avx2_6:
    cmp r11d, 4064
    jbe .Lstrcmp_tail_avx2_14
.Lstrcmp_tail_avx2_7:
    xor r8d, r8d
    jmp .Lstrcmp_tail_avx2_9
    .balign 16
.Lstrcmp_tail_avx2_8:
    mov rbx, qword ptr [rdi + r8]
    mov r11, rbx
    add r11, rdx
    mov rax, rbx
    not rax
    and r11, rax
    and r11, rcx
    xor rbx, qword ptr [rsi + r8]
    or r11, rbx
    jne .Lstrcmp_tail_avx2_15
    mov r8, rbp
.Lstrcmp_tail_avx2_9:
    lea rbp, [r8 + 8]
    cmp rbp, r9
    jbe .Lstrcmp_tail_avx2_8
    cmp r8, r9
    jae .Lstrcmp_tail_avx2_11
    .balign 16
.Lstrcmp_tail_avx2_10:
    movzx eax, byte ptr [rdi + r8]
    cmp al, byte ptr [rsi + r8]
    {disp32} jne .Lstrcmp_tail_avx2_16
    test al, al
    {disp32} je .Lstrcmp_tail_avx2_17
    inc r8
    cmp r8, r9
    jb .Lstrcmp_tail_avx2_10
.Lstrcmp_tail_avx2_11:
    lea rsi, [rsi + r9]
    lea rdi, [rdi + r9]
    jmp .Lstrcmp_tail_avx2_0
.Lstrcmp_tail_avx2_12:
    sub rsi, -128
    sub rdi, -128
    jmp .Lstrcmp_tail_avx2_0
.Lstrcmp_tail_avx2_13:
    {vex3} vpcmpeqb ymm0, ymm2, ymm8
    vpmovmskb ecx, ymm0
    test ecx, ecx
    je .Lstrcmp_tail_avx2_18
    tzcnt eax, ecx
    lea rcx, [rax + 32]
    jmp .Lstrcmp_tail_avx2_4
.Lstrcmp_tail_avx2_14:
    cmp eax, 4064
    ja .Lstrcmp_tail_avx2_7
    vmovdqu ymm0, ymmword ptr [rdi]
    {vex3} vpcmpeqb ymm1, ymm0, ymm8
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi]
    vpandn ymm0, ymm1, ymm0
    vpmovmskb r8d, ymm0
    inc r8d
    jne .Lstrcmp_tail_avx2_3
    add rsi, 32
    add rdi, 32
    jmp .Lstrcmp_tail_avx2_0
.Lstrcmp_tail_avx2_15:
    tzcnt rax, r11
    shr rax, 3
    lea rcx, [r8 + rax]
    jmp .Lstrcmp_tail_avx2_4
.Lstrcmp_tail_avx2_16:
    movzx ecx, byte ptr [rsi + r8]
    jmp .Lstrcmp_tail_avx2_5
.Lstrcmp_tail_avx2_17:
    xor eax, eax
    vzeroupper
    pop rbp
    pop rbx
    ret
.Lstrcmp_tail_avx2_18:
    {vex3} vpcmpeqb ymm0, ymm1, ymm8
    vpmovmskb ecx, ymm0
    test ecx, ecx
    je .Lstrcmp_tail_avx2_19
    tzcnt eax, ecx
    lea rcx, [rax + 64]
    jmp .Lstrcmp_tail_avx2_4
.Lstrcmp_tail_avx2_19:
    tzcnt eax, eax
    lea rcx, [rax + 96]
    jmp .Lstrcmp_tail_avx2_4
.size strcmp_tail_avx2, . - strcmp_tail_avx2

.subsection 153
.balign 64, 0xcc
.space 32, 0xcc
.type strcmp_tail_evex512, @function
strcmp_tail_evex512:
    mov ecx, edi
    and ecx, 4095
    mov eax, esi
    and eax, 4095
    cmp ecx, 3968
    ja .Lstrcmp_tail_evex512_2
    cmp eax, 3968
    ja .Lstrcmp_tail_evex512_2
    vmovdqu64 zmm16, zmmword ptr [rdi]
    vptestmb k1, zmm16, zmm16
    vpcmpeqb k0{k1}, zmm16, zmmword ptr [rsi]
    kmovq rax, k0
    inc rax
    je .Lstrcmp_tail_evex512_6
.Lstrcmp_tail_evex512_0:
    tzcnt rcx, rax
.Lstrcmp_tail_evex512_1:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    ret
    .balign 16
.Lstrcmp_tail_evex512_2:
    mov r8d, edi
    and r8d, 63
    jne .Lstrcmp_tail_evex512_7
    mov eax, edi
    and eax, 4095
    mov ecx, 4096
    mov rdx, rcx
    sub rdx, rax
    mov eax, esi
    and eax, 4095
    sub rcx, rax
    cmp rdx, rcx
    cmovb rcx, rdx
    cmp rcx, 256
    jb .Lstrcmp_tail_evex512_7
    shr rcx, 8
    jmp .Lstrcmp_tail_evex512_4
    .balign 32
.Lstrcmp_tail_evex512_3:
    dec rcx
    je .Lstrcmp_tail_evex512_9
    add rsi, 256
    add rdi, 256
.Lstrcmp_tail_evex512_4:
    vmovdqa64 zmm25, zmmword ptr [rdi]
    vmovdqa64 zmm24, zmmword ptr [rdi + 64]
    vmovdqa64 zmm23, zmmword ptr [rdi + 128]
    vmovdqa64 zmm22, zmmword ptr [rdi + 192]
    vpxord zmm21, zmm25, zmmword ptr [rsi]
    vpxord zmm20, zmm24, zmmword ptr [rsi + 64]
    vpxord zmm19, zmm23, zmmword ptr [rsi + 128]
    vpxord zmm18, zmm22, zmmword ptr [rsi + 192]
    vpminub zmm17, zmm25, zmm24
    vpminub zmm16, zmm23, zmm22
    vpminub zmm17, zmm17, zmm16
    vpord zmm16, zmm19, zmm18
    vpternlogd zmm16, zmm20, zmm21, 254
    vptestmb k1, zmm17, zmm17
    vptestnmb k0{k1}, zmm16, zmm16
    kortestq k0, k0
    jb .Lstrcmp_tail_evex512_3
    vptestmb k1, zmm25, zmm25
    vptestnmb k0{k1}, zmm21, zmm21
    kmovq rax, k0
    inc rax
    jne .Lstrcmp_tail_evex512_0
    vptestmb k1, zmm24, zmm24
    vptestnmb k0{k1}, zmm20, zmm20
    kmovq rax, k0
    inc rax
    je .Lstrcmp_tail_evex512_10
.Lstrcmp_tail_evex512_5:
    tzcnt rax, rax
    lea rcx, [rax + 64]
    jmp .Lstrcmp_tail_evex512_1
.Lstrcmp_tail_evex512_6:
    vmovdqu64 zmm16, zmmword ptr [rdi + 64]
    vptestmb k1, zmm16, zmm16
    vpcmpeqb k0{k1}, zmm16, zmmword ptr [rsi + 64]
    kmovq rax, k0
    inc rax
    jne .Lstrcmp_tail_evex512_5
    mov rax, rdi
    and rax, -64
    sub rax, -128
    sub rax, rdi
    lea rsi, [rsi + rax]
    lea rdi, [rdi + rax]
    jmp .Lstrcmp_tail_evex512_2
.Lstrcmp_tail_evex512_7:
    mov ecx, 64
    sub rcx, r8
    mov edx, esi
    and edx, 4095
    mov eax, 4096
    sub rax, rdx
    cmp rcx, rax
    cmovb rax, rcx
    mov rcx, -1
    bzhi rcx, rcx, rax
    kmovq k2, rcx
    vmovdqu8 zmm17{k2}{z}, zmmword ptr [rdi]
    vptestmb k1, zmm17, zmm17
    vmovdqu8 zmm16{k2}{z}, zmmword ptr [rsi]
    vpcmpeqb k0{k1}, zmm17, zmm16
    kmovq rcx, k0
    inc rcx
    je .Lstrcmp_tail_evex512_8
    tzcnt rcx, rcx
    cmp rcx, rax
    jb .Lstrcmp_tail_evex512_1
.Lstrcmp_tail_evex512_8:
    lea rsi, [rsi + rax]
    lea rdi, [rdi + rax]
    jmp .Lstrcmp_tail_evex512_2
.Lstrcmp_tail_evex512_9:
    add rsi, 256
    add rdi, 256
    jmp .Lstrcmp_tail_evex512_2
.Lstrcmp_tail_evex512_10:
    vptestmb k1, zmm23, zmm23
    vptestnmb k0{k1}, zmm19, zmm19
    kmovq rax, k0
    inc rax
    je .Lstrcmp_tail_evex512_11
    tzcnt rax, rax
    lea rcx, [rax + 128]
    jmp .Lstrcmp_tail_evex512_1
.Lstrcmp_tail_evex512_11:
    vptestmb k1, zmm22, zmm22
    vptestnmb k0{k1}, zmm18, zmm18
    kmovq rax, k0
    inc rax
    tzcnt rax, rax
    lea rcx, [rax + 192]
    jmp .Lstrcmp_tail_evex512_1
.size strcmp_tail_evex512, . - strcmp_tail_evex512

.subsection 169
.balign 64, 0xcc
.type jcc.strcmp_tail_avx2, @function
jcc.strcmp_tail_avx2:
    push rbx
    push rbp
    vpxor xmm8, xmm8, xmm8
    mov r10d, 4096
    mov rdx, 0xfefefefefefefeff
    mov rcx, 0x8080808080808080
    .balign 16
.Ljcc.strcmp_tail_avx2_0:
    mov r11d, edi
    and r11d, 4095
    mov r8, r10
    sub r8, r11
    mov eax, esi
    and eax, 4095
    mov r9, r10
    sub r9, rax
    cmp r8, r9
    cmovb r9, r8
    .balign 32
    cmp r9, 128
    jb .Ljcc.strcmp_tail_avx2_6
    shr r9, 7
    jmp .Ljcc.strcmp_tail_avx2_2
    .balign 32
.Ljcc.strcmp_tail_avx2_1:
    dec r9
    je .Ljcc.strcmp_tail_avx2_12
    sub rsi, -128
    sub rdi, -128
.Ljcc.strcmp_tail_avx2_2:
    vmovdqu ymm7, ymmword ptr [rdi]
    vmovdqu ymm6, ymmword ptr [rdi + 32]
    vmovdqu ymm5, ymmword ptr [rdi + 64]
    vmovdqu ymm4, ymmword ptr [rdi + 96]
    vpcmpeqb ymm3, ymm7, ymmword ptr [rsi]
    vpcmpeqb ymm2, ymm6, ymmword ptr [rsi + 32]
    vpcmpeqb ymm1, ymm5, ymmword ptr [rsi + 64]
    vpcmpeqb ymm0, ymm4, ymmword ptr [rsi + 96]
    vpand ymm3, ymm7, ymm3
    vpand ymm2, ymm6, ymm2
    vpand ymm1, ymm5, ymm1
    vpand ymm0, ymm4, ymm0
    vpminub ymm4, ymm3, ymm2
    vpminub ymm0, ymm1, ymm0
    vpminub ymm0, ymm4, ymm0
    {vex3} vpcmpeqb ymm0, ymm0, ymm8
    vpmovmskb eax, ymm0
    .balign 32
    test eax, eax
    je .Ljcc.strcmp_tail_avx2_1
    {vex3} vpcmpeqb ymm0, ymm3, ymm8
    vpmovmskb r8d, ymm0
    test r8d, r8d
    je .Ljcc.strcmp_tail_avx2_13
.Ljcc.strcmp_tail_avx2_3:
    tzcnt ecx, r8d
.Ljcc.strcmp_tail_avx2_4:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
.Ljcc.strcmp_tail_avx2_5:
    sub eax, ecx
    vzeroupper
    pop rbp
    pop rbx
    ret
.Ljcc.strcmp_tail_avx2_6:
    cmp r11d, 4064
    jbe .Ljcc.strcmp_tail_avx2_14
.Ljcc.strcmp_tail_avx2_7:
    xor r8d, r8d
    jmp .Ljcc.strcmp_tail_avx2_9
    .balign 32
.Ljcc.strcmp_tail_avx2_8:
    mov rbx, qword ptr [rdi + r8]
    mov r11, rbx
    add r11, rdx
    mov rax, rbx
    not rax
    and r11, rax
    and r11, rcx
    xor rbx, qword ptr [rsi + r8]
    or r11, rbx
    .balign 32
    jne .Ljcc.strcmp_tail_avx2_15
    mov r8, rbp
.Ljcc.strcmp_tail_avx2_9:
    lea rbp, [r8 + 8]
    cmp rbp, r9
    jbe .Ljcc.strcmp_tail_avx2_8
    cmp r8, r9
    jae .Ljcc.strcmp_tail_avx2_11
    .balign 32
.Ljcc.strcmp_tail_avx2_10:
    movzx eax, byte ptr [rdi + r8]
    cmp al, byte ptr [rsi + r8]
    {disp32} jne .Ljcc.strcmp_tail_avx2_16
    test al, al
    {disp32} je .Ljcc.strcmp_tail_avx2_17
    inc r8
    cmp r8, r9
    jb .Ljcc.strcmp_tail_avx2_10
.Ljcc.strcmp_tail_avx2_11:
    lea rsi, [rsi + r9]
    lea rdi, [rdi + r9]
    jmp .Ljcc.strcmp_tail_avx2_0
.Ljcc.strcmp_tail_avx2_12:
    sub rsi, -128
    sub rdi, -128
    jmp .Ljcc.strcmp_tail_avx2_0
.Ljcc.strcmp_tail_avx2_13:
    {vex3} vpcmpeqb ymm0, ymm2, ymm8
    vpmovmskb ecx, ymm0
    test ecx, ecx
    je .Ljcc.strcmp_tail_avx2_18
    tzcnt eax, ecx
    lea rcx, [rax + 32]
    jmp .Ljcc.strcmp_tail_avx2_4
.Ljcc.strcmp_tail_avx2_14:
    cmp eax, 4064
    ja .Ljcc.strcmp_tail_avx2_7
    vmovdqu ymm0, ymmword ptr [rdi]
    {vex3} vpcmpeqb ymm1, ymm0, ymm8
    vpcmpeqb ymm0, ymm0, ymmword ptr [rsi]
    vpandn ymm0, ymm1, ymm0
    vpmovmskb r8d, ymm0
    inc r8d
    jne .Ljcc.strcmp_tail_avx2_3
    add rsi, 32
    add rdi, 32
    jmp .Ljcc.strcmp_tail_avx2_0
.Ljcc.strcmp_tail_avx2_15:
    tzcnt rax, r11
    shr rax, 3
    lea rcx, [r8 + rax]
    jmp .Ljcc.strcmp_tail_avx2_4
.Ljcc.strcmp_tail_avx2_16:
    movzx ecx, byte ptr [rsi + r8]
    jmp .Ljcc.strcmp_tail_avx2_5
.Ljcc.strcmp_tail_avx2_17:
    xor eax, eax
    vzeroupper
    pop rbp
    pop rbx
    ret
.Ljcc.strcmp_tail_avx2_18:
    {vex3} vpcmpeqb ymm0, ymm1, ymm8
    vpmovmskb ecx, ymm0
    test ecx, ecx
    je .Ljcc.strcmp_tail_avx2_19
    tzcnt eax, ecx
    lea rcx, [rax + 64]
    jmp .Ljcc.strcmp_tail_avx2_4
.Ljcc.strcmp_tail_avx2_19:
    tzcnt eax, eax
    lea rcx, [rax + 96]
    jmp .Ljcc.strcmp_tail_avx2_4
.size jcc.strcmp_tail_avx2, . - jcc.strcmp_tail_avx2

.subsection 170
.balign 64, 0xcc
.space 32, 0xcc
.type jcc.strcmp_tail_evex512, @function
jcc.strcmp_tail_evex512:
    mov ecx, edi
    and ecx, 4095
    mov eax, esi
    and eax, 4095
    cmp ecx, 3968
    ja .Ljcc.strcmp_tail_evex512_2
    cmp eax, 3968
    ja .Ljcc.strcmp_tail_evex512_2
    vmovdqu64 zmm16, zmmword ptr [rdi]
    vptestmb k1, zmm16, zmm16
    vpcmpeqb k0{k1}, zmm16, zmmword ptr [rsi]
    kmovq rax, k0
    inc rax
    je .Ljcc.strcmp_tail_evex512_6
.Ljcc.strcmp_tail_evex512_0:
    tzcnt rcx, rax
.Ljcc.strcmp_tail_evex512_1:
    movzx eax, byte ptr [rdi + rcx]
    movzx ecx, byte ptr [rsi + rcx]
    sub eax, ecx
    ret
    .balign 16
.Ljcc.strcmp_tail_evex512_2:
    mov r8d, edi
    and r8d, 63
    jne .Ljcc.strcmp_tail_evex512_7
    mov eax, edi
    and eax, 4095
    mov ecx, 4096
    mov rdx, rcx
    sub rdx, rax
    mov eax, esi
    and eax, 4095
    sub rcx, rax
    cmp rdx, rcx
    cmovb rcx, rdx
    cmp rcx, 256
    jb .Ljcc.strcmp_tail_evex512_7
    shr rcx, 8
    jmp .Ljcc.strcmp_tail_evex512_4
    .balign 32
.Ljcc.strcmp_tail_evex512_3:
    dec rcx
    je .Ljcc.strcmp_tail_evex512_9
    add rsi, 256
    add rdi, 256
.Ljcc.strcmp_tail_evex512_4:
    vmovdqa64 zmm25, zmmword ptr [rdi]
    vmovdqa64 zmm24, zmmword ptr [rdi + 64]
    vmovdqa64 zmm23, zmmword ptr [rdi + 128]
    vmovdqa64 zmm22, zmmword ptr [rdi + 192]
    vpxord zmm21, zmm25, zmmword ptr [rsi]
    vpxord zmm20, zmm24, zmmword ptr [rsi + 64]
    vpxord zmm19, zmm23, zmmword ptr [rsi + 128]
    vpxord zmm18, zmm22, zmmword ptr [rsi + 192]
    vpminub zmm17, zmm25, zmm24
    vpminub zmm16, zmm23, zmm22
    vpminub zmm17, zmm17, zmm16
    vpord zmm16, zmm19, zmm18
    vpternlogd zmm16, zmm20, zmm21, 254
    vptestmb k1, zmm17, zmm17
    vptestnmb k0{k1}, zmm16, zmm16
    kortestq k0, k0
    jb .Ljcc.strcmp_tail_evex512_3
    vptestmb k1, zmm25, zmm25
    vptestnmb k0{k1}, zmm21, zmm21
    kmovq rax, k0
    inc rax
    jne .Ljcc.strcmp_tail_evex512_0
    vptestmb k1, zmm24, zmm24
    vptestnmb k0{k1}, zmm20, zmm20
    kmovq rax, k0
    inc rax
    je .Ljcc.strcmp_tail_evex512_10
.Ljcc.strcmp_tail_evex512_5:
    tzcnt rax, rax
    lea rcx, [rax + 64]
    .balign 32
    jmp .Ljcc.strcmp_tail_evex512_1
.Ljcc.strcmp_tail_evex512_6:
    vmovdqu64 zmm16, zmmword ptr [rdi + 64]
    vptestmb k1, zmm16, zmm16
    vpcmpeqb k0{k1}, zmm16, zmmword ptr [rsi + 64]
    kmovq rax, k0
    .balign 32
    inc rax
    jne .Ljcc.strcmp_tail_evex512_5
    mov rax, rdi
    and rax, -64
    sub rax, -128
    sub rax, rdi
    lea rsi, [rsi + rax]
    lea rdi, [rdi + rax]
    .balign 32
    jmp .Ljcc.strcmp_tail_evex512_2
.Ljcc.strcmp_tail_evex512_7:
    mov ecx, 64
    sub rcx, r8
    mov edx, esi
    and edx, 4095
    mov eax, 4096
    sub rax, rdx
    cmp rcx, rax
    cmovb rax, rcx
    mov rcx, -1
    bzhi rcx, rcx, rax
    kmovq k2, rcx
    vmovdqu8 zmm17{k2}{z}, zmmword ptr [rdi]
    vptestmb k1, zmm17, zmm17
    vmovdqu8 zmm16{k2}{z}, zmmword ptr [rsi]
    vpcmpeqb k0{k1}, zmm17, zmm16
    kmovq rcx, k0
    inc rcx
    je .Ljcc.strcmp_tail_evex512_8
    tzcnt rcx, rcx
    .balign 32
    cmp rcx, rax
    jb .Ljcc.strcmp_tail_evex512_1
.Ljcc.strcmp_tail_evex512_8:
    lea rsi, [rsi + rax]
    lea rdi, [rdi + rax]
    jmp .Ljcc.strcmp_tail_evex512_2
.Ljcc.strcmp_tail_evex512_9:
    add rsi, 256
    add rdi, 256
    jmp .Ljcc.strcmp_tail_evex512_2
.Ljcc.strcmp_tail_evex512_10:
    vptestmb k1, zmm23, zmm23
    vptestnmb k0{k1}, zmm19, zmm19
    kmovq rax, k0
    inc rax
    je .Ljcc.strcmp_tail_evex512_11
    tzcnt rax, rax
    lea rcx, [rax + 128]
    jmp .Ljcc.strcmp_tail_evex512_1
.Ljcc.strcmp_tail_evex512_11:
    vptestmb k1, zmm22, zmm22
    vptestnmb k0{k1}, zmm18, zmm18
    kmovq rax, k0
    inc rax
    tzcnt rax, rax
    lea rcx, [rax + 192]
    jmp .Ljcc.strcmp_tail_evex512_1
.size jcc.strcmp_tail_evex512, . - jcc.strcmp_tail_evex512
