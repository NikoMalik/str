.subsection 9
.balign 64, 0xcc
.globl str_strcspn
.type str_strcspn, @function
str_strcspn:
.Llocal_str_strcspn:
    jmp qword ptr [rip + .Lslot_strcspn]
.size str_strcspn, . - str_strcspn

.subsection 18
.balign 64, 0xcc
.type base.strcspn_sse2, @function
base.strcspn_sse2:
    cmp byte ptr [rsi], 0
    je .Lbase.strcspn_sse2_0
    cmp byte ptr [rsi + 1], 0
    jne .Lbase.strcspn_sse2_1
    movzx edx, byte ptr [rsi]
    mov rsi, rdi
    jmp strcspn_1_sse2
.Lbase.strcspn_sse2_0:
    jmp base.strlen_sse2
.Lbase.strcspn_sse2_1:
    cmp byte ptr [rsi + 2], 0
    jne .Lbase.strcspn_sse2_2
    movzx edx, byte ptr [rsi]
    movzx ecx, byte ptr [rsi + 1]
    mov rsi, rdi
    jmp strcspn_2_sse2
.Lbase.strcspn_sse2_2:
    jmp base.strcspn_table
.size base.strcspn_sse2, . - base.strcspn_sse2

.subsection 30
.balign 64, 0xcc
.space 32, 0xcc
.type sse42.strcspn_sse42, @function
sse42.strcspn_sse42:
    cmp byte ptr [rsi], 0
    je .Lsse42.strcspn_sse42_4
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Lsse42.strcspn_sse42_5
    movdqu xmm3, xmmword ptr [rsi]
.Lsse42.strcspn_sse42_0:
    pxor xmm4, xmm4
    movdqa xmm0, xmm3
    pcmpeqb xmm0, xmm4
    pmovmskb r8d, xmm0
    test r8d, r8d
    je .Lsse42.strcspn_sse42_6
.Lsse42.strcspn_sse42_1:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lsse42.strcspn_sse42_11
    movdqu xmm0, xmmword ptr [rdi]
    mov edx, 16
.Lsse42.strcspn_sse42_2:
    pcmpistri xmm3, xmm0, 0
    mov eax, ecx
    cmp eax, 16
    jne .Lsse42.strcspn_sse42_3
    pcmpistri xmm3, xmm0, 0
    jne .Lsse42.strcspn_sse42_3
    pcmpeqb xmm0, xmm4
    pmovmskb eax, xmm0
    tzcnt eax, eax
.Lsse42.strcspn_sse42_3:
    cmp rax, rdx
    jae .Lsse42.strcspn_sse42_12
    ret
.Lsse42.strcspn_sse42_4:
    jmp sse42.strlen_sse2
.Lsse42.strcspn_sse42_5:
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
    jne .Lsse42.strcspn_sse42_0
    movd xmm0, ecx
    pshufb xmm0, xmm1
    psubb xmm2, xmm0
    movdqa xmm0, xmmword ptr [rsi + rcx]
    pshufb xmm0, xmm2
    por xmm0, xmm3
    movdqa xmm3, xmm0
    jmp .Lsse42.strcspn_sse42_0
.Lsse42.strcspn_sse42_6:
    lea rax, [rsi + 16]
    cmp byte ptr [rax], 0
    je .Lsse42.strcspn_sse42_1
    mov ecx, eax
    and ecx, 4095
    cmp ecx, 4080
    ja .Lsse42.strcspn_sse42_14
    movdqu xmm3, xmmword ptr [rax]
.Lsse42.strcspn_sse42_7:
    movdqa xmm0, xmm3
    pcmpeqb xmm0, xmm4
    pmovmskb eax, xmm0
    test eax, eax
    je .Lsse42.strcspn_sse42_15
.Lsse42.strcspn_sse42_8:
    movdqu xmm2, xmmword ptr [rsi]
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lsse42.strcspn_sse42_16
    movdqu xmm1, xmmword ptr [rdi]
    mov edx, 16
.Lsse42.strcspn_sse42_9:
    pcmpistrm xmm2, xmm1, 0
    movd ecx, xmm0
    pcmpistrm xmm3, xmm1, 0
    movd eax, xmm0
    or ecx, eax
    je .Lsse42.strcspn_sse42_17
    tzcnt eax, ecx
.Lsse42.strcspn_sse42_10:
    cmp rax, rdx
    jae .Lsse42.strcspn_sse42_18
    ret
.Lsse42.strcspn_sse42_11:
    movdqa xmm1, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    movdqa xmm0, xmmword ptr [rcx]
    movd xmm2, eax
    pshufb xmm2, xmm4
    paddb xmm2, xmm1
    movdqa xmm1, xmm2
    pcmpgtb xmm1, xmmword ptr [rip + .LCPI1]
    por xmm2, xmm1
    pshufb xmm0, xmm2
    mov edx, 16
    sub rdx, rax
    jmp .Lsse42.strcspn_sse42_2
.Lsse42.strcspn_sse42_12:
    lea rax, [rdi + rdx]
    cmp edx, 16
    jne .Lsse42.strcspn_sse42_13
    lea rax, [rdi + 16]
    and rax, -16
.Lsse42.strcspn_sse42_13:
    test r8d, 6
    je .Lsse42.strcspn_sse42_21
    movd edx, xmm3
    test r8d, 2
    je .Lsse42.strcspn_sse42_23
    mov rsi, rdi
    mov rdi, rax
    jmp strcspn_1_sse42
.Lsse42.strcspn_sse42_14:
    movdqa xmm1, xmmword ptr [rip + .LCPI0]
    mov edx, eax
    and edx, 15
    movd xmm0, edx
    pshufb xmm0, xmm4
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
    pcmpeqb xmm0, xmm4
    pmovmskb r8d, xmm0
    mov edx, 1
    shl edx, cl
    dec edx
    test r8d, edx
    jne .Lsse42.strcspn_sse42_7
    movd xmm0, ecx
    pshufb xmm0, xmm4
    psubb xmm1, xmm0
    movdqa xmm0, xmmword ptr [rax + rcx]
    pshufb xmm0, xmm1
    por xmm0, xmm3
    movdqa xmm3, xmm0
    jmp .Lsse42.strcspn_sse42_7
.Lsse42.strcspn_sse42_15:
    cmp byte ptr [rsi + 32], 0
    je .Lsse42.strcspn_sse42_8
    jmp base.strcspn_table
.Lsse42.strcspn_sse42_16:
    movdqa xmm0, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    movdqa xmm1, xmmword ptr [rcx]
    movd xmm5, eax
    pshufb xmm5, xmm4
    paddb xmm5, xmm0
    movdqa xmm0, xmm5
    pcmpgtb xmm0, xmmword ptr [rip + .LCPI1]
    por xmm5, xmm0
    pshufb xmm1, xmm5
    mov edx, 16
    sub rdx, rax
    jmp .Lsse42.strcspn_sse42_9
.Lsse42.strcspn_sse42_17:
    pcmpistri xmm2, xmm1, 0
    jne .Lsse42.strcspn_sse42_18
    pcmpeqb xmm1, xmm4
    pmovmskb eax, xmm1
    tzcnt eax, eax
    jmp .Lsse42.strcspn_sse42_10
.Lsse42.strcspn_sse42_18:
    lea rax, [rdi + rdx]
    cmp edx, 16
    jne .Lsse42.strcspn_sse42_19
    lea rax, [rdi + 16]
    and rax, -16
    .balign 16
.Lsse42.strcspn_sse42_19:
    movdqa xmm1, xmmword ptr [rax]
    pcmpistrm xmm2, xmm1, 0
    movd edx, xmm0
    pcmpistrm xmm3, xmm1, 0
    movd ecx, xmm0
    or edx, ecx
    je .Lsse42.strcspn_sse42_24
    tzcnt edx, edx
    cmp edx, 16
    jb .Lsse42.strcspn_sse42_25
    .nops 11
.Lsse42.strcspn_sse42_20:
    add rax, 16
    jmp .Lsse42.strcspn_sse42_19
    .nops 10
.Lsse42.strcspn_sse42_21:
    movdqa xmm0, xmmword ptr [rax]
    pcmpistri xmm3, xmm0, 0
    mov edx, ecx
    cmp edx, 16
    jne .Lsse42.strcspn_sse42_26
    pcmpistri xmm3, xmm0, 0
    jne .Lsse42.strcspn_sse42_26
    pcmpeqb xmm0, xmm4
    pmovmskb ecx, xmm0
    tzcnt edx, ecx
    cmp edx, 16
    jb .Lsse42.strcspn_sse42_25
    .nops 6
.Lsse42.strcspn_sse42_22:
    add rax, 16
    jmp .Lsse42.strcspn_sse42_21
.Lsse42.strcspn_sse42_23:
    mov ecx, edx
    shr ecx, 8
    mov rsi, rdi
    mov rdi, rax
    jmp strcspn_2_sse42
.Lsse42.strcspn_sse42_24:
    pcmpistri xmm2, xmm1, 0
    jne .Lsse42.strcspn_sse42_20
    pcmpeqb xmm1, xmm4
    pmovmskb ecx, xmm1
    tzcnt edx, ecx
    cmp edx, 16
    jae .Lsse42.strcspn_sse42_20
.Lsse42.strcspn_sse42_25:
    sub rax, rdi
    lea rax, [rax + rdx]
    ret
.Lsse42.strcspn_sse42_26:
    cmp edx, 16
    jae .Lsse42.strcspn_sse42_22
    jmp .Lsse42.strcspn_sse42_25
.size sse42.strcspn_sse42, . - sse42.strcspn_sse42

.subsection 42
.balign 64, 0xcc
.space 16, 0xcc
.type avx2.strcspn_avx2_flags, @function
avx2.strcspn_avx2_flags:
    mov eax, edi
    mov ecx, esi
    and eax, 4095
    and ecx, 4095
    cmp eax, ecx
    cmovb eax, ecx
    cmp eax, 4080
    ja .Lavx2.strcspn_avx2_flags_page
    vmovdqu xmm0, xmmword ptr [rsi]
    vpxor xmm3, xmm3, xmm3
    vpcmpeqb xmm1, xmm0, xmm3
    vpmovmskb r8d, xmm1
    test r8d, r8d
    je .Lavx2.strcspn_avx2_flags_6
    vmovdqu xmm1, xmmword ptr [rdi]
    vpcmpistri xmm0, xmm1, 0
    ja .Lavx2.strcspn_avx2_flags_next
    vpcmpeqb xmm1, xmm1, xmm3
    vpmovmskb eax, xmm1
    tzcnt eax, eax
    cmp ecx, eax
    cmovb eax, ecx
    ret
.Lavx2.strcspn_avx2_flags_next:
    test r8d, 1
    jne .Lavx2.strcspn_avx2_flags_4
    lea rax, [rdi + 16]
    and rax, -16
    jmp .Lavx2.strcspn_avx2_flags_13
.Lavx2.strcspn_avx2_flags_page:
    cmp byte ptr [rsi], 0
    je .Lavx2.strcspn_avx2_flags_4
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2.strcspn_avx2_flags_5
    vmovdqu xmm0, xmmword ptr [rsi]
.Lavx2.strcspn_avx2_flags_0:
    vpxor xmm3, xmm3, xmm3
    vpcmpeqb xmm1, xmm0, xmm3
    vpmovmskb r8d, xmm1
    test r8d, r8d
    je .Lavx2.strcspn_avx2_flags_6
.Lavx2.strcspn_avx2_flags_1:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2.strcspn_avx2_flags_11
    vmovdqu xmm1, xmmword ptr [rdi]
    mov eax, 16
.Lavx2.strcspn_avx2_flags_2:
    vpcmpistri xmm0, xmm1, 0
    jb .Lavx2.strcspn_avx2_flags_3
    jne .Lavx2.strcspn_avx2_flags_3
    vpcmpeqb xmm1, xmm1, xmm3
    vpmovmskb ecx, xmm1
    tzcnt ecx, ecx
.Lavx2.strcspn_avx2_flags_3:
    cmp rcx, rax
    jae .Lavx2.strcspn_avx2_flags_12
    mov rax, rcx
    ret
.Lavx2.strcspn_avx2_flags_4:
    jmp avx2.strlen_avx2
.Lavx2.strcspn_avx2_flags_5:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    vpxor xmm1, xmm1, xmm1
    mov eax, esi
    and eax, 15
    vmovd xmm0, eax
    vpbroadcastb xmm0, xmm0
    vpaddb xmm4, xmm2, xmm0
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
    jne .Lavx2.strcspn_avx2_flags_0
    vmovd xmm1, ecx
    vpbroadcastb xmm1, xmm1
    vpsubb xmm2, xmm2, xmm1
    vmovdqa xmm1, xmmword ptr [rsi + rcx]
    vpshufb xmm1, xmm1, xmm2
    vpor xmm0, xmm0, xmm1
    jmp .Lavx2.strcspn_avx2_flags_0
.Lavx2.strcspn_avx2_flags_6:
    lea rax, [rsi + 16]
    cmp byte ptr [rax], 0
    je .Lavx2.strcspn_avx2_flags_1
    mov ecx, eax
    and ecx, 4095
    cmp ecx, 4080
    ja .Lavx2.strcspn_avx2_flags_14
    vmovdqu xmm1, xmmword ptr [rax]
.Lavx2.strcspn_avx2_flags_7:
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb edx, xmm0
    test edx, edx
    je .Lavx2.strcspn_avx2_flags_15
.Lavx2.strcspn_avx2_flags_8:
    vmovdqu xmm2, xmmword ptr [rsi]
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2.strcspn_avx2_flags_16
    vmovdqu xmm4, xmmword ptr [rdi]
    mov ecx, 16
.Lavx2.strcspn_avx2_flags_9:
    vpcmpistrm xmm2, xmm4, 0
    vmovd r8d, xmm0
    vpcmpistrm xmm1, xmm4, 0
    sete al
    vmovd esi, xmm0
    or r8d, esi
    je .Lavx2.strcspn_avx2_flags_17
    tzcnt eax, r8d
.Lavx2.strcspn_avx2_flags_10:
    cmp rax, rcx
    jae .Lavx2.strcspn_avx2_flags_18
    ret
.Lavx2.strcspn_avx2_flags_11:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    mov ecx, edi
    and ecx, 15
    mov rax, rdi
    and rax, -16
    vmovdqa xmm4, xmmword ptr [rax]
    vmovd xmm1, ecx
    vpbroadcastb xmm1, xmm1
    vpaddb xmm2, xmm2, xmm1
    vpcmpgtb xmm1, xmm2, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm2, xmm1
    vpshufb xmm1, xmm4, xmm1
    mov eax, 16
    sub rax, rcx
    jmp .Lavx2.strcspn_avx2_flags_2
.Lavx2.strcspn_avx2_flags_12:
    cmp eax, 16
    jne .Lavx2.strcspn_avx2_flags_24
    lea rax, [rdi + 16]
    and rax, -16
.Lavx2.strcspn_avx2_flags_13:
    mov r9, rax
    mov rdx, 0xfffffffffffffff
    test r8d, 6
    je .Lavx2.strcspn_avx2_flags_25
    vmovd edx, xmm0
    test r8d, 2
    je .Lavx2.strcspn_avx2_flags_26
    mov rsi, rdi
    mov rdi, rax
    jmp strcspn_1_avx2
.Lavx2.strcspn_avx2_flags_14:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    mov ecx, eax
    and ecx, 15
    vmovd xmm0, ecx
    vpbroadcastb xmm0, xmm0
    vpaddb xmm1, xmm2, xmm0
    vpcmpgtb xmm0, xmm1, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm1, xmm0
    mov rdx, rax
    and rdx, -16
    vmovdqa xmm0, xmmword ptr [rdx]
    vpshufb xmm1, xmm0, xmm1
    mov edx, 16
    sub rdx, rcx
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb ecx, xmm0
    bzhi ecx, ecx, edx
    jne .Lavx2.strcspn_avx2_flags_7
    vmovd xmm0, edx
    vpbroadcastb xmm0, xmm0
    vpsubb xmm2, xmm2, xmm0
    vmovdqa xmm0, xmmword ptr [rax + rdx]
    vpshufb xmm0, xmm0, xmm2
    vpor xmm1, xmm1, xmm0
    jmp .Lavx2.strcspn_avx2_flags_7
.Lavx2.strcspn_avx2_flags_15:
    cmp byte ptr [rsi + 32], 0
    je .Lavx2.strcspn_avx2_flags_8
    mov rdx, rsi
    mov ecx, 1
    mov rsi, rdi
    jmp avx2.truffle_scan_long
.Lavx2.strcspn_avx2_flags_16:
    vmovdqa xmm4, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    vmovdqa xmm5, xmmword ptr [rcx]
    vmovd xmm0, eax
    vpbroadcastb xmm0, xmm0
    vpaddb xmm4, xmm4, xmm0
    vpcmpgtb xmm0, xmm4, xmmword ptr [rip + .LCPI1]
    vpor xmm0, xmm4, xmm0
    vpshufb xmm4, xmm5, xmm0
    mov ecx, 16
    sub rcx, rax
    jmp .Lavx2.strcspn_avx2_flags_9
.Lavx2.strcspn_avx2_flags_17:
    test al, al
    je .Lavx2.strcspn_avx2_flags_18
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt eax, eax
    jmp .Lavx2.strcspn_avx2_flags_10
.Lavx2.strcspn_avx2_flags_18:
    lea r9, [rdi + rcx]
    cmp ecx, 16
    jne .Lavx2.strcspn_avx2_flags_19
    lea r9, [rdi + 16]
    and r9, -16
.Lavx2.strcspn_avx2_flags_19:
    vmovdqa xmm4, xmmword ptr [r9]
    vpcmpistrm xmm2, xmm4, 0
    vmovd esi, xmm0
    vpcmpistrm xmm1, xmm4, 0
    sete al
    vmovd ecx, xmm0
    or esi, ecx
    je .Lavx2.strcspn_avx2_flags_27
    tzcnt ecx, esi
    cmp ecx, 16
    jb .Lavx2.strcspn_avx2_flags_28
.Lavx2.strcspn_avx2_flags_20:
    vmovdqa xmm4, xmmword ptr [r9 + 16]
    vpcmpistrm xmm2, xmm4, 0
    vmovd esi, xmm0
    vpcmpistrm xmm1, xmm4, 0
    sete al
    vmovd ecx, xmm0
    or esi, ecx
    je .Lavx2.strcspn_avx2_flags_30
    tzcnt ecx, esi
    cmp ecx, 16
    jb .Lavx2.strcspn_avx2_flags_31
.Lavx2.strcspn_avx2_flags_21:
    vmovdqa xmm4, xmmword ptr [r9 + 32]
    vpcmpistrm xmm2, xmm4, 0
    vmovd esi, xmm0
    vpcmpistrm xmm1, xmm4, 0
    sete al
    vmovd ecx, xmm0
    or esi, ecx
    je .Lavx2.strcspn_avx2_flags_32
    tzcnt ecx, esi
    cmp ecx, 16
    jb .Lavx2.strcspn_avx2_flags_33
.Lavx2.strcspn_avx2_flags_22:
    vmovdqa xmm4, xmmword ptr [r9 + 48]
    vpcmpistrm xmm2, xmm4, 0
    vmovd esi, xmm0
    vpcmpistrm xmm1, xmm4, 0
    sete al
    vmovd ecx, xmm0
    or esi, ecx
    je .Lavx2.strcspn_avx2_flags_34
    tzcnt ecx, esi
    cmp ecx, 16
    jb .Lavx2.strcspn_avx2_flags_35
.Lavx2.strcspn_avx2_flags_23:
    or edx, 0x10000
    tzcnt eax, edx
    lea rdx, [rax + 16]
    mov rsi, rdi
    vmovdqa xmm0, xmm2
    mov ecx, 1
    lea rdi, [r9 + 64]
    jmp avx2.truffle_scan32
.Lavx2.strcspn_avx2_flags_24:
    lea rax, [rdi + rax]
    jmp .Lavx2.strcspn_avx2_flags_13
    .balign 16
.Lavx2.strcspn_avx2_flags_25:
    vmovdqa xmm1, xmmword ptr [rax]
    vpcmpistri xmm0, xmm1, 0
    jbe .Lavx2.strcspn_avx2_flags_36
    dec rdx
    lea rax, [rax + 16]
    mov r9, rax
    jne .Lavx2.strcspn_avx2_flags_25
    or r8d, 0x10000
    tzcnt edx, r8d
    mov rsi, rdi
    vmovdqa xmm1, xmm3
    mov ecx, 1
    mov rdi, rax
    jmp avx2.truffle_scan32
.Lavx2.strcspn_avx2_flags_26:
    mov ecx, edx
    shr ecx, 8
    mov rsi, rdi
    mov rdi, rax
    jmp strcspn_2_avx2
.Lavx2.strcspn_avx2_flags_27:
    test al, al
    je .Lavx2.strcspn_avx2_flags_20
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Lavx2.strcspn_avx2_flags_20
.Lavx2.strcspn_avx2_flags_28:
    sub r9, rdi
.Lavx2.strcspn_avx2_flags_29:
    lea rax, [r9 + rcx]
    ret
.Lavx2.strcspn_avx2_flags_30:
    test al, al
    je .Lavx2.strcspn_avx2_flags_21
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Lavx2.strcspn_avx2_flags_21
    jmp .Lavx2.strcspn_avx2_flags_37
.Lavx2.strcspn_avx2_flags_31:
    add r9, 16
    jmp .Lavx2.strcspn_avx2_flags_28
.Lavx2.strcspn_avx2_flags_32:
    test al, al
    je .Lavx2.strcspn_avx2_flags_22
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Lavx2.strcspn_avx2_flags_22
    jmp .Lavx2.strcspn_avx2_flags_38
.Lavx2.strcspn_avx2_flags_33:
    add r9, 32
    jmp .Lavx2.strcspn_avx2_flags_28
.Lavx2.strcspn_avx2_flags_34:
    test al, al
    je .Lavx2.strcspn_avx2_flags_23
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Lavx2.strcspn_avx2_flags_23
    jmp .Lavx2.strcspn_avx2_flags_39
.Lavx2.strcspn_avx2_flags_35:
    add r9, 48
    jmp .Lavx2.strcspn_avx2_flags_28
.Lavx2.strcspn_avx2_flags_36:
    sub r9, rdi
    cmp ecx, 16
    jb .Lavx2.strcspn_avx2_flags_29
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    {disp32} jmp .Lavx2.strcspn_avx2_flags_29
.Lavx2.strcspn_avx2_flags_37:
    add r9, 16
    jmp .Lavx2.strcspn_avx2_flags_28
.Lavx2.strcspn_avx2_flags_38:
    add r9, 32
    jmp .Lavx2.strcspn_avx2_flags_28
.Lavx2.strcspn_avx2_flags_39:
    add r9, 48
    jmp .Lavx2.strcspn_avx2_flags_28
.size avx2.strcspn_avx2_flags, . - avx2.strcspn_avx2_flags

.subsection 54
.balign 64, 0xcc
.space 32, 0xcc
.type avx2_jcc.strcspn_avx2_flags_jcc, @function
avx2_jcc.strcspn_avx2_flags_jcc:
    mov eax, edi
    mov ecx, esi
    and eax, 4095
    and ecx, 4095
    cmp eax, ecx
    cmovb eax, ecx
    cmp eax, 4080
    ja .Lavx2_jcc.strcspn_avx2_flags_jcc_page
    vmovdqu xmm0, xmmword ptr [rsi]
    vpxor xmm3, xmm3, xmm3
    vpcmpeqb xmm1, xmm0, xmm3
    vpmovmskb r8d, xmm1
    test r8d, r8d
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_6
    vmovdqu xmm1, xmmword ptr [rdi]
    vpcmpistri xmm0, xmm1, 0
    .balign 32
    ja .Lavx2_jcc.strcspn_avx2_flags_jcc_next
    vpcmpeqb xmm1, xmm1, xmm3
    vpmovmskb eax, xmm1
    tzcnt eax, eax
    cmp ecx, eax
    cmovb eax, ecx
    ret
.Lavx2_jcc.strcspn_avx2_flags_jcc_next:
    .balign 32
    test r8d, 1
    jne .Lavx2_jcc.strcspn_avx2_flags_jcc_4
    lea rax, [rdi + 16]
    and rax, -16
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_13
    .balign 32
.Lavx2_jcc.strcspn_avx2_flags_jcc_page:
    cmp byte ptr [rsi], 0
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_4
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2_jcc.strcspn_avx2_flags_jcc_5
    vmovdqu xmm0, xmmword ptr [rsi]
.Lavx2_jcc.strcspn_avx2_flags_jcc_0:
    vpxor xmm3, xmm3, xmm3
    vpcmpeqb xmm1, xmm0, xmm3
    vpmovmskb r8d, xmm1
    test r8d, r8d
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_6
.Lavx2_jcc.strcspn_avx2_flags_jcc_1:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2_jcc.strcspn_avx2_flags_jcc_11
    vmovdqu xmm1, xmmword ptr [rdi]
    mov eax, 16
.Lavx2_jcc.strcspn_avx2_flags_jcc_2:
    vpcmpistri xmm0, xmm1, 0
    jb .Lavx2_jcc.strcspn_avx2_flags_jcc_3
    jne .Lavx2_jcc.strcspn_avx2_flags_jcc_3
    vpcmpeqb xmm1, xmm1, xmm3
    vpmovmskb ecx, xmm1
    tzcnt ecx, ecx
.Lavx2_jcc.strcspn_avx2_flags_jcc_3:
    .balign 32
    cmp rcx, rax
    jae .Lavx2_jcc.strcspn_avx2_flags_jcc_12
    mov rax, rcx
    ret
.Lavx2_jcc.strcspn_avx2_flags_jcc_4:
    jmp avx2_jcc.strlen_avx2_jcc
.Lavx2_jcc.strcspn_avx2_flags_jcc_5:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    vpxor xmm1, xmm1, xmm1
    mov eax, esi
    and eax, 15
    vmovd xmm0, eax
    vpbroadcastb xmm0, xmm0
    vpaddb xmm4, xmm2, xmm0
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
    jne .Lavx2_jcc.strcspn_avx2_flags_jcc_0
    vmovd xmm1, ecx
    vpbroadcastb xmm1, xmm1
    vpsubb xmm2, xmm2, xmm1
    vmovdqa xmm1, xmmword ptr [rsi + rcx]
    vpshufb xmm1, xmm1, xmm2
    vpor xmm0, xmm0, xmm1
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_0
.Lavx2_jcc.strcspn_avx2_flags_jcc_6:
    lea rax, [rsi + 16]
    cmp byte ptr [rax], 0
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_1
    mov ecx, eax
    and ecx, 4095
    .balign 32
    cmp ecx, 4080
    ja .Lavx2_jcc.strcspn_avx2_flags_jcc_14
    vmovdqu xmm1, xmmword ptr [rax]
.Lavx2_jcc.strcspn_avx2_flags_jcc_7:
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb edx, xmm0
    .balign 32
    test edx, edx
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_15
.Lavx2_jcc.strcspn_avx2_flags_jcc_8:
    vmovdqu xmm2, xmmword ptr [rsi]
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lavx2_jcc.strcspn_avx2_flags_jcc_16
    vmovdqu xmm4, xmmword ptr [rdi]
    mov ecx, 16
.Lavx2_jcc.strcspn_avx2_flags_jcc_9:
    vpcmpistrm xmm2, xmm4, 0
    vmovd r8d, xmm0
    vpcmpistrm xmm1, xmm4, 0
    sete al
    vmovd esi, xmm0
    or r8d, esi
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_17
    tzcnt eax, r8d
.Lavx2_jcc.strcspn_avx2_flags_jcc_10:
    cmp rax, rcx
    jae .Lavx2_jcc.strcspn_avx2_flags_jcc_18
    ret
.Lavx2_jcc.strcspn_avx2_flags_jcc_11:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    mov ecx, edi
    and ecx, 15
    mov rax, rdi
    and rax, -16
    vmovdqa xmm4, xmmword ptr [rax]
    vmovd xmm1, ecx
    vpbroadcastb xmm1, xmm1
    vpaddb xmm2, xmm2, xmm1
    vpcmpgtb xmm1, xmm2, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm2, xmm1
    vpshufb xmm1, xmm4, xmm1
    mov eax, 16
    sub rax, rcx
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_2
.Lavx2_jcc.strcspn_avx2_flags_jcc_12:
    .balign 32
    cmp eax, 16
    jne .Lavx2_jcc.strcspn_avx2_flags_jcc_24
    lea rax, [rdi + 16]
    and rax, -16
.Lavx2_jcc.strcspn_avx2_flags_jcc_13:
    mov r9, rax
    mov rdx, 0xfffffffffffffff
    .balign 32
    test r8d, 6
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_25
    vmovd edx, xmm0
    test r8d, 2
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_26
    mov rsi, rdi
    mov rdi, rax
    jmp strcspn_1_avx2
.Lavx2_jcc.strcspn_avx2_flags_jcc_14:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    mov ecx, eax
    and ecx, 15
    vmovd xmm0, ecx
    vpbroadcastb xmm0, xmm0
    vpaddb xmm1, xmm2, xmm0
    vpcmpgtb xmm0, xmm1, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm1, xmm0
    mov rdx, rax
    and rdx, -16
    vmovdqa xmm0, xmmword ptr [rdx]
    vpshufb xmm1, xmm0, xmm1
    mov edx, 16
    sub rdx, rcx
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb ecx, xmm0
    bzhi ecx, ecx, edx
    jne .Lavx2_jcc.strcspn_avx2_flags_jcc_7
    vmovd xmm0, edx
    vpbroadcastb xmm0, xmm0
    vpsubb xmm2, xmm2, xmm0
    vmovdqa xmm0, xmmword ptr [rax + rdx]
    vpshufb xmm0, xmm0, xmm2
    vpor xmm1, xmm1, xmm0
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_7
.Lavx2_jcc.strcspn_avx2_flags_jcc_15:
    .balign 32
    cmp byte ptr [rsi + 32], 0
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_8
    mov rdx, rsi
    mov ecx, 1
    mov rsi, rdi
    jmp avx2_jcc.truffle_scan_long_jcc
.Lavx2_jcc.strcspn_avx2_flags_jcc_16:
    vmovdqa xmm4, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    vmovdqa xmm5, xmmword ptr [rcx]
    vmovd xmm0, eax
    vpbroadcastb xmm0, xmm0
    vpaddb xmm4, xmm4, xmm0
    vpcmpgtb xmm0, xmm4, xmmword ptr [rip + .LCPI1]
    vpor xmm0, xmm4, xmm0
    vpshufb xmm4, xmm5, xmm0
    mov ecx, 16
    sub rcx, rax
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_9
.Lavx2_jcc.strcspn_avx2_flags_jcc_17:
    .balign 32
    test al, al
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_18
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt eax, eax
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_10
.Lavx2_jcc.strcspn_avx2_flags_jcc_18:
    lea r9, [rdi + rcx]
    cmp ecx, 16
    jne .Lavx2_jcc.strcspn_avx2_flags_jcc_19
    lea r9, [rdi + 16]
    and r9, -16
.Lavx2_jcc.strcspn_avx2_flags_jcc_19:
    vmovdqa xmm4, xmmword ptr [r9]
    vpcmpistrm xmm2, xmm4, 0
    vmovd esi, xmm0
    vpcmpistrm xmm1, xmm4, 0
    sete al
    vmovd ecx, xmm0
    or esi, ecx
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_27
    tzcnt ecx, esi
    cmp ecx, 16
    jb .Lavx2_jcc.strcspn_avx2_flags_jcc_28
.Lavx2_jcc.strcspn_avx2_flags_jcc_20:
    vmovdqa xmm4, xmmword ptr [r9 + 16]
    vpcmpistrm xmm2, xmm4, 0
    vmovd esi, xmm0
    vpcmpistrm xmm1, xmm4, 0
    sete al
    vmovd ecx, xmm0
    or esi, ecx
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_30
    tzcnt ecx, esi
    cmp ecx, 16
    jb .Lavx2_jcc.strcspn_avx2_flags_jcc_31
.Lavx2_jcc.strcspn_avx2_flags_jcc_21:
    vmovdqa xmm4, xmmword ptr [r9 + 32]
    vpcmpistrm xmm2, xmm4, 0
    vmovd esi, xmm0
    vpcmpistrm xmm1, xmm4, 0
    sete al
    vmovd ecx, xmm0
    or esi, ecx
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_32
    tzcnt ecx, esi
    cmp ecx, 16
    jb .Lavx2_jcc.strcspn_avx2_flags_jcc_33
.Lavx2_jcc.strcspn_avx2_flags_jcc_22:
    vmovdqa xmm4, xmmword ptr [r9 + 48]
    vpcmpistrm xmm2, xmm4, 0
    vmovd esi, xmm0
    vpcmpistrm xmm1, xmm4, 0
    sete al
    vmovd ecx, xmm0
    or esi, ecx
    .balign 32
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_34
    tzcnt ecx, esi
    cmp ecx, 16
    jb .Lavx2_jcc.strcspn_avx2_flags_jcc_35
.Lavx2_jcc.strcspn_avx2_flags_jcc_23:
    or edx, 0x10000
    tzcnt eax, edx
    lea rdx, [rax + 16]
    mov rsi, rdi
    vmovdqa xmm0, xmm2
    mov ecx, 1
    lea rdi, [r9 + 64]
    jmp avx2_jcc.truffle_scan32_jcc
.Lavx2_jcc.strcspn_avx2_flags_jcc_24:
    lea rax, [rdi + rax]
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_13
    .balign 32
.Lavx2_jcc.strcspn_avx2_flags_jcc_25:
    vmovdqa xmm1, xmmword ptr [rax]
    vpcmpistri xmm0, xmm1, 0
    jbe .Lavx2_jcc.strcspn_avx2_flags_jcc_36
    dec rdx
    lea rax, [rax + 16]
    mov r9, rax
    jne .Lavx2_jcc.strcspn_avx2_flags_jcc_25
    or r8d, 0x10000
    tzcnt edx, r8d
    mov rsi, rdi
    vmovdqa xmm1, xmm3
    mov ecx, 1
    mov rdi, rax
    jmp avx2_jcc.truffle_scan32_jcc
.Lavx2_jcc.strcspn_avx2_flags_jcc_26:
    mov ecx, edx
    shr ecx, 8
    mov rsi, rdi
    mov rdi, rax
    jmp jcc.strcspn_2_avx2
.Lavx2_jcc.strcspn_avx2_flags_jcc_27:
    test al, al
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_20
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Lavx2_jcc.strcspn_avx2_flags_jcc_20
.Lavx2_jcc.strcspn_avx2_flags_jcc_28:
    sub r9, rdi
.Lavx2_jcc.strcspn_avx2_flags_jcc_29:
    lea rax, [r9 + rcx]
    ret
.Lavx2_jcc.strcspn_avx2_flags_jcc_30:
    test al, al
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_21
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Lavx2_jcc.strcspn_avx2_flags_jcc_21
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_37
.Lavx2_jcc.strcspn_avx2_flags_jcc_31:
    add r9, 16
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_28
.Lavx2_jcc.strcspn_avx2_flags_jcc_32:
    test al, al
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_22
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Lavx2_jcc.strcspn_avx2_flags_jcc_22
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_38
.Lavx2_jcc.strcspn_avx2_flags_jcc_33:
    add r9, 32
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_28
.Lavx2_jcc.strcspn_avx2_flags_jcc_34:
    .balign 32
    test al, al
    je .Lavx2_jcc.strcspn_avx2_flags_jcc_23
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Lavx2_jcc.strcspn_avx2_flags_jcc_23
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_39
.Lavx2_jcc.strcspn_avx2_flags_jcc_35:
    add r9, 48
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_28
.Lavx2_jcc.strcspn_avx2_flags_jcc_36:
    sub r9, rdi
    cmp ecx, 16
    {disp32} jb .Lavx2_jcc.strcspn_avx2_flags_jcc_29
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    .balign 32
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_29
.Lavx2_jcc.strcspn_avx2_flags_jcc_37:
    add r9, 16
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_28
.Lavx2_jcc.strcspn_avx2_flags_jcc_38:
    add r9, 32
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_28
.Lavx2_jcc.strcspn_avx2_flags_jcc_39:
    add r9, 48
    .balign 32
    jmp .Lavx2_jcc.strcspn_avx2_flags_jcc_28
.size avx2_jcc.strcspn_avx2_flags_jcc, . - avx2_jcc.strcspn_avx2_flags_jcc

.subsection 66
.balign 64, 0xcc
.space 32, 0xcc
.type evex.strcspn_evex, @function
evex.strcspn_evex:
    cmp byte ptr [rsi], 0
    je .Levex.strcspn_evex_4
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Levex.strcspn_evex_5
    vmovdqu xmm0, xmmword ptr [rsi]
.Levex.strcspn_evex_0:
    vpxor xmm3, xmm3, xmm3
    vpcmpeqb xmm1, xmm0, xmm3
    vpmovmskb r8d, xmm1
    test r8d, r8d
    je .Levex.strcspn_evex_6
.Levex.strcspn_evex_1:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Levex.strcspn_evex_11
    vmovdqu xmm1, xmmword ptr [rdi]
    mov edx, 16
.Levex.strcspn_evex_2:
    vpcmpistri xmm0, xmm1, 0
    mov eax, ecx
    cmp eax, 16
    jne .Levex.strcspn_evex_3
    vpcmpistri xmm0, xmm1, 0
    jne .Levex.strcspn_evex_3
    vpcmpeqb xmm1, xmm1, xmm3
    vpmovmskb eax, xmm1
    tzcnt eax, eax
.Levex.strcspn_evex_3:
    cmp rax, rdx
    jae .Levex.strcspn_evex_12
    ret
.Levex.strcspn_evex_4:
    jmp evex.strlen_evex512
.Levex.strcspn_evex_5:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    vpxor xmm1, xmm1, xmm1
    mov eax, esi
    and eax, 15
    vpbroadcastb xmm0, eax
    vpaddb xmm4, xmm2, xmm0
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
    jne .Levex.strcspn_evex_0
    vpbroadcastb xmm1, ecx
    vpsubb xmm2, xmm2, xmm1
    vmovdqa xmm1, xmmword ptr [rsi + rcx]
    vpshufb xmm1, xmm1, xmm2
    vpor xmm0, xmm0, xmm1
    jmp .Levex.strcspn_evex_0
.Levex.strcspn_evex_6:
    lea rax, [rsi + 16]
    cmp byte ptr [rax], 0
    je .Levex.strcspn_evex_1
    mov ecx, eax
    and ecx, 4095
    cmp ecx, 4080
    ja .Levex.strcspn_evex_14
    vmovdqu xmm1, xmmword ptr [rax]
.Levex.strcspn_evex_7:
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb edx, xmm0
    test edx, edx
    je .Levex.strcspn_evex_15
.Levex.strcspn_evex_8:
    vmovdqu xmm2, xmmword ptr [rsi]
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Levex.strcspn_evex_16
    vmovdqu xmm4, xmmword ptr [rdi]
    mov esi, 16
.Levex.strcspn_evex_9:
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex.strcspn_evex_17
    tzcnt eax, ecx
.Levex.strcspn_evex_10:
    cmp rax, rsi
    jae .Levex.strcspn_evex_18
    ret
.Levex.strcspn_evex_11:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    vmovdqa xmm4, xmmword ptr [rcx]
    vpbroadcastb xmm1, eax
    vpaddb xmm2, xmm2, xmm1
    vpcmpgtb xmm1, xmm2, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm2, xmm1
    vpshufb xmm1, xmm4, xmm1
    mov edx, 16
    sub rdx, rax
    jmp .Levex.strcspn_evex_2
.Levex.strcspn_evex_12:
    lea rax, [rdi + rdx]
    cmp edx, 16
    jne .Levex.strcspn_evex_13
    lea rax, [rdi + 16]
    and rax, -16
.Levex.strcspn_evex_13:
    mov r9, rax
    mov rdx, 0xfffffffffffffff
    test r8d, 6
    je .Levex.strcspn_evex_24
    vmovd edx, xmm0
    test r8d, 2
    je .Levex.strcspn_evex_25
    mov rsi, rdi
    mov rdi, rax
    jmp strcspn_1_evex512
.Levex.strcspn_evex_14:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    mov ecx, eax
    and ecx, 15
    vpbroadcastb xmm0, ecx
    vpaddb xmm1, xmm2, xmm0
    vpcmpgtb xmm0, xmm1, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm1, xmm0
    mov rdx, rax
    and rdx, -16
    vmovdqa xmm0, xmmword ptr [rdx]
    vpshufb xmm1, xmm0, xmm1
    mov edx, 16
    sub rdx, rcx
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb ecx, xmm0
    bzhi ecx, ecx, edx
    jne .Levex.strcspn_evex_7
    vpbroadcastb xmm0, edx
    vpsubb xmm2, xmm2, xmm0
    vmovdqa xmm0, xmmword ptr [rax + rdx]
    vpshufb xmm0, xmm0, xmm2
    vpor xmm1, xmm1, xmm0
    jmp .Levex.strcspn_evex_7
.Levex.strcspn_evex_15:
    cmp byte ptr [rsi + 32], 0
    je .Levex.strcspn_evex_8
    mov rdx, rsi
    mov ecx, 1
    mov rsi, rdi
    jmp evex.truffle_scan_long
.Levex.strcspn_evex_16:
    vmovdqa xmm4, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    vmovdqa xmm5, xmmword ptr [rcx]
    vpbroadcastb xmm0, eax
    vpaddb xmm4, xmm4, xmm0
    vpcmpgtb xmm0, xmm4, xmmword ptr [rip + .LCPI1]
    vpor xmm0, xmm4, xmm0
    vpshufb xmm4, xmm5, xmm0
    mov esi, 16
    sub rsi, rax
    jmp .Levex.strcspn_evex_9
.Levex.strcspn_evex_17:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex.strcspn_evex_18
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt eax, eax
    jmp .Levex.strcspn_evex_10
.Levex.strcspn_evex_18:
    lea r9, [rdi + rsi]
    cmp esi, 16
    jne .Levex.strcspn_evex_19
    lea r9, [rdi + 16]
    and r9, -16
.Levex.strcspn_evex_19:
    vmovdqa xmm4, xmmword ptr [r9]
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex.strcspn_evex_26
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex.strcspn_evex_27
.Levex.strcspn_evex_20:
    vmovdqa xmm4, xmmword ptr [r9 + 16]
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex.strcspn_evex_29
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex.strcspn_evex_30
.Levex.strcspn_evex_21:
    vmovdqa xmm4, xmmword ptr [r9 + 32]
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex.strcspn_evex_31
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex.strcspn_evex_32
.Levex.strcspn_evex_22:
    vmovdqa xmm4, xmmword ptr [r9 + 48]
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex.strcspn_evex_33
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex.strcspn_evex_34
.Levex.strcspn_evex_23:
    or edx, 0x10000
    tzcnt eax, edx
    lea rdx, [rax + 16]
    mov rsi, rdi
    vmovdqa xmm0, xmm2
    mov ecx, 1
    lea rdi, [r9 + 64]
    jmp evex.truffle_scan32
    .balign 32
.Levex.strcspn_evex_24:
    vmovdqa xmm1, xmmword ptr [rax]
    vpcmpistri xmm0, xmm1, 0
    jbe .Levex.strcspn_evex_35
    dec rdx
    lea rax, [rax + 16]
    mov r9, rax
    jne .Levex.strcspn_evex_24
    or r8d, 0x10000
    tzcnt edx, r8d
    mov rsi, rdi
    vmovdqa xmm1, xmm3
    mov ecx, 1
    mov rdi, rax
    jmp evex.truffle_scan32
.Levex.strcspn_evex_25:
    mov ecx, edx
    shr ecx, 8
    mov rsi, rdi
    mov rdi, rax
    jmp strcspn_2_evex512
.Levex.strcspn_evex_26:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex.strcspn_evex_20
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Levex.strcspn_evex_20
.Levex.strcspn_evex_27:
    sub r9, rdi
.Levex.strcspn_evex_28:
    lea rax, [r9 + rcx]
    ret
.Levex.strcspn_evex_29:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex.strcspn_evex_21
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Levex.strcspn_evex_21
    jmp .Levex.strcspn_evex_36
.Levex.strcspn_evex_30:
    add r9, 16
    jmp .Levex.strcspn_evex_27
.Levex.strcspn_evex_31:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex.strcspn_evex_22
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Levex.strcspn_evex_22
    jmp .Levex.strcspn_evex_37
.Levex.strcspn_evex_32:
    add r9, 32
    jmp .Levex.strcspn_evex_27
.Levex.strcspn_evex_33:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex.strcspn_evex_23
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Levex.strcspn_evex_23
    jmp .Levex.strcspn_evex_38
.Levex.strcspn_evex_34:
    add r9, 48
    {disp32} jmp .Levex.strcspn_evex_27
.Levex.strcspn_evex_35:
    vpcmpistri xmm0, xmm1, 0
    sub r9, rdi
    cmp ecx, 16
    {disp32} jb .Levex.strcspn_evex_28
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    jmp .Levex.strcspn_evex_28
.Levex.strcspn_evex_36:
    add r9, 16
    jmp .Levex.strcspn_evex_27
.Levex.strcspn_evex_37:
    add r9, 32
    jmp .Levex.strcspn_evex_27
.Levex.strcspn_evex_38:
    add r9, 48
    jmp .Levex.strcspn_evex_27
.size evex.strcspn_evex, . - evex.strcspn_evex

.subsection 78
.balign 64, 0xcc
.space 32, 0xcc
.type evex_jcc.strcspn_evex_jcc, @function
evex_jcc.strcspn_evex_jcc:
    cmp byte ptr [rsi], 0
    je .Levex_jcc.strcspn_evex_jcc_4
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Levex_jcc.strcspn_evex_jcc_5
    vmovdqu xmm0, xmmword ptr [rsi]
.Levex_jcc.strcspn_evex_jcc_0:
    vpxor xmm3, xmm3, xmm3
    vpcmpeqb xmm1, xmm0, xmm3
    vpmovmskb r8d, xmm1
    test r8d, r8d
    je .Levex_jcc.strcspn_evex_jcc_6
.Levex_jcc.strcspn_evex_jcc_1:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Levex_jcc.strcspn_evex_jcc_11
    vmovdqu xmm1, xmmword ptr [rdi]
    mov edx, 16
.Levex_jcc.strcspn_evex_jcc_2:
    vpcmpistri xmm0, xmm1, 0
    mov eax, ecx
    cmp eax, 16
    jne .Levex_jcc.strcspn_evex_jcc_3
    vpcmpistri xmm0, xmm1, 0
    jne .Levex_jcc.strcspn_evex_jcc_3
    vpcmpeqb xmm1, xmm1, xmm3
    vpmovmskb eax, xmm1
    tzcnt eax, eax
.Levex_jcc.strcspn_evex_jcc_3:
    cmp rax, rdx
    jae .Levex_jcc.strcspn_evex_jcc_12
    ret
.Levex_jcc.strcspn_evex_jcc_4:
    jmp evex_jcc.strlen_evex512_jcc
.Levex_jcc.strcspn_evex_jcc_5:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    vpxor xmm1, xmm1, xmm1
    mov eax, esi
    and eax, 15
    vpbroadcastb xmm0, eax
    vpaddb xmm4, xmm2, xmm0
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
    jne .Levex_jcc.strcspn_evex_jcc_0
    vpbroadcastb xmm1, ecx
    vpsubb xmm2, xmm2, xmm1
    vmovdqa xmm1, xmmword ptr [rsi + rcx]
    vpshufb xmm1, xmm1, xmm2
    vpor xmm0, xmm0, xmm1
    jmp .Levex_jcc.strcspn_evex_jcc_0
.Levex_jcc.strcspn_evex_jcc_6:
    lea rax, [rsi + 16]
    cmp byte ptr [rax], 0
    je .Levex_jcc.strcspn_evex_jcc_1
    mov ecx, eax
    and ecx, 4095
    .balign 32
    cmp ecx, 4080
    ja .Levex_jcc.strcspn_evex_jcc_14
    vmovdqu xmm1, xmmword ptr [rax]
.Levex_jcc.strcspn_evex_jcc_7:
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb edx, xmm0
    .balign 32
    test edx, edx
    je .Levex_jcc.strcspn_evex_jcc_15
.Levex_jcc.strcspn_evex_jcc_8:
    vmovdqu xmm2, xmmword ptr [rsi]
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Levex_jcc.strcspn_evex_jcc_16
    vmovdqu xmm4, xmmword ptr [rdi]
    mov esi, 16
.Levex_jcc.strcspn_evex_jcc_9:
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    .balign 32
    je .Levex_jcc.strcspn_evex_jcc_17
    tzcnt eax, ecx
.Levex_jcc.strcspn_evex_jcc_10:
    cmp rax, rsi
    jae .Levex_jcc.strcspn_evex_jcc_18
    ret
.Levex_jcc.strcspn_evex_jcc_11:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    vmovdqa xmm4, xmmword ptr [rcx]
    vpbroadcastb xmm1, eax
    vpaddb xmm2, xmm2, xmm1
    vpcmpgtb xmm1, xmm2, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm2, xmm1
    vpshufb xmm1, xmm4, xmm1
    mov edx, 16
    sub rdx, rax
    jmp .Levex_jcc.strcspn_evex_jcc_2
.Levex_jcc.strcspn_evex_jcc_12:
    lea rax, [rdi + rdx]
    cmp edx, 16
    jne .Levex_jcc.strcspn_evex_jcc_13
    lea rax, [rdi + 16]
    and rax, -16
.Levex_jcc.strcspn_evex_jcc_13:
    mov r9, rax
    mov rdx, 0xfffffffffffffff
    test r8d, 6
    je .Levex_jcc.strcspn_evex_jcc_24
    vmovd edx, xmm0
    test r8d, 2
    je .Levex_jcc.strcspn_evex_jcc_25
    mov rsi, rdi
    mov rdi, rax
    jmp strcspn_1_evex512
.Levex_jcc.strcspn_evex_jcc_14:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    mov ecx, eax
    and ecx, 15
    vpbroadcastb xmm0, ecx
    vpaddb xmm1, xmm2, xmm0
    vpcmpgtb xmm0, xmm1, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm1, xmm0
    mov rdx, rax
    and rdx, -16
    vmovdqa xmm0, xmmword ptr [rdx]
    vpshufb xmm1, xmm0, xmm1
    mov edx, 16
    sub rdx, rcx
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb ecx, xmm0
    bzhi ecx, ecx, edx
    jne .Levex_jcc.strcspn_evex_jcc_7
    vpbroadcastb xmm0, edx
    vpsubb xmm2, xmm2, xmm0
    vmovdqa xmm0, xmmword ptr [rax + rdx]
    vpshufb xmm0, xmm0, xmm2
    vpor xmm1, xmm1, xmm0
    jmp .Levex_jcc.strcspn_evex_jcc_7
.Levex_jcc.strcspn_evex_jcc_15:
    cmp byte ptr [rsi + 32], 0
    je .Levex_jcc.strcspn_evex_jcc_8
    mov rdx, rsi
    mov ecx, 1
    mov rsi, rdi
    .balign 32
    jmp evex_jcc.truffle_scan_long_jcc
.Levex_jcc.strcspn_evex_jcc_16:
    vmovdqa xmm4, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    vmovdqa xmm5, xmmword ptr [rcx]
    vpbroadcastb xmm0, eax
    vpaddb xmm4, xmm4, xmm0
    vpcmpgtb xmm0, xmm4, xmmword ptr [rip + .LCPI1]
    vpor xmm0, xmm4, xmm0
    vpshufb xmm4, xmm5, xmm0
    mov esi, 16
    sub rsi, rax
    jmp .Levex_jcc.strcspn_evex_jcc_9
.Levex_jcc.strcspn_evex_jcc_17:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex_jcc.strcspn_evex_jcc_18
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt eax, eax
    jmp .Levex_jcc.strcspn_evex_jcc_10
.Levex_jcc.strcspn_evex_jcc_18:
    lea r9, [rdi + rsi]
    cmp esi, 16
    jne .Levex_jcc.strcspn_evex_jcc_19
    lea r9, [rdi + 16]
    and r9, -16
.Levex_jcc.strcspn_evex_jcc_19:
    vmovdqa xmm4, xmmword ptr [r9]
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex_jcc.strcspn_evex_jcc_26
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex_jcc.strcspn_evex_jcc_27
.Levex_jcc.strcspn_evex_jcc_20:
    vmovdqa xmm4, xmmword ptr [r9 + 16]
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex_jcc.strcspn_evex_jcc_29
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex_jcc.strcspn_evex_jcc_30
.Levex_jcc.strcspn_evex_jcc_21:
    vmovdqa xmm4, xmmword ptr [r9 + 32]
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex_jcc.strcspn_evex_jcc_31
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex_jcc.strcspn_evex_jcc_32
.Levex_jcc.strcspn_evex_jcc_22:
    vmovdqa xmm4, xmmword ptr [r9 + 48]
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex_jcc.strcspn_evex_jcc_33
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex_jcc.strcspn_evex_jcc_34
.Levex_jcc.strcspn_evex_jcc_23:
    or edx, 0x10000
    tzcnt eax, edx
    lea rdx, [rax + 16]
    mov rsi, rdi
    vmovdqa xmm0, xmm2
    mov ecx, 1
    lea rdi, [r9 + 64]
    jmp evex_jcc.truffle_scan32_jcc
    .balign 16
.Levex_jcc.strcspn_evex_jcc_24:
    vmovdqa xmm1, xmmword ptr [rax]
    vpcmpistri xmm0, xmm1, 0
    .balign 32
    jbe .Levex_jcc.strcspn_evex_jcc_35
    dec rdx
    lea rax, [rax + 16]
    mov r9, rax
    jne .Levex_jcc.strcspn_evex_jcc_24
    or r8d, 0x10000
    tzcnt edx, r8d
    mov rsi, rdi
    vmovdqa xmm1, xmm3
    mov ecx, 1
    mov rdi, rax
    jmp evex_jcc.truffle_scan32_jcc
.Levex_jcc.strcspn_evex_jcc_25:
    mov ecx, edx
    shr ecx, 8
    mov rsi, rdi
    mov rdi, rax
    .balign 32
    jmp strcspn_2_evex512
.Levex_jcc.strcspn_evex_jcc_26:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex_jcc.strcspn_evex_jcc_20
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    .balign 32
    cmp ecx, 16
    jae .Levex_jcc.strcspn_evex_jcc_20
.Levex_jcc.strcspn_evex_jcc_27:
    sub r9, rdi
.Levex_jcc.strcspn_evex_jcc_28:
    lea rax, [r9 + rcx]
    ret
.Levex_jcc.strcspn_evex_jcc_29:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex_jcc.strcspn_evex_jcc_21
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Levex_jcc.strcspn_evex_jcc_21
    {disp32} jmp .Levex_jcc.strcspn_evex_jcc_36
.Levex_jcc.strcspn_evex_jcc_30:
    add r9, 16
    jmp .Levex_jcc.strcspn_evex_jcc_27
.Levex_jcc.strcspn_evex_jcc_31:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex_jcc.strcspn_evex_jcc_22
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Levex_jcc.strcspn_evex_jcc_22
    .balign 32
    jmp .Levex_jcc.strcspn_evex_jcc_37
.Levex_jcc.strcspn_evex_jcc_32:
    add r9, 32
    jmp .Levex_jcc.strcspn_evex_jcc_27
.Levex_jcc.strcspn_evex_jcc_33:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex_jcc.strcspn_evex_jcc_23
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Levex_jcc.strcspn_evex_jcc_23
    jmp .Levex_jcc.strcspn_evex_jcc_38
.Levex_jcc.strcspn_evex_jcc_34:
    add r9, 48
    {disp32} jmp .Levex_jcc.strcspn_evex_jcc_27
.Levex_jcc.strcspn_evex_jcc_35:
    vpcmpistri xmm0, xmm1, 0
    sub r9, rdi
    .balign 32
    cmp ecx, 16
    jb .Levex_jcc.strcspn_evex_jcc_28
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    jmp .Levex_jcc.strcspn_evex_jcc_28
.Levex_jcc.strcspn_evex_jcc_36:
    add r9, 16
    .balign 32
    jmp .Levex_jcc.strcspn_evex_jcc_27
.Levex_jcc.strcspn_evex_jcc_37:
    add r9, 32
    jmp .Levex_jcc.strcspn_evex_jcc_27
.Levex_jcc.strcspn_evex_jcc_38:
    add r9, 48
    jmp .Levex_jcc.strcspn_evex_jcc_27
.size evex_jcc.strcspn_evex_jcc, . - evex_jcc.strcspn_evex_jcc

.subsection 90
.balign 64, 0xcc
.space 32, 0xcc
.type evex512.strcspn_evex, @function
evex512.strcspn_evex:
    cmp byte ptr [rsi], 0
    je .Levex512.strcspn_evex_4
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Levex512.strcspn_evex_5
    vmovdqu xmm0, xmmword ptr [rsi]
.Levex512.strcspn_evex_0:
    vpxor xmm3, xmm3, xmm3
    vpcmpeqb xmm1, xmm0, xmm3
    vpmovmskb r8d, xmm1
    test r8d, r8d
    je .Levex512.strcspn_evex_6
.Levex512.strcspn_evex_1:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Levex512.strcspn_evex_11
    vmovdqu xmm1, xmmword ptr [rdi]
    mov edx, 16
.Levex512.strcspn_evex_2:
    vpcmpistri xmm0, xmm1, 0
    mov eax, ecx
    cmp eax, 16
    jne .Levex512.strcspn_evex_3
    vpcmpistri xmm0, xmm1, 0
    jne .Levex512.strcspn_evex_3
    vpcmpeqb xmm1, xmm1, xmm3
    vpmovmskb eax, xmm1
    tzcnt eax, eax
.Levex512.strcspn_evex_3:
    cmp rax, rdx
    jae .Levex512.strcspn_evex_12
    ret
.Levex512.strcspn_evex_4:
    jmp evex512.strlen_evex512
.Levex512.strcspn_evex_5:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    vpxor xmm1, xmm1, xmm1
    mov eax, esi
    and eax, 15
    vpbroadcastb xmm0, eax
    vpaddb xmm4, xmm2, xmm0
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
    jne .Levex512.strcspn_evex_0
    vpbroadcastb xmm1, ecx
    vpsubb xmm2, xmm2, xmm1
    vmovdqa xmm1, xmmword ptr [rsi + rcx]
    vpshufb xmm1, xmm1, xmm2
    vpor xmm0, xmm0, xmm1
    jmp .Levex512.strcspn_evex_0
.Levex512.strcspn_evex_6:
    lea rax, [rsi + 16]
    cmp byte ptr [rax], 0
    je .Levex512.strcspn_evex_1
    mov ecx, eax
    and ecx, 4095
    cmp ecx, 4080
    ja .Levex512.strcspn_evex_14
    vmovdqu xmm1, xmmword ptr [rax]
.Levex512.strcspn_evex_7:
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb edx, xmm0
    test edx, edx
    je .Levex512.strcspn_evex_15
.Levex512.strcspn_evex_8:
    vmovdqu xmm2, xmmword ptr [rsi]
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Levex512.strcspn_evex_16
    vmovdqu xmm4, xmmword ptr [rdi]
    mov esi, 16
.Levex512.strcspn_evex_9:
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex512.strcspn_evex_17
    tzcnt eax, ecx
.Levex512.strcspn_evex_10:
    cmp rax, rsi
    jae .Levex512.strcspn_evex_18
    ret
.Levex512.strcspn_evex_11:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    vmovdqa xmm4, xmmword ptr [rcx]
    vpbroadcastb xmm1, eax
    vpaddb xmm2, xmm2, xmm1
    vpcmpgtb xmm1, xmm2, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm2, xmm1
    vpshufb xmm1, xmm4, xmm1
    mov edx, 16
    sub rdx, rax
    jmp .Levex512.strcspn_evex_2
.Levex512.strcspn_evex_12:
    lea rax, [rdi + rdx]
    cmp edx, 16
    jne .Levex512.strcspn_evex_13
    lea rax, [rdi + 16]
    and rax, -16
.Levex512.strcspn_evex_13:
    mov r9, rax
    mov rdx, 0xfffffffffffffff
    test r8d, 6
    je .Levex512.strcspn_evex_24
    vmovd edx, xmm0
    test r8d, 2
    je .Levex512.strcspn_evex_25
    mov rsi, rdi
    mov rdi, rax
    jmp strcspn_1_evex512
.Levex512.strcspn_evex_14:
    vmovdqa xmm2, xmmword ptr [rip + .LCPI0]
    mov ecx, eax
    and ecx, 15
    vpbroadcastb xmm0, ecx
    vpaddb xmm1, xmm2, xmm0
    vpcmpgtb xmm0, xmm1, xmmword ptr [rip + .LCPI1]
    vpor xmm1, xmm1, xmm0
    mov rdx, rax
    and rdx, -16
    vmovdqa xmm0, xmmword ptr [rdx]
    vpshufb xmm1, xmm0, xmm1
    mov edx, 16
    sub rdx, rcx
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb ecx, xmm0
    bzhi ecx, ecx, edx
    jne .Levex512.strcspn_evex_7
    vpbroadcastb xmm0, edx
    vpsubb xmm2, xmm2, xmm0
    vmovdqa xmm0, xmmword ptr [rax + rdx]
    vpshufb xmm0, xmm0, xmm2
    vpor xmm1, xmm1, xmm0
    jmp .Levex512.strcspn_evex_7
.Levex512.strcspn_evex_15:
    cmp byte ptr [rsi + 32], 0
    je .Levex512.strcspn_evex_8
    mov rdx, rsi
    mov ecx, 1
    mov rsi, rdi
    jmp evex.truffle_scan_long
.Levex512.strcspn_evex_16:
    vmovdqa xmm4, xmmword ptr [rip + .LCPI0]
    mov eax, edi
    and eax, 15
    mov rcx, rdi
    and rcx, -16
    vmovdqa xmm5, xmmword ptr [rcx]
    vpbroadcastb xmm0, eax
    vpaddb xmm4, xmm4, xmm0
    vpcmpgtb xmm0, xmm4, xmmword ptr [rip + .LCPI1]
    vpor xmm0, xmm4, xmm0
    vpshufb xmm4, xmm5, xmm0
    mov esi, 16
    sub rsi, rax
    jmp .Levex512.strcspn_evex_9
.Levex512.strcspn_evex_17:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex512.strcspn_evex_18
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt eax, eax
    jmp .Levex512.strcspn_evex_10
.Levex512.strcspn_evex_18:
    lea r9, [rdi + rsi]
    cmp esi, 16
    jne .Levex512.strcspn_evex_19
    lea r9, [rdi + 16]
    and r9, -16
.Levex512.strcspn_evex_19:
    vmovdqa xmm4, xmmword ptr [r9]
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex512.strcspn_evex_26
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex512.strcspn_evex_27
.Levex512.strcspn_evex_20:
    vmovdqa xmm4, xmmword ptr [r9 + 16]
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex512.strcspn_evex_29
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex512.strcspn_evex_30
.Levex512.strcspn_evex_21:
    vmovdqa xmm4, xmmword ptr [r9 + 32]
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex512.strcspn_evex_31
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex512.strcspn_evex_32
.Levex512.strcspn_evex_22:
    vmovdqa xmm4, xmmword ptr [r9 + 48]
    vpcmpistrm xmm2, xmm4, 0
    vmovd ecx, xmm0
    vpcmpistrm xmm1, xmm4, 0
    vmovd eax, xmm0
    or ecx, eax
    je .Levex512.strcspn_evex_33
    tzcnt ecx, ecx
    cmp ecx, 16
    jb .Levex512.strcspn_evex_34
.Levex512.strcspn_evex_23:
    or edx, 0x10000
    tzcnt eax, edx
    lea rdx, [rax + 16]
    mov rsi, rdi
    vmovdqa xmm0, xmm2
    mov ecx, 1
    lea rdi, [r9 + 64]
    jmp evex.truffle_scan32
    .balign 32
.Levex512.strcspn_evex_24:
    vmovdqa xmm1, xmmword ptr [rax]
    vpcmpistri xmm0, xmm1, 0
    jbe .Levex512.strcspn_evex_35
    dec rdx
    lea rax, [rax + 16]
    mov r9, rax
    jne .Levex512.strcspn_evex_24
    or r8d, 0x10000
    tzcnt edx, r8d
    mov rsi, rdi
    vmovdqa xmm1, xmm3
    mov ecx, 1
    mov rdi, rax
    jmp evex.truffle_scan32
.Levex512.strcspn_evex_25:
    mov ecx, edx
    shr ecx, 8
    mov rsi, rdi
    mov rdi, rax
    jmp strcspn_2_evex512
.Levex512.strcspn_evex_26:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex512.strcspn_evex_20
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Levex512.strcspn_evex_20
.Levex512.strcspn_evex_27:
    sub r9, rdi
.Levex512.strcspn_evex_28:
    lea rax, [r9 + rcx]
    ret
.Levex512.strcspn_evex_29:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex512.strcspn_evex_21
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Levex512.strcspn_evex_21
    jmp .Levex512.strcspn_evex_36
.Levex512.strcspn_evex_30:
    add r9, 16
    jmp .Levex512.strcspn_evex_27
.Levex512.strcspn_evex_31:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex512.strcspn_evex_22
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Levex512.strcspn_evex_22
    jmp .Levex512.strcspn_evex_37
.Levex512.strcspn_evex_32:
    add r9, 32
    jmp .Levex512.strcspn_evex_27
.Levex512.strcspn_evex_33:
    vpcmpistri xmm2, xmm4, 0
    jne .Levex512.strcspn_evex_23
    vpcmpeqb xmm0, xmm4, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    cmp ecx, 16
    jae .Levex512.strcspn_evex_23
    jmp .Levex512.strcspn_evex_38
.Levex512.strcspn_evex_34:
    add r9, 48
    {disp32} jmp .Levex512.strcspn_evex_27
.Levex512.strcspn_evex_35:
    vpcmpistri xmm0, xmm1, 0
    sub r9, rdi
    cmp ecx, 16
    {disp32} jb .Levex512.strcspn_evex_28
    vpcmpeqb xmm0, xmm1, xmm3
    vpmovmskb eax, xmm0
    tzcnt ecx, eax
    jmp .Levex512.strcspn_evex_28
.Levex512.strcspn_evex_36:
    add r9, 16
    jmp .Levex512.strcspn_evex_27
.Levex512.strcspn_evex_37:
    add r9, 32
    jmp .Levex512.strcspn_evex_27
.Levex512.strcspn_evex_38:
    add r9, 48
    jmp .Levex512.strcspn_evex_27
.size evex512.strcspn_evex, . - evex512.strcspn_evex

.subsection 109
.balign 64, 0xcc
.space 32, 0xcc
.type strcspn_1_sse2, @function
strcspn_1_sse2:
    pxor xmm3, xmm3
    movd xmm2, edx
    punpcklbw xmm2, xmm2
    pshuflw xmm2, xmm2, 0
    pshufd xmm2, xmm2, 0
    mov rax, rdi
    and rax, -16
    movdqa xmm1, xmmword ptr [rax]
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmm2
    pcmpeqb xmm1, xmm3
    por xmm0, xmm1
    pmovmskb edx, xmm0
    mov ecx, edi
    and ecx, 15
    shr edx, cl
    test edx, edx
    je .Lstrcspn_1_sse2_1
    mov rax, rdi
.Lstrcspn_1_sse2_0:
    sub rax, rsi
    tzcnt ecx, edx
    lea rax, [rax + rcx]
    ret
    .balign 16
.Lstrcspn_1_sse2_1:
    add rax, 16
    movdqa xmm1, xmmword ptr [rax]
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmm2
    pcmpeqb xmm1, xmm3
    por xmm0, xmm1
    pmovmskb edx, xmm0
    test edx, edx
    je .Lstrcspn_1_sse2_1
    jmp .Lstrcspn_1_sse2_0
.size strcspn_1_sse2, . - strcspn_1_sse2

.subsection 110
.balign 64, 0xcc
.type strcspn_2_sse2, @function
strcspn_2_sse2:
    pxor xmm5, xmm5
    movd xmm4, edx
    punpcklbw xmm4, xmm4
    pshuflw xmm4, xmm4, 0
    pshufd xmm4, xmm4, 0
    movd xmm3, ecx
    punpcklbw xmm3, xmm3
    pshuflw xmm3, xmm3, 0
    pshufd xmm3, xmm3, 0
    mov rax, rdi
    and rax, -16
    movdqa xmm2, xmmword ptr [rax]
    movdqa xmm1, xmm2
    pcmpeqb xmm1, xmm4
    movdqa xmm0, xmm2
    pcmpeqb xmm0, xmm3
    por xmm1, xmm0
    pcmpeqb xmm2, xmm5
    por xmm1, xmm2
    pmovmskb edx, xmm1
    mov ecx, edi
    and ecx, 15
    shr edx, cl
    test edx, edx
    je .Lstrcspn_2_sse2_1
    mov rax, rdi
.Lstrcspn_2_sse2_0:
    sub rax, rsi
    tzcnt ecx, edx
    lea rax, [rax + rcx]
    ret
    .balign 16
.Lstrcspn_2_sse2_1:
    add rax, 16
    movdqa xmm2, xmmword ptr [rax]
    movdqa xmm1, xmm2
    pcmpeqb xmm1, xmm4
    movdqa xmm0, xmm2
    pcmpeqb xmm0, xmm3
    por xmm1, xmm0
    pcmpeqb xmm2, xmm5
    por xmm1, xmm2
    pmovmskb edx, xmm1
    test edx, edx
    je .Lstrcspn_2_sse2_1
    jmp .Lstrcspn_2_sse2_0
.size strcspn_2_sse2, . - strcspn_2_sse2

.subsection 116
.balign 64, 0xcc
.space 32, 0xcc
.type strcspn_1_sse42, @function
strcspn_1_sse42:
    pxor xmm3, xmm3
    movd xmm2, edx
    pshufb xmm2, xmm3
    mov rax, rdi
    and rax, -16
    movdqa xmm1, xmmword ptr [rax]
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmm2
    pcmpeqb xmm1, xmm3
    por xmm0, xmm1
    pmovmskb edx, xmm0
    mov ecx, edi
    and ecx, 15
    shr edx, cl
    test edx, edx
    je .Lstrcspn_1_sse42_1
    mov rax, rdi
.Lstrcspn_1_sse42_0:
    sub rax, rsi
    tzcnt ecx, edx
    lea rax, [rax + rcx]
    ret
    .balign 16
.Lstrcspn_1_sse42_1:
    add rax, 16
    movdqa xmm1, xmmword ptr [rax]
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmm2
    pcmpeqb xmm1, xmm3
    por xmm0, xmm1
    pmovmskb edx, xmm0
    test edx, edx
    je .Lstrcspn_1_sse42_1
    jmp .Lstrcspn_1_sse42_0
.size strcspn_1_sse42, . - strcspn_1_sse42

.subsection 117
.balign 64, 0xcc
.type strcspn_2_sse42, @function
strcspn_2_sse42:
    pxor xmm5, xmm5
    movd xmm4, edx
    pshufb xmm4, xmm5
    movd xmm3, ecx
    pshufb xmm3, xmm5
    mov rax, rdi
    and rax, -16
    movdqa xmm2, xmmword ptr [rax]
    movdqa xmm1, xmm2
    pcmpeqb xmm1, xmm4
    movdqa xmm0, xmm2
    pcmpeqb xmm0, xmm3
    por xmm1, xmm0
    pcmpeqb xmm2, xmm5
    por xmm1, xmm2
    pmovmskb edx, xmm1
    mov ecx, edi
    and ecx, 15
    shr edx, cl
    test edx, edx
    je .Lstrcspn_2_sse42_1
    mov rax, rdi
.Lstrcspn_2_sse42_0:
    sub rax, rsi
    tzcnt ecx, edx
    lea rax, [rax + rcx]
    ret
    .balign 32
.Lstrcspn_2_sse42_1:
    add rax, 16
    movdqa xmm2, xmmword ptr [rax]
    movdqa xmm1, xmm2
    pcmpeqb xmm1, xmm4
    movdqa xmm0, xmm2
    pcmpeqb xmm0, xmm3
    por xmm1, xmm0
    pcmpeqb xmm2, xmm5
    por xmm1, xmm2
    pmovmskb edx, xmm1
    test edx, edx
    je .Lstrcspn_2_sse42_1
    jmp .Lstrcspn_2_sse42_0
.size strcspn_2_sse42, . - strcspn_2_sse42

.subsection 134
.balign 64, 0xcc
.space 32, 0xcc
.type strcspn_1_avx2, @function
strcspn_1_avx2:
.type jcc.strcspn_1_avx2, @function
jcc.strcspn_1_avx2:
    vpxor xmm3, xmm3, xmm3
    vmovd xmm2, edx
    vpbroadcastb ymm2, xmm2
    mov rax, rdi
    and rax, -32
    vmovdqa ymm0, ymmword ptr [rax]
    vpcmpeqb ymm1, ymm0, ymm2
    vpcmpeqb ymm0, ymm0, ymm3
    vpor ymm0, ymm1, ymm0
    vpmovmskb ecx, ymm0
    shrx ecx, ecx, edi
    test ecx, ecx
    je .Lstrcspn_1_avx2_1
    mov rax, rdi
.Lstrcspn_1_avx2_0:
    sub rax, rsi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
    .balign 16
.Lstrcspn_1_avx2_1:
    add rax, 32
    vmovdqa ymm0, ymmword ptr [rax]
    vpcmpeqb ymm1, ymm0, ymm2
    vpcmpeqb ymm0, ymm0, ymm3
    vpor ymm0, ymm1, ymm0
    vpmovmskb ecx, ymm0
    test ecx, ecx
    je .Lstrcspn_1_avx2_1
    jmp .Lstrcspn_1_avx2_0
.size strcspn_1_avx2, . - strcspn_1_avx2
.size jcc.strcspn_1_avx2, . - jcc.strcspn_1_avx2

.subsection 135
.balign 64, 0xcc
.space 32, 0xcc
.type strcspn_2_avx2, @function
strcspn_2_avx2:
    vpxor xmm5, xmm5, xmm5
    vmovd xmm4, edx
    vpbroadcastb ymm4, xmm4
    vmovd xmm3, ecx
    vpbroadcastb ymm3, xmm3
    mov rax, rdi
    and rax, -32
    vmovdqa ymm2, ymmword ptr [rax]
    vpcmpeqb ymm1, ymm2, ymm4
    vpcmpeqb ymm0, ymm2, ymm3
    vpor ymm0, ymm1, ymm0
    vpcmpeqb ymm1, ymm2, ymm5
    vpor ymm0, ymm0, ymm1
    vpmovmskb ecx, ymm0
    shrx ecx, ecx, edi
    test ecx, ecx
    je .Lstrcspn_2_avx2_1
    mov rax, rdi
.Lstrcspn_2_avx2_0:
    sub rax, rsi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
    .balign 32
.Lstrcspn_2_avx2_1:
    add rax, 32
    vmovdqa ymm2, ymmword ptr [rax]
    vpcmpeqb ymm1, ymm2, ymm4
    vpcmpeqb ymm0, ymm2, ymm3
    vpor ymm0, ymm1, ymm0
    vpcmpeqb ymm1, ymm2, ymm5
    vpor ymm0, ymm0, ymm1
    vpmovmskb ecx, ymm0
    test ecx, ecx
    je .Lstrcspn_2_avx2_1
    jmp .Lstrcspn_2_avx2_0
.size strcspn_2_avx2, . - strcspn_2_avx2

.subsection 157
.balign 64, 0xcc
.space 32, 0xcc
.type strcspn_1_evex512, @function
strcspn_1_evex512:
.type jcc.strcspn_1_evex512, @function
jcc.strcspn_1_evex512:
    vpbroadcastb zmm17, edx
    mov rax, rdi
    and rax, -64
    vmovdqa64 zmm16, zmmword ptr [rax]
    vptestmb k1, zmm16, zmm16
    vpcmpneqb k1{k1}, zmm16, zmm17
    kmovq rcx, k1
    not rcx
    shrx rcx, rcx, rdi
    test rcx, rcx
    je .Lstrcspn_1_evex512_1
    mov rax, rdi
.Lstrcspn_1_evex512_0:
    sub rax, rsi
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    ret
    .balign 32
.Lstrcspn_1_evex512_1:
    add rax, 64
    vmovdqa64 zmm16, zmmword ptr [rax]
    vptestmb k1, zmm16, zmm16
    vpcmpneqb k1{k1}, zmm16, zmm17
    kortestq k1, k1
    jc .Lstrcspn_1_evex512_1
    kmovq rcx, k1
    not rcx
    jmp .Lstrcspn_1_evex512_0
.size strcspn_1_evex512, . - strcspn_1_evex512
.size jcc.strcspn_1_evex512, . - jcc.strcspn_1_evex512

.subsection 158
.balign 64, 0xcc
.type strcspn_2_evex512, @function
strcspn_2_evex512:
.type jcc.strcspn_2_evex512, @function
jcc.strcspn_2_evex512:
    vpbroadcastb zmm18, edx
    vpbroadcastb zmm17, ecx
    mov rax, rdi
    and rax, -64
    vmovdqa64 zmm16, zmmword ptr [rax]
    vptestmb k1, zmm16, zmm16
    vpcmpneqb k1{k1}, zmm16, zmm18
    vpcmpneqb k1{k1}, zmm16, zmm17
    kmovq rcx, k1
    not rcx
    shrx rcx, rcx, rdi
    test rcx, rcx
    je .Lstrcspn_2_evex512_1
    mov rax, rdi
.Lstrcspn_2_evex512_0:
    sub rax, rsi
    tzcnt rcx, rcx
    lea rax, [rax + rcx]
    ret
    .balign 32
.Lstrcspn_2_evex512_1:
    add rax, 64
    vmovdqa64 zmm16, zmmword ptr [rax]
    vptestmb k1, zmm16, zmm16
    vpcmpneqb k1{k1}, zmm16, zmm18
    vpcmpneqb k1{k1}, zmm16, zmm17
    kortestq k1, k1
    jc .Lstrcspn_2_evex512_1
    kmovq rcx, k1
    not rcx
    jmp .Lstrcspn_2_evex512_0
.size strcspn_2_evex512, . - strcspn_2_evex512
.size jcc.strcspn_2_evex512, . - jcc.strcspn_2_evex512

.subsection 173
.balign 64, 0xcc
.space 32, 0xcc
.type jcc.strcspn_2_avx2, @function
jcc.strcspn_2_avx2:
    vpxor xmm5, xmm5, xmm5
    vmovd xmm4, edx
    vpbroadcastb ymm4, xmm4
    vmovd xmm3, ecx
    vpbroadcastb ymm3, xmm3
    mov rax, rdi
    and rax, -32
    vmovdqa ymm2, ymmword ptr [rax]
    vpcmpeqb ymm1, ymm2, ymm4
    vpcmpeqb ymm0, ymm2, ymm3
    vpor ymm0, ymm1, ymm0
    vpcmpeqb ymm1, ymm2, ymm5
    vpor ymm0, ymm0, ymm1
    vpmovmskb ecx, ymm0
    shrx ecx, ecx, edi
    .balign 32
    test ecx, ecx
    je .Ljcc.strcspn_2_avx2_1
    mov rax, rdi
.Ljcc.strcspn_2_avx2_0:
    sub rax, rsi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
    .balign 32
.Ljcc.strcspn_2_avx2_1:
    add rax, 32
    vmovdqa ymm2, ymmword ptr [rax]
    vpcmpeqb ymm1, ymm2, ymm4
    vpcmpeqb ymm0, ymm2, ymm3
    vpor ymm0, ymm1, ymm0
    vpcmpeqb ymm1, ymm2, ymm5
    vpor ymm0, ymm0, ymm1
    vpmovmskb ecx, ymm0
    test ecx, ecx
    je .Ljcc.strcspn_2_avx2_1
    jmp .Ljcc.strcspn_2_avx2_0
.size jcc.strcspn_2_avx2, . - jcc.strcspn_2_avx2

.subsection 180
.balign 64, 0xcc
.type base.strcspn_table, @function
base.strcspn_table:
.type sse42.strcspn_table, @function
sse42.strcspn_table:
    sub rsp, 256
    pxor xmm0, xmm0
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
    jmp .Lbase.strcspn_table_1
    .balign 16
.Lbase.strcspn_table_0:
    movzx eax, byte ptr [rsi]
    mov byte ptr [rsp + rax], 1
    inc rsi
.Lbase.strcspn_table_1:
    cmp byte ptr [rsi], 0
    jne .Lbase.strcspn_table_0
    mov byte ptr [rsp], 1
    movzx eax, byte ptr [rdi]
    cmp byte ptr [rsp + rax], 0
    je .Lbase.strcspn_table_2
    xor eax, eax
    add rsp, 256
    ret
.Lbase.strcspn_table_2:
    movzx eax, byte ptr [rdi + 1]
    cmp byte ptr [rsp + rax], 0
    je .Lbase.strcspn_table_3
    mov eax, 1
    add rsp, 256
    ret
.Lbase.strcspn_table_3:
    movzx eax, byte ptr [rdi + 2]
    cmp byte ptr [rsp + rax], 0
    je .Lbase.strcspn_table_4
    mov eax, 2
    add rsp, 256
    ret
.Lbase.strcspn_table_4:
    movzx eax, byte ptr [rdi + 3]
    cmp byte ptr [rsp + rax], 0
    je .Lbase.strcspn_table_5
    mov eax, 3
    add rsp, 256
    ret
.Lbase.strcspn_table_5:
    mov rcx, rdi
    and rcx, -4
    jmp .Lbase.strcspn_table_7
    .balign 16
.Lbase.strcspn_table_6:
    mov rcx, r9
.Lbase.strcspn_table_7:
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
    je .Lbase.strcspn_table_6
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
.size base.strcspn_table, . - base.strcspn_table
.size sse42.strcspn_table, . - sse42.strcspn_table
