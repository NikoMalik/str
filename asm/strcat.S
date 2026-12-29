.subsection 6
.balign 64, 0xcc
.globl str_strcat
.type str_strcat, @function
str_strcat:
    jmp qword ptr [rip + .Lslot_strcat]
.size str_strcat, . - str_strcat

.subsection 22
.balign 64, 0xcc
.type base.strcat_sse2, @function
base.strcat_sse2:
    mov r9, rdi
    mov r8, rsi
    call base.strlen_sse2
    lea rdi, [r9 + rax]
    mov rsi, r8
    call base.strcpy_sse2
    mov rax, r9
    ret
.size base.strcat_sse2, . - base.strcat_sse2

.subsection 34
.balign 64, 0xcc
.type sse42.strcat_sse2, @function
sse42.strcat_sse2:
    mov r9, rdi
    mov r8, rsi
    call sse42.strlen_sse2
    lea rdi, [r9 + rax]
    mov rsi, r8
    call sse42.strcpy_sse2
    mov rax, r9
    ret
.size sse42.strcat_sse2, . - sse42.strcat_sse2

.subsection 46
.balign 64, 0xcc
.space 32, 0xcc
.type avx2.strcat_avx2, @function
avx2.strcat_avx2:
    mov eax, edi
    mov ecx, esi
    and eax, 4095
    and ecx, 4095
    cmp eax, ecx
    cmovb eax, ecx
    cmp eax, 4064
    ja .Lavx2.strcat_avx2_2
    vpxor xmm2, xmm2, xmm2
    vpcmpeqb ymm0, ymm2, ymmword ptr [rdi]
    vpmovmskb ecx, ymm0
    vmovdqu ymm1, ymmword ptr [rsi]
    vpcmpeqb ymm0, ymm1, ymm2
    vpmovmskb edx, ymm0
    mov rax, rdi
    test ecx, ecx
    je .Lavx2.strcat_avx2_3
.Lavx2.strcat_avx2_0:
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    test edx, edx
    je .Lavx2.strcat_avx2_4
    tzcnt ecx, edx
    cmp ecx, 15
    jae .Lavx2.strcat_avx2_5
    cmp ecx, 3
    jb .Lavx2.strcat_avx2_1
    lea edx, [rcx + 1]
    and edx, 8
    shr edx, 1
    mov r8d, dword ptr [rsi + rdx]
    mov r9d, dword ptr [rsi + rcx - 3]
    vmovd dword ptr [rax], xmm1
    mov dword ptr [rax + rdx], r8d
    mov dword ptr [rax + rcx - 3], r9d
    sub rcx, rdx
    mov r8d, dword ptr [rsi + rcx - 3]
    mov dword ptr [rax + rcx - 3], r8d
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.strcat_avx2_1:
    lea edx, [rcx + 1]
    shr edx, 1
    movzx r8d, byte ptr [rsi]
    movzx r9d, byte ptr [rsi + rdx]
    mov byte ptr [rax], r8b
    mov byte ptr [rax + rdx], r9b
    mov byte ptr [rax + rcx], 0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.strcat_avx2_2:
    jmp avx2.strcat_page
.Lavx2.strcat_avx2_3:
    and rax, -32
    vpcmpeqb ymm0, ymm2, ymmword ptr [rax + 32]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2.strcat_avx2_8
    vpcmpeqb ymm0, ymm2, ymmword ptr [rax + 64]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2.strcat_avx2_9
    vpcmpeqb ymm0, ymm2, ymmword ptr [rax + 96]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2.strcat_avx2_10
    vpcmpeqb ymm0, ymm2, ymmword ptr [rax + 128]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2.strcat_avx2_11
    mov rdx, rsi
    lea rsi, [rax + 160]
    vzeroupper
    jmp avx2.strcat_long
.Lavx2.strcat_avx2_4:
    vmovdqu ymmword ptr [rax], ymm1
    mov rcx, rsi
    and rcx, -32
    lea r8, [rcx + 32]
    vmovdqa ymm1, ymmword ptr [r8]
    vpcmpeqb ymm0, ymm1, ymm2
    vpmovmskb edx, ymm0
    sub r8, rsi
    test edx, edx
    jne .Lavx2.strcat_avx2_12
    vmovdqu ymmword ptr [rax + r8], ymm1
    lea r8, [rcx + 64]
    vmovdqa ymm1, ymmword ptr [r8]
    vpcmpeqb ymm0, ymm1, ymm2
    vpmovmskb edx, ymm0
    sub r8, rsi
    test edx, edx
    jne .Lavx2.strcat_avx2_12
    vmovdqu ymmword ptr [rax + r8], ymm1
    lea r8, [rcx + 96]
    vmovdqa ymm0, ymmword ptr [r8]
    vpcmpeqb ymm1, ymm0, ymm2
    vpmovmskb edx, ymm1
    sub r8, rsi
    test edx, edx
    jne .Lavx2.strcat_avx2_12
    vmovdqu ymmword ptr [rax + r8], ymm0
    mov rdx, rsi
    sub rcx, -128
    mov rsi, rax
    vzeroupper
    jmp avx2.strcat_copy_long
.Lavx2.strcat_avx2_5:
    vmovdqu xmm0, xmmword ptr [rsi + rcx - 15]
    vmovdqu xmmword ptr [rax], xmm1
    vmovdqu xmmword ptr [rax + rcx - 15], xmm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.strcat_avx2_8:
    add rax, 32
    jmp .Lavx2.strcat_avx2_0
.Lavx2.strcat_avx2_9:
    add rax, 64
    jmp .Lavx2.strcat_avx2_0
.Lavx2.strcat_avx2_10:
    add rax, 96
    jmp .Lavx2.strcat_avx2_0
.Lavx2.strcat_avx2_11:
    sub rax, -128
    jmp .Lavx2.strcat_avx2_0
.Lavx2.strcat_avx2_12:
    tzcnt ecx, edx
    lea rdx, [rsi + r8]
    vmovdqu ymm0, ymmword ptr [rdx + rcx - 31]
    lea rax, [rax + r8]
    vmovdqu ymmword ptr [rax + rcx - 31], ymm0
    mov rax, rdi
    vzeroupper
    ret
.size avx2.strcat_avx2, . - avx2.strcat_avx2

.subsection 58
.balign 64, 0xcc
.space 32, 0xcc
.type avx2_jcc.strcat_avx2_jcc, @function
avx2_jcc.strcat_avx2_jcc:
    mov eax, edi
    mov ecx, esi
    and eax, 4095
    and ecx, 4095
    cmp eax, ecx
    cmovb eax, ecx
    cmp eax, 4064
    ja .Lavx2_jcc.strcat_avx2_jcc_2
    vpxor xmm2, xmm2, xmm2
    vpcmpeqb ymm0, ymm2, ymmword ptr [rdi]
    vpmovmskb ecx, ymm0
    vmovdqu ymm1, ymmword ptr [rsi]
    vpcmpeqb ymm0, ymm1, ymm2
    vpmovmskb edx, ymm0
    mov rax, rdi
    test ecx, ecx
    je .Lavx2_jcc.strcat_avx2_jcc_3
.Lavx2_jcc.strcat_avx2_jcc_0:
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    test edx, edx
    je .Lavx2_jcc.strcat_avx2_jcc_4
    tzcnt ecx, edx
    cmp ecx, 15
    jae .Lavx2_jcc.strcat_avx2_jcc_5
    .balign 32
    cmp ecx, 3
    jb .Lavx2_jcc.strcat_avx2_jcc_1
    lea edx, [rcx + 1]
    and edx, 8
    shr edx, 1
    mov r8d, dword ptr [rsi + rdx]
    mov r9d, dword ptr [rsi + rcx - 3]
    vmovd dword ptr [rax], xmm1
    mov dword ptr [rax + rdx], r8d
    mov dword ptr [rax + rcx - 3], r9d
    sub rcx, rdx
    mov r8d, dword ptr [rsi + rcx - 3]
    mov dword ptr [rax + rcx - 3], r8d
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.strcat_avx2_jcc_1:
    lea edx, [rcx + 1]
    shr edx, 1
    movzx r8d, byte ptr [rsi]
    movzx r9d, byte ptr [rsi + rdx]
    mov byte ptr [rax], r8b
    mov byte ptr [rax + rdx], r9b
    mov byte ptr [rax + rcx], 0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.strcat_avx2_jcc_2:
    jmp avx2_jcc.strcat_page_jcc
.Lavx2_jcc.strcat_avx2_jcc_3:
    and rax, -32
    vpcmpeqb ymm0, ymm2, ymmword ptr [rax + 32]
    vpmovmskb ecx, ymm0
    .balign 32
    test ecx, ecx
    jne .Lavx2_jcc.strcat_avx2_jcc_8
    vpcmpeqb ymm0, ymm2, ymmword ptr [rax + 64]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2_jcc.strcat_avx2_jcc_9
    vpcmpeqb ymm0, ymm2, ymmword ptr [rax + 96]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2_jcc.strcat_avx2_jcc_10
    vpcmpeqb ymm0, ymm2, ymmword ptr [rax + 128]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2_jcc.strcat_avx2_jcc_11
    mov rdx, rsi
    lea rsi, [rax + 160]
    vzeroupper
    .balign 32
    jmp avx2_jcc.strcat_long_jcc
.Lavx2_jcc.strcat_avx2_jcc_4:
    vmovdqu ymmword ptr [rax], ymm1
    mov rcx, rsi
    and rcx, -32
    lea r8, [rcx + 32]
    vmovdqa ymm1, ymmword ptr [r8]
    vpcmpeqb ymm0, ymm1, ymm2
    vpmovmskb edx, ymm0
    sub r8, rsi
    test edx, edx
    jne .Lavx2_jcc.strcat_avx2_jcc_12
    vmovdqu ymmword ptr [rax + r8], ymm1
    lea r8, [rcx + 64]
    vmovdqa ymm1, ymmword ptr [r8]
    vpcmpeqb ymm0, ymm1, ymm2
    vpmovmskb edx, ymm0
    sub r8, rsi
    test edx, edx
    jne .Lavx2_jcc.strcat_avx2_jcc_12
    vmovdqu ymmword ptr [rax + r8], ymm1
    lea r8, [rcx + 96]
    vmovdqa ymm0, ymmword ptr [r8]
    vpcmpeqb ymm1, ymm0, ymm2
    vpmovmskb edx, ymm1
    sub r8, rsi
    test edx, edx
    jne .Lavx2_jcc.strcat_avx2_jcc_12
    vmovdqu ymmword ptr [rax + r8], ymm0
    mov rdx, rsi
    sub rcx, -128
    mov rsi, rax
    vzeroupper
    .balign 32
    jmp avx2_jcc.strcat_copy_long_jcc
.Lavx2_jcc.strcat_avx2_jcc_5:
    vmovdqu xmm0, xmmword ptr [rsi + rcx - 15]
    vmovdqu xmmword ptr [rax], xmm1
    vmovdqu xmmword ptr [rax + rcx - 15], xmm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.strcat_avx2_jcc_8:
    add rax, 32
    jmp .Lavx2_jcc.strcat_avx2_jcc_0
.Lavx2_jcc.strcat_avx2_jcc_9:
    add rax, 64
    jmp .Lavx2_jcc.strcat_avx2_jcc_0
.Lavx2_jcc.strcat_avx2_jcc_10:
    add rax, 96
    jmp .Lavx2_jcc.strcat_avx2_jcc_0
    .balign 32
.Lavx2_jcc.strcat_avx2_jcc_11:
    sub rax, -128
    jmp .Lavx2_jcc.strcat_avx2_jcc_0
.Lavx2_jcc.strcat_avx2_jcc_12:
    tzcnt ecx, edx
    lea rdx, [rsi + r8]
    vmovdqu ymm0, ymmword ptr [rdx + rcx - 31]
    lea rax, [rax + r8]
    vmovdqu ymmword ptr [rax + rcx - 31], ymm0
    mov rax, rdi
    vzeroupper
    ret
.size avx2_jcc.strcat_avx2_jcc, . - avx2_jcc.strcat_avx2_jcc

.subsection 70
.balign 64, 0xcc
.type evex.strcat_evex, @function
evex.strcat_evex:
    mov eax, edi
    or eax, esi
    and eax, 4095
    cmp eax, 4064
    ja .Levex.strcat_evex_0
    vpxord xmm16, xmm16, xmm16
    vpcmpeqb k0, ymm16, ymmword ptr [rdi]
    kmovd eax, k0
    test eax, eax
    je .Levex.strcat_evex_0
    vmovdqu64 ymm16, ymmword ptr [rsi]
    vptestnmb k0, ymm16, ymm16
    kmovd ecx, k0
    test ecx, ecx
    je .Levex.strcat_evex_0
    tzcnt r8d, eax
    blsmsk edx, ecx
    lea rax, [rdi + r8]
    and eax, 4095
    cmp eax, 4064
    ja .Levex.strcat_evex_1
    kmovd k1, edx
    vmovdqu8 ymmword ptr [rdi + r8]{k1}, ymm16
    mov rax, rdi
    ret
.Levex.strcat_evex_0:
    jmp evex.simd_strcat_long
.Levex.strcat_evex_1:
    tzcnt eax, ecx
    lea rcx, [rax + 1]
    mov eax, 32
    sub rax, rcx
    shlx eax, edx, eax
    kmovd k1, eax
    vmovdqu8 ymm16{k1}{z}, ymmword ptr [rsi + rcx - 32]
    lea rax, [rdi + r8]
    vmovdqu8 ymmword ptr [rax + rcx - 32]{k1}, ymm16
    mov rax, rdi
    ret
.size evex.strcat_evex, . - evex.strcat_evex

.subsection 82
.balign 64, 0xcc
.type evex_jcc.strcat_evex_jcc, @function
evex_jcc.strcat_evex_jcc:
    mov eax, edi
    or eax, esi
    and eax, 4095
    cmp eax, 4064
    ja .Levex_jcc.strcat_evex_jcc_0
    vpxord xmm16, xmm16, xmm16
    vpcmpeqb k0, ymm16, ymmword ptr [rdi]
    kmovd eax, k0
    test eax, eax
    je .Levex_jcc.strcat_evex_jcc_0
    vmovdqu64 ymm16, ymmword ptr [rsi]
    vptestnmb k0, ymm16, ymm16
    kmovd ecx, k0
    test ecx, ecx
    je .Levex_jcc.strcat_evex_jcc_0
    tzcnt r8d, eax
    blsmsk edx, ecx
    lea rax, [rdi + r8]
    and eax, 4095
    cmp eax, 4064
    ja .Levex_jcc.strcat_evex_jcc_1
    kmovd k1, edx
    vmovdqu8 ymmword ptr [rdi + r8]{k1}, ymm16
    mov rax, rdi
    ret
.Levex_jcc.strcat_evex_jcc_0:
    jmp evex_jcc.simd_strcat_long_jcc
.Levex_jcc.strcat_evex_jcc_1:
    tzcnt eax, ecx
    lea rcx, [rax + 1]
    mov eax, 32
    sub rax, rcx
    shlx eax, edx, eax
    kmovd k1, eax
    vmovdqu8 ymm16{k1}{z}, ymmword ptr [rsi + rcx - 32]
    lea rax, [rdi + r8]
    vmovdqu8 ymmword ptr [rax + rcx - 32]{k1}, ymm16
    mov rax, rdi
    ret
.size evex_jcc.strcat_evex_jcc, . - evex_jcc.strcat_evex_jcc

.subsection 94
.balign 64, 0xcc
.space 16, 0xcc
.type evex512.strcat_evex512, @function
evex512.strcat_evex512:
    mov eax, edi
    or eax, esi
    and eax, 4095
    cmp eax, 4032
    ja .Levex512.strcat_evex512_0
    vpxord xmm16, xmm16, xmm16
    vpcmpeqb k0, zmm16, zmmword ptr [rdi]
    kmovq rax, k0
    test rax, rax
    je .Levex512.strcat_evex512_0
    vmovdqu64 zmm16, zmmword ptr [rsi]
    vptestnmb k0, zmm16, zmm16
    kmovq rcx, k0
    test rcx, rcx
    je .Levex512.strcat_evex512_0
    tzcnt r8, rax
    blsmsk rdx, rcx
    lea rax, [rdi + r8]
    and eax, 4095
    cmp eax, 4032
    ja .Levex512.strcat_evex512_1
    kmovq k1, rdx
    vmovdqu8 zmmword ptr [rdi + r8]{k1}, zmm16
    mov rax, rdi
    ret
.Levex512.strcat_evex512_0:
    jmp evex512.simd_strcat_long
.Levex512.strcat_evex512_1:
    tzcnt rax, rcx
    lea rcx, [rax + 1]
    mov eax, 64
    sub rax, rcx
    shlx rax, rdx, rax
    kmovq k1, rax
    vmovdqu8 zmm16{k1}{z}, zmmword ptr [rsi + rcx - 64]
    lea rax, [rdi + r8]
    vmovdqu8 zmmword ptr [rax + rcx - 64]{k1}, zmm16
    mov rax, rdi
    ret
.size evex512.strcat_evex512, . - evex512.strcat_evex512

.subsection 185
.balign 64, 0xcc
.type avx2.strcat_long, @function
avx2.strcat_long:
    mov r9, rdi
    mov rdi, rsi
    mov rsi, r9
    call strlen_tail_avx2
    lea rdi, [r9 + rax]
    mov rsi, rdx
    call avx2.strcpy_avx2
    mov rax, r9
    ret
.size avx2.strcat_long, . - avx2.strcat_long

.subsection 186
.balign 64, 0xcc
.type avx2.strcat_copy_long, @function
avx2.strcat_copy_long:
    mov r9, rdi
    mov rdi, rsi
    mov rsi, rdx
    mov rdx, rcx
    call strcpy_long_avx2
    mov rax, r9
    ret
.size avx2.strcat_copy_long, . - avx2.strcat_copy_long

.subsection 187
.balign 64, 0xcc
.space 32, 0xcc
.type avx2.strcat_page, @function
avx2.strcat_page:
    mov r9, rdi
    vpxor xmm1, xmm1, xmm1
    mov rax, r9
    and rax, -32
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax]
    vpmovmskb ecx, ymm0
    shrx ecx, ecx, r9d
    test ecx, ecx
    je .Lavx2.strcat_page_1
    mov rax, r9
.Lavx2.strcat_page_0:
    tzcnt ecx, ecx
    lea rdi, [rax + rcx]
    vzeroupper
    call avx2.strcpy_avx2
    mov rax, r9
    ret
.Lavx2.strcat_page_1:
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 32]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2.strcat_page_2
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 64]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2.strcat_page_3
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 96]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2.strcat_page_4
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 128]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2.strcat_page_5
    mov rdx, rsi
    lea rsi, [rax + 160]
    vzeroupper
    jmp avx2.strcat_long
.Lavx2.strcat_page_2:
    add rax, 32
    jmp .Lavx2.strcat_page_0
.Lavx2.strcat_page_3:
    add rax, 64
    jmp .Lavx2.strcat_page_0
.Lavx2.strcat_page_4:
    add rax, 96
    jmp .Lavx2.strcat_page_0
.Lavx2.strcat_page_5:
    sub rax, -128
    jmp .Lavx2.strcat_page_0
.size avx2.strcat_page, . - avx2.strcat_page

.subsection 192
.balign 64, 0xcc
.type avx2_jcc.strcat_long_jcc, @function
avx2_jcc.strcat_long_jcc:
    mov r9, rdi
    mov rdi, rsi
    mov rsi, r9
    call jcc.strlen_tail_avx2
    lea rdi, [r9 + rax]
    mov rsi, rdx
    call avx2_jcc.strcpy_avx2_jcc
    mov rax, r9
    ret
.size avx2_jcc.strcat_long_jcc, . - avx2_jcc.strcat_long_jcc

.subsection 193
.balign 64, 0xcc
.type avx2_jcc.strcat_copy_long_jcc, @function
avx2_jcc.strcat_copy_long_jcc:
    mov r9, rdi
    mov rdi, rsi
    mov rsi, rdx
    mov rdx, rcx
    call jcc.strcpy_long_avx2
    mov rax, r9
    ret
.size avx2_jcc.strcat_copy_long_jcc, . - avx2_jcc.strcat_copy_long_jcc

.subsection 194
.balign 64, 0xcc
.space 32, 0xcc
.type avx2_jcc.strcat_page_jcc, @function
avx2_jcc.strcat_page_jcc:
    mov r9, rdi
    vpxor xmm1, xmm1, xmm1
    mov rax, r9
    and rax, -32
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax]
    vpmovmskb ecx, ymm0
    shrx ecx, ecx, r9d
    test ecx, ecx
    je .Lavx2_jcc.strcat_page_jcc_1
    mov rax, r9
.Lavx2_jcc.strcat_page_jcc_0:
    tzcnt ecx, ecx
    lea rdi, [rax + rcx]
    vzeroupper
    call avx2_jcc.strcpy_avx2_jcc
    mov rax, r9
    ret
.Lavx2_jcc.strcat_page_jcc_1:
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 32]
    vpmovmskb ecx, ymm0
    .balign 32
    test ecx, ecx
    jne .Lavx2_jcc.strcat_page_jcc_2
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 64]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2_jcc.strcat_page_jcc_3
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 96]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2_jcc.strcat_page_jcc_4
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax + 128]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .Lavx2_jcc.strcat_page_jcc_5
    mov rdx, rsi
    lea rsi, [rax + 160]
    vzeroupper
    .balign 32
    jmp avx2_jcc.strcat_long_jcc
.Lavx2_jcc.strcat_page_jcc_2:
    add rax, 32
    jmp .Lavx2_jcc.strcat_page_jcc_0
.Lavx2_jcc.strcat_page_jcc_3:
    add rax, 64
    jmp .Lavx2_jcc.strcat_page_jcc_0
.Lavx2_jcc.strcat_page_jcc_4:
    add rax, 96
    jmp .Lavx2_jcc.strcat_page_jcc_0
.Lavx2_jcc.strcat_page_jcc_5:
    sub rax, -128
    jmp .Lavx2_jcc.strcat_page_jcc_0
.size avx2_jcc.strcat_page_jcc, . - avx2_jcc.strcat_page_jcc

.subsection 199
.balign 64, 0xcc
.type evex.simd_strcat_long, @function
evex.simd_strcat_long:
    mov r8, rdi
    mov rdx, rsi
    call evex.strlen_evex512
    lea rdi, [r8 + rax]
    mov rsi, rdx
    call evex.strcpy_evex
    mov rax, r8
    ret
.size evex.simd_strcat_long, . - evex.simd_strcat_long

.subsection 204
.balign 64, 0xcc
.type evex_jcc.simd_strcat_long_jcc, @function
evex_jcc.simd_strcat_long_jcc:
    mov r8, rdi
    mov rdx, rsi
    call evex_jcc.strlen_evex512_jcc
    lea rdi, [r8 + rax]
    mov rsi, rdx
    call evex_jcc.strcpy_evex_jcc
    mov rax, r8
    ret
.size evex_jcc.simd_strcat_long_jcc, . - evex_jcc.simd_strcat_long_jcc

.subsection 206
.balign 64, 0xcc
.type evex512.simd_strcat_long, @function
evex512.simd_strcat_long:
    mov r8, rdi
    mov rdx, rsi
    call evex512.strlen_evex512
    lea rdi, [r8 + rax]
    mov rsi, rdx
    call evex512.strcpy_evex512
    mov rax, r8
    ret
.size evex512.simd_strcat_long, . - evex512.simd_strcat_long
