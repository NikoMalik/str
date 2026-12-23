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

.macro move_forward_tail
    cmp rdx, qword ptr [rip + copy_of_cut_2]
    ja 1f
    jmp qword ptr [rip + .Lslot_copy_of_2]
1:
    cmp rdx, qword ptr [rip + copy_of_cut_3]
    ja 2f
    jmp qword ptr [rip + copy_of_slot_3]
2:
    jmp qword ptr [rip + copy_of_slot_4]
.endm

.subsection 1
.balign 64, 0xcc
.globl str_memmove
.type str_memmove, @function
str_memmove:
.Llocal_str_memmove:
    cmp rdx, 32
    ja .Lstr_memmove_0
    cmp rdx, 8
    jb .Lstr_memmove_1
    cmp rdx, 16
    jb .Lstr_memmove_2
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lstr_memmove_0:
    cmp rdx, 64
    jbe .Lstr_memmove_pair
    jmp qword ptr [rip + .Lslot_memmove]
.Lstr_memmove_1:
    cmp rdx, 4
    jb .Lstr_memmove_3
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lstr_memmove_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lstr_memmove_3:
    .balign 32
    cmp rdx, 2
    jb .Lstr_memmove_4
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lstr_memmove_4:
    test rdx, rdx
    je .Lstr_memmove_5
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lstr_memmove_5:
    mov rax, rdi
    ret
.Lstr_memmove_pair:
    movdqu xmm3, xmmword ptr [rsi]
    movdqu xmm2, xmmword ptr [rsi + 16]
    movdqu xmm1, xmmword ptr [rsi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm3
    movdqu xmmword ptr [rdi + 16], xmm2
    movdqu xmmword ptr [rdi + rdx - 32], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.size str_memmove, . - str_memmove

.subsection 19
.balign 64, 0xcc
.type base.memmove_sse2, @function
base.memmove_sse2:
    cmp rdx, 64
    ja .Lbase.memmove_sse2_3
    cmp rdx, 32
    ja .Lbase.memmove_sse2_0
    cmp rdx, 8
    jb .Lbase.memmove_sse2_1
    cmp rdx, 16
    jb .Lbase.memmove_sse2_2
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lbase.memmove_sse2_0:
    cmp rdx, 64
    ja .Lbase.memmove_sse2_3
    movdqu xmm3, xmmword ptr [rsi]
    movdqu xmm2, xmmword ptr [rsi + 16]
    movdqu xmm1, xmmword ptr [rsi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm3
    movdqu xmmword ptr [rdi + 16], xmm2
    movdqu xmmword ptr [rdi + rdx - 32], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lbase.memmove_sse2_1:
    cmp rdx, 4
    {disp32} jb .Lbase.memmove_sse2_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lbase.memmove_sse2_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lbase.memmove_sse2_3:
    cmp rdx, 128
    ja .Lbase.memmove_sse2_5
    movdqu xmm7, xmmword ptr [rsi]
    movdqu xmm6, xmmword ptr [rsi + 16]
    movdqu xmm5, xmmword ptr [rsi + 32]
    movdqu xmm4, xmmword ptr [rsi + 48]
    movdqu xmm3, xmmword ptr [rsi + rdx - 64]
    movdqu xmm2, xmmword ptr [rsi + rdx - 48]
    movdqu xmm1, xmmword ptr [rsi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm7
    movdqu xmmword ptr [rdi + 16], xmm6
    movdqu xmmword ptr [rdi + 32], xmm5
    movdqu xmmword ptr [rdi + 48], xmm4
    movdqu xmmword ptr [rdi + rdx - 64], xmm3
    movdqu xmmword ptr [rdi + rdx - 48], xmm2
    movdqu xmmword ptr [rdi + rdx - 32], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lbase.memmove_sse2_4:
    cmp rdx, 2
    jb .Lbase.memmove_sse2_8
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lbase.memmove_sse2_5:
    mov rax, rdi
    sub rax, rsi
    cmp rax, rdx
    jae .Lbase.memmove_sse2_9
    cmp rdx, 512
    ja .Lbase.memmove_sse2_12
    lea rax, [rdi + rdx]
    lea rcx, [rax - 1]
    and rcx, -16
    mov r8, rcx
    sub r8, rdi
    movdqu xmm8, xmmword ptr [rsi]
    movdqu xmm7, xmmword ptr [rsi + 16]
    movdqu xmm6, xmmword ptr [rsi + 32]
    movdqu xmm5, xmmword ptr [rsi + 48]
    movdqu xmm4, xmmword ptr [rsi + rdx - 16]
    lea rax, [rdi + 64]
    lea rsi, [rsi + r8]
    cmp rcx, rax
    jbe .Lbase.memmove_sse2_7
    .balign 16
.Lbase.memmove_sse2_6:
    lea r8, [rcx - 64]
    movdqu xmm3, xmmword ptr [rsi - 16]
    movdqu xmm2, xmmword ptr [rsi - 32]
    movdqu xmm1, xmmword ptr [rsi - 48]
    movdqu xmm0, xmmword ptr [rsi - 64]
    movdqa xmmword ptr [rcx - 16], xmm3
    movdqa xmmword ptr [rcx - 32], xmm2
    movdqa xmmword ptr [rcx - 48], xmm1
    movdqa xmmword ptr [r8], xmm0
    add rsi, -64
    mov rcx, r8
    cmp r8, rax
    ja .Lbase.memmove_sse2_6
.Lbase.memmove_sse2_7:
    movdqu xmmword ptr [rdi + rdx - 16], xmm4
    movdqu xmmword ptr [rdi + 48], xmm5
    movdqu xmmword ptr [rdi + 32], xmm6
    movdqu xmmword ptr [rdi + 16], xmm7
    movdqu xmmword ptr [rdi], xmm8
    mov rax, rdi
    ret
.Lbase.memmove_sse2_8:
    test rdx, rdx
    je .Lbase.memmove_sse2_13
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lbase.memmove_sse2_9:
    cmp rdx, 512
    ja .Lbase.memmove_sse2_14
    mov eax, edi
    and eax, 15
    mov ecx, 16
    sub rcx, rax
    lea rax, [rdi + rcx]
    movdqu xmm8, xmmword ptr [rsi]
    movdqu xmm7, xmmword ptr [rsi + rdx - 64]
    movdqu xmm6, xmmword ptr [rsi + rdx - 48]
    movdqu xmm5, xmmword ptr [rsi + rdx - 32]
    movdqu xmm4, xmmword ptr [rsi + rdx - 16]
    lea r8, [rdi + rdx]
    lea rdx, [r8 - 64]
    lea rcx, [rsi + rcx]
    cmp rax, rdx
    jae .Lbase.memmove_sse2_11
    .balign 16
.Lbase.memmove_sse2_10:
    movdqu xmm3, xmmword ptr [rcx]
    movdqu xmm2, xmmword ptr [rcx + 16]
    movdqu xmm1, xmmword ptr [rcx + 32]
    movdqu xmm0, xmmword ptr [rcx + 48]
    movdqa xmmword ptr [rax], xmm3
    movdqa xmmword ptr [rax + 16], xmm2
    movdqa xmmword ptr [rax + 32], xmm1
    movdqa xmmword ptr [rax + 48], xmm0
    add rax, 64
    add rcx, 64
    cmp rax, rdx
    jb .Lbase.memmove_sse2_10
.Lbase.memmove_sse2_11:
    movdqu xmmword ptr [rdx], xmm7
    movdqu xmmword ptr [r8 - 48], xmm6
    movdqu xmmword ptr [r8 - 32], xmm5
    movdqu xmmword ptr [r8 - 16], xmm4
    movdqu xmmword ptr [rdi], xmm8
    mov rax, rdi
    ret
.Lbase.memmove_sse2_12:
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_0]
    ja .Lbase.memmove_sse2_15
    jmp qword ptr [rip + .Lslot_copy_ob_0]
.Lbase.memmove_sse2_13:
    mov rax, rdi
    ret
.Lbase.memmove_sse2_14:
    mov rax, rsi
    sub rax, rdi
    cmp rax, rdx
    jae .Lbase.memmove_sse2_16
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_0]
    ja .Lbase.memmove_sse2_17
    jmp qword ptr [rip + .Lslot_copy_of_0]
.Lbase.memmove_sse2_15:
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_1]
    ja .Lbase.memmove_sse2_18
    jmp qword ptr [rip + .Lslot_copy_ob_1]
.Lbase.memmove_sse2_16:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lbase.memmove_sse2_19
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Lbase.memmove_sse2_17:
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_1]
    ja .Lbase.memmove_sse2_20
    jmp qword ptr [rip + .Lslot_copy_of_1]
.Lbase.memmove_sse2_18:
    jmp qword ptr [rip + .Lslot_copy_ob_2]
.Lbase.memmove_sse2_19:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Lbase.memmove_sse2_21
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Lbase.memmove_sse2_20:
    move_forward_tail
.Lbase.memmove_sse2_21:
    jmp qword ptr [rip + .Lslot_copy_no_2]
.size base.memmove_sse2, . - base.memmove_sse2

.subsection 31
.balign 64, 0xcc
.type sse42.memmove_sse2, @function
sse42.memmove_sse2:
    cmp rdx, 64
    ja .Lsse42.memmove_sse2_3
    cmp rdx, 32
    ja .Lsse42.memmove_sse2_0
    cmp rdx, 8
    jb .Lsse42.memmove_sse2_1
    cmp rdx, 16
    jb .Lsse42.memmove_sse2_2
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lsse42.memmove_sse2_0:
    cmp rdx, 64
    ja .Lsse42.memmove_sse2_3
    movdqu xmm3, xmmword ptr [rsi]
    movdqu xmm2, xmmword ptr [rsi + 16]
    movdqu xmm1, xmmword ptr [rsi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm3
    movdqu xmmword ptr [rdi + 16], xmm2
    movdqu xmmword ptr [rdi + rdx - 32], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lsse42.memmove_sse2_1:
    cmp rdx, 4
    {disp32} jb .Lsse42.memmove_sse2_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lsse42.memmove_sse2_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lsse42.memmove_sse2_3:
    cmp rdx, 128
    ja .Lsse42.memmove_sse2_5
    movdqu xmm7, xmmword ptr [rsi]
    movdqu xmm6, xmmword ptr [rsi + 16]
    movdqu xmm5, xmmword ptr [rsi + 32]
    movdqu xmm4, xmmword ptr [rsi + 48]
    movdqu xmm3, xmmword ptr [rsi + rdx - 64]
    movdqu xmm2, xmmword ptr [rsi + rdx - 48]
    movdqu xmm1, xmmword ptr [rsi + rdx - 32]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm7
    movdqu xmmword ptr [rdi + 16], xmm6
    movdqu xmmword ptr [rdi + 32], xmm5
    movdqu xmmword ptr [rdi + 48], xmm4
    movdqu xmmword ptr [rdi + rdx - 64], xmm3
    movdqu xmmword ptr [rdi + rdx - 48], xmm2
    movdqu xmmword ptr [rdi + rdx - 32], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lsse42.memmove_sse2_4:
    cmp rdx, 2
    jb .Lsse42.memmove_sse2_8
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lsse42.memmove_sse2_5:
    mov rax, rdi
    sub rax, rsi
    cmp rax, rdx
    jae .Lsse42.memmove_sse2_9
    cmp rdx, 512
    ja .Lsse42.memmove_sse2_12
    lea rax, [rdi + rdx]
    lea rcx, [rax - 1]
    and rcx, -16
    mov r8, rcx
    sub r8, rdi
    movdqu xmm8, xmmword ptr [rsi]
    movdqu xmm7, xmmword ptr [rsi + 16]
    movdqu xmm6, xmmword ptr [rsi + 32]
    movdqu xmm5, xmmword ptr [rsi + 48]
    movdqu xmm4, xmmword ptr [rsi + rdx - 16]
    lea rax, [rdi + 64]
    lea rsi, [rsi + r8]
    cmp rcx, rax
    jbe .Lsse42.memmove_sse2_7
    .balign 16
.Lsse42.memmove_sse2_6:
    lea r8, [rcx - 64]
    movdqu xmm3, xmmword ptr [rsi - 16]
    movdqu xmm2, xmmword ptr [rsi - 32]
    movdqu xmm1, xmmword ptr [rsi - 48]
    movdqu xmm0, xmmword ptr [rsi - 64]
    movdqa xmmword ptr [rcx - 16], xmm3
    movdqa xmmword ptr [rcx - 32], xmm2
    movdqa xmmword ptr [rcx - 48], xmm1
    movdqa xmmword ptr [r8], xmm0
    add rsi, -64
    mov rcx, r8
    cmp r8, rax
    ja .Lsse42.memmove_sse2_6
.Lsse42.memmove_sse2_7:
    movdqu xmmword ptr [rdi + rdx - 16], xmm4
    movdqu xmmword ptr [rdi + 48], xmm5
    movdqu xmmword ptr [rdi + 32], xmm6
    movdqu xmmword ptr [rdi + 16], xmm7
    movdqu xmmword ptr [rdi], xmm8
    mov rax, rdi
    ret
.Lsse42.memmove_sse2_8:
    test rdx, rdx
    je .Lsse42.memmove_sse2_13
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lsse42.memmove_sse2_9:
    cmp rdx, 512
    ja .Lsse42.memmove_sse2_14
    mov eax, edi
    and eax, 15
    mov ecx, 16
    sub rcx, rax
    lea rax, [rdi + rcx]
    movdqu xmm8, xmmword ptr [rsi]
    movdqu xmm7, xmmword ptr [rsi + rdx - 64]
    movdqu xmm6, xmmword ptr [rsi + rdx - 48]
    movdqu xmm5, xmmword ptr [rsi + rdx - 32]
    movdqu xmm4, xmmword ptr [rsi + rdx - 16]
    lea r8, [rdi + rdx]
    lea rdx, [r8 - 64]
    lea rcx, [rsi + rcx]
    cmp rax, rdx
    jae .Lsse42.memmove_sse2_11
    .balign 16
.Lsse42.memmove_sse2_10:
    movdqu xmm3, xmmword ptr [rcx]
    movdqu xmm2, xmmword ptr [rcx + 16]
    movdqu xmm1, xmmword ptr [rcx + 32]
    movdqu xmm0, xmmword ptr [rcx + 48]
    movdqa xmmword ptr [rax], xmm3
    movdqa xmmword ptr [rax + 16], xmm2
    movdqa xmmword ptr [rax + 32], xmm1
    movdqa xmmword ptr [rax + 48], xmm0
    add rax, 64
    add rcx, 64
    cmp rax, rdx
    jb .Lsse42.memmove_sse2_10
.Lsse42.memmove_sse2_11:
    movdqu xmmword ptr [rdx], xmm7
    movdqu xmmword ptr [r8 - 48], xmm6
    movdqu xmmword ptr [r8 - 32], xmm5
    movdqu xmmword ptr [r8 - 16], xmm4
    movdqu xmmword ptr [rdi], xmm8
    mov rax, rdi
    ret
.Lsse42.memmove_sse2_12:
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_0]
    ja .Lsse42.memmove_sse2_15
    jmp qword ptr [rip + .Lslot_copy_ob_0]
.Lsse42.memmove_sse2_13:
    mov rax, rdi
    ret
.Lsse42.memmove_sse2_14:
    mov rax, rsi
    sub rax, rdi
    cmp rax, rdx
    jae .Lsse42.memmove_sse2_16
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_0]
    ja .Lsse42.memmove_sse2_17
    jmp qword ptr [rip + .Lslot_copy_of_0]
.Lsse42.memmove_sse2_15:
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_1]
    ja .Lsse42.memmove_sse2_18
    jmp qword ptr [rip + .Lslot_copy_ob_1]
.Lsse42.memmove_sse2_16:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lsse42.memmove_sse2_19
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Lsse42.memmove_sse2_17:
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_1]
    ja .Lsse42.memmove_sse2_20
    jmp qword ptr [rip + .Lslot_copy_of_1]
.Lsse42.memmove_sse2_18:
    jmp qword ptr [rip + .Lslot_copy_ob_2]
.Lsse42.memmove_sse2_19:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Lsse42.memmove_sse2_21
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Lsse42.memmove_sse2_20:
    move_forward_tail
.Lsse42.memmove_sse2_21:
    jmp qword ptr [rip + .Lslot_copy_no_2]
.size sse42.memmove_sse2, . - sse42.memmove_sse2

.subsection 43
.balign 64, 0xcc
.type avx2.memmove_avx2, @function
avx2.memmove_avx2:
    cmp rdx, 64
    ja .Lavx2.memmove_avx2_3
    cmp rdx, 32
    ja .Lavx2.memmove_avx2_0
    cmp rdx, 8
    jb .Lavx2.memmove_avx2_1
    cmp rdx, 16
    jb .Lavx2.memmove_avx2_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2.memmove_avx2_0:
    cmp rdx, 64
    ja .Lavx2.memmove_avx2_3
    vmovdqu xmm3, xmmword ptr [rsi]
    vmovdqu xmm2, xmmword ptr [rsi + 16]
    vmovdqu xmm1, xmmword ptr [rsi + rdx - 32]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm3
    vmovdqu xmmword ptr [rdi + 16], xmm2
    vmovdqu xmmword ptr [rdi + rdx - 32], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2.memmove_avx2_1:
    cmp rdx, 4
    jb .Lavx2.memmove_avx2_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lavx2.memmove_avx2_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lavx2.memmove_avx2_3:
    cmp rdx, 128
    ja .Lavx2.memmove_avx2_5
    vmovdqu ymm3, ymmword ptr [rsi]
    vmovdqu ymm2, ymmword ptr [rsi + 32]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm3
    vmovdqu ymmword ptr [rdi + 32], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.memmove_avx2_4:
    cmp rdx, 2
    jb .Lavx2.memmove_avx2_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lavx2.memmove_avx2_5:
    cmp rdx, 256
    ja .Lavx2.memmove_avx2_7
    vmovdqu ymm7, ymmword ptr [rsi]
    vmovdqu ymm6, ymmword ptr [rsi + 32]
    vmovdqu ymm5, ymmword ptr [rsi + 64]
    vmovdqu ymm4, ymmword ptr [rsi + 96]
    vmovdqu ymm3, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm2, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm7
    vmovdqu ymmword ptr [rdi + 32], ymm6
    vmovdqu ymmword ptr [rdi + 64], ymm5
    vmovdqu ymmword ptr [rdi + 96], ymm4
    vmovdqu ymmword ptr [rdi + rdx - 128], ymm3
    vmovdqu ymmword ptr [rdi + rdx - 96], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.memmove_avx2_6:
    test rdx, rdx
    je .Lavx2.memmove_avx2_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lavx2.memmove_avx2_7:
    cmp rdx, 512
    ja .Lavx2.memmove_avx2_9
    vmovdqu ymm15, ymmword ptr [rsi]
    vmovdqu ymm14, ymmword ptr [rsi + 32]
    vmovdqu ymm13, ymmword ptr [rsi + 64]
    vmovdqu ymm12, ymmword ptr [rsi + 96]
    vmovdqu ymm11, ymmword ptr [rsi + 128]
    vmovdqu ymm10, ymmword ptr [rsi + 160]
    vmovdqu ymm9, ymmword ptr [rsi + 192]
    vmovdqu ymm8, ymmword ptr [rsi + 224]
    vmovdqu ymm7, ymmword ptr [rsi + rdx - 256]
    vmovdqu ymm6, ymmword ptr [rsi + rdx - 224]
    vmovdqu ymm5, ymmword ptr [rsi + rdx - 192]
    vmovdqu ymm4, ymmword ptr [rsi + rdx - 160]
    vmovdqu ymm3, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm2, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm15
    vmovdqu ymmword ptr [rdi + 32], ymm14
    vmovdqu ymmword ptr [rdi + 64], ymm13
    vmovdqu ymmword ptr [rdi + 96], ymm12
    vmovdqu ymmword ptr [rdi + 128], ymm11
    vmovdqu ymmword ptr [rdi + 160], ymm10
    vmovdqu ymmword ptr [rdi + 192], ymm9
    vmovdqu ymmword ptr [rdi + 224], ymm8
    vmovdqu ymmword ptr [rdi + rdx - 256], ymm7
    vmovdqu ymmword ptr [rdi + rdx - 224], ymm6
    vmovdqu ymmword ptr [rdi + rdx - 192], ymm5
    vmovdqu ymmword ptr [rdi + rdx - 160], ymm4
    vmovdqu ymmword ptr [rdi + rdx - 128], ymm3
    vmovdqu ymmword ptr [rdi + rdx - 96], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.memmove_avx2_8:
    mov rax, rdi
    ret
.Lavx2.memmove_avx2_9:
    mov rax, rdi
    sub rax, rsi
    cmp rax, rdx
    jae .Lavx2.memmove_avx2_10
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_0]
    ja .Lavx2.memmove_avx2_11
    jmp qword ptr [rip + .Lslot_copy_ob_0]
.Lavx2.memmove_avx2_10:
    mov rax, rsi
    sub rax, rdi
    cmp rax, rdx
    jae .Lavx2.memmove_avx2_12
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_0]
    ja .Lavx2.memmove_avx2_13
    jmp qword ptr [rip + .Lslot_copy_of_0]
.Lavx2.memmove_avx2_11:
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_1]
    ja .Lavx2.memmove_avx2_14
    jmp qword ptr [rip + .Lslot_copy_ob_1]
.Lavx2.memmove_avx2_12:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lavx2.memmove_avx2_15
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Lavx2.memmove_avx2_13:
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_1]
    ja .Lavx2.memmove_avx2_16
    jmp qword ptr [rip + .Lslot_copy_of_1]
.Lavx2.memmove_avx2_14:
    jmp qword ptr [rip + .Lslot_copy_ob_2]
.Lavx2.memmove_avx2_15:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Lavx2.memmove_avx2_17
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Lavx2.memmove_avx2_16:
    move_forward_tail
.Lavx2.memmove_avx2_17:
    jmp qword ptr [rip + .Lslot_copy_no_2]
.size avx2.memmove_avx2, . - avx2.memmove_avx2

.subsection 55
.balign 64, 0xcc
.type avx2_jcc.memmove_avx2_jcc, @function
avx2_jcc.memmove_avx2_jcc:
    cmp rdx, 64
    ja .Lavx2_jcc.memmove_avx2_jcc_3
    cmp rdx, 32
    ja .Lavx2_jcc.memmove_avx2_jcc_0
    cmp rdx, 8
    jb .Lavx2_jcc.memmove_avx2_jcc_1
    cmp rdx, 16
    jb .Lavx2_jcc.memmove_avx2_jcc_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2_jcc.memmove_avx2_jcc_0:
    cmp rdx, 64
    ja .Lavx2_jcc.memmove_avx2_jcc_3
    vmovdqu xmm3, xmmword ptr [rsi]
    vmovdqu xmm2, xmmword ptr [rsi + 16]
    vmovdqu xmm1, xmmword ptr [rsi + rdx - 32]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm3
    vmovdqu xmmword ptr [rdi + 16], xmm2
    vmovdqu xmmword ptr [rdi + rdx - 32], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2_jcc.memmove_avx2_jcc_1:
    .balign 32
    cmp rdx, 4
    jb .Lavx2_jcc.memmove_avx2_jcc_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lavx2_jcc.memmove_avx2_jcc_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lavx2_jcc.memmove_avx2_jcc_3:
    cmp rdx, 128
    ja .Lavx2_jcc.memmove_avx2_jcc_5
    vmovdqu ymm3, ymmword ptr [rsi]
    vmovdqu ymm2, ymmword ptr [rsi + 32]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm3
    vmovdqu ymmword ptr [rdi + 32], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.memmove_avx2_jcc_4:
    cmp rdx, 2
    jb .Lavx2_jcc.memmove_avx2_jcc_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lavx2_jcc.memmove_avx2_jcc_5:
    .balign 32
    cmp rdx, 256
    ja .Lavx2_jcc.memmove_avx2_jcc_7
    vmovdqu ymm7, ymmword ptr [rsi]
    vmovdqu ymm6, ymmword ptr [rsi + 32]
    vmovdqu ymm5, ymmword ptr [rsi + 64]
    vmovdqu ymm4, ymmword ptr [rsi + 96]
    vmovdqu ymm3, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm2, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm7
    vmovdqu ymmword ptr [rdi + 32], ymm6
    vmovdqu ymmword ptr [rdi + 64], ymm5
    vmovdqu ymmword ptr [rdi + 96], ymm4
    vmovdqu ymmword ptr [rdi + rdx - 128], ymm3
    vmovdqu ymmword ptr [rdi + rdx - 96], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.memmove_avx2_jcc_6:
    test rdx, rdx
    je .Lavx2_jcc.memmove_avx2_jcc_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lavx2_jcc.memmove_avx2_jcc_7:
    .balign 32
    cmp rdx, 512
    ja .Lavx2_jcc.memmove_avx2_jcc_9
    vmovdqu ymm15, ymmword ptr [rsi]
    vmovdqu ymm14, ymmword ptr [rsi + 32]
    vmovdqu ymm13, ymmword ptr [rsi + 64]
    vmovdqu ymm12, ymmword ptr [rsi + 96]
    vmovdqu ymm11, ymmword ptr [rsi + 128]
    vmovdqu ymm10, ymmword ptr [rsi + 160]
    vmovdqu ymm9, ymmword ptr [rsi + 192]
    vmovdqu ymm8, ymmword ptr [rsi + 224]
    vmovdqu ymm7, ymmword ptr [rsi + rdx - 256]
    vmovdqu ymm6, ymmword ptr [rsi + rdx - 224]
    vmovdqu ymm5, ymmword ptr [rsi + rdx - 192]
    vmovdqu ymm4, ymmword ptr [rsi + rdx - 160]
    vmovdqu ymm3, ymmword ptr [rsi + rdx - 128]
    vmovdqu ymm2, ymmword ptr [rsi + rdx - 96]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm15
    vmovdqu ymmword ptr [rdi + 32], ymm14
    vmovdqu ymmword ptr [rdi + 64], ymm13
    vmovdqu ymmword ptr [rdi + 96], ymm12
    vmovdqu ymmword ptr [rdi + 128], ymm11
    vmovdqu ymmword ptr [rdi + 160], ymm10
    vmovdqu ymmword ptr [rdi + 192], ymm9
    vmovdqu ymmword ptr [rdi + 224], ymm8
    vmovdqu ymmword ptr [rdi + rdx - 256], ymm7
    vmovdqu ymmword ptr [rdi + rdx - 224], ymm6
    vmovdqu ymmword ptr [rdi + rdx - 192], ymm5
    vmovdqu ymmword ptr [rdi + rdx - 160], ymm4
    vmovdqu ymmword ptr [rdi + rdx - 128], ymm3
    vmovdqu ymmword ptr [rdi + rdx - 96], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.memmove_avx2_jcc_8:
    mov rax, rdi
    ret
.Lavx2_jcc.memmove_avx2_jcc_9:
    mov rax, rdi
    sub rax, rsi
    .balign 32
    cmp rax, rdx
    jae .Lavx2_jcc.memmove_avx2_jcc_10
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_0]
    ja .Lavx2_jcc.memmove_avx2_jcc_11
    jmp qword ptr [rip + .Lslot_copy_ob_0]
.Lavx2_jcc.memmove_avx2_jcc_10:
    mov rax, rsi
    sub rax, rdi
    cmp rax, rdx
    jae .Lavx2_jcc.memmove_avx2_jcc_12
    .balign 32
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_0]
    ja .Lavx2_jcc.memmove_avx2_jcc_13
    jmp qword ptr [rip + .Lslot_copy_of_0]
.Lavx2_jcc.memmove_avx2_jcc_11:
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_1]
    ja .Lavx2_jcc.memmove_avx2_jcc_14
    jmp qword ptr [rip + .Lslot_copy_ob_1]
.Lavx2_jcc.memmove_avx2_jcc_12:
    .balign 32
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lavx2_jcc.memmove_avx2_jcc_15
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Lavx2_jcc.memmove_avx2_jcc_13:
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_1]
    ja .Lavx2_jcc.memmove_avx2_jcc_16
    jmp qword ptr [rip + .Lslot_copy_of_1]
.Lavx2_jcc.memmove_avx2_jcc_14:
    .balign 32
    jmp qword ptr [rip + .Lslot_copy_ob_2]
.Lavx2_jcc.memmove_avx2_jcc_15:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Lavx2_jcc.memmove_avx2_jcc_17
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Lavx2_jcc.memmove_avx2_jcc_16:
    .p2align 5
    move_forward_tail
.Lavx2_jcc.memmove_avx2_jcc_17:
    .balign 32
    jmp qword ptr [rip + .Lslot_copy_no_2]
.size avx2_jcc.memmove_avx2_jcc, . - avx2_jcc.memmove_avx2_jcc

.subsection 67
.balign 64, 0xcc
.type evex.memmove_evex, @function
evex.memmove_evex:
    cmp rdx, 64
    ja .Levex.memmove_evex_3
    cmp rdx, 32
    ja .Levex.memmove_evex_0
    cmp rdx, 8
    jb .Levex.memmove_evex_1
    cmp rdx, 16
    jb .Levex.memmove_evex_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Levex.memmove_evex_0:
    cmp rdx, 64
    ja .Levex.memmove_evex_3
    vmovdqu64 ymm17, ymmword ptr [rsi]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex.memmove_evex_1:
    cmp rdx, 4
    jb .Levex.memmove_evex_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Levex.memmove_evex_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Levex.memmove_evex_3:
    cmp rdx, 128
    ja .Levex.memmove_evex_5
    vmovdqu64 ymm19, ymmword ptr [rsi]
    vmovdqu64 ymm18, ymmword ptr [rsi + 32]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm19
    vmovdqu64 ymmword ptr [rdi + 32], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex.memmove_evex_4:
    cmp rdx, 2
    jb .Levex.memmove_evex_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Levex.memmove_evex_5:
    cmp rdx, 256
    {disp32} ja .Levex.memmove_evex_7
    vmovdqu64 ymm23, ymmword ptr [rsi]
    vmovdqu64 ymm22, ymmword ptr [rsi + 32]
    vmovdqu64 ymm21, ymmword ptr [rsi + 64]
    vmovdqu64 ymm20, ymmword ptr [rsi + 96]
    vmovdqu64 ymm19, ymmword ptr [rsi + rdx - 128]
    vmovdqu64 ymm18, ymmword ptr [rsi + rdx - 96]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm23
    vmovdqu64 ymmword ptr [rdi + 32], ymm22
    vmovdqu64 ymmword ptr [rdi + 64], ymm21
    vmovdqu64 ymmword ptr [rdi + 96], ymm20
    vmovdqu64 ymmword ptr [rdi + rdx - 128], ymm19
    vmovdqu64 ymmword ptr [rdi + rdx - 96], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex.memmove_evex_6:
    test rdx, rdx
    je .Levex.memmove_evex_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Levex.memmove_evex_7:
    cmp rdx, 512
    ja .Levex.memmove_evex_9
    vmovdqu64 ymm31, ymmword ptr [rsi]
    vmovdqu64 ymm30, ymmword ptr [rsi + 32]
    vmovdqu64 ymm29, ymmword ptr [rsi + 64]
    vmovdqu64 ymm28, ymmword ptr [rsi + 96]
    vmovdqu64 ymm27, ymmword ptr [rsi + 128]
    vmovdqu64 ymm26, ymmword ptr [rsi + 160]
    vmovdqu64 ymm25, ymmword ptr [rsi + 192]
    vmovdqu64 ymm24, ymmword ptr [rsi + 224]
    vmovdqu64 ymm23, ymmword ptr [rsi + rdx - 256]
    vmovdqu64 ymm22, ymmword ptr [rsi + rdx - 224]
    vmovdqu64 ymm21, ymmword ptr [rsi + rdx - 192]
    vmovdqu64 ymm20, ymmword ptr [rsi + rdx - 160]
    vmovdqu64 ymm19, ymmword ptr [rsi + rdx - 128]
    vmovdqu64 ymm18, ymmword ptr [rsi + rdx - 96]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm31
    vmovdqu64 ymmword ptr [rdi + 32], ymm30
    vmovdqu64 ymmword ptr [rdi + 64], ymm29
    vmovdqu64 ymmword ptr [rdi + 96], ymm28
    vmovdqu64 ymmword ptr [rdi + 128], ymm27
    vmovdqu64 ymmword ptr [rdi + 160], ymm26
    vmovdqu64 ymmword ptr [rdi + 192], ymm25
    vmovdqu64 ymmword ptr [rdi + 224], ymm24
    vmovdqu64 ymmword ptr [rdi + rdx - 256], ymm23
    vmovdqu64 ymmword ptr [rdi + rdx - 224], ymm22
    vmovdqu64 ymmword ptr [rdi + rdx - 192], ymm21
    vmovdqu64 ymmword ptr [rdi + rdx - 160], ymm20
    vmovdqu64 ymmword ptr [rdi + rdx - 128], ymm19
    vmovdqu64 ymmword ptr [rdi + rdx - 96], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex.memmove_evex_8:
    mov rax, rdi
    ret
.Levex.memmove_evex_9:
    mov rax, rdi
    sub rax, rsi
    cmp rax, rdx
    jae .Levex.memmove_evex_10
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_0]
    ja .Levex.memmove_evex_11
    jmp qword ptr [rip + .Lslot_copy_ob_0]
.Levex.memmove_evex_10:
    mov rax, rsi
    sub rax, rdi
    cmp rax, rdx
    jae .Levex.memmove_evex_12
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_0]
    ja .Levex.memmove_evex_13
    jmp qword ptr [rip + .Lslot_copy_of_0]
.Levex.memmove_evex_11:
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_1]
    ja .Levex.memmove_evex_14
    jmp qword ptr [rip + .Lslot_copy_ob_1]
.Levex.memmove_evex_12:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Levex.memmove_evex_15
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Levex.memmove_evex_13:
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_1]
    ja .Levex.memmove_evex_16
    jmp qword ptr [rip + .Lslot_copy_of_1]
.Levex.memmove_evex_14:
    jmp qword ptr [rip + .Lslot_copy_ob_2]
.Levex.memmove_evex_15:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Levex.memmove_evex_17
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Levex.memmove_evex_16:
    move_forward_tail
.Levex.memmove_evex_17:
    jmp qword ptr [rip + .Lslot_copy_no_2]
.size evex.memmove_evex, . - evex.memmove_evex

.subsection 79
.balign 64, 0xcc
.type evex_jcc.memmove_evex_jcc, @function
evex_jcc.memmove_evex_jcc:
    cmp rdx, 64
    ja .Levex_jcc.memmove_evex_jcc_3
    cmp rdx, 32
    ja .Levex_jcc.memmove_evex_jcc_0
    cmp rdx, 8
    jb .Levex_jcc.memmove_evex_jcc_1
    cmp rdx, 16
    jb .Levex_jcc.memmove_evex_jcc_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Levex_jcc.memmove_evex_jcc_0:
    cmp rdx, 64
    ja .Levex_jcc.memmove_evex_jcc_3
    vmovdqu64 ymm17, ymmword ptr [rsi]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
    .p2align 4
.Levex_jcc.memmove_evex_jcc_1:
    cmp rdx, 4
    jb .Levex_jcc.memmove_evex_jcc_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Levex_jcc.memmove_evex_jcc_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Levex_jcc.memmove_evex_jcc_3:
    .balign 32
    cmp rdx, 128
    ja .Levex_jcc.memmove_evex_jcc_5
    vmovdqu64 ymm19, ymmword ptr [rsi]
    vmovdqu64 ymm18, ymmword ptr [rsi + 32]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm19
    vmovdqu64 ymmword ptr [rdi + 32], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex_jcc.memmove_evex_jcc_4:
    cmp rdx, 2
    jb .Levex_jcc.memmove_evex_jcc_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Levex_jcc.memmove_evex_jcc_5:
    cmp rdx, 256
    {disp32} ja .Levex_jcc.memmove_evex_jcc_7
    vmovdqu64 ymm23, ymmword ptr [rsi]
    vmovdqu64 ymm22, ymmword ptr [rsi + 32]
    vmovdqu64 ymm21, ymmword ptr [rsi + 64]
    vmovdqu64 ymm20, ymmword ptr [rsi + 96]
    vmovdqu64 ymm19, ymmword ptr [rsi + rdx - 128]
    vmovdqu64 ymm18, ymmword ptr [rsi + rdx - 96]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm23
    vmovdqu64 ymmword ptr [rdi + 32], ymm22
    vmovdqu64 ymmword ptr [rdi + 64], ymm21
    vmovdqu64 ymmword ptr [rdi + 96], ymm20
    vmovdqu64 ymmword ptr [rdi + rdx - 128], ymm19
    vmovdqu64 ymmword ptr [rdi + rdx - 96], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex_jcc.memmove_evex_jcc_6:
    test rdx, rdx
    je .Levex_jcc.memmove_evex_jcc_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Levex_jcc.memmove_evex_jcc_7:
    .balign 32
    cmp rdx, 512
    ja .Levex_jcc.memmove_evex_jcc_9
    vmovdqu64 ymm31, ymmword ptr [rsi]
    vmovdqu64 ymm30, ymmword ptr [rsi + 32]
    vmovdqu64 ymm29, ymmword ptr [rsi + 64]
    vmovdqu64 ymm28, ymmword ptr [rsi + 96]
    vmovdqu64 ymm27, ymmword ptr [rsi + 128]
    vmovdqu64 ymm26, ymmword ptr [rsi + 160]
    vmovdqu64 ymm25, ymmword ptr [rsi + 192]
    vmovdqu64 ymm24, ymmword ptr [rsi + 224]
    vmovdqu64 ymm23, ymmword ptr [rsi + rdx - 256]
    vmovdqu64 ymm22, ymmword ptr [rsi + rdx - 224]
    vmovdqu64 ymm21, ymmword ptr [rsi + rdx - 192]
    vmovdqu64 ymm20, ymmword ptr [rsi + rdx - 160]
    vmovdqu64 ymm19, ymmword ptr [rsi + rdx - 128]
    vmovdqu64 ymm18, ymmword ptr [rsi + rdx - 96]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm31
    vmovdqu64 ymmword ptr [rdi + 32], ymm30
    vmovdqu64 ymmword ptr [rdi + 64], ymm29
    vmovdqu64 ymmword ptr [rdi + 96], ymm28
    vmovdqu64 ymmword ptr [rdi + 128], ymm27
    vmovdqu64 ymmword ptr [rdi + 160], ymm26
    vmovdqu64 ymmword ptr [rdi + 192], ymm25
    vmovdqu64 ymmword ptr [rdi + 224], ymm24
    vmovdqu64 ymmword ptr [rdi + rdx - 256], ymm23
    vmovdqu64 ymmword ptr [rdi + rdx - 224], ymm22
    vmovdqu64 ymmword ptr [rdi + rdx - 192], ymm21
    vmovdqu64 ymmword ptr [rdi + rdx - 160], ymm20
    vmovdqu64 ymmword ptr [rdi + rdx - 128], ymm19
    vmovdqu64 ymmword ptr [rdi + rdx - 96], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex_jcc.memmove_evex_jcc_8:
    mov rax, rdi
    ret
.Levex_jcc.memmove_evex_jcc_9:
    mov rax, rdi
    sub rax, rsi
    cmp rax, rdx
    jae .Levex_jcc.memmove_evex_jcc_10
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_0]
    ja .Levex_jcc.memmove_evex_jcc_11
    jmp qword ptr [rip + .Lslot_copy_ob_0]
.Levex_jcc.memmove_evex_jcc_10:
    mov rax, rsi
    sub rax, rdi
    cmp rax, rdx
    jae .Levex_jcc.memmove_evex_jcc_12
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_0]
    ja .Levex_jcc.memmove_evex_jcc_13
    jmp qword ptr [rip + .Lslot_copy_of_0]
.Levex_jcc.memmove_evex_jcc_11:
    .balign 32
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_1]
    ja .Levex_jcc.memmove_evex_jcc_14
    jmp qword ptr [rip + .Lslot_copy_ob_1]
.Levex_jcc.memmove_evex_jcc_12:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Levex_jcc.memmove_evex_jcc_15
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Levex_jcc.memmove_evex_jcc_13:
    .balign 32
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_1]
    ja .Levex_jcc.memmove_evex_jcc_16
    jmp qword ptr [rip + .Lslot_copy_of_1]
.Levex_jcc.memmove_evex_jcc_14:
    jmp qword ptr [rip + .Lslot_copy_ob_2]
.Levex_jcc.memmove_evex_jcc_15:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Levex_jcc.memmove_evex_jcc_17
    .balign 32
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Levex_jcc.memmove_evex_jcc_16:
    .p2align 5
    move_forward_tail
.Levex_jcc.memmove_evex_jcc_17:
    jmp qword ptr [rip + .Lslot_copy_no_2]
.size evex_jcc.memmove_evex_jcc, . - evex_jcc.memmove_evex_jcc

.subsection 91
.balign 64, 0xcc
.type evex512.memmove_evex512, @function
evex512.memmove_evex512:
    cmp rdx, 64
    ja .Levex512.memmove_evex512_3
    cmp rdx, 32
    ja .Levex512.memmove_evex512_0
    cmp rdx, 8
    jb .Levex512.memmove_evex512_1
    cmp rdx, 16
    jb .Levex512.memmove_evex512_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Levex512.memmove_evex512_0:
    cmp rdx, 64
    ja .Levex512.memmove_evex512_3
    vmovdqu64 ymm17, ymmword ptr [rsi]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex512.memmove_evex512_1:
    cmp rdx, 4
    jb .Levex512.memmove_evex512_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Levex512.memmove_evex512_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Levex512.memmove_evex512_3:
    cmp rdx, 128
    ja .Levex512.memmove_evex512_5
    vmovdqu64 zmm17, zmmword ptr [rsi]
    vmovdqu64 zmm16, zmmword ptr [rsi + rdx - 64]
    vmovdqu64 zmmword ptr [rdi], zmm17
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm16
    mov rax, rdi
    ret
.Levex512.memmove_evex512_4:
    cmp rdx, 2
    jb .Levex512.memmove_evex512_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Levex512.memmove_evex512_5:
    cmp rdx, 256
    ja .Levex512.memmove_evex512_7
    vmovdqu64 zmm19, zmmword ptr [rsi]
    vmovdqu64 zmm18, zmmword ptr [rsi + 64]
    vmovdqu64 zmm17, zmmword ptr [rsi + rdx - 128]
    vmovdqu64 zmm16, zmmword ptr [rsi + rdx - 64]
    vmovdqu64 zmmword ptr [rdi], zmm19
    vmovdqu64 zmmword ptr [rdi + 64], zmm18
    vmovdqu64 zmmword ptr [rdi + rdx - 128], zmm17
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm16
    mov rax, rdi
    ret
.Levex512.memmove_evex512_6:
    test rdx, rdx
    {disp32} je .Levex512.memmove_evex512_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Levex512.memmove_evex512_7:
    cmp rdx, 512
    ja .Levex512.memmove_evex512_9
    vmovdqu64 zmm23, zmmword ptr [rsi]
    vmovdqu64 zmm22, zmmword ptr [rsi + 64]
    vmovdqu64 zmm21, zmmword ptr [rsi + 128]
    vmovdqu64 zmm20, zmmword ptr [rsi + 192]
    vmovdqu64 zmm19, zmmword ptr [rsi + rdx - 256]
    vmovdqu64 zmm18, zmmword ptr [rsi + rdx - 192]
    vmovdqu64 zmm17, zmmword ptr [rsi + rdx - 128]
    vmovdqu64 zmm16, zmmword ptr [rsi + rdx - 64]
    vmovdqu64 zmmword ptr [rdi], zmm23
    vmovdqu64 zmmword ptr [rdi + 64], zmm22
    vmovdqu64 zmmword ptr [rdi + 128], zmm21
    vmovdqu64 zmmword ptr [rdi + 192], zmm20
    vmovdqu64 zmmword ptr [rdi + rdx - 256], zmm19
    vmovdqu64 zmmword ptr [rdi + rdx - 192], zmm18
    vmovdqu64 zmmword ptr [rdi + rdx - 128], zmm17
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm16
    mov rax, rdi
    ret
.Levex512.memmove_evex512_8:
    mov rax, rdi
    ret
.Levex512.memmove_evex512_9:
    cmp rdx, 1024
    ja .Lmemmove_evex512_large
    lea ecx, [rdx + 2]
    test cl, 60
    jne 1f
    test dil, 63
    jne .Lmemmove_evex512_large
1:
    mov rax, rdi
.Lcopy_evex512_513_1024:
    .irp reg, 16, 17, 18, 19, 20, 21, 22, 23
        vmovdqu64 zmm\reg, zmmword ptr [rsi + (\reg - 16) * 64]
    .endr
    .irp reg, 24, 25, 26, 27, 28, 29, 30, 31
        vmovdqu64 zmm\reg, zmmword ptr [rsi + rdx - (32 - \reg) * 64]
    .endr
    .irp reg, 16, 17, 18, 19, 20, 21, 22, 23
        vmovdqu64 zmmword ptr [rdi + (\reg - 16) * 64], zmm\reg
    .endr
    .irp reg, 24, 25, 26, 27, 28, 29, 30, 31
        vmovdqu64 zmmword ptr [rdi + rdx - (32 - \reg) * 64], zmm\reg
    .endr
    ret
.Lmemmove_evex512_large:
    mov rax, rdi
    sub rax, rsi
    cmp rax, rdx
    jae .Levex512.memmove_evex512_10
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_0]
    ja .Levex512.memmove_evex512_11
    jmp qword ptr [rip + .Lslot_copy_ob_0]
.Levex512.memmove_evex512_10:
    mov rax, rsi
    sub rax, rdi
    cmp rax, rdx
    jae .Lcopy_evex512_no_overlap
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_0]
    ja .Levex512.memmove_evex512_13
    jmp qword ptr [rip + .Lslot_copy_of_0]
.Levex512.memmove_evex512_11:
    cmp rdx, qword ptr [rip + .Lslot_copy_ob_cut_1]
    ja .Levex512.memmove_evex512_14
    jmp qword ptr [rip + .Lslot_copy_ob_1]
.Levex512.memmove_evex512_13:
    cmp rdx, qword ptr [rip + .Lslot_copy_of_cut_1]
    ja .Levex512.memmove_evex512_16
    cmp rax, 64
    jb .Lmove_evex512_other
    lea rcx, [rip + copy_of_rep_evex512]
    cmp qword ptr [rip + .Lslot_copy_of_1], rcx
    je .Lcopy_evex512_rep
.Lmove_evex512_other:
    jmp qword ptr [rip + .Lslot_copy_of_1]
.Levex512.memmove_evex512_14:
    jmp qword ptr [rip + .Lslot_copy_ob_2]
.Levex512.memmove_evex512_16:
    move_forward_tail
.size evex512.memmove_evex512, . - evex512.memmove_evex512
