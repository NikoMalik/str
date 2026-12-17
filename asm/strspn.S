.subsection 8
.balign 64, 0xcc
.globl str_strspn
.type str_strspn, @function
str_strspn:
.Llocal_str_strspn:
    jmp qword ptr [rip + .Lslot_strspn]
.size str_strspn, . - str_strspn

.subsection 21
.balign 64, 0xcc
.type base.strspn_sse2, @function
base.strspn_sse2:
    cmp byte ptr [rsi], 0
    je .Lbase.strspn_sse2_0
    cmp byte ptr [rsi + 1], 0
    jne .Lbase.strspn_sse2_1
    movzx edx, byte ptr [rsi]
    mov rsi, rdi
    jmp strspn_1_sse2
.Lbase.strspn_sse2_0:
    xor eax, eax
    ret
.Lbase.strspn_sse2_1:
    cmp byte ptr [rsi + 2], 0
    jne .Lbase.strspn_sse2_2
    movzx edx, byte ptr [rsi]
    movzx ecx, byte ptr [rsi + 1]
    mov rsi, rdi
    jmp strspn_2_sse2
.Lbase.strspn_sse2_2:
    jmp base.strspn_table
.size base.strspn_sse2, . - base.strspn_sse2

.subsection 33
.balign 64, 0xcc
.space 32, 0xcc
.type sse42.strspn_sse42, @function
sse42.strspn_sse42:
    cmp byte ptr [rsi], 0
    je .Lsse42.strspn_sse42_3
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Lsse42.strspn_sse42_4
    movdqu xmm3, xmmword ptr [rsi]
.Lsse42.strspn_sse42_0:
    pxor xmm5, xmm5
    movdqa xmm0, xmm3
    pcmpeqb xmm0, xmm5
    pmovmskb r8d, xmm0
    test r8d, r8d
    je .Lsse42.strspn_sse42_5
.Lsse42.strspn_sse42_1:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lsse42.strspn_sse42_9
    movdqu xmm0, xmmword ptr [rdi]
    mov eax, 16
.Lsse42.strspn_sse42_2:
    pcmpistri xmm3, xmm0, 16
    cmp rcx, rax
    jae .Lsse42.strspn_sse42_10
    mov rax, rcx
    ret
.Lsse42.strspn_sse42_3:
    xor eax, eax
    ret
.Lsse42.strspn_sse42_4:
    movdqa xmm2, xmmword ptr [rip + .LCPI0]
    pxor xmm1, xmm1
    mov eax, esi
    and eax, 15
    movd xmm0, eax
    pshufb xmm0, xmm1
    paddb xmm0, xmm2
    movdqa xmm3, xmm0
    pcmpgtb xmm3, xmmword ptr [rip + .LCPI1]
    por xmm0, xmm3
    mov rcx, rsi
    and rcx, -16
    movdqa xmm3, xmmword ptr [rcx]
    pshufb xmm3, xmm0
    mov ecx, 16
    sub rcx, rax
    movdqa xmm0, xmm3
    pcmpeqb xmm0, xmm1
    pmovmskb edx, xmm0
    mov eax, 1
    shl eax, cl
    dec eax
    test edx, eax
    jne .Lsse42.strspn_sse42_0
    movd xmm0, ecx
    pshufb xmm0, xmm1
    psubb xmm2, xmm0
    movdqa xmm0, xmmword ptr [rsi + rcx]
    pshufb xmm0, xmm2
    por xmm0, xmm3
    movdqa xmm3, xmm0
    jmp .Lsse42.strspn_sse42_0
.Lsse42.strspn_sse42_5:
    lea rax, [rsi + 16]
    cmp byte ptr [rax], 0
    je .Lsse42.strspn_sse42_1
    mov ecx, eax
    and ecx, 4095
    cmp ecx, 4080
    ja .Lsse42.strspn_sse42_12
    movdqu xmm3, xmmword ptr [rax]
.Lsse42.strspn_sse42_6:
    movdqa xmm0, xmm3
    pcmpeqb xmm0, xmm5
    pmovmskb eax, xmm0
    test eax, eax
    je .Lsse42.strspn_sse42_13
.Lsse42.strspn_sse42_7:
    movdqu xmm2, xmmword ptr [rsi]
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lsse42.strspn_sse42_14
    movdqu xmm1, xmmword ptr [rdi]
    mov ecx, 16
.Lsse42.strspn_sse42_8:
    pcmpistrm xmm2, xmm1, 16
    movd edx, xmm0
    pcmpistrm xmm3, xmm1, 16
    movd eax, xmm0
    and edx, eax
    or edx, 0x10000
    tzcnt eax, edx
    cmp rax, rcx
    jae .Lsse42.strspn_sse42_15
    ret
.Lsse42.strspn_sse42_9:
    movdqa xmm2, xmmword ptr [rip + .LCPI0]
    mov ecx, edi
    and ecx, 15
    mov rax, rdi
    and rax, -16
    movdqa xmm0, xmmword ptr [rax]
    movd xmm1, ecx
    pshufb xmm1, xmm5
    paddb xmm1, xmm2
    movdqa xmm2, xmm1
    pcmpgtb xmm2, xmmword ptr [rip + .LCPI1]
    por xmm1, xmm2
    pshufb xmm0, xmm1
    mov eax, 16
    sub rax, rcx
    jmp .Lsse42.strspn_sse42_2
.Lsse42.strspn_sse42_10:
    cmp eax, 16
    jne .Lsse42.strspn_sse42_17
    lea rax, [rdi + 16]
    and rax, -16
.Lsse42.strspn_sse42_11:
    test r8d, 6
    je .Lsse42.strspn_sse42_19
    movd edx, xmm3
    test r8d, 2
    je .Lsse42.strspn_sse42_21
    mov rsi, rdi
    mov rdi, rax
    jmp strspn_1_sse42
.Lsse42.strspn_sse42_12:
    movdqa xmm1, xmmword ptr [rip + .LCPI0]
    mov edx, eax
    and edx, 15
    movd xmm0, edx
    pshufb xmm0, xmm5
    paddb xmm0, xmm1
    movdqa xmm2, xmm0
    pcmpgtb xmm2, xmmword ptr [rip + .LCPI1]
    por xmm0, xmm2
    mov rcx, rax
    and rcx, -16
    movdqa xmm3, xmmword ptr [rcx]
    pshufb xmm3, xmm0
    mov ecx, 16
    sub rcx, rdx
    movdqa xmm0, xmm3
    pcmpeqb xmm0, xmm5
    pmovmskb r8d, xmm0
    mov edx, 1
    shl edx, cl
    dec edx
    test r8d, edx
    jne .Lsse42.strspn_sse42_6
    movd xmm0, ecx
    pshufb xmm0, xmm5
    psubb xmm1, xmm0
    movdqa xmm0, xmmword ptr [rax + rcx]
    pshufb xmm0, xmm1
    por xmm0, xmm3
    movdqa xmm3, xmm0
    jmp .Lsse42.strspn_sse42_6
.Lsse42.strspn_sse42_13:
    cmp byte ptr [rsi + 32], 0
    je .Lsse42.strspn_sse42_7
    jmp base.strspn_table
.Lsse42.strspn_sse42_14:
    movdqa xmm4, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    movdqa xmm1, xmmword ptr [rcx]
    movd xmm0, eax
    pshufb xmm0, xmm5
    paddb xmm0, xmm4
    movdqa xmm4, xmm0
    pcmpgtb xmm4, xmmword ptr [rip + .LCPI1]
    por xmm0, xmm4
    pshufb xmm1, xmm0
    mov ecx, 16
    sub rcx, rax
    jmp .Lsse42.strspn_sse42_8
.Lsse42.strspn_sse42_15:
    lea rax, [rdi + rcx]
    cmp ecx, 16
    jne .Lsse42.strspn_sse42_16
    lea rax, [rdi + 16]
    and rax, -16
    .balign 32
.Lsse42.strspn_sse42_16:
    movdqa xmm1, xmmword ptr [rax]
    pcmpistrm xmm2, xmm1, 16
    movd edx, xmm0
    pcmpistrm xmm3, xmm1, 16
    movd ecx, xmm0
    and edx, ecx
    or edx, 0x10000
    tzcnt ecx, edx
    cmp ecx, 16
    jb .Lsse42.strspn_sse42_20
    add rax, 16
    jmp .Lsse42.strspn_sse42_16
.Lsse42.strspn_sse42_17:
    lea rax, [rdi + rax]
    jmp .Lsse42.strspn_sse42_11
    .balign 32
.Lsse42.strspn_sse42_18:
    add rax, 16
.Lsse42.strspn_sse42_19:
    movdqa xmm0, xmmword ptr [rax]
    pcmpistri xmm3, xmm0, 16
    jae .Lsse42.strspn_sse42_18
.Lsse42.strspn_sse42_20:
    sub rax, rdi
    lea rax, [rax + rcx]
    ret
.Lsse42.strspn_sse42_21:
    mov ecx, edx
    shr ecx, 8
    mov rsi, rdi
    mov rdi, rax
    jmp strspn_2_sse42
.size sse42.strspn_sse42, . - sse42.strspn_sse42

.subsection 45
.balign 64, 0xcc
.space 32, 0xcc
.type avx2.strspn_avx2, @function
avx2.strspn_avx2:
    cmp byte ptr [rsi], 0
    je .Lavx2.strspn_avx2_3
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2.strspn_avx2_4
    vmovdqu xmm0, xmmword ptr [rsi]
.Lavx2.strspn_avx2_0:
    vpxor xmm2, xmm2, xmm2
    vpcmpeqb xmm1, xmm0, xmm2
    vpmovmskb r8d, xmm1
    test r8d, r8d
    je .Lavx2.strspn_avx2_5
.Lavx2.strspn_avx2_1:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2.strspn_avx2_9
    vmovdqu xmm1, xmmword ptr [rdi]
    mov eax, 16
.Lavx2.strspn_avx2_2:
    vpcmpistri xmm0, xmm1, 16
    cmp rcx, rax
    jae .Lavx2.strspn_avx2_10
    mov rax, rcx
    ret
.Lavx2.strspn_avx2_3:
    xor eax, eax
    ret
.Lavx2.strspn_avx2_4:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    vpxor xmm1, xmm1, xmm1
    mov eax, esi
    and eax, 15
    vmovd xmm0, eax
    vpbroadcastb xmm0, xmm0
    vpaddb xmm4, xmm3, xmm0
    vpcmpgtb xmm0, xmm4, xmmword ptr [rip + .LCPI1]
    vpor xmm4, xmm4, xmm0
    mov rcx, rsi
    and rcx, -16
    vmovdqa xmm0, xmmword ptr [rcx]
    vpshufb xmm0, xmm0, xmm4
    mov ecx, 16
    sub rcx, rax
    vpcmpeqb xmm1, xmm0, xmm1
    vpmovmskb eax, xmm1
    bzhi eax, eax, ecx
    jne .Lavx2.strspn_avx2_0
    vmovd xmm1, ecx
    vpbroadcastb xmm1, xmm1
    vpsubb xmm3, xmm3, xmm1
    vmovdqa xmm1, xmmword ptr [rsi + rcx]
    vpshufb xmm1, xmm1, xmm3
    vpor xmm0, xmm0, xmm1
    jmp .Lavx2.strspn_avx2_0
.Lavx2.strspn_avx2_5:
    lea rax, [rsi + 16]
    cmp byte ptr [rax], 0
    je .Lavx2.strspn_avx2_1
    mov ecx, eax
    and ecx, 4095
    cmp ecx, 4080
    ja .Lavx2.strspn_avx2_12
    vmovdqu xmm1, xmmword ptr [rax]
.Lavx2.strspn_avx2_6:
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb edx, xmm0
    test edx, edx
    je .Lavx2.strspn_avx2_13
.Lavx2.strspn_avx2_7:
    vmovdqu xmm2, xmmword ptr [rsi]
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2.strspn_avx2_14
    vmovdqu xmm3, xmmword ptr [rdi]
    mov ecx, 16
.Lavx2.strspn_avx2_8:
    vpcmpistrm xmm2, xmm3, 16
    vmovd esi, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and esi, eax
    or esi, 0x10000
    tzcnt eax, esi
    cmp rax, rcx
    jae .Lavx2.strspn_avx2_15
    ret
.Lavx2.strspn_avx2_9:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov ecx, edi
    and ecx, 15
    mov rax, rdi
    and rax, -16
    vmovdqa xmm4, xmmword ptr [rax]
    vmovd xmm1, ecx
    vpbroadcastb xmm1, xmm1
    vpaddb xmm3, xmm3, xmm1
    vpcmpgtb xmm1, xmm3, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm3, xmm1
    vpshufb xmm1, xmm4, xmm1
    mov eax, 16
    sub rax, rcx
    jmp .Lavx2.strspn_avx2_2
.Lavx2.strspn_avx2_10:
    cmp eax, 16
    jne .Lavx2.strspn_avx2_17
    lea rax, [rdi + 16]
    and rax, -16
.Lavx2.strspn_avx2_11:
    mov r9, rax
    mov rdx, 0xfffffffffffffff
    test r8d, 6
    je .Lavx2.strspn_avx2_18
    vmovd edx, xmm0
    test r8d, 2
    je .Lavx2.strspn_avx2_19
    mov rsi, rdi
    mov rdi, rax
    jmp strspn_1_avx2
.Lavx2.strspn_avx2_12:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov ecx, eax
    and ecx, 15
    vmovd xmm0, ecx
    vpbroadcastb xmm0, xmm0
    vpaddb xmm1, xmm3, xmm0
    vpcmpgtb xmm0, xmm1, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm1, xmm0
    mov rdx, rax
    and rdx, -16
    vmovdqa xmm0, xmmword ptr [rdx]
    vpshufb xmm1, xmm0, xmm1
    mov edx, 16
    sub rdx, rcx
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb ecx, xmm0
    bzhi ecx, ecx, edx
    jne .Lavx2.strspn_avx2_6
    vmovd xmm0, edx
    vpbroadcastb xmm0, xmm0
    vpsubb xmm3, xmm3, xmm0
    vmovdqa xmm0, xmmword ptr [rax + rdx]
    vpshufb xmm0, xmm0, xmm3
    vpor xmm1, xmm1, xmm0
    jmp .Lavx2.strspn_avx2_6
.Lavx2.strspn_avx2_13:
    cmp byte ptr [rsi + 32], 0
    je .Lavx2.strspn_avx2_7
    mov rdx, rsi
    xor ecx, ecx
    mov rsi, rdi
    jmp avx2.truffle_scan_long
.Lavx2.strspn_avx2_14:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    vmovdqa xmm4, xmmword ptr [rcx]
    vmovd xmm0, eax
    vpbroadcastb xmm0, xmm0
    vpaddb xmm3, xmm3, xmm0
    vpcmpgtb xmm0, xmm3, xmmword ptr [rip + .LCPI1]
    vpor xmm0, xmm3, xmm0
    vpshufb xmm3, xmm4, xmm0
    mov ecx, 16
    sub rcx, rax
    jmp .Lavx2.strspn_avx2_8
.Lavx2.strspn_avx2_15:
    lea r9, [rdi + rcx]
    cmp ecx, 16
    jne .Lavx2.strspn_avx2_16
    lea r9, [rdi + 16]
    and r9, -16
.Lavx2.strspn_avx2_16:
    vmovdqa xmm3, xmmword ptr [r9]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Lavx2.strspn_avx2_20
    vmovdqa xmm3, xmmword ptr [r9 + 16]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Lavx2.strspn_avx2_21
    vmovdqa xmm3, xmmword ptr [r9 + 32]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Lavx2.strspn_avx2_22
    vmovdqa xmm3, xmmword ptr [r9 + 48]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    {disp32} jb .Lavx2.strspn_avx2_23
    or edx, 0x10000
    tzcnt eax, edx
    lea rdx, [rax + 16]
    mov rsi, rdi
    vmovdqa xmm0, xmm2
    xor ecx, ecx
    lea rdi, [r9 + 64]
    jmp avx2.truffle_scan32
.Lavx2.strspn_avx2_17:
    lea rax, [rdi + rax]
    jmp .Lavx2.strspn_avx2_11
    .balign 32
.Lavx2.strspn_avx2_18:
    vmovdqa xmm1, xmmword ptr [rax]
    vpcmpistri xmm0, xmm1, 16
    jb .Lavx2.strspn_avx2_20
    dec rdx
    lea rax, [rax + 16]
    mov r9, rax
    jne .Lavx2.strspn_avx2_18
    or r8d, 0x10000
    tzcnt edx, r8d
    mov rsi, rdi
    vmovdqa xmm1, xmm2
    xor ecx, ecx
    mov rdi, rax
    jmp avx2.truffle_scan32
.Lavx2.strspn_avx2_19:
    mov ecx, edx
    shr ecx, 8
    mov rsi, rdi
    mov rdi, rax
    jmp strspn_2_avx2
.Lavx2.strspn_avx2_20:
    sub r9, rdi
    lea rax, [r9 + rcx]
    ret
.Lavx2.strspn_avx2_21:
    add r9, 16
    jmp .Lavx2.strspn_avx2_20
.Lavx2.strspn_avx2_22:
    add r9, 32
    jmp .Lavx2.strspn_avx2_20
.Lavx2.strspn_avx2_23:
    add r9, 48
    jmp .Lavx2.strspn_avx2_20
.size avx2.strspn_avx2, . - avx2.strspn_avx2

.subsection 57
.balign 64, 0xcc
.space 32, 0xcc
.type avx2_jcc.strspn_avx2_jcc, @function
avx2_jcc.strspn_avx2_jcc:
    cmp byte ptr [rsi], 0
    je .Lavx2_jcc.strspn_avx2_jcc_3
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2_jcc.strspn_avx2_jcc_4
    vmovdqu xmm0, xmmword ptr [rsi]
.Lavx2_jcc.strspn_avx2_jcc_0:
    vpxor xmm2, xmm2, xmm2
    vpcmpeqb xmm1, xmm0, xmm2
    vpmovmskb r8d, xmm1
    test r8d, r8d
    je .Lavx2_jcc.strspn_avx2_jcc_5
.Lavx2_jcc.strspn_avx2_jcc_1:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2_jcc.strspn_avx2_jcc_9
    vmovdqu xmm1, xmmword ptr [rdi]
    mov eax, 16
.Lavx2_jcc.strspn_avx2_jcc_2:
    vpcmpistri xmm0, xmm1, 16
    cmp rcx, rax
    jae .Lavx2_jcc.strspn_avx2_jcc_10
    mov rax, rcx
    ret
.Lavx2_jcc.strspn_avx2_jcc_3:
    xor eax, eax
    ret
.Lavx2_jcc.strspn_avx2_jcc_4:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    vpxor xmm1, xmm1, xmm1
    mov eax, esi
    and eax, 15
    vmovd xmm0, eax
    vpbroadcastb xmm0, xmm0
    vpaddb xmm4, xmm3, xmm0
    vpcmpgtb xmm0, xmm4, xmmword ptr [rip + .LCPI1]
    vpor xmm4, xmm4, xmm0
    mov rcx, rsi
    and rcx, -16
    vmovdqa xmm0, xmmword ptr [rcx]
    vpshufb xmm0, xmm0, xmm4
    mov ecx, 16
    sub rcx, rax
    vpcmpeqb xmm1, xmm0, xmm1
    vpmovmskb eax, xmm1
    bzhi eax, eax, ecx
    jne .Lavx2_jcc.strspn_avx2_jcc_0
    vmovd xmm1, ecx
    vpbroadcastb xmm1, xmm1
    vpsubb xmm3, xmm3, xmm1
    vmovdqa xmm1, xmmword ptr [rsi + rcx]
    vpshufb xmm1, xmm1, xmm3
    vpor xmm0, xmm0, xmm1
    jmp .Lavx2_jcc.strspn_avx2_jcc_0
.Lavx2_jcc.strspn_avx2_jcc_5:
    lea rax, [rsi + 16]
    cmp byte ptr [rax], 0
    je .Lavx2_jcc.strspn_avx2_jcc_1
    mov ecx, eax
    and ecx, 4095
    cmp ecx, 4080
    ja .Lavx2_jcc.strspn_avx2_jcc_12
    vmovdqu xmm1, xmmword ptr [rax]
.Lavx2_jcc.strspn_avx2_jcc_6:
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb edx, xmm0
    .balign 32
    test edx, edx
    je .Lavx2_jcc.strspn_avx2_jcc_13
.Lavx2_jcc.strspn_avx2_jcc_7:
    vmovdqu xmm2, xmmword ptr [rsi]
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2_jcc.strspn_avx2_jcc_14
    vmovdqu xmm3, xmmword ptr [rdi]
    mov ecx, 16
.Lavx2_jcc.strspn_avx2_jcc_8:
    vpcmpistrm xmm2, xmm3, 16
    vmovd esi, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and esi, eax
    or esi, 0x10000
    tzcnt eax, esi
    cmp rax, rcx
    jae .Lavx2_jcc.strspn_avx2_jcc_15
    ret
.Lavx2_jcc.strspn_avx2_jcc_9:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov ecx, edi
    and ecx, 15
    mov rax, rdi
    and rax, -16
    vmovdqa xmm4, xmmword ptr [rax]
    vmovd xmm1, ecx
    vpbroadcastb xmm1, xmm1
    vpaddb xmm3, xmm3, xmm1
    vpcmpgtb xmm1, xmm3, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm3, xmm1
    vpshufb xmm1, xmm4, xmm1
    mov eax, 16
    sub rax, rcx
    jmp .Lavx2_jcc.strspn_avx2_jcc_2
.Lavx2_jcc.strspn_avx2_jcc_10:
    cmp eax, 16
    jne .Lavx2_jcc.strspn_avx2_jcc_17
    lea rax, [rdi + 16]
    and rax, -16
.Lavx2_jcc.strspn_avx2_jcc_11:
    mov r9, rax
    mov rdx, 0xfffffffffffffff
    test r8d, 6
    je .Lavx2_jcc.strspn_avx2_jcc_18
    vmovd edx, xmm0
    test r8d, 2
    je .Lavx2_jcc.strspn_avx2_jcc_19
    mov rsi, rdi
    mov rdi, rax
    jmp jcc.strspn_1_avx2
.Lavx2_jcc.strspn_avx2_jcc_12:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov ecx, eax
    and ecx, 15
    vmovd xmm0, ecx
    vpbroadcastb xmm0, xmm0
    vpaddb xmm1, xmm3, xmm0
    vpcmpgtb xmm0, xmm1, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm1, xmm0
    mov rdx, rax
    and rdx, -16
    vmovdqa xmm0, xmmword ptr [rdx]
    vpshufb xmm1, xmm0, xmm1
    mov edx, 16
    sub rdx, rcx
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb ecx, xmm0
    bzhi ecx, ecx, edx
    jne .Lavx2_jcc.strspn_avx2_jcc_6
    vmovd xmm0, edx
    vpbroadcastb xmm0, xmm0
    vpsubb xmm3, xmm3, xmm0
    vmovdqa xmm0, xmmword ptr [rax + rdx]
    vpshufb xmm0, xmm0, xmm3
    vpor xmm1, xmm1, xmm0
    jmp .Lavx2_jcc.strspn_avx2_jcc_6
.Lavx2_jcc.strspn_avx2_jcc_13:
    cmp byte ptr [rsi + 32], 0
    je .Lavx2_jcc.strspn_avx2_jcc_7
    mov rdx, rsi
    xor ecx, ecx
    mov rsi, rdi
    .balign 32
    jmp avx2_jcc.truffle_scan_long_jcc
.Lavx2_jcc.strspn_avx2_jcc_14:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    vmovdqa xmm4, xmmword ptr [rcx]
    vmovd xmm0, eax
    vpbroadcastb xmm0, xmm0
    vpaddb xmm3, xmm3, xmm0
    vpcmpgtb xmm0, xmm3, xmmword ptr [rip + .LCPI1]
    vpor xmm0, xmm3, xmm0
    vpshufb xmm3, xmm4, xmm0
    mov ecx, 16
    sub rcx, rax
    jmp .Lavx2_jcc.strspn_avx2_jcc_8
.Lavx2_jcc.strspn_avx2_jcc_15:
    lea r9, [rdi + rcx]
    cmp ecx, 16
    jne .Lavx2_jcc.strspn_avx2_jcc_16
    lea r9, [rdi + 16]
    and r9, -16
.Lavx2_jcc.strspn_avx2_jcc_16:
    vmovdqa xmm3, xmmword ptr [r9]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    .balign 32
    cmp ecx, 16
    jb .Lavx2_jcc.strspn_avx2_jcc_20
    vmovdqa xmm3, xmmword ptr [r9 + 16]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Lavx2_jcc.strspn_avx2_jcc_21
    vmovdqa xmm3, xmmword ptr [r9 + 32]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    .balign 32
    cmp ecx, 16
    jb .Lavx2_jcc.strspn_avx2_jcc_22
    vmovdqa xmm3, xmmword ptr [r9 + 48]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    {disp32} jb .Lavx2_jcc.strspn_avx2_jcc_23
    or edx, 0x10000
    tzcnt eax, edx
    lea rdx, [rax + 16]
    mov rsi, rdi
    vmovdqa xmm0, xmm2
    xor ecx, ecx
    lea rdi, [r9 + 64]
    jmp avx2_jcc.truffle_scan32_jcc
.Lavx2_jcc.strspn_avx2_jcc_17:
    lea rax, [rdi + rax]
    .balign 32
    jmp .Lavx2_jcc.strspn_avx2_jcc_11
    .balign 16
.Lavx2_jcc.strspn_avx2_jcc_18:
    vmovdqa xmm1, xmmword ptr [rax]
    vpcmpistri xmm0, xmm1, 16
    jb .Lavx2_jcc.strspn_avx2_jcc_20
    dec rdx
    lea rax, [rax + 16]
    mov r9, rax
    jne .Lavx2_jcc.strspn_avx2_jcc_18
    or r8d, 0x10000
    tzcnt edx, r8d
    mov rsi, rdi
    vmovdqa xmm1, xmm2
    xor ecx, ecx
    mov rdi, rax
    jmp avx2_jcc.truffle_scan32_jcc
.Lavx2_jcc.strspn_avx2_jcc_19:
    mov ecx, edx
    shr ecx, 8
    mov rsi, rdi
    mov rdi, rax
    jmp strspn_2_avx2
.Lavx2_jcc.strspn_avx2_jcc_20:
    sub r9, rdi
    lea rax, [r9 + rcx]
    ret
.Lavx2_jcc.strspn_avx2_jcc_21:
    add r9, 16
    jmp .Lavx2_jcc.strspn_avx2_jcc_20
.Lavx2_jcc.strspn_avx2_jcc_22:
    add r9, 32
    jmp .Lavx2_jcc.strspn_avx2_jcc_20
.Lavx2_jcc.strspn_avx2_jcc_23:
    add r9, 48
    jmp .Lavx2_jcc.strspn_avx2_jcc_20
.size avx2_jcc.strspn_avx2_jcc, . - avx2_jcc.strspn_avx2_jcc

.subsection 69
.balign 64, 0xcc
.space 32, 0xcc
.type evex.strspn_evex, @function
evex.strspn_evex:
    cmp byte ptr [rsi], 0
    je .Levex.strspn_evex_3
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Levex.strspn_evex_4
    vmovdqu xmm0, xmmword ptr [rsi]
.Levex.strspn_evex_0:
    vpxor xmm2, xmm2, xmm2
    vpcmpeqb xmm1, xmm0, xmm2
    vpmovmskb r8d, xmm1
    test r8d, r8d
    je .Levex.strspn_evex_5
.Levex.strspn_evex_1:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Levex.strspn_evex_9
    vmovdqu xmm1, xmmword ptr [rdi]
    mov eax, 16
.Levex.strspn_evex_2:
    vpcmpistri xmm0, xmm1, 16
    cmp rcx, rax
    jae .Levex.strspn_evex_10
    mov rax, rcx
    ret
.Levex.strspn_evex_3:
    xor eax, eax
    ret
.Levex.strspn_evex_4:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    vpxor xmm1, xmm1, xmm1
    mov eax, esi
    and eax, 15
    vpbroadcastb xmm0, eax
    vpaddb xmm4, xmm3, xmm0
    vpcmpgtb xmm0, xmm4, xmmword ptr [rip + .LCPI1]
    vpor xmm4, xmm4, xmm0
    mov rcx, rsi
    and rcx, -16
    vmovdqa xmm0, xmmword ptr [rcx]
    vpshufb xmm0, xmm0, xmm4
    mov ecx, 16
    sub rcx, rax
    vpcmpeqb xmm1, xmm0, xmm1
    vpmovmskb eax, xmm1
    bzhi eax, eax, ecx
    jne .Levex.strspn_evex_0
    vpbroadcastb xmm1, ecx
    vpsubb xmm3, xmm3, xmm1
    vmovdqa xmm1, xmmword ptr [rsi + rcx]
    vpshufb xmm1, xmm1, xmm3
    vpor xmm0, xmm0, xmm1
    jmp .Levex.strspn_evex_0
.Levex.strspn_evex_5:
    lea rax, [rsi + 16]
    cmp byte ptr [rax], 0
    je .Levex.strspn_evex_1
    mov ecx, eax
    and ecx, 4095
    cmp ecx, 4080
    ja .Levex.strspn_evex_12
    vmovdqu xmm1, xmmword ptr [rax]
.Levex.strspn_evex_6:
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb edx, xmm0
    test edx, edx
    je .Levex.strspn_evex_13
.Levex.strspn_evex_7:
    vmovdqu xmm2, xmmword ptr [rsi]
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Levex.strspn_evex_14
    vmovdqu xmm3, xmmword ptr [rdi]
    mov ecx, 16
.Levex.strspn_evex_8:
    vpcmpistrm xmm2, xmm3, 16
    vmovd esi, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and esi, eax
    or esi, 0x10000
    tzcnt eax, esi
    cmp rax, rcx
    jae .Levex.strspn_evex_15
    ret
.Levex.strspn_evex_9:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov ecx, edi
    and ecx, 15
    mov rax, rdi
    and rax, -16
    vmovdqa xmm4, xmmword ptr [rax]
    vpbroadcastb xmm1, ecx
    vpaddb xmm3, xmm3, xmm1
    vpcmpgtb xmm1, xmm3, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm3, xmm1
    vpshufb xmm1, xmm4, xmm1
    mov eax, 16
    sub rax, rcx
    jmp .Levex.strspn_evex_2
.Levex.strspn_evex_10:
    cmp eax, 16
    jne .Levex.strspn_evex_17
    lea rax, [rdi + 16]
    and rax, -16
.Levex.strspn_evex_11:
    mov r9, rax
    mov rdx, 0xfffffffffffffff
    test r8d, 6
    je .Levex.strspn_evex_18
    vmovd edx, xmm0
    test r8d, 2
    je .Levex.strspn_evex_19
    mov rsi, rdi
    mov rdi, rax
    jmp strspn_1_evex512
.Levex.strspn_evex_12:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov ecx, eax
    and ecx, 15
    vpbroadcastb xmm0, ecx
    vpaddb xmm1, xmm3, xmm0
    vpcmpgtb xmm0, xmm1, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm1, xmm0
    mov rdx, rax
    and rdx, -16
    vmovdqa xmm0, xmmword ptr [rdx]
    vpshufb xmm1, xmm0, xmm1
    mov edx, 16
    sub rdx, rcx
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb ecx, xmm0
    bzhi ecx, ecx, edx
    jne .Levex.strspn_evex_6
    vpbroadcastb xmm0, edx
    vpsubb xmm3, xmm3, xmm0
    vmovdqa xmm0, xmmword ptr [rax + rdx]
    vpshufb xmm0, xmm0, xmm3
    vpor xmm1, xmm1, xmm0
    jmp .Levex.strspn_evex_6
.Levex.strspn_evex_13:
    cmp byte ptr [rsi + 32], 0
    je .Levex.strspn_evex_7
    mov rdx, rsi
    xor ecx, ecx
    mov rsi, rdi
    jmp evex.truffle_scan_long
.Levex.strspn_evex_14:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    vmovdqa xmm4, xmmword ptr [rcx]
    vpbroadcastb xmm0, eax
    vpaddb xmm3, xmm3, xmm0
    vpcmpgtb xmm0, xmm3, xmmword ptr [rip + .LCPI1]
    vpor xmm0, xmm3, xmm0
    vpshufb xmm3, xmm4, xmm0
    mov ecx, 16
    sub rcx, rax
    jmp .Levex.strspn_evex_8
.Levex.strspn_evex_15:
    lea r9, [rdi + rcx]
    cmp ecx, 16
    jne .Levex.strspn_evex_16
    lea r9, [rdi + 16]
    and r9, -16
.Levex.strspn_evex_16:
    vmovdqa xmm3, xmmword ptr [r9]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex.strspn_evex_20
    vmovdqa xmm3, xmmword ptr [r9 + 16]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex.strspn_evex_21
    vmovdqa xmm3, xmmword ptr [r9 + 32]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex.strspn_evex_22
    vmovdqa xmm3, xmmword ptr [r9 + 48]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    {disp32} jb .Levex.strspn_evex_23
    or edx, 0x10000
    tzcnt eax, edx
    lea rdx, [rax + 16]
    mov rsi, rdi
    vmovdqa xmm0, xmm2
    xor ecx, ecx
    lea rdi, [r9 + 64]
    jmp evex.truffle_scan32
.Levex.strspn_evex_17:
    lea rax, [rdi + rax]
    jmp .Levex.strspn_evex_11
    .balign 16
.Levex.strspn_evex_18:
    vmovdqa xmm1, xmmword ptr [rax]
    vpcmpistri xmm0, xmm1, 16
    jb .Levex.strspn_evex_20
    dec rdx
    lea rax, [rax + 16]
    mov r9, rax
    jne .Levex.strspn_evex_18
    or r8d, 0x10000
    tzcnt edx, r8d
    mov rsi, rdi
    vmovdqa xmm1, xmm2
    xor ecx, ecx
    mov rdi, rax
    jmp evex.truffle_scan32
.Levex.strspn_evex_19:
    mov ecx, edx
    shr ecx, 8
    mov rsi, rdi
    mov rdi, rax
    jmp strspn_2_evex512
.Levex.strspn_evex_20:
    sub r9, rdi
    lea rax, [r9 + rcx]
    ret
.Levex.strspn_evex_21:
    add r9, 16
    jmp .Levex.strspn_evex_20
.Levex.strspn_evex_22:
    add r9, 32
    jmp .Levex.strspn_evex_20
.Levex.strspn_evex_23:
    add r9, 48
    jmp .Levex.strspn_evex_20
.size evex.strspn_evex, . - evex.strspn_evex

.subsection 81
.balign 64, 0xcc
.space 32, 0xcc
.type evex_jcc.strspn_evex_jcc, @function
evex_jcc.strspn_evex_jcc:
    cmp byte ptr [rsi], 0
    je .Levex_jcc.strspn_evex_jcc_3
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Levex_jcc.strspn_evex_jcc_4
    vmovdqu xmm0, xmmword ptr [rsi]
.Levex_jcc.strspn_evex_jcc_0:
    vpxor xmm2, xmm2, xmm2
    vpcmpeqb xmm1, xmm0, xmm2
    vpmovmskb r8d, xmm1
    test r8d, r8d
    je .Levex_jcc.strspn_evex_jcc_5
.Levex_jcc.strspn_evex_jcc_1:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Levex_jcc.strspn_evex_jcc_9
    vmovdqu xmm1, xmmword ptr [rdi]
    mov eax, 16
.Levex_jcc.strspn_evex_jcc_2:
    vpcmpistri xmm0, xmm1, 16
    cmp rcx, rax
    jae .Levex_jcc.strspn_evex_jcc_10
    mov rax, rcx
    ret
.Levex_jcc.strspn_evex_jcc_3:
    xor eax, eax
    ret
.Levex_jcc.strspn_evex_jcc_4:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    vpxor xmm1, xmm1, xmm1
    mov eax, esi
    and eax, 15
    vpbroadcastb xmm0, eax
    vpaddb xmm4, xmm3, xmm0
    vpcmpgtb xmm0, xmm4, xmmword ptr [rip + .LCPI1]
    vpor xmm4, xmm4, xmm0
    mov rcx, rsi
    and rcx, -16
    vmovdqa xmm0, xmmword ptr [rcx]
    vpshufb xmm0, xmm0, xmm4
    mov ecx, 16
    sub rcx, rax
    vpcmpeqb xmm1, xmm0, xmm1
    vpmovmskb eax, xmm1
    bzhi eax, eax, ecx
    jne .Levex_jcc.strspn_evex_jcc_0
    vpbroadcastb xmm1, ecx
    vpsubb xmm3, xmm3, xmm1
    vmovdqa xmm1, xmmword ptr [rsi + rcx]
    vpshufb xmm1, xmm1, xmm3
    vpor xmm0, xmm0, xmm1
    jmp .Levex_jcc.strspn_evex_jcc_0
.Levex_jcc.strspn_evex_jcc_5:
    lea rax, [rsi + 16]
    cmp byte ptr [rax], 0
    je .Levex_jcc.strspn_evex_jcc_1
    mov ecx, eax
    and ecx, 4095
    cmp ecx, 4080
    ja .Levex_jcc.strspn_evex_jcc_12
    vmovdqu xmm1, xmmword ptr [rax]
.Levex_jcc.strspn_evex_jcc_6:
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb edx, xmm0
    .balign 32
    test edx, edx
    je .Levex_jcc.strspn_evex_jcc_13
.Levex_jcc.strspn_evex_jcc_7:
    vmovdqu xmm2, xmmword ptr [rsi]
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Levex_jcc.strspn_evex_jcc_14
    vmovdqu xmm3, xmmword ptr [rdi]
    mov ecx, 16
.Levex_jcc.strspn_evex_jcc_8:
    vpcmpistrm xmm2, xmm3, 16
    vmovd esi, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and esi, eax
    or esi, 0x10000
    tzcnt eax, esi
    cmp rax, rcx
    jae .Levex_jcc.strspn_evex_jcc_15
    ret
.Levex_jcc.strspn_evex_jcc_9:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov ecx, edi
    and ecx, 15
    mov rax, rdi
    and rax, -16
    vmovdqa xmm4, xmmword ptr [rax]
    vpbroadcastb xmm1, ecx
    vpaddb xmm3, xmm3, xmm1
    vpcmpgtb xmm1, xmm3, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm3, xmm1
    vpshufb xmm1, xmm4, xmm1
    mov eax, 16
    sub rax, rcx
    jmp .Levex_jcc.strspn_evex_jcc_2
.Levex_jcc.strspn_evex_jcc_10:
    cmp eax, 16
    jne .Levex_jcc.strspn_evex_jcc_17
    lea rax, [rdi + 16]
    and rax, -16
.Levex_jcc.strspn_evex_jcc_11:
    mov r9, rax
    mov rdx, 0xfffffffffffffff
    test r8d, 6
    je .Levex_jcc.strspn_evex_jcc_18
    vmovd edx, xmm0
    test r8d, 2
    je .Levex_jcc.strspn_evex_jcc_19
    mov rsi, rdi
    mov rdi, rax
    jmp jcc.strspn_1_evex512
.Levex_jcc.strspn_evex_jcc_12:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov ecx, eax
    and ecx, 15
    vpbroadcastb xmm0, ecx
    vpaddb xmm1, xmm3, xmm0
    vpcmpgtb xmm0, xmm1, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm1, xmm0
    mov rdx, rax
    and rdx, -16
    vmovdqa xmm0, xmmword ptr [rdx]
    vpshufb xmm1, xmm0, xmm1
    mov edx, 16
    sub rdx, rcx
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb ecx, xmm0
    bzhi ecx, ecx, edx
    jne .Levex_jcc.strspn_evex_jcc_6
    vpbroadcastb xmm0, edx
    vpsubb xmm3, xmm3, xmm0
    vmovdqa xmm0, xmmword ptr [rax + rdx]
    vpshufb xmm0, xmm0, xmm3
    vpor xmm1, xmm1, xmm0
    .balign 32
    jmp .Levex_jcc.strspn_evex_jcc_6
.Levex_jcc.strspn_evex_jcc_13:
    cmp byte ptr [rsi + 32], 0
    je .Levex_jcc.strspn_evex_jcc_7
    mov rdx, rsi
    xor ecx, ecx
    mov rsi, rdi
    jmp evex_jcc.truffle_scan_long_jcc
.Levex_jcc.strspn_evex_jcc_14:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    vmovdqa xmm4, xmmword ptr [rcx]
    vpbroadcastb xmm0, eax
    vpaddb xmm3, xmm3, xmm0
    vpcmpgtb xmm0, xmm3, xmmword ptr [rip + .LCPI1]
    vpor xmm0, xmm3, xmm0
    vpshufb xmm3, xmm4, xmm0
    mov ecx, 16
    sub rcx, rax
    jmp .Levex_jcc.strspn_evex_jcc_8
.Levex_jcc.strspn_evex_jcc_15:
    lea r9, [rdi + rcx]
    cmp ecx, 16
    jne .Levex_jcc.strspn_evex_jcc_16
    lea r9, [rdi + 16]
    and r9, -16
.Levex_jcc.strspn_evex_jcc_16:
    vmovdqa xmm3, xmmword ptr [r9]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex_jcc.strspn_evex_jcc_20
    vmovdqa xmm3, xmmword ptr [r9 + 16]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex_jcc.strspn_evex_jcc_21
    vmovdqa xmm3, xmmword ptr [r9 + 32]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex_jcc.strspn_evex_jcc_22
    vmovdqa xmm3, xmmword ptr [r9 + 48]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    .balign 32
    cmp ecx, 16
    {disp32} jb .Levex_jcc.strspn_evex_jcc_23
    or edx, 0x10000
    tzcnt eax, edx
    lea rdx, [rax + 16]
    mov rsi, rdi
    vmovdqa xmm0, xmm2
    xor ecx, ecx
    lea rdi, [r9 + 64]
    jmp evex_jcc.truffle_scan32_jcc
.Levex_jcc.strspn_evex_jcc_17:
    lea rax, [rdi + rax]
    jmp .Levex_jcc.strspn_evex_jcc_11
    .balign 32
.Levex_jcc.strspn_evex_jcc_18:
    vmovdqa xmm1, xmmword ptr [rax]
    vpcmpistri xmm0, xmm1, 16
    jb .Levex_jcc.strspn_evex_jcc_20
    dec rdx
    lea rax, [rax + 16]
    mov r9, rax
    jne .Levex_jcc.strspn_evex_jcc_18
    or r8d, 0x10000
    tzcnt edx, r8d
    mov rsi, rdi
    vmovdqa xmm1, xmm2
    xor ecx, ecx
    mov rdi, rax
    jmp evex_jcc.truffle_scan32_jcc
.Levex_jcc.strspn_evex_jcc_19:
    mov ecx, edx
    shr ecx, 8
    mov rsi, rdi
    mov rdi, rax
    jmp strspn_2_evex512
.Levex_jcc.strspn_evex_jcc_20:
    sub r9, rdi
    lea rax, [r9 + rcx]
    ret
.Levex_jcc.strspn_evex_jcc_21:
    add r9, 16
    jmp .Levex_jcc.strspn_evex_jcc_20
.Levex_jcc.strspn_evex_jcc_22:
    add r9, 32
    jmp .Levex_jcc.strspn_evex_jcc_20
.Levex_jcc.strspn_evex_jcc_23:
    add r9, 48
    jmp .Levex_jcc.strspn_evex_jcc_20
.size evex_jcc.strspn_evex_jcc, . - evex_jcc.strspn_evex_jcc

.subsection 93
.balign 64, 0xcc
.space 32, 0xcc
.type evex512.strspn_evex, @function
evex512.strspn_evex:
    cmp byte ptr [rsi], 0
    je .Levex512.strspn_evex_3
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Levex512.strspn_evex_4
    vmovdqu xmm0, xmmword ptr [rsi]
.Levex512.strspn_evex_0:
    vpxor xmm2, xmm2, xmm2
    vpcmpeqb xmm1, xmm0, xmm2
    vpmovmskb r8d, xmm1
    test r8d, r8d
    je .Levex512.strspn_evex_5
.Levex512.strspn_evex_1:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Levex512.strspn_evex_9
    vmovdqu xmm1, xmmword ptr [rdi]
    mov eax, 16
.Levex512.strspn_evex_2:
    vpcmpistri xmm0, xmm1, 16
    cmp rcx, rax
    jae .Levex512.strspn_evex_10
    mov rax, rcx
    ret
.Levex512.strspn_evex_3:
    xor eax, eax
    ret
.Levex512.strspn_evex_4:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    vpxor xmm1, xmm1, xmm1
    mov eax, esi
    and eax, 15
    vpbroadcastb xmm0, eax
    vpaddb xmm4, xmm3, xmm0
    vpcmpgtb xmm0, xmm4, xmmword ptr [rip + .LCPI1]
    vpor xmm4, xmm4, xmm0
    mov rcx, rsi
    and rcx, -16
    vmovdqa xmm0, xmmword ptr [rcx]
    vpshufb xmm0, xmm0, xmm4
    mov ecx, 16
    sub rcx, rax
    vpcmpeqb xmm1, xmm0, xmm1
    vpmovmskb eax, xmm1
    bzhi eax, eax, ecx
    jne .Levex512.strspn_evex_0
    vpbroadcastb xmm1, ecx
    vpsubb xmm3, xmm3, xmm1
    vmovdqa xmm1, xmmword ptr [rsi + rcx]
    vpshufb xmm1, xmm1, xmm3
    vpor xmm0, xmm0, xmm1
    jmp .Levex512.strspn_evex_0
.Levex512.strspn_evex_5:
    lea rax, [rsi + 16]
    cmp byte ptr [rax], 0
    je .Levex512.strspn_evex_1
    mov ecx, eax
    and ecx, 4095
    cmp ecx, 4080
    ja .Levex512.strspn_evex_12
    vmovdqu xmm1, xmmword ptr [rax]
.Levex512.strspn_evex_6:
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb edx, xmm0
    test edx, edx
    je .Levex512.strspn_evex_13
.Levex512.strspn_evex_7:
    vmovdqu xmm2, xmmword ptr [rsi]
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Levex512.strspn_evex_14
    vmovdqu xmm3, xmmword ptr [rdi]
    mov ecx, 16
.Levex512.strspn_evex_8:
    vpcmpistrm xmm2, xmm3, 16
    vmovd esi, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and esi, eax
    or esi, 0x10000
    tzcnt eax, esi
    cmp rax, rcx
    jae .Levex512.strspn_evex_15
    ret
.Levex512.strspn_evex_9:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov ecx, edi
    and ecx, 15
    mov rax, rdi
    and rax, -16
    vmovdqa xmm4, xmmword ptr [rax]
    vpbroadcastb xmm1, ecx
    vpaddb xmm3, xmm3, xmm1
    vpcmpgtb xmm1, xmm3, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm3, xmm1
    vpshufb xmm1, xmm4, xmm1
    mov eax, 16
    sub rax, rcx
    jmp .Levex512.strspn_evex_2
.Levex512.strspn_evex_10:
    cmp eax, 16
    jne .Levex512.strspn_evex_17
    lea rax, [rdi + 16]
    and rax, -16
.Levex512.strspn_evex_11:
    mov r9, rax
    mov rdx, 0xfffffffffffffff
    test r8d, 6
    je .Levex512.strspn_evex_18
    vmovd edx, xmm0
    test r8d, 2
    je .Levex512.strspn_evex_19
    mov rsi, rdi
    mov rdi, rax
    jmp strspn_1_evex512
.Levex512.strspn_evex_12:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov ecx, eax
    and ecx, 15
    vpbroadcastb xmm0, ecx
    vpaddb xmm1, xmm3, xmm0
    vpcmpgtb xmm0, xmm1, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm1, xmm0
    mov rdx, rax
    and rdx, -16
    vmovdqa xmm0, xmmword ptr [rdx]
    vpshufb xmm1, xmm0, xmm1
    mov edx, 16
    sub rdx, rcx
    vpcmpeqb xmm0, xmm1, xmm2
    vpmovmskb ecx, xmm0
    bzhi ecx, ecx, edx
    jne .Levex512.strspn_evex_6
    vpbroadcastb xmm0, edx
    vpsubb xmm3, xmm3, xmm0
    vmovdqa xmm0, xmmword ptr [rax + rdx]
    vpshufb xmm0, xmm0, xmm3
    vpor xmm1, xmm1, xmm0
    jmp .Levex512.strspn_evex_6
.Levex512.strspn_evex_13:
    cmp byte ptr [rsi + 32], 0
    je .Levex512.strspn_evex_7
    mov rdx, rsi
    xor ecx, ecx
    mov rsi, rdi
    jmp evex.truffle_scan_long
.Levex512.strspn_evex_14:
    vmovdqa xmm3, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    vmovdqa xmm4, xmmword ptr [rcx]
    vpbroadcastb xmm0, eax
    vpaddb xmm3, xmm3, xmm0
    vpcmpgtb xmm0, xmm3, xmmword ptr [rip + .LCPI1]
    vpor xmm0, xmm3, xmm0
    vpshufb xmm3, xmm4, xmm0
    mov ecx, 16
    sub rcx, rax
    jmp .Levex512.strspn_evex_8
.Levex512.strspn_evex_15:
    lea r9, [rdi + rcx]
    cmp ecx, 16
    jne .Levex512.strspn_evex_16
    lea r9, [rdi + 16]
    and r9, -16
.Levex512.strspn_evex_16:
    vmovdqa xmm3, xmmword ptr [r9]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex512.strspn_evex_20
    vmovdqa xmm3, xmmword ptr [r9 + 16]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex512.strspn_evex_21
    vmovdqa xmm3, xmmword ptr [r9 + 32]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex512.strspn_evex_22
    vmovdqa xmm3, xmmword ptr [r9 + 48]
    vpcmpistrm xmm2, xmm3, 16
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm3, 16
    vmovd eax, xmm0
    and ecx, eax
    or ecx, 0x10000
    tzcnt ecx, ecx
    cmp ecx, 16
    {disp32} jb .Levex512.strspn_evex_23
    or edx, 0x10000
    tzcnt eax, edx
    lea rdx, [rax + 16]
    mov rsi, rdi
    vmovdqa xmm0, xmm2
    xor ecx, ecx
    lea rdi, [r9 + 64]
    jmp evex.truffle_scan32
.Levex512.strspn_evex_17:
    lea rax, [rdi + rax]
    jmp .Levex512.strspn_evex_11
    .balign 16
.Levex512.strspn_evex_18:
    vmovdqa xmm1, xmmword ptr [rax]
    vpcmpistri xmm0, xmm1, 16
    jb .Levex512.strspn_evex_20
    dec rdx
    lea rax, [rax + 16]
    mov r9, rax
    jne .Levex512.strspn_evex_18
    or r8d, 0x10000
    tzcnt edx, r8d
    mov rsi, rdi
    vmovdqa xmm1, xmm2
    xor ecx, ecx
    mov rdi, rax
    jmp evex.truffle_scan32
.Levex512.strspn_evex_19:
    mov ecx, edx
    shr ecx, 8
    mov rsi, rdi
    mov rdi, rax
    jmp strspn_2_evex512
.Levex512.strspn_evex_20:
    sub r9, rdi
    lea rax, [r9 + rcx]
    ret
.Levex512.strspn_evex_21:
    add r9, 16
    jmp .Levex512.strspn_evex_20
.Levex512.strspn_evex_22:
    add r9, 32
    jmp .Levex512.strspn_evex_20
.Levex512.strspn_evex_23:
    add r9, 48
    jmp .Levex512.strspn_evex_20
.size evex512.strspn_evex, . - evex512.strspn_evex

.subsection 111
.balign 64, 0xcc
.space 32, 0xcc
.type strspn_1_sse2, @function
strspn_1_sse2:
    movd xmm1, edx
    punpcklbw xmm1, xmm1
    pshuflw xmm1, xmm1, 0
    pshufd xmm1, xmm1, 0
    mov rax, rdi
    and rax, -16
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmmword ptr [rax]
    pmovmskb edx, xmm0
    xor edx, 0xffff
    mov ecx, edi
    and ecx, 15
    shr edx, cl
    test edx, edx
    je .Lstrspn_1_sse2_1
    mov rax, rdi
.Lstrspn_1_sse2_0:
    sub rax, rsi
    tzcnt ecx, edx
    lea rax, [rax + rcx]
    ret
    .balign 16
.Lstrspn_1_sse2_1:
    add rax, 16
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmmword ptr [rax]
    pmovmskb edx, xmm0
    xor edx, 0xffff
    je .Lstrspn_1_sse2_1
    jmp .Lstrspn_1_sse2_0
.size strspn_1_sse2, . - strspn_1_sse2

.subsection 112
.balign 64, 0xcc
.type strspn_2_sse2, @function
strspn_2_sse2:
    movd xmm3, edx
    punpcklbw xmm3, xmm3
    pshuflw xmm3, xmm3, 0
    pshufd xmm3, xmm3, 0
    movd xmm2, ecx
    punpcklbw xmm2, xmm2
    pshuflw xmm2, xmm2, 0
    pshufd xmm2, xmm2, 0
    mov rax, rdi
    and rax, -16
    movdqa xmm1, xmmword ptr [rax]
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmm3
    pcmpeqb xmm1, xmm2
    por xmm0, xmm1
    pmovmskb edx, xmm0
    xor edx, 0xffff
    mov ecx, edi
    and ecx, 15
    shr edx, cl
    test edx, edx
    je .Lstrspn_2_sse2_1
    mov rax, rdi
.Lstrspn_2_sse2_0:
    sub rax, rsi
    tzcnt ecx, edx
    lea rax, [rax + rcx]
    ret
    .balign 16
.Lstrspn_2_sse2_1:
    add rax, 16
    movdqa xmm1, xmmword ptr [rax]
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmm3
    pcmpeqb xmm1, xmm2
    por xmm0, xmm1
    pmovmskb edx, xmm0
    xor edx, 0xffff
    je .Lstrspn_2_sse2_1
    jmp .Lstrspn_2_sse2_0
.size strspn_2_sse2, . - strspn_2_sse2

.subsection 118
.balign 64, 0xcc
.space 32, 0xcc
.type strspn_1_sse42, @function
strspn_1_sse42:
    pxor xmm0, xmm0
    movd xmm1, edx
    pshufb xmm1, xmm0
    mov rax, rdi
    and rax, -16
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmmword ptr [rax]
    pmovmskb edx, xmm0
    xor edx, 0xffff
    mov ecx, edi
    and ecx, 15
    shr edx, cl
    test edx, edx
    je .Lstrspn_1_sse42_1
    mov rax, rdi
.Lstrspn_1_sse42_0:
    sub rax, rsi
    tzcnt ecx, edx
    lea rax, [rax + rcx]
    ret
.Lstrspn_1_sse42_1:
    add rax, 16
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmmword ptr [rax]
    pmovmskb edx, xmm0
    xor edx, 0xffff
    je .Lstrspn_1_sse42_1
    jmp .Lstrspn_1_sse42_0
.size strspn_1_sse42, . - strspn_1_sse42

.subsection 119
.balign 64, 0xcc
.space 32, 0xcc
.type strspn_2_sse42, @function
strspn_2_sse42:
    pxor xmm0, xmm0
    movd xmm3, edx
    pshufb xmm3, xmm0
    movd xmm2, ecx
    pshufb xmm2, xmm0
    mov rax, rdi
    and rax, -16
    movdqa xmm1, xmmword ptr [rax]
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmm3
    pcmpeqb xmm1, xmm2
    por xmm0, xmm1
    pmovmskb edx, xmm0
    xor edx, 0xffff
    mov ecx, edi
    and ecx, 15
    shr edx, cl
    test edx, edx
    je .Lstrspn_2_sse42_1
    mov rax, rdi
.Lstrspn_2_sse42_0:
    sub rax, rsi
    tzcnt ecx, edx
    lea rax, [rax + rcx]
    ret
    .balign 32
.Lstrspn_2_sse42_1:
    add rax, 16
    movdqa xmm1, xmmword ptr [rax]
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmm3
    pcmpeqb xmm1, xmm2
    por xmm0, xmm1
    pmovmskb edx, xmm0
    xor edx, 0xffff
    je .Lstrspn_2_sse42_1
    jmp .Lstrspn_2_sse42_0
.size strspn_2_sse42, . - strspn_2_sse42

.subsection 136
.balign 64, 0xcc
.space 32, 0xcc
.type strspn_1_avx2, @function
strspn_1_avx2:
    vmovd xmm1, edx
    vpbroadcastb ymm1, xmm1
    mov rax, rdi
    and rax, -32
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax]
    vpmovmskb ecx, ymm0
    not ecx
    shrx ecx, ecx, edi
    test ecx, ecx
    je .Lstrspn_1_avx2_1
    mov rax, rdi
.Lstrspn_1_avx2_0:
    sub rax, rsi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
    .balign 32
.Lstrspn_1_avx2_1:
    add rax, 32
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax]
    vpmovmskb ecx, ymm0
    not ecx
    test ecx, ecx
    je .Lstrspn_1_avx2_1
    jmp .Lstrspn_1_avx2_0
.size strspn_1_avx2, . - strspn_1_avx2

.subsection 137
.balign 64, 0xcc
.space 32, 0xcc
.type strspn_2_avx2, @function
strspn_2_avx2:
.type jcc.strspn_2_avx2, @function
jcc.strspn_2_avx2:
    vmovd xmm3, edx
    vpbroadcastb ymm3, xmm3
    vmovd xmm2, ecx
    vpbroadcastb ymm2, xmm2
    mov rax, rdi
    and rax, -32
    vmovdqa ymm0, ymmword ptr [rax]
    vpcmpeqb ymm1, ymm0, ymm3
    vpcmpeqb ymm0, ymm0, ymm2
    vpor ymm0, ymm1, ymm0
    vpmovmskb ecx, ymm0
    not ecx
    shrx ecx, ecx, edi
    test ecx, ecx
    je .Lstrspn_2_avx2_1
    mov rax, rdi
.Lstrspn_2_avx2_0:
    sub rax, rsi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
    .balign 16
.Lstrspn_2_avx2_1:
    add rax, 32
    vmovdqa ymm0, ymmword ptr [rax]
    vpcmpeqb ymm1, ymm0, ymm3
    vpcmpeqb ymm0, ymm0, ymm2
    vpor ymm0, ymm1, ymm0
    vpmovmskb ecx, ymm0
    not ecx
    test ecx, ecx
    je .Lstrspn_2_avx2_1
    jmp .Lstrspn_2_avx2_0
.size strspn_2_avx2, . - strspn_2_avx2
.size jcc.strspn_2_avx2, . - jcc.strspn_2_avx2

.subsection 159
.balign 64, 0xcc
.type strspn_1_evex512, @function
strspn_1_evex512:
    vpbroadcastb zmm16, edx
    mov rax, rdi
    and rax, -64
    vpcmpnequb k0, zmm16, zmmword ptr [rax]
    kmovq rcx, k0
    shrx rcx, rcx, rdi
    test rcx, rcx
    je .Lstrspn_1_evex512_1
    mov rax, rdi
.Lstrspn_1_evex512_0:
    sub rax, rsi
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    ret
    .balign 32
.Lstrspn_1_evex512_1:
    add rax, 64
    vpcmpnequb k0, zmm16, zmmword ptr [rax]
    kortestq k0, k0
    je .Lstrspn_1_evex512_1
    kmovq rcx, k0
    jmp .Lstrspn_1_evex512_0
.size strspn_1_evex512, . - strspn_1_evex512

.subsection 160
.balign 64, 0xcc
.space 32, 0xcc
.type strspn_2_evex512, @function
strspn_2_evex512:
.type jcc.strspn_2_evex512, @function
jcc.strspn_2_evex512:
    vpbroadcastb zmm18, edx
    vpbroadcastb zmm17, ecx
    mov rax, rdi
    and rax, -64
    vmovdqa64 zmm16, zmmword ptr [rax]
    vpcmpeqb k0, zmm16, zmm18
    kmovq rdx, k0
    vpcmpeqb k0, zmm16, zmm17
    kmovq rcx, k0
    or rdx, rcx
    not rdx
    shrx rcx, rdx, rdi
    test rcx, rcx
    je .Lstrspn_2_evex512_1
    mov rax, rdi
.Lstrspn_2_evex512_0:
    sub rax, rsi
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    ret
    .balign 16
.Lstrspn_2_evex512_1:
    add rax, 64
    vmovdqa64 zmm16, zmmword ptr [rax]
    vpcmpeqb k0, zmm16, zmm18
    kmovq rcx, k0
    vpcmpeqb k0, zmm16, zmm17
    kmovq rdx, k0
    or rcx, rdx
    not rcx
    test rcx, rcx
    je .Lstrspn_2_evex512_1
    jmp .Lstrspn_2_evex512_0
.size strspn_2_evex512, . - strspn_2_evex512
.size jcc.strspn_2_evex512, . - jcc.strspn_2_evex512

.subsection 178
.balign 64, 0xcc
.space 32, 0xcc
.type jcc.strspn_1_avx2, @function
jcc.strspn_1_avx2:
    vmovd xmm1, edx
    vpbroadcastb ymm1, xmm1
    mov rax, rdi
    and rax, -32
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax]
    vpmovmskb ecx, ymm0
    not ecx
    shrx ecx, ecx, edi
    .balign 32
    test ecx, ecx
    je .Ljcc.strspn_1_avx2_1
    mov rax, rdi
.Ljcc.strspn_1_avx2_0:
    sub rax, rsi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
    .balign 32
.Ljcc.strspn_1_avx2_1:
    add rax, 32
    vpcmpeqb ymm0, ymm1, ymmword ptr [rax]
    vpmovmskb ecx, ymm0
    not ecx
    test ecx, ecx
    je .Ljcc.strspn_1_avx2_1
    jmp .Ljcc.strspn_1_avx2_0
.size jcc.strspn_1_avx2, . - jcc.strspn_1_avx2

.subsection 179
.balign 64, 0xcc
.type jcc.strspn_1_evex512, @function
jcc.strspn_1_evex512:
    vpbroadcastb zmm16, edx
    mov rax, rdi
    and rax, -64
    vpcmpnequb k0, zmm16, zmmword ptr [rax]
    kmovq rcx, k0
    shrx rcx, rcx, rdi
    .balign 32
    test rcx, rcx
    je .Ljcc.strspn_1_evex512_1
    mov rax, rdi
.Ljcc.strspn_1_evex512_0:
    sub rax, rsi
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    ret
    .balign 32
.Ljcc.strspn_1_evex512_1:
    add rax, 64
    vpcmpnequb k0, zmm16, zmmword ptr [rax]
    kortestq k0, k0
    je .Ljcc.strspn_1_evex512_1
    kmovq rcx, k0
    jmp .Ljcc.strspn_1_evex512_0
.size jcc.strspn_1_evex512, . - jcc.strspn_1_evex512

.subsection 181
.balign 64, 0xcc
.space 32, 0xcc
.type base.strspn_table, @function
base.strspn_table:
.type sse42.strspn_table, @function
sse42.strspn_table:
    sub rsp, 256
    movdqa xmm0, xmmword ptr [rip + .LCPI2]
    movdqu xmmword ptr [rsp], xmm0
    movdqu xmmword ptr [rsp + 16], xmm0
    movdqu xmmword ptr [rsp + 32], xmm0
    movdqu xmmword ptr [rsp + 48], xmm0
    movdqu xmmword ptr [rsp + 64], xmm0
    movdqu xmmword ptr [rsp + 80], xmm0
    movdqu xmmword ptr [rsp + 96], xmm0
    movdqu xmmword ptr [rsp + 112], xmm0
    movdqu xmmword ptr [rsp + 128], xmm0
    movdqu xmmword ptr [rsp + 144], xmm0
    movdqu xmmword ptr [rsp + 160], xmm0
    movdqu xmmword ptr [rsp + 176], xmm0
    movdqu xmmword ptr [rsp + 192], xmm0
    movdqu xmmword ptr [rsp + 208], xmm0
    movdqu xmmword ptr [rsp + 224], xmm0
    movdqu xmmword ptr [rsp + 240], xmm0
    jmp .Lbase.strspn_table_1
    .balign 16
.Lbase.strspn_table_0:
    movzx eax, byte ptr [rsi]
    mov byte ptr [rsp + rax], 0
    inc rsi
.Lbase.strspn_table_1:
    cmp byte ptr [rsi], 0
    jne .Lbase.strspn_table_0
    movzx eax, byte ptr [rdi]
    cmp byte ptr [rsp + rax], 0
    je .Lbase.strspn_table_2
    xor eax, eax
    add rsp, 256
    ret
.Lbase.strspn_table_2:
    movzx eax, byte ptr [rdi + 1]
    cmp byte ptr [rsp + rax], 0
    je .Lbase.strspn_table_3
    mov eax, 1
    add rsp, 256
    ret
.Lbase.strspn_table_3:
    movzx eax, byte ptr [rdi + 2]
    cmp byte ptr [rsp + rax], 0
    je .Lbase.strspn_table_4
    mov eax, 2
    add rsp, 256
    ret
.Lbase.strspn_table_4:
    movzx eax, byte ptr [rdi + 3]
    cmp byte ptr [rsp + rax], 0
    je .Lbase.strspn_table_5
    mov eax, 3
    add rsp, 256
    ret
.Lbase.strspn_table_5:
    mov rcx, rdi
    and rcx, -4
    jmp .Lbase.strspn_table_7
.Lbase.strspn_table_6:
    mov rcx, r9
.Lbase.strspn_table_7:
    lea r9, [rcx + 4]
    movzx eax, byte ptr [r9]
    movzx esi, byte ptr [rsp + rax]
    movzx eax, byte ptr [rcx + 5]
    movzx eax, byte ptr [rsp + rax]
    movzx edx, byte ptr [rcx + 6]
    movzx edx, byte ptr [rsp + rdx]
    movzx ecx, byte ptr [rcx + 7]
    movzx r8d, byte ptr [rsp + rcx]
    mov ecx, esi
    or ecx, eax
    mov eax, edx
    or eax, ecx
    or eax, r8d
    je .Lbase.strspn_table_6
    sub r9, rdi
    lea rdi, [r9 + 1]
    lea rax, [r9 + 3]
    test ecx, ecx
    cmovne rax, rdi
    cmovne edx, esi
    movzx ecx, dl
    sub rax, rcx
    add rsp, 256
    ret
.size base.strspn_table, . - base.strspn_table
.size sse42.strspn_table, . - sse42.strspn_table
