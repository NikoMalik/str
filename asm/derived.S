.subsection 216
.balign 64, 0xcc
.globl str_bcmp
.type str_bcmp, @function
str_bcmp:
    jmp qword ptr [rip + .Lslot_memcmp]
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
.Lstr_mempcpy_4:
    jmp qword ptr [rip + .Lslot_mempcpy]
.balign 64, 0xcc
.globl str_mempcpy
.type str_mempcpy, @function
str_mempcpy:
    copy_short rdi, rsi, .Lstr_mempcpy_4, 1
    cmp edx, 32
    ja .Lstr_mempcpy_1
    cmp edx, 8
    jb .Lstr_mempcpy_2
    cmp edx, 16
    jb .Lstr_mempcpy_3
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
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
    cmp edx, 4
    jb .Lstr_mempcpy_5
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    lea rax, [rdi + rdx]
    ret
.Lstr_mempcpy_3:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    lea rax, [rdi + rdx]
    ret
.Lstr_mempcpy_5:
    lea rax, [rdi + rdx]
    test edx, edx
    je .Lpcpy_done
    movzx ecx, byte ptr [rsi]
    movzx r8d, byte ptr [rsi + rdx - 1]
    shr edx, 1
    movzx esi, byte ptr [rsi + rdx]
    mov byte ptr [rdi + rdx], sil
    mov byte ptr [rdi], cl
    mov byte ptr [rax - 1], r8b
.Lpcpy_done:
    ret
.size str_mempcpy, . - str_mempcpy

.subsection 221
.balign 64, 0xcc
.space 32, 0xcc
.globl str_strncat
.type str_strncat, @function
str_strncat:
    push rbx
    mov rbx, rdi
    /* Both length routines preserve R9 through R11. Keep the
       append address in R11 while limiting the source scan. */
    mov r9, rsi
    mov r10, rdx
    call .Llocal_str_strlen
    lea r11, [rbx + rax]
    mov rdi, r9
    mov rsi, r10
    /* R10 is free once RSI holds the limit. Fetch the masked
       copy width while strnlen scans the source. */
    movzx r10d, byte ptr [rip + chosen_cfg + 12]
    call .Llocal_str_strnlen
    /* The source may have no NUL within the limit. Copy exactly
       the bytes counted by strnlen, including an empty mask for zero. */
    mov rdi, r11
    mov rsi, r9
    cmp rax, 64
    ja .Lstrncat_copy
    cmp r10d, 64
    jne .Lstrncat_copy
    mov rcx, -1
    bzhi rcx, rcx, rax
    kmovq k1, rcx
    vmovdqu8 zmm16{k1}{z}, zmmword ptr [rsi]
    vmovdqu8 zmmword ptr [rdi]{k1}, zmm16
    mov byte ptr [rdi + rax], 0
    mov rax, rbx
    pop rbx
    ret
.Lstrncat_copy:
    mov rdx, rax
    mov byte ptr [rdi + rax], 0
    call .Llocal_str_memcpy
    mov rax, rbx
    pop rbx
    ret
.size str_strncat, . - str_strncat

/* R11 is the destination, R10 the source and R9 the capacity.
   The internal strlen implementations preserve these registers.
   For strlcat, RBX holds the destination length on entry. SUB
   checks the remaining capacity while LEA preserves its flags.
   Keep the full result in RBX across memcpy. */
.macro strl_finish append
    mov rdi, r10
    call .Llocal_str_strlen
    .if \append
        add r11, rbx
        sub r9, rbx
        lea rbx, [rbx + rax]
    .else
        mov rbx, rax
        test r9, r9
    .endif
    je .Lstrl_done\@
    mov rdi, r11
    mov rsi, r10
    lea rdx, [r9 - 1]
    cmp rax, r9
    cmovb rdx, rax
    cmp rdx, 64
    ja .Lstrl_old\@
    cmp byte ptr [rip + chosen_cfg + 12], 64
    jne .Lstrl_old\@
    /* The source is NUL-terminated, so even an empty string
       has a readable first byte. Copy it separately and write
       the terminator last, replacing that byte if RDX is zero. */
    mov rcx, -2
    bzhi rcx, rcx, rdx
    movzx r8d, byte ptr [rsi]
    kmovq k1, rcx
    vmovdqu8 zmm16{k1}{z}, zmmword ptr [rsi]
    vmovdqu8 zmmword ptr [rdi]{k1}, zmm16
    mov byte ptr [rdi], r8b
    mov byte ptr [rdi + rdx], 0
    mov rax, rbx
    pop rbx
    ret
.Lstrl_old\@:
    lea rdx, [rax + 1]
    cmp rax, r9
    jb .Lstrl_copy\@
    /* A truncated copy leaves the final byte for the terminator. */
    lea rdx, [r9 - 1]
    mov byte ptr [rdi + rdx], 0
.Lstrl_copy\@:
    call .Llocal_str_memcpy
.Lstrl_done\@:
    mov rax, rbx
    pop rbx
    ret
.endm

.subsection 223
.balign 32, 0xcc
.globl str_strlcpy
.type str_strlcpy, @function
str_strlcpy:
    push rbx
    mov r11, rdi
    mov r10, rsi
    mov r9, rdx
    strl_finish 0
.size str_strlcpy, . - str_strlcpy

.subsection 224
.balign 64, 0xcc
.space 32, 0xcc
.globl str_strlcat
.type str_strlcat, @function
str_strlcat:
    push rbx
    mov r11, rdi
    mov r10, rsi
    mov r9, rdx
    mov rsi, rdx
    call .Llocal_str_strnlen
    mov rbx, rax
    strl_finish 1
.size str_strlcat, . - str_strlcat

.subsection 225
.balign 64, 0xcc
.globl str_strpbrk
.type str_strpbrk, @function
str_strpbrk:
    /* The strcspn entry is a jump through this slot. Both wrappers
       call it directly and keep their inputs in preserved R10 and R11. */
    mov r10, rdi
    call qword ptr [rip + .Lslot_strcspn]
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
    call qword ptr [rip + .Lslot_strcspn]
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

/* Only strtok_r needs a stack slot. The span functions preserve R10
   and R11. Keep the token in R10 and the delimiter set in R11 or RBX. */
.macro token_return restore
    .if \restore
        pop rbx
    .endif
    ret
.endm

.macro token_scan saved_set, state, restore
    test rdi, rdi
    je .Ltoken_resume\@
.Ltoken_next\@:
    mov r10, rdi
    call qword ptr [rip + .Lslot_strspn]
    lea r10, [r10 + rax]
    cmp byte ptr [r10], 0
    je .Ltoken_empty\@
    mov rdi, r10
    mov rsi, \saved_set
    call qword ptr [rip + .Lslot_strcspn]
    /* Keep the length in RAX through the test and delimiter store. */
    cmp byte ptr [r10 + rax], 0
    je .Ltoken_end\@
    mov byte ptr [r10 + rax], 0
    lea rax, [r10 + rax + 1]
    mov qword ptr [\state], rax
    mov rax, r10
    token_return \restore
.Ltoken_end\@:
    mov qword ptr [\state], 0
    mov rax, r10
    token_return \restore
.Ltoken_empty\@:
    mov qword ptr [\state], 0
    xor eax, eax
    token_return \restore
.Ltoken_resume\@:
    mov rdi, qword ptr [\state]
    test rdi, rdi
    jne .Ltoken_next\@
    xor eax, eax
    token_return \restore
.endm

.subsection 227
.balign 64, 0xcc
.globl str_strtok_r
.type str_strtok_r, @function
str_strtok_r:
    push rbx
    mov rbx, rsi
    mov r11, rdx
    token_scan rbx, r11, 1
.size str_strtok_r, . - str_strtok_r

.subsection 228
.balign 64, 0xcc
.globl str_strtok
.type str_strtok, @function
str_strtok:
    mov r11, rsi
    token_scan r11, "rip + strtok_last", 0
.size str_strtok, . - str_strtok
