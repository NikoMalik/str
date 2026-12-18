.macro copy_short dst, src, large, return_end
    cmp rdx, 64
    ja \large
    lea rax, [rip + .Lmempcpy_evex512]
    cmp qword ptr [rip + .Lslot_mempcpy], rax
    jne .Lplain\@
    cmp rdx, 32
    jbe .Lmasked\@
    vmovdqu64 ymm16, ymmword ptr [\src]
    vmovdqu64 ymm17, ymmword ptr [\src + rdx - 32]
    vmovdqu64 ymmword ptr [\dst], ymm16
    vmovdqu64 ymmword ptr [\dst + rdx - 32], ymm17
    jmp .Ldone\@
.Lmasked\@:
    mov ecx, -1
    bzhi ecx, ecx, edx
    kmovd k1, ecx
    vmovdqu8 ymm16{k1}{z}, ymmword ptr [\src]
    vmovdqu8 ymmword ptr [\dst]{k1}, ymm16
.Ldone\@:
.if \return_end
    lea rax, [rdi + rdx]
.else
    mov rax, \dst
.endif
    ret
.Lplain\@:
.endm

.subsection 216
.balign 64, 0xcc
.globl str_bcmp
.type str_bcmp, @function
str_bcmp:
    jmp .Llocal_str_memcmp
.size str_bcmp, . - str_bcmp

.subsection 217
.balign 64, 0xcc
.globl str_bcopy
.type str_bcopy, @function
str_bcopy:
    copy_short rsi, rdi, .Lbcopy_move, 0
.Lbcopy_move:
    mov rax, rdi
    mov rdi, rsi
    mov rsi, rax
    jmp .Llocal_str_memmove
.size str_bcopy, . - str_bcopy

.subsection 218
.balign 64, 0xcc
.globl str_bzero
.type str_bzero, @function
str_bzero:
.globl str_explicit_bzero
.type str_explicit_bzero, @function
str_explicit_bzero:
    mov rdx, rsi
    xor esi, esi
    jmp qword ptr [rip + .Lslot_memset]
.size str_bzero, . - str_bzero
.size str_explicit_bzero, . - str_explicit_bzero

.subsection 219
.balign 64, 0xcc
.type mempcpy_large, @function
mempcpy_large:
    push rbx
    mov rbx, rdx
    call .Llocal_str_memcpy
    lea rax, [rax + rbx]
    pop rbx
    ret
.size mempcpy_large, . - mempcpy_large

.subsection 220
.balign 64, 0xcc
.globl str_mempcpy
.type str_mempcpy, @function
str_mempcpy:
    copy_short rdi, rsi, .Lstr_mempcpy_4, 1
    cmp rdx, 32
    ja .Lstr_mempcpy_1
    cmp rdx, 8
    jb .Lstr_mempcpy_2
    cmp rdx, 16
    jb .Lstr_mempcpy_3
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
.Lstr_mempcpy_0:
    lea rax, [rdi + rdx]
    ret
.Lstr_mempcpy_1:
    movdqu xmm3, xmmword ptr [rsi]
    movdqu xmm2, xmmword ptr [rsi + 16]
    movdqu xmm1, xmmword ptr [rsi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm3
    movdqu xmmword ptr [rdi + 16], xmm2
    lea rax, [rdi + rdx]
    movdqu xmmword ptr [rax - 32], xmm1
    movdqu xmmword ptr [rax - 16], xmm0
    ret
.Lstr_mempcpy_2:
    cmp rdx, 4
    jb .Lstr_mempcpy_5
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    jmp .Lstr_mempcpy_0
.Lstr_mempcpy_3:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    jmp .Lstr_mempcpy_0
.Lstr_mempcpy_4:
    jmp qword ptr [rip + .Lslot_mempcpy]
.Lstr_mempcpy_5:
    cmp rdx, 2
    jb .Lstr_mempcpy_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    jmp .Lstr_mempcpy_0
.Lstr_mempcpy_6:
    test rdx, rdx
    je .Lstr_mempcpy_0
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    {disp32} jmp .Lstr_mempcpy_0
.size str_mempcpy, . - str_mempcpy

.subsection 221
.balign 64, 0xcc
.space 32, 0xcc
.globl str_strncat
.type str_strncat, @function
str_strncat:
    push rbx
    push rbp
    push r12
    mov r12, rdi
    mov r9, rsi
    mov r8, rdx
    call .Llocal_str_strlen
    lea rbp, [r12 + rax]
    mov rdi, r9
    mov rsi, r8
    call .Llocal_str_strnlen
    mov rbx, rax
    cmp rbx, 32
    ja .Lstr_strncat_1
    cmp rbx, 8
    jb .Lstr_strncat_2
    cmp rbx, 16
    jb .Lstr_strncat_3
    movdqu xmm1, xmmword ptr [r9]
    movdqu xmm0, xmmword ptr [r9 + rbx - 16]
    movdqu xmmword ptr [rbp + 0], xmm1
    movdqu xmmword ptr [rbp + rbx - 16], xmm0
.Lstr_strncat_0:
    mov byte ptr [rbp + rbx + 0], 0
    mov rax, r12
    pop r12
    pop rbp
    pop rbx
    ret
.Lstr_strncat_1:
    mov rdi, rbp
    mov rsi, r9
    mov rdx, rbx
    call .Llocal_str_memcpy
    jmp .Lstr_strncat_0
.Lstr_strncat_2:
    cmp rbx, 4
    jb .Lstr_strncat_4
    mov eax, dword ptr [r9]
    mov ecx, dword ptr [r9 + rbx - 4]
    mov dword ptr [rbp + 0], eax
    mov dword ptr [rbp + rbx - 4], ecx
    jmp .Lstr_strncat_0
.Lstr_strncat_3:
    mov rax, qword ptr [r9]
    mov rcx, qword ptr [r9 + rbx - 8]
    mov qword ptr [rbp + 0], rax
    mov qword ptr [rbp + rbx - 8], rcx
    jmp .Lstr_strncat_0
.Lstr_strncat_4:
    cmp rbx, 2
    jb .Lstr_strncat_5
    movzx eax, word ptr [r9]
    movzx ecx, byte ptr [r9 + rbx - 1]
    mov word ptr [rbp + 0], ax
    mov byte ptr [rbp + rbx - 1], cl
    jmp .Lstr_strncat_0
.Lstr_strncat_5:
    test rbx, rbx
    je .Lstr_strncat_0
    movzx eax, byte ptr [r9]
    mov byte ptr [rbp + 0], al
    jmp .Lstr_strncat_0
.size str_strncat, . - str_strncat

.subsection 222
.balign 64, 0xcc
.space 32, 0xcc
.type strlcpy_long, @function
strlcpy_long:
    push rbx
    push rbp
    push r12
    mov r12, rdi
    mov r9, rsi
    mov r8, rdx
    mov r10, rcx
    lea rdi, [r9 + r10]
    call .Llocal_str_strlen
    lea rbp, [r10 + rax]
    cmp rbp, r8
    jae .Lstrlcpy_long_0
    lea rdx, [rbp + 1]
    cmp rdx, 32
    ja .Lstrlcpy_long_2
    cmp rdx, 8
    jb .Lstrlcpy_long_3
    cmp rdx, 16
    jb .Lstrlcpy_long_4
    movdqu xmm1, xmmword ptr [r9]
    movdqu xmm0, xmmword ptr [r9 + rdx - 16]
    movdqu xmmword ptr [r12], xmm1
    movdqu xmmword ptr [r12 + rdx - 16], xmm0
    mov rax, rbp
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrlcpy_long_0:
    test r8, r8
    jne .Lstrlcpy_long_5
.Lstrlcpy_long_1:
    mov rax, rbp
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrlcpy_long_2:
    mov rdi, r12
    mov rsi, r9
    call .Llocal_str_memcpy
    mov rax, rbp
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrlcpy_long_3:
    cmp rdx, 4
    jb .Lstrlcpy_long_7
    mov eax, dword ptr [r9]
    mov ecx, dword ptr [r9 + rdx - 4]
    mov dword ptr [r12], eax
    mov dword ptr [r12 + rdx - 4], ecx
    mov rax, rbp
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrlcpy_long_4:
    mov rax, qword ptr [r9]
    mov rcx, qword ptr [r9 + rdx - 8]
    mov qword ptr [r12], rax
    mov qword ptr [r12 + rdx - 8], rcx
    mov rax, rbp
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrlcpy_long_5:
    lea rbx, [r8 - 1]
    cmp rbx, 32
    ja .Lstrlcpy_long_8
    cmp rbx, 8
    jb .Lstrlcpy_long_9
    cmp rbx, 16
    jb .Lstrlcpy_long_10
    movdqu xmm1, xmmword ptr [r9]
    movdqu xmm0, xmmword ptr [r9 + rbx - 16]
    movdqu xmmword ptr [r12], xmm1
    movdqu xmmword ptr [r12 + rbx - 16], xmm0
.Lstrlcpy_long_6:
    mov byte ptr [r12 + rbx], 0
    mov rax, rbp
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrlcpy_long_7:
    cmp rdx, 2
    jb .Lstrlcpy_long_11
    movzx eax, word ptr [r9]
    movzx ecx, byte ptr [r9 + rbp]
    mov word ptr [r12], ax
    mov byte ptr [r12 + rbp], cl
    mov rax, rbp
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrlcpy_long_8:
    mov rdi, r12
    mov rsi, r9
    mov rdx, rbx
    call .Llocal_str_memcpy
    jmp .Lstrlcpy_long_6
.Lstrlcpy_long_9:
    cmp rbx, 4
    jb .Lstrlcpy_long_12
    mov eax, dword ptr [r9]
    mov ecx, dword ptr [r9 + rbx - 4]
    mov dword ptr [r12], eax
    mov dword ptr [r12 + rbx - 4], ecx
    jmp .Lstrlcpy_long_6
.Lstrlcpy_long_10:
    mov rax, qword ptr [r9]
    mov rcx, qword ptr [r9 + rbx - 8]
    mov qword ptr [r12], rax
    mov qword ptr [r12 + rbx - 8], rcx
    jmp .Lstrlcpy_long_6
.Lstrlcpy_long_11:
    test rdx, rdx
    je .Lstrlcpy_long_1
    movzx eax, byte ptr [r9]
    mov byte ptr [r12], al
    mov rax, rbp
    pop r12
    pop rbp
    pop rbx
    ret
.Lstrlcpy_long_12:
    cmp rbx, 2
    jb .Lstrlcpy_long_13
    movzx eax, word ptr [r9]
    movzx ecx, byte ptr [r9 + r8 - 2]
    mov word ptr [r12], ax
    mov byte ptr [r12 + r8 - 2], cl
    jmp .Lstrlcpy_long_6
.Lstrlcpy_long_13:
    test rbx, rbx
    je .Lstrlcpy_long_6
    movzx eax, byte ptr [r9]
    mov byte ptr [r12], al
    jmp .Lstrlcpy_long_6
.size strlcpy_long, . - strlcpy_long

.subsection 223
.balign 64, 0xcc
.space 32, 0xcc
.globl str_strlcpy
.type str_strlcpy, @function
str_strlcpy:
    mov eax, esi
    and eax, 4095
    cmp eax, 4080
    ja .Lstr_strlcpy_1
    pxor xmm2, xmm2
    movdqu xmm1, xmmword ptr [rsi]
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmm2
    pmovmskb ecx, xmm0
    test ecx, ecx
    je .Lstr_strlcpy_2
    tzcnt eax, ecx
    cmp rax, rdx
    jae .Lstr_strlcpy_3
    test ecx, 255
    je .Lstr_strlcpy_4
    test ecx, 7
    je .Lstr_strlcpy_5
    mov r8, rax
    test eax, eax
    je .Lstr_strlcpy_0
    movd ecx, xmm1
    mov word ptr [rdi], cx
.Lstr_strlcpy_0:
    mov byte ptr [rdi + r8], 0
    ret
.Lstr_strlcpy_1:
    xor ecx, ecx
    jmp strlcpy_long
.Lstr_strlcpy_2:
    mov ecx, 16
    jmp strlcpy_long
.Lstr_strlcpy_3:
    test rdx, rdx
    je .Lstr_strlcpy_6
    lea r8, [rdx - 1]
    cmp r8, 8
    jb .Lstr_strlcpy_7
    cmp r8, 16
    jb .Lstr_strlcpy_8
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + r8 - 16]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + r8 - 16], xmm0
    jmp .Lstr_strlcpy_0
.Lstr_strlcpy_4:
    mov rcx, qword ptr [rsi + rax - 7]
    movq qword ptr [rdi], xmm1
    mov qword ptr [rdi + rax - 7], rcx
    ret
.Lstr_strlcpy_5:
    mov ecx, dword ptr [rsi + rax - 3]
    movd dword ptr [rdi], xmm1
    mov dword ptr [rdi + rax - 3], ecx
    ret
.Lstr_strlcpy_6:
    ret
.Lstr_strlcpy_7:
    cmp r8, 4
    jb .Lstr_strlcpy_9
    mov ecx, dword ptr [rsi]
    mov edx, dword ptr [rsi + r8 - 4]
    mov dword ptr [rdi], ecx
    mov dword ptr [rdi + r8 - 4], edx
    jmp .Lstr_strlcpy_0
.Lstr_strlcpy_8:
    mov rcx, qword ptr [rsi]
    mov rdx, qword ptr [rsi + r8 - 8]
    mov qword ptr [rdi], rcx
    mov qword ptr [rdi + r8 - 8], rdx
    {disp32} jmp .Lstr_strlcpy_0
.Lstr_strlcpy_9:
    cmp r8, 2
    jb .Lstr_strlcpy_10
    movzx ecx, word ptr [rsi]
    movzx esi, byte ptr [rsi + rdx - 2]
    mov word ptr [rdi], cx
    mov byte ptr [rdi + rdx - 2], sil
    jmp .Lstr_strlcpy_0
.Lstr_strlcpy_10:
    test r8, r8
    je .Lstr_strlcpy_0
    movzx ecx, byte ptr [rsi]
    mov byte ptr [rdi], cl
    jmp .Lstr_strlcpy_0
.size str_strlcpy, . - str_strlcpy

.subsection 224
.balign 64, 0xcc
.space 32, 0xcc
.globl str_strlcat
.type str_strlcat, @function
str_strlcat:
    push rbx
    push rbp
    push r12
    push r13
    mov r11, rdi
    mov r10, rsi
    mov r9, rdx
    mov rsi, r9
    call .Llocal_str_strnlen
    mov r13, rax
    mov rdi, r10
    call .Llocal_str_strlen
    mov r12, rax
    cmp r13, r9
    jne .Lstr_strlcat_0
    lea rax, [r13 + r12 + 0]
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstr_strlcat_0:
    sub r9, r13
    lea rbp, [r11 + r13]
    cmp r12, r9
    jae .Lstr_strlcat_2
    lea rdx, [r12 + 1]
    cmp rdx, 32
    ja .Lstr_strlcat_4
    cmp rdx, 8
    jb .Lstr_strlcat_5
    cmp rdx, 16
    jb .Lstr_strlcat_6
    movdqu xmm1, xmmword ptr [r10]
    movdqu xmm0, xmmword ptr [r10 + rdx - 16]
    movdqu xmmword ptr [rbp + 0], xmm1
    movdqu xmmword ptr [rbp + rdx - 16], xmm0
.Lstr_strlcat_1:
    lea rax, [r13 + r12 + 0]
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstr_strlcat_2:
    lea rbx, [r9 - 1]
    cmp rbx, 32
    ja .Lstr_strlcat_7
    cmp rbx, 8
    jb .Lstr_strlcat_8
    cmp rbx, 16
    jb .Lstr_strlcat_9
    movdqu xmm1, xmmword ptr [r10]
    movdqu xmm0, xmmword ptr [r10 + rbx - 16]
    movdqu xmmword ptr [rbp + 0], xmm1
    movdqu xmmword ptr [rbp + rbx - 16], xmm0
.Lstr_strlcat_3:
    mov byte ptr [rbp + rbx + 0], 0
    jmp .Lstr_strlcat_1
.Lstr_strlcat_4:
    mov rdi, rbp
    mov rsi, r10
    call .Llocal_str_memcpy
    jmp .Lstr_strlcat_1
.Lstr_strlcat_5:
    cmp rdx, 4
    jb .Lstr_strlcat_10
    mov eax, dword ptr [r10]
    mov ecx, dword ptr [r10 + rdx - 4]
    mov dword ptr [rbp + 0], eax
    mov dword ptr [rbp + rdx - 4], ecx
    jmp .Lstr_strlcat_1
.Lstr_strlcat_6:
    mov rax, qword ptr [r10]
    mov rcx, qword ptr [r10 + rdx - 8]
    mov qword ptr [rbp + 0], rax
    mov qword ptr [rbp + rdx - 8], rcx
    jmp .Lstr_strlcat_1
.Lstr_strlcat_7:
    mov rdi, rbp
    mov rsi, r10
    mov rdx, rbx
    call .Llocal_str_memcpy
    jmp .Lstr_strlcat_3
.Lstr_strlcat_8:
    cmp rbx, 4
    jb .Lstr_strlcat_11
    mov eax, dword ptr [r10]
    mov ecx, dword ptr [r10 + rbx - 4]
    mov dword ptr [rbp + 0], eax
    mov dword ptr [rbp + rbx - 4], ecx
    jmp .Lstr_strlcat_3
.Lstr_strlcat_9:
    mov rax, qword ptr [r10]
    mov rcx, qword ptr [r10 + rbx - 8]
    mov qword ptr [rbp + 0], rax
    mov qword ptr [rbp + rbx - 8], rcx
    jmp .Lstr_strlcat_3
.Lstr_strlcat_10:
    cmp rdx, 2
    jb .Lstr_strlcat_12
    movzx eax, word ptr [r10]
    movzx ecx, byte ptr [r10 + r12]
    mov word ptr [rbp + 0], ax
    mov byte ptr [rbp + r12 + 0], cl
    jmp .Lstr_strlcat_1
.Lstr_strlcat_11:
    cmp rbx, 2
    jb .Lstr_strlcat_13
    movzx eax, word ptr [r10]
    movzx ecx, byte ptr [r10 + r9 - 2]
    mov word ptr [rbp + 0], ax
    mov byte ptr [rbp + r9 - 2], cl
    jmp .Lstr_strlcat_3
.Lstr_strlcat_12:
    test rdx, rdx
    je .Lstr_strlcat_1
    movzx eax, byte ptr [r10]
    mov byte ptr [rbp + 0], al
    jmp .Lstr_strlcat_1
.Lstr_strlcat_13:
    test rbx, rbx
    je .Lstr_strlcat_3
    movzx eax, byte ptr [r10]
    mov byte ptr [rbp + 0], al
    jmp .Lstr_strlcat_3
.size str_strlcat, . - str_strlcat

.subsection 225
.balign 64, 0xcc
.globl str_strpbrk
.type str_strpbrk, @function
str_strpbrk:
    mov r10, rdi
    call .Llocal_str_strcspn
    lea rcx, [r10 + rax]
    xor eax, eax
    cmp byte ptr [rcx], 0
    cmovne rax, rcx
    ret
.size str_strpbrk, . - str_strpbrk

.subsection 226
.balign 64, 0xcc
.globl str_strsep
.type str_strsep, @function
str_strsep:
    mov r11, rdi
    mov r10, qword ptr [r11]
    test r10, r10
    je .Lstr_strsep_0
    mov rdi, r10
    call .Llocal_str_strcspn
    lea rax, [r10 + rax]
    cmp byte ptr [rax], 0
    je .Lstr_strsep_1
    mov byte ptr [rax], 0
    inc rax
    mov qword ptr [r11], rax
    mov rax, r10
    ret
.Lstr_strsep_0:
    xor eax, eax
    ret
.Lstr_strsep_1:
    mov qword ptr [r11], 0
    mov rax, r10
    ret
.size str_strsep, . - str_strsep

.subsection 227
.balign 64, 0xcc
.globl str_strtok_r
.type str_strtok_r, @function
str_strtok_r:
    push rbx
    mov rbx, rsi
    mov r11, rdx
    mov r10, rdi
    test rdi, rdi
    je .Lstr_strtok_r_1
.Lstr_strtok_r_0:
    mov rdi, r10
    mov rsi, rbx
    call .Llocal_str_strspn
    lea r10, [r10 + rax]
    cmp byte ptr [r10], 0
    jne .Lstr_strtok_r_2
    mov qword ptr [r11], 0
    xor eax, eax
    pop rbx
    ret
.Lstr_strtok_r_1:
    mov r10, qword ptr [r11]
    test r10, r10
    jne .Lstr_strtok_r_0
    xor eax, eax
    pop rbx
    ret
.Lstr_strtok_r_2:
    mov rdi, r10
    mov rsi, rbx
    call .Llocal_str_strcspn
    lea rax, [r10 + rax]
    cmp byte ptr [rax], 0
    je .Lstr_strtok_r_3
    mov byte ptr [rax], 0
    inc rax
    mov qword ptr [r11], rax
    mov rax, r10
    pop rbx
    ret
.Lstr_strtok_r_3:
    mov qword ptr [r11], 0
    mov rax, r10
    pop rbx
    ret
.size str_strtok_r, . - str_strtok_r

.subsection 228
.balign 64, 0xcc
.globl str_strtok
.type str_strtok, @function
str_strtok:
    mov r11, rsi
    mov r10, rdi
    test rdi, rdi
    je .Lstr_strtok_1
.Lstr_strtok_0:
    mov rdi, r10
    mov rsi, r11
    call .Llocal_str_strspn
    lea r10, [r10 + rax]
    cmp byte ptr [r10], 0
    jne .Lstr_strtok_2
    mov qword ptr [rip + strtok_last], 0
    xor eax, eax
    ret
.Lstr_strtok_1:
    mov r10, qword ptr [rip + strtok_last]
    test r10, r10
    jne .Lstr_strtok_0
    xor eax, eax
    ret
.Lstr_strtok_2:
    mov rdi, r10
    mov rsi, r11
    call .Llocal_str_strcspn
    lea rax, [r10 + rax]
    cmp byte ptr [rax], 0
    je .Lstr_strtok_3
    mov byte ptr [rax], 0
    inc rax
    mov qword ptr [rip + strtok_last], rax
    mov rax, r10
    ret
.Lstr_strtok_3:
    mov qword ptr [rip + strtok_last], 0
    mov rax, r10
    ret
.size str_strtok, . - str_strtok
