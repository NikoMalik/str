.subsection 4
.balign 64, 0xcc
.globl str_strlen
.type str_strlen, @function
str_strlen:
.Llocal_str_strlen:
    jmp qword ptr [rip + .Lslot_strlen]
.size str_strlen, . - str_strlen

.subsection 13
.balign 64, 0xcc
.type base.strlen_sse2, @function
base.strlen_sse2:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lbase.strlen_sse2_1
    pxor xmm2, xmm2
    movdqu xmm1, xmmword ptr [rdi]
    pcmpeqb xmm1, xmm2
    pmovmskb eax, xmm1
    test eax, eax
    je .Lbase.strlen_sse2_2
.Lbase.strlen_sse2_0:
    tzcnt eax, eax
    ret
.Lbase.strlen_sse2_1:
    pxor xmm1, xmm1
    mov rax, rdi
    and rax, -16
    pcmpeqb xmm1, xmmword ptr [rax]
    pmovmskb eax, xmm1
    mov ecx, edi
    and ecx, 15
    shr eax, cl
    test eax, eax
    jne .Lbase.strlen_sse2_0
.Lbase.strlen_sse2_2:
    pxor xmm0, xmm0
    mov rax, rdi
    and rax, -16
    movdqa xmm1, xmm0
    pcmpeqb xmm1, xmmword ptr [rax + 16]
    pmovmskb ecx, xmm1
    test ecx, ecx
    jne .Lbase.strlen_sse2_3
    movdqa xmm1, xmm0
    pcmpeqb xmm1, xmmword ptr [rax + 32]
    pmovmskb ecx, xmm1
    test ecx, ecx
    jne .Lbase.strlen_sse2_5
    pcmpeqb xmm0, xmmword ptr [rax + 48]
    pmovmskb ecx, xmm0
    test ecx, ecx
    jne .Lbase.strlen_sse2_6
    mov rsi, rdi
    lea rdi, [rax + 64]
    jmp strlen_tail_sse2
.Lbase.strlen_sse2_3:
    add rax, 16
.Lbase.strlen_sse2_4:
    sub rax, rdi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    ret
.Lbase.strlen_sse2_5:
    add rax, 32
    jmp .Lbase.strlen_sse2_4
.Lbase.strlen_sse2_6:
    add rax, 48
    jmp .Lbase.strlen_sse2_4
.size base.strlen_sse2, . - base.strlen_sse2

.subsection 25
.balign 64, 0xcc
.type sse42.strlen_sse2, @function
sse42.strlen_sse2:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lsse42.strlen_sse2_1
    pxor xmm2, xmm2
    movdqu xmm1, xmmword ptr [rdi]
    pcmpeqb xmm1, xmm2
    pmovmskb eax, xmm1
    test eax, eax
    je .Lsse42.strlen_sse2_2
.Lsse42.strlen_sse2_0:
    tzcnt eax, eax
    ret
.Lsse42.strlen_sse2_1:
    pxor xmm1, xmm1
    mov rax, rdi
    and rax, -16
    pcmpeqb xmm1, xmmword ptr [rax]
    pmovmskb eax, xmm1
    mov ecx, edi
    and ecx, 15
    shr eax, cl
    test eax, eax
    jne .Lsse42.strlen_sse2_0
.Lsse42.strlen_sse2_2:
    pxor xmm0, xmm0
    mov rax, rdi
    and rax, -16
    movdqa xmm1, xmm0
    pcmpeqb xmm1, xmmword ptr [rax + 16]
    pmovmskb ecx, xmm1
    test ecx, ecx
    jne .Lsse42.strlen_sse2_3
    movdqa xmm1, xmm0
    pcmpeqb xmm1, xmmword ptr [rax + 32]
    pmovmskb ecx, xmm1
    test ecx, ecx
    jne .Lsse42.strlen_sse2_5
    pcmpeqb xmm0, xmmword ptr [rax + 48]
    pmovmskb ecx, xmm0
    test ecx, ecx
    jne .Lsse42.strlen_sse2_6
    mov rsi, rdi
    lea rdi, [rax + 64]
    jmp strlen_tail_sse2
.Lsse42.strlen_sse2_3:
    add rax, 16
.Lsse42.strlen_sse2_4:
    sub rax, rdi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    ret
.Lsse42.strlen_sse2_5:
    add rax, 32
    jmp .Lsse42.strlen_sse2_4
.Lsse42.strlen_sse2_6:
    add rax, 48
    jmp .Lsse42.strlen_sse2_4
.size sse42.strlen_sse2, . - sse42.strlen_sse2

.subsection 37
.balign 64, 0xcc
.type avx2.strlen_avx2, @function
avx2.strlen_avx2:
    mov eax, edi
    and eax, 4095
    cmp eax, 4064
    ja .Lavx2.strlen_avx2_1
    vpxor xmm0, xmm0, xmm0
    vpcmpeqb ymm0, ymm0, ymmword ptr [rdi]
    vpmovmskb eax, ymm0
    test eax, eax
    je .Lavx2.strlen_avx2_2
.Lavx2.strlen_avx2_0:
    tzcnt eax, eax
    vzeroupper
    ret
.Lavx2.strlen_avx2_1:
    vpxor xmm0, xmm0, xmm0
    mov rax, rdi
    and rax, -32
    vpcmpeqb ymm0, ymm0, ymmword ptr [rax]
    vpmovmskb eax, ymm0
    shrx eax, eax, edi
    test eax, eax
    jne .Lavx2.strlen_avx2_0
.Lavx2.strlen_avx2_2:
    vpxor xmm1, xmm1, xmm1
    mov rax, rdi
    and rax, -32
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 32]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2.strlen_avx2_3
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 64]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2.strlen_avx2_5
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 96]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2.strlen_avx2_6
    mov rsi, rdi
    lea rdi, [rax + 128]
    jmp strlen_tail_avx2
.Lavx2.strlen_avx2_3:
    add rax, 32
.Lavx2.strlen_avx2_4:
    sub rax, rdi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
.Lavx2.strlen_avx2_5:
    add rax, 64
    jmp .Lavx2.strlen_avx2_4
.Lavx2.strlen_avx2_6:
    add rax, 96
    jmp .Lavx2.strlen_avx2_4
.size avx2.strlen_avx2, . - avx2.strlen_avx2

.subsection 49
.balign 64, 0xcc
.type avx2_jcc.strlen_avx2_jcc, @function
avx2_jcc.strlen_avx2_jcc:
    mov eax, edi
    and eax, 4095
    cmp eax, 4064
    ja .Lavx2_jcc.strlen_avx2_jcc_1
    vpxor xmm0, xmm0, xmm0
    vpcmpeqb ymm0, ymm0, ymmword ptr [rdi]
    vpmovmskb eax, ymm0
    test eax, eax
    je .Lavx2_jcc.strlen_avx2_jcc_2
.Lavx2_jcc.strlen_avx2_jcc_0:
    tzcnt eax, eax
    vzeroupper
    ret
.Lavx2_jcc.strlen_avx2_jcc_1:
    vpxor xmm0, xmm0, xmm0
    mov rax, rdi
    and rax, -32
    vpcmpeqb ymm0, ymm0, ymmword ptr [rax]
    vpmovmskb eax, ymm0
    shrx eax, eax, edi
    .balign 32
    test eax, eax
    jne .Lavx2_jcc.strlen_avx2_jcc_0
.Lavx2_jcc.strlen_avx2_jcc_2:
    vpxor xmm1, xmm1, xmm1
    mov rax, rdi
    and rax, -32
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 32]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2_jcc.strlen_avx2_jcc_3
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 64]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2_jcc.strlen_avx2_jcc_5
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 96]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2_jcc.strlen_avx2_jcc_6
    mov rsi, rdi
    lea rdi, [rax + 128]
    jmp jcc.strlen_tail_avx2
.Lavx2_jcc.strlen_avx2_jcc_3:
    add rax, 32
.Lavx2_jcc.strlen_avx2_jcc_4:
    sub rax, rdi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
.Lavx2_jcc.strlen_avx2_jcc_5:
    add rax, 64
    jmp .Lavx2_jcc.strlen_avx2_jcc_4
.Lavx2_jcc.strlen_avx2_jcc_6:
    add rax, 96
    jmp .Lavx2_jcc.strlen_avx2_jcc_4
.size avx2_jcc.strlen_avx2_jcc, . - avx2_jcc.strlen_avx2_jcc

.subsection 61
.balign 64, 0xcc
.type evex.strlen_evex512, @function
evex.strlen_evex512:
    mov eax, edi
    and eax, 4095
    cmp eax, 4032
    ja .Levex.strlen_evex512_1
    vpxord xmm17, xmm17, xmm17
    vpcmpeqb k0, zmm17, zmmword ptr [rdi]
    kmovq rax, k0
    test rax, rax
    je .Levex.strlen_evex512_2
.Levex.strlen_evex512_0:
    tzcnt rax, rax
    ret
.Levex.strlen_evex512_1:
    vpxord xmm17, xmm17, xmm17
    mov rax, rdi
    and rax, -64
    vpcmpeqb k0, zmm17, zmmword ptr [rax]
    kmovq rax, k0
    shrx rax, rax, rdi
    test rax, rax
    jne .Levex.strlen_evex512_0
.Levex.strlen_evex512_2:
    mov rax, rdi
    and rax, -64
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 64]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex.strlen_evex512_3
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 128]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex.strlen_evex512_5
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 192]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex.strlen_evex512_6
    mov rsi, rdi
    lea rdi, [rax + 256]
    jmp strlen_tail_evex512
.Levex.strlen_evex512_3:
    add rax, 64
.Levex.strlen_evex512_4:
    sub rax, rdi
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    ret
.Levex.strlen_evex512_5:
    sub rax, -128
    jmp .Levex.strlen_evex512_4
.Levex.strlen_evex512_6:
    add rax, 192
    jmp .Levex.strlen_evex512_4
.size evex.strlen_evex512, . - evex.strlen_evex512

.subsection 73
.balign 64, 0xcc
.type evex_jcc.strlen_evex512_jcc, @function
evex_jcc.strlen_evex512_jcc:
    mov eax, edi
    and eax, 4095
    cmp eax, 4032
    ja .Levex_jcc.strlen_evex512_jcc_1
    vpxord xmm17, xmm17, xmm17
    vpcmpeqb k0, zmm17, zmmword ptr [rdi]
    kmovq rax, k0
    .balign 32
    test rax, rax
    je .Levex_jcc.strlen_evex512_jcc_2
.Levex_jcc.strlen_evex512_jcc_0:
    tzcnt rax, rax
    ret
.Levex_jcc.strlen_evex512_jcc_1:
    vpxord xmm17, xmm17, xmm17
    mov rax, rdi
    and rax, -64
    vpcmpeqb k0, zmm17, zmmword ptr [rax]
    kmovq rax, k0
    shrx rax, rax, rdi
    test rax, rax
    jne .Levex_jcc.strlen_evex512_jcc_0
.Levex_jcc.strlen_evex512_jcc_2:
    mov rax, rdi
    and rax, -64
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 64]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex_jcc.strlen_evex512_jcc_3
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 128]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex_jcc.strlen_evex512_jcc_5
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 192]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex_jcc.strlen_evex512_jcc_6
    mov rsi, rdi
    lea rdi, [rax + 256]
    jmp jcc.strlen_tail_evex512
.Levex_jcc.strlen_evex512_jcc_3:
    add rax, 64
.Levex_jcc.strlen_evex512_jcc_4:
    sub rax, rdi
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    ret
.Levex_jcc.strlen_evex512_jcc_5:
    sub rax, -128
    jmp .Levex_jcc.strlen_evex512_jcc_4
.Levex_jcc.strlen_evex512_jcc_6:
    add rax, 192
    jmp .Levex_jcc.strlen_evex512_jcc_4
.size evex_jcc.strlen_evex512_jcc, . - evex_jcc.strlen_evex512_jcc

.subsection 85
.balign 64, 0xcc
.space 16, 0xcc
.type evex512.strlen_evex512, @function
evex512.strlen_evex512:
    mov eax, edi
    and eax, 4095
    cmp eax, 4032
    ja .Levex512.strlen_evex512_1
    vpxord xmm17, xmm17, xmm17
    vpcmpeqb k0, zmm17, zmmword ptr [rdi]
    kmovq rax, k0
    test rax, rax
    je .Levex512.strlen_evex512_2
.Levex512.strlen_evex512_0:
    tzcnt rax, rax
    ret
.Levex512.strlen_evex512_1:
    vpxord xmm17, xmm17, xmm17
    mov rax, rdi
    and rax, -64
    vpcmpeqb k0, zmm17, zmmword ptr [rax]
    kmovq rax, k0
    shrx rax, rax, rdi
    test rax, rax
    jne .Levex512.strlen_evex512_0
.Levex512.strlen_evex512_2:
    mov rax, rdi
    and rax, -64
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 64]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex512.strlen_evex512_3
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 128]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex512.strlen_evex512_5
    vpcmpeqb k0, zmm17, zmmword ptr [rax + 192]
    kmovq rcx, k0
    test rcx, rcx
    jne .Levex512.strlen_evex512_6
    mov rsi, rdi
    lea rdi, [rax + 256]
    jmp strlen_tail_evex512
.Levex512.strlen_evex512_3:
    add rax, 64
.Levex512.strlen_evex512_4:
    sub rax, rdi
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    ret
.Levex512.strlen_evex512_5:
    sub rax, -128
    jmp .Levex512.strlen_evex512_4
.Levex512.strlen_evex512_6:
    add rax, 192
    jmp .Levex512.strlen_evex512_4
.size evex512.strlen_evex512, . - evex512.strlen_evex512

.subsection 107
.balign 64, 0xcc
.type strlen_tail_sse2, @function
strlen_tail_sse2:
    pxor xmm6, xmm6
    mov rdx, rdi
    and rdx, -16
    movdqa xmm0, xmm6
    pcmpeqb xmm0, xmmword ptr [rdx]
    pmovmskb eax, xmm0
    mov ecx, edi
    and ecx, 15
    shr eax, cl
    test eax, eax
    je .Lstrlen_tail_sse2_1
.Lstrlen_tail_sse2_0:
    sub rdi, rsi
    tzcnt eax, eax
    lea rax, [rdi + rax]
    ret
.Lstrlen_tail_sse2_1:
    lea rcx, [rdx + 16]
    mov rdi, rcx
    test ecx, 63
    je .Lstrlen_tail_sse2_3
    .balign 32
.Lstrlen_tail_sse2_2:
    movdqa xmm0, xmm6
    pcmpeqb xmm0, xmmword ptr [rcx]
    pmovmskb eax, xmm0
    test eax, eax
    jne .Lstrlen_tail_sse2_0
    add rcx, 16
    mov rdi, rcx
    test ecx, 63
    jne .Lstrlen_tail_sse2_2
    .balign 32
.Lstrlen_tail_sse2_3:
    movdqa xmm5, xmmword ptr [rcx]
    movdqa xmm4, xmmword ptr [rcx + 16]
    movdqa xmm3, xmmword ptr [rcx + 32]
    movdqa xmm2, xmmword ptr [rcx + 48]
    movdqa xmm1, xmm5
    pminub xmm1, xmm4
    movdqa xmm0, xmm3
    pminub xmm0, xmm2
    pminub xmm1, xmm0
    pcmpeqb xmm1, xmm6
    pmovmskb eax, xmm1
    test eax, eax
    jne .Lstrlen_tail_sse2_4
    add rcx, 64
    jmp .Lstrlen_tail_sse2_3
.Lstrlen_tail_sse2_4:
    sub rcx, rsi
    pcmpeqb xmm5, xmm6
    pmovmskb eax, xmm5
    test eax, eax
    je .Lstrlen_tail_sse2_5
    tzcnt eax, eax
    lea rax, [rcx + rax]
    ret
.Lstrlen_tail_sse2_5:
    pcmpeqb xmm4, xmm6
    pmovmskb eax, xmm4
    test eax, eax
    je .Lstrlen_tail_sse2_6
    tzcnt eax, eax
    add rax, 16
    lea rax, [rcx + rax]
    ret
.Lstrlen_tail_sse2_6:
    pcmpeqb xmm3, xmm6
    pmovmskb eax, xmm3
    test eax, eax
    je .Lstrlen_tail_sse2_7
    tzcnt eax, eax
    add rax, 32
    lea rax, [rcx + rax]
    ret
.Lstrlen_tail_sse2_7:
    pcmpeqb xmm2, xmm6
    pmovmskb eax, xmm2
    tzcnt eax, eax
    add rax, 48
    lea rax, [rcx + rax]
    ret
.size strlen_tail_sse2, . - strlen_tail_sse2

.subsection 132
.balign 64, 0xcc
.type strlen_tail_avx2, @function
strlen_tail_avx2:
    vpxor xmm6, xmm6, xmm6
    mov rax, rdi
    and rax, -32
    vpcmpeqb ymm0, ymm6, ymmword ptr [rax]
    vpmovmskb ecx, ymm0
    shrx ecx, ecx, edi
    test ecx, ecx
    je .Lstrlen_tail_avx2_1
.Lstrlen_tail_avx2_0:
    sub rdi, rsi
    tzcnt eax, ecx
    lea rax, [rdi + rax]
    vzeroupper
    ret
.Lstrlen_tail_avx2_1:
    add rax, 32
    mov rdi, rax
    test eax, 127
    je .Lstrlen_tail_avx2_3
    .balign 32
.Lstrlen_tail_avx2_2:
    vpcmpeqb ymm0, ymm6, ymmword ptr [rax]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lstrlen_tail_avx2_0
    add rax, 32
    mov rdi, rax
    test eax, 127
    jne .Lstrlen_tail_avx2_2
    .balign 32
.Lstrlen_tail_avx2_3:
    vmovdqa ymm5, ymmword ptr [rax]
    vmovdqa ymm4, ymmword ptr [rax + 32]
    vmovdqa ymm3, ymmword ptr [rax + 64]
    vmovdqa ymm2, ymmword ptr [rax + 96]
    vpminub ymm1, ymm5, ymm4
    vpminub ymm0, ymm3, ymm2
    vpminub ymm0, ymm1, ymm0
    vpcmpeqb ymm0, ymm0, ymm6
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lstrlen_tail_avx2_4
    sub rax, -128
    jmp .Lstrlen_tail_avx2_3
.Lstrlen_tail_avx2_4:
    sub rax, rsi
    vpcmpeqb ymm0, ymm5, ymm6
    vpmovmskb ecx, ymm0
    test ecx, ecx
    je .Lstrlen_tail_avx2_5
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
.Lstrlen_tail_avx2_5:
    vpcmpeqb ymm0, ymm4, ymm6
    vpmovmskb ecx, ymm0
    test ecx, ecx
    je .Lstrlen_tail_avx2_6
    tzcnt ecx, ecx
    add rcx, 32
    lea rax, [rax + rcx]
    vzeroupper
    ret
.Lstrlen_tail_avx2_6:
    vpcmpeqb ymm0, ymm3, ymm6
    vpmovmskb ecx, ymm0
    test ecx, ecx
    je .Lstrlen_tail_avx2_7
    tzcnt ecx, ecx
    add rcx, 64
    lea rax, [rax + rcx]
    vzeroupper
    ret
.Lstrlen_tail_avx2_7:
    vpcmpeqb ymm0, ymm2, ymm6
    vpmovmskb ecx, ymm0
    tzcnt ecx, ecx
    add rcx, 96
    lea rax, [rax + rcx]
    vzeroupper
    ret
.size strlen_tail_avx2, . - strlen_tail_avx2

.subsection 155
.balign 64, 0xcc
.type strlen_tail_evex512, @function
strlen_tail_evex512:
    vpxord xmm16, xmm16, xmm16
    mov rcx, rdi
    and rcx, -64
    vpcmpeqb k0, zmm16, zmmword ptr [rcx]
    kmovq rax, k0
    shrx rax, rax, rdi
    test rax, rax
    je .Lstrlen_tail_evex512_1
.Lstrlen_tail_evex512_0:
    sub rdi, rsi
    tzcnt rax, rax
    lea rax, [rdi + rax]
    ret
.Lstrlen_tail_evex512_1:
    lea rax, [rcx + 64]
    mov rdi, rax
    test eax, 255
    je .Lstrlen_tail_evex512_3
    .balign 32
.Lstrlen_tail_evex512_2:
    vpcmpeqb k0, zmm16, zmmword ptr [rax]
    kortestq k0, k0
    jne .Lstrlen_tail_evex512_4
    add rax, 64
    mov rdi, rax
    test eax, 255
    jne .Lstrlen_tail_evex512_2
    .balign 32
.Lstrlen_tail_evex512_3:
    vmovdqa64 zmm21, zmmword ptr [rax]
    vmovdqa64 zmm20, zmmword ptr [rax + 64]
    vmovdqa64 zmm19, zmmword ptr [rax + 128]
    vmovdqa64 zmm18, zmmword ptr [rax + 192]
    vpminub zmm17, zmm21, zmm20
    vpminub zmm16, zmm19, zmm18
    vpminub zmm16, zmm17, zmm16
    vptestnmb k0, zmm16, zmm16
    kortestq k0, k0
    jne .Lstrlen_tail_evex512_5
    add rax, 256
    jmp .Lstrlen_tail_evex512_3
.Lstrlen_tail_evex512_4:
    kmovq rax, k0
    {disp32} jmp .Lstrlen_tail_evex512_0
.Lstrlen_tail_evex512_5:
    sub rax, rsi
    vptestnmb k0, zmm21, zmm21
    kmovq rcx, k0
    test rcx, rcx
    je .Lstrlen_tail_evex512_6
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    ret
.Lstrlen_tail_evex512_6:
    vptestnmb k0, zmm20, zmm20
    kmovq rcx, k0
    test rcx, rcx
    je .Lstrlen_tail_evex512_7
    tzcnt rcx, rcx
    add rcx, 64
    lea rax, [rax + rcx]
    ret
.Lstrlen_tail_evex512_7:
    vptestnmb k0, zmm19, zmm19
    kmovq rcx, k0
    test rcx, rcx
    je .Lstrlen_tail_evex512_8
    tzcnt rcx, rcx
    sub rcx, -128
    lea rax, [rax + rcx]
    ret
.Lstrlen_tail_evex512_8:
    vptestnmb k0, zmm18, zmm18
    kmovq rcx, k0
    tzcnt rcx, rcx
    add rcx, 192
    lea rax, [rax + rcx]
    ret
.size strlen_tail_evex512, . - strlen_tail_evex512

.subsection 174
.balign 64, 0xcc
.type jcc.strlen_tail_avx2, @function
jcc.strlen_tail_avx2:
    vpxor xmm6, xmm6, xmm6
    mov rax, rdi
    and rax, -32
    vpcmpeqb ymm0, ymm6, ymmword ptr [rax]
    vpmovmskb ecx, ymm0
    shrx ecx, ecx, edi
    test ecx, ecx
    je .Ljcc.strlen_tail_avx2_1
.Ljcc.strlen_tail_avx2_0:
    sub rdi, rsi
    tzcnt eax, ecx
    lea rax, [rdi + rax]
    vzeroupper
    ret
.Ljcc.strlen_tail_avx2_1:
    add rax, 32
    mov rdi, rax
    test eax, 127
    je .Ljcc.strlen_tail_avx2_3
    .balign 32
.Ljcc.strlen_tail_avx2_2:
    vpcmpeqb ymm0, ymm6, ymmword ptr [rax]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Ljcc.strlen_tail_avx2_0
    add rax, 32
    mov rdi, rax
    test eax, 127
    jne .Ljcc.strlen_tail_avx2_2
    .balign 32
.Ljcc.strlen_tail_avx2_3:
    vmovdqa ymm5, ymmword ptr [rax]
    vmovdqa ymm4, ymmword ptr [rax + 32]
    vmovdqa ymm3, ymmword ptr [rax + 64]
    vmovdqa ymm2, ymmword ptr [rax + 96]
    vpminub ymm1, ymm5, ymm4
    vpminub ymm0, ymm3, ymm2
    vpminub ymm0, ymm1, ymm0
    vpcmpeqb ymm0, ymm0, ymm6
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Ljcc.strlen_tail_avx2_4
    sub rax, -128
    jmp .Ljcc.strlen_tail_avx2_3
.Ljcc.strlen_tail_avx2_4:
    sub rax, rsi
    vpcmpeqb ymm0, ymm5, ymm6
    vpmovmskb ecx, ymm0
    .balign 32
    test ecx, ecx
    je .Ljcc.strlen_tail_avx2_5
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
.Ljcc.strlen_tail_avx2_5:
    vpcmpeqb ymm0, ymm4, ymm6
    vpmovmskb ecx, ymm0
    test ecx, ecx
    je .Ljcc.strlen_tail_avx2_6
    tzcnt ecx, ecx
    add rcx, 32
    lea rax, [rax + rcx]
    vzeroupper
    ret
.Ljcc.strlen_tail_avx2_6:
    vpcmpeqb ymm0, ymm3, ymm6
    vpmovmskb ecx, ymm0
    test ecx, ecx
    je .Ljcc.strlen_tail_avx2_7
    tzcnt ecx, ecx
    add rcx, 64
    lea rax, [rax + rcx]
    vzeroupper
    ret
.Ljcc.strlen_tail_avx2_7:
    vpcmpeqb ymm0, ymm2, ymm6
    vpmovmskb ecx, ymm0
    tzcnt ecx, ecx
    add rcx, 96
    lea rax, [rax + rcx]
    vzeroupper
    .balign 32
    ret
.size jcc.strlen_tail_avx2, . - jcc.strlen_tail_avx2

.subsection 175
.balign 64, 0xcc
.type jcc.strlen_tail_evex512, @function
jcc.strlen_tail_evex512:
    vpxord xmm16, xmm16, xmm16
    mov rcx, rdi
    and rcx, -64
    vpcmpeqb k0, zmm16, zmmword ptr [rcx]
    kmovq rax, k0
    shrx rax, rax, rdi
    .balign 32
    test rax, rax
    je .Ljcc.strlen_tail_evex512_1
.Ljcc.strlen_tail_evex512_0:
    sub rdi, rsi
    tzcnt rax, rax
    lea rax, [rdi + rax]
    ret
.Ljcc.strlen_tail_evex512_1:
    lea rax, [rcx + 64]
    mov rdi, rax
    .balign 32
    test eax, 255
    je .Ljcc.strlen_tail_evex512_3
    .balign 16
.Ljcc.strlen_tail_evex512_2:
    vpcmpeqb k0, zmm16, zmmword ptr [rax]
    kortestq k0, k0
    jne .Ljcc.strlen_tail_evex512_4
    add rax, 64
    mov rdi, rax
    test eax, 255
    jne .Ljcc.strlen_tail_evex512_2
    .balign 16
.Ljcc.strlen_tail_evex512_3:
    vmovdqa64 zmm21, zmmword ptr [rax]
    vmovdqa64 zmm20, zmmword ptr [rax + 64]
    vmovdqa64 zmm19, zmmword ptr [rax + 128]
    vmovdqa64 zmm18, zmmword ptr [rax + 192]
    vpminub zmm17, zmm21, zmm20
    vpminub zmm16, zmm19, zmm18
    vpminub zmm16, zmm17, zmm16
    vptestnmb k0, zmm16, zmm16
    kortestq k0, k0
    jne .Ljcc.strlen_tail_evex512_5
    add rax, 256
    jmp .Ljcc.strlen_tail_evex512_3
.Ljcc.strlen_tail_evex512_4:
    kmovq rax, k0
    {disp32} jmp .Ljcc.strlen_tail_evex512_0
.Ljcc.strlen_tail_evex512_5:
    sub rax, rsi
    vptestnmb k0, zmm21, zmm21
    kmovq rcx, k0
    test rcx, rcx
    je .Ljcc.strlen_tail_evex512_6
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    ret
.Ljcc.strlen_tail_evex512_6:
    vptestnmb k0, zmm20, zmm20
    kmovq rcx, k0
    test rcx, rcx
    je .Ljcc.strlen_tail_evex512_7
    tzcnt rcx, rcx
    add rcx, 64
    lea rax, [rax + rcx]
    ret
.Ljcc.strlen_tail_evex512_7:
    vptestnmb k0, zmm19, zmm19
    kmovq rcx, k0
    test rcx, rcx
    je .Ljcc.strlen_tail_evex512_8
    tzcnt rcx, rcx
    sub rcx, -128
    lea rax, [rax + rcx]
    ret
.Ljcc.strlen_tail_evex512_8:
    vptestnmb k0, zmm18, zmm18
    kmovq rcx, k0
    tzcnt rcx, rcx
    add rcx, 192
    lea rax, [rax + rcx]
    ret
.size jcc.strlen_tail_evex512, . - jcc.strlen_tail_evex512
