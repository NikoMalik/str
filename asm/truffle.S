.subsection 183
.balign 64, 0xcc
.space 32, 0xcc
.type avx2.truffle_scan_long, @function
avx2.truffle_scan_long:
    push rbx
    push rbp
    vpxor xmm0, xmm0, xmm0
    vmovdqu ymmword ptr [rsp - 32], ymm0
    mov qword ptr [rsp - 32], 0
    mov qword ptr [rsp - 24], 0
    mov qword ptr [rsp - 16], 0
    mov qword ptr [rsp - 8], 0
    mov r8d, 1
    test ecx, ecx
    je .Lavx2.truffle_scan_long_0
    mov qword ptr [rsp - 32], 1
    .balign 16
.Lavx2.truffle_scan_long_0:
    cmp byte ptr [rdx], 0
    je .Lavx2.truffle_scan_long_1
    movzx eax, byte ptr [rdx]
    mov ebp, eax
    shr ebp, 7
    mov ebx, eax
    shr ebx, 3
    and ebx, 1
    lea ebp, [rbx + rbp*2]
    mov ebx, eax
    shr ebx, 4
    and ebx, 7
    shlx rbx, r8, rbx
    lea rax, [rax*8 + 0]
    shlx rax, rbx, rax
    or qword ptr [rsp + rbp*8 - 32], rax
    inc rdx
    jmp .Lavx2.truffle_scan_long_0
.Lavx2.truffle_scan_long_1:
    vmovdqu xmm0, xmmword ptr [rsp - 32]
    vmovdqu xmm1, xmmword ptr [rsp - 16]
    mov edx, ecx
    pop rbp
    pop rbx
    jmp avx2.truffle_scan
.size avx2.truffle_scan_long, . - avx2.truffle_scan_long

.subsection 184
.balign 64, 0xcc
.type avx2.truffle_scan32, @function
avx2.truffle_scan32:
    vinserti128 ymm0, ymm0, xmm1, 1
    vpand ymm2, ymm0, ymmword ptr [rip + .LCPI3]
    vpsrlw ymm1, ymm0, 3
    vpand ymm1, ymm1, ymmword ptr [rip + .LCPI4]
    vpor ymm2, ymm2, ymm1
    vbroadcasti128 ymm1, xmmword ptr [rip + .LCPI5]
    vpsrlw ymm0, ymm0, 4
    vpand ymm0, ymm0, ymmword ptr [rip + .LCPI6]
    vpshufb ymm0, ymm1, ymm0
    vmovdqu ymmword ptr [rsp - 64], ymm2
    vmovdqu ymmword ptr [rsp - 32], ymm0
    vmovd xmm0, ecx
    xor eax, eax
    cmp rdx, 3
    {disp32} jbe .Lavx2.truffle_scan32_1
    vmovdqa ymm1, ymmword ptr [rip + .LCPI7]
    xor eax, eax
.Lavx2.truffle_scan32_0:
    vpbroadcastb ymm2, byte ptr [rsp + rax - 64]
    vpcmpeqb ymm3, ymm1, ymm2
    vpbroadcastb ymm2, byte ptr [rsp + rax - 32]
    vpand ymm2, ymm3, ymm2
    vpor ymm3, ymm0, ymm2
    vpbroadcastb ymm0, byte ptr [rsp + rax - 63]
    vpcmpeqb ymm2, ymm1, ymm0
    vpbroadcastb ymm0, byte ptr [rsp + rax - 31]
    vpand ymm0, ymm2, ymm0
    vpor ymm3, ymm3, ymm0
    vpbroadcastb ymm0, byte ptr [rsp + rax - 62]
    vpcmpeqb ymm2, ymm1, ymm0
    vpbroadcastb ymm0, byte ptr [rsp + rax - 30]
    vpand ymm0, ymm2, ymm0
    vpor ymm3, ymm3, ymm0
    vpbroadcastb ymm0, byte ptr [rsp + rax - 61]
    vpcmpeqb ymm2, ymm1, ymm0
    vpbroadcastb ymm0, byte ptr [rsp + rax - 29]
    vpand ymm0, ymm2, ymm0
    lea r8, [rax + 7]
    add rax, 4
    vpor ymm0, ymm3, ymm0
    cmp r8, rdx
    jb .Lavx2.truffle_scan32_0
.Lavx2.truffle_scan32_1:
    vmovdqa ymm1, ymm0
    cmp rax, rdx
    jae .Lavx2.truffle_scan32_3
    vmovdqa ymm3, ymmword ptr [rip + .LCPI7]
    .balign 16
.Lavx2.truffle_scan32_2:
    vpbroadcastb ymm1, byte ptr [rsp + rax - 64]
    vpcmpeqb ymm2, ymm3, ymm1
    vpbroadcastb ymm1, byte ptr [rsp + rax - 32]
    vpand ymm1, ymm2, ymm1
    inc rax
    vpor ymm0, ymm0, ymm1
    vmovdqa ymm1, ymm0
    cmp rax, rdx
    jb .Lavx2.truffle_scan32_2
.Lavx2.truffle_scan32_3:
    vextracti128 xmm1, ymm1, 1
    mov edx, ecx
    jmp avx2.truffle_scan
.size avx2.truffle_scan32, . - avx2.truffle_scan32

.subsection 188
.balign 64, 0xcc
.space 48, 0xcc
.type avx2.truffle_scan, @function
avx2.truffle_scan:
    vpxor xmm2, xmm2, xmm2
    vinserti128 ymm0, ymm0, xmm0, 1
    vinserti128 ymm8, ymm1, xmm1, 1
    vbroadcasti128 ymm7, xmmword ptr [rip + .LCPI5]
    dec edx
    mov rax, rdi
    and rax, -32
    vmovdqa ymm4, ymmword ptr [rax]
    vpshufb ymm3, ymm0, ymm4
    vpxor ymm1, ymm4, ymmword ptr [rip + .LCPI8]
    vpshufb ymm1, ymm8, ymm1
    vpor ymm1, ymm3, ymm1
    vpsrlw ymm3, ymm4, 4
    vpand ymm3, ymm3, ymmword ptr [rip + .LCPI6]
    vpshufb ymm3, ymm7, ymm3
    vpand ymm1, ymm1, ymm3
    vpcmpeqb ymm1, ymm1, ymm2
    vpmovmskb ecx, ymm1
    not ecx
    xor ecx, edx
    shrx ecx, ecx, edi
    test ecx, ecx
    je .Lavx2.truffle_scan_1
    mov rax, rdi
.Lavx2.truffle_scan_0:
    sub rax, rsi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
.Lavx2.truffle_scan_1:
    vmovdqa ymm6, ymmword ptr [rip + .LCPI8]
    vmovdqa ymm5, ymmword ptr [rip + .LCPI6]
    not edx
    .balign 32
.Lavx2.truffle_scan_2:
    add rax, 32
    vmovdqa ymm4, ymmword ptr [rax]
    vpshufb ymm3, ymm0, ymm4
    vpxor ymm1, ymm4, ymm6
    vpshufb ymm1, ymm8, ymm1
    vpor ymm1, ymm3, ymm1
    vpsrlw ymm3, ymm4, 4
    vpand ymm3, ymm3, ymm5
    vpshufb ymm3, ymm7, ymm3
    vpand ymm1, ymm1, ymm3
    vpcmpeqb ymm1, ymm1, ymm2
    vpmovmskb ecx, ymm1
    xor ecx, edx
    je .Lavx2.truffle_scan_2
    jmp .Lavx2.truffle_scan_0
.size avx2.truffle_scan, . - avx2.truffle_scan

.subsection 190
.balign 64, 0xcc
.space 32, 0xcc
.type avx2_jcc.truffle_scan_long_jcc, @function
avx2_jcc.truffle_scan_long_jcc:
    push rbx
    push rbp
    vpxor xmm0, xmm0, xmm0
    vmovdqu ymmword ptr [rsp - 32], ymm0
    mov qword ptr [rsp - 32], 0
    mov qword ptr [rsp - 24], 0
    mov qword ptr [rsp - 16], 0
    mov qword ptr [rsp - 8], 0
    mov r8d, 1
    test ecx, ecx
    je .Lavx2_jcc.truffle_scan_long_jcc_0
    mov qword ptr [rsp - 32], 1
    .balign 16
.Lavx2_jcc.truffle_scan_long_jcc_0:
    cmp byte ptr [rdx], 0
    je .Lavx2_jcc.truffle_scan_long_jcc_1
    movzx eax, byte ptr [rdx]
    mov ebp, eax
    shr ebp, 7
    mov ebx, eax
    shr ebx, 3
    and ebx, 1
    lea ebp, [rbx + rbp*2]
    mov ebx, eax
    shr ebx, 4
    and ebx, 7
    shlx rbx, r8, rbx
    lea rax, [rax*8 + 0]
    shlx rax, rbx, rax
    or qword ptr [rsp + rbp*8 - 32], rax
    inc rdx
    jmp .Lavx2_jcc.truffle_scan_long_jcc_0
.Lavx2_jcc.truffle_scan_long_jcc_1:
    vmovdqu xmm0, xmmword ptr [rsp - 32]
    vmovdqu xmm1, xmmword ptr [rsp - 16]
    mov edx, ecx
    pop rbp
    pop rbx
    .balign 32
    jmp avx2_jcc.truffle_scan_jcc
.size avx2_jcc.truffle_scan_long_jcc, . - avx2_jcc.truffle_scan_long_jcc

.subsection 191
.balign 64, 0xcc
.type avx2_jcc.truffle_scan32_jcc, @function
avx2_jcc.truffle_scan32_jcc:
    vinserti128 ymm0, ymm0, xmm1, 1
    vpand ymm2, ymm0, ymmword ptr [rip + .LCPI3]
    vpsrlw ymm1, ymm0, 3
    vpand ymm1, ymm1, ymmword ptr [rip + .LCPI4]
    vpor ymm2, ymm2, ymm1
    vbroadcasti128 ymm1, xmmword ptr [rip + .LCPI5]
    vpsrlw ymm0, ymm0, 4
    vpand ymm0, ymm0, ymmword ptr [rip + .LCPI6]
    vpshufb ymm0, ymm1, ymm0
    vmovdqu ymmword ptr [rsp - 64], ymm2
    vmovdqu ymmword ptr [rsp - 32], ymm0
    vmovd xmm0, ecx
    xor eax, eax
    cmp rdx, 3
    {disp32} jbe .Lavx2_jcc.truffle_scan32_jcc_1
    vmovdqa ymm1, ymmword ptr [rip + .LCPI7]
    xor eax, eax
.Lavx2_jcc.truffle_scan32_jcc_0:
    vpbroadcastb ymm2, byte ptr [rsp + rax - 64]
    vpcmpeqb ymm3, ymm1, ymm2
    vpbroadcastb ymm2, byte ptr [rsp + rax - 32]
    vpand ymm2, ymm3, ymm2
    vpor ymm3, ymm0, ymm2
    vpbroadcastb ymm0, byte ptr [rsp + rax - 63]
    vpcmpeqb ymm2, ymm1, ymm0
    vpbroadcastb ymm0, byte ptr [rsp + rax - 31]
    vpand ymm0, ymm2, ymm0
    vpor ymm3, ymm3, ymm0
    vpbroadcastb ymm0, byte ptr [rsp + rax - 62]
    vpcmpeqb ymm2, ymm1, ymm0
    vpbroadcastb ymm0, byte ptr [rsp + rax - 30]
    vpand ymm0, ymm2, ymm0
    vpor ymm3, ymm3, ymm0
    vpbroadcastb ymm0, byte ptr [rsp + rax - 61]
    vpcmpeqb ymm2, ymm1, ymm0
    vpbroadcastb ymm0, byte ptr [rsp + rax - 29]
    vpand ymm0, ymm2, ymm0
    lea r8, [rax + 7]
    add rax, 4
    vpor ymm0, ymm3, ymm0
    cmp r8, rdx
    jb .Lavx2_jcc.truffle_scan32_jcc_0
.Lavx2_jcc.truffle_scan32_jcc_1:
    vmovdqa ymm1, ymm0
    cmp rax, rdx
    jae .Lavx2_jcc.truffle_scan32_jcc_3
    vmovdqa ymm3, ymmword ptr [rip + .LCPI7]
    .balign 16
.Lavx2_jcc.truffle_scan32_jcc_2:
    vpbroadcastb ymm1, byte ptr [rsp + rax - 64]
    vpcmpeqb ymm2, ymm3, ymm1
    vpbroadcastb ymm1, byte ptr [rsp + rax - 32]
    vpand ymm1, ymm2, ymm1
    inc rax
    vpor ymm0, ymm0, ymm1
    vmovdqa ymm1, ymm0
    cmp rax, rdx
    jb .Lavx2_jcc.truffle_scan32_jcc_2
.Lavx2_jcc.truffle_scan32_jcc_3:
    vextracti128 xmm1, ymm1, 1
    mov edx, ecx
    .balign 32
    jmp avx2_jcc.truffle_scan_jcc
.size avx2_jcc.truffle_scan32_jcc, . - avx2_jcc.truffle_scan32_jcc

.subsection 195
.balign 64, 0xcc
.space 32, 0xcc
.type avx2_jcc.truffle_scan_jcc, @function
avx2_jcc.truffle_scan_jcc:
    vpxor xmm2, xmm2, xmm2
    vinserti128 ymm0, ymm0, xmm0, 1
    vinserti128 ymm8, ymm1, xmm1, 1
    vbroadcasti128 ymm7, xmmword ptr [rip + .LCPI5]
    dec edx
    mov rax, rdi
    and rax, -32
    vmovdqa ymm4, ymmword ptr [rax]
    vpshufb ymm3, ymm0, ymm4
    vpxor ymm1, ymm4, ymmword ptr [rip + .LCPI8]
    vpshufb ymm1, ymm8, ymm1
    vpor ymm1, ymm3, ymm1
    vpsrlw ymm3, ymm4, 4
    vpand ymm3, ymm3, ymmword ptr [rip + .LCPI6]
    vpshufb ymm3, ymm7, ymm3
    vpand ymm1, ymm1, ymm3
    vpcmpeqb ymm1, ymm1, ymm2
    vpmovmskb ecx, ymm1
    not ecx
    xor ecx, edx
    shrx ecx, ecx, edi
    test ecx, ecx
    je .Lavx2_jcc.truffle_scan_jcc_1
    mov rax, rdi
.Lavx2_jcc.truffle_scan_jcc_0:
    sub rax, rsi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    vzeroupper
    ret
.Lavx2_jcc.truffle_scan_jcc_1:
    vmovdqa ymm6, ymmword ptr [rip + .LCPI8]
    vmovdqa ymm5, ymmword ptr [rip + .LCPI6]
    not edx
    .balign 16
.Lavx2_jcc.truffle_scan_jcc_2:
    add rax, 32
    vmovdqa ymm4, ymmword ptr [rax]
    vpshufb ymm3, ymm0, ymm4
    vpxor ymm1, ymm4, ymm6
    vpshufb ymm1, ymm8, ymm1
    vpor ymm1, ymm3, ymm1
    vpsrlw ymm3, ymm4, 4
    vpand ymm3, ymm3, ymm5
    vpshufb ymm3, ymm7, ymm3
    vpand ymm1, ymm1, ymm3
    vpcmpeqb ymm1, ymm1, ymm2
    vpmovmskb ecx, ymm1
    xor ecx, edx
    je .Lavx2_jcc.truffle_scan_jcc_2
    jmp .Lavx2_jcc.truffle_scan_jcc_0
.size avx2_jcc.truffle_scan_jcc, . - avx2_jcc.truffle_scan_jcc

.subsection 197
.balign 64, 0xcc
.space 32, 0xcc
.type evex.truffle_scan_long, @function
evex.truffle_scan_long:
.type evex512.truffle_scan_long, @function
evex512.truffle_scan_long:
    push rbx
    push rbp
    vpxord xmm16, xmm16, xmm16
    vmovdqu64 ymmword ptr [rsp - 32], ymm16
    mov qword ptr [rsp - 32], 0
    mov qword ptr [rsp - 24], 0
    mov qword ptr [rsp - 16], 0
    mov qword ptr [rsp - 8], 0
    mov r8d, 1
    test ecx, ecx
    je .Levex.truffle_scan_long_0
    mov qword ptr [rsp - 32], 1
    .balign 16
.Levex.truffle_scan_long_0:
    cmp byte ptr [rdx], 0
    je .Levex.truffle_scan_long_1
    movzx eax, byte ptr [rdx]
    mov ebp, eax
    shr ebp, 7
    mov ebx, eax
    shr ebx, 3
    and ebx, 1
    lea ebp, [rbx + rbp*2]
    mov ebx, eax
    shr ebx, 4
    and ebx, 7
    shlx rbx, r8, rbx
    lea rax, [rax*8 + 0]
    shlx rax, rbx, rax
    or qword ptr [rsp + rbp*8 - 32], rax
    inc rdx
    jmp .Levex.truffle_scan_long_0
.Levex.truffle_scan_long_1:
    vmovdqu xmm0, xmmword ptr [rsp - 32]
    vmovdqu xmm1, xmmword ptr [rsp - 16]
    mov edx, ecx
    pop rbp
    pop rbx
    jmp evex.truffle_scan
.size evex.truffle_scan_long, . - evex.truffle_scan_long
.size evex512.truffle_scan_long, . - evex512.truffle_scan_long

.subsection 198
.balign 64, 0xcc
.type evex.truffle_scan32, @function
evex.truffle_scan32:
.type evex512.truffle_scan32, @function
evex512.truffle_scan32:
    push rbx
    push rbp
    vmovdqa64 xmm17, xmm0
    vpxord xmm16, xmm16, xmm16
    vinserti32x4 ymm17, ymm17, xmm1, 1
    vpandd ymm19, ymm17, ymmword ptr [rip + .LCPI3]
    vpsrlw ymm18, ymm17, 3
    vpandd ymm18, ymm18, ymmword ptr [rip + .LCPI4]
    vpord ymm19, ymm19, ymm18
    vbroadcasti32x4 ymm18, xmmword ptr [rip + .LCPI5]
    vpsrlw ymm17, ymm17, 4
    vpandd ymm17, ymm17, ymmword ptr [rip + .LCPI6]
    vpshufb ymm17, ymm18, ymm17
    vmovdqu64 ymmword ptr [rsp - 96], ymm19
    vmovdqu64 ymmword ptr [rsp - 64], ymm17
    vmovdqu64 ymmword ptr [rsp - 32], ymm16
    xor eax, eax
    test ecx, ecx
    je .Levex.truffle_scan32_0
    mov byte ptr [rsp - 32], 1
    xor eax, eax
    .balign 32
.Levex.truffle_scan32_0:
    cmp rax, rdx
    jae .Levex.truffle_scan32_1
    movzx ebp, byte ptr [rsp + rax - 96]
    movzx ebx, byte ptr [rsp + rbp - 32]
    movzx r8d, byte ptr [rsp + rax - 64]
    or ebx, r8d
    mov byte ptr [rsp + rbp - 32], bl
    inc rax
    jmp .Levex.truffle_scan32_0
.Levex.truffle_scan32_1:
    vmovdqu xmm0, xmmword ptr [rsp - 32]
    vmovdqu xmm1, xmmword ptr [rsp - 16]
    mov edx, ecx
    pop rbp
    pop rbx
    {disp32} jmp evex.truffle_scan
.size evex.truffle_scan32, . - evex.truffle_scan32
.size evex512.truffle_scan32, . - evex512.truffle_scan32

.subsection 200
.balign 64, 0xcc
.space 32, 0xcc
.type evex.truffle_scan, @function
evex.truffle_scan:
.type evex_jcc.truffle_scan_jcc, @function
evex_jcc.truffle_scan_jcc:
.type evex512.truffle_scan, @function
evex512.truffle_scan:
    vmovdqa64 xmm16, xmm0
    vmovdqa64 xmm23, xmm1
    vinserti32x4 ymm16, ymm16, xmm16, 1
    vinserti32x4 ymm23, ymm23, xmm23, 1
    vbroadcasti32x4 ymm22, xmmword ptr [rip + .LCPI5]
    dec edx
    mov rax, rdi
    and rax, -32
    vmovdqa64 ymm17, ymmword ptr [rax]
    vpshufb ymm19, ymm16, ymm17
    vpxord ymm18, ymm17, ymmword ptr [rip + .LCPI8]
    vpshufb ymm18, ymm23, ymm18
    vpsrlw ymm17, ymm17, 4
    vpandd ymm17, ymm17, ymmword ptr [rip + .LCPI6]
    vpshufb ymm17, ymm22, ymm17
    vpternlogd ymm19, ymm18, ymm17, 168
    vptestmb k0, ymm19, ymm19
    kmovd ecx, k0
    xor ecx, edx
    shrx ecx, ecx, edi
    test ecx, ecx
    je .Levex.truffle_scan_1
    mov rax, rdi
.Levex.truffle_scan_0:
    sub rax, rsi
    tzcnt ecx, ecx
    lea rax, [rax + rcx]
    ret
.Levex.truffle_scan_1:
    vmovdqa64 ymm21, ymmword ptr [rip + .LCPI8]
    vmovdqa64 ymm20, ymmword ptr [rip + .LCPI6]
    .balign 32
.Levex.truffle_scan_2:
    add rax, 32
    vmovdqa64 ymm17, ymmword ptr [rax]
    vpshufb ymm19, ymm16, ymm17
    vpxord ymm18, ymm17, ymm21
    vpshufb ymm18, ymm23, ymm18
    vpsrlw ymm17, ymm17, 4
    vpandd ymm17, ymm17, ymm20
    vpshufb ymm17, ymm22, ymm17
    vpternlogd ymm19, ymm18, ymm17, 168
    vptestmb k0, ymm19, ymm19
    kmovd ecx, k0
    xor ecx, edx
    je .Levex.truffle_scan_2
    jmp .Levex.truffle_scan_0
.size evex.truffle_scan, . - evex.truffle_scan
.size evex_jcc.truffle_scan_jcc, . - evex_jcc.truffle_scan_jcc
.size evex512.truffle_scan, . - evex512.truffle_scan

.subsection 202
.balign 64, 0xcc
.space 32, 0xcc
.type evex_jcc.truffle_scan_long_jcc, @function
evex_jcc.truffle_scan_long_jcc:
    push rbx
    push rbp
    vpxord xmm16, xmm16, xmm16
    vmovdqu64 ymmword ptr [rsp - 32], ymm16
    mov qword ptr [rsp - 32], 0
    mov qword ptr [rsp - 24], 0
    mov qword ptr [rsp - 16], 0
    mov qword ptr [rsp - 8], 0
    mov r8d, 1
    test ecx, ecx
    je .Levex_jcc.truffle_scan_long_jcc_0
    mov qword ptr [rsp - 32], 1
    .balign 16
.Levex_jcc.truffle_scan_long_jcc_0:
    cmp byte ptr [rdx], 0
    je .Levex_jcc.truffle_scan_long_jcc_1
    movzx eax, byte ptr [rdx]
    mov ebp, eax
    shr ebp, 7
    mov ebx, eax
    shr ebx, 3
    and ebx, 1
    lea ebp, [rbx + rbp*2]
    mov ebx, eax
    shr ebx, 4
    and ebx, 7
    shlx rbx, r8, rbx
    lea rax, [rax*8 + 0]
    shlx rax, rbx, rax
    or qword ptr [rsp + rbp*8 - 32], rax
    inc rdx
    jmp .Levex_jcc.truffle_scan_long_jcc_0
.Levex_jcc.truffle_scan_long_jcc_1:
    vmovdqu xmm0, xmmword ptr [rsp - 32]
    vmovdqu xmm1, xmmword ptr [rsp - 16]
    mov edx, ecx
    pop rbp
    pop rbx
    .balign 32
    jmp evex.truffle_scan
.size evex_jcc.truffle_scan_long_jcc, . - evex_jcc.truffle_scan_long_jcc

.subsection 203
.balign 64, 0xcc
.type evex_jcc.truffle_scan32_jcc, @function
evex_jcc.truffle_scan32_jcc:
    push rbx
    push rbp
    vmovdqa64 xmm17, xmm0
    vpxord xmm16, xmm16, xmm16
    vinserti32x4 ymm17, ymm17, xmm1, 1
    vpandd ymm19, ymm17, ymmword ptr [rip + .LCPI3]
    vpsrlw ymm18, ymm17, 3
    vpandd ymm18, ymm18, ymmword ptr [rip + .LCPI4]
    vpord ymm19, ymm19, ymm18
    vbroadcasti32x4 ymm18, xmmword ptr [rip + .LCPI5]
    vpsrlw ymm17, ymm17, 4
    vpandd ymm17, ymm17, ymmword ptr [rip + .LCPI6]
    vpshufb ymm17, ymm18, ymm17
    vmovdqu64 ymmword ptr [rsp - 96], ymm19
    vmovdqu64 ymmword ptr [rsp - 64], ymm17
    vmovdqu64 ymmword ptr [rsp - 32], ymm16
    xor eax, eax
    test ecx, ecx
    je .Levex_jcc.truffle_scan32_jcc_0
    mov byte ptr [rsp - 32], 1
    xor eax, eax
    .balign 32
.Levex_jcc.truffle_scan32_jcc_0:
    cmp rax, rdx
    jae .Levex_jcc.truffle_scan32_jcc_1
    movzx ebp, byte ptr [rsp + rax - 96]
    movzx ebx, byte ptr [rsp + rbp - 32]
    movzx r8d, byte ptr [rsp + rax - 64]
    or ebx, r8d
    mov byte ptr [rsp + rbp - 32], bl
    inc rax
    .balign 32
    jmp .Levex_jcc.truffle_scan32_jcc_0
.Levex_jcc.truffle_scan32_jcc_1:
    vmovdqu xmm0, xmmword ptr [rsp - 32]
    vmovdqu xmm1, xmmword ptr [rsp - 16]
    mov edx, ecx
    pop rbp
    pop rbx
    jmp evex.truffle_scan
.size evex_jcc.truffle_scan32_jcc, . - evex_jcc.truffle_scan32_jcc
