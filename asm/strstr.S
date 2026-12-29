.subsection 229
.balign 64, 0xcc
.type memmem_scan_sse2, @function
memmem_scan_sse2:
    push rbx
    push rbp
    push r12
    test rcx, rcx
    je .Lmemmem_scan_sse2_1
    cmp rsi, rcx
    jae .Lmemmem_scan_sse2_2
.Lmemmem_scan_sse2_0:
    xor eax, eax
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_sse2_1:
    mov rax, rdi
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_sse2_2:
    cmp rcx, 0x1
    jne .Lmemmem_scan_sse2_3
    movzx eax, byte ptr [rdx]
    mov rdx, rsi
    mov esi, eax
    pop r12
    pop rbp
    pop rbx
    jmp qword ptr [rip + .Lslot_memchr]
.Lmemmem_scan_sse2_3:
    mov r8, rsi
    sub r8, rcx
    lea rax, [rdi+r8]
    cmp r8, 0xf
    jae .Lmemmem_scan_sse2_6
    movzx r12d, byte ptr [rdx]
    movzx ebp, byte ptr [rdx+rcx-0x1]
    cmp rcx, 0x2
    jne .Lmemmem_scan_sse2_7
    cmp rdi, rax
    ja .Lmemmem_scan_sse2_0
    .balign 64
.Lmemmem_scan_sse2_4:
    cmp r12b, byte ptr [rdi]
    jne .Lmemmem_scan_sse2_5
    cmp bpl, byte ptr [rdi+0x1]
    je .Lmemmem_scan_sse2_1
.Lmemmem_scan_sse2_5:
    inc rdi
    cmp rdi, rax
    jbe .Lmemmem_scan_sse2_4
    jmp .Lmemmem_scan_sse2_0
.Lmemmem_scan_sse2_6:
    cmp rcx, 0x2
    je .Lmemmem_scan_sse2_10
    pop r12
    pop rbp
    pop rbx
    jmp memmem_long_sse2
.Lmemmem_scan_sse2_7:
    cmp rcx, 0x8
    setbe bl
    cmp rcx, 0x10
    setbe r11b
    lea r10, [rcx-0x8]
    cmp rcx, 0x4
    setae r9b
    cmp rdi, rax
    ja .Lmemmem_scan_sse2_0
    .balign 64
.Lmemmem_scan_sse2_8:
    cmp r12b, byte ptr [rdi]
    jne .Lmemmem_scan_sse2_9
    cmp bpl, byte ptr [rdi+rcx-0x1]
    jne .Lmemmem_scan_sse2_9
    test bl, bl
    je .Lmemmem_scan_sse2_15
    test r9b, r9b
    je .Lmemmem_scan_sse2_16
    mov esi, dword ptr [rdx]
    cmp esi, dword ptr [rdi]
    jne .Lmemmem_scan_sse2_9
    mov esi, dword ptr [rdx+rcx-0x4]
    cmp esi, dword ptr [rdi+rcx-0x4]
    je .Lmemmem_scan_sse2_1
    .balign 64
.Lmemmem_scan_sse2_9:
    inc rdi
    cmp rdi, rax
    jbe .Lmemmem_scan_sse2_8
    jmp .Lmemmem_scan_sse2_0
.Lmemmem_scan_sse2_10:
    lea rcx, [rax-0xf]
    movzx esi, byte ptr [rdx]
    movd xmm3, esi
    punpcklbw xmm3, xmm3
    pshuflw xmm3, xmm3, 0x0
    pshufd xmm3, xmm3, 0x0
    movzx edx, byte ptr [rdx+0x1]
    movd xmm2, edx
    punpcklbw xmm2, xmm2
    pshuflw xmm2, xmm2, 0x0
    pshufd xmm2, xmm2, 0x0
    lea r10, [rax-0x1f]
    cmp r8, 0x1f
    jb .Lmemmem_scan_sse2_12
    cmp rdi, r10
    ja .Lmemmem_scan_sse2_12
    .balign 64
.Lmemmem_scan_sse2_11:
    movdqu xmm1, xmmword ptr [rdi]
    pcmpeqb xmm1, xmm3
    movdqu xmm0, xmmword ptr [rdi+0x1]
    pcmpeqb xmm0, xmm2
    pand xmm1, xmm0
    pmovmskb r9d, xmm1
    lea r8, [rdi+0x10]
    movdqu xmm1, xmmword ptr [r8]
    pcmpeqb xmm1, xmm3
    movdqu xmm0, xmmword ptr [rdi+0x11]
    pcmpeqb xmm0, xmm2
    pand xmm1, xmm0
    pmovmskb esi, xmm1
    mov edx, r9d
    or edx, esi
    jne .Lmemmem_scan_sse2_17
    add rdi, 0x20
    cmp rdi, r10
    jbe .Lmemmem_scan_sse2_11
.Lmemmem_scan_sse2_12:
    cmp rdi, rcx
    ja .Lmemmem_scan_sse2_18
    movdqu xmm1, xmmword ptr [rdi]
    pcmpeqb xmm1, xmm3
    movdqu xmm0, xmmword ptr [rdi+0x1]
    pcmpeqb xmm0, xmm2
    pand xmm1, xmm0
    pmovmskb r9d, xmm1
    test r9d, r9d
    je .Lmemmem_scan_sse2_20
.Lmemmem_scan_sse2_13:
    mov rcx, rdi
.Lmemmem_scan_sse2_14:
    tzcnt eax, r9d
    lea rax, [rcx+rax]
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_sse2_15:
    mov rsi, qword ptr [rdx]
    cmp rsi, qword ptr [rdi]
    jne .Lmemmem_scan_sse2_9
    jmp .Lmemmem_scan_sse2_21
.Lmemmem_scan_sse2_16:
    movzx r8d, word ptr [rdi]
    movzx esi, word ptr [rdx]
    cmp r8w, si
    jne .Lmemmem_scan_sse2_9
    movzx esi, byte ptr [rdx+0x2]
    cmp sil, byte ptr [rdi+0x2]
    jne .Lmemmem_scan_sse2_9
    jmp .Lmemmem_scan_sse2_1
.Lmemmem_scan_sse2_17:
    test r9d, r9d
    jne .Lmemmem_scan_sse2_13
    jmp .Lmemmem_scan_sse2_22
.Lmemmem_scan_sse2_18:
    cmp rdi, rax
    ja .Lmemmem_scan_sse2_0
.Lmemmem_scan_sse2_19:
    movdqu xmm0, xmmword ptr [rcx]
    pcmpeqb xmm0, xmm3
    movdqu xmm1, xmmword ptr [rax-0xe]
    pcmpeqb xmm1, xmm2
    pand xmm0, xmm1
    pmovmskb r9d, xmm0
    test r9d, r9d
    jne .Lmemmem_scan_sse2_14
    jmp .Lmemmem_scan_sse2_0
.Lmemmem_scan_sse2_20:
    lea rdx, [rdi+0x10]
    cmp rdx, rax
    jbe .Lmemmem_scan_sse2_19
    jmp .Lmemmem_scan_sse2_0
.Lmemmem_scan_sse2_21:
    mov rsi, qword ptr [rdx+rcx-0x8]
    cmp rsi, qword ptr [rdi+rcx-0x8]
    jne .Lmemmem_scan_sse2_9
    jmp .Lmemmem_scan_sse2_23
.Lmemmem_scan_sse2_22:
    tzcnt eax, esi
    lea rax, [r8+rax]
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_sse2_23:
    mov esi, 0x8
    test r11b, r11b
    jne .Lmemmem_scan_sse2_1
    .balign 64
.Lmemmem_scan_sse2_24:
    mov r8, qword ptr [rdx+rsi]
    cmp r8, qword ptr [rdi+rsi]
    jne .Lmemmem_scan_sse2_9
    add rsi, 0x8
    cmp rsi, r10
    jb .Lmemmem_scan_sse2_24
    jmp .Lmemmem_scan_sse2_1
.size memmem_scan_sse2, . - memmem_scan_sse2

.balign 64, 0xcc
.type memmem_long_sse2, @function
memmem_long_sse2:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    mov r9, rcx
    mov rax, rsi
    sub rax, r9
    lea rcx, [rdi+rax]
    mov qword ptr [rsp-0x8], rcx
    mov rcx, qword ptr [rsp-0x8]
    add rcx, 0xfffffffffffffff1
    mov qword ptr [rsp-0x30], rcx
    cmp rsi, 0x100
    jb .Lmemmem_long_sse2_5
    mov ecx, 0xff
    cmp r9, 0xff
    cmovb rcx, r9
    lea r15, [rcx-0x1]
    movzx r8d, byte ptr [rdx+r15]
    lea rcx, [rip + .Lbyte_rank]
    movzx esi, byte ptr [r8+rcx]
    movzx r14d, byte ptr [rdx]
    lea rcx, [rip + .Lbyte_rank]
    movzx r13d, byte ptr [r14+rcx]
    mov r12d, esi
    cmp esi, r13d
    cmovl r12d, r13d
    mov rbp, r15
    xor ecx, ecx
    cmp esi, r13d
    cmovl rbp, rcx
    cmovl r13d, esi
    cmovl r14d, r8d
    mov ebx, 0x0
    cmovl rbx, r15
    mov ecx, 0x1
    cmp r15, 0x1
    jbe .Lmemmem_long_sse2_6
    .balign 64
.Lmemmem_long_sse2_0:
    movzx r11d, byte ptr [rdx+rcx]
    lea rsi, [rip + .Lbyte_rank]
    movzx r10d, byte ptr [r11+rsi]
    movzx r8d, r13b
    cmp r11b, r14b
    setne sil
    cmp r10d, r8d
    jge .Lmemmem_long_sse2_7
    test sil, sil
    cmovne r12d, r13d
    test sil, sil
    cmovne rbp, rbx
    mov r13d, r10d
    mov r14d, r11d
    mov rbx, rcx
    .balign 64
.Lmemmem_long_sse2_1:
    inc rcx
    cmp rcx, r15
    jb .Lmemmem_long_sse2_0
    mov qword ptr [rsp-0x20], rbp
    mov qword ptr [rsp-0x38], rbx
.Lmemmem_long_sse2_2:
    mov rcx, qword ptr [rsp-0x38]
    movzx ecx, byte ptr [rdx+rcx]
    movd xmm3, ecx
    punpcklbw xmm3, xmm3
    pshuflw xmm3, xmm3, 0x0
    pshufd xmm3, xmm3, 0x0
    mov rcx, qword ptr [rsp-0x20]
    movzx ecx, byte ptr [rdx+rcx]
    movd xmm2, ecx
    punpcklbw xmm2, xmm2
    pshuflw xmm2, xmm2, 0x0
    pshufd xmm2, xmm2, 0x0
    mov rcx, qword ptr [rsp-0x38]
    lea rsi, [rdi+rcx]
    cmp rax, 0x1f
    jb .Lmemmem_long_sse2_8
    mov rax, qword ptr [rsp-0x8]
    lea rcx, [rax-0x1f]
    mov rax, qword ptr [rsp-0x38]
    lea rax, [rcx+rax]
    mov qword ptr [rsp-0x18], rax
    mov rax, qword ptr [rsp-0x38]
    mov qword ptr [rsp-0x28], rax
    mov rax, qword ptr [rsp-0x28]
    neg rax
    mov qword ptr [rsp-0x28], rax
    cmp r9, 0x8
    setbe r11b
    cmp r9, 0x10
    setbe r10b
    lea r8, [r9-0x8]
    cmp r9, 0x4
    setae cl
    lea rax, [r9+0x8]
    mov qword ptr [rsp-0x40], rax
    mov rax, qword ptr [rsp-0x38]
    lea rax, [rdi+rax]
    mov qword ptr [rsp-0x10], rax
    mov rax, qword ptr [rsp-0x18]
    cmp rsi, rax
    ja .Lmemmem_long_sse2_12
    mov rax, qword ptr [rsp-0x20]
    lea r14, [rdi+rax]
    xor r15d, r15d
    .balign 64
.Lmemmem_long_sse2_3:
    movdqu xmm1, xmmword ptr [rsi]
    pcmpeqb xmm1, xmm3
    movdqu xmm0, xmmword ptr [r14]
    pcmpeqb xmm0, xmm2
    pand xmm1, xmm0
    pmovmskb ebp, xmm1
    movdqu xmm1, xmmword ptr [rsi+0x10]
    pcmpeqb xmm1, xmm3
    movdqu xmm0, xmmword ptr [r14+0x10]
    pcmpeqb xmm0, xmm2
    pand xmm1, xmm0
    pmovmskb r13d, xmm1
    mov eax, ebp
    or eax, r13d
    jne .Lmemmem_long_sse2_13
.Lmemmem_long_sse2_4:
    add rsi, 0x20
    mov rax, qword ptr [rsp-0x18]
    lea rdi, [r14+0x20]
    cmp rsi, rax
    ja .Lmemmem_long_sse2_9
    add r14, 0x20
    jmp .Lmemmem_long_sse2_3
.Lmemmem_long_sse2_5:
    lea rcx, [r9-0x1]
    mov qword ptr [rsp-0x20], rcx
    xor ecx, ecx
    mov qword ptr [rsp-0x38], rcx
    jmp .Lmemmem_long_sse2_2
.Lmemmem_long_sse2_6:
    mov qword ptr [rsp-0x20], rbp
    mov qword ptr [rsp-0x38], rbx
    jmp .Lmemmem_long_sse2_2
.Lmemmem_long_sse2_7:
    movzx r8d, r12b
    cmp r10d, r8d
    setl r8b
    and r8b, sil
    test r8b, r8b
    cmovne r12d, r10d
    test r8b, r8b
    cmovne rbp, rcx
    jmp .Lmemmem_long_sse2_1
.Lmemmem_long_sse2_8:
    mov rax, qword ptr [rsp-0x20]
    lea rdi, [rdi+rax]
.Lmemmem_long_sse2_9:
    mov rax, qword ptr [rsp-0x38]
    neg rax
    lea rcx, [rsi+rax]
    mov rax, qword ptr [rsp-0x30]
    cmp rcx, rax
    ja .Lmemmem_long_sse2_20
    movdqu xmm1, xmmword ptr [rsi]
    pcmpeqb xmm1, xmm3
    movdqu xmm0, xmmword ptr [rdi]
    pcmpeqb xmm0, xmm2
    pand xmm1, xmm0
    pmovmskb ebp, xmm1
    cmp r9, 0x8
    setbe bl
    cmp r9, 0x10
    setbe r11b
    lea r10, [r9-0x8]
    cmp r9, 0x4
    setae r8b
    test ebp, ebp
    je .Lmemmem_long_sse2_23
    .balign 64
.Lmemmem_long_sse2_10:
    tzcnt eax, ebp
    lea rax, [rcx+rax]
    test bl, bl
    je .Lmemmem_long_sse2_24
    test r8b, r8b
    je .Lmemmem_long_sse2_26
    mov esi, dword ptr [rdx]
    cmp esi, dword ptr [rax]
    jne .Lmemmem_long_sse2_25
    mov esi, dword ptr [rdx+r9-0x4]
    cmp esi, dword ptr [rax+r9-0x4]
    jne .Lmemmem_long_sse2_25
.Lmemmem_long_sse2_11:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_long_sse2_12:
    mov rax, qword ptr [rsp-0x20]
    lea rdi, [rdi+rax]
    jmp .Lmemmem_long_sse2_9
.Lmemmem_long_sse2_13:
    mov rax, qword ptr [rsp-0x28]
    lea r12, [rsi+rax]
    test ebp, ebp
    je .Lmemmem_long_sse2_16
    .balign 64
.Lmemmem_long_sse2_14:
    tzcnt eax, ebp
    lea rax, [r12+rax]
    test r11b, r11b
    je .Lmemmem_long_sse2_27
    test cl, cl
    je .Lmemmem_long_sse2_28
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_long_sse2_15
    mov edi, dword ptr [rdx+r9-0x4]
    cmp edi, dword ptr [rax+r9-0x4]
    je .Lmemmem_long_sse2_29
    .balign 16
.Lmemmem_long_sse2_15:
    lea eax, [rbp-0x1]
    and eax, ebp
    mov rdi, qword ptr [rsp-0x40]
    lea r15, [r15+rdi]
    mov ebp, eax
    jne .Lmemmem_long_sse2_14
    .balign 16
.Lmemmem_long_sse2_16:
    lea rbp, [r12+0x10]
    test r13d, r13d
    je .Lmemmem_long_sse2_19
    .balign 64
.Lmemmem_long_sse2_17:
    tzcnt eax, r13d
    lea rax, [rbp+rax+0x0]
    test r11b, r11b
    je .Lmemmem_long_sse2_30
    test cl, cl
    je .Lmemmem_long_sse2_31
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_long_sse2_18
    mov edi, dword ptr [rdx+r9-0x4]
    cmp edi, dword ptr [rax+r9-0x4]
    je .Lmemmem_long_sse2_32
    .balign 64
.Lmemmem_long_sse2_18:
    lea eax, [r13-0x1]
    and eax, r13d
    mov rdi, qword ptr [rsp-0x40]
    lea r15, [r15+rdi]
    mov r13d, eax
    jne .Lmemmem_long_sse2_17
    .balign 32
.Lmemmem_long_sse2_19:
    lea rdi, [rsi+0x20]
    mov rax, qword ptr [rsp-0x10]
    sub rdi, rax
    lea rax, [rdi+0x100]
    cmp r15, rax
    jbe .Lmemmem_long_sse2_4
    lea rdi, [r12+0x20]
    mov rax, qword ptr [rsp-0x8]
    lea rsi, [rax+r9]
    xor r8d, r8d
    mov rcx, r9
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    jmp two_way
.Lmemmem_long_sse2_20:
    mov rax, qword ptr [rsp-0x8]
    cmp rcx, rax
    ja .Lmemmem_long_sse2_22
.Lmemmem_long_sse2_21:
    mov rsi, qword ptr [rsp-0x30]
    mov rax, qword ptr [rsp-0x38]
    movdqu xmm0, xmmword ptr [rsi+rax]
    pcmpeqb xmm0, xmm3
    mov rsi, qword ptr [rsp-0x30]
    mov rax, qword ptr [rsp-0x20]
    movdqu xmm1, xmmword ptr [rsi+rax]
    pcmpeqb xmm1, xmm2
    pand xmm0, xmm1
    pmovmskb esi, xmm0
    mov rax, qword ptr [rsp-0x30]
    sub rcx, rax
    mov eax, 0xffff
    shl eax, cl
    and esi, eax
    cmp r9, 0x8
    setbe bl
    cmp r9, 0x10
    setbe r11b
    lea r10, [r9-0x8]
    cmp r9, 0x4
    setae r8b
    test esi, esi
    jne .Lmemmem_long_sse2_33
.Lmemmem_long_sse2_22:
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_long_sse2_23:
    add rcx, 0x10
    mov rax, qword ptr [rsp-0x8]
    cmp rcx, rax
    jbe .Lmemmem_long_sse2_21
    jmp .Lmemmem_long_sse2_22
.Lmemmem_long_sse2_24:
    mov rsi, qword ptr [rdx]
    cmp rsi, qword ptr [rax]
    je .Lmemmem_long_sse2_35
    .balign 64
.Lmemmem_long_sse2_25:
    lea eax, [rbp-0x1]
    and eax, ebp
    mov ebp, eax
    jne .Lmemmem_long_sse2_10
    jmp .Lmemmem_long_sse2_23
.Lmemmem_long_sse2_26:
    movzx edi, word ptr [rax]
    movzx esi, word ptr [rdx]
    cmp di, si
    jne .Lmemmem_long_sse2_25
    movzx esi, byte ptr [rdx+0x2]
    cmp sil, byte ptr [rax+0x2]
    jne .Lmemmem_long_sse2_25
    jmp .Lmemmem_long_sse2_11
.Lmemmem_long_sse2_27:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    jne .Lmemmem_long_sse2_15
    jmp .Lmemmem_long_sse2_36
.Lmemmem_long_sse2_28:
    movzx ebx, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp bx, di
    jne .Lmemmem_long_sse2_15
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_long_sse2_15
    .balign 32
.Lmemmem_long_sse2_29:
    test rax, rax
    je .Lmemmem_long_sse2_16
    jmp .Lmemmem_long_sse2_11
.Lmemmem_long_sse2_30:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    jne .Lmemmem_long_sse2_18
    jmp .Lmemmem_long_sse2_37
.Lmemmem_long_sse2_31:
    movzx ebx, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp bx, di
    jne .Lmemmem_long_sse2_18
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_long_sse2_18
    .balign 32
.Lmemmem_long_sse2_32:
    test rax, rax
    je .Lmemmem_long_sse2_19
    jmp .Lmemmem_long_sse2_11
    .balign 64
.Lmemmem_long_sse2_33:
    tzcnt ecx, esi
    mov rax, qword ptr [rsp-0x30]
    lea rax, [rax+rcx]
    test bl, bl
    je .Lmemmem_long_sse2_38
    test r8b, r8b
    je .Lmemmem_long_sse2_39
    mov ecx, dword ptr [rdx]
    cmp ecx, dword ptr [rax]
    jne .Lmemmem_long_sse2_34
    mov ecx, dword ptr [rdx+r9-0x4]
    cmp ecx, dword ptr [rax+r9-0x4]
    je .Lmemmem_long_sse2_11
    .balign 16
.Lmemmem_long_sse2_34:
    lea eax, [rsi-0x1]
    and eax, esi
    mov esi, eax
    jne .Lmemmem_long_sse2_33
    jmp .Lmemmem_long_sse2_22
.Lmemmem_long_sse2_35:
    mov rsi, qword ptr [rdx+r9-0x8]
    cmp rsi, qword ptr [rax+r9-0x8]
    jne .Lmemmem_long_sse2_25
    jmp .Lmemmem_long_sse2_40
.Lmemmem_long_sse2_36:
    mov rdi, qword ptr [rdx+r9-0x8]
    cmp rdi, qword ptr [rax+r9-0x8]
    jne .Lmemmem_long_sse2_15
    jmp .Lmemmem_long_sse2_42
.Lmemmem_long_sse2_37:
    mov rdi, qword ptr [rdx+r9-0x8]
    cmp rdi, qword ptr [rax+r9-0x8]
    jne .Lmemmem_long_sse2_18
    jmp .Lmemmem_long_sse2_44
.Lmemmem_long_sse2_38:
    mov rcx, qword ptr [rdx]
    cmp rcx, qword ptr [rax]
    jne .Lmemmem_long_sse2_34
    jmp .Lmemmem_long_sse2_46
.Lmemmem_long_sse2_39:
    movzx edi, word ptr [rax]
    movzx ecx, word ptr [rdx]
    cmp di, cx
    jne .Lmemmem_long_sse2_34
    movzx ecx, byte ptr [rdx+0x2]
    cmp cl, byte ptr [rax+0x2]
    jne .Lmemmem_long_sse2_34
    jmp .Lmemmem_long_sse2_11
.Lmemmem_long_sse2_40:
    mov esi, 0x8
    test r11b, r11b
    jne .Lmemmem_long_sse2_11
    .balign 64
.Lmemmem_long_sse2_41:
    mov rdi, qword ptr [rdx+rsi]
    cmp rdi, qword ptr [rax+rsi]
    jne .Lmemmem_long_sse2_25
    add rsi, 0x8
    cmp rsi, r10
    jb .Lmemmem_long_sse2_41
    jmp .Lmemmem_long_sse2_11
.Lmemmem_long_sse2_42:
    mov edi, 0x8
    test r10b, r10b
    jne .Lmemmem_long_sse2_29
    .balign 64
.Lmemmem_long_sse2_43:
    mov rbx, qword ptr [rdx+rdi]
    cmp rbx, qword ptr [rax+rdi]
    jne .Lmemmem_long_sse2_15
    add rdi, 0x8
    cmp rdi, r8
    jb .Lmemmem_long_sse2_43
    jmp .Lmemmem_long_sse2_29
.Lmemmem_long_sse2_44:
    mov edi, 0x8
    test r10b, r10b
    jne .Lmemmem_long_sse2_32
    .balign 64
.Lmemmem_long_sse2_45:
    mov rbx, qword ptr [rdx+rdi]
    cmp rbx, qword ptr [rax+rdi]
    jne .Lmemmem_long_sse2_18
    add rdi, 0x8
    cmp rdi, r8
    jb .Lmemmem_long_sse2_45
    jmp .Lmemmem_long_sse2_32
.Lmemmem_long_sse2_46:
    mov rcx, qword ptr [rdx+r9-0x8]
    cmp rcx, qword ptr [rax+r9-0x8]
    jne .Lmemmem_long_sse2_34
    mov ecx, 0x8
    test r11b, r11b
    jne .Lmemmem_long_sse2_11
    .balign 64
.Lmemmem_long_sse2_47:
    mov rdi, qword ptr [rdx+rcx]
    cmp rdi, qword ptr [rax+rcx]
    jne .Lmemmem_long_sse2_34
    add rcx, 0x8
    cmp rcx, r10
    jb .Lmemmem_long_sse2_47
    jmp .Lmemmem_long_sse2_11
.size memmem_long_sse2, . - memmem_long_sse2

.balign 64, 0xcc
.type strstr_scan_sse2, @function
strstr_scan_sse2:
    push rbx
    movzx r10d, byte ptr [rsi]
    test r10b, r10b
    je .Lstrstr_scan_sse2_7
    movzx r9d, byte ptr [rsi+0x1]
    test r9b, r9b
    je .Lstrstr_scan_sse2_8
    movd xmm5, r10d
    punpcklbw xmm5, xmm5
    pshuflw xmm5, xmm5, 0x0
    pshufd xmm5, xmm5, 0x0
    movd xmm4, r9d
    punpcklbw xmm4, xmm4
    pshuflw xmm4, xmm4, 0x0
    pshufd xmm4, xmm4, 0x0
    cmp byte ptr [rsi+0x2], 0x0
    jne .Lstrstr_scan_sse2_11
    pxor xmm3, xmm3
.Lstrstr_scan_sse2_0:
    mov rax, rdi
    and rax, 0xfffffffffffff000
    lea r11, [rax+0x1000]
    lea r8, [rax+0xfdf]
    lea rsi, [rax+0xfef]
    cmp rdi, r8
    ja .Lstrstr_scan_sse2_2
    .balign 64
.Lstrstr_scan_sse2_1:
    movdqu xmm2, xmmword ptr [rdi]
    movdqa xmm1, xmm2
    pcmpeqb xmm1, xmm5
    movdqu xmm0, xmmword ptr [rdi+0x1]
    pcmpeqb xmm0, xmm4
    pand xmm1, xmm0
    pcmpeqb xmm2, xmm3
    por xmm1, xmm2
    pmovmskb edx, xmm1
    movdqu xmm2, xmmword ptr [rdi+0x10]
    movdqa xmm1, xmm2
    pcmpeqb xmm1, xmm5
    movdqu xmm0, xmmword ptr [rdi+0x11]
    pcmpeqb xmm0, xmm4
    pand xmm1, xmm0
    pcmpeqb xmm2, xmm3
    por xmm1, xmm2
    pmovmskb ecx, xmm1
    mov eax, edx
    or eax, ecx
    jne .Lstrstr_scan_sse2_20
    add rdi, 0x20
    cmp rdi, r8
    jbe .Lstrstr_scan_sse2_1
.Lstrstr_scan_sse2_2:
    cmp rdi, rsi
    ja .Lstrstr_scan_sse2_4
    .balign 64
.Lstrstr_scan_sse2_3:
    movdqu xmm2, xmmword ptr [rdi]
    movdqa xmm1, xmm2
    pcmpeqb xmm1, xmm5
    movdqu xmm0, xmmword ptr [rdi+0x1]
    pcmpeqb xmm0, xmm4
    pand xmm1, xmm0
    pcmpeqb xmm2, xmm3
    por xmm1, xmm2
    pmovmskb eax, xmm1
    test eax, eax
    jne .Lstrstr_scan_sse2_9
    add rdi, 0x10
    cmp rdi, rsi
    jbe .Lstrstr_scan_sse2_3
.Lstrstr_scan_sse2_4:
    cmp rdi, r11
    jae .Lstrstr_scan_sse2_0
    .balign 64
.Lstrstr_scan_sse2_5:
    cmp byte ptr [rdi], 0x0
    jne .Lstrstr_scan_sse2_21
.Lstrstr_scan_sse2_6:
    xor eax, eax
    pop rbx
    ret
.Lstrstr_scan_sse2_7:
    mov rax, rdi
    pop rbx
    ret
.Lstrstr_scan_sse2_8:
    mov eax, edi
    and eax, 0xfff
    cmp eax, 0xff0
    ja .Lstrstr_scan_sse2_23
    pxor xmm2, xmm2
    movdqu xmm1, xmmword ptr [rdi]
    movd xmm0, r10d
    punpcklbw xmm0, xmm0
    pshuflw xmm0, xmm0, 0x0
    pshufd xmm0, xmm0, 0x0
    pcmpeqb xmm0, xmm1
    pcmpeqb xmm1, xmm2
    por xmm0, xmm1
    pmovmskb eax, xmm0
    test eax, eax
    je .Lstrstr_scan_sse2_24
.Lstrstr_scan_sse2_9:
    tzcnt eax, eax
    lea rcx, [rdi+rax]
.Lstrstr_scan_sse2_10:
    xor eax, eax
    cmp byte ptr [rcx], 0x0
    cmovne rax, rcx
    pop rbx
    ret
.Lstrstr_scan_sse2_11:
    pxor xmm3, xmm3
    xor ebx, ebx
    mov r11, rdi
    .balign 64
.Lstrstr_scan_sse2_12:
    mov eax, r11d
    and eax, 0xfff
    cmp eax, 0xfef
    ja .Lstrstr_scan_sse2_25
    movdqu xmm2, xmmword ptr [r11]
    movdqa xmm1, xmm2
    pcmpeqb xmm1, xmm5
    movdqu xmm0, xmmword ptr [r11+0x1]
    pcmpeqb xmm0, xmm4
    pand xmm1, xmm0
    pcmpeqb xmm2, xmm3
    por xmm1, xmm2
    pmovmskb r8d, xmm1
    test r8d, r8d
    je .Lstrstr_scan_sse2_18
.Lstrstr_scan_sse2_13:
    tzcnt eax, r8d
    lea rax, [r11+rax]
    cmp byte ptr [rax], 0x0
    je .Lstrstr_scan_sse2_6
    movzx ecx, byte ptr [rsi+0x2]
    test cl, cl
    je .Lstrstr_scan_sse2_31
    cmp cl, byte ptr [rax+0x2]
    jne .Lstrstr_scan_sse2_17
    mov ecx, 0x3
    jmp .Lstrstr_scan_sse2_15
    .balign 16
.Lstrstr_scan_sse2_14:
    movzx edx, byte ptr [rsi+rcx]
    cmp dl, byte ptr [rax+rcx]
    jne .Lstrstr_scan_sse2_16
    inc rcx
.Lstrstr_scan_sse2_15:
    cmp byte ptr [rsi+rcx], 0x0
    jne .Lstrstr_scan_sse2_14
.Lstrstr_scan_sse2_16:
    cmp byte ptr [rsi+rcx], 0x0
    je .Lstrstr_scan_sse2_31
    lea rbx, [rbx+rcx]
    cmp byte ptr [rax+rcx], 0x0
    je .Lstrstr_scan_sse2_6
.Lstrstr_scan_sse2_17:
    lea eax, [r8-0x1]
    and eax, r8d
    lea rbx, [rbx+0x8]
    mov r8d, eax
    jne .Lstrstr_scan_sse2_13
.Lstrstr_scan_sse2_18:
    add r11, 0x10
    mov rcx, r11
    sub rcx, rdi
    lea rax, [rcx+0x40]
    cmp rcx, 0x100
    jae .Lstrstr_scan_sse2_19
    cmp rbx, rax
    jbe .Lstrstr_scan_sse2_12
.Lstrstr_scan_sse2_19:
    mov rdi, r11
    pop rbx
    jmp strstr_long_sse2
.Lstrstr_scan_sse2_20:
    test edx, edx
    je .Lstrstr_scan_sse2_32
    tzcnt eax, edx
    lea rcx, [rdi+rax]
    jmp .Lstrstr_scan_sse2_10
.Lstrstr_scan_sse2_21:
    cmp r10b, byte ptr [rdi]
    jne .Lstrstr_scan_sse2_22
    cmp r9b, byte ptr [rdi+0x1]
    je .Lstrstr_scan_sse2_7
.Lstrstr_scan_sse2_22:
    inc rdi
    cmp rdi, r11
    jb .Lstrstr_scan_sse2_5
    jmp .Lstrstr_scan_sse2_0
.Lstrstr_scan_sse2_23:
    mov esi, r10d
    pop rbx
    jmp strstr_chr
.Lstrstr_scan_sse2_24:
    add rdi, 0x10
    jmp .Lstrstr_scan_sse2_23
.Lstrstr_scan_sse2_25:
    mov eax, r11d
    and eax, 0xfff
    cmp eax, 0xfef
    jbe .Lstrstr_scan_sse2_12
    cmp byte ptr [r11], 0x0
    je .Lstrstr_scan_sse2_6
    cmp r10b, byte ptr [r11]
    jne .Lstrstr_scan_sse2_29
    cmp r9b, byte ptr [r11+0x1]
    jne .Lstrstr_scan_sse2_29
    movzx eax, byte ptr [rsi+0x2]
    mov ecx, 0x1
    test al, al
    je .Lstrstr_scan_sse2_33
    cmp al, byte ptr [r11+0x2]
    jne .Lstrstr_scan_sse2_34
    mov eax, 0x3
    jmp .Lstrstr_scan_sse2_27
    .balign 16
.Lstrstr_scan_sse2_26:
    movzx ecx, byte ptr [rsi+rax]
    cmp cl, byte ptr [r11+rax]
    jne .Lstrstr_scan_sse2_28
    inc rax
.Lstrstr_scan_sse2_27:
    cmp byte ptr [rsi+rax], 0x0
    jne .Lstrstr_scan_sse2_26
.Lstrstr_scan_sse2_28:
    mov ecx, 0x1
    cmp byte ptr [rsi+rax], 0x0
    je .Lstrstr_scan_sse2_33
    mov ecx, 0xffffffff
    cmp byte ptr [r11+rax], 0x0
    je .Lstrstr_scan_sse2_33
    lea rax, [rbx+rax]
    lea rbx, [rax+0x8]
    .balign 16
.Lstrstr_scan_sse2_29:
    inc r11
    mov rcx, r11
    sub rcx, rdi
    lea rax, [rcx+0x40]
    cmp rcx, 0x100
    jae .Lstrstr_scan_sse2_30
    cmp rbx, rax
    jbe .Lstrstr_scan_sse2_25
.Lstrstr_scan_sse2_30:
    mov rdi, r11
    pop rbx
    jmp strstr_long_sse2
.Lstrstr_scan_sse2_31:
    pop rbx
    ret
.Lstrstr_scan_sse2_32:
    tzcnt eax, ecx
    lea rcx, [rdi+rax+0x10]
    jmp .Lstrstr_scan_sse2_10
.Lstrstr_scan_sse2_33:
    xor eax, eax
    cmp ecx, 0x0
    cmovg rax, r11
    pop rbx
    ret
.Lstrstr_scan_sse2_34:
    add rbx, 0x8
    jmp .Lstrstr_scan_sse2_29
.size strstr_scan_sse2, . - strstr_scan_sse2

.balign 64, 0xcc
.type strstr_long_sse2, @function
strstr_long_sse2:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    sub rsp, 0x28
    mov r9, rdi
    mov r15, rsi
    mov rdi, r15
    call qword ptr [rip + .Lslot_strlen]
    mov r14, rax
    cmp r14, 0x800
    jb .Lstrstr_long_sse2_0
    mov rdx, r15
    mov rcx, r14
    mov r8d, 0x1
    mov rsi, r9
    mov rdi, r9
    call two_way
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_sse2_0:
    mov eax, 0xff
    cmp r14, 0xff
    cmovb rax, r14
    lea r12, [rax-0x1]
    movzx edx, byte ptr [r15+r12]
    lea rax, [rip + .Lbyte_rank]
    movzx ecx, byte ptr [rdx+rax]
    movzx ebp, byte ptr [r15]
    lea rax, [rip + .Lbyte_rank]
    movzx ebx, byte ptr [rbp+rax+0x0]
    mov r11d, ecx
    cmp ecx, ebx
    cmovl r11d, ebx
    mov r10, r12
    xor eax, eax
    cmp ecx, ebx
    cmovl r10, rax
    cmovl ebx, ecx
    cmovl ebp, edx
    mov r8d, 0x0
    cmovl r8, r12
    mov eax, 0x1
    cmp r12, 0x1
    jbe .Lstrstr_long_sse2_3
    .balign 64
.Lstrstr_long_sse2_1:
    movzx edi, byte ptr [r15+rax]
    lea rcx, [rip + .Lbyte_rank]
    movzx esi, byte ptr [rdi+rcx]
    movzx edx, bl
    cmp dil, bpl
    setne cl
    cmp esi, edx
    jge .Lstrstr_long_sse2_7
    test cl, cl
    cmovne r11d, ebx
    test cl, cl
    cmovne r10, r8
    mov ebx, esi
    mov ebp, edi
    mov r8, rax
    .balign 64
.Lstrstr_long_sse2_2:
    inc rax
    cmp rax, r12
    jb .Lstrstr_long_sse2_1
.Lstrstr_long_sse2_3:
    shl r10, 0x8
    mov qword ptr [rsp+0x10], r8
    mov rax, qword ptr [rsp+0x10]
    or rax, r10
    mov qword ptr [rsp+0x10], rax
    lea rax, [r14-0x1]
    mov qword ptr [rsp+0x18], rax
    mov r8d, 0x100
    mov rdi, r9
    jmp .Lstrstr_long_sse2_6
    .balign 64
.Lstrstr_long_sse2_4:
    cmp rax, 0x1
    je .Lstrstr_long_sse2_8
    test r13, r13
    je .Lstrstr_long_sse2_9
    add rax, 0xfffffffffffffffe
    mov qword ptr [rsp+0x8], rax
    mov eax, r13d
    and eax, 0xfff
    mov ebx, 0x1000
    sub rbx, rax
    mov rax, qword ptr [rsp+0x18]
    lea r12, [rbx+rax]
    mov rdi, r13
    mov rsi, r12
    call qword ptr [rip + .Lslot_strnlen]
    mov rbp, rax
    cmp rbp, r14
    jb .Lstrstr_long_sse2_5
    mov rdx, r15
    mov rcx, r14
    mov rsi, rbp
    call memmem_scan_sse2
    test rax, rax
    jne .Lstrstr_long_sse2_10
.Lstrstr_long_sse2_5:
    cmp rbp, r12
    jb .Lstrstr_long_sse2_11
    mov rax, qword ptr [rsp+0x8]
    lea r8, [rax+rbx]
    lea rdi, [r13+rbx+0x0]
.Lstrstr_long_sse2_6:
    mov rsi, r15
    mov rdx, r14
    mov rcx, qword ptr [rsp+0x10]
    lea r9, [rsp]
    call strstr_page_scan_sse2
    mov r13, qword ptr [rsp]
    test rax, rax
    jne .Lstrstr_long_sse2_4
    mov rax, r13
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_sse2_7:
    movzx edx, r11b
    cmp esi, edx
    setl dl
    and dl, cl
    test dl, dl
    cmovne r11d, esi
    test dl, dl
    cmovne r10, rax
    jmp .Lstrstr_long_sse2_2
.Lstrstr_long_sse2_8:
    test r13, r13
    je .Lstrstr_long_sse2_12
    mov rdi, r13
    mov rdx, r15
    mov rcx, r14
    mov r8d, 0x1
    mov rsi, r13
    call two_way
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_sse2_9:
    xor eax, eax
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_sse2_10:
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_sse2_11:
    xor eax, eax
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_sse2_12:
    xor eax, eax
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.size strstr_long_sse2, . - strstr_long_sse2

.balign 64, 0xcc
.type strstr_page_scan_sse2, @function
strstr_page_scan_sse2:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    mov qword ptr [rsp-0x28], rdi
    mov qword ptr [rsp-0x20], r8
    mov qword ptr [rsp-0x10], r9
    pxor xmm6, xmm6
    mov rbx, rcx
    shr rbx, 0x8
    and ecx, 0xff
    movzx eax, byte ptr [rsi+rcx]
    movd xmm5, eax
    punpcklbw xmm5, xmm5
    pshuflw xmm5, xmm5, 0x0
    pshufd xmm5, xmm5, 0x0
    movzx eax, byte ptr [rsi+rbx]
    movd xmm4, eax
    punpcklbw xmm4, xmm4
    pshuflw xmm4, xmm4, 0x0
    pshufd xmm4, xmm4, 0x0
    mov rax, qword ptr [rsp-0x28]
    and rax, 0xfffffffffffff000
    lea rdi, [rax+0x1000]
    lea rax, [rdx+0x20]
    neg rax
    lea rax, [rdi+rax]
    mov qword ptr [rsp-0x18], rax
    lea rax, [rdx+0x10]
    neg rax
    lea rax, [rdi+rax]
    mov qword ptr [rsp-0x8], rax
    cmp rdx, 0x8
    setbe r10b
    cmp rdx, 0x10
    setbe r9b
    lea r8, [rdx-0x8]
    cmp rdx, 0x4
    setae dil
    lea rax, [rdx+0x8]
    mov qword ptr [rsp-0x30], rax
    mov r11, qword ptr [rsp-0x28]
    mov rax, qword ptr [rsp-0x18]
    cmp r11, rax
    ja .Lstrstr_page_scan_sse2_2
    mov rax, qword ptr [rsp-0x28]
    lea rax, [rax+rcx]
    mov rcx, qword ptr [rsp-0x28]
    lea r14, [rcx+rbx]
    mov rcx, qword ptr [rsp-0x28]
    mov qword ptr [rsp-0x38], rax
    xor r15d, r15d
    .balign 64
.Lstrstr_page_scan_sse2_0:
    movdqu xmm3, xmmword ptr [rcx]
    movdqu xmm2, xmmword ptr [rcx+0x10]
    mov rax, qword ptr [rsp-0x38]
    movdqu xmm1, xmmword ptr [rax]
    pcmpeqb xmm1, xmm5
    movdqu xmm0, xmmword ptr [r14]
    pcmpeqb xmm0, xmm4
    pand xmm1, xmm0
    pcmpeqb xmm3, xmm6
    por xmm1, xmm3
    pmovmskb r13d, xmm1
    mov rax, qword ptr [rsp-0x38]
    movdqu xmm1, xmmword ptr [rax+0x10]
    pcmpeqb xmm1, xmm5
    movdqu xmm0, xmmword ptr [r14+0x10]
    pcmpeqb xmm0, xmm4
    pand xmm1, xmm0
    pcmpeqb xmm2, xmm6
    por xmm1, xmm2
    pmovmskb r12d, xmm1
    mov eax, r13d
    or eax, r12d
    jne .Lstrstr_page_scan_sse2_7
    .balign 16
.Lstrstr_page_scan_sse2_1:
    add rcx, 0x20
    mov rax, qword ptr [rsp-0x18]
    cmp rcx, rax
    ja .Lstrstr_page_scan_sse2_14
    mov rax, qword ptr [rsp-0x38]
    add rax, 0x20
    add r14, 0x20
    mov qword ptr [rsp-0x38], rax
    jmp .Lstrstr_page_scan_sse2_0
.Lstrstr_page_scan_sse2_2:
    mov rax, qword ptr [rsp-0x28]
    lea rax, [rax+rbx]
    mov r11, qword ptr [rsp-0x28]
    lea r14, [r11+rcx]
    xor r15d, r15d
    mov rcx, qword ptr [rsp-0x28]
    .balign 64
.Lstrstr_page_scan_sse2_3:
    mov r11, qword ptr [rsp-0x8]
    cmp rcx, r11
    ja .Lstrstr_page_scan_sse2_15
    movdqu xmm2, xmmword ptr [rcx]
    movdqu xmm1, xmmword ptr [r14]
    pcmpeqb xmm1, xmm5
    movdqu xmm0, xmmword ptr [rax]
    pcmpeqb xmm0, xmm4
    pand xmm1, xmm0
    pcmpeqb xmm2, xmm6
    por xmm1, xmm2
    pmovmskb r13d, xmm1
    test r13d, r13d
    je .Lstrstr_page_scan_sse2_6
    .balign 64
.Lstrstr_page_scan_sse2_4:
    tzcnt r12d, r13d
    cmp byte ptr [rcx+r12], 0x0
    je .Lstrstr_page_scan_sse2_16
    test r10b, r10b
    je .Lstrstr_page_scan_sse2_18
    test dil, dil
    je .Lstrstr_page_scan_sse2_19
    mov r11d, dword ptr [rsi]
    cmp r11d, dword ptr [rcx+r12]
    jne .Lstrstr_page_scan_sse2_5
    mov ebx, dword ptr [rsi+rdx-0x4]
    lea r11, [rcx+r12]
    cmp ebx, dword ptr [r11+rdx-0x4]
    je .Lstrstr_page_scan_sse2_20
    .balign 64
.Lstrstr_page_scan_sse2_5:
    mov r11, qword ptr [rsp-0x30]
    lea r15, [r15+r11]
    lea r11d, [r13-0x1]
    and r11d, r13d
    mov r13d, r11d
    jne .Lstrstr_page_scan_sse2_4
    lea rbx, [rcx+0x10]
    mov r11, qword ptr [rsp-0x28]
    sub rbx, r11
    mov r11, qword ptr [rsp-0x20]
    lea r11, [r11+rbx]
    cmp r15, r11
    ja .Lstrstr_page_scan_sse2_21
.Lstrstr_page_scan_sse2_6:
    add rax, 0x10
    add r14, 0x10
    add rcx, 0x10
    jmp .Lstrstr_page_scan_sse2_3
.Lstrstr_page_scan_sse2_7:
    test r13d, r13d
    je .Lstrstr_page_scan_sse2_10
    .balign 64
.Lstrstr_page_scan_sse2_8:
    tzcnt ebp, r13d
    cmp byte ptr [rcx+rbp], 0x0
    je .Lstrstr_page_scan_sse2_22
    test r10b, r10b
    je .Lstrstr_page_scan_sse2_24
    test dil, dil
    je .Lstrstr_page_scan_sse2_25
    mov eax, dword ptr [rsi]
    cmp eax, dword ptr [rcx+rbp]
    jne .Lstrstr_page_scan_sse2_9
    mov r11d, dword ptr [rsi+rdx-0x4]
    lea rax, [rcx+rbp]
    cmp r11d, dword ptr [rax+rdx-0x4]
    je .Lstrstr_page_scan_sse2_26
    .balign 64
.Lstrstr_page_scan_sse2_9:
    lea eax, [r13-0x1]
    and eax, r13d
    mov r11, qword ptr [rsp-0x30]
    lea r15, [r15+r11]
    mov r13d, eax
    jne .Lstrstr_page_scan_sse2_8
.Lstrstr_page_scan_sse2_10:
    test r12d, r12d
    je .Lstrstr_page_scan_sse2_13
    .balign 64
.Lstrstr_page_scan_sse2_11:
    tzcnt ebp, r12d
    cmp byte ptr [rcx+rbp+0x10], 0x0
    je .Lstrstr_page_scan_sse2_27
    test r10b, r10b
    je .Lstrstr_page_scan_sse2_29
    test dil, dil
    je .Lstrstr_page_scan_sse2_30
    mov eax, dword ptr [rsi]
    cmp eax, dword ptr [rcx+rbp+0x10]
    jne .Lstrstr_page_scan_sse2_12
    mov r11d, dword ptr [rsi+rdx-0x4]
    lea rax, [rcx+rbp]
    cmp r11d, dword ptr [rax+rdx+0xc]
    je .Lstrstr_page_scan_sse2_31
    .balign 64
.Lstrstr_page_scan_sse2_12:
    lea eax, [r12-0x1]
    and eax, r12d
    mov r11, qword ptr [rsp-0x30]
    lea r15, [r15+r11]
    mov r12d, eax
    jne .Lstrstr_page_scan_sse2_11
.Lstrstr_page_scan_sse2_13:
    lea r11, [rcx+0x20]
    mov rax, qword ptr [rsp-0x28]
    sub r11, rax
    mov rax, qword ptr [rsp-0x20]
    lea rax, [rax+r11]
    cmp r15, rax
    jbe .Lstrstr_page_scan_sse2_1
    add rcx, 0x20
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    mov eax, 0x1
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_sse2_14:
    lea rax, [r14+0x20]
    mov r11, qword ptr [rsp-0x38]
    lea r14, [r11+0x20]
    jmp .Lstrstr_page_scan_sse2_3
.Lstrstr_page_scan_sse2_15:
    mov rdx, rcx
    mov rax, qword ptr [rsp-0x28]
    sub rdx, rax
    mov rax, qword ptr [rsp-0x20]
    lea rax, [rax+rdx]
    sub rax, r15
    add rax, 0x2
    mov rdx, qword ptr [rsp-0x10]
    mov qword ptr [rdx], rcx
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_sse2_16:
    xor ecx, ecx
.Lstrstr_page_scan_sse2_17:
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_sse2_18:
    mov r11, qword ptr [rsi]
    cmp r11, qword ptr [rcx+r12]
    jne .Lstrstr_page_scan_sse2_5
    jmp .Lstrstr_page_scan_sse2_32
.Lstrstr_page_scan_sse2_19:
    movzx ebx, word ptr [rcx+r12]
    movzx r11d, word ptr [rsi]
    cmp bx, r11w
    jne .Lstrstr_page_scan_sse2_5
    movzx r11d, byte ptr [rsi+0x2]
    cmp r11b, byte ptr [rcx+r12+0x2]
    jne .Lstrstr_page_scan_sse2_5
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_sse2_17
.Lstrstr_page_scan_sse2_20:
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_sse2_17
.Lstrstr_page_scan_sse2_21:
    add rcx, 0x10
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    mov eax, 0x1
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_sse2_22:
    xor ecx, ecx
.Lstrstr_page_scan_sse2_23:
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_sse2_24:
    mov rax, qword ptr [rsi]
    cmp rax, qword ptr [rcx+rbp]
    jne .Lstrstr_page_scan_sse2_9
    jmp .Lstrstr_page_scan_sse2_33
.Lstrstr_page_scan_sse2_25:
    movzx r11d, word ptr [rcx+rbp]
    movzx eax, word ptr [rsi]
    cmp r11w, ax
    jne .Lstrstr_page_scan_sse2_9
    movzx eax, byte ptr [rsi+0x2]
    cmp al, byte ptr [rcx+rbp+0x2]
    jne .Lstrstr_page_scan_sse2_9
    lea rcx, [rcx+rbp]
    jmp .Lstrstr_page_scan_sse2_23
.Lstrstr_page_scan_sse2_26:
    lea rcx, [rcx+rbp]
    jmp .Lstrstr_page_scan_sse2_23
.Lstrstr_page_scan_sse2_27:
    xor ecx, ecx
.Lstrstr_page_scan_sse2_28:
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_sse2_29:
    mov rax, qword ptr [rsi]
    cmp rax, qword ptr [rcx+rbp+0x10]
    jne .Lstrstr_page_scan_sse2_12
    jmp .Lstrstr_page_scan_sse2_34
.Lstrstr_page_scan_sse2_30:
    movzx r11d, word ptr [rcx+rbp+0x10]
    movzx eax, word ptr [rsi]
    cmp r11w, ax
    jne .Lstrstr_page_scan_sse2_12
    movzx eax, byte ptr [rsi+0x2]
    cmp al, byte ptr [rcx+rbp+0x12]
    jne .Lstrstr_page_scan_sse2_12
    lea rcx, [rcx+rbp+0x10]
    jmp .Lstrstr_page_scan_sse2_28
.Lstrstr_page_scan_sse2_31:
    lea rcx, [rcx+rbp+0x10]
    jmp .Lstrstr_page_scan_sse2_28
.Lstrstr_page_scan_sse2_32:
    mov rbx, qword ptr [rsi+rdx-0x8]
    lea r11, [rcx+r12]
    cmp rbx, qword ptr [r11+rdx-0x8]
    jne .Lstrstr_page_scan_sse2_5
    jmp .Lstrstr_page_scan_sse2_35
.Lstrstr_page_scan_sse2_33:
    mov r11, qword ptr [rsi+rdx-0x8]
    lea rax, [rcx+rbp]
    cmp r11, qword ptr [rax+rdx-0x8]
    jne .Lstrstr_page_scan_sse2_9
    jmp .Lstrstr_page_scan_sse2_37
.Lstrstr_page_scan_sse2_34:
    mov r11, qword ptr [rsi+rdx-0x8]
    lea rax, [rcx+rbp]
    cmp r11, qword ptr [rax+rdx+0x8]
    jne .Lstrstr_page_scan_sse2_12
    jmp .Lstrstr_page_scan_sse2_39
.Lstrstr_page_scan_sse2_35:
    mov r11d, 0x8
    test r9b, r9b
    jne .Lstrstr_page_scan_sse2_41
.Lstrstr_page_scan_sse2_36:
    mov rbp, qword ptr [rsi+r11]
    lea rbx, [rcx+r12]
    cmp rbp, qword ptr [rbx+r11]
    jne .Lstrstr_page_scan_sse2_5
    add r11, 0x8
    cmp r11, r8
    jb .Lstrstr_page_scan_sse2_36
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_sse2_17
.Lstrstr_page_scan_sse2_37:
    mov eax, 0x8
    test r9b, r9b
    jne .Lstrstr_page_scan_sse2_42
    .balign 64
.Lstrstr_page_scan_sse2_38:
    mov rbx, qword ptr [rsi+rax]
    lea r11, [rcx+rbp]
    cmp rbx, qword ptr [r11+rax]
    jne .Lstrstr_page_scan_sse2_9
    add rax, 0x8
    cmp rax, r8
    jb .Lstrstr_page_scan_sse2_38
    lea rcx, [rcx+rbp]
    jmp .Lstrstr_page_scan_sse2_23
.Lstrstr_page_scan_sse2_39:
    mov eax, 0x8
    test r9b, r9b
    jne .Lstrstr_page_scan_sse2_43
    .balign 64
.Lstrstr_page_scan_sse2_40:
    mov rbx, qword ptr [rsi+rax]
    lea r11, [rcx+rbp]
    cmp rbx, qword ptr [r11+rax+0x10]
    jne .Lstrstr_page_scan_sse2_12
    add rax, 0x8
    cmp rax, r8
    jb .Lstrstr_page_scan_sse2_40
    lea rcx, [rcx+rbp+0x10]
    jmp .Lstrstr_page_scan_sse2_28
.Lstrstr_page_scan_sse2_41:
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_sse2_17
.Lstrstr_page_scan_sse2_42:
    lea rcx, [rcx+rbp]
    jmp .Lstrstr_page_scan_sse2_23
.Lstrstr_page_scan_sse2_43:
    lea rcx, [rcx+rbp+0x10]
    jmp .Lstrstr_page_scan_sse2_28
.size strstr_page_scan_sse2, . - strstr_page_scan_sse2

.balign 64, 0xcc
.type memmem_scan_avx2, @function
memmem_scan_avx2:
    push rbx
    push rbp
    push r12
    test rcx, rcx
    je .Lmemmem_scan_avx2_1
    cmp rsi, rcx
    jae .Lmemmem_scan_avx2_2
.Lmemmem_scan_avx2_0:
    xor eax, eax
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_avx2_1:
    mov rax, rdi
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_avx2_2:
    cmp rcx, 0x1
    jne .Lmemmem_scan_avx2_3
    movzx eax, byte ptr [rdx]
    mov rdx, rsi
    mov esi, eax
    pop r12
    pop rbp
    pop rbx
    jmp qword ptr [rip + .Lslot_memchr]
.Lmemmem_scan_avx2_3:
    mov r10, rsi
    sub r10, rcx
    lea r8, [rdi+r10]
    cmp r10, 0xf
    jae .Lmemmem_scan_avx2_6
    lea eax, [rdi+rcx-0x1]
    mov r9d, edi
    and eax, 0xfff
    and r9d, 0xfff
    cmp eax, r9d
    cmovb eax, r9d
    cmp eax, 0xff0
    ja .Lmemmem_scan_avx2_44
    vpbroadcastb xmm3, byte ptr [rdx]
    vpbroadcastb xmm2, byte ptr [rdx+rcx-0x1]
    vpcmpeqb xmm1, xmm3, xmmword ptr [rdi]
    vpcmpeqb xmm0, xmm2, xmmword ptr [rdi+rcx-0x1]
    vpand xmm0, xmm1, xmm0
    vpmovmskb r12d, xmm0
    inc r10d
    bzhi r12d, r12d, r10d
    je .Lmemmem_scan_avx2_0
    cmp rcx, 0x2
    je .Lmemmem_scan_avx2_8
    jmp .Lmemmem_scan_avx2_13
.Lmemmem_scan_avx2_44:
    movzx r12d, byte ptr [rdx]
    movzx ebp, byte ptr [rdx+rcx-0x1]
    cmp rcx, 0x2
    jne .Lmemmem_scan_avx2_9
    cmp rdi, r8
    ja .Lmemmem_scan_avx2_0
    .balign 64
.Lmemmem_scan_avx2_4:
    cmp r12b, byte ptr [rdi]
    jne .Lmemmem_scan_avx2_5
    cmp bpl, byte ptr [rdi+0x1]
    je .Lmemmem_scan_avx2_1
.Lmemmem_scan_avx2_5:
    inc rdi
    cmp rdi, r8
    jbe .Lmemmem_scan_avx2_4
    jmp .Lmemmem_scan_avx2_0
.Lmemmem_scan_avx2_6:
    cmp r10, 0x1f
    jae .Lmemmem_scan_avx2_12
    vpbroadcastb xmm3, byte ptr [rdx]
    vpbroadcastb xmm2, byte ptr [rdx+rcx-0x1]
    vpcmpeqb xmm1, xmm3, xmmword ptr [rdi]
    vpcmpeqb xmm0, xmm2, xmmword ptr [rdi+rcx-0x1]
    vpand xmm0, xmm1, xmm0
    vpmovmskb r12d, xmm0
    cmp rcx, 0x2
    jne .Lmemmem_scan_avx2_13
    mov rax, rdi
    test r12d, r12d
    je .Lmemmem_scan_avx2_16
.Lmemmem_scan_avx2_7:
    mov rdi, rax
.Lmemmem_scan_avx2_8:
    tzcnt eax, r12d
    lea rax, [rdi+rax]
    vzeroupper
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_avx2_9:
    cmp rcx, 0x8
    setbe bl
    cmp rcx, 0x10
    setbe r11b
    lea r10, [rcx-0x8]
    cmp rcx, 0x4
    setae r9b
    cmp rdi, r8
    ja .Lmemmem_scan_avx2_0
    .balign 64
.Lmemmem_scan_avx2_10:
    cmp r12b, byte ptr [rdi]
    jne .Lmemmem_scan_avx2_11
    cmp bpl, byte ptr [rdi+rcx-0x1]
    jne .Lmemmem_scan_avx2_11
    test bl, bl
    je .Lmemmem_scan_avx2_17
    test r9b, r9b
    je .Lmemmem_scan_avx2_18
    mov eax, dword ptr [rdx]
    cmp eax, dword ptr [rdi]
    jne .Lmemmem_scan_avx2_11
    mov eax, dword ptr [rdx+rcx-0x4]
    cmp eax, dword ptr [rdi+rcx-0x4]
    je .Lmemmem_scan_avx2_1
    .balign 64
.Lmemmem_scan_avx2_11:
    inc rdi
    cmp rdi, r8
    jbe .Lmemmem_scan_avx2_10
    jmp .Lmemmem_scan_avx2_0
.Lmemmem_scan_avx2_12:
    cmp rcx, 0x2
    je .Lmemmem_scan_avx2_19
    pop r12
    pop rbp
    pop rbx
    jmp memmem_long_avx2
.Lmemmem_scan_avx2_13:
    cmp rcx, 0x8
    setbe bpl
    cmp rcx, 0x10
    setbe bl
    lea r11, [rcx-0x8]
    cmp rcx, 0x4
    setae r10b
    test r12d, r12d
    je .Lmemmem_scan_avx2_24
    .balign 16
.Lmemmem_scan_avx2_14:
    tzcnt eax, r12d
    lea rax, [rdi+rax]
    test bpl, bpl
    je .Lmemmem_scan_avx2_27
    test r10b, r10b
    je .Lmemmem_scan_avx2_29
    mov esi, dword ptr [rdx]
    cmp esi, dword ptr [rax]
    jne .Lmemmem_scan_avx2_28
    mov esi, dword ptr [rdx+rcx-0x4]
    cmp esi, dword ptr [rax+rcx-0x4]
    jne .Lmemmem_scan_avx2_28
.Lmemmem_scan_avx2_15:
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_avx2_16:
    lea rax, [r8-0xf]
    vpcmpeqb xmm0, xmm3, xmmword ptr [rax]
    vpcmpeqb xmm1, xmm2, xmmword ptr [r8-0xe]
    vpand xmm0, xmm0, xmm1
    vpmovmskb ecx, xmm0
    test ecx, ecx
    je .Lmemmem_scan_avx2_0
    tzcnt ecx, ecx
    lea rax, [rax+rcx]
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_avx2_17:
    mov rax, qword ptr [rdx]
    cmp rax, qword ptr [rdi]
    jne .Lmemmem_scan_avx2_11
    jmp .Lmemmem_scan_avx2_30
.Lmemmem_scan_avx2_18:
    movzx esi, word ptr [rdi]
    movzx eax, word ptr [rdx]
    cmp si, ax
    jne .Lmemmem_scan_avx2_11
    movzx eax, byte ptr [rdx+0x2]
    cmp al, byte ptr [rdi+0x2]
    jne .Lmemmem_scan_avx2_11
    jmp .Lmemmem_scan_avx2_1
.Lmemmem_scan_avx2_19:
    lea rax, [r8-0x1f]
    vpbroadcastb ymm3, byte ptr [rdx]
    vpbroadcastb ymm2, byte ptr [rdx+0x1]
    lea r9, [r8-0x3f]
    cmp r10, 0x3f
    jb .Lmemmem_scan_avx2_21
    cmp rdi, r9
    ja .Lmemmem_scan_avx2_21
    .balign 64
.Lmemmem_scan_avx2_20:
    vpcmpeqb ymm1, ymm3, ymmword ptr [rdi]
    vpcmpeqb ymm0, ymm2, ymmword ptr [rdi+0x1]
    vpand ymm0, ymm1, ymm0
    vpmovmskb r12d, ymm0
    lea rsi, [rdi+0x20]
    vpcmpeqb ymm1, ymm3, ymmword ptr [rsi]
    vpcmpeqb ymm0, ymm2, ymmword ptr [rdi+0x21]
    vpand ymm0, ymm1, ymm0
    vpmovmskb edx, ymm0
    mov ecx, r12d
    or ecx, edx
    jne .Lmemmem_scan_avx2_31
    add rdi, 0x40
    cmp rdi, r9
    jbe .Lmemmem_scan_avx2_20
.Lmemmem_scan_avx2_21:
    cmp rdi, rax
    ja .Lmemmem_scan_avx2_32
    vpcmpeqb ymm1, ymm3, ymmword ptr [rdi]
    vpcmpeqb ymm0, ymm2, ymmword ptr [rdi+0x1]
    vpand ymm0, ymm1, ymm0
    vpmovmskb r12d, ymm0
    test r12d, r12d
    jne .Lmemmem_scan_avx2_8
    lea rcx, [rdi+0x20]
    cmp rcx, r8
    ja .Lmemmem_scan_avx2_23
.Lmemmem_scan_avx2_22:
    vpcmpeqb ymm0, ymm3, ymmword ptr [rax]
    vpcmpeqb ymm1, ymm2, ymmword ptr [r8-0x1e]
    vpand ymm0, ymm0, ymm1
    vpmovmskb r12d, ymm0
    test r12d, r12d
    jne .Lmemmem_scan_avx2_7
.Lmemmem_scan_avx2_23:
    xor eax, eax
    vzeroupper
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_avx2_24:
    lea rax, [rdi+0xf]
    cmp r8, rax
    jb .Lmemmem_scan_avx2_0
    add r8, 0xfffffffffffffff1
    vpcmpeqb xmm0, xmm3, xmmword ptr [r8]
    vpcmpeqb xmm1, xmm2, xmmword ptr [r8+rcx-0x1]
    vpand xmm0, xmm0, xmm1
    vpmovmskb esi, xmm0
    add rdi, 0x10
    sub rdi, r8
    mov eax, 0xffff
    shlx eax, eax, edi
    and esi, eax
    je .Lmemmem_scan_avx2_0
    .balign 64
.Lmemmem_scan_avx2_25:
    tzcnt eax, esi
    lea rax, [r8+rax]
    test bpl, bpl
    je .Lmemmem_scan_avx2_33
    test r10b, r10b
    je .Lmemmem_scan_avx2_34
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_scan_avx2_26
    mov edi, dword ptr [rdx+rcx-0x4]
    cmp edi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_scan_avx2_15
    .balign 16
.Lmemmem_scan_avx2_26:
    blsr esi, esi
    test esi, esi
    jne .Lmemmem_scan_avx2_25
    jmp .Lmemmem_scan_avx2_0
.Lmemmem_scan_avx2_27:
    mov rsi, qword ptr [rdx]
    cmp rsi, qword ptr [rax]
    je .Lmemmem_scan_avx2_35
    .balign 16
.Lmemmem_scan_avx2_28:
    blsr r12d, r12d
    test r12d, r12d
    jne .Lmemmem_scan_avx2_14
    jmp .Lmemmem_scan_avx2_24
.Lmemmem_scan_avx2_29:
    movzx r9d, word ptr [rax]
    movzx esi, word ptr [rdx]
    cmp r9w, si
    jne .Lmemmem_scan_avx2_28
    movzx esi, byte ptr [rdx+0x2]
    cmp sil, byte ptr [rax+0x2]
    jne .Lmemmem_scan_avx2_28
    jmp .Lmemmem_scan_avx2_15
.Lmemmem_scan_avx2_30:
    mov rax, qword ptr [rdx+rcx-0x8]
    cmp rax, qword ptr [rdi+rcx-0x8]
    jne .Lmemmem_scan_avx2_11
    jmp .Lmemmem_scan_avx2_36
.Lmemmem_scan_avx2_31:
    test r12d, r12d
    jne .Lmemmem_scan_avx2_8
    jmp .Lmemmem_scan_avx2_38
.Lmemmem_scan_avx2_32:
    cmp rdi, r8
    jbe .Lmemmem_scan_avx2_22
    jmp .Lmemmem_scan_avx2_23
.Lmemmem_scan_avx2_33:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    jne .Lmemmem_scan_avx2_26
    jmp .Lmemmem_scan_avx2_39
.Lmemmem_scan_avx2_34:
    movzx r9d, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp r9w, di
    jne .Lmemmem_scan_avx2_26
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_scan_avx2_26
    jmp .Lmemmem_scan_avx2_15
.Lmemmem_scan_avx2_35:
    mov rsi, qword ptr [rdx+rcx-0x8]
    cmp rsi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_scan_avx2_28
    jmp .Lmemmem_scan_avx2_40
.Lmemmem_scan_avx2_36:
    mov eax, 0x8
    test r11b, r11b
    jne .Lmemmem_scan_avx2_1
    .balign 64
.Lmemmem_scan_avx2_37:
    mov rsi, qword ptr [rdx+rax]
    cmp rsi, qword ptr [rdi+rax]
    jne .Lmemmem_scan_avx2_11
    add rax, 0x8
    cmp rax, r10
    jb .Lmemmem_scan_avx2_37
    jmp .Lmemmem_scan_avx2_1
.Lmemmem_scan_avx2_38:
    tzcnt eax, edx
    lea rax, [rsi+rax]
    vzeroupper
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_avx2_39:
    mov rdi, qword ptr [rdx+rcx-0x8]
    cmp rdi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_scan_avx2_26
    jmp .Lmemmem_scan_avx2_42
.Lmemmem_scan_avx2_40:
    mov esi, 0x8
    test bl, bl
    jne .Lmemmem_scan_avx2_15
    .balign 64
.Lmemmem_scan_avx2_41:
    mov r9, qword ptr [rdx+rsi]
    cmp r9, qword ptr [rax+rsi]
    jne .Lmemmem_scan_avx2_28
    add rsi, 0x8
    cmp rsi, r11
    jb .Lmemmem_scan_avx2_41
    jmp .Lmemmem_scan_avx2_15
.Lmemmem_scan_avx2_42:
    mov edi, 0x8
    test bl, bl
    jne .Lmemmem_scan_avx2_15
    .balign 64
.Lmemmem_scan_avx2_43:
    mov r9, qword ptr [rdx+rdi]
    cmp r9, qword ptr [rax+rdi]
    jne .Lmemmem_scan_avx2_26
    add rdi, 0x8
    cmp rdi, r11
    jb .Lmemmem_scan_avx2_43
    jmp .Lmemmem_scan_avx2_15
.size memmem_scan_avx2, . - memmem_scan_avx2

.balign 64, 0xcc
.type memmem_long_avx2, @function
memmem_long_avx2:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    mov rax, rsi
    sub rax, rcx
    lea r8, [rdi+rax]
    mov qword ptr [rsp-0x8], r8
    mov r8, qword ptr [rsp-0x8]
    add r8, 0xffffffffffffffe1
    mov qword ptr [rsp-0x30], r8
    cmp rsi, 0x100
    jb .Lmemmem_long_avx2_5
    mov esi, 0xff
    cmp rcx, 0xff
    cmovb rsi, rcx
    lea r15, [rsi-0x1]
    movzx r9d, byte ptr [rdx+r15]
    lea rsi, [rip + .Lbyte_rank]
    movzx r8d, byte ptr [r9+rsi]
    movzx r14d, byte ptr [rdx]
    lea rsi, [rip + .Lbyte_rank]
    movzx r13d, byte ptr [r14+rsi]
    mov r12d, r8d
    cmp r8d, r13d
    cmovl r12d, r13d
    mov rbp, r15
    xor esi, esi
    cmp r8d, r13d
    cmovl rbp, rsi
    cmovl r13d, r8d
    cmovl r14d, r9d
    mov ebx, 0x0
    cmovl rbx, r15
    mov esi, 0x1
    cmp r15, 0x1
    jbe .Lmemmem_long_avx2_6
    .balign 64
.Lmemmem_long_avx2_0:
    movzx r11d, byte ptr [rdx+rsi]
    lea r8, [rip + .Lbyte_rank]
    movzx r10d, byte ptr [r11+r8]
    movzx r9d, r13b
    cmp r11b, r14b
    setne r8b
    cmp r10d, r9d
    jge .Lmemmem_long_avx2_7
    test r8b, r8b
    cmovne r12d, r13d
    test r8b, r8b
    cmovne rbp, rbx
    mov r13d, r10d
    mov r14d, r11d
    mov rbx, rsi
    .balign 64
.Lmemmem_long_avx2_1:
    inc rsi
    cmp rsi, r15
    jb .Lmemmem_long_avx2_0
    mov qword ptr [rsp-0x20], rbp
    mov qword ptr [rsp-0x38], rbx
.Lmemmem_long_avx2_2:
    mov rsi, qword ptr [rsp-0x38]
    vpbroadcastb ymm3, byte ptr [rdx+rsi]
    mov rsi, qword ptr [rsp-0x20]
    vpbroadcastb ymm2, byte ptr [rdx+rsi]
    mov rsi, qword ptr [rsp-0x38]
    lea r11, [rdi+rsi]
    cmp rax, 0x3f
    jb .Lmemmem_long_avx2_8
    mov rax, qword ptr [rsp-0x8]
    lea rsi, [rax-0x3f]
    mov rax, qword ptr [rsp-0x38]
    lea rax, [rsi+rax]
    mov qword ptr [rsp-0x18], rax
    mov rax, qword ptr [rsp-0x38]
    mov qword ptr [rsp-0x28], rax
    mov rax, qword ptr [rsp-0x28]
    neg rax
    mov qword ptr [rsp-0x28], rax
    cmp rcx, 0x8
    setbe r10b
    cmp rcx, 0x10
    setbe r9b
    lea r8, [rcx-0x8]
    cmp rcx, 0x4
    setae sil
    lea rax, [rcx+0x8]
    mov qword ptr [rsp-0x40], rax
    mov rax, qword ptr [rsp-0x38]
    lea rax, [rdi+rax]
    mov qword ptr [rsp-0x10], rax
    mov rax, qword ptr [rsp-0x18]
    cmp r11, rax
    ja .Lmemmem_long_avx2_12
    mov rax, qword ptr [rsp-0x20]
    lea r14, [rdi+rax]
    xor r15d, r15d
    .balign 64
.Lmemmem_long_avx2_3:
    vpcmpeqb ymm1, ymm3, ymmword ptr [r11]
    vpcmpeqb ymm0, ymm2, ymmword ptr [r14]
    vpand ymm0, ymm1, ymm0
    vpmovmskb ebp, ymm0
    vpcmpeqb ymm1, ymm3, ymmword ptr [r11+0x20]
    vpcmpeqb ymm0, ymm2, ymmword ptr [r14+0x20]
    vpand ymm0, ymm1, ymm0
    vpmovmskb r13d, ymm0
    mov eax, ebp
    or eax, r13d
    jne .Lmemmem_long_avx2_13
    .balign 64
.Lmemmem_long_avx2_4:
    add r11, 0x40
    mov rax, qword ptr [rsp-0x18]
    lea rdi, [r14+0x40]
    cmp r11, rax
    ja .Lmemmem_long_avx2_9
    add r14, 0x40
    jmp .Lmemmem_long_avx2_3
.Lmemmem_long_avx2_5:
    lea rsi, [rcx-0x1]
    mov qword ptr [rsp-0x20], rsi
    xor esi, esi
    mov qword ptr [rsp-0x38], rsi
    jmp .Lmemmem_long_avx2_2
.Lmemmem_long_avx2_6:
    mov qword ptr [rsp-0x20], rbp
    mov qword ptr [rsp-0x38], rbx
    jmp .Lmemmem_long_avx2_2
.Lmemmem_long_avx2_7:
    movzx r9d, r12b
    cmp r10d, r9d
    setl r9b
    and r9b, r8b
    test r9b, r9b
    cmovne r12d, r10d
    test r9b, r9b
    cmovne rbp, rsi
    jmp .Lmemmem_long_avx2_1
.Lmemmem_long_avx2_8:
    mov rax, qword ptr [rsp-0x20]
    lea rdi, [rdi+rax]
.Lmemmem_long_avx2_9:
    mov rax, qword ptr [rsp-0x38]
    neg rax
    lea rsi, [r11+rax]
    mov rax, qword ptr [rsp-0x30]
    cmp rsi, rax
    ja .Lmemmem_long_avx2_20
    vpcmpeqb ymm1, ymm3, ymmword ptr [r11]
    vpcmpeqb ymm0, ymm2, ymmword ptr [rdi]
    vpand ymm0, ymm1, ymm0
    vpmovmskb ebp, ymm0
    cmp rcx, 0x8
    setbe bl
    cmp rcx, 0x10
    setbe r11b
    lea r10, [rcx-0x8]
    cmp rcx, 0x4
    setae r9b
    test ebp, ebp
    je .Lmemmem_long_avx2_25
    .balign 64
.Lmemmem_long_avx2_10:
    tzcnt eax, ebp
    lea rax, [rsi+rax]
    test bl, bl
    je .Lmemmem_long_avx2_27
    test r9b, r9b
    je .Lmemmem_long_avx2_29
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_long_avx2_28
    mov edi, dword ptr [rdx+rcx-0x4]
    cmp edi, dword ptr [rax+rcx-0x4]
    jne .Lmemmem_long_avx2_28
.Lmemmem_long_avx2_11:
    vzeroupper
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_long_avx2_12:
    mov rax, qword ptr [rsp-0x20]
    lea rdi, [rdi+rax]
    jmp .Lmemmem_long_avx2_9
.Lmemmem_long_avx2_13:
    mov rax, qword ptr [rsp-0x28]
    lea r12, [r11+rax]
    test ebp, ebp
    je .Lmemmem_long_avx2_16
    .balign 64
.Lmemmem_long_avx2_14:
    tzcnt eax, ebp
    lea rax, [r12+rax]
    test r10b, r10b
    je .Lmemmem_long_avx2_30
    test sil, sil
    je .Lmemmem_long_avx2_31
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_long_avx2_15
    mov edi, dword ptr [rdx+rcx-0x4]
    cmp edi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_long_avx2_32
    .balign 16
.Lmemmem_long_avx2_15:
    blsr ebp, ebp
    mov rax, qword ptr [rsp-0x40]
    lea r15, [r15+rax]
    test ebp, ebp
    jne .Lmemmem_long_avx2_14
    .balign 16
.Lmemmem_long_avx2_16:
    lea rbp, [r12+0x20]
    test r13d, r13d
    je .Lmemmem_long_avx2_19
    .balign 64
.Lmemmem_long_avx2_17:
    tzcnt eax, r13d
    lea rax, [rbp+rax+0x0]
    test r10b, r10b
    je .Lmemmem_long_avx2_33
    test sil, sil
    je .Lmemmem_long_avx2_34
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_long_avx2_18
    mov edi, dword ptr [rdx+rcx-0x4]
    cmp edi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_long_avx2_35
.Lmemmem_long_avx2_18:
    blsr r13d, r13d
    mov rax, qword ptr [rsp-0x40]
    lea r15, [r15+rax]
    test r13d, r13d
    jne .Lmemmem_long_avx2_17
    .balign 16
.Lmemmem_long_avx2_19:
    lea rdi, [r11+0x40]
    mov rax, qword ptr [rsp-0x10]
    sub rdi, rax
    lea rax, [rdi+0x100]
    cmp r15, rax
    jbe .Lmemmem_long_avx2_4
    lea rdi, [r12+0x40]
    mov rax, qword ptr [rsp-0x8]
    lea rsi, [rax+rcx]
    xor r8d, r8d
    vzeroupper
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    jmp two_way
.Lmemmem_long_avx2_20:
    mov rax, qword ptr [rsp-0x8]
    cmp rsi, rax
    ja .Lmemmem_long_avx2_26
.Lmemmem_long_avx2_21:
    mov rdi, qword ptr [rsp-0x30]
    mov rax, qword ptr [rsp-0x38]
    vpcmpeqb ymm0, ymm3, ymmword ptr [rdi+rax]
    mov rdi, qword ptr [rsp-0x30]
    mov rax, qword ptr [rsp-0x20]
    vpcmpeqb ymm1, ymm2, ymmword ptr [rdi+rax]
    vpand ymm0, ymm0, ymm1
    vpmovmskb edi, ymm0
    mov rax, qword ptr [rsp-0x30]
    sub rsi, rax
    mov eax, 0xffffffff
    shlx eax, eax, esi
    and edi, eax
    cmp rcx, 0x8
    setbe bl
    cmp rcx, 0x10
    setbe r11b
    lea r10, [rcx-0x8]
    cmp rcx, 0x4
    setae r9b
    test edi, edi
    je .Lmemmem_long_avx2_24
    .balign 64
.Lmemmem_long_avx2_22:
    tzcnt esi, edi
    mov rax, qword ptr [rsp-0x30]
    lea rax, [rax+rsi]
    test bl, bl
    je .Lmemmem_long_avx2_36
    test r9b, r9b
    je .Lmemmem_long_avx2_37
    mov esi, dword ptr [rdx]
    cmp esi, dword ptr [rax]
    jne .Lmemmem_long_avx2_23
    mov esi, dword ptr [rdx+rcx-0x4]
    cmp esi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_long_avx2_11
    .balign 64
.Lmemmem_long_avx2_23:
    blsr edi, edi
    test edi, edi
    jne .Lmemmem_long_avx2_22
.Lmemmem_long_avx2_24:
    xor eax, eax
    vzeroupper
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_long_avx2_25:
    add rsi, 0x20
    mov rax, qword ptr [rsp-0x8]
    cmp rsi, rax
    jbe .Lmemmem_long_avx2_21
.Lmemmem_long_avx2_26:
    xor eax, eax
    vzeroupper
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_long_avx2_27:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    je .Lmemmem_long_avx2_38
    .balign 16
.Lmemmem_long_avx2_28:
    blsr ebp, ebp
    test ebp, ebp
    jne .Lmemmem_long_avx2_10
    jmp .Lmemmem_long_avx2_25
.Lmemmem_long_avx2_29:
    movzx r8d, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp r8w, di
    jne .Lmemmem_long_avx2_28
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_long_avx2_28
    jmp .Lmemmem_long_avx2_11
.Lmemmem_long_avx2_30:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    jne .Lmemmem_long_avx2_15
    jmp .Lmemmem_long_avx2_39
.Lmemmem_long_avx2_31:
    movzx ebx, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp bx, di
    jne .Lmemmem_long_avx2_15
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_long_avx2_15
    .balign 16
.Lmemmem_long_avx2_32:
    test rax, rax
    je .Lmemmem_long_avx2_16
    jmp .Lmemmem_long_avx2_11
.Lmemmem_long_avx2_33:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    jne .Lmemmem_long_avx2_18
    jmp .Lmemmem_long_avx2_40
.Lmemmem_long_avx2_34:
    movzx ebx, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp bx, di
    jne .Lmemmem_long_avx2_18
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_long_avx2_18
    .balign 16
.Lmemmem_long_avx2_35:
    test rax, rax
    je .Lmemmem_long_avx2_19
    jmp .Lmemmem_long_avx2_11
.Lmemmem_long_avx2_36:
    mov rsi, qword ptr [rdx]
    cmp rsi, qword ptr [rax]
    jne .Lmemmem_long_avx2_23
    jmp .Lmemmem_long_avx2_41
.Lmemmem_long_avx2_37:
    movzx r8d, word ptr [rax]
    movzx esi, word ptr [rdx]
    cmp r8w, si
    jne .Lmemmem_long_avx2_23
    movzx esi, byte ptr [rdx+0x2]
    cmp sil, byte ptr [rax+0x2]
    jne .Lmemmem_long_avx2_23
    jmp .Lmemmem_long_avx2_11
.Lmemmem_long_avx2_38:
    mov rdi, qword ptr [rdx+rcx-0x8]
    cmp rdi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_long_avx2_28
    jmp .Lmemmem_long_avx2_42
.Lmemmem_long_avx2_39:
    mov rdi, qword ptr [rdx+rcx-0x8]
    cmp rdi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_long_avx2_15
    jmp .Lmemmem_long_avx2_44
.Lmemmem_long_avx2_40:
    mov rdi, qword ptr [rdx+rcx-0x8]
    cmp rdi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_long_avx2_18
    jmp .Lmemmem_long_avx2_46
.Lmemmem_long_avx2_41:
    mov rsi, qword ptr [rdx+rcx-0x8]
    cmp rsi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_long_avx2_23
    jmp .Lmemmem_long_avx2_48
.Lmemmem_long_avx2_42:
    mov edi, 0x8
    test r11b, r11b
    jne .Lmemmem_long_avx2_11
    .balign 64
.Lmemmem_long_avx2_43:
    mov r8, qword ptr [rdx+rdi]
    cmp r8, qword ptr [rax+rdi]
    jne .Lmemmem_long_avx2_28
    add rdi, 0x8
    cmp rdi, r10
    jb .Lmemmem_long_avx2_43
    jmp .Lmemmem_long_avx2_11
.Lmemmem_long_avx2_44:
    mov edi, 0x8
    test r9b, r9b
    jne .Lmemmem_long_avx2_32
    .balign 64
.Lmemmem_long_avx2_45:
    mov rbx, qword ptr [rdx+rdi]
    cmp rbx, qword ptr [rax+rdi]
    jne .Lmemmem_long_avx2_15
    add rdi, 0x8
    cmp rdi, r8
    jb .Lmemmem_long_avx2_45
    jmp .Lmemmem_long_avx2_32
.Lmemmem_long_avx2_46:
    mov edi, 0x8
    test r9b, r9b
    jne .Lmemmem_long_avx2_35
    .balign 64
.Lmemmem_long_avx2_47:
    mov rbx, qword ptr [rdx+rdi]
    cmp rbx, qword ptr [rax+rdi]
    jne .Lmemmem_long_avx2_18
    add rdi, 0x8
    cmp rdi, r8
    jb .Lmemmem_long_avx2_47
    jmp .Lmemmem_long_avx2_35
.Lmemmem_long_avx2_48:
    mov esi, 0x8
    test r11b, r11b
    jne .Lmemmem_long_avx2_11
    .balign 64
.Lmemmem_long_avx2_49:
    mov r8, qword ptr [rdx+rsi]
    cmp r8, qword ptr [rax+rsi]
    jne .Lmemmem_long_avx2_23
    add rsi, 0x8
    cmp rsi, r10
    jb .Lmemmem_long_avx2_49
    jmp .Lmemmem_long_avx2_11
.size memmem_long_avx2, . - memmem_long_avx2

.balign 64, 0xcc
.type strstr_scan_avx2, @function
strstr_scan_avx2:
    push rbx
    movzx edx, byte ptr [rsi]
    test dl, dl
    je .Lstrstr_scan_avx2_9
    movzx ecx, byte ptr [rsi+0x1]
    test cl, cl
    je .Lstrstr_scan_avx2_10
    vmovd xmm8, edx
    vpbroadcastb ymm8, xmm8
    vmovd xmm7, ecx
    vpbroadcastb ymm7, xmm7
    cmp byte ptr [rsi+0x2], 0x0
    jne .Lstrstr_scan_avx2_13
    vpxor xmm6, xmm6, xmm6
    .balign 16
.Lstrstr_scan_avx2_0:
    mov rbx, rdi
    and rbx, 0xfffffffffffff000
    lea r11, [rbx+0x1000]
    lea r10, [rbx+0xfbf]
    lea r9, [rbx+0xfdf]
    cmp rdi, r10
    ja .Lstrstr_scan_avx2_2
    .balign 64
.Lstrstr_scan_avx2_1:
    vmovdqu ymm2, ymmword ptr [rdi]
    vpcmpeqb ymm1, ymm2, ymm8
    vpcmpeqb ymm0, ymm7, ymmword ptr [rdi+0x1]
    vpand ymm0, ymm1, ymm0
    vpcmpeqb ymm1, ymm2, ymm6
    vpor ymm0, ymm0, ymm1
    vpmovmskb r8d, ymm0
    vmovdqu ymm2, ymmword ptr [rdi+0x20]
    vpcmpeqb ymm1, ymm2, ymm8
    vpcmpeqb ymm0, ymm7, ymmword ptr [rdi+0x21]
    vpand ymm0, ymm1, ymm0
    vpcmpeqb ymm1, ymm2, ymm6
    vpor ymm0, ymm0, ymm1
    vpmovmskb esi, ymm0
    mov eax, r8d
    or eax, esi
    jne .Lstrstr_scan_avx2_22
    add rdi, 0x40
    cmp rdi, r10
    jbe .Lstrstr_scan_avx2_1
.Lstrstr_scan_avx2_2:
    cmp rdi, r9
    ja .Lstrstr_scan_avx2_4
    .balign 64
.Lstrstr_scan_avx2_3:
    vmovdqu ymm2, ymmword ptr [rdi]
    vpcmpeqb ymm1, ymm2, ymm8
    vpcmpeqb ymm0, ymm7, ymmword ptr [rdi+0x1]
    vpand ymm0, ymm1, ymm0
    vpcmpeqb ymm1, ymm2, ymm6
    vpor ymm0, ymm0, ymm1
    vpmovmskb eax, ymm0
    test eax, eax
    jne .Lstrstr_scan_avx2_11
    add rdi, 0x20
    cmp rdi, r9
    jbe .Lstrstr_scan_avx2_3
.Lstrstr_scan_avx2_4:
    lea rsi, [rbx+0xfef]
    cmp rdi, rsi
    ja .Lstrstr_scan_avx2_6
    .balign 64
.Lstrstr_scan_avx2_5:
    vmovdqu xmm2, xmmword ptr [rdi]
    vpcmpeqb xmm1, xmm2, xmm8
    vpcmpeqb xmm0, xmm7, xmmword ptr [rdi+0x1]
    vpand xmm0, xmm1, xmm0
    vpcmpeqb xmm1, xmm2, xmm6
    vpor xmm0, xmm0, xmm1
    vpmovmskb eax, xmm0
    test eax, eax
    jne .Lstrstr_scan_avx2_11
    add rdi, 0x10
    cmp rdi, rsi
    jbe .Lstrstr_scan_avx2_5
.Lstrstr_scan_avx2_6:
    cmp rdi, r11
    jae .Lstrstr_scan_avx2_0
    .balign 64
.Lstrstr_scan_avx2_7:
    cmp byte ptr [rdi], 0x0
    jne .Lstrstr_scan_avx2_23
.Lstrstr_scan_avx2_8:
    xor eax, eax
    vzeroupper
    pop rbx
    ret
.Lstrstr_scan_avx2_9:
    mov rax, rdi
    pop rbx
    ret
.Lstrstr_scan_avx2_10:
    mov eax, edi
    and eax, 0xfff
    cmp eax, 0xfe0
    ja .Lstrstr_scan_avx2_25
    vpxor xmm2, xmm2, xmm2
    vmovdqu ymm1, ymmword ptr [rdi]
    vmovd xmm0, edx
    vpbroadcastb ymm0, xmm0
    vpcmpeqb ymm0, ymm1, ymm0
    vpcmpeqb ymm1, ymm1, ymm2
    vpor ymm0, ymm0, ymm1
    vpmovmskb eax, ymm0
    test eax, eax
    je .Lstrstr_scan_avx2_26
.Lstrstr_scan_avx2_11:
    tzcnt eax, eax
    lea rcx, [rdi+rax]
.Lstrstr_scan_avx2_12:
    xor eax, eax
    cmp byte ptr [rcx], 0x0
    cmovne rax, rcx
    vzeroupper
    pop rbx
    ret
.Lstrstr_scan_avx2_13:
    vpxor xmm3, xmm3, xmm3
    xor ebx, ebx
    mov r11, rdi
    .balign 16
.Lstrstr_scan_avx2_14:
    mov eax, r11d
    and eax, 0xfff
    cmp eax, 0xfdf
    ja .Lstrstr_scan_avx2_27
    vmovdqu ymm2, ymmword ptr [r11]
    vpcmpeqb ymm1, ymm2, ymm8
    vpcmpeqb ymm0, ymm7, ymmword ptr [r11+0x1]
    vpand ymm0, ymm1, ymm0
    vpcmpeqb ymm1, ymm2, ymm3
    vpor ymm0, ymm0, ymm1
    vpmovmskb r10d, ymm0
    test r10d, r10d
    je .Lstrstr_scan_avx2_20
    .balign 64
.Lstrstr_scan_avx2_15:
    tzcnt eax, r10d
    lea rax, [r11+rax]
    cmp byte ptr [rax], 0x0
    je .Lstrstr_scan_avx2_8
    mov r8d, esi
    mov r9d, eax
    and r8d, 0xfff
    and r9d, 0xfff
    cmp r8d, r9d
    cmovb r8d, r9d
    cmp r8d, 0xfe0
    ja .Lstrstr_scan_avx2_41
    vmovdqu ymm2, ymmword ptr [rsi]
    vpcmpeqb ymm1, ymm2, ymmword ptr [rax]
    vpcmpeqb ymm0, ymm2, ymm3
    vpandn ymm1, ymm0, ymm1
    vpmovmskb r8d, ymm1
    inc r8d
    je .Lstrstr_scan_avx2_42
    tzcnt r8d, r8d
    jmp .Lstrstr_scan_avx2_18
.Lstrstr_scan_avx2_41:
    mov r8d, 0x2
    jmp .Lstrstr_scan_avx2_17
.Lstrstr_scan_avx2_42:
    mov r8d, 0x20
    jmp .Lstrstr_scan_avx2_17
    .balign 16
.Lstrstr_scan_avx2_16:
    movzx r9d, byte ptr [rsi+r8]
    cmp r9b, byte ptr [rax+r8]
    jne .Lstrstr_scan_avx2_18
    inc r8
.Lstrstr_scan_avx2_17:
    cmp byte ptr [rsi+r8], 0x0
    jne .Lstrstr_scan_avx2_16
.Lstrstr_scan_avx2_18:
    cmp byte ptr [rsi+r8], 0x0
    je .Lstrstr_scan_avx2_33
    lea rbx, [rbx+r8]
    cmp byte ptr [rax+r8], 0x0
    je .Lstrstr_scan_avx2_8
.Lstrstr_scan_avx2_19:
    blsr r10d, r10d
    add rbx, 0x8
    test r10d, r10d
    jne .Lstrstr_scan_avx2_15
.Lstrstr_scan_avx2_20:
    add r11, 0x20
    mov r8, r11
    sub r8, rdi
    lea rax, [r8+0x40]
    cmp r8, 0x100
    jae .Lstrstr_scan_avx2_21
    cmp rbx, rax
    jbe .Lstrstr_scan_avx2_14
.Lstrstr_scan_avx2_21:
    mov rdi, r11
    vzeroupper
    pop rbx
    jmp strstr_long_avx2
.Lstrstr_scan_avx2_22:
    test r8d, r8d
    je .Lstrstr_scan_avx2_34
    tzcnt eax, r8d
    lea rcx, [rdi+rax]
    jmp .Lstrstr_scan_avx2_12
.Lstrstr_scan_avx2_23:
    cmp dl, byte ptr [rdi]
    jne .Lstrstr_scan_avx2_24
    cmp cl, byte ptr [rdi+0x1]
    je .Lstrstr_scan_avx2_35
.Lstrstr_scan_avx2_24:
    inc rdi
    cmp rdi, r11
    jb .Lstrstr_scan_avx2_7
    jmp .Lstrstr_scan_avx2_0
.Lstrstr_scan_avx2_25:
    mov esi, edx
    pop rbx
    jmp strstr_chr
.Lstrstr_scan_avx2_26:
    add rdi, 0x20
    mov esi, edx
    vzeroupper
    pop rbx
    jmp strstr_chr
.Lstrstr_scan_avx2_27:
    mov eax, r11d
    and eax, 0xfff
    cmp eax, 0xfdf
    jbe .Lstrstr_scan_avx2_14
    cmp byte ptr [r11], 0x0
    je .Lstrstr_scan_avx2_8
    cmp dl, byte ptr [r11]
    jne .Lstrstr_scan_avx2_31
    cmp cl, byte ptr [r11+0x1]
    jne .Lstrstr_scan_avx2_31
    movzx eax, byte ptr [rsi+0x2]
    test al, al
    je .Lstrstr_scan_avx2_36
    cmp al, byte ptr [r11+0x2]
    jne .Lstrstr_scan_avx2_38
    mov eax, 0x3
    jmp .Lstrstr_scan_avx2_29
    .balign 16
.Lstrstr_scan_avx2_28:
    movzx r8d, byte ptr [rsi+rax]
    cmp r8b, byte ptr [r11+rax]
    jne .Lstrstr_scan_avx2_30
    inc rax
.Lstrstr_scan_avx2_29:
    cmp byte ptr [rsi+rax], 0x0
    jne .Lstrstr_scan_avx2_28
.Lstrstr_scan_avx2_30:
    cmp byte ptr [rsi+rax], 0x0
    je .Lstrstr_scan_avx2_39
    cmp byte ptr [r11+rax], 0x0
    je .Lstrstr_scan_avx2_40
    lea rax, [rbx+rax]
    lea rbx, [rax+0x8]
    .balign 32
.Lstrstr_scan_avx2_31:
    inc r11
    mov r8, r11
    sub r8, rdi
    lea rax, [r8+0x40]
    cmp r8, 0x100
    jae .Lstrstr_scan_avx2_32
    cmp rbx, rax
    jbe .Lstrstr_scan_avx2_27
.Lstrstr_scan_avx2_32:
    mov rdi, r11
    vzeroupper
    pop rbx
    jmp strstr_long_avx2
.Lstrstr_scan_avx2_33:
    vzeroupper
    pop rbx
    ret
.Lstrstr_scan_avx2_34:
    tzcnt eax, esi
    lea rcx, [rdi+rax+0x20]
    jmp .Lstrstr_scan_avx2_12
.Lstrstr_scan_avx2_35:
    mov rax, rdi
    vzeroupper
    pop rbx
    ret
.Lstrstr_scan_avx2_36:
    mov ecx, 0x1
.Lstrstr_scan_avx2_37:
    xor eax, eax
    cmp ecx, 0x0
    cmovg rax, r11
    vzeroupper
    pop rbx
    ret
.Lstrstr_scan_avx2_38:
    add rbx, 0x8
    jmp .Lstrstr_scan_avx2_31
.Lstrstr_scan_avx2_39:
    mov ecx, 0x1
    jmp .Lstrstr_scan_avx2_37
.Lstrstr_scan_avx2_40:
    mov ecx, 0xffffffff
    jmp .Lstrstr_scan_avx2_37
.size strstr_scan_avx2, . - strstr_scan_avx2

.balign 64, 0xcc
.type strstr_long_avx2, @function
strstr_long_avx2:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    sub rsp, 0x28
    mov r9, rdi
    mov r15, rsi
    mov rdi, r15
    call qword ptr [rip + .Lslot_strlen]
    mov r14, rax
    cmp r14, 0x800
    jb .Lstrstr_long_avx2_0
    mov rdx, r15
    mov rcx, r14
    mov r8d, 0x1
    mov rsi, r9
    mov rdi, r9
    call two_way
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_avx2_0:
    mov eax, 0xff
    cmp r14, 0xff
    cmovb rax, r14
    lea r12, [rax-0x1]
    movzx edx, byte ptr [r15+r12]
    lea rax, [rip + .Lbyte_rank]
    movzx ecx, byte ptr [rdx+rax]
    movzx ebp, byte ptr [r15]
    lea rax, [rip + .Lbyte_rank]
    movzx ebx, byte ptr [rbp+rax+0x0]
    mov r11d, ecx
    cmp ecx, ebx
    cmovl r11d, ebx
    mov r10, r12
    xor eax, eax
    cmp ecx, ebx
    cmovl r10, rax
    cmovl ebx, ecx
    cmovl ebp, edx
    mov r8d, 0x0
    cmovl r8, r12
    mov eax, 0x1
    cmp r12, 0x1
    jbe .Lstrstr_long_avx2_3
    .balign 64
.Lstrstr_long_avx2_1:
    movzx edi, byte ptr [r15+rax]
    lea rcx, [rip + .Lbyte_rank]
    movzx esi, byte ptr [rdi+rcx]
    movzx edx, bl
    cmp dil, bpl
    setne cl
    cmp esi, edx
    jge .Lstrstr_long_avx2_7
    test cl, cl
    cmovne r11d, ebx
    test cl, cl
    cmovne r10, r8
    mov ebx, esi
    mov ebp, edi
    mov r8, rax
    .balign 64
.Lstrstr_long_avx2_2:
    inc rax
    cmp rax, r12
    jb .Lstrstr_long_avx2_1
.Lstrstr_long_avx2_3:
    shl r10, 0x8
    mov qword ptr [rsp+0x10], r8
    mov rax, qword ptr [rsp+0x10]
    or rax, r10
    mov qword ptr [rsp+0x10], rax
    lea rax, [r14-0x1]
    mov qword ptr [rsp+0x18], rax
    mov r8d, 0x100
    mov rdi, r9
    jmp .Lstrstr_long_avx2_6
    .balign 64
.Lstrstr_long_avx2_4:
    cmp rax, 0x1
    je .Lstrstr_long_avx2_8
    test r13, r13
    je .Lstrstr_long_avx2_9
    add rax, 0xfffffffffffffffe
    mov qword ptr [rsp+0x8], rax
    mov eax, r13d
    and eax, 0xfff
    mov ebx, 0x1000
    sub rbx, rax
    mov rax, qword ptr [rsp+0x18]
    lea r12, [rbx+rax]
    mov rdi, r13
    mov rsi, r12
    call qword ptr [rip + .Lslot_strnlen]
    mov rbp, rax
    cmp rbp, r14
    jb .Lstrstr_long_avx2_5
    mov rdx, r15
    mov rcx, r14
    mov rsi, rbp
    call memmem_scan_avx2
    test rax, rax
    jne .Lstrstr_long_avx2_10
.Lstrstr_long_avx2_5:
    cmp rbp, r12
    jb .Lstrstr_long_avx2_11
    mov rax, qword ptr [rsp+0x8]
    lea r8, [rax+rbx]
    lea rdi, [r13+rbx+0x0]
.Lstrstr_long_avx2_6:
    mov rsi, r15
    mov rdx, r14
    mov rcx, qword ptr [rsp+0x10]
    lea r9, [rsp]
    call strstr_page_scan_avx2
    mov r13, qword ptr [rsp]
    test rax, rax
    jne .Lstrstr_long_avx2_4
    mov rax, r13
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_avx2_7:
    movzx edx, r11b
    cmp esi, edx
    setl dl
    and dl, cl
    test dl, dl
    cmovne r11d, esi
    test dl, dl
    cmovne r10, rax
    jmp .Lstrstr_long_avx2_2
.Lstrstr_long_avx2_8:
    test r13, r13
    je .Lstrstr_long_avx2_12
    mov rdi, r13
    mov rdx, r15
    mov rcx, r14
    mov r8d, 0x1
    mov rsi, r13
    call two_way
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_avx2_9:
    xor eax, eax
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_avx2_10:
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_avx2_11:
    xor eax, eax
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_avx2_12:
    xor eax, eax
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.size strstr_long_avx2, . - strstr_long_avx2

.balign 64, 0xcc
.type strstr_page_scan_avx2, @function
strstr_page_scan_avx2:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    mov qword ptr [rsp-0x28], rdi
    mov qword ptr [rsp-0x20], r8
    mov qword ptr [rsp-0x10], r9
    vpxor xmm4, xmm4, xmm4
    mov rbx, rcx
    shr rbx, 0x8
    and ecx, 0xff
    vpbroadcastb ymm3, byte ptr [rsi+rcx]
    vpbroadcastb ymm2, byte ptr [rsi+rbx]
    mov rax, qword ptr [rsp-0x28]
    and rax, 0xfffffffffffff000
    lea rdi, [rax+0x1000]
    lea rax, [rdx+0x40]
    neg rax
    lea rax, [rdi+rax]
    mov qword ptr [rsp-0x18], rax
    lea rax, [rdx+0x20]
    neg rax
    lea rax, [rdi+rax]
    mov qword ptr [rsp-0x8], rax
    cmp rdx, 0x8
    setbe r10b
    cmp rdx, 0x10
    setbe r9b
    lea r8, [rdx-0x8]
    cmp rdx, 0x4
    setae dil
    lea rax, [rdx+0x8]
    mov qword ptr [rsp-0x30], rax
    mov r11, qword ptr [rsp-0x28]
    mov rax, qword ptr [rsp-0x18]
    cmp r11, rax
    ja .Lstrstr_page_scan_avx2_2
    mov rax, qword ptr [rsp-0x28]
    lea rax, [rax+rcx]
    mov rcx, qword ptr [rsp-0x28]
    lea r14, [rcx+rbx]
    mov rcx, qword ptr [rsp-0x28]
    mov qword ptr [rsp-0x38], rax
    xor r15d, r15d
    .balign 64
.Lstrstr_page_scan_avx2_0:
    mov rax, qword ptr [rsp-0x38]
    vpcmpeqb ymm1, ymm3, ymmword ptr [rax]
    vpcmpeqb ymm0, ymm2, ymmword ptr [r14]
    vpand ymm1, ymm1, ymm0
    vpcmpeqb ymm0, ymm4, ymmword ptr [rcx]
    vpor ymm0, ymm1, ymm0
    vpmovmskb r13d, ymm0
    mov rax, qword ptr [rsp-0x38]
    vpcmpeqb ymm1, ymm3, ymmword ptr [rax+0x20]
    vpcmpeqb ymm0, ymm2, ymmword ptr [r14+0x20]
    vpand ymm1, ymm1, ymm0
    vpcmpeqb ymm0, ymm4, ymmword ptr [rcx+0x20]
    vpor ymm0, ymm1, ymm0
    vpmovmskb r12d, ymm0
    mov eax, r13d
    or eax, r12d
    jne .Lstrstr_page_scan_avx2_7
    .balign 16
.Lstrstr_page_scan_avx2_1:
    add rcx, 0x40
    mov rax, qword ptr [rsp-0x18]
    cmp rcx, rax
    ja .Lstrstr_page_scan_avx2_14
    mov rax, qword ptr [rsp-0x38]
    add rax, 0x40
    add r14, 0x40
    mov qword ptr [rsp-0x38], rax
    jmp .Lstrstr_page_scan_avx2_0
.Lstrstr_page_scan_avx2_2:
    mov rax, qword ptr [rsp-0x28]
    lea rax, [rax+rbx]
    mov r11, qword ptr [rsp-0x28]
    lea r14, [r11+rcx]
    xor r15d, r15d
    mov rcx, qword ptr [rsp-0x28]
.Lstrstr_page_scan_avx2_3:
    mov r11, qword ptr [rsp-0x8]
    cmp rcx, r11
    ja .Lstrstr_page_scan_avx2_15
    vpcmpeqb ymm1, ymm3, ymmword ptr [r14]
    vpcmpeqb ymm0, ymm2, ymmword ptr [rax]
    vpand ymm1, ymm1, ymm0
    vpcmpeqb ymm0, ymm4, ymmword ptr [rcx]
    vpor ymm0, ymm1, ymm0
    vpmovmskb r13d, ymm0
    test r13d, r13d
    je .Lstrstr_page_scan_avx2_6
    .balign 64
.Lstrstr_page_scan_avx2_4:
    tzcnt r12d, r13d
    cmp byte ptr [rcx+r12], 0x0
    je .Lstrstr_page_scan_avx2_16
    test r10b, r10b
    je .Lstrstr_page_scan_avx2_18
    test dil, dil
    je .Lstrstr_page_scan_avx2_19
    mov r11d, dword ptr [rsi]
    cmp r11d, dword ptr [rcx+r12]
    jne .Lstrstr_page_scan_avx2_5
    mov ebx, dword ptr [rsi+rdx-0x4]
    lea r11, [rcx+r12]
    cmp ebx, dword ptr [r11+rdx-0x4]
    je .Lstrstr_page_scan_avx2_20
    .balign 64
.Lstrstr_page_scan_avx2_5:
    mov r11, qword ptr [rsp-0x30]
    lea r15, [r15+r11]
    blsr r13d, r13d
    test r13d, r13d
    jne .Lstrstr_page_scan_avx2_4
    lea rbx, [rcx+0x20]
    mov r11, qword ptr [rsp-0x28]
    sub rbx, r11
    mov r11, qword ptr [rsp-0x20]
    lea r11, [r11+rbx]
    cmp r15, r11
    ja .Lstrstr_page_scan_avx2_21
.Lstrstr_page_scan_avx2_6:
    add rax, 0x20
    add r14, 0x20
    add rcx, 0x20
    jmp .Lstrstr_page_scan_avx2_3
.Lstrstr_page_scan_avx2_7:
    test r13d, r13d
    je .Lstrstr_page_scan_avx2_10
    .balign 64
.Lstrstr_page_scan_avx2_8:
    tzcnt ebp, r13d
    cmp byte ptr [rcx+rbp], 0x0
    je .Lstrstr_page_scan_avx2_22
    test r10b, r10b
    je .Lstrstr_page_scan_avx2_24
    test dil, dil
    je .Lstrstr_page_scan_avx2_25
    mov eax, dword ptr [rsi]
    cmp eax, dword ptr [rcx+rbp]
    jne .Lstrstr_page_scan_avx2_9
    mov r11d, dword ptr [rsi+rdx-0x4]
    lea rax, [rcx+rbp]
    cmp r11d, dword ptr [rax+rdx-0x4]
    je .Lstrstr_page_scan_avx2_26
    .balign 64
.Lstrstr_page_scan_avx2_9:
    blsr r13d, r13d
    mov rax, qword ptr [rsp-0x30]
    lea r15, [r15+rax]
    test r13d, r13d
    jne .Lstrstr_page_scan_avx2_8
.Lstrstr_page_scan_avx2_10:
    test r12d, r12d
    je .Lstrstr_page_scan_avx2_13
    .balign 64
.Lstrstr_page_scan_avx2_11:
    tzcnt ebp, r12d
    cmp byte ptr [rcx+rbp+0x20], 0x0
    je .Lstrstr_page_scan_avx2_27
    test r10b, r10b
    je .Lstrstr_page_scan_avx2_29
    test dil, dil
    je .Lstrstr_page_scan_avx2_30
    mov eax, dword ptr [rsi]
    cmp eax, dword ptr [rcx+rbp+0x20]
    jne .Lstrstr_page_scan_avx2_12
    mov r11d, dword ptr [rsi+rdx-0x4]
    lea rax, [rcx+rbp]
    cmp r11d, dword ptr [rax+rdx+0x1c]
    je .Lstrstr_page_scan_avx2_31
    .balign 64
.Lstrstr_page_scan_avx2_12:
    blsr r12d, r12d
    mov rax, qword ptr [rsp-0x30]
    lea r15, [r15+rax]
    test r12d, r12d
    jne .Lstrstr_page_scan_avx2_11
.Lstrstr_page_scan_avx2_13:
    lea r11, [rcx+0x40]
    mov rax, qword ptr [rsp-0x28]
    sub r11, rax
    mov rax, qword ptr [rsp-0x20]
    lea rax, [rax+r11]
    cmp r15, rax
    jbe .Lstrstr_page_scan_avx2_1
    add rcx, 0x40
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    mov eax, 0x1
    vzeroupper
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_avx2_14:
    lea rax, [r14+0x40]
    mov r11, qword ptr [rsp-0x38]
    lea r14, [r11+0x40]
    jmp .Lstrstr_page_scan_avx2_3
.Lstrstr_page_scan_avx2_15:
    mov rdx, rcx
    mov rax, qword ptr [rsp-0x28]
    sub rdx, rax
    mov rax, qword ptr [rsp-0x20]
    lea rax, [rax+rdx]
    sub rax, r15
    add rax, 0x2
    mov rdx, qword ptr [rsp-0x10]
    mov qword ptr [rdx], rcx
    vzeroupper
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_avx2_16:
    xor ecx, ecx
.Lstrstr_page_scan_avx2_17:
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    xor eax, eax
    vzeroupper
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_avx2_18:
    mov r11, qword ptr [rsi]
    cmp r11, qword ptr [rcx+r12]
    jne .Lstrstr_page_scan_avx2_5
    jmp .Lstrstr_page_scan_avx2_32
.Lstrstr_page_scan_avx2_19:
    movzx ebx, word ptr [rcx+r12]
    movzx r11d, word ptr [rsi]
    cmp bx, r11w
    jne .Lstrstr_page_scan_avx2_5
    movzx r11d, byte ptr [rsi+0x2]
    cmp r11b, byte ptr [rcx+r12+0x2]
    jne .Lstrstr_page_scan_avx2_5
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_avx2_17
.Lstrstr_page_scan_avx2_20:
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_avx2_17
.Lstrstr_page_scan_avx2_21:
    add rcx, 0x20
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    mov eax, 0x1
    vzeroupper
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_avx2_22:
    xor ecx, ecx
.Lstrstr_page_scan_avx2_23:
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    xor eax, eax
    vzeroupper
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_avx2_24:
    mov rax, qword ptr [rsi]
    cmp rax, qword ptr [rcx+rbp]
    jne .Lstrstr_page_scan_avx2_9
    jmp .Lstrstr_page_scan_avx2_33
.Lstrstr_page_scan_avx2_25:
    movzx r11d, word ptr [rcx+rbp]
    movzx eax, word ptr [rsi]
    cmp r11w, ax
    jne .Lstrstr_page_scan_avx2_9
    movzx eax, byte ptr [rsi+0x2]
    cmp al, byte ptr [rcx+rbp+0x2]
    jne .Lstrstr_page_scan_avx2_9
    lea rcx, [rcx+rbp]
    jmp .Lstrstr_page_scan_avx2_23
.Lstrstr_page_scan_avx2_26:
    lea rcx, [rcx+rbp]
    jmp .Lstrstr_page_scan_avx2_23
.Lstrstr_page_scan_avx2_27:
    xor ecx, ecx
.Lstrstr_page_scan_avx2_28:
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    xor eax, eax
    vzeroupper
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_avx2_29:
    mov rax, qword ptr [rsi]
    cmp rax, qword ptr [rcx+rbp+0x20]
    jne .Lstrstr_page_scan_avx2_12
    jmp .Lstrstr_page_scan_avx2_34
.Lstrstr_page_scan_avx2_30:
    movzx r11d, word ptr [rcx+rbp+0x20]
    movzx eax, word ptr [rsi]
    cmp r11w, ax
    jne .Lstrstr_page_scan_avx2_12
    movzx eax, byte ptr [rsi+0x2]
    cmp al, byte ptr [rcx+rbp+0x22]
    jne .Lstrstr_page_scan_avx2_12
    lea rcx, [rcx+rbp+0x20]
    jmp .Lstrstr_page_scan_avx2_28
.Lstrstr_page_scan_avx2_31:
    lea rcx, [rcx+rbp+0x20]
    jmp .Lstrstr_page_scan_avx2_28
.Lstrstr_page_scan_avx2_32:
    mov rbx, qword ptr [rsi+rdx-0x8]
    lea r11, [rcx+r12]
    cmp rbx, qword ptr [r11+rdx-0x8]
    jne .Lstrstr_page_scan_avx2_5
    jmp .Lstrstr_page_scan_avx2_35
.Lstrstr_page_scan_avx2_33:
    mov r11, qword ptr [rsi+rdx-0x8]
    lea rax, [rcx+rbp]
    cmp r11, qword ptr [rax+rdx-0x8]
    jne .Lstrstr_page_scan_avx2_9
    jmp .Lstrstr_page_scan_avx2_37
.Lstrstr_page_scan_avx2_34:
    mov r11, qword ptr [rsi+rdx-0x8]
    lea rax, [rcx+rbp]
    cmp r11, qword ptr [rax+rdx+0x18]
    jne .Lstrstr_page_scan_avx2_12
    jmp .Lstrstr_page_scan_avx2_39
.Lstrstr_page_scan_avx2_35:
    mov r11d, 0x8
    test r9b, r9b
    jne .Lstrstr_page_scan_avx2_41
    .balign 64
.Lstrstr_page_scan_avx2_36:
    mov rbp, qword ptr [rsi+r11]
    lea rbx, [rcx+r12]
    cmp rbp, qword ptr [rbx+r11]
    jne .Lstrstr_page_scan_avx2_5
    add r11, 0x8
    cmp r11, r8
    jb .Lstrstr_page_scan_avx2_36
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_avx2_17
.Lstrstr_page_scan_avx2_37:
    mov eax, 0x8
    test r9b, r9b
    jne .Lstrstr_page_scan_avx2_42
    .balign 64
.Lstrstr_page_scan_avx2_38:
    mov rbx, qword ptr [rsi+rax]
    lea r11, [rcx+rbp]
    cmp rbx, qword ptr [r11+rax]
    jne .Lstrstr_page_scan_avx2_9
    add rax, 0x8
    cmp rax, r8
    jb .Lstrstr_page_scan_avx2_38
    lea rcx, [rcx+rbp]
    jmp .Lstrstr_page_scan_avx2_23
.Lstrstr_page_scan_avx2_39:
    mov eax, 0x8
    test r9b, r9b
    jne .Lstrstr_page_scan_avx2_43
    .balign 64
.Lstrstr_page_scan_avx2_40:
    mov rbx, qword ptr [rsi+rax]
    lea r11, [rcx+rbp]
    cmp rbx, qword ptr [r11+rax+0x20]
    jne .Lstrstr_page_scan_avx2_12
    add rax, 0x8
    cmp rax, r8
    jb .Lstrstr_page_scan_avx2_40
    lea rcx, [rcx+rbp+0x20]
    jmp .Lstrstr_page_scan_avx2_28
.Lstrstr_page_scan_avx2_41:
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_avx2_17
.Lstrstr_page_scan_avx2_42:
    lea rcx, [rcx+rbp]
    jmp .Lstrstr_page_scan_avx2_23
.Lstrstr_page_scan_avx2_43:
    lea rcx, [rcx+rbp+0x20]
    jmp .Lstrstr_page_scan_avx2_28
.size strstr_page_scan_avx2, . - strstr_page_scan_avx2

.balign 64, 0xcc
.type memmem_scan_evex, @function
memmem_scan_evex:
    push rbx
    push rbp
    push r12
    test rcx, rcx
    je .Lmemmem_scan_evex_1
    cmp rsi, rcx
    jae .Lmemmem_scan_evex_2
.Lmemmem_scan_evex_0:
    xor eax, eax
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex_1:
    mov rax, rdi
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex_2:
    cmp rcx, 0x1
    jne .Lmemmem_scan_evex_3
    movzx eax, byte ptr [rdx]
    mov rdx, rsi
    mov esi, eax
    pop r12
    pop rbp
    pop rbx
    jmp qword ptr [rip + .Lslot_memchr]
.Lmemmem_scan_evex_3:
    mov rax, rsi
    sub rax, rcx
    lea r8, [rdi+rax]
    cmp rax, 0xf
    jae .Lmemmem_scan_evex_6
    movzx r12d, byte ptr [rdx]
    movzx ebp, byte ptr [rdx+rcx-0x1]
    cmp rcx, 0x2
    jne .Lmemmem_scan_evex_9
    cmp rdi, r8
    ja .Lmemmem_scan_evex_0
    .balign 64
.Lmemmem_scan_evex_4:
    cmp r12b, byte ptr [rdi]
    jne .Lmemmem_scan_evex_5
    cmp bpl, byte ptr [rdi+0x1]
    je .Lmemmem_scan_evex_1
.Lmemmem_scan_evex_5:
    inc rdi
    cmp rdi, r8
    jbe .Lmemmem_scan_evex_4
    jmp .Lmemmem_scan_evex_0
.Lmemmem_scan_evex_6:
    cmp rax, 0x1f
    jae .Lmemmem_scan_evex_12
    vpbroadcastb xmm2, byte ptr [rdx]
    vpbroadcastb xmm1, byte ptr [rdx+rcx-0x1]
    vpxor xmm0, xmm1, xmmword ptr [rdi+rcx-0x1]
    vpternlogd xmm0, xmm2, xmmword ptr [rdi], 0xf6
    vptestnmb k0, xmm0, xmm0
    kmovw r12d, k0
    cmp rcx, 0x2
    jne .Lmemmem_scan_evex_13
    mov rcx, rdi
    test r12d, r12d
    je .Lmemmem_scan_evex_16
.Lmemmem_scan_evex_7:
    mov rdi, rcx
.Lmemmem_scan_evex_8:
    tzcnt eax, r12d
    lea rax, [rdi+rax]
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex_9:
    cmp rcx, 0x8
    setbe bl
    cmp rcx, 0x10
    setbe r11b
    lea r10, [rcx-0x8]
    cmp rcx, 0x4
    setae r9b
    cmp rdi, r8
    ja .Lmemmem_scan_evex_0
    .balign 64
.Lmemmem_scan_evex_10:
    cmp r12b, byte ptr [rdi]
    jne .Lmemmem_scan_evex_11
    cmp bpl, byte ptr [rdi+rcx-0x1]
    jne .Lmemmem_scan_evex_11
    test bl, bl
    je .Lmemmem_scan_evex_17
    test r9b, r9b
    je .Lmemmem_scan_evex_18
    mov eax, dword ptr [rdx]
    cmp eax, dword ptr [rdi]
    jne .Lmemmem_scan_evex_11
    mov eax, dword ptr [rdx+rcx-0x4]
    cmp eax, dword ptr [rdi+rcx-0x4]
    je .Lmemmem_scan_evex_1
    .balign 64
.Lmemmem_scan_evex_11:
    inc rdi
    cmp rdi, r8
    jbe .Lmemmem_scan_evex_10
    jmp .Lmemmem_scan_evex_0
.Lmemmem_scan_evex_12:
    cmp rcx, 0x2
    je .Lmemmem_scan_evex_19
    pop r12
    pop rbp
    pop rbx
    jmp memmem_long_evex
.Lmemmem_scan_evex_13:
    cmp rcx, 0x8
    setbe bpl
    cmp rcx, 0x10
    setbe bl
    lea r11, [rcx-0x8]
    cmp rcx, 0x4
    setae r10b
    test r12d, r12d
    je .Lmemmem_scan_evex_23
    .balign 16
.Lmemmem_scan_evex_14:
    tzcnt eax, r12d
    lea rax, [rdi+rax]
    test bpl, bpl
    je .Lmemmem_scan_evex_26
    test r10b, r10b
    je .Lmemmem_scan_evex_28
    mov esi, dword ptr [rdx]
    cmp esi, dword ptr [rax]
    jne .Lmemmem_scan_evex_27
    mov esi, dword ptr [rdx+rcx-0x4]
    cmp esi, dword ptr [rax+rcx-0x4]
    jne .Lmemmem_scan_evex_27
.Lmemmem_scan_evex_15:
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex_16:
    lea rax, [r8-0xf]
    vpxor xmm0, xmm1, xmmword ptr [r8-0xe]
    vpternlogd xmm0, xmm2, xmmword ptr [rax], 0xf6
    vptestnmb k0, xmm0, xmm0
    kmovw ecx, k0
    test ecx, ecx
    je .Lmemmem_scan_evex_0
    tzcnt ecx, ecx
    lea rax, [rax+rcx]
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex_17:
    mov rax, qword ptr [rdx]
    cmp rax, qword ptr [rdi]
    jne .Lmemmem_scan_evex_11
    jmp .Lmemmem_scan_evex_29
.Lmemmem_scan_evex_18:
    movzx esi, word ptr [rdi]
    movzx eax, word ptr [rdx]
    cmp si, ax
    jne .Lmemmem_scan_evex_11
    movzx eax, byte ptr [rdx+0x2]
    cmp al, byte ptr [rdi+0x2]
    jne .Lmemmem_scan_evex_11
    jmp .Lmemmem_scan_evex_1
.Lmemmem_scan_evex_19:
    lea rcx, [r8-0x1f]
    vpbroadcastb ymm20, byte ptr [rdx]
    vpbroadcastb ymm19, byte ptr [rdx+0x1]
    lea rdx, [r8-0x3f]
    cmp rax, 0x3f
    jb .Lmemmem_scan_evex_21
    cmp rdi, rdx
    ja .Lmemmem_scan_evex_21
    .balign 64
.Lmemmem_scan_evex_20:
    vpxord ymm18, ymm19, ymmword ptr [rdi+0x1]
    vpternlogd ymm18, ymm20, ymmword ptr [rdi], 0xf6
    lea rax, [rdi+0x20]
    vpxord ymm17, ymm19, ymmword ptr [rdi+0x21]
    vpternlogd ymm17, ymm20, ymmword ptr [rax], 0xf6
    vpminub ymm16, ymm18, ymm17
    vptestnmb k0, ymm16, ymm16
    kortestd k0, k0
    jne .Lmemmem_scan_evex_30
    add rdi, 0x40
    cmp rdi, rdx
    jbe .Lmemmem_scan_evex_20
.Lmemmem_scan_evex_21:
    cmp rdi, rcx
    ja .Lmemmem_scan_evex_31
    vpxord ymm16, ymm19, ymmword ptr [rdi+0x1]
    vpternlogd ymm16, ymm20, ymmword ptr [rdi], 0xf6
    vptestnmb k0, ymm16, ymm16
    kmovd r12d, k0
    test r12d, r12d
    jne .Lmemmem_scan_evex_8
    lea rax, [rdi+0x20]
    cmp rax, r8
    ja .Lmemmem_scan_evex_0
.Lmemmem_scan_evex_22:
    vpxord ymm16, ymm19, ymmword ptr [r8-0x1e]
    vpternlogd ymm16, ymm20, ymmword ptr [rcx], 0xf6
    vptestnmb k0, ymm16, ymm16
    kmovd r12d, k0
    test r12d, r12d
    jne .Lmemmem_scan_evex_7
    jmp .Lmemmem_scan_evex_0
.Lmemmem_scan_evex_23:
    add r8, 0xfffffffffffffff1
    vpxor xmm0, xmm1, xmmword ptr [r8+rcx-0x1]
    vpternlogd xmm0, xmm2, xmmword ptr [r8], 0xf6
    vptestnmb k0, xmm0, xmm0
    kmovw esi, k0
    add rdi, 0x10
    sub rdi, r8
    mov eax, 0xffff
    shlx eax, eax, edi
    and esi, eax
    je .Lmemmem_scan_evex_0
    .balign 64
.Lmemmem_scan_evex_24:
    tzcnt eax, esi
    lea rax, [r8+rax]
    test bpl, bpl
    je .Lmemmem_scan_evex_32
    test r10b, r10b
    je .Lmemmem_scan_evex_33
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_scan_evex_25
    mov edi, dword ptr [rdx+rcx-0x4]
    cmp edi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_scan_evex_15
    .balign 16
.Lmemmem_scan_evex_25:
    blsr esi, esi
    test esi, esi
    jne .Lmemmem_scan_evex_24
    jmp .Lmemmem_scan_evex_0
.Lmemmem_scan_evex_26:
    mov rsi, qword ptr [rdx]
    cmp rsi, qword ptr [rax]
    je .Lmemmem_scan_evex_34
    .balign 16
.Lmemmem_scan_evex_27:
    blsr r12d, r12d
    test r12d, r12d
    jne .Lmemmem_scan_evex_14
    jmp .Lmemmem_scan_evex_23
.Lmemmem_scan_evex_28:
    movzx r9d, word ptr [rax]
    movzx esi, word ptr [rdx]
    cmp r9w, si
    jne .Lmemmem_scan_evex_27
    movzx esi, byte ptr [rdx+0x2]
    cmp sil, byte ptr [rax+0x2]
    jne .Lmemmem_scan_evex_27
    jmp .Lmemmem_scan_evex_15
.Lmemmem_scan_evex_29:
    mov rax, qword ptr [rdx+rcx-0x8]
    cmp rax, qword ptr [rdi+rcx-0x8]
    jne .Lmemmem_scan_evex_11
    jmp .Lmemmem_scan_evex_35
.Lmemmem_scan_evex_30:
    vptestnmb k0, ymm18, ymm18
    kmovd r12d, k0
    test r12d, r12d
    jne .Lmemmem_scan_evex_8
    jmp .Lmemmem_scan_evex_37
.Lmemmem_scan_evex_31:
    cmp rdi, r8
    jbe .Lmemmem_scan_evex_22
    jmp .Lmemmem_scan_evex_0
.Lmemmem_scan_evex_32:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    jne .Lmemmem_scan_evex_25
    jmp .Lmemmem_scan_evex_38
.Lmemmem_scan_evex_33:
    movzx r9d, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp r9w, di
    jne .Lmemmem_scan_evex_25
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_scan_evex_25
    jmp .Lmemmem_scan_evex_15
.Lmemmem_scan_evex_34:
    mov rsi, qword ptr [rdx+rcx-0x8]
    cmp rsi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_scan_evex_27
    jmp .Lmemmem_scan_evex_39
.Lmemmem_scan_evex_35:
    mov eax, 0x8
    test r11b, r11b
    jne .Lmemmem_scan_evex_1
    .balign 64
.Lmemmem_scan_evex_36:
    mov rsi, qword ptr [rdx+rax]
    cmp rsi, qword ptr [rdi+rax]
    jne .Lmemmem_scan_evex_11
    add rax, 0x8
    cmp rax, r10
    jb .Lmemmem_scan_evex_36
    jmp .Lmemmem_scan_evex_1
.Lmemmem_scan_evex_37:
    vptestnmb k0, ymm17, ymm17
    kmovd ecx, k0
    tzcnt ecx, ecx
    lea rax, [rax+rcx]
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex_38:
    mov rdi, qword ptr [rdx+rcx-0x8]
    cmp rdi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_scan_evex_25
    jmp .Lmemmem_scan_evex_41
.Lmemmem_scan_evex_39:
    mov esi, 0x8
    test bl, bl
    jne .Lmemmem_scan_evex_15
    .balign 64
.Lmemmem_scan_evex_40:
    mov r9, qword ptr [rdx+rsi]
    cmp r9, qword ptr [rax+rsi]
    jne .Lmemmem_scan_evex_27
    add rsi, 0x8
    cmp rsi, r11
    jb .Lmemmem_scan_evex_40
    jmp .Lmemmem_scan_evex_15
.Lmemmem_scan_evex_41:
    mov edi, 0x8
    test bl, bl
    jne .Lmemmem_scan_evex_15
    .balign 64
.Lmemmem_scan_evex_42:
    mov r9, qword ptr [rdx+rdi]
    cmp r9, qword ptr [rax+rdi]
    jne .Lmemmem_scan_evex_25
    add rdi, 0x8
    cmp rdi, r11
    jb .Lmemmem_scan_evex_42
    jmp .Lmemmem_scan_evex_15
.size memmem_scan_evex, . - memmem_scan_evex

.balign 64, 0xcc
.type memmem_long_evex, @function
memmem_long_evex:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    mov rax, rsi
    sub rax, rcx
    lea r8, [rdi+rax]
    mov qword ptr [rsp-0x8], r8
    mov r8, qword ptr [rsp-0x8]
    add r8, 0xffffffffffffffe1
    mov qword ptr [rsp-0x30], r8
    cmp rsi, 0x100
    jb .Lmemmem_long_evex_5
    mov esi, 0xff
    cmp rcx, 0xff
    cmovb rsi, rcx
    lea r15, [rsi-0x1]
    movzx r9d, byte ptr [rdx+r15]
    lea rsi, [rip + .Lbyte_rank]
    movzx r8d, byte ptr [r9+rsi]
    movzx r14d, byte ptr [rdx]
    lea rsi, [rip + .Lbyte_rank]
    movzx r13d, byte ptr [r14+rsi]
    mov r12d, r8d
    cmp r8d, r13d
    cmovl r12d, r13d
    mov rbp, r15
    xor esi, esi
    cmp r8d, r13d
    cmovl rbp, rsi
    cmovl r13d, r8d
    cmovl r14d, r9d
    mov ebx, 0x0
    cmovl rbx, r15
    mov esi, 0x1
    cmp r15, 0x1
    jbe .Lmemmem_long_evex_6
    .balign 64
.Lmemmem_long_evex_0:
    movzx r11d, byte ptr [rdx+rsi]
    lea r8, [rip + .Lbyte_rank]
    movzx r10d, byte ptr [r11+r8]
    movzx r9d, r13b
    cmp r11b, r14b
    setne r8b
    cmp r10d, r9d
    jge .Lmemmem_long_evex_7
    test r8b, r8b
    cmovne r12d, r13d
    test r8b, r8b
    cmovne rbp, rbx
    mov r13d, r10d
    mov r14d, r11d
    mov rbx, rsi
    .balign 64
.Lmemmem_long_evex_1:
    inc rsi
    cmp rsi, r15
    jb .Lmemmem_long_evex_0
    mov qword ptr [rsp-0x20], rbp
    mov qword ptr [rsp-0x38], rbx
.Lmemmem_long_evex_2:
    mov rsi, qword ptr [rsp-0x38]
    vpbroadcastb ymm20, byte ptr [rdx+rsi]
    mov rsi, qword ptr [rsp-0x20]
    vpbroadcastb ymm19, byte ptr [rdx+rsi]
    mov rsi, qword ptr [rsp-0x38]
    lea r11, [rdi+rsi]
    cmp rax, 0x3f
    jb .Lmemmem_long_evex_8
    mov rax, qword ptr [rsp-0x8]
    lea rsi, [rax-0x3f]
    mov rax, qword ptr [rsp-0x38]
    lea rax, [rsi+rax]
    mov qword ptr [rsp-0x18], rax
    mov rax, qword ptr [rsp-0x38]
    mov qword ptr [rsp-0x28], rax
    mov rax, qword ptr [rsp-0x28]
    neg rax
    mov qword ptr [rsp-0x28], rax
    cmp rcx, 0x8
    setbe r10b
    cmp rcx, 0x10
    setbe r9b
    lea r8, [rcx-0x8]
    cmp rcx, 0x4
    setae sil
    lea rax, [rcx+0x8]
    mov qword ptr [rsp-0x40], rax
    mov rax, qword ptr [rsp-0x38]
    lea rax, [rdi+rax]
    mov qword ptr [rsp-0x10], rax
    mov rax, qword ptr [rsp-0x18]
    cmp r11, rax
    ja .Lmemmem_long_evex_12
    mov rax, qword ptr [rsp-0x20]
    lea r14, [rdi+rax]
    xor r15d, r15d
    .balign 64
.Lmemmem_long_evex_3:
    vpxord ymm18, ymm19, ymmword ptr [r14]
    vpternlogd ymm18, ymm20, ymmword ptr [r11], 0xf6
    vpxord ymm17, ymm19, ymmword ptr [r14+0x20]
    vpternlogd ymm17, ymm20, ymmword ptr [r11+0x20], 0xf6
    vpminub ymm16, ymm18, ymm17
    vptestnmb k0, ymm16, ymm16
    kortestd k0, k0
    jne .Lmemmem_long_evex_13
    .balign 64
.Lmemmem_long_evex_4:
    add r11, 0x40
    mov rax, qword ptr [rsp-0x18]
    lea rdi, [r14+0x40]
    cmp r11, rax
    ja .Lmemmem_long_evex_9
    add r14, 0x40
    jmp .Lmemmem_long_evex_3
.Lmemmem_long_evex_5:
    lea rsi, [rcx-0x1]
    mov qword ptr [rsp-0x20], rsi
    xor esi, esi
    mov qword ptr [rsp-0x38], rsi
    jmp .Lmemmem_long_evex_2
.Lmemmem_long_evex_6:
    mov qword ptr [rsp-0x20], rbp
    mov qword ptr [rsp-0x38], rbx
    jmp .Lmemmem_long_evex_2
.Lmemmem_long_evex_7:
    movzx r9d, r12b
    cmp r10d, r9d
    setl r9b
    and r9b, r8b
    test r9b, r9b
    cmovne r12d, r10d
    test r9b, r9b
    cmovne rbp, rsi
    jmp .Lmemmem_long_evex_1
.Lmemmem_long_evex_8:
    mov rax, qword ptr [rsp-0x20]
    lea rdi, [rdi+rax]
.Lmemmem_long_evex_9:
    mov rax, qword ptr [rsp-0x38]
    neg rax
    lea rsi, [r11+rax]
    mov rax, qword ptr [rsp-0x30]
    cmp rsi, rax
    ja .Lmemmem_long_evex_20
    vpxord ymm16, ymm19, ymmword ptr [rdi]
    vpternlogd ymm16, ymm20, ymmword ptr [r11], 0xf6
    vptestnmb k0, ymm16, ymm16
    kmovd ebp, k0
    cmp rcx, 0x8
    setbe bl
    cmp rcx, 0x10
    setbe r11b
    lea r10, [rcx-0x8]
    cmp rcx, 0x4
    setae r9b
    test ebp, ebp
    je .Lmemmem_long_evex_23
    .balign 64
.Lmemmem_long_evex_10:
    tzcnt eax, ebp
    lea rax, [rsi+rax]
    test bl, bl
    je .Lmemmem_long_evex_24
    test r9b, r9b
    je .Lmemmem_long_evex_26
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_long_evex_25
    mov edi, dword ptr [rdx+rcx-0x4]
    cmp edi, dword ptr [rax+rcx-0x4]
    jne .Lmemmem_long_evex_25
.Lmemmem_long_evex_11:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_long_evex_12:
    mov rax, qword ptr [rsp-0x20]
    lea rdi, [rdi+rax]
    jmp .Lmemmem_long_evex_9
.Lmemmem_long_evex_13:
    vptestnmb k0, ymm18, ymm18
    kmovd ebp, k0
    vptestnmb k0, ymm17, ymm17
    kmovd r13d, k0
    mov rax, qword ptr [rsp-0x28]
    lea r12, [r11+rax]
    test ebp, ebp
    je .Lmemmem_long_evex_16
    .balign 64
.Lmemmem_long_evex_14:
    tzcnt eax, ebp
    lea rax, [r12+rax]
    test r10b, r10b
    je .Lmemmem_long_evex_27
    test sil, sil
    je .Lmemmem_long_evex_28
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_long_evex_15
    mov edi, dword ptr [rdx+rcx-0x4]
    cmp edi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_long_evex_29
    .balign 16
.Lmemmem_long_evex_15:
    blsr ebp, ebp
    mov rax, qword ptr [rsp-0x40]
    lea r15, [r15+rax]
    test ebp, ebp
    jne .Lmemmem_long_evex_14
    .balign 16
.Lmemmem_long_evex_16:
    lea rbp, [r12+0x20]
    test r13d, r13d
    je .Lmemmem_long_evex_19
    .balign 64
.Lmemmem_long_evex_17:
    tzcnt eax, r13d
    lea rax, [rbp+rax+0x0]
    test r10b, r10b
    je .Lmemmem_long_evex_30
    test sil, sil
    je .Lmemmem_long_evex_31
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_long_evex_18
    mov edi, dword ptr [rdx+rcx-0x4]
    cmp edi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_long_evex_32
.Lmemmem_long_evex_18:
    blsr r13d, r13d
    mov rax, qword ptr [rsp-0x40]
    lea r15, [r15+rax]
    test r13d, r13d
    jne .Lmemmem_long_evex_17
    .balign 16
.Lmemmem_long_evex_19:
    lea rdi, [r11+0x40]
    mov rax, qword ptr [rsp-0x10]
    sub rdi, rax
    lea rax, [rdi+0x100]
    cmp r15, rax
    jbe .Lmemmem_long_evex_4
    lea rdi, [r12+0x40]
    mov rax, qword ptr [rsp-0x8]
    lea rsi, [rax+rcx]
    xor r8d, r8d
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    jmp two_way
.Lmemmem_long_evex_20:
    mov rax, qword ptr [rsp-0x8]
    cmp rsi, rax
    ja .Lmemmem_long_evex_22
.Lmemmem_long_evex_21:
    mov rdi, qword ptr [rsp-0x30]
    mov rax, qword ptr [rsp-0x20]
    vpxord ymm16, ymm19, ymmword ptr [rdi+rax]
    mov rdi, qword ptr [rsp-0x30]
    mov rax, qword ptr [rsp-0x38]
    vpternlogd ymm16, ymm20, ymmword ptr [rdi+rax], 0xf6
    vptestnmb k0, ymm16, ymm16
    kmovd edi, k0
    mov rax, qword ptr [rsp-0x30]
    sub rsi, rax
    mov eax, 0xffffffff
    shlx eax, eax, esi
    and edi, eax
    cmp rcx, 0x8
    setbe bl
    cmp rcx, 0x10
    setbe r11b
    lea r10, [rcx-0x8]
    cmp rcx, 0x4
    setae r9b
    test edi, edi
    jne .Lmemmem_long_evex_33
.Lmemmem_long_evex_22:
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_long_evex_23:
    add rsi, 0x20
    mov rax, qword ptr [rsp-0x8]
    cmp rsi, rax
    jbe .Lmemmem_long_evex_21
    jmp .Lmemmem_long_evex_22
.Lmemmem_long_evex_24:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    je .Lmemmem_long_evex_35
    .balign 16
.Lmemmem_long_evex_25:
    blsr ebp, ebp
    test ebp, ebp
    jne .Lmemmem_long_evex_10
    jmp .Lmemmem_long_evex_23
.Lmemmem_long_evex_26:
    movzx r8d, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp r8w, di
    jne .Lmemmem_long_evex_25
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_long_evex_25
    jmp .Lmemmem_long_evex_11
.Lmemmem_long_evex_27:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    jne .Lmemmem_long_evex_15
    jmp .Lmemmem_long_evex_36
.Lmemmem_long_evex_28:
    movzx ebx, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp bx, di
    jne .Lmemmem_long_evex_15
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_long_evex_15
    .balign 16
.Lmemmem_long_evex_29:
    test rax, rax
    je .Lmemmem_long_evex_16
    jmp .Lmemmem_long_evex_11
.Lmemmem_long_evex_30:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    jne .Lmemmem_long_evex_18
    jmp .Lmemmem_long_evex_37
.Lmemmem_long_evex_31:
    movzx ebx, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp bx, di
    jne .Lmemmem_long_evex_18
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_long_evex_18
    .balign 16
.Lmemmem_long_evex_32:
    test rax, rax
    je .Lmemmem_long_evex_19
    jmp .Lmemmem_long_evex_11
    .balign 64
.Lmemmem_long_evex_33:
    tzcnt esi, edi
    mov rax, qword ptr [rsp-0x30]
    lea rax, [rax+rsi]
    test bl, bl
    je .Lmemmem_long_evex_38
    test r9b, r9b
    je .Lmemmem_long_evex_39
    mov esi, dword ptr [rdx]
    cmp esi, dword ptr [rax]
    jne .Lmemmem_long_evex_34
    mov esi, dword ptr [rdx+rcx-0x4]
    cmp esi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_long_evex_11
    .balign 16
.Lmemmem_long_evex_34:
    blsr edi, edi
    test edi, edi
    jne .Lmemmem_long_evex_33
    jmp .Lmemmem_long_evex_22
.Lmemmem_long_evex_35:
    mov rdi, qword ptr [rdx+rcx-0x8]
    cmp rdi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_long_evex_25
    jmp .Lmemmem_long_evex_40
.Lmemmem_long_evex_36:
    mov rdi, qword ptr [rdx+rcx-0x8]
    cmp rdi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_long_evex_15
    jmp .Lmemmem_long_evex_42
.Lmemmem_long_evex_37:
    mov rdi, qword ptr [rdx+rcx-0x8]
    cmp rdi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_long_evex_18
    jmp .Lmemmem_long_evex_44
.Lmemmem_long_evex_38:
    mov rsi, qword ptr [rdx]
    cmp rsi, qword ptr [rax]
    jne .Lmemmem_long_evex_34
    jmp .Lmemmem_long_evex_46
.Lmemmem_long_evex_39:
    movzx r8d, word ptr [rax]
    movzx esi, word ptr [rdx]
    cmp r8w, si
    jne .Lmemmem_long_evex_34
    movzx esi, byte ptr [rdx+0x2]
    cmp sil, byte ptr [rax+0x2]
    jne .Lmemmem_long_evex_34
    jmp .Lmemmem_long_evex_11
.Lmemmem_long_evex_40:
    mov edi, 0x8
    test r11b, r11b
    jne .Lmemmem_long_evex_11
    .balign 64
.Lmemmem_long_evex_41:
    mov r8, qword ptr [rdx+rdi]
    cmp r8, qword ptr [rax+rdi]
    jne .Lmemmem_long_evex_25
    add rdi, 0x8
    cmp rdi, r10
    jb .Lmemmem_long_evex_41
    jmp .Lmemmem_long_evex_11
.Lmemmem_long_evex_42:
    mov edi, 0x8
    test r9b, r9b
    jne .Lmemmem_long_evex_29
    .balign 64
.Lmemmem_long_evex_43:
    mov rbx, qword ptr [rdx+rdi]
    cmp rbx, qword ptr [rax+rdi]
    jne .Lmemmem_long_evex_15
    add rdi, 0x8
    cmp rdi, r8
    jb .Lmemmem_long_evex_43
    jmp .Lmemmem_long_evex_29
.Lmemmem_long_evex_44:
    mov edi, 0x8
    test r9b, r9b
    jne .Lmemmem_long_evex_32
    .balign 64
.Lmemmem_long_evex_45:
    mov rbx, qword ptr [rdx+rdi]
    cmp rbx, qword ptr [rax+rdi]
    jne .Lmemmem_long_evex_18
    add rdi, 0x8
    cmp rdi, r8
    jb .Lmemmem_long_evex_45
    jmp .Lmemmem_long_evex_32
.Lmemmem_long_evex_46:
    mov rsi, qword ptr [rdx+rcx-0x8]
    cmp rsi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_long_evex_34
    mov esi, 0x8
    test r11b, r11b
    jne .Lmemmem_long_evex_11
    .balign 64
.Lmemmem_long_evex_47:
    mov r8, qword ptr [rdx+rsi]
    cmp r8, qword ptr [rax+rsi]
    jne .Lmemmem_long_evex_34
    add rsi, 0x8
    cmp rsi, r10
    jb .Lmemmem_long_evex_47
    jmp .Lmemmem_long_evex_11
.size memmem_long_evex, . - memmem_long_evex

.balign 64, 0xcc
.type strstr_scan_evex, @function
strstr_scan_evex:
    push rbx
    movzx r10d, byte ptr [rsi]
    test r10b, r10b
    je .Lstrstr_scan_evex_9
    movzx r9d, byte ptr [rsi+0x1]
    test r9b, r9b
    je .Lstrstr_scan_evex_10
    vpbroadcastb ymm17, r10d
    vpbroadcastb ymm16, r9d
    xor ebx, ebx
    mov r11, rdi
    cmp byte ptr [rsi+0x2], 0x0
    jne .Lstrstr_scan_evex_13
    vpbroadcastb xmm4, r10d
    vpbroadcastb xmm3, r9d
    .balign 16
.Lstrstr_scan_evex_0:
    mov rsi, rdi
    and rsi, 0xfffffffffffff000
    lea rdx, [rsi+0x1000]
    lea rcx, [rsi+0xfbf]
    lea rax, [rsi+0xfdf]
    cmp rdi, rcx
    ja .Lstrstr_scan_evex_2
    .balign 64
.Lstrstr_scan_evex_1:
    vmovdqu64 ymm20, ymmword ptr [rdi]
    vmovdqu64 ymm19, ymmword ptr [rdi+0x20]
    vpxord ymm18, ymm16, ymmword ptr [rdi+0x1]
    vpternlogd ymm18, ymm17, ymm20, 0xf6
    vpminub ymm20, ymm20, ymm18
    vpxord ymm18, ymm16, ymmword ptr [rdi+0x21]
    vpternlogd ymm18, ymm17, ymm19, 0xf6
    vpminub ymm19, ymm19, ymm18
    vpminub ymm18, ymm20, ymm19
    vptestnmb k0, ymm18, ymm18
    kortestd k0, k0
    jne .Lstrstr_scan_evex_21
    add rdi, 0x40
    cmp rdi, rcx
    jbe .Lstrstr_scan_evex_1
.Lstrstr_scan_evex_2:
    cmp rdi, rax
    ja .Lstrstr_scan_evex_4
    .balign 64
.Lstrstr_scan_evex_3:
    vmovdqu64 ymm19, ymmword ptr [rdi]
    vpxord ymm18, ymm16, ymmword ptr [rdi+0x1]
    vpternlogd ymm18, ymm17, ymm19, 0xf6
    vpminub ymm18, ymm19, ymm18
    vptestnmb k0, ymm18, ymm18
    kortestd k0, k0
    jne .Lstrstr_scan_evex_22
    add rdi, 0x20
    cmp rdi, rax
    jbe .Lstrstr_scan_evex_3
.Lstrstr_scan_evex_4:
    lea rax, [rsi+0xfef]
    cmp rdi, rax
    ja .Lstrstr_scan_evex_6
    .balign 64
.Lstrstr_scan_evex_5:
    vmovdqu xmm2, xmmword ptr [rdi]
    vpxor xmm1, xmm3, xmmword ptr [rdi+0x1]
    vmovdqa xmm0, xmm4
    vpternlogd xmm0, xmm2, xmm1, 0xbe
    vpminub xmm0, xmm2, xmm0
    vptestnmb k0, xmm0, xmm0
    kortestw k0, k0
    jne .Lstrstr_scan_evex_23
    add rdi, 0x10
    cmp rdi, rax
    jbe .Lstrstr_scan_evex_5
.Lstrstr_scan_evex_6:
    cmp rdi, rdx
    jae .Lstrstr_scan_evex_0
    .balign 64
.Lstrstr_scan_evex_7:
    cmp byte ptr [rdi], 0x0
    jne .Lstrstr_scan_evex_24
.Lstrstr_scan_evex_8:
    xor eax, eax
    pop rbx
    ret
.Lstrstr_scan_evex_9:
    mov rax, rdi
    pop rbx
    ret
.Lstrstr_scan_evex_10:
    mov eax, edi
    and eax, 0xfff
    cmp eax, 0xfe0
    ja .Lstrstr_scan_evex_26
    vmovdqu64 ymm17, ymmword ptr [rdi]
    vpbroadcastb ymm16, r10d
    vpcmpeqb k0, ymm17, ymm16
    kmovd ecx, k0
    vptestnmb k0, ymm17, ymm17
    kmovd eax, k0
    or ecx, eax
    je .Lstrstr_scan_evex_27
.Lstrstr_scan_evex_11:
    tzcnt eax, ecx
    lea rcx, [rdi+rax]
.Lstrstr_scan_evex_12:
    xor eax, eax
    cmp byte ptr [rcx], 0x0
    cmovne rax, rcx
    pop rbx
    ret
    .balign 32
.Lstrstr_scan_evex_13:
    mov eax, r11d
    and eax, 0xfff
    cmp eax, 0xfdf
    ja .Lstrstr_scan_evex_28
    vmovdqu64 ymm19, ymmword ptr [r11]
    vpxord ymm18, ymm16, ymmword ptr [r11+0x1]
    vpternlogd ymm18, ymm17, ymm19, 0xf6
    vpminub ymm18, ymm19, ymm18
    vptestnmb k0, ymm18, ymm18
    kmovd r8d, k0
    test r8d, r8d
    je .Lstrstr_scan_evex_19
    .balign 64
.Lstrstr_scan_evex_14:
    tzcnt eax, r8d
    lea rax, [r11+rax]
    cmp byte ptr [rax], 0x0
    je .Lstrstr_scan_evex_8
    movzx ecx, byte ptr [rsi+0x2]
    test cl, cl
    je .Lstrstr_scan_evex_34
    cmp cl, byte ptr [rax+0x2]
    jne .Lstrstr_scan_evex_18
    mov ecx, 0x3
    jmp .Lstrstr_scan_evex_16
    .balign 16
.Lstrstr_scan_evex_15:
    movzx edx, byte ptr [rsi+rcx]
    cmp dl, byte ptr [rax+rcx]
    jne .Lstrstr_scan_evex_17
    inc rcx
.Lstrstr_scan_evex_16:
    cmp byte ptr [rsi+rcx], 0x0
    jne .Lstrstr_scan_evex_15
.Lstrstr_scan_evex_17:
    cmp byte ptr [rsi+rcx], 0x0
    je .Lstrstr_scan_evex_34
    lea rbx, [rbx+rcx]
    cmp byte ptr [rax+rcx], 0x0
    je .Lstrstr_scan_evex_8
.Lstrstr_scan_evex_18:
    blsr r8d, r8d
    add rbx, 0x8
    test r8d, r8d
    jne .Lstrstr_scan_evex_14
.Lstrstr_scan_evex_19:
    add r11, 0x20
    mov rcx, r11
    sub rcx, rdi
    lea rax, [rcx+0x40]
    cmp rcx, 0x100
    jae .Lstrstr_scan_evex_20
    cmp rbx, rax
    jbe .Lstrstr_scan_evex_13
.Lstrstr_scan_evex_20:
    mov rdi, r11
    pop rbx
    jmp strstr_long_evex
.Lstrstr_scan_evex_21:
    vptestnmb k0, ymm20, ymm20
    kmovd eax, k0
    test eax, eax
    je .Lstrstr_scan_evex_35
    tzcnt eax, eax
    lea rcx, [rdi+rax]
    jmp .Lstrstr_scan_evex_12
.Lstrstr_scan_evex_22:
    kmovd ecx, k0
    jmp .Lstrstr_scan_evex_11
.Lstrstr_scan_evex_23:
    kmovw ecx, k0
    jmp .Lstrstr_scan_evex_11
.Lstrstr_scan_evex_24:
    cmp r10b, byte ptr [rdi]
    jne .Lstrstr_scan_evex_25
    cmp r9b, byte ptr [rdi+0x1]
    je .Lstrstr_scan_evex_9
.Lstrstr_scan_evex_25:
    inc rdi
    cmp rdi, rdx
    jb .Lstrstr_scan_evex_7
    jmp .Lstrstr_scan_evex_0
.Lstrstr_scan_evex_26:
    mov esi, r10d
    pop rbx
    jmp strstr_chr
.Lstrstr_scan_evex_27:
    add rdi, 0x20
    jmp .Lstrstr_scan_evex_26
.Lstrstr_scan_evex_28:
    mov eax, r11d
    and eax, 0xfff
    cmp eax, 0xfdf
    jbe .Lstrstr_scan_evex_13
    cmp byte ptr [r11], 0x0
    je .Lstrstr_scan_evex_8
    cmp r10b, byte ptr [r11]
    jne .Lstrstr_scan_evex_32
    cmp r9b, byte ptr [r11+0x1]
    jne .Lstrstr_scan_evex_32
    movzx eax, byte ptr [rsi+0x2]
    mov ecx, 0x1
    test al, al
    je .Lstrstr_scan_evex_36
    cmp al, byte ptr [r11+0x2]
    jne .Lstrstr_scan_evex_37
    mov eax, 0x3
    jmp .Lstrstr_scan_evex_30
    .balign 64
.Lstrstr_scan_evex_29:
    movzx ecx, byte ptr [rsi+rax]
    cmp cl, byte ptr [r11+rax]
    jne .Lstrstr_scan_evex_31
    inc rax
.Lstrstr_scan_evex_30:
    cmp byte ptr [rsi+rax], 0x0
    jne .Lstrstr_scan_evex_29
.Lstrstr_scan_evex_31:
    mov ecx, 0x1
    cmp byte ptr [rsi+rax], 0x0
    je .Lstrstr_scan_evex_36
    mov ecx, 0xffffffff
    cmp byte ptr [r11+rax], 0x0
    je .Lstrstr_scan_evex_36
    lea rax, [rbx+rax]
    lea rbx, [rax+0x8]
    .balign 64
.Lstrstr_scan_evex_32:
    inc r11
    mov rcx, r11
    sub rcx, rdi
    lea rax, [rcx+0x40]
    cmp rcx, 0x100
    jae .Lstrstr_scan_evex_33
    cmp rbx, rax
    jbe .Lstrstr_scan_evex_28
.Lstrstr_scan_evex_33:
    mov rdi, r11
    pop rbx
    jmp strstr_long_evex
.Lstrstr_scan_evex_34:
    pop rbx
    ret
.Lstrstr_scan_evex_35:
    vptestnmb k0, ymm19, ymm19
    kmovd eax, k0
    tzcnt eax, eax
    lea rcx, [rdi+rax+0x20]
    jmp .Lstrstr_scan_evex_12
.Lstrstr_scan_evex_36:
    xor eax, eax
    cmp ecx, 0x0
    cmovg rax, r11
    pop rbx
    ret
.Lstrstr_scan_evex_37:
    add rbx, 0x8
    jmp .Lstrstr_scan_evex_32
.size strstr_scan_evex, . - strstr_scan_evex

.balign 64, 0xcc
.type strstr_long_evex, @function
strstr_long_evex:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    sub rsp, 0x28
    mov r9, rdi
    mov r15, rsi
    mov rdi, r15
    call qword ptr [rip + .Lslot_strlen]
    mov r14, rax
    cmp r14, 0x800
    jb .Lstrstr_long_evex_0
    mov rdx, r15
    mov rcx, r14
    mov r8d, 0x1
    mov rsi, r9
    mov rdi, r9
    call two_way
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_evex_0:
    mov eax, 0xff
    cmp r14, 0xff
    cmovb rax, r14
    lea r12, [rax-0x1]
    movzx edx, byte ptr [r15+r12]
    lea rax, [rip + .Lbyte_rank]
    movzx ecx, byte ptr [rdx+rax]
    movzx ebp, byte ptr [r15]
    lea rax, [rip + .Lbyte_rank]
    movzx ebx, byte ptr [rbp+rax+0x0]
    mov r11d, ecx
    cmp ecx, ebx
    cmovl r11d, ebx
    mov r10, r12
    xor eax, eax
    cmp ecx, ebx
    cmovl r10, rax
    cmovl ebx, ecx
    cmovl ebp, edx
    mov r8d, 0x0
    cmovl r8, r12
    mov eax, 0x1
    cmp r12, 0x1
    jbe .Lstrstr_long_evex_3
    .balign 64
.Lstrstr_long_evex_1:
    movzx edi, byte ptr [r15+rax]
    lea rcx, [rip + .Lbyte_rank]
    movzx esi, byte ptr [rdi+rcx]
    movzx edx, bl
    cmp dil, bpl
    setne cl
    cmp esi, edx
    jge .Lstrstr_long_evex_7
    test cl, cl
    cmovne r11d, ebx
    test cl, cl
    cmovne r10, r8
    mov ebx, esi
    mov ebp, edi
    mov r8, rax
    .balign 64
.Lstrstr_long_evex_2:
    inc rax
    cmp rax, r12
    jb .Lstrstr_long_evex_1
.Lstrstr_long_evex_3:
    shl r10, 0x8
    mov qword ptr [rsp+0x10], r8
    mov rax, qword ptr [rsp+0x10]
    or rax, r10
    mov qword ptr [rsp+0x10], rax
    lea rax, [r14-0x1]
    mov qword ptr [rsp+0x18], rax
    mov r8d, 0x100
    mov rdi, r9
    jmp .Lstrstr_long_evex_6
    .balign 64
.Lstrstr_long_evex_4:
    cmp rax, 0x1
    je .Lstrstr_long_evex_8
    test r13, r13
    je .Lstrstr_long_evex_9
    add rax, 0xfffffffffffffffe
    mov qword ptr [rsp+0x8], rax
    mov eax, r13d
    and eax, 0xfff
    mov ebx, 0x1000
    sub rbx, rax
    mov rax, qword ptr [rsp+0x18]
    lea r12, [rbx+rax]
    mov rdi, r13
    mov rsi, r12
    call qword ptr [rip + .Lslot_strnlen]
    mov rbp, rax
    cmp rbp, r14
    jb .Lstrstr_long_evex_5
    mov rdx, r15
    mov rcx, r14
    mov rsi, rbp
    call memmem_scan_evex
    test rax, rax
    jne .Lstrstr_long_evex_10
.Lstrstr_long_evex_5:
    cmp rbp, r12
    jb .Lstrstr_long_evex_11
    mov rax, qword ptr [rsp+0x8]
    lea r8, [rax+rbx]
    lea rdi, [r13+rbx+0x0]
.Lstrstr_long_evex_6:
    mov rsi, r15
    mov rdx, r14
    mov rcx, qword ptr [rsp+0x10]
    lea r9, [rsp]
    call strstr_page_scan_evex
    mov r13, qword ptr [rsp]
    test rax, rax
    jne .Lstrstr_long_evex_4
    mov rax, r13
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_evex_7:
    movzx edx, r11b
    cmp esi, edx
    setl dl
    and dl, cl
    test dl, dl
    cmovne r11d, esi
    test dl, dl
    cmovne r10, rax
    jmp .Lstrstr_long_evex_2
.Lstrstr_long_evex_8:
    test r13, r13
    je .Lstrstr_long_evex_12
    mov rdi, r13
    mov rdx, r15
    mov rcx, r14
    mov r8d, 0x1
    mov rsi, r13
    call two_way
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_evex_9:
    xor eax, eax
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_evex_10:
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_evex_11:
    xor eax, eax
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_evex_12:
    xor eax, eax
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.size strstr_long_evex, . - strstr_long_evex

.balign 64, 0xcc
.type strstr_page_scan_evex, @function
strstr_page_scan_evex:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    mov qword ptr [rsp-0x28], rdi
    mov qword ptr [rsp-0x20], r8
    mov qword ptr [rsp-0x10], r9
    mov rax, rcx
    shr rax, 0x8
    and ecx, 0xff
    vpbroadcastb ymm20, byte ptr [rsi+rcx]
    vpbroadcastb ymm19, byte ptr [rsi+rax]
    mov rdi, qword ptr [rsp-0x28]
    and rdi, 0xfffffffffffff000
    lea r8, [rdi+0x1000]
    lea rdi, [rdx+0x40]
    neg rdi
    lea rdi, [r8+rdi]
    mov qword ptr [rsp-0x18], rdi
    lea rdi, [rdx+0x20]
    neg rdi
    lea rdi, [r8+rdi]
    mov qword ptr [rsp-0x8], rdi
    cmp rdx, 0x8
    setbe r10b
    cmp rdx, 0x10
    setbe r9b
    lea r8, [rdx-0x8]
    cmp rdx, 0x4
    setae dil
    lea r11, [rdx+0x8]
    mov qword ptr [rsp-0x30], r11
    mov rbx, qword ptr [rsp-0x28]
    mov r11, qword ptr [rsp-0x18]
    cmp rbx, r11
    ja .Lstrstr_page_scan_evex_2
    mov r11, qword ptr [rsp-0x28]
    lea r11, [r11+rcx]
    mov rcx, qword ptr [rsp-0x28]
    lea r14, [rcx+rax]
    mov rcx, qword ptr [rsp-0x28]
    xor r15d, r15d
    .balign 64
.Lstrstr_page_scan_evex_0:
    vpxord ymm16, ymm19, ymmword ptr [r14]
    vpternlogd ymm16, ymm20, ymmword ptr [r11], 0xf6
    vpminub ymm18, ymm16, ymmword ptr [rcx]
    vpxord ymm16, ymm19, ymmword ptr [r14+0x20]
    vpternlogd ymm16, ymm20, ymmword ptr [r11+0x20], 0xf6
    vpminub ymm17, ymm16, ymmword ptr [rcx+0x20]
    vpminub ymm16, ymm18, ymm17
    vptestnmb k0, ymm16, ymm16
    kortestd k0, k0
    jne .Lstrstr_page_scan_evex_7
.Lstrstr_page_scan_evex_1:
    add rcx, 0x40
    mov rax, qword ptr [rsp-0x18]
    cmp rcx, rax
    ja .Lstrstr_page_scan_evex_14
    add r11, 0x40
    add r14, 0x40
    jmp .Lstrstr_page_scan_evex_0
.Lstrstr_page_scan_evex_2:
    mov r11, qword ptr [rsp-0x28]
    lea rax, [r11+rax]
    mov r11, qword ptr [rsp-0x28]
    lea r14, [r11+rcx]
    xor r15d, r15d
    mov rcx, qword ptr [rsp-0x28]
    .balign 64
.Lstrstr_page_scan_evex_3:
    mov r11, qword ptr [rsp-0x8]
    cmp rcx, r11
    ja .Lstrstr_page_scan_evex_15
    vpxord ymm16, ymm19, ymmword ptr [rax]
    vpternlogd ymm16, ymm20, ymmword ptr [r14], 0xf6
    vpminub ymm16, ymm16, ymmword ptr [rcx]
    vptestnmb k0, ymm16, ymm16
    kmovd r13d, k0
    test r13d, r13d
    je .Lstrstr_page_scan_evex_6
    .balign 64
.Lstrstr_page_scan_evex_4:
    tzcnt r12d, r13d
    cmp byte ptr [rcx+r12], 0x0
    je .Lstrstr_page_scan_evex_16
    test r10b, r10b
    je .Lstrstr_page_scan_evex_18
    test dil, dil
    je .Lstrstr_page_scan_evex_19
    mov r11d, dword ptr [rsi]
    cmp r11d, dword ptr [rcx+r12]
    jne .Lstrstr_page_scan_evex_5
    mov ebx, dword ptr [rsi+rdx-0x4]
    lea r11, [rcx+r12]
    cmp ebx, dword ptr [r11+rdx-0x4]
    je .Lstrstr_page_scan_evex_20
    .balign 64
.Lstrstr_page_scan_evex_5:
    mov r11, qword ptr [rsp-0x30]
    lea r15, [r15+r11]
    blsr r13d, r13d
    test r13d, r13d
    jne .Lstrstr_page_scan_evex_4
    lea rbx, [rcx+0x20]
    mov r11, qword ptr [rsp-0x28]
    sub rbx, r11
    mov r11, qword ptr [rsp-0x20]
    lea r11, [r11+rbx]
    cmp r15, r11
    ja .Lstrstr_page_scan_evex_21
.Lstrstr_page_scan_evex_6:
    add rax, 0x20
    add r14, 0x20
    add rcx, 0x20
    jmp .Lstrstr_page_scan_evex_3
.Lstrstr_page_scan_evex_7:
    vptestnmb k0, ymm18, ymm18
    kmovd r13d, k0
    vptestnmb k0, ymm17, ymm17
    kmovd eax, k0
    mov qword ptr [rsp-0x38], rax
    test r13d, r13d
    je .Lstrstr_page_scan_evex_10
    .balign 64
.Lstrstr_page_scan_evex_8:
    tzcnt r12d, r13d
    cmp byte ptr [rcx+r12], 0x0
    je .Lstrstr_page_scan_evex_22
    test r10b, r10b
    je .Lstrstr_page_scan_evex_24
    test dil, dil
    je .Lstrstr_page_scan_evex_25
    mov eax, dword ptr [rsi]
    cmp eax, dword ptr [rcx+r12]
    jne .Lstrstr_page_scan_evex_9
    mov ebx, dword ptr [rsi+rdx-0x4]
    lea rax, [rcx+r12]
    cmp ebx, dword ptr [rax+rdx-0x4]
    je .Lstrstr_page_scan_evex_26
    .balign 64
.Lstrstr_page_scan_evex_9:
    blsr r13d, r13d
    mov rax, qword ptr [rsp-0x30]
    lea r15, [r15+rax]
    test r13d, r13d
    jne .Lstrstr_page_scan_evex_8
.Lstrstr_page_scan_evex_10:
    mov rax, qword ptr [rsp-0x38]
    test eax, eax
    je .Lstrstr_page_scan_evex_13
    mov rax, qword ptr [rsp-0x38]
    .balign 64
.Lstrstr_page_scan_evex_11:
    tzcnt r13d, eax
    cmp byte ptr [rcx+r13+0x20], 0x0
    je .Lstrstr_page_scan_evex_27
    test r10b, r10b
    je .Lstrstr_page_scan_evex_29
    test dil, dil
    je .Lstrstr_page_scan_evex_30
    mov ebx, dword ptr [rsi]
    cmp ebx, dword ptr [rcx+r13+0x20]
    jne .Lstrstr_page_scan_evex_12
    mov ebp, dword ptr [rsi+rdx-0x4]
    lea rbx, [rcx+r13]
    cmp ebp, dword ptr [rbx+rdx+0x1c]
    je .Lstrstr_page_scan_evex_31
    .balign 64
.Lstrstr_page_scan_evex_12:
    blsr eax, eax
    mov rbx, qword ptr [rsp-0x30]
    lea r15, [r15+rbx]
    test eax, eax
    jne .Lstrstr_page_scan_evex_11
.Lstrstr_page_scan_evex_13:
    lea rbx, [rcx+0x40]
    mov rax, qword ptr [rsp-0x28]
    sub rbx, rax
    mov rax, qword ptr [rsp-0x20]
    lea rax, [rax+rbx]
    cmp r15, rax
    jbe .Lstrstr_page_scan_evex_1
    add rcx, 0x40
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    mov eax, 0x1
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_evex_14:
    lea rax, [r14+0x40]
    lea r14, [r11+0x40]
    jmp .Lstrstr_page_scan_evex_3
.Lstrstr_page_scan_evex_15:
    mov rdx, rcx
    mov rax, qword ptr [rsp-0x28]
    sub rdx, rax
    mov rax, qword ptr [rsp-0x20]
    lea rax, [rax+rdx]
    sub rax, r15
    add rax, 0x2
    mov rdx, qword ptr [rsp-0x10]
    mov qword ptr [rdx], rcx
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_evex_16:
    xor ecx, ecx
.Lstrstr_page_scan_evex_17:
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_evex_18:
    mov r11, qword ptr [rsi]
    cmp r11, qword ptr [rcx+r12]
    jne .Lstrstr_page_scan_evex_5
    jmp .Lstrstr_page_scan_evex_32
.Lstrstr_page_scan_evex_19:
    movzx ebx, word ptr [rcx+r12]
    movzx r11d, word ptr [rsi]
    cmp bx, r11w
    jne .Lstrstr_page_scan_evex_5
    movzx r11d, byte ptr [rsi+0x2]
    cmp r11b, byte ptr [rcx+r12+0x2]
    jne .Lstrstr_page_scan_evex_5
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex_17
.Lstrstr_page_scan_evex_20:
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex_17
.Lstrstr_page_scan_evex_21:
    add rcx, 0x20
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    mov eax, 0x1
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_evex_22:
    xor ecx, ecx
.Lstrstr_page_scan_evex_23:
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_evex_24:
    mov rax, qword ptr [rsi]
    cmp rax, qword ptr [rcx+r12]
    jne .Lstrstr_page_scan_evex_9
    jmp .Lstrstr_page_scan_evex_33
.Lstrstr_page_scan_evex_25:
    movzx ebx, word ptr [rcx+r12]
    movzx eax, word ptr [rsi]
    cmp bx, ax
    jne .Lstrstr_page_scan_evex_9
    movzx eax, byte ptr [rsi+0x2]
    cmp al, byte ptr [rcx+r12+0x2]
    jne .Lstrstr_page_scan_evex_9
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex_23
.Lstrstr_page_scan_evex_26:
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex_23
.Lstrstr_page_scan_evex_27:
    xor ecx, ecx
.Lstrstr_page_scan_evex_28:
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_evex_29:
    mov rbx, qword ptr [rsi]
    cmp rbx, qword ptr [rcx+r13+0x20]
    jne .Lstrstr_page_scan_evex_12
    jmp .Lstrstr_page_scan_evex_34
.Lstrstr_page_scan_evex_30:
    movzx ebp, word ptr [rcx+r13+0x20]
    movzx ebx, word ptr [rsi]
    cmp bp, bx
    jne .Lstrstr_page_scan_evex_12
    movzx ebx, byte ptr [rsi+0x2]
    cmp bl, byte ptr [rcx+r13+0x22]
    jne .Lstrstr_page_scan_evex_12
    lea rcx, [rcx+r13+0x20]
    jmp .Lstrstr_page_scan_evex_28
.Lstrstr_page_scan_evex_31:
    lea rcx, [rcx+r13+0x20]
    jmp .Lstrstr_page_scan_evex_28
.Lstrstr_page_scan_evex_32:
    mov rbx, qword ptr [rsi+rdx-0x8]
    lea r11, [rcx+r12]
    cmp rbx, qword ptr [r11+rdx-0x8]
    jne .Lstrstr_page_scan_evex_5
    jmp .Lstrstr_page_scan_evex_35
.Lstrstr_page_scan_evex_33:
    mov rbx, qword ptr [rsi+rdx-0x8]
    lea rax, [rcx+r12]
    cmp rbx, qword ptr [rax+rdx-0x8]
    jne .Lstrstr_page_scan_evex_9
    jmp .Lstrstr_page_scan_evex_37
.Lstrstr_page_scan_evex_34:
    mov rbp, qword ptr [rsi+rdx-0x8]
    lea rbx, [rcx+r13]
    cmp rbp, qword ptr [rbx+rdx+0x18]
    jne .Lstrstr_page_scan_evex_12
    jmp .Lstrstr_page_scan_evex_39
.Lstrstr_page_scan_evex_35:
    mov r11d, 0x8
    test r9b, r9b
    jne .Lstrstr_page_scan_evex_41
    .balign 64
.Lstrstr_page_scan_evex_36:
    mov rbp, qword ptr [rsi+r11]
    lea rbx, [rcx+r12]
    cmp rbp, qword ptr [rbx+r11]
    jne .Lstrstr_page_scan_evex_5
    add r11, 0x8
    cmp r11, r8
    jb .Lstrstr_page_scan_evex_36
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex_17
.Lstrstr_page_scan_evex_37:
    mov eax, 0x8
    test r9b, r9b
    jne .Lstrstr_page_scan_evex_42
    .balign 64
.Lstrstr_page_scan_evex_38:
    mov rbp, qword ptr [rsi+rax]
    lea rbx, [rcx+r12]
    cmp rbp, qword ptr [rbx+rax]
    jne .Lstrstr_page_scan_evex_9
    add rax, 0x8
    cmp rax, r8
    jb .Lstrstr_page_scan_evex_38
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex_23
.Lstrstr_page_scan_evex_39:
    mov ebx, 0x8
    test r9b, r9b
    jne .Lstrstr_page_scan_evex_43
    .balign 64
.Lstrstr_page_scan_evex_40:
    mov r12, qword ptr [rsi+rbx]
    lea rbp, [rcx+r13]
    cmp r12, qword ptr [rbp+rbx+0x20]
    jne .Lstrstr_page_scan_evex_12
    add rbx, 0x8
    cmp rbx, r8
    jb .Lstrstr_page_scan_evex_40
    lea rcx, [rcx+r13+0x20]
    jmp .Lstrstr_page_scan_evex_28
.Lstrstr_page_scan_evex_41:
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex_17
.Lstrstr_page_scan_evex_42:
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex_23
.Lstrstr_page_scan_evex_43:
    lea rcx, [rcx+r13+0x20]
    jmp .Lstrstr_page_scan_evex_28
.size strstr_page_scan_evex, . - strstr_page_scan_evex

.balign 64, 0xcc
.type memmem_scan_evex512, @function
memmem_scan_evex512:
    push rbx
    push rbp
    push r12
    test rcx, rcx
    je .Lmemmem_scan_evex512_1
    cmp rsi, rcx
    jae .Lmemmem_scan_evex512_2
.Lmemmem_scan_evex512_0:
    xor eax, eax
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex512_1:
    mov rax, rdi
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex512_2:
    cmp rcx, 0x1
    jne .Lmemmem_scan_evex512_3
    movzx eax, byte ptr [rdx]
    mov rdx, rsi
    mov esi, eax
    pop r12
    pop rbp
    pop rbx
    jmp qword ptr [rip + .Lslot_memchr]
.Lmemmem_scan_evex512_3:
    mov rax, rsi
    sub rax, rcx
    lea r8, [rdi+rax]
    cmp rax, 0xf
    jae .Lmemmem_scan_evex512_6
    movzx r12d, byte ptr [rdx]
    movzx ebp, byte ptr [rdx+rcx-0x1]
    cmp rcx, 0x2
    jne .Lmemmem_scan_evex512_8
    cmp rdi, r8
    ja .Lmemmem_scan_evex512_0
    .balign 64
.Lmemmem_scan_evex512_4:
    cmp r12b, byte ptr [rdi]
    jne .Lmemmem_scan_evex512_5
    cmp bpl, byte ptr [rdi+0x1]
    je .Lmemmem_scan_evex512_1
.Lmemmem_scan_evex512_5:
    inc rdi
    cmp rdi, r8
    jbe .Lmemmem_scan_evex512_4
    jmp .Lmemmem_scan_evex512_0
.Lmemmem_scan_evex512_6:
    cmp rax, 0x3f
    jae .Lmemmem_scan_evex512_11
    movzx esi, byte ptr [rdx]
    cmp rax, 0x1f
    jae .Lmemmem_scan_evex512_12
    vpbroadcastb xmm2, esi
    vpbroadcastb xmm1, byte ptr [rdx+rcx-0x1]
    vpxor xmm0, xmm1, xmmword ptr [rdi+rcx-0x1]
    vpternlogd xmm0, xmm2, xmmword ptr [rdi], 0xf6
    vptestnmb k0, xmm0, xmm0
    kmovw r12d, k0
    cmp rcx, 0x2
    jne .Lmemmem_scan_evex512_13
    test r12d, r12d
    je .Lmemmem_scan_evex512_16
.Lmemmem_scan_evex512_7:
    tzcnt eax, r12d
    lea rax, [rdi+rax]
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex512_8:
    cmp rcx, 0x8
    setbe bl
    cmp rcx, 0x10
    setbe r11b
    lea r10, [rcx-0x8]
    cmp rcx, 0x4
    setae r9b
    cmp rdi, r8
    ja .Lmemmem_scan_evex512_0
    .balign 64
.Lmemmem_scan_evex512_9:
    cmp r12b, byte ptr [rdi]
    jne .Lmemmem_scan_evex512_10
    cmp bpl, byte ptr [rdi+rcx-0x1]
    jne .Lmemmem_scan_evex512_10
    test bl, bl
    je .Lmemmem_scan_evex512_17
    test r9b, r9b
    je .Lmemmem_scan_evex512_18
    mov eax, dword ptr [rdx]
    cmp eax, dword ptr [rdi]
    jne .Lmemmem_scan_evex512_10
    mov eax, dword ptr [rdx+rcx-0x4]
    cmp eax, dword ptr [rdi+rcx-0x4]
    je .Lmemmem_scan_evex512_1
    .balign 64
.Lmemmem_scan_evex512_10:
    inc rdi
    cmp rdi, r8
    jbe .Lmemmem_scan_evex512_9
    jmp .Lmemmem_scan_evex512_0
.Lmemmem_scan_evex512_11:
    cmp rcx, 0x2
    je .Lmemmem_scan_evex512_19
    pop r12
    pop rbp
    pop rbx
    jmp memmem_long_evex512
.Lmemmem_scan_evex512_12:
    vpbroadcastb ymm18, esi
    vpbroadcastb ymm17, byte ptr [rdx+rcx-0x1]
    vpxord ymm16, ymm17, ymmword ptr [rdi+rcx-0x1]
    vpternlogd ymm16, ymm18, ymmword ptr [rdi], 0xf6
    vptestnmb k0, ymm16, ymm16
    kmovd r12d, k0
    cmp rcx, 0x2
    jne .Lmemmem_scan_evex512_24
    test r12d, r12d
    jne .Lmemmem_scan_evex512_7
    lea rax, [r8-0x1f]
    vpxord ymm16, ymm17, ymmword ptr [r8-0x1e]
    vpternlogd ymm16, ymm18, ymmword ptr [rax], 0xf6
    vptestnmb k0, ymm16, ymm16
    kmovd ecx, k0
    test ecx, ecx
    je .Lmemmem_scan_evex512_0
    tzcnt ecx, ecx
    lea rax, [rax+rcx]
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex512_13:
    cmp rcx, 0x8
    setbe bpl
    cmp rcx, 0x10
    setbe bl
    lea r11, [rcx-0x8]
    cmp rcx, 0x4
    setae r10b
    test r12d, r12d
    je .Lmemmem_scan_evex512_30
    .balign 64
.Lmemmem_scan_evex512_14:
    tzcnt eax, r12d
    lea rax, [rdi+rax]
    test bpl, bpl
    je .Lmemmem_scan_evex512_33
    test r10b, r10b
    je .Lmemmem_scan_evex512_35
    mov esi, dword ptr [rdx]
    cmp esi, dword ptr [rax]
    jne .Lmemmem_scan_evex512_34
    mov esi, dword ptr [rdx+rcx-0x4]
    cmp esi, dword ptr [rax+rcx-0x4]
    jne .Lmemmem_scan_evex512_34
.Lmemmem_scan_evex512_15:
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex512_16:
    lea rax, [r8-0xf]
    vpxor xmm0, xmm1, xmmword ptr [r8-0xe]
    vpternlogd xmm0, xmm2, xmmword ptr [rax], 0xf6
    vptestnmb k0, xmm0, xmm0
    kmovw ecx, k0
    test ecx, ecx
    je .Lmemmem_scan_evex512_0
    tzcnt ecx, ecx
    lea rax, [rax+rcx]
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex512_17:
    mov rax, qword ptr [rdx]
    cmp rax, qword ptr [rdi]
    jne .Lmemmem_scan_evex512_10
    jmp .Lmemmem_scan_evex512_36
.Lmemmem_scan_evex512_18:
    movzx esi, word ptr [rdi]
    movzx eax, word ptr [rdx]
    cmp si, ax
    jne .Lmemmem_scan_evex512_10
    movzx eax, byte ptr [rdx+0x2]
    cmp al, byte ptr [rdi+0x2]
    jne .Lmemmem_scan_evex512_10
    jmp .Lmemmem_scan_evex512_1
.Lmemmem_scan_evex512_19:
    lea rcx, [r8-0x3f]
    vpbroadcastb zmm20, byte ptr [rdx]
    vpbroadcastb zmm19, byte ptr [rdx+0x1]
    lea rdx, [r8-0x7f]
    cmp rax, 0x7f
    jb .Lmemmem_scan_evex512_21
    cmp rdi, rdx
    ja .Lmemmem_scan_evex512_21
    .balign 64
.Lmemmem_scan_evex512_20:
    vpxord zmm18, zmm19, zmmword ptr [rdi+0x1]
    vpternlogd zmm18, zmm20, zmmword ptr [rdi], 0xf6
    lea rax, [rdi+0x40]
    vpxord zmm17, zmm19, zmmword ptr [rdi+0x41]
    vpternlogd zmm17, zmm20, zmmword ptr [rax], 0xf6
    vpminub zmm16, zmm18, zmm17
    vptestnmb k0, zmm16, zmm16
    kortestq k0, k0
    jne .Lmemmem_scan_evex512_37
    sub rdi, 0xffffffffffffff80
    cmp rdi, rdx
    jbe .Lmemmem_scan_evex512_20
.Lmemmem_scan_evex512_21:
    cmp rdi, rcx
    ja .Lmemmem_scan_evex512_38
    vpxord zmm16, zmm19, zmmword ptr [rdi+0x1]
    vpternlogd zmm16, zmm20, zmmword ptr [rdi], 0xf6
    vptestnmb k0, zmm16, zmm16
    kmovq rdx, k0
    test rdx, rdx
    je .Lmemmem_scan_evex512_40
.Lmemmem_scan_evex512_22:
    mov rcx, rdi
.Lmemmem_scan_evex512_23:
    tzcnt rax, rdx
    lea rax, [rcx+rax]
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex512_24:
    cmp rcx, 0x8
    setbe bpl
    cmp rcx, 0x10
    setbe bl
    lea r11, [rcx-0x8]
    cmp rcx, 0x4
    setae r10b
    test r12d, r12d
    je .Lmemmem_scan_evex512_27
    .balign 64
.Lmemmem_scan_evex512_25:
    tzcnt eax, r12d
    lea rax, [rdi+rax]
    test bpl, bpl
    je .Lmemmem_scan_evex512_41
    test r10b, r10b
    je .Lmemmem_scan_evex512_42
    mov esi, dword ptr [rdx]
    cmp esi, dword ptr [rax]
    jne .Lmemmem_scan_evex512_26
    mov esi, dword ptr [rdx+rcx-0x4]
    cmp esi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_scan_evex512_15
    .balign 16
.Lmemmem_scan_evex512_26:
    blsr r12d, r12d
    test r12d, r12d
    jne .Lmemmem_scan_evex512_25
.Lmemmem_scan_evex512_27:
    add r8, 0xffffffffffffffe1
    vpxord ymm16, ymm17, ymmword ptr [r8+rcx-0x1]
    vpternlogd ymm16, ymm18, ymmword ptr [r8], 0xf6
    vptestnmb k0, ymm16, ymm16
    kmovd esi, k0
    add rdi, 0x20
    sub rdi, r8
    mov eax, 0xffffffff
    shlx eax, eax, edi
    and esi, eax
    je .Lmemmem_scan_evex512_0
    .balign 64
.Lmemmem_scan_evex512_28:
    tzcnt eax, esi
    lea rax, [r8+rax]
    test bpl, bpl
    je .Lmemmem_scan_evex512_43
    test r10b, r10b
    je .Lmemmem_scan_evex512_44
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_scan_evex512_29
    mov edi, dword ptr [rdx+rcx-0x4]
    cmp edi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_scan_evex512_15
    .balign 16
.Lmemmem_scan_evex512_29:
    blsr esi, esi
    test esi, esi
    jne .Lmemmem_scan_evex512_28
    jmp .Lmemmem_scan_evex512_0
.Lmemmem_scan_evex512_30:
    add r8, 0xfffffffffffffff1
    vpxor xmm0, xmm1, xmmword ptr [r8+rcx-0x1]
    vpternlogd xmm0, xmm2, xmmword ptr [r8], 0xf6
    vptestnmb k0, xmm0, xmm0
    kmovw esi, k0
    add rdi, 0x10
    sub rdi, r8
    mov eax, 0xffff
    shlx eax, eax, edi
    and esi, eax
    je .Lmemmem_scan_evex512_0
    .balign 64
.Lmemmem_scan_evex512_31:
    tzcnt eax, esi
    lea rax, [r8+rax]
    test bpl, bpl
    je .Lmemmem_scan_evex512_45
    test r10b, r10b
    je .Lmemmem_scan_evex512_46
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_scan_evex512_32
    mov edi, dword ptr [rdx+rcx-0x4]
    cmp edi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_scan_evex512_15
    .balign 16
.Lmemmem_scan_evex512_32:
    blsr esi, esi
    test esi, esi
    jne .Lmemmem_scan_evex512_31
    jmp .Lmemmem_scan_evex512_0
.Lmemmem_scan_evex512_33:
    mov rsi, qword ptr [rdx]
    cmp rsi, qword ptr [rax]
    je .Lmemmem_scan_evex512_47
    .balign 16
.Lmemmem_scan_evex512_34:
    blsr r12d, r12d
    test r12d, r12d
    jne .Lmemmem_scan_evex512_14
    jmp .Lmemmem_scan_evex512_30
.Lmemmem_scan_evex512_35:
    movzx r9d, word ptr [rax]
    movzx esi, word ptr [rdx]
    cmp r9w, si
    jne .Lmemmem_scan_evex512_34
    movzx esi, byte ptr [rdx+0x2]
    cmp sil, byte ptr [rax+0x2]
    jne .Lmemmem_scan_evex512_34
    jmp .Lmemmem_scan_evex512_15
.Lmemmem_scan_evex512_36:
    mov rax, qword ptr [rdx+rcx-0x8]
    cmp rax, qword ptr [rdi+rcx-0x8]
    jne .Lmemmem_scan_evex512_10
    jmp .Lmemmem_scan_evex512_48
.Lmemmem_scan_evex512_37:
    vptestnmb k0, zmm18, zmm18
    kmovq rdx, k0
    test rdx, rdx
    jne .Lmemmem_scan_evex512_22
    jmp .Lmemmem_scan_evex512_50
.Lmemmem_scan_evex512_38:
    cmp rdi, r8
    ja .Lmemmem_scan_evex512_0
.Lmemmem_scan_evex512_39:
    vpxord zmm16, zmm19, zmmword ptr [r8-0x3e]
    vpternlogd zmm16, zmm20, zmmword ptr [rcx], 0xf6
    vptestnmb k0, zmm16, zmm16
    kmovq rdx, k0
    test rdx, rdx
    jne .Lmemmem_scan_evex512_23
    jmp .Lmemmem_scan_evex512_0
.Lmemmem_scan_evex512_40:
    lea rax, [rdi+0x40]
    cmp rax, r8
    jbe .Lmemmem_scan_evex512_39
    jmp .Lmemmem_scan_evex512_0
.Lmemmem_scan_evex512_41:
    mov rsi, qword ptr [rdx]
    cmp rsi, qword ptr [rax]
    jne .Lmemmem_scan_evex512_26
    jmp .Lmemmem_scan_evex512_51
.Lmemmem_scan_evex512_42:
    movzx r9d, word ptr [rax]
    movzx esi, word ptr [rdx]
    cmp r9w, si
    jne .Lmemmem_scan_evex512_26
    movzx esi, byte ptr [rdx+0x2]
    cmp sil, byte ptr [rax+0x2]
    jne .Lmemmem_scan_evex512_26
    jmp .Lmemmem_scan_evex512_15
.Lmemmem_scan_evex512_43:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    jne .Lmemmem_scan_evex512_29
    jmp .Lmemmem_scan_evex512_52
.Lmemmem_scan_evex512_44:
    movzx r9d, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp r9w, di
    jne .Lmemmem_scan_evex512_29
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_scan_evex512_29
    jmp .Lmemmem_scan_evex512_15
.Lmemmem_scan_evex512_45:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    jne .Lmemmem_scan_evex512_32
    jmp .Lmemmem_scan_evex512_53
.Lmemmem_scan_evex512_46:
    movzx r9d, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp r9w, di
    jne .Lmemmem_scan_evex512_32
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_scan_evex512_32
    jmp .Lmemmem_scan_evex512_15
.Lmemmem_scan_evex512_47:
    mov rsi, qword ptr [rdx+rcx-0x8]
    cmp rsi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_scan_evex512_34
    jmp .Lmemmem_scan_evex512_54
.Lmemmem_scan_evex512_48:
    mov eax, 0x8
    test r11b, r11b
    jne .Lmemmem_scan_evex512_1
    .balign 64
.Lmemmem_scan_evex512_49:
    cmp rax, r10
    jae .Lmemmem_scan_evex512_1
    mov rsi, qword ptr [rdx+rax]
    cmp rsi, qword ptr [rdi+rax]
    lea rax, [rax+0x8]
    je .Lmemmem_scan_evex512_49
    jmp .Lmemmem_scan_evex512_10
.Lmemmem_scan_evex512_50:
    vptestnmb k0, zmm17, zmm17
    kmovq rcx, k0
    tzcnt rcx, rcx
    lea rax, [rax+rcx]
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_scan_evex512_51:
    mov rsi, qword ptr [rdx+rcx-0x8]
    cmp rsi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_scan_evex512_26
    jmp .Lmemmem_scan_evex512_56
.Lmemmem_scan_evex512_52:
    mov rdi, qword ptr [rdx+rcx-0x8]
    cmp rdi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_scan_evex512_29
    jmp .Lmemmem_scan_evex512_58
.Lmemmem_scan_evex512_53:
    mov rdi, qword ptr [rdx+rcx-0x8]
    cmp rdi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_scan_evex512_32
    jmp .Lmemmem_scan_evex512_60
.Lmemmem_scan_evex512_54:
    mov esi, 0x8
    test bl, bl
    jne .Lmemmem_scan_evex512_15
    .balign 64
.Lmemmem_scan_evex512_55:
    mov r9, qword ptr [rdx+rsi]
    cmp r9, qword ptr [rax+rsi]
    jne .Lmemmem_scan_evex512_34
    add rsi, 0x8
    cmp rsi, r11
    jb .Lmemmem_scan_evex512_55
    jmp .Lmemmem_scan_evex512_15
.Lmemmem_scan_evex512_56:
    mov esi, 0x8
    test bl, bl
    jne .Lmemmem_scan_evex512_15
    .balign 64
.Lmemmem_scan_evex512_57:
    mov r9, qword ptr [rdx+rsi]
    cmp r9, qword ptr [rax+rsi]
    jne .Lmemmem_scan_evex512_26
    add rsi, 0x8
    cmp rsi, r11
    jb .Lmemmem_scan_evex512_57
    jmp .Lmemmem_scan_evex512_15
.Lmemmem_scan_evex512_58:
    mov edi, 0x8
    test bl, bl
    jne .Lmemmem_scan_evex512_15
    .balign 64
.Lmemmem_scan_evex512_59:
    mov r9, qword ptr [rdx+rdi]
    cmp r9, qword ptr [rax+rdi]
    jne .Lmemmem_scan_evex512_29
    add rdi, 0x8
    cmp rdi, r11
    jb .Lmemmem_scan_evex512_59
    jmp .Lmemmem_scan_evex512_15
.Lmemmem_scan_evex512_60:
    mov edi, 0x8
    test bl, bl
    jne .Lmemmem_scan_evex512_15
    .balign 64
.Lmemmem_scan_evex512_61:
    mov r9, qword ptr [rdx+rdi]
    cmp r9, qword ptr [rax+rdi]
    jne .Lmemmem_scan_evex512_32
    add rdi, 0x8
    cmp rdi, r11
    jb .Lmemmem_scan_evex512_61
    jmp .Lmemmem_scan_evex512_15
.size memmem_scan_evex512, . - memmem_scan_evex512

.balign 64, 0xcc
.type memmem_long_evex512, @function
memmem_long_evex512:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    mov rax, rsi
    sub rax, rcx
    lea r8, [rdi+rax]
    mov qword ptr [rsp-0x8], r8
    mov r8, qword ptr [rsp-0x8]
    add r8, 0xffffffffffffffc1
    mov qword ptr [rsp-0x30], r8
    cmp rsi, 0x100
    jb .Lmemmem_long_evex512_5
    mov esi, 0xff
    cmp rcx, 0xff
    cmovb rsi, rcx
    lea r15, [rsi-0x1]
    movzx r9d, byte ptr [rdx+r15]
    lea rsi, [rip + .Lbyte_rank]
    movzx r8d, byte ptr [r9+rsi]
    movzx r14d, byte ptr [rdx]
    lea rsi, [rip + .Lbyte_rank]
    movzx r13d, byte ptr [r14+rsi]
    mov r12d, r8d
    cmp r8d, r13d
    cmovl r12d, r13d
    mov rbp, r15
    xor esi, esi
    cmp r8d, r13d
    cmovl rbp, rsi
    cmovl r13d, r8d
    cmovl r14d, r9d
    mov ebx, 0x0
    cmovl rbx, r15
    mov esi, 0x1
    cmp r15, 0x1
    jbe .Lmemmem_long_evex512_6
    .balign 64
.Lmemmem_long_evex512_0:
    movzx r11d, byte ptr [rdx+rsi]
    lea r8, [rip + .Lbyte_rank]
    movzx r10d, byte ptr [r11+r8]
    movzx r9d, r13b
    cmp r11b, r14b
    setne r8b
    cmp r10d, r9d
    jge .Lmemmem_long_evex512_7
    test r8b, r8b
    cmovne r12d, r13d
    test r8b, r8b
    cmovne rbp, rbx
    mov r13d, r10d
    mov r14d, r11d
    mov rbx, rsi
    .balign 64
.Lmemmem_long_evex512_1:
    inc rsi
    cmp rsi, r15
    jb .Lmemmem_long_evex512_0
    mov qword ptr [rsp-0x20], rbp
    mov qword ptr [rsp-0x38], rbx
.Lmemmem_long_evex512_2:
    mov rsi, qword ptr [rsp-0x38]
    vpbroadcastb zmm20, byte ptr [rdx+rsi]
    mov rsi, qword ptr [rsp-0x20]
    vpbroadcastb zmm19, byte ptr [rdx+rsi]
    mov rsi, qword ptr [rsp-0x38]
    lea r11, [rdi+rsi]
    cmp rax, 0x7f
    jb .Lmemmem_long_evex512_8
    mov rax, qword ptr [rsp-0x8]
    lea rsi, [rax-0x7f]
    mov rax, qword ptr [rsp-0x38]
    lea rax, [rsi+rax]
    mov qword ptr [rsp-0x18], rax
    mov rax, qword ptr [rsp-0x38]
    mov qword ptr [rsp-0x28], rax
    mov rax, qword ptr [rsp-0x28]
    neg rax
    mov qword ptr [rsp-0x28], rax
    cmp rcx, 0x8
    setbe r10b
    cmp rcx, 0x10
    setbe r9b
    lea r8, [rcx-0x8]
    cmp rcx, 0x4
    setae sil
    lea rax, [rcx+0x8]
    mov qword ptr [rsp-0x40], rax
    mov rax, qword ptr [rsp-0x38]
    lea rax, [rdi+rax]
    mov qword ptr [rsp-0x10], rax
    mov rax, qword ptr [rsp-0x18]
    cmp r11, rax
    ja .Lmemmem_long_evex512_12
    mov rax, qword ptr [rsp-0x20]
    lea r14, [rdi+rax]
    xor r15d, r15d
    .balign 64
.Lmemmem_long_evex512_3:
    vpxord zmm18, zmm19, zmmword ptr [r14]
    vpternlogd zmm18, zmm20, zmmword ptr [r11], 0xf6
    vpxord zmm17, zmm19, zmmword ptr [r14+0x40]
    vpternlogd zmm17, zmm20, zmmword ptr [r11+0x40], 0xf6
    vpminub zmm16, zmm18, zmm17
    vptestnmb k0, zmm16, zmm16
    kortestq k0, k0
    jne .Lmemmem_long_evex512_13
    .balign 64
.Lmemmem_long_evex512_4:
    sub r11, 0xffffffffffffff80
    mov rax, qword ptr [rsp-0x18]
    lea rdi, [r14+0x80]
    cmp r11, rax
    ja .Lmemmem_long_evex512_9
    sub r14, 0xffffffffffffff80
    jmp .Lmemmem_long_evex512_3
.Lmemmem_long_evex512_5:
    lea rsi, [rcx-0x1]
    mov qword ptr [rsp-0x20], rsi
    xor esi, esi
    mov qword ptr [rsp-0x38], rsi
    jmp .Lmemmem_long_evex512_2
.Lmemmem_long_evex512_6:
    mov qword ptr [rsp-0x20], rbp
    mov qword ptr [rsp-0x38], rbx
    jmp .Lmemmem_long_evex512_2
.Lmemmem_long_evex512_7:
    movzx r9d, r12b
    cmp r10d, r9d
    setl r9b
    and r9b, r8b
    test r9b, r9b
    cmovne r12d, r10d
    test r9b, r9b
    cmovne rbp, rsi
    jmp .Lmemmem_long_evex512_1
.Lmemmem_long_evex512_8:
    mov rax, qword ptr [rsp-0x20]
    lea rdi, [rdi+rax]
.Lmemmem_long_evex512_9:
    mov rax, qword ptr [rsp-0x38]
    neg rax
    lea rsi, [r11+rax]
    mov rax, qword ptr [rsp-0x30]
    cmp rsi, rax
    ja .Lmemmem_long_evex512_20
    vpxord zmm16, zmm19, zmmword ptr [rdi]
    vpternlogd zmm16, zmm20, zmmword ptr [r11], 0xf6
    vptestnmb k0, zmm16, zmm16
    kmovq rbp, k0
    cmp rcx, 0x8
    setbe bl
    cmp rcx, 0x10
    setbe r11b
    lea r10, [rcx-0x8]
    cmp rcx, 0x4
    setae r9b
    test rbp, rbp
    je .Lmemmem_long_evex512_23
    .balign 64
.Lmemmem_long_evex512_10:
    tzcnt rax, rbp
    lea rax, [rsi+rax]
    test bl, bl
    je .Lmemmem_long_evex512_24
    test r9b, r9b
    je .Lmemmem_long_evex512_26
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_long_evex512_25
    mov edi, dword ptr [rdx+rcx-0x4]
    cmp edi, dword ptr [rax+rcx-0x4]
    jne .Lmemmem_long_evex512_25
.Lmemmem_long_evex512_11:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_long_evex512_12:
    mov rax, qword ptr [rsp-0x20]
    lea rdi, [rdi+rax]
    jmp .Lmemmem_long_evex512_9
.Lmemmem_long_evex512_13:
    vptestnmb k0, zmm18, zmm18
    kmovq rbp, k0
    vptestnmb k0, zmm17, zmm17
    kmovq r13, k0
    mov rax, qword ptr [rsp-0x28]
    lea r12, [r11+rax]
    test rbp, rbp
    je .Lmemmem_long_evex512_16
    .balign 64
.Lmemmem_long_evex512_14:
    tzcnt rax, rbp
    lea rax, [r12+rax]
    test r10b, r10b
    je .Lmemmem_long_evex512_27
    test sil, sil
    je .Lmemmem_long_evex512_28
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_long_evex512_15
    mov edi, dword ptr [rdx+rcx-0x4]
    cmp edi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_long_evex512_29
    .balign 16
.Lmemmem_long_evex512_15:
    blsr rbp, rbp
    mov rax, qword ptr [rsp-0x40]
    lea r15, [r15+rax]
    test rbp, rbp
    jne .Lmemmem_long_evex512_14
    .balign 16
.Lmemmem_long_evex512_16:
    lea rbp, [r12+0x40]
    test r13, r13
    je .Lmemmem_long_evex512_19
    .balign 64
.Lmemmem_long_evex512_17:
    tzcnt rax, r13
    lea rax, [rbp+rax+0x0]
    test r10b, r10b
    je .Lmemmem_long_evex512_30
    test sil, sil
    je .Lmemmem_long_evex512_31
    mov edi, dword ptr [rdx]
    cmp edi, dword ptr [rax]
    jne .Lmemmem_long_evex512_18
    mov edi, dword ptr [rdx+rcx-0x4]
    cmp edi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_long_evex512_32
.Lmemmem_long_evex512_18:
    blsr r13, r13
    mov rax, qword ptr [rsp-0x40]
    lea r15, [r15+rax]
    test r13, r13
    jne .Lmemmem_long_evex512_17
    .balign 16
.Lmemmem_long_evex512_19:
    lea rdi, [r11+0x80]
    mov rax, qword ptr [rsp-0x10]
    sub rdi, rax
    lea rax, [rdi+0x100]
    cmp r15, rax
    jbe .Lmemmem_long_evex512_4
    lea rdi, [r12+0x80]
    mov rax, qword ptr [rsp-0x8]
    lea rsi, [rax+rcx]
    xor r8d, r8d
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    jmp two_way
.Lmemmem_long_evex512_20:
    mov rax, qword ptr [rsp-0x8]
    cmp rsi, rax
    ja .Lmemmem_long_evex512_22
.Lmemmem_long_evex512_21:
    mov rdi, qword ptr [rsp-0x30]
    mov rax, qword ptr [rsp-0x20]
    vpxord zmm16, zmm19, zmmword ptr [rdi+rax]
    mov rdi, qword ptr [rsp-0x30]
    mov rax, qword ptr [rsp-0x38]
    vpternlogd zmm16, zmm20, zmmword ptr [rdi+rax], 0xf6
    vptestnmb k0, zmm16, zmm16
    kmovq rdi, k0
    mov rax, qword ptr [rsp-0x30]
    sub rsi, rax
    mov rax, 0xffffffffffffffff
    shlx rax, rax, rsi
    and rdi, rax
    cmp rcx, 0x8
    setbe bl
    cmp rcx, 0x10
    setbe r11b
    lea r10, [rcx-0x8]
    cmp rcx, 0x4
    setae r9b
    test rdi, rdi
    jne .Lmemmem_long_evex512_33
.Lmemmem_long_evex512_22:
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lmemmem_long_evex512_23:
    add rsi, 0x40
    mov rax, qword ptr [rsp-0x8]
    cmp rsi, rax
    jbe .Lmemmem_long_evex512_21
    jmp .Lmemmem_long_evex512_22
.Lmemmem_long_evex512_24:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    je .Lmemmem_long_evex512_35
    .balign 64
.Lmemmem_long_evex512_25:
    blsr rbp, rbp
    test rbp, rbp
    jne .Lmemmem_long_evex512_10
    jmp .Lmemmem_long_evex512_23
.Lmemmem_long_evex512_26:
    movzx r8d, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp r8w, di
    jne .Lmemmem_long_evex512_25
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_long_evex512_25
    jmp .Lmemmem_long_evex512_11
.Lmemmem_long_evex512_27:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    jne .Lmemmem_long_evex512_15
    jmp .Lmemmem_long_evex512_36
.Lmemmem_long_evex512_28:
    movzx ebx, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp bx, di
    jne .Lmemmem_long_evex512_15
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_long_evex512_15
    .balign 32
.Lmemmem_long_evex512_29:
    test rax, rax
    je .Lmemmem_long_evex512_16
    jmp .Lmemmem_long_evex512_11
.Lmemmem_long_evex512_30:
    mov rdi, qword ptr [rdx]
    cmp rdi, qword ptr [rax]
    jne .Lmemmem_long_evex512_18
    jmp .Lmemmem_long_evex512_37
.Lmemmem_long_evex512_31:
    movzx ebx, word ptr [rax]
    movzx edi, word ptr [rdx]
    cmp bx, di
    jne .Lmemmem_long_evex512_18
    movzx edi, byte ptr [rdx+0x2]
    cmp dil, byte ptr [rax+0x2]
    jne .Lmemmem_long_evex512_18
    .balign 32
.Lmemmem_long_evex512_32:
    test rax, rax
    je .Lmemmem_long_evex512_19
    jmp .Lmemmem_long_evex512_11
    .balign 64
.Lmemmem_long_evex512_33:
    tzcnt rsi, rdi
    mov rax, qword ptr [rsp-0x30]
    lea rax, [rax+rsi]
    test bl, bl
    je .Lmemmem_long_evex512_38
    test r9b, r9b
    je .Lmemmem_long_evex512_39
    mov esi, dword ptr [rdx]
    cmp esi, dword ptr [rax]
    jne .Lmemmem_long_evex512_34
    mov esi, dword ptr [rdx+rcx-0x4]
    cmp esi, dword ptr [rax+rcx-0x4]
    je .Lmemmem_long_evex512_11
    .balign 16
.Lmemmem_long_evex512_34:
    blsr rdi, rdi
    test rdi, rdi
    jne .Lmemmem_long_evex512_33
    jmp .Lmemmem_long_evex512_22
.Lmemmem_long_evex512_35:
    mov rdi, qword ptr [rdx+rcx-0x8]
    cmp rdi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_long_evex512_25
    jmp .Lmemmem_long_evex512_40
.Lmemmem_long_evex512_36:
    mov rdi, qword ptr [rdx+rcx-0x8]
    cmp rdi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_long_evex512_15
    jmp .Lmemmem_long_evex512_42
.Lmemmem_long_evex512_37:
    mov rdi, qword ptr [rdx+rcx-0x8]
    cmp rdi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_long_evex512_18
    jmp .Lmemmem_long_evex512_44
.Lmemmem_long_evex512_38:
    mov rsi, qword ptr [rdx]
    cmp rsi, qword ptr [rax]
    jne .Lmemmem_long_evex512_34
    jmp .Lmemmem_long_evex512_46
.Lmemmem_long_evex512_39:
    movzx r8d, word ptr [rax]
    movzx esi, word ptr [rdx]
    cmp r8w, si
    jne .Lmemmem_long_evex512_34
    movzx esi, byte ptr [rdx+0x2]
    cmp sil, byte ptr [rax+0x2]
    jne .Lmemmem_long_evex512_34
    jmp .Lmemmem_long_evex512_11
.Lmemmem_long_evex512_40:
    mov edi, 0x8
    test r11b, r11b
    jne .Lmemmem_long_evex512_11
    .balign 64
.Lmemmem_long_evex512_41:
    mov r8, qword ptr [rdx+rdi]
    cmp r8, qword ptr [rax+rdi]
    jne .Lmemmem_long_evex512_25
    add rdi, 0x8
    cmp rdi, r10
    jb .Lmemmem_long_evex512_41
    jmp .Lmemmem_long_evex512_11
.Lmemmem_long_evex512_42:
    mov edi, 0x8
    test r9b, r9b
    jne .Lmemmem_long_evex512_29
    .balign 64
.Lmemmem_long_evex512_43:
    mov rbx, qword ptr [rdx+rdi]
    cmp rbx, qword ptr [rax+rdi]
    jne .Lmemmem_long_evex512_15
    add rdi, 0x8
    cmp rdi, r8
    jb .Lmemmem_long_evex512_43
    jmp .Lmemmem_long_evex512_29
.Lmemmem_long_evex512_44:
    mov edi, 0x8
    test r9b, r9b
    jne .Lmemmem_long_evex512_32
    .balign 64
.Lmemmem_long_evex512_45:
    mov rbx, qword ptr [rdx+rdi]
    cmp rbx, qword ptr [rax+rdi]
    jne .Lmemmem_long_evex512_18
    add rdi, 0x8
    cmp rdi, r8
    jb .Lmemmem_long_evex512_45
    jmp .Lmemmem_long_evex512_32
.Lmemmem_long_evex512_46:
    mov rsi, qword ptr [rdx+rcx-0x8]
    cmp rsi, qword ptr [rax+rcx-0x8]
    jne .Lmemmem_long_evex512_34
    mov esi, 0x8
    test r11b, r11b
    jne .Lmemmem_long_evex512_11
    .balign 64
.Lmemmem_long_evex512_47:
    mov r8, qword ptr [rdx+rsi]
    cmp r8, qword ptr [rax+rsi]
    jne .Lmemmem_long_evex512_34
    add rsi, 0x8
    cmp rsi, r10
    jb .Lmemmem_long_evex512_47
    jmp .Lmemmem_long_evex512_11
.size memmem_long_evex512, . - memmem_long_evex512

.balign 64, 0xcc
.type strstr_scan_evex512, @function
strstr_scan_evex512:
    push rbx
    movzx r10d, byte ptr [rsi]
    test r10b, r10b
    je .Lstrstr_scan_evex512_9
    movzx r9d, byte ptr [rsi+0x1]
    test r9b, r9b
    je .Lstrstr_scan_evex512_10
    vpbroadcastb zmm17, r10d
    vpbroadcastb zmm16, r9d
    xor ebx, ebx
    mov r11, rdi
    cmp byte ptr [rsi+0x2], 0x0
    jne .Lstrstr_scan_evex512_14
    vpbroadcastb xmm4, r10d
    vpbroadcastb xmm3, r9d
    .balign 16
.Lstrstr_scan_evex512_0:
    mov rsi, rdi
    and rsi, 0xfffffffffffff000
    lea rdx, [rsi+0x1000]
    lea rcx, [rsi+0xf7f]
    lea rax, [rsi+0xfbf]
    cmp rdi, rcx
    ja .Lstrstr_scan_evex512_2
    .balign 64
.Lstrstr_scan_evex512_1:
    vmovdqu64 zmm20, zmmword ptr [rdi]
    vmovdqu64 zmm19, zmmword ptr [rdi+0x40]
    vpxord zmm18, zmm16, zmmword ptr [rdi+0x1]
    vpternlogd zmm18, zmm17, zmm20, 0xf6
    vpminub zmm20, zmm20, zmm18
    vpxord zmm18, zmm16, zmmword ptr [rdi+0x41]
    vpternlogd zmm18, zmm17, zmm19, 0xf6
    vpminub zmm19, zmm19, zmm18
    vpminub zmm18, zmm20, zmm19
    vptestnmb k0, zmm18, zmm18
    kortestq k0, k0
    jne .Lstrstr_scan_evex512_22
    sub rdi, 0xffffffffffffff80
    cmp rdi, rcx
    jbe .Lstrstr_scan_evex512_1
.Lstrstr_scan_evex512_2:
    cmp rdi, rax
    ja .Lstrstr_scan_evex512_4
    .balign 64
.Lstrstr_scan_evex512_3:
    vmovdqu64 zmm19, zmmword ptr [rdi]
    vpxord zmm18, zmm16, zmmword ptr [rdi+0x1]
    vpternlogd zmm18, zmm17, zmm19, 0xf6
    vpminub zmm18, zmm19, zmm18
    vptestnmb k0, zmm18, zmm18
    kortestq k0, k0
    jne .Lstrstr_scan_evex512_23
    add rdi, 0x40
    cmp rdi, rax
    jbe .Lstrstr_scan_evex512_3
.Lstrstr_scan_evex512_4:
    lea rax, [rsi+0xfef]
    cmp rdi, rax
    ja .Lstrstr_scan_evex512_6
    .balign 64
.Lstrstr_scan_evex512_5:
    vmovdqu xmm2, xmmword ptr [rdi]
    vpxor xmm1, xmm3, xmmword ptr [rdi+0x1]
    vmovdqa xmm0, xmm4
    vpternlogd xmm0, xmm2, xmm1, 0xbe
    vpminub xmm0, xmm2, xmm0
    vptestnmb k0, xmm0, xmm0
    kortestw k0, k0
    jne .Lstrstr_scan_evex512_24
    add rdi, 0x10
    cmp rdi, rax
    jbe .Lstrstr_scan_evex512_5
.Lstrstr_scan_evex512_6:
    cmp rdi, rdx
    jae .Lstrstr_scan_evex512_0
    .balign 64
.Lstrstr_scan_evex512_7:
    cmp byte ptr [rdi], 0x0
    jne .Lstrstr_scan_evex512_25
.Lstrstr_scan_evex512_8:
    xor eax, eax
    pop rbx
    ret
.Lstrstr_scan_evex512_9:
    mov rax, rdi
    pop rbx
    ret
.Lstrstr_scan_evex512_10:
    mov eax, edi
    and eax, 0xfff
    cmp eax, 0xfc0
    ja .Lstrstr_scan_evex512_27
    vmovdqu64 zmm17, zmmword ptr [rdi]
    vpbroadcastb zmm16, r10d
    vpcmpeqb k0, zmm17, zmm16
    kmovq rcx, k0
    vptestnmb k0, zmm17, zmm17
    kmovq rax, k0
    or rcx, rax
    je .Lstrstr_scan_evex512_28
.Lstrstr_scan_evex512_11:
    tzcnt rax, rcx
.Lstrstr_scan_evex512_12:
    lea rcx, [rdi+rax]
.Lstrstr_scan_evex512_13:
    xor eax, eax
    cmp byte ptr [rcx], 0x0
    cmovne rax, rcx
    pop rbx
    ret
    .balign 16
.Lstrstr_scan_evex512_14:
    mov eax, r11d
    and eax, 0xfff
    cmp eax, 0xfbf
    ja .Lstrstr_scan_evex512_29
    vmovdqu64 zmm19, zmmword ptr [r11]
    vpxord zmm18, zmm16, zmmword ptr [r11+0x1]
    vpternlogd zmm18, zmm17, zmm19, 0xf6
    vpminub zmm18, zmm19, zmm18
    vptestnmb k0, zmm18, zmm18
    kmovq r8, k0
    test r8, r8
    je .Lstrstr_scan_evex512_20
    .balign 64
.Lstrstr_scan_evex512_15:
    tzcnt rax, r8
    lea rax, [r11+rax]
    cmp byte ptr [rax], 0x0
    je .Lstrstr_scan_evex512_8
    movzx ecx, byte ptr [rsi+0x2]
    test cl, cl
    je .Lstrstr_scan_evex512_35
    cmp cl, byte ptr [rax+0x2]
    jne .Lstrstr_scan_evex512_19
    mov ecx, 0x3
    jmp .Lstrstr_scan_evex512_17
    .balign 16
.Lstrstr_scan_evex512_16:
    movzx edx, byte ptr [rsi+rcx]
    cmp dl, byte ptr [rax+rcx]
    jne .Lstrstr_scan_evex512_18
    inc rcx
.Lstrstr_scan_evex512_17:
    cmp byte ptr [rsi+rcx], 0x0
    jne .Lstrstr_scan_evex512_16
.Lstrstr_scan_evex512_18:
    cmp byte ptr [rsi+rcx], 0x0
    je .Lstrstr_scan_evex512_35
    lea rbx, [rbx+rcx]
    cmp byte ptr [rax+rcx], 0x0
    je .Lstrstr_scan_evex512_8
.Lstrstr_scan_evex512_19:
    blsr r8, r8
    add rbx, 0x8
    test r8, r8
    jne .Lstrstr_scan_evex512_15
.Lstrstr_scan_evex512_20:
    add r11, 0x40
    mov rcx, r11
    sub rcx, rdi
    lea rax, [rcx+0x40]
    cmp rcx, 0x100
    jae .Lstrstr_scan_evex512_21
    cmp rbx, rax
    jbe .Lstrstr_scan_evex512_14
.Lstrstr_scan_evex512_21:
    mov rdi, r11
    pop rbx
    jmp strstr_long_evex512
.Lstrstr_scan_evex512_22:
    vptestnmb k0, zmm20, zmm20
    kmovq rax, k0
    test rax, rax
    je .Lstrstr_scan_evex512_36
    tzcnt rax, rax
    lea rcx, [rdi+rax]
    jmp .Lstrstr_scan_evex512_13
.Lstrstr_scan_evex512_23:
    kmovq rcx, k0
    jmp .Lstrstr_scan_evex512_11
.Lstrstr_scan_evex512_24:
    kmovw eax, k0
    tzcnt eax, eax
    jmp .Lstrstr_scan_evex512_12
.Lstrstr_scan_evex512_25:
    cmp r10b, byte ptr [rdi]
    jne .Lstrstr_scan_evex512_26
    cmp r9b, byte ptr [rdi+0x1]
    je .Lstrstr_scan_evex512_9
.Lstrstr_scan_evex512_26:
    inc rdi
    cmp rdi, rdx
    jb .Lstrstr_scan_evex512_7
    jmp .Lstrstr_scan_evex512_0
.Lstrstr_scan_evex512_27:
    mov esi, r10d
    pop rbx
    jmp strstr_chr
.Lstrstr_scan_evex512_28:
    add rdi, 0x40
    jmp .Lstrstr_scan_evex512_27
.Lstrstr_scan_evex512_29:
    mov eax, r11d
    and eax, 0xfff
    cmp eax, 0xfbf
    jbe .Lstrstr_scan_evex512_14
    cmp byte ptr [r11], 0x0
    je .Lstrstr_scan_evex512_8
    cmp r10b, byte ptr [r11]
    jne .Lstrstr_scan_evex512_33
    cmp r9b, byte ptr [r11+0x1]
    jne .Lstrstr_scan_evex512_33
    movzx eax, byte ptr [rsi+0x2]
    mov ecx, 0x1
    test al, al
    je .Lstrstr_scan_evex512_37
    cmp al, byte ptr [r11+0x2]
    jne .Lstrstr_scan_evex512_38
    mov eax, 0x3
    jmp .Lstrstr_scan_evex512_31
    .balign 16
.Lstrstr_scan_evex512_30:
    movzx ecx, byte ptr [rsi+rax]
    cmp cl, byte ptr [r11+rax]
    jne .Lstrstr_scan_evex512_32
    inc rax
.Lstrstr_scan_evex512_31:
    cmp byte ptr [rsi+rax], 0x0
    jne .Lstrstr_scan_evex512_30
.Lstrstr_scan_evex512_32:
    mov ecx, 0x1
    cmp byte ptr [rsi+rax], 0x0
    je .Lstrstr_scan_evex512_37
    mov ecx, 0xffffffff
    cmp byte ptr [r11+rax], 0x0
    je .Lstrstr_scan_evex512_37
    lea rax, [rbx+rax]
    lea rbx, [rax+0x8]
    .balign 16
.Lstrstr_scan_evex512_33:
    inc r11
    mov rcx, r11
    sub rcx, rdi
    lea rax, [rcx+0x40]
    cmp rcx, 0x100
    jae .Lstrstr_scan_evex512_34
    cmp rbx, rax
    jbe .Lstrstr_scan_evex512_29
.Lstrstr_scan_evex512_34:
    mov rdi, r11
    pop rbx
    jmp strstr_long_evex512
.Lstrstr_scan_evex512_35:
    pop rbx
    ret
.Lstrstr_scan_evex512_36:
    vptestnmb k0, zmm19, zmm19
    kmovq rax, k0
    tzcnt rax, rax
    lea rcx, [rdi+rax+0x40]
    jmp .Lstrstr_scan_evex512_13
.Lstrstr_scan_evex512_37:
    xor eax, eax
    cmp ecx, 0x0
    cmovg rax, r11
    pop rbx
    ret
.Lstrstr_scan_evex512_38:
    add rbx, 0x8
    jmp .Lstrstr_scan_evex512_33
.size strstr_scan_evex512, . - strstr_scan_evex512

.balign 64, 0xcc
.type strstr_long_evex512, @function
strstr_long_evex512:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    sub rsp, 0x28
    mov r9, rdi
    mov r15, rsi
    mov rdi, r15
    call qword ptr [rip + .Lslot_strlen]
    mov r14, rax
    cmp r14, 0x800
    jb .Lstrstr_long_evex512_0
    mov rdx, r15
    mov rcx, r14
    mov r8d, 0x1
    mov rsi, r9
    mov rdi, r9
    call two_way
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_evex512_0:
    mov eax, 0xff
    cmp r14, 0xff
    cmovb rax, r14
    lea r12, [rax-0x1]
    movzx edx, byte ptr [r15+r12]
    lea rax, [rip + .Lbyte_rank]
    movzx ecx, byte ptr [rdx+rax]
    movzx ebp, byte ptr [r15]
    lea rax, [rip + .Lbyte_rank]
    movzx ebx, byte ptr [rbp+rax+0x0]
    mov r11d, ecx
    cmp ecx, ebx
    cmovl r11d, ebx
    mov r10, r12
    xor eax, eax
    cmp ecx, ebx
    cmovl r10, rax
    cmovl ebx, ecx
    cmovl ebp, edx
    mov r8d, 0x0
    cmovl r8, r12
    mov eax, 0x1
    cmp r12, 0x1
    jbe .Lstrstr_long_evex512_3
    .balign 64
.Lstrstr_long_evex512_1:
    movzx edi, byte ptr [r15+rax]
    lea rcx, [rip + .Lbyte_rank]
    movzx esi, byte ptr [rdi+rcx]
    movzx edx, bl
    cmp dil, bpl
    setne cl
    cmp esi, edx
    jge .Lstrstr_long_evex512_7
    test cl, cl
    cmovne r11d, ebx
    test cl, cl
    cmovne r10, r8
    mov ebx, esi
    mov ebp, edi
    mov r8, rax
    .balign 64
.Lstrstr_long_evex512_2:
    inc rax
    cmp rax, r12
    jb .Lstrstr_long_evex512_1
.Lstrstr_long_evex512_3:
    shl r10, 0x8
    mov qword ptr [rsp+0x10], r8
    mov rax, qword ptr [rsp+0x10]
    or rax, r10
    mov qword ptr [rsp+0x10], rax
    lea rax, [r14-0x1]
    mov qword ptr [rsp+0x18], rax
    mov r8d, 0x100
    mov rdi, r9
    jmp .Lstrstr_long_evex512_6
    .balign 64
.Lstrstr_long_evex512_4:
    cmp rax, 0x1
    je .Lstrstr_long_evex512_8
    test r13, r13
    je .Lstrstr_long_evex512_9
    add rax, 0xfffffffffffffffe
    mov qword ptr [rsp+0x8], rax
    mov eax, r13d
    and eax, 0xfff
    mov ebx, 0x1000
    sub rbx, rax
    mov rax, qword ptr [rsp+0x18]
    lea r12, [rbx+rax]
    mov rdi, r13
    mov rsi, r12
    call qword ptr [rip + .Lslot_strnlen]
    mov rbp, rax
    cmp rbp, r14
    jb .Lstrstr_long_evex512_5
    mov rdx, r15
    mov rcx, r14
    mov rsi, rbp
    call memmem_scan_evex512
    test rax, rax
    jne .Lstrstr_long_evex512_10
.Lstrstr_long_evex512_5:
    cmp rbp, r12
    jb .Lstrstr_long_evex512_11
    mov rax, qword ptr [rsp+0x8]
    lea r8, [rax+rbx]
    lea rdi, [r13+rbx+0x0]
.Lstrstr_long_evex512_6:
    mov rsi, r15
    mov rdx, r14
    mov rcx, qword ptr [rsp+0x10]
    lea r9, [rsp]
    call strstr_page_scan_evex512
    mov r13, qword ptr [rsp]
    test rax, rax
    jne .Lstrstr_long_evex512_4
    mov rax, r13
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_evex512_7:
    movzx edx, r11b
    cmp esi, edx
    setl dl
    and dl, cl
    test dl, dl
    cmovne r11d, esi
    test dl, dl
    cmovne r10, rax
    jmp .Lstrstr_long_evex512_2
.Lstrstr_long_evex512_8:
    test r13, r13
    je .Lstrstr_long_evex512_12
    mov rdi, r13
    mov rdx, r15
    mov rcx, r14
    mov r8d, 0x1
    mov rsi, r13
    call two_way
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_evex512_9:
    xor eax, eax
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_evex512_10:
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_evex512_11:
    xor eax, eax
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_long_evex512_12:
    xor eax, eax
    add rsp, 0x28
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.size strstr_long_evex512, . - strstr_long_evex512

.balign 64, 0xcc
.type strstr_page_scan_evex512, @function
strstr_page_scan_evex512:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    mov qword ptr [rsp-0x28], rdi
    mov qword ptr [rsp-0x20], r8
    mov qword ptr [rsp-0x10], r9
    mov rax, rcx
    shr rax, 0x8
    and ecx, 0xff
    vpbroadcastb zmm20, byte ptr [rsi+rcx]
    vpbroadcastb zmm19, byte ptr [rsi+rax]
    mov rdi, qword ptr [rsp-0x28]
    and rdi, 0xfffffffffffff000
    lea r8, [rdi+0x1000]
    lea rdi, [rdx+0x80]
    neg rdi
    lea rdi, [r8+rdi]
    mov qword ptr [rsp-0x18], rdi
    lea rdi, [rdx+0x40]
    neg rdi
    lea rdi, [r8+rdi]
    mov qword ptr [rsp-0x8], rdi
    cmp rdx, 0x8
    setbe r10b
    cmp rdx, 0x10
    setbe r9b
    lea r8, [rdx-0x8]
    cmp rdx, 0x4
    setae dil
    lea r11, [rdx+0x8]
    mov qword ptr [rsp-0x30], r11
    mov rbx, qword ptr [rsp-0x28]
    mov r11, qword ptr [rsp-0x18]
    cmp rbx, r11
    ja .Lstrstr_page_scan_evex512_2
    mov r11, qword ptr [rsp-0x28]
    lea r11, [r11+rcx]
    mov rcx, qword ptr [rsp-0x28]
    lea r14, [rcx+rax]
    mov rcx, qword ptr [rsp-0x28]
    xor r15d, r15d
    .balign 64
.Lstrstr_page_scan_evex512_0:
    vpxord zmm16, zmm19, zmmword ptr [r14]
    vpternlogd zmm16, zmm20, zmmword ptr [r11], 0xf6
    vpminub zmm18, zmm16, zmmword ptr [rcx]
    vpxord zmm16, zmm19, zmmword ptr [r14+0x40]
    vpternlogd zmm16, zmm20, zmmword ptr [r11+0x40], 0xf6
    vpminub zmm17, zmm16, zmmword ptr [rcx+0x40]
    vpminub zmm16, zmm18, zmm17
    vptestnmb k0, zmm16, zmm16
    kortestq k0, k0
    jne .Lstrstr_page_scan_evex512_7
.Lstrstr_page_scan_evex512_1:
    sub rcx, 0xffffffffffffff80
    mov rax, qword ptr [rsp-0x18]
    cmp rcx, rax
    ja .Lstrstr_page_scan_evex512_14
    sub r11, 0xffffffffffffff80
    sub r14, 0xffffffffffffff80
    jmp .Lstrstr_page_scan_evex512_0
.Lstrstr_page_scan_evex512_2:
    mov r11, qword ptr [rsp-0x28]
    lea rax, [r11+rax]
    mov r11, qword ptr [rsp-0x28]
    lea r14, [r11+rcx]
    xor r15d, r15d
    mov rcx, qword ptr [rsp-0x28]
    .balign 64
.Lstrstr_page_scan_evex512_3:
    mov r11, qword ptr [rsp-0x8]
    cmp rcx, r11
    ja .Lstrstr_page_scan_evex512_15
    vpxord zmm16, zmm19, zmmword ptr [rax]
    vpternlogd zmm16, zmm20, zmmword ptr [r14], 0xf6
    vpminub zmm16, zmm16, zmmword ptr [rcx]
    vptestnmb k0, zmm16, zmm16
    kmovq r13, k0
    test r13, r13
    je .Lstrstr_page_scan_evex512_6
    .balign 64
.Lstrstr_page_scan_evex512_4:
    tzcnt r12, r13
    cmp byte ptr [rcx+r12], 0x0
    je .Lstrstr_page_scan_evex512_16
    test r10b, r10b
    je .Lstrstr_page_scan_evex512_18
    test dil, dil
    je .Lstrstr_page_scan_evex512_19
    mov r11d, dword ptr [rsi]
    cmp r11d, dword ptr [rcx+r12]
    jne .Lstrstr_page_scan_evex512_5
    mov ebx, dword ptr [rsi+rdx-0x4]
    lea r11, [rcx+r12]
    cmp ebx, dword ptr [r11+rdx-0x4]
    je .Lstrstr_page_scan_evex512_20
    .balign 64
.Lstrstr_page_scan_evex512_5:
    mov r11, qword ptr [rsp-0x30]
    lea r15, [r15+r11]
    blsr r13, r13
    test r13, r13
    jne .Lstrstr_page_scan_evex512_4
    lea rbx, [rcx+0x40]
    mov r11, qword ptr [rsp-0x28]
    sub rbx, r11
    mov r11, qword ptr [rsp-0x20]
    lea r11, [r11+rbx]
    cmp r15, r11
    ja .Lstrstr_page_scan_evex512_21
.Lstrstr_page_scan_evex512_6:
    add rax, 0x40
    add r14, 0x40
    add rcx, 0x40
    jmp .Lstrstr_page_scan_evex512_3
.Lstrstr_page_scan_evex512_7:
    vptestnmb k0, zmm18, zmm18
    kmovq r13, k0
    vptestnmb k0, zmm17, zmm17
    kmovq rax, k0
    mov qword ptr [rsp-0x38], rax
    test r13, r13
    je .Lstrstr_page_scan_evex512_10
    .balign 64
.Lstrstr_page_scan_evex512_8:
    tzcnt r12, r13
    cmp byte ptr [rcx+r12], 0x0
    je .Lstrstr_page_scan_evex512_22
    test r10b, r10b
    je .Lstrstr_page_scan_evex512_24
    test dil, dil
    je .Lstrstr_page_scan_evex512_25
    mov eax, dword ptr [rsi]
    cmp eax, dword ptr [rcx+r12]
    jne .Lstrstr_page_scan_evex512_9
    mov ebx, dword ptr [rsi+rdx-0x4]
    lea rax, [rcx+r12]
    cmp ebx, dword ptr [rax+rdx-0x4]
    je .Lstrstr_page_scan_evex512_26
    .balign 64
.Lstrstr_page_scan_evex512_9:
    blsr r13, r13
    mov rax, qword ptr [rsp-0x30]
    lea r15, [r15+rax]
    test r13, r13
    jne .Lstrstr_page_scan_evex512_8
.Lstrstr_page_scan_evex512_10:
    mov rax, qword ptr [rsp-0x38]
    test rax, rax
    je .Lstrstr_page_scan_evex512_13
    mov rax, qword ptr [rsp-0x38]
    .balign 64
.Lstrstr_page_scan_evex512_11:
    tzcnt r13, rax
    cmp byte ptr [rcx+r13+0x40], 0x0
    je .Lstrstr_page_scan_evex512_27
    test r10b, r10b
    je .Lstrstr_page_scan_evex512_29
    test dil, dil
    je .Lstrstr_page_scan_evex512_30
    mov ebx, dword ptr [rsi]
    cmp ebx, dword ptr [rcx+r13+0x40]
    jne .Lstrstr_page_scan_evex512_12
    mov ebp, dword ptr [rsi+rdx-0x4]
    lea rbx, [rcx+r13]
    cmp ebp, dword ptr [rbx+rdx+0x3c]
    je .Lstrstr_page_scan_evex512_31
    .balign 64
.Lstrstr_page_scan_evex512_12:
    blsr rax, rax
    mov rbx, qword ptr [rsp-0x30]
    lea r15, [r15+rbx]
    test rax, rax
    jne .Lstrstr_page_scan_evex512_11
.Lstrstr_page_scan_evex512_13:
    lea rbx, [rcx+0x80]
    mov rax, qword ptr [rsp-0x28]
    sub rbx, rax
    mov rax, qword ptr [rsp-0x20]
    lea rax, [rax+rbx]
    cmp r15, rax
    jbe .Lstrstr_page_scan_evex512_1
    sub rcx, 0xffffffffffffff80
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    mov eax, 0x1
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_evex512_14:
    lea rax, [r14+0x80]
    lea r14, [r11+0x80]
    jmp .Lstrstr_page_scan_evex512_3
.Lstrstr_page_scan_evex512_15:
    mov rdx, rcx
    mov rax, qword ptr [rsp-0x28]
    sub rdx, rax
    mov rax, qword ptr [rsp-0x20]
    lea rax, [rax+rdx]
    sub rax, r15
    add rax, 0x2
    mov rdx, qword ptr [rsp-0x10]
    mov qword ptr [rdx], rcx
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_evex512_16:
    xor ecx, ecx
.Lstrstr_page_scan_evex512_17:
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_evex512_18:
    mov r11, qword ptr [rsi]
    cmp r11, qword ptr [rcx+r12]
    jne .Lstrstr_page_scan_evex512_5
    jmp .Lstrstr_page_scan_evex512_32
.Lstrstr_page_scan_evex512_19:
    movzx ebx, word ptr [rcx+r12]
    movzx r11d, word ptr [rsi]
    cmp bx, r11w
    jne .Lstrstr_page_scan_evex512_5
    movzx r11d, byte ptr [rsi+0x2]
    cmp r11b, byte ptr [rcx+r12+0x2]
    jne .Lstrstr_page_scan_evex512_5
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex512_17
.Lstrstr_page_scan_evex512_20:
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex512_17
.Lstrstr_page_scan_evex512_21:
    add rcx, 0x40
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    mov eax, 0x1
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_evex512_22:
    xor ecx, ecx
.Lstrstr_page_scan_evex512_23:
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_evex512_24:
    mov rax, qword ptr [rsi]
    cmp rax, qword ptr [rcx+r12]
    jne .Lstrstr_page_scan_evex512_9
    jmp .Lstrstr_page_scan_evex512_33
.Lstrstr_page_scan_evex512_25:
    movzx ebx, word ptr [rcx+r12]
    movzx eax, word ptr [rsi]
    cmp bx, ax
    jne .Lstrstr_page_scan_evex512_9
    movzx eax, byte ptr [rsi+0x2]
    cmp al, byte ptr [rcx+r12+0x2]
    jne .Lstrstr_page_scan_evex512_9
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex512_23
.Lstrstr_page_scan_evex512_26:
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex512_23
.Lstrstr_page_scan_evex512_27:
    xor ecx, ecx
.Lstrstr_page_scan_evex512_28:
    mov rax, qword ptr [rsp-0x10]
    mov qword ptr [rax], rcx
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrstr_page_scan_evex512_29:
    mov rbx, qword ptr [rsi]
    cmp rbx, qword ptr [rcx+r13+0x40]
    jne .Lstrstr_page_scan_evex512_12
    jmp .Lstrstr_page_scan_evex512_34
.Lstrstr_page_scan_evex512_30:
    movzx ebp, word ptr [rcx+r13+0x40]
    movzx ebx, word ptr [rsi]
    cmp bp, bx
    jne .Lstrstr_page_scan_evex512_12
    movzx ebx, byte ptr [rsi+0x2]
    cmp bl, byte ptr [rcx+r13+0x42]
    jne .Lstrstr_page_scan_evex512_12
    lea rcx, [rcx+r13+0x40]
    jmp .Lstrstr_page_scan_evex512_28
.Lstrstr_page_scan_evex512_31:
    lea rcx, [rcx+r13+0x40]
    jmp .Lstrstr_page_scan_evex512_28
.Lstrstr_page_scan_evex512_32:
    mov rbx, qword ptr [rsi+rdx-0x8]
    lea r11, [rcx+r12]
    cmp rbx, qword ptr [r11+rdx-0x8]
    jne .Lstrstr_page_scan_evex512_5
    jmp .Lstrstr_page_scan_evex512_35
.Lstrstr_page_scan_evex512_33:
    mov rbx, qword ptr [rsi+rdx-0x8]
    lea rax, [rcx+r12]
    cmp rbx, qword ptr [rax+rdx-0x8]
    jne .Lstrstr_page_scan_evex512_9
    jmp .Lstrstr_page_scan_evex512_37
.Lstrstr_page_scan_evex512_34:
    mov rbp, qword ptr [rsi+rdx-0x8]
    lea rbx, [rcx+r13]
    cmp rbp, qword ptr [rbx+rdx+0x38]
    jne .Lstrstr_page_scan_evex512_12
    jmp .Lstrstr_page_scan_evex512_39
.Lstrstr_page_scan_evex512_35:
    mov r11d, 0x8
    test r9b, r9b
    jne .Lstrstr_page_scan_evex512_41
    .balign 64
.Lstrstr_page_scan_evex512_36:
    mov rbp, qword ptr [rsi+r11]
    lea rbx, [rcx+r12]
    cmp rbp, qword ptr [rbx+r11]
    jne .Lstrstr_page_scan_evex512_5
    add r11, 0x8
    cmp r11, r8
    jb .Lstrstr_page_scan_evex512_36
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex512_17
.Lstrstr_page_scan_evex512_37:
    mov eax, 0x8
    test r9b, r9b
    jne .Lstrstr_page_scan_evex512_42
    .balign 64
.Lstrstr_page_scan_evex512_38:
    mov rbp, qword ptr [rsi+rax]
    lea rbx, [rcx+r12]
    cmp rbp, qword ptr [rbx+rax]
    jne .Lstrstr_page_scan_evex512_9
    add rax, 0x8
    cmp rax, r8
    jb .Lstrstr_page_scan_evex512_38
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex512_23
.Lstrstr_page_scan_evex512_39:
    mov ebx, 0x8
    test r9b, r9b
    jne .Lstrstr_page_scan_evex512_43
    .balign 64
.Lstrstr_page_scan_evex512_40:
    mov r12, qword ptr [rsi+rbx]
    lea rbp, [rcx+r13]
    cmp r12, qword ptr [rbp+rbx+0x40]
    jne .Lstrstr_page_scan_evex512_12
    add rbx, 0x8
    cmp rbx, r8
    jb .Lstrstr_page_scan_evex512_40
    lea rcx, [rcx+r13+0x40]
    jmp .Lstrstr_page_scan_evex512_28
.Lstrstr_page_scan_evex512_41:
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex512_17
.Lstrstr_page_scan_evex512_42:
    lea rcx, [rcx+r12]
    jmp .Lstrstr_page_scan_evex512_23
.Lstrstr_page_scan_evex512_43:
    lea rcx, [rcx+r13+0x40]
    jmp .Lstrstr_page_scan_evex512_28
.size strstr_page_scan_evex512, . - strstr_page_scan_evex512

.balign 64, 0xcc
.type two_way, @function
two_way:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    sub rsp, 0x178
    mov qword ptr [rsp+0x70], rdi
    mov qword ptr [rsp+0x68], rsi
    mov r15, rdx
    mov r14, rcx
    mov r13d, r8d
    mov rdi, r15
    mov rsi, r14
    xor edx, edx
    lea rcx, [rsp]
    call maximal_suffix
    mov r12, rax
    mov rbx, qword ptr [rsp]
    mov edx, 0x1
    lea rcx, [rsp+0x8]
    call maximal_suffix
    mov rcx, qword ptr [rsp+0x8]
    cmp rax, r12
    cmova rbx, rcx
    cmova r12, rax
    lea rsi, [r15+rbx]
    mov rdx, r12
    call qword ptr [rip + .Lslot_memcmp]
    test eax, eax
    je .Ltwo_way_10
    mov rax, r14
    sub rax, r12
    lea rcx, [rax+0x1]
    cmp r12, rax
    cmova rcx, r12
    xor eax, eax
    mov qword ptr [rsp+0x58], rax
    mov qword ptr [rsp+0x50], rcx
.Ltwo_way_0:
    mov ebx, 0xff
    cmp r14, 0xff
    cmovb rbx, r14
    lea rdi, [rsp+0x78]
    mov esi, ebx
    mov edx, 0x100
    call qword ptr [rip + .Lslot_memset]
    lea rbp, [r14-0x1]
    xor eax, eax
    cmp r14, 0x3
    jbe .Ltwo_way_11
    .balign 32
.Ltwo_way_1:
    lea rdi, [rax+0x3]
    movzx esi, byte ptr [r15+rax]
    mov rdx, rbp
    sub rdx, rax
    mov ecx, 0xff
    cmp rdx, 0xff
    cmovb rcx, rdx
    mov byte ptr [rsp+rsi+0x78], cl
    lea rcx, [rax+0x1]
    movzx esi, byte ptr [r15+rcx]
    mov rdx, rbp
    sub rdx, rcx
    mov ecx, 0xff
    cmp rdx, 0xff
    cmovb rcx, rdx
    mov byte ptr [rsp+rsi+0x78], cl
    lea rcx, [rax+0x2]
    movzx esi, byte ptr [r15+rcx]
    mov rdx, rbp
    sub rdx, rcx
    mov ecx, 0xff
    cmp rdx, 0xff
    cmovb rcx, rdx
    mov byte ptr [rsp+rsi+0x78], cl
    movzx edx, byte ptr [r15+rdi]
    mov rcx, rbp
    sub rcx, rdi
    mov esi, 0xff
    cmp rcx, 0xff
    cmovb rsi, rcx
    mov byte ptr [rsp+rdx+0x78], sil
    lea rcx, [rax+0x7]
    add rax, 0x4
    cmp rcx, r14
    jb .Ltwo_way_1
.Ltwo_way_2:
    cmp rax, r14
    jae .Ltwo_way_4
    .balign 64
.Ltwo_way_3:
    movzx esi, byte ptr [r15+rax]
    mov rdx, rbp
    sub rdx, rax
    mov ecx, 0xff
    cmp rdx, 0xff
    cmovb rcx, rdx
    mov byte ptr [rsp+rsi+0x78], cl
    inc rax
    cmp rax, r14
    jb .Ltwo_way_3
.Ltwo_way_4:
    movzx r8d, byte ptr [r15]
    lea rax, [rip + .Lbyte_rank]
    movzx edi, byte ptr [r8+rax]
    xor r10d, r10d
    mov r9d, 0x1
    cmp ebx, 0x1
    jbe .Ltwo_way_12
    .balign 64
.Ltwo_way_5:
    lea rsi, [r9+0x1]
    movzx edx, byte ptr [r15+r9]
    lea rax, [rip + .Lbyte_rank]
    movzx ecx, byte ptr [rdx+rax]
    movzx eax, dil
    cmp ecx, eax
    cmovl edi, ecx
    cmovl r8d, edx
    cmovl r10, r9
    mov r9, rsi
    cmp rsi, rbx
    jb .Ltwo_way_5
    mov qword ptr [rsp+0x48], r10
.Ltwo_way_6:
    mov qword ptr [rsp+0x28], r14
    mov rax, qword ptr [rsp+0x28]
    or rax, 0x3f
    mov qword ptr [rsp+0x28], rax
    movzx eax, r8b
    mov qword ptr [rsp+0x60], rax
    xor ecx, ecx
    test r13d, r13d
    sete cl
    xor eax, eax
    mov qword ptr [rsp+0x18], rax
    xor eax, eax
    mov qword ptr [rsp+0x40], rax
    xor eax, eax
    mov qword ptr [rsp+0x38], rax
    mov qword ptr [rsp+0x20], rcx
    mov rax, qword ptr [rsp+0x68]
    mov rbx, qword ptr [rsp+0x70]
    .balign 64
.Ltwo_way_7:
    mov rdx, rax
    sub rdx, rbx
    cmp rdx, r14
    jae .Ltwo_way_13
    mov qword ptr [rsp+0x10], rax
    jmp .Ltwo_way_9
    .balign 32
.Ltwo_way_8:
    mov rdi, qword ptr [rsp+0x10]
    xor esi, esi
    mov rdx, qword ptr [rsp+0x28]
    call qword ptr [rip + .Lslot_memchr]
    mov rdx, qword ptr [rsp+0x10]
    mov rcx, qword ptr [rsp+0x28]
    lea rcx, [rdx+rcx]
    test rax, rax
    cmovne rcx, rax
    mov rdx, rcx
    sub rdx, rbx
    test rax, rax
    mov eax, 0x0
    cmovne r13d, eax
    cmp rdx, r14
    jae .Ltwo_way_18
    mov qword ptr [rsp+0x10], rcx
.Ltwo_way_9:
    test r13d, r13d
    jne .Ltwo_way_8
    xor eax, eax
    add rsp, 0x178
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Ltwo_way_10:
    mov rax, r14
    sub rax, rbx
    mov qword ptr [rsp+0x58], rax
    mov qword ptr [rsp+0x50], rbx
    jmp .Ltwo_way_0
.Ltwo_way_11:
    xor eax, eax
    jmp .Ltwo_way_2
.Ltwo_way_12:
    xor eax, eax
    mov qword ptr [rsp+0x48], rax
    jmp .Ltwo_way_6
.Ltwo_way_13:
    mov qword ptr [rsp+0x30], rax
    .balign 16
.Ltwo_way_14:
    mov rax, qword ptr [rsp+0x20]
    test eax, eax
    jne .Ltwo_way_19
.Ltwo_way_15:
    mov rdx, qword ptr [rsp+0x40]
    mov rsi, qword ptr [rsp+0x38]
    mov rcx, qword ptr [rsp+0x20]
    .balign 16
.Ltwo_way_16:
    movzx eax, byte ptr [rbx+rbp]
    movzx eax, byte ptr [rsp+rax+0x78]
    test al, al
    je .Ltwo_way_20
    lea rbx, [rbx+rax]
    xor eax, eax
    .balign 16
.Ltwo_way_17:
    mov qword ptr [rsp+0x18], rax
    mov qword ptr [rsp+0x40], rdx
    mov qword ptr [rsp+0x38], rsi
    mov qword ptr [rsp+0x20], rcx
    mov rax, qword ptr [rsp+0x30]
    jmp .Ltwo_way_7
.Ltwo_way_18:
    mov qword ptr [rsp+0x30], rcx
    jmp .Ltwo_way_14
.Ltwo_way_19:
    mov rax, qword ptr [rsp+0x18]
    test rax, rax
    jne .Ltwo_way_15
    sub rdx, rbp
    mov rax, qword ptr [rsp+0x48]
    lea rdi, [rbx+rax]
    mov rsi, qword ptr [rsp+0x60]
    call qword ptr [rip + .Lslot_memchr]
    test rax, rax
    je .Ltwo_way_23
    mov rcx, qword ptr [rsp+0x48]
    lea rcx, [rbx+rcx]
    sub rax, rcx
    mov rcx, qword ptr [rsp+0x38]
    lea rsi, [rcx+0x1]
    mov rcx, qword ptr [rsp+0x40]
    lea rdx, [rcx+rax]
    cmp rsi, 0x32
    setae r8b
    mov rcx, rsi
    shl rcx, 0x3
    cmp rdx, rcx
    setb cl
    and r8b, cl
    mov rcx, qword ptr [rsp+0x20]
    xor edi, edi
    test r8b, r8b
    cmovne ecx, edi
    lea rbx, [rbx+rax]
    jmp .Ltwo_way_16
.Ltwo_way_20:
    mov rax, qword ptr [rsp+0x18]
    mov rdi, qword ptr [rsp+0x18]
    cmp r12, rdi
    cmova rax, r12
    cmp rax, r14
    setb r8b
    jae .Ltwo_way_24
    .balign 64
.Ltwo_way_21:
    movzx edi, byte ptr [rbx+rax]
    cmp dil, byte ptr [r15+rax]
    jne .Ltwo_way_25
    inc rax
    cmp rax, r14
    setb r8b
    jb .Ltwo_way_21
    mov r8, r12
    .balign 64
.Ltwo_way_22:
    mov rax, qword ptr [rsp+0x18]
    cmp r8, rax
    jbe .Ltwo_way_26
    lea rdi, [r8-0x1]
    movzx eax, byte ptr [rbx+rdi]
    cmp al, byte ptr [r15+rdi]
    jne .Ltwo_way_26
    mov r8, rdi
    jmp .Ltwo_way_22
.Ltwo_way_23:
    xor eax, eax
    add rsp, 0x178
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Ltwo_way_24:
    mov r8, r12
    jmp .Ltwo_way_22
.Ltwo_way_25:
    test r8b, r8b
    je .Ltwo_way_27
    sub rax, r12
    lea rbx, [rbx+rax+0x1]
    xor eax, eax
    jmp .Ltwo_way_17
.Ltwo_way_26:
    mov rax, qword ptr [rsp+0x18]
    cmp r8, rax
    jbe .Ltwo_way_28
    mov rax, qword ptr [rsp+0x50]
    lea rbx, [rbx+rax]
    mov rax, qword ptr [rsp+0x58]
    jmp .Ltwo_way_17
.Ltwo_way_27:
    mov r8, r12
    jmp .Ltwo_way_22
.Ltwo_way_28:
    mov rax, rbx
    add rsp, 0x178
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.size two_way, . - two_way

.balign 64, 0xcc
.type maximal_suffix, @function
maximal_suffix:
    push rbx
    push rbp
    push r12
    test edx, edx
    setne r8b
    test edx, edx
    sete bl
    xor eax, eax
    mov ebp, 0x1
    cmp rsi, 0x2
    jb .Lmaximal_suffix_2
    mov edx, 0x2
    xor eax, eax
    mov r12d, 0x1
    mov r9d, 0x1
    mov ebp, 0x1
    .balign 64
.Lmaximal_suffix_0:
    lea r10, [rdi+rax]
    movzx r11d, byte ptr [r10+r9-0x1]
    movzx r10d, byte ptr [rdi+rdx-0x1]
    cmp r11b, r10b
    jne .Lmaximal_suffix_3
    lea r11, [r9+0x1]
    lea rdx, [r12+rbp]
    mov r10d, 0x1
    cmp r9, rbp
    cmove r11, r10
    mov r10, r12
    cmove r10, rdx
    .balign 64
.Lmaximal_suffix_1:
    lea rdx, [r10+r11]
    mov r12, r10
    mov r9, r11
    cmp rdx, rsi
    jbe .Lmaximal_suffix_0
.Lmaximal_suffix_2:
    mov qword ptr [rcx], rbp
    pop r12
    pop rbp
    pop rbx
    ret
.Lmaximal_suffix_3:
    cmp r11d, r10d
    setl bpl
    mov r9b, r8b
    and r9b, bpl
    xor r9b, 0x1
    cmp r11d, r10d
    setg r11b
    mov r10b, bl
    and r10b, r11b
    xor r10b, 0x1
    and r9b, r10b
    mov rbp, rdx
    sub rbp, rax
    lea r11, [r12+0x1]
    mov r10d, 0x1
    test r9b, r9b
    cmovne rbp, r10
    mov r10, rdx
    test r9b, r9b
    cmovne r10, r11
    test r9b, r9b
    cmovne rax, r12
    mov r11d, 0x1
    jmp .Lmaximal_suffix_1
.size maximal_suffix, . - maximal_suffix

.balign 64, 0xcc
.type strstr_chr, @function
strstr_chr:
    mov r8, rdi
    mov edx, esi
    mov rsi, r8
    call qword ptr [rip + .Lslot_strcspn_1]
    lea rcx, [r8+rax]
    xor eax, eax
    cmp byte ptr [rcx], 0x0
    cmovne rax, rcx
    ret
.size strstr_chr, . - strstr_chr

.pushsection .rodata.str_search, "a", @progbits

.balign 16
.Lbyte_rank:
    .byte 55, 52, 51, 50, 49, 48, 47, 46, 45, 103, 242, 66, 67, 229, 44, 43
    .byte 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 56, 32, 31, 30, 29, 28
    .byte 255, 148, 164, 149, 136, 160, 155, 173, 221, 222, 134, 122, 232, 202, 215, 224
    .byte 208, 220, 204, 187, 183, 179, 177, 168, 178, 200, 226, 195, 154, 184, 174, 126
    .byte 120, 191, 157, 194, 170, 189, 162, 161, 150, 193, 142, 137, 171, 176, 185, 167
    .byte 186, 112, 175, 192, 188, 156, 140, 143, 123, 133, 128, 147, 138, 146, 114, 223
    .byte 151, 249, 216, 238, 236, 253, 227, 218, 230, 247, 135, 180, 241, 233, 246, 244
    .byte 231, 139, 245, 243, 251, 235, 201, 196, 240, 214, 152, 182, 205, 181, 127, 27
    .byte 212, 211, 210, 213, 228, 197, 169, 159, 131, 172, 105, 80, 98, 96, 97, 81
    .byte 207, 145, 116, 115, 144, 130, 153, 121, 107, 132, 109, 110, 124, 111, 82, 108
    .byte 118, 141, 113, 129, 119, 125, 165, 117, 92, 106, 83, 72, 99, 93, 65, 79
    .byte 166, 237, 163, 199, 190, 225, 209, 203, 198, 217, 219, 206, 234, 248, 158, 239
    .byte 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255
    .byte 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255
    .byte 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255
    .byte 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255
.popsection

.subsection 233
.balign 64, 0xcc
.globl str_memmem
.type str_memmem, @function
str_memmem:
    jmp qword ptr [rip + .Lslot_memmem]
.size str_memmem, . - str_memmem

.balign 64, 0xcc
.globl str_strstr
.type str_strstr, @function
str_strstr:
    jmp qword ptr [rip + .Lslot_strstr]
.size str_strstr, . - str_strstr

.pushsection .data.str_search, "aw", @progbits
.balign 8
.Lslot_memmem:
    .quad memmem_scan_sse2
.Lslot_strstr:
    .quad strstr_scan_sse2
.popsection

.pushsection .data.rel.ro.str_search, "aw", @progbits
.balign 8
.Lmemmem_entries:
    .quad memmem_scan_sse2, memmem_scan_sse2, memmem_scan_avx2, memmem_scan_avx2, memmem_scan_evex, memmem_scan_evex, memmem_scan_evex512
.Lstrstr_entries:
    .quad strstr_scan_sse2, strstr_scan_sse2, strstr_scan_avx2, strstr_scan_avx2, strstr_scan_evex, strstr_scan_evex, strstr_scan_evex512
.popsection
