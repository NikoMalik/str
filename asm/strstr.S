.subsection 229
.balign 64, 0xcc
.space 32, 0xcc
.type two_way, @function
two_way:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    sub rsp, 288
    mov qword ptr [rsp + 24], rdi
    mov qword ptr [rsp + 16], rsi
    mov r12, rdx
    mov rbp, rcx
    mov ebx, r8d
    xor r13d, r13d
    mov r14d, 1
    cmp rbp, 2
    jb .Ltwo_way_2
    mov eax, 2
    xor r8d, r8d
    mov r13d, 1
    mov ecx, 1
    mov r14d, 1
    .balign 16
.Ltwo_way_0:
    lea rdx, [r12 + r8]
    movzx edi, byte ptr [rdx + rcx - 1]
    movzx esi, byte ptr [r12 + rax - 1]
    cmp dil, sil
    jne .Ltwo_way_5
    lea rdx, [rcx + 1]
    lea rax, [r13 + r14 + 0]
    mov esi, 1
    cmp rcx, r14
    cmove rdx, rsi
    mov rcx, r13
    cmove rcx, rax
    mov r13, r8
    .balign 16
.Ltwo_way_1:
    lea rax, [rcx + rdx]
    cmp rax, rbp
    ja .Ltwo_way_2
    mov r8, r13
    mov r13, rcx
    mov rcx, rdx
    jmp .Ltwo_way_0
.Ltwo_way_2:
    xor eax, eax
    xor r9d, r9d
    mov r8d, 1
    cmp rbp, 2
    jb .Ltwo_way_6
    mov eax, 2
    xor r10d, r10d
    mov r9d, 1
    mov ecx, 1
    mov r8d, 1
    .balign 32
.Ltwo_way_3:
    lea rdx, [r12 + r10]
    movzx edi, byte ptr [rdx + rcx - 1]
    movzx esi, byte ptr [r12 + rax - 1]
    cmp dil, sil
    jne .Ltwo_way_15
    lea rdx, [rcx + 1]
    lea rax, [r9 + r8]
    mov esi, 1
    cmp rcx, r8
    cmove rdx, rsi
    mov rcx, r9
    cmove rcx, rax
    mov r9, r10
    .balign 32
.Ltwo_way_4:
    lea rax, [rcx + rdx]
    cmp rax, rbp
    ja .Ltwo_way_16
    mov r10, r9
    mov r9, rcx
    mov rcx, rdx
    jmp .Ltwo_way_3
.Ltwo_way_5:
    mov rdx, rax
    sub rdx, r8
    lea rcx, [r13 + 1]
    mov r14d, 1
    cmp edi, esi
    cmovg r14, rdx
    cmovg rcx, rax
    cmovg r13, r8
    mov edx, 1
    jmp .Ltwo_way_1
.Ltwo_way_6:
    cmp r9, r13
    cmova r14, r8
    cmova r13, rax
    mov rdi, r12
    lea rsi, [r12 + r14]
    mov rdx, r13
    call .Llocal_str_memcmp
    test eax, eax
    je .Ltwo_way_17
    mov rax, rbp
    sub rax, r13
    lea rcx, [rax + 1]
    cmp r13, rax
    cmova rcx, r13
    xor eax, eax
    mov qword ptr [rsp + 8], rax
    mov qword ptr [rsp], rcx
.Ltwo_way_7:
    mov esi, 255
    cmp rbp, 255
    cmovb rsi, rbp
    lea rdi, [rsp + 32]
    mov edx, 256
    call .Llocal_str_memset
    lea r15, [rbp - 1]
    xor eax, eax
    cmp rbp, 3
    jbe .Ltwo_way_18
    .balign 16
.Ltwo_way_8:
    lea rdi, [rax + 3]
    movzx esi, byte ptr [r12 + rax]
    mov rdx, r15
    sub rdx, rax
    mov ecx, 255
    cmp rdx, 255
    cmovb rcx, rdx
    mov byte ptr [rsp + rsi + 32], cl
    lea rcx, [rax + 1]
    movzx esi, byte ptr [r12 + rcx]
    mov rdx, r15
    sub rdx, rcx
    mov ecx, 255
    cmp rdx, 255
    cmovb rcx, rdx
    mov byte ptr [rsp + rsi + 32], cl
    lea rcx, [rax + 2]
    movzx esi, byte ptr [r12 + rcx]
    mov rdx, r15
    sub rdx, rcx
    mov ecx, 255
    cmp rdx, 255
    cmovb rcx, rdx
    mov byte ptr [rsp + rsi + 32], cl
    movzx edx, byte ptr [r12 + rdi]
    mov rcx, r15
    sub rcx, rdi
    mov esi, 255
    cmp rcx, 255
    cmovb rsi, rcx
    mov byte ptr [rsp + rdx + 32], sil
    lea rcx, [rax + 7]
    add rax, 4
    cmp rcx, rbp
    jb .Ltwo_way_8
.Ltwo_way_9:
    cmp rax, rbp
    jae .Ltwo_way_11
    .balign 16
.Ltwo_way_10:
    movzx esi, byte ptr [r12 + rax]
    mov rdx, r15
    sub rdx, rax
    mov ecx, 255
    cmp rdx, 255
    cmovb rcx, rdx
    mov byte ptr [rsp + rsi + 32], cl
    inc rax
    cmp rax, rbp
    jb .Ltwo_way_10
.Ltwo_way_11:
    mov r14, rbp
    or r14, 63
    xor r9d, r9d
    mov r11, qword ptr [rsp + 16]
    mov r10, qword ptr [rsp + 24]
    .balign 16
.Ltwo_way_12:
    mov rax, r11
    sub rax, r10
    cmp rax, rbp
    jae .Ltwo_way_14
    .balign 32
.Ltwo_way_13:
    test ebx, ebx
    {disp32} je .Ltwo_way_19
    mov rdi, r11
    xor esi, esi
    mov rdx, r14
    call .Llocal_str_memchr
    lea r11, [r11 + r14]
    test rax, rax
    cmovne r11, rax
    mov rcx, r11
    sub rcx, r10
    test rax, rax
    mov eax, 0
    cmovne ebx, eax
    cmp rcx, rbp
    jb .Ltwo_way_13
.Ltwo_way_14:
    movzx eax, byte ptr [r10 + r15]
    movzx eax, byte ptr [rsp + rax + 32]
    test al, al
    je .Ltwo_way_20
    lea r10, [r10 + rax]
    xor r9d, r9d
    jmp .Ltwo_way_12
.Ltwo_way_15:
    mov rdx, rax
    sub rdx, r10
    lea rcx, [r9 + 1]
    mov r8d, 1
    cmp edi, esi
    cmovl r8, rdx
    cmovl rcx, rax
    cmovl r9, r10
    mov edx, 1
    jmp .Ltwo_way_4
.Ltwo_way_16:
    mov rax, r9
    jmp .Ltwo_way_6
.Ltwo_way_17:
    mov rax, rbp
    sub rax, r14
    mov qword ptr [rsp + 8], rax
    mov qword ptr [rsp], r14
    jmp .Ltwo_way_7
.Ltwo_way_18:
    xor eax, eax
    jmp .Ltwo_way_9
.Ltwo_way_19:
    xor eax, eax
    add rsp, 288
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Ltwo_way_20:
    mov rcx, r9
    cmp r13, r9
    cmova rcx, r13
    cmp rcx, rbp
    setb al
    mov rsi, rcx
    jae .Ltwo_way_23
    .balign 16
.Ltwo_way_21:
    movzx edx, byte ptr [r10 + rcx]
    cmp dl, byte ptr [r12 + rcx]
    jne .Ltwo_way_24
    inc rcx
    cmp rcx, rbp
    setb al
    mov rsi, rcx
    jb .Ltwo_way_21
    mov rdx, r13
    .balign 16
.Ltwo_way_22:
    cmp rdx, r9
    jbe .Ltwo_way_25
    lea rcx, [rdx - 1]
    movzx eax, byte ptr [r10 + rcx]
    cmp al, byte ptr [r12 + rcx]
    jne .Ltwo_way_25
    mov rdx, rcx
    jmp .Ltwo_way_22
.Ltwo_way_23:
    mov rdx, r13
    jmp .Ltwo_way_22
.Ltwo_way_24:
    mov rdx, r13
    test al, al
    je .Ltwo_way_22
    sub rsi, r13
    lea r10, [r10 + rsi + 1]
    xor r9d, r9d
    jmp .Ltwo_way_12
.Ltwo_way_25:
    cmp rdx, r9
    jbe .Ltwo_way_26
    mov rax, qword ptr [rsp]
    lea r10, [r10 + rax]
    mov r9, qword ptr [rsp + 8]
    jmp .Ltwo_way_12
.Ltwo_way_26:
    mov rax, r10
    add rsp, 288
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.size two_way, . - two_way

.subsection 230
.balign 64, 0xcc
.globl str_memmem
.type str_memmem, @function
str_memmem:
    push rbx
    push rbp
    push r12
    push r13
    push r14
    push r15
    test rcx, rcx
    je .Lstr_memmem_1
    cmp rsi, rcx
    jae .Lstr_memmem_2
.Lstr_memmem_0:
    xor eax, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstr_memmem_1:
    mov rax, rdi
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstr_memmem_2:
    cmp rcx, 1
    jne .Lstr_memmem_3
    movzx eax, byte ptr [rdx]
    mov rdx, rsi
    mov esi, eax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    jmp .Llocal_str_memchr
.Lstr_memmem_3:
    sub rsi, rcx
    lea r10, [rdi + rsi]
    lea r9, [rcx - 1]
    movzx r11d, byte ptr [rdx]
    cmp rsi, 15
    jge .Lstr_memmem_8
    movzx r8d, byte ptr [rdx + r9]
    mov rax, rdi
    cmp rdi, r10
    ja .Lstr_memmem_0
    .balign 16
.Lstr_memmem_4:
    cmp r11b, byte ptr [rdi]
    jne .Lstr_memmem_19
    cmp r8b, byte ptr [rdi + r9]
    jne .Lstr_memmem_19
    mov ecx, 1
    mov ebx, 1
    cmp r9, 1
    jbe .Lstr_memmem_20
    .balign 32
.Lstr_memmem_5:
    movzx esi, byte ptr [rdx + rbx]
    cmp sil, byte ptr [rdi + rbx]
    jne .Lstr_memmem_6
    lea rcx, [rbx + 1]
    mov rbx, rcx
    cmp rcx, r9
    jb .Lstr_memmem_5
    .balign 32
.Lstr_memmem_6:
    cmp rcx, r9
    jne .Lstr_memmem_19
.Lstr_memmem_7:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstr_memmem_8:
    lea r8, [rdi + rsi]
    movd xmm3, r11d
    punpcklbw xmm3, xmm3
    pshuflw xmm3, xmm3, 0
    pshufd xmm3, xmm3, 0
    movzx eax, byte ptr [rdx + r9]
    movd xmm2, eax
    punpcklbw xmm2, xmm2
    pshuflw xmm2, xmm2, 0
    pshufd xmm2, xmm2, 0
    cmp rsi, 15
    jl .Lstr_memmem_14
    mov r15, rdi
    mov r14, rdi
    mov rsi, rdi
    xor r11d, r11d
    .balign 32
.Lstr_memmem_9:
    movdqu xmm1, xmmword ptr [rsi]
    pcmpeqb xmm1, xmm3
    movdqu xmm0, xmmword ptr [rsi + r9]
    pcmpeqb xmm0, xmm2
    pand xmm1, xmm0
    pmovmskb r12d, xmm1
    test r12d, r12d
    je .Lstr_memmem_13
.Lstr_memmem_10:
    tzcnt eax, r12d
    lea rax, [rsi + rax]
    mov ebx, 1
    mov r13d, 1
    cmp r9, 1
    jbe .Lstr_memmem_21
    .balign 32
.Lstr_memmem_11:
    movzx ebp, byte ptr [rdx + r13]
    cmp bpl, byte ptr [rax + r13]
    jne .Lstr_memmem_12
    lea rbx, [r13 + 1]
    mov r13, rbx
    cmp rbx, r9
    jb .Lstr_memmem_11
    .balign 32
.Lstr_memmem_12:
    cmp rbx, r9
    je .Lstr_memmem_7
    lea rax, [rbx + 8]
    lea r11, [r11 + rax]
    lea eax, [r12 - 1]
    and eax, r12d
    mov r12d, eax
    jne .Lstr_memmem_10
    lea rax, [r14 + 16]
    sub rax, rdi
    add rax, 256
    cmp r11, rax
    ja .Lstr_memmem_22
.Lstr_memmem_13:
    add rsi, 16
    mov rax, r8
    sub rax, rsi
    mov r15, rsi
    mov r14, rsi
    cmp rax, 15
    jge .Lstr_memmem_9
    mov rdi, rsi
.Lstr_memmem_14:
    movzx r11d, byte ptr [rdx]
    movzx r8d, byte ptr [rdx + r9]
    mov rax, rdi
    cmp rdi, r10
    ja .Lstr_memmem_0
    .balign 16
.Lstr_memmem_15:
    cmp r11b, byte ptr [rdi]
    jne .Lstr_memmem_18
    cmp r8b, byte ptr [rdi + r9]
    jne .Lstr_memmem_18
    mov ecx, 1
    mov ebx, 1
    cmp r9, 1
    {disp32} jbe .Lstr_memmem_23
    .balign 16
.Lstr_memmem_16:
    movzx esi, byte ptr [rdx + rbx]
    cmp sil, byte ptr [rdi + rbx]
    jne .Lstr_memmem_17
    lea rcx, [rbx + 1]
    mov rbx, rcx
    cmp rcx, r9
    jb .Lstr_memmem_16
    .balign 16
.Lstr_memmem_17:
    cmp rcx, r9
    je .Lstr_memmem_7
.Lstr_memmem_18:
    inc rdi
    mov rax, rdi
    cmp rdi, r10
    jbe .Lstr_memmem_15
    jmp .Lstr_memmem_0
.Lstr_memmem_19:
    inc rdi
    mov rax, rdi
    cmp rdi, r10
    jbe .Lstr_memmem_4
    jmp .Lstr_memmem_0
.Lstr_memmem_20:
    mov ecx, 1
    jmp .Lstr_memmem_6
.Lstr_memmem_21:
    mov ebx, 1
    jmp .Lstr_memmem_12
.Lstr_memmem_22:
    lea rdi, [r15 + 16]
    lea rax, [r10 + r9]
    lea rsi, [rax + 1]
    xor r8d, r8d
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    jmp two_way
.Lstr_memmem_23:
    mov ecx, 1
    jmp .Lstr_memmem_17
.size str_memmem, . - str_memmem

.subsection 231
.balign 64, 0xcc
.type strstr_chr, @function
strstr_chr:
    mov edx, esi
    mov rsi, rdi
    call qword ptr [rip + .Lslot_strcspn_1]
    lea rcx, [rdi + rax]
    xor eax, eax
    cmp byte ptr [rcx], 0
    cmovne rax, rcx
    ret
.size strstr_chr, . - strstr_chr

.subsection 232
.balign 64, 0xcc
.type strstr_two_way, @function
strstr_two_way:
    mov r9, rdi
    mov r8, rsi
    mov rdi, r8
    call .Llocal_str_strlen
    mov rcx, rax
    mov rdx, r8
    mov r8d, 1
    mov rsi, r9
    mov rdi, r9
    jmp two_way
.size strstr_two_way, . - strstr_two_way

.subsection 233
.balign 64, 0xcc
.space 32, 0xcc
.globl str_strstr
.type str_strstr, @function
str_strstr:
    movzx ecx, byte ptr [rsi]
    test cl, cl
    je .Lstr_strstr_22
    movzx eax, byte ptr [rsi + 1]
    test al, al
    je .Lstr_strstr_23
    pxor xmm5, xmm5
    movd xmm4, ecx
    punpcklbw xmm4, xmm4
    pshuflw xmm4, xmm4, 0
    pshufd xmm4, xmm4, 0
    movd xmm3, eax
    punpcklbw xmm3, xmm3
    pshuflw xmm3, xmm3, 0
    pshufd xmm3, xmm3, 0
    xor edx, edx
    mov rcx, rdi
    .balign 16
.Lstr_strstr_0:
    mov rax, rcx
    or rax, 4095
    lea r11, [rax - 31]
    cmp rcx, r11
    jae .Lstr_strstr_24
    .balign 16
.Lstr_strstr_1:
    movdqu xmm2, xmmword ptr [rcx]
    movdqa xmm1, xmm2
    pcmpeqb xmm1, xmm4
    movdqu xmm0, xmmword ptr [rcx + 1]
    pcmpeqb xmm0, xmm3
    pand xmm1, xmm0
    pcmpeqb xmm2, xmm5
    por xmm1, xmm2
    pmovmskb r8d, xmm1
    movdqu xmm2, xmmword ptr [rcx + 16]
    movdqa xmm1, xmm2
    pcmpeqb xmm1, xmm4
    movdqu xmm0, xmmword ptr [rcx + 17]
    pcmpeqb xmm0, xmm3
    pand xmm1, xmm0
    pcmpeqb xmm2, xmm5
    por xmm1, xmm2
    pmovmskb eax, xmm1
    shl eax, 16
    lea r10d, [r8 + rax]
    test r10d, r10d
    je .Lstr_strstr_25
    .balign 16
.Lstr_strstr_2:
    tzcnt eax, r10d
    lea rax, [rcx + rax]
    cmp byte ptr [rax], 0
    je .Lstr_strstr_26
    movzx r8d, byte ptr [rsi + 2]
    test r8b, r8b
    je .Lstr_strstr_27
    cmp r8b, byte ptr [rax + 2]
    jne .Lstr_strstr_6
    mov r8d, 3
    jmp .Lstr_strstr_4
    .balign 32
.Lstr_strstr_3:
    movzx r9d, byte ptr [rsi + r8]
    cmp r9b, byte ptr [rax + r8]
    jne .Lstr_strstr_5
    inc r8
.Lstr_strstr_4:
    cmp byte ptr [rsi + r8], 0
    jne .Lstr_strstr_3
.Lstr_strstr_5:
    cmp byte ptr [rsi + r8], 0
    je .Lstr_strstr_28
    lea rdx, [rdx + r8]
    cmp byte ptr [rax + r8], 0
    je .Lstr_strstr_29
.Lstr_strstr_6:
    add rdx, 8
    lea eax, [r10 - 1]
    and eax, r10d
    mov r10d, eax
    jne .Lstr_strstr_2
    add rcx, 32
    mov rax, rcx
    sub rax, rdi
    add rax, 256
    cmp rdx, rax
    ja .Lstr_strstr_30
    .balign 32
.Lstr_strstr_7:
    cmp rcx, r11
    jb .Lstr_strstr_1
    mov r11, rcx
    .balign 16
.Lstr_strstr_8:
    mov eax, r11d
    and eax, 4095
    cmp eax, 4079
    ja .Lstr_strstr_15
    movdqu xmm2, xmmword ptr [r11]
    movdqa xmm1, xmm2
    pcmpeqb xmm1, xmm4
    movdqu xmm0, xmmword ptr [r11 + 1]
    pcmpeqb xmm0, xmm3
    pand xmm1, xmm0
    pcmpeqb xmm2, xmm5
    por xmm1, xmm2
    pmovmskb r10d, xmm1
    test r10d, r10d
    {disp32} je .Lstr_strstr_14
    .balign 32
.Lstr_strstr_9:
    tzcnt eax, r10d
    lea rax, [rcx + rax]
    cmp byte ptr [rax], 0
    je .Lstr_strstr_31
    movzx r8d, byte ptr [rsi + 2]
    test r8b, r8b
    je .Lstr_strstr_32
    cmp r8b, byte ptr [rax + 2]
    jne .Lstr_strstr_13
    mov r8d, 3
    jmp .Lstr_strstr_11
    .balign 16
.Lstr_strstr_10:
    movzx r9d, byte ptr [rsi + r8]
    cmp r9b, byte ptr [rax + r8]
    jne .Lstr_strstr_12
    inc r8
.Lstr_strstr_11:
    cmp byte ptr [rsi + r8], 0
    jne .Lstr_strstr_10
.Lstr_strstr_12:
    cmp byte ptr [rsi + r8], 0
    je .Lstr_strstr_33
    lea rdx, [rdx + r8]
    cmp byte ptr [rax + r8], 0
    je .Lstr_strstr_34
.Lstr_strstr_13:
    add rdx, 8
    lea eax, [r10 - 1]
    and eax, r10d
    mov r10d, eax
    jne .Lstr_strstr_9
    lea rax, [r11 + 16]
    sub rax, rdi
    add rax, 256
    cmp rdx, rax
    ja .Lstr_strstr_35
.Lstr_strstr_14:
    add rcx, 16
.Lstr_strstr_15:
    mov eax, ecx
    and eax, 4095
    mov r8, rcx
    mov r11, rcx
    cmp eax, 4079
    jbe .Lstr_strstr_0
    .balign 16
.Lstr_strstr_16:
    cmp byte ptr [rcx], 0
    je .Lstr_strstr_36
    movzx eax, byte ptr [rsi]
    cmp al, byte ptr [rcx]
    jne .Lstr_strstr_21
    lea r10, [rcx + 1]
    movzx eax, byte ptr [rsi + 1]
    cmp al, byte ptr [r10]
    jne .Lstr_strstr_21
    movzx eax, byte ptr [rsi + 2]
    test al, al
    je .Lstr_strstr_37
    cmp al, byte ptr [rcx + 2]
    jne .Lstr_strstr_39
    mov eax, 3
    jmp .Lstr_strstr_18
    .balign 16
.Lstr_strstr_17:
    movzx r9d, byte ptr [rsi + rax]
    cmp r9b, byte ptr [rcx + rax]
    jne .Lstr_strstr_19
    inc rax
.Lstr_strstr_18:
    cmp byte ptr [rsi + rax], 0
    jne .Lstr_strstr_17
.Lstr_strstr_19:
    cmp byte ptr [rsi + rax], 0
    je .Lstr_strstr_40
    cmp byte ptr [rcx + rax], 0
    je .Lstr_strstr_41
    lea rax, [rdx + rax]
    lea rdx, [rax + 8]
.Lstr_strstr_20:
    lea rax, [r11 + 1]
    sub rax, rdi
    add rax, 256
    cmp rdx, rax
    ja .Lstr_strstr_42
.Lstr_strstr_21:
    inc rcx
    mov eax, ecx
    and eax, 4095
    mov r8, rcx
    mov r11, rcx
    cmp eax, 4079
    ja .Lstr_strstr_16
    jmp .Lstr_strstr_0
.Lstr_strstr_22:
    mov rax, rdi
    ret
.Lstr_strstr_23:
    mov eax, edi
    and eax, 4095
    cmp eax, 4080
    ja .Lstr_strstr_43
    pxor xmm2, xmm2
    movdqu xmm1, xmmword ptr [rdi]
    movd xmm0, ecx
    punpcklbw xmm0, xmm0
    pshuflw xmm0, xmm0, 0
    pshufd xmm0, xmm0, 0
    pcmpeqb xmm0, xmm1
    pcmpeqb xmm1, xmm2
    por xmm0, xmm1
    pmovmskb eax, xmm0
    test eax, eax
    je .Lstr_strstr_44
    tzcnt eax, eax
    lea rcx, [rdi + rax]
    xor eax, eax
    cmp byte ptr [rcx], 0
    cmovne rax, rcx
    ret
.Lstr_strstr_24:
    mov r11, rcx
    jmp .Lstr_strstr_8
.Lstr_strstr_25:
    add rcx, 32
    jmp .Lstr_strstr_7
.Lstr_strstr_26:
    xor eax, eax
    ret
.Lstr_strstr_27:
    ret
.Lstr_strstr_28:
    ret
.Lstr_strstr_29:
    xor eax, eax
    ret
.Lstr_strstr_30:
    mov rdi, rcx
    jmp strstr_two_way
.Lstr_strstr_31:
    xor eax, eax
    ret
.Lstr_strstr_32:
    ret
.Lstr_strstr_33:
    ret
.Lstr_strstr_34:
    xor eax, eax
    ret
.Lstr_strstr_35:
    lea rdi, [rcx + 16]
    jmp strstr_two_way
.Lstr_strstr_36:
    xor eax, eax
    ret
.Lstr_strstr_37:
    mov ecx, 1
.Lstr_strstr_38:
    xor eax, eax
    cmp ecx, 0
    cmovg rax, r8
    ret
.Lstr_strstr_39:
    add rdx, 8
    jmp .Lstr_strstr_20
.Lstr_strstr_40:
    mov ecx, 1
    jmp .Lstr_strstr_38
.Lstr_strstr_41:
    mov ecx, 0xffffffff
    jmp .Lstr_strstr_38
.Lstr_strstr_42:
    mov rdi, r10
    jmp strstr_two_way
.Lstr_strstr_43:
    mov esi, ecx
    jmp strstr_chr
.Lstr_strstr_44:
    add rdi, 16
    jmp .Lstr_strstr_43
.size str_strstr, . - str_strstr
