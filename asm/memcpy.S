/* With last = n - 1, BZHI keeps bits 1..n-2, so the mask is
   empty for one and two bytes. Load both ends before any store to
   allow overlapping moves. The caller supplies the last index and
   a scratch register for the first byte. */
.macro copy_evex_1_32 dst, src, last, last32, first32, first8
    movzx \first32, byte ptr [\src]
    mov ecx, -2
    bzhi ecx, ecx, \last32
    kmovd k1, ecx
    vmovdqu8 ymm16{k1}{z}, ymmword ptr [\src]
    movzx ecx, byte ptr [\src + \last]
    vmovdqu8 ymmword ptr [\dst]{k1}, ymm16
    mov byte ptr [\dst], \first8
    mov byte ptr [\dst + \last], cl
.endm

.subsection 0
.globl str_memcpy
.type str_memcpy, @function
str_memcpy:
.Llocal_str_memcpy:
    /* The unsigned last index selects 1..64 and excludes zero. */
    lea rax, [rdx - 1]
    cmp rax, 63
    ja .Lstr_memcpy_other
.Lcopy_1_64:
    /* The bundle records the masked copy width in bytes. Zero
       selects the plain path, including before dispatch. */
    cmp byte ptr [rip + chosen_cfg + 12], 32
    jbe .Lcopy_smaller
    /* BZHI keeps only the interior bytes. For one or two bytes the
       mask is empty. Load both ends and the interior before storing
       so memmove can use the same path for either direction. */
    mov rcx, -2
    bzhi rcx, rcx, rax
    mov dl, byte ptr [rsi]
    kmovq k1, rcx
    vmovdqu8 zmm16{k1}{z}, zmmword ptr [rsi]
    mov cl, byte ptr [rsi + rax]
    vmovdqu8 zmmword ptr [rdi]{k1}, zmm16
    mov byte ptr [rdi], dl
    mov byte ptr [rdi + rax], cl
.Lcopy_return_dst:
    mov rax, rdi
    ret
    .balign 16, 0xcc
.Lstr_memcpy_other:
    test rdx, rdx
    jz .Lcopy_return_dst
    jmp qword ptr [rip + .Lslot_memcpy]
    .balign 16, 0xcc
.Lcopy_smaller:
    /* The width comparison left ZF set for 32 and clear for zero. */
    je .Lcopy_narrow
    cmp al, 3
    jb .Lcopy_plain_1_3
    /* With last = n - 1, the ranges overlap exactly when
       (unsigned)(dst - src + last) <= 2 * last. Keep the endpoint
       copies for short overlapping moves. */
    lea rcx, [rdi + rax]
    lea r8, [rax + rax]
    sub rcx, rsi
    cmp rcx, r8
    jbe .Lcopy_plain_near
    cmp al, 15
    jae .Lcopy_plain_16_64
    /* For width W = 4 or 16, copy W bytes at 0, q, 2*q and n-W.
       With d = n-W in 0..48, ((d+1)*43) >> 7 rounds d/3 to the
       nearest integer q. Each gap is at most W, even when d = 0. */
    lea ecx, [rdx - 3]
    imul ecx, ecx, 43
    shr ecx, 7
    mov eax, dword ptr [rsi]
    mov r9d, dword ptr [rsi + rcx]
    mov r10d, dword ptr [rsi + rcx * 2]
    mov r11d, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rcx], r9d
    mov dword ptr [rdi + rcx * 2], r10d
    mov dword ptr [rdi + rdx - 4], r11d
    mov rax, rdi
    ret
.Lcopy_plain_1_3:
    /* The endpoints and n / 2 cover all three sizes. */
    movzx ecx, byte ptr [rsi]
    shr edx, 1
    movzx r8d, byte ptr [rsi + rdx]
    movzx esi, byte ptr [rsi + rax]
    mov byte ptr [rdi + rax], sil
    mov byte ptr [rdi + rdx], r8b
    mov byte ptr [rdi], cl
    mov rax, rdi
    ret
    .balign 64, 0xcc
.Lcopy_narrow:
    cmp al, 31
    ja .Lcopy_33_64_evex
    copy_evex_1_32 rdi, rsi, rax, eax, edx, dl
    mov rax, rdi
    ret
.size str_memcpy, . - str_memcpy

/* Use the space before the first aligned copy implementation. */
.subsection 12
.balign 32, 0xcc
.Lcopy_plain_16_64:
    /* The same four offsets with W = 16. */
    lea ecx, [rdx - 15]
    imul ecx, ecx, 43
    shr ecx, 7
    movdqu xmm0, xmmword ptr [rsi]
    movdqu xmm1, xmmword ptr [rsi + rcx]
    movdqu xmm2, xmmword ptr [rsi + rcx * 2]
    movdqu xmm3, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm0
    movdqu xmmword ptr [rdi + rcx], xmm1
    movdqu xmmword ptr [rdi + rcx * 2], xmm2
    movdqu xmmword ptr [rdi + rdx - 16], xmm3
    mov rax, rdi
    ret
.Lcopy_plain_near:
    cmp al, 7
    jbe .Lcopy_near_4_8
    cmp al, 31
    ja .Lcopy_33_64_sse2
    cmp al, 15
    jb .Lstr_memcpy_qword
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lstr_memcpy_qword:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lcopy_near_4_8:
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret

/* Keep each implementation on a 256-byte boundary without padding
   each bundle to a page or giving all entries the same page offset. */
.balign 256, 0xcc
.type base.memcpy_sse2, @function
base.memcpy_sse2:
    cmp rdx, 64
    ja .Lbase.memcpy_sse2_3
    cmp rdx, 32
    ja .Lbase.memcpy_sse2_0
    cmp rdx, 8
    jb .Lbase.memcpy_sse2_1
    cmp rdx, 16
    jb .Lbase.memcpy_sse2_2
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_0:
    cmp rdx, 64
    ja .Lbase.memcpy_sse2_3
.Lcopy_33_64_sse2:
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
.Lbase.memcpy_sse2_1:
    cmp rdx, 4
    {disp32} jb .Lbase.memcpy_sse2_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_3:
    cmp rdx, 128
    ja .Lbase.memcpy_sse2_5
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
.Lbase.memcpy_sse2_4:
    cmp rdx, 2
    jb .Lbase.memcpy_sse2_8
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_5:
    cmp rdx, 512
    ja .Lcopy_no_base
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
    jae .Lbase.memcpy_sse2_7
    .balign 32
.Lbase.memcpy_sse2_6:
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
    jb .Lbase.memcpy_sse2_6
.Lbase.memcpy_sse2_7:
    movdqu xmmword ptr [rdx], xmm7
    movdqu xmmword ptr [r8 - 48], xmm6
    movdqu xmmword ptr [r8 - 32], xmm5
    movdqu xmmword ptr [r8 - 16], xmm4
    movdqu xmmword ptr [rdi], xmm8
    mov rax, rdi
    ret
.Lbase.memcpy_sse2_8:
    test rdx, rdx
    je .Lbase.memcpy_sse2_10
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lcopy_no_base:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lcopy_no_second
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Lbase.memcpy_sse2_10:
    mov rax, rdi
    ret
.size base.memcpy_sse2, . - base.memcpy_sse2

.subsection 24
.balign 256, 0xcc
.type sse42.memcpy_sse2, @function
sse42.memcpy_sse2:
    cmp rdx, 64
    ja .Lsse42.memcpy_sse2_3
    cmp rdx, 32
    ja .Lsse42.memcpy_sse2_0
    cmp rdx, 8
    jb .Lsse42.memcpy_sse2_1
    cmp rdx, 16
    jb .Lsse42.memcpy_sse2_2
    movdqu xmm1, xmmword ptr [rsi]
    movdqu xmm0, xmmword ptr [rsi + rdx - 16]
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_0:
    cmp rdx, 64
    ja .Lsse42.memcpy_sse2_3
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
.Lsse42.memcpy_sse2_1:
    cmp rdx, 4
    {disp32} jb .Lsse42.memcpy_sse2_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_3:
    cmp rdx, 128
    ja .Lsse42.memcpy_sse2_5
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
.Lsse42.memcpy_sse2_4:
    cmp rdx, 2
    jb .Lsse42.memcpy_sse2_8
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_5:
    cmp rdx, 512
    ja .Lcopy_no_sse42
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
    jae .Lsse42.memcpy_sse2_7
    .balign 32
.Lsse42.memcpy_sse2_6:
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
    jb .Lsse42.memcpy_sse2_6
.Lsse42.memcpy_sse2_7:
    movdqu xmmword ptr [rdx], xmm7
    movdqu xmmword ptr [r8 - 48], xmm6
    movdqu xmmword ptr [r8 - 32], xmm5
    movdqu xmmword ptr [r8 - 16], xmm4
    movdqu xmmword ptr [rdi], xmm8
    mov rax, rdi
    ret
.Lsse42.memcpy_sse2_8:
    test rdx, rdx
    je .Lsse42.memcpy_sse2_10
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lcopy_no_sse42:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lcopy_no_second
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Lsse42.memcpy_sse2_10:
    mov rax, rdi
    ret
.size sse42.memcpy_sse2, . - sse42.memcpy_sse2

.subsection 36
.balign 256, 0xcc
.type avx2.memcpy_avx2, @function
avx2.memcpy_avx2:
    cmp rdx, 64
    ja .Lavx2.memcpy_avx2_3
    cmp rdx, 32
    ja .Lavx2.memcpy_avx2_0
    cmp rdx, 8
    jb .Lavx2.memcpy_avx2_1
    cmp rdx, 16
    jb .Lavx2.memcpy_avx2_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2.memcpy_avx2_0:
    cmp rdx, 64
    ja .Lavx2.memcpy_avx2_3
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
.Lavx2.memcpy_avx2_1:
    cmp rdx, 4
    jb .Lavx2.memcpy_avx2_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lavx2.memcpy_avx2_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lavx2.memcpy_avx2_3:
    mov rax, rdi
.Lavx2.memcpy_avx2_13:
    cmp rdx, 128
    ja .Lavx2.memcpy_avx2_5
    vmovdqu ymm3, ymmword ptr [rsi]
    vmovdqu ymm2, ymmword ptr [rsi + 32]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm3
    vmovdqu ymmword ptr [rdi + 32], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    vzeroupper
    ret
.Lavx2.memcpy_avx2_4:
    cmp rdx, 2
    jb .Lavx2.memcpy_avx2_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lavx2.memcpy_avx2_5:
    cmp rdx, 256
    ja .Lavx2.memcpy_avx2_7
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
    vzeroupper
    ret
.Lavx2.memcpy_avx2_6:
    test rdx, rdx
    je .Lavx2.memcpy_avx2_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lavx2.memcpy_avx2_7:
    cmp rdx, 512
    ja .Lavx2.memcpy_avx2_9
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
    vzeroupper
    ret
.Lavx2.memcpy_avx2_8:
    mov rax, rdi
    ret
.Lavx2.memcpy_avx2_9:
    cmp rax, rdi
    jne .Lmempcpy_big_avx2
.Lcopy_no_avx2:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lcopy_no_second
    jmp qword ptr [rip + .Lslot_copy_no_0]
    .p2align 4
.Lmempcpy_avx2:
    lea rax, [rdi + rdx]
    jmp .Lavx2.memcpy_avx2_13
.Lmempcpy_big_avx2:
    push rax
    call .Lcopy_no_avx2
    pop rax
    ret
.size avx2.memcpy_avx2, . - avx2.memcpy_avx2

.subsection 48
.balign 256, 0xcc
.type avx2_jcc.memcpy_avx2_jcc, @function
avx2_jcc.memcpy_avx2_jcc:
    cmp rdx, 64
    ja .Lavx2_jcc.memcpy_avx2_jcc_3
    cmp rdx, 32
    ja .Lavx2_jcc.memcpy_avx2_jcc_0
    cmp rdx, 8
    jb .Lavx2_jcc.memcpy_avx2_jcc_1
    cmp rdx, 16
    jb .Lavx2_jcc.memcpy_avx2_jcc_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2_jcc.memcpy_avx2_jcc_0:
    cmp rdx, 64
    ja .Lavx2_jcc.memcpy_avx2_jcc_3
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
.Lavx2_jcc.memcpy_avx2_jcc_1:
    .balign 32
    cmp rdx, 4
    jb .Lavx2_jcc.memcpy_avx2_jcc_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Lavx2_jcc.memcpy_avx2_jcc_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lavx2_jcc.memcpy_avx2_jcc_3:
    mov rax, rdi
.Lavx2_jcc.memcpy_avx2_jcc_13:
    cmp rdx, 128
    ja .Lavx2_jcc.memcpy_avx2_jcc_5
    vmovdqu ymm3, ymmword ptr [rsi]
    vmovdqu ymm2, ymmword ptr [rsi + 32]
    vmovdqu ymm1, ymmword ptr [rsi + rdx - 64]
    vmovdqu ymm0, ymmword ptr [rsi + rdx - 32]
    vmovdqu ymmword ptr [rdi], ymm3
    vmovdqu ymmword ptr [rdi + 32], ymm2
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm1
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    vzeroupper
    ret
.Lavx2_jcc.memcpy_avx2_jcc_4:
    cmp rdx, 2
    jb .Lavx2_jcc.memcpy_avx2_jcc_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Lavx2_jcc.memcpy_avx2_jcc_5:
    .balign 32
    cmp rdx, 256
    ja .Lavx2_jcc.memcpy_avx2_jcc_7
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
    vzeroupper
    ret
.Lavx2_jcc.memcpy_avx2_jcc_6:
    test rdx, rdx
    je .Lavx2_jcc.memcpy_avx2_jcc_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Lavx2_jcc.memcpy_avx2_jcc_7:
    .balign 32
    cmp rdx, 512
    ja .Lavx2_jcc.memcpy_avx2_jcc_9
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
    vzeroupper
    ret
.Lavx2_jcc.memcpy_avx2_jcc_8:
    mov rax, rdi
    ret
.Lavx2_jcc.memcpy_avx2_jcc_9:
    cmp rax, rdi
    jne .Lmempcpy_big_avx2_jcc
    .p2align 5
.Lcopy_no_avx2_jcc:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lcopy_no_second
    .balign 32
    jmp qword ptr [rip + .Lslot_copy_no_0]
    .p2align 4
.Lmempcpy_avx2_jcc:
    lea rax, [rdi + rdx]
    jmp .Lavx2_jcc.memcpy_avx2_jcc_13
.Lmempcpy_big_avx2_jcc:
    push rax
    call .Lcopy_no_avx2_jcc
    pop rax
    ret
.size avx2_jcc.memcpy_avx2_jcc, . - avx2_jcc.memcpy_avx2_jcc

.subsection 60
.balign 256, 0xcc
.type evex.memcpy_evex, @function
evex.memcpy_evex:
    cmp rdx, 64
    ja .Levex.memcpy_evex_3
    cmp rdx, 32
    ja .Levex.memcpy_evex_0
    cmp rdx, 8
    jb .Levex.memcpy_evex_1
    cmp rdx, 16
    jb .Levex.memcpy_evex_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Levex.memcpy_evex_0:
    cmp rdx, 64
    ja .Levex.memcpy_evex_3
    vmovdqu64 ymm17, ymmword ptr [rsi]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex.memcpy_evex_1:
    cmp rdx, 4
    jb .Levex.memcpy_evex_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Levex.memcpy_evex_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Levex.memcpy_evex_3:
    mov rax, rdi
.Levex.memcpy_evex_13:
    cmp rdx, 128
    ja .Levex.memcpy_evex_5
    vmovdqu64 ymm19, ymmword ptr [rsi]
    vmovdqu64 ymm18, ymmword ptr [rsi + 32]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm19
    vmovdqu64 ymmword ptr [rdi + 32], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    ret
.Levex.memcpy_evex_4:
    cmp rdx, 2
    jb .Levex.memcpy_evex_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Levex.memcpy_evex_5:
    cmp rdx, 256
    {disp32} ja .Levex.memcpy_evex_7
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
    ret
.Levex.memcpy_evex_6:
    test rdx, rdx
    je .Levex.memcpy_evex_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Levex.memcpy_evex_7:
    cmp rdx, 512
    ja .Levex.memcpy_evex_9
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
    ret
.Levex.memcpy_evex_8:
    mov rax, rdi
    ret
.Levex.memcpy_evex_9:
    cmp rax, rdi
    jne .Lmempcpy_big_evex
.Lcopy_no_evex:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lcopy_no_second
    jmp qword ptr [rip + .Lslot_copy_no_0]
    .p2align 4
.Lmempcpy_evex:
    lea rax, [rdi + rdx]
    jmp .Levex.memcpy_evex_13
.Lmempcpy_big_evex:
    push rax
    call .Lcopy_no_evex
    pop rax
    ret
.size evex.memcpy_evex, . - evex.memcpy_evex

.subsection 72
.balign 256, 0xcc
.type evex_jcc.memcpy_evex_jcc, @function
evex_jcc.memcpy_evex_jcc:
    cmp rdx, 64
    ja .Levex_jcc.memcpy_evex_jcc_3
    cmp rdx, 32
    ja .Levex_jcc.memcpy_evex_jcc_0
    cmp rdx, 8
    jb .Levex_jcc.memcpy_evex_jcc_1
    cmp rdx, 16
    jb .Levex_jcc.memcpy_evex_jcc_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Levex_jcc.memcpy_evex_jcc_0:
    cmp rdx, 64
    ja .Levex_jcc.memcpy_evex_jcc_3
    vmovdqu64 ymm17, ymmword ptr [rsi]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
    .p2align 4
.Levex_jcc.memcpy_evex_jcc_1:
    cmp rdx, 4
    jb .Levex_jcc.memcpy_evex_jcc_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Levex_jcc.memcpy_evex_jcc_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Levex_jcc.memcpy_evex_jcc_3:
    mov rax, rdi
.Levex_jcc.memcpy_evex_jcc_13:
    .balign 32
    cmp rdx, 128
    ja .Levex_jcc.memcpy_evex_jcc_5
    vmovdqu64 ymm19, ymmword ptr [rsi]
    vmovdqu64 ymm18, ymmword ptr [rsi + 32]
    vmovdqu64 ymm17, ymmword ptr [rsi + rdx - 64]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm19
    vmovdqu64 ymmword ptr [rdi + 32], ymm18
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    ret
.Levex_jcc.memcpy_evex_jcc_4:
    cmp rdx, 2
    jb .Levex_jcc.memcpy_evex_jcc_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Levex_jcc.memcpy_evex_jcc_5:
    cmp rdx, 256
    {disp32} ja .Levex_jcc.memcpy_evex_jcc_7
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
    ret
.Levex_jcc.memcpy_evex_jcc_6:
    test rdx, rdx
    je .Levex_jcc.memcpy_evex_jcc_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Levex_jcc.memcpy_evex_jcc_7:
    .balign 32
    cmp rdx, 512
    ja .Levex_jcc.memcpy_evex_jcc_9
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
    ret
    .p2align 4
.Levex_jcc.memcpy_evex_jcc_8:
    mov rax, rdi
    ret
.Levex_jcc.memcpy_evex_jcc_9:
    cmp rax, rdi
    jne .Lmempcpy_big_evex_jcc
    .p2align 5
.Lcopy_no_evex_jcc:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lcopy_no_second
    jmp qword ptr [rip + .Lslot_copy_no_0]
    .p2align 4
.Lmempcpy_evex_jcc:
    lea rax, [rdi + rdx]
    jmp .Levex_jcc.memcpy_evex_jcc_13
.Lmempcpy_big_evex_jcc:
    push rax
    call .Lcopy_no_evex_jcc
    pop rax
    ret
.size evex_jcc.memcpy_evex_jcc, . - evex_jcc.memcpy_evex_jcc

.subsection 84
.balign 256, 0xcc
.type evex512.memcpy_evex512, @function
evex512.memcpy_evex512:
    cmp rdx, 512
    ja .Lcopy_evex512_no_overlap
    cmp rdx, 64
    jb .Lcopy_evex512_small
    mov rax, rdi
    /* The public entries handle lengths through 64. Start the first
       and last loads before deciding how many more blocks are needed. */
.Levex512.memcpy_evex512_13:
    vmovdqu64 zmm16, zmmword ptr [rsi]
    vmovdqu64 zmm17, zmmword ptr [rsi + rdx - 64]
    cmp rdx, 128
    jbe .Lcopy_evex512_65_128
    vmovdqu64 zmm18, zmmword ptr [rsi + 64]
    vmovdqu64 zmm19, zmmword ptr [rsi + rdx - 128]
    cmp rdx, 256
    jbe .Lcopy_evex512_129_256
    vmovdqu64 zmm20, zmmword ptr [rsi + 128]
    vmovdqu64 zmm21, zmmword ptr [rsi + 192]
    vmovdqu64 zmm22, zmmword ptr [rsi + rdx - 192]
    vmovdqu64 zmm23, zmmword ptr [rsi + rdx - 256]
    vmovdqu64 zmmword ptr [rdi], zmm16
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm17
    vmovdqu64 zmmword ptr [rdi + 64], zmm18
    vmovdqu64 zmmword ptr [rdi + rdx - 128], zmm19
    vmovdqu64 zmmword ptr [rdi + 128], zmm20
    vmovdqu64 zmmword ptr [rdi + 192], zmm21
    vmovdqu64 zmmword ptr [rdi + rdx - 192], zmm22
    vmovdqu64 zmmword ptr [rdi + rdx - 256], zmm23
    ret
.Lcopy_evex512_65_128:
    vmovdqu64 zmmword ptr [rdi], zmm16
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm17
    ret
.Lcopy_evex512_129_256:
    vmovdqu64 zmmword ptr [rdi], zmm16
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm17
    vmovdqu64 zmmword ptr [rdi + 64], zmm18
    vmovdqu64 zmmword ptr [rdi + rdx - 128], zmm19
    ret
.Lcopy_evex512_small:
    cmp rdx, 32
    ja .Levex512.memcpy_evex512_0
    cmp rdx, 8
    jb .Levex512.memcpy_evex512_1
    cmp rdx, 16
    jb .Levex512.memcpy_evex512_2
    vmovdqu xmm1, xmmword ptr [rsi]
    vmovdqu xmm0, xmmword ptr [rsi + rdx - 16]
    vmovdqu xmmword ptr [rdi], xmm1
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Levex512.memcpy_evex512_0:
    vmovdqu64 ymm17, ymmword ptr [rsi]
    vmovdqu64 ymm16, ymmword ptr [rsi + rdx - 32]
    vmovdqu64 ymmword ptr [rdi], ymm17
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex512.memcpy_evex512_1:
    cmp rdx, 4
    jb .Levex512.memcpy_evex512_4
    mov eax, dword ptr [rsi]
    mov ecx, dword ptr [rsi + rdx - 4]
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], ecx
    mov rax, rdi
    ret
.Levex512.memcpy_evex512_2:
    mov rax, qword ptr [rsi]
    mov rcx, qword ptr [rsi + rdx - 8]
    mov qword ptr [rdi], rax
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Levex512.memcpy_evex512_4:
    cmp rdx, 2
    jb .Levex512.memcpy_evex512_6
    movzx eax, word ptr [rsi]
    movzx ecx, byte ptr [rsi + rdx - 1]
    mov word ptr [rdi], ax
    mov byte ptr [rdi + rdx - 1], cl
    mov rax, rdi
    ret
.Levex512.memcpy_evex512_6:
    test rdx, rdx
    {disp32} je .Levex512.memcpy_evex512_8
    movzx eax, byte ptr [rsi]
    mov byte ptr [rdi], al
    mov rax, rdi
    ret
.Levex512.memcpy_evex512_8:
    mov rax, rdi
    ret
.Lcopy_evex512_no_overlap:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_0]
    ja .Lcopy_evex512_bulk
    /* The wide-L3 Zen 5 profile uses a ZMM loop followed by YMM
       streaming stores. Only change direction for disjoint copies. */
    lea rax, [rdx - 8192]
    cmp rax, 2097152 - 8192
    ja .Lcopy_evex512_first
    lea rax, [rip + copy_of_loop_evex512]
    cmp qword ptr [rip + .Lslot_copy_no_0], rax
    jne .Lcopy_evex512_first
    lea rax, [rip + copy_no_nt_evex]
    cmp qword ptr [rip + .Lslot_copy_no_1], rax
    jne .Lcopy_evex512_first
    mov ecx, edi
    sub ecx, esi
    cmp rdx, 65536
    jae .Lcopy_evex512_big
    test ecx, 4096 - 512
    jz .Lcopy_evex512_pipe
.Lcopy_evex512_first:
    jmp qword ptr [rip + .Lslot_copy_no_0]
.Lcopy_evex512_big:
    cmp rdx, 524288
    ja .Lcopy_evex512_extended
    test cl, 63
    jnz copy_ob_loop_evex512
    cmp rdx, 98304
    jae .Lcopy_8k
    test ecx, 4095
    jnz .Lcopy_evex512_first
    /* Below 96 KiB at matching page offsets, copy the tail, middle and head in
       that order. Copy the first 24 KiB last to keep the start of
       the destination hot for an immediate forward read. */
    mov rax, rdi
    mov r8, rsi
    lea rdi, [rdi + rdx - 24576]
    lea rsi, [rsi + rdx - 24576]
    mov ecx, 24576
    rep movsb
    lea rdi, [rax + 24576]
    lea rsi, [r8 + 24576]
    lea rcx, [rdx - 49152]
    rep movsb
    mov rdi, rax
    mov rsi, r8
    mov ecx, 24576
    rep movsb
    ret
.Lcopy_evex512_extended:
    /* Above 512 KiB through 2 MiB, keep the ZMM loop when
       (dst - src) mod 4096 is below 64. Use aligned REP otherwise. */
    test ecx, 4096 - 64
    jz .Lcopy_evex512_first
    jmp .Lcopy_evex512_rep
.Lcopy_evex512_bulk:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Lcopy_no_third
    lea rcx, [rip + copy_no_rep_avx2]
    cmp qword ptr [rip + .Lslot_copy_no_1], rcx
    jne .Lcopy_evex512_other
    mov ecx, edi
    sub ecx, esi
    dec ecx
    cmp ecx, 255
    jae .Lcopy_evex512_rep
    jmp copy_ob_loop_evex512
.Lcopy_evex512_other:
    jmp qword ptr [rip + .Lslot_copy_no_1]
    .balign 32, 0xcc
    /* Disjoint memcpy and memmove share the remaining ranges.
       The fourth slot is active only if dispatch set a finite cut. */
.Lcopy_no_second:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_1]
    ja .Lcopy_no_third
    jmp qword ptr [rip + .Lslot_copy_no_1]
.Lcopy_no_third:
    cmp rdx, qword ptr [rip + .Lslot_copy_no_cut_2]
    ja 1f
    jmp qword ptr [rip + .Lslot_copy_no_2]
1:
    jmp qword ptr [rip + .Lslot_copy_no_3]
    .p2align 4
.Lmempcpy_evex512:
    lea rax, [rdi + rdx]
    cmp rdx, 512
    jbe .Levex512.memcpy_evex512_13
    push rax
    call .Lcopy_evex512_no_overlap
    pop rax
    ret

.macro copy_evex512_line offset, outgoing, incoming
    vmovdqa64 zmmword ptr [rdi + \offset], zmm\outgoing
    prefetcht0 byte ptr [rsi + 3072 + \offset]
    vmovdqu64 zmm\incoming, zmmword ptr [rsi + 512 + \offset]
.endm

    /* When (dst - src) mod 4096 is below 512, keep loads one block
       ahead of stores to avoid false aliases. Enter with one block
       in registers. The main loop processes two 512-byte blocks,
       alternating between zmm16..23 and zmm24..31. The source
       limit accounts for both blocks and the prefetch distance. */
    .balign 16, 0xcc
.Lcopy_evex512_pipe:
    mov rax, rdi
    vmovdqu64 zmm31, zmmword ptr [rsi]
    lea r9, [rdi + rdx - 1024]
    lea r10, [rsi + rdx - (3072 + 1024)]
    vmovdqu64 zmm30, zmmword ptr [rsi + rdx - 64]
    lea rcx, [rdi + rdx - 448]
    and rcx, -64
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm30
    vmovdqu64 zmmword ptr [rdi], zmm31
    sub rsi, rdi
    lea r8, [rsi + rcx]
    add rdi, 64
    and rdi, -64
    add rsi, rdi
    .irp reg, 16, 17, 18, 19, 20, 21, 22, 23
        vmovdqu64 zmm\reg, zmmword ptr [rsi + (\reg - 16) * 64]
    .endr
    .balign 32
.Lcopy_evex512_pipe_next:
    copy_evex512_line 0, 16, 24
    copy_evex512_line 64, 17, 25
    copy_evex512_line 384, 22, 30
    copy_evex512_line 448, 23, 31
    copy_evex512_line 128, 18, 26
    copy_evex512_line 192, 19, 27
    copy_evex512_line 256, 20, 28
    copy_evex512_line 320, 21, 29
    copy_evex512_line 512, 24, 16
    copy_evex512_line 576, 25, 17
    copy_evex512_line 896, 30, 22
    copy_evex512_line 960, 31, 23
    copy_evex512_line 640, 26, 18
    copy_evex512_line 704, 27, 19
    copy_evex512_line 768, 28, 20
    copy_evex512_line 832, 29, 21
    add rdi, 1024
    add rsi, 1024
    cmp rsi, r10
    jbe .Lcopy_evex512_pipe_next

    /* The final partial block needs at most seven aligned lines
       before the last 64 bytes. Rounding end - 448 down covers all
       of them. Only disjoint copies can repeat stores here. */
    .irp reg, 24, 25, 26, 27, 28, 29, 30
        vmovdqu64 zmm\reg, zmmword ptr [r8 + (\reg - 24) * 64]
    .endr
    .irp reg, 24, 25, 26, 27, 28, 29, 30
        vmovdqa64 zmmword ptr [rcx + (\reg - 24) * 64], zmm\reg
    .endr

    /* Finish the remaining blocks without prefetch hints.
       Each iteration stores the current block and loads the next. */
    .balign 16
.Lcopy_evex512_pipe_cached:
    .irp reg, 16, 17, 18, 19, 20, 21, 22, 23
        vmovdqa64 zmmword ptr [rdi + (\reg - 16) * 64], zmm\reg
        vmovdqu64 zmm\reg, zmmword ptr [rsi + (\reg - 8) * 64]
    .endr
    add rdi, 512
    add rsi, 512
    cmp rdi, r9
    jbe .Lcopy_evex512_pipe_cached
    .irp reg, 16, 17, 18, 19, 20, 21, 22, 23
        vmovdqa64 zmmword ptr [rdi + (\reg - 16) * 64], zmm\reg
    .endr
    ret

.balign 64, 0xcc
.Lcopy_8k:
    test ecx, 4095
    jnz .Lcopy_8k_other
    /* The disjoint buffers have matching page offsets. Leave an
       8 KiB prefix plus up to 63 bytes to align both pointers.
       Copy the partial suffix first. Work back by 8 KiB at a
       time and finish with the prefix for forward readers. */
    mov rax, rdi
    mov r8, rsi
    mov r9d, edi
    neg r9d
    and r9d, 63
    add r9, 8192
    mov r10, rdx
    sub r10, r9
    and r10, -8192
    add r10, r9
    mov rcx, rdx
    sub rcx, r10
    lea rdi, [rax + r10]
    lea rsi, [r8 + r10]
    rep movsb
    .balign 64
.Lcopy_8k_next:
    sub r10, 8192
    lea rdi, [rax + r10]
    lea rsi, [r8 + r10]
    .irp page, 0, 4096
        /* Visit all four 1 KiB regions in nonsequential order. */
        .irp chunk, 2048, 1024, 0, 3072
            .irp part, 256, 0, 768, 512
                .irp reg, 16, 17, 18, 19
                    vmovdqa64 zmm\reg, zmmword ptr [rsi + \page + \chunk + \part + (\reg - 16) * 64]
                .endr
                .irp reg, 16, 17, 18, 19
                    vmovdqa64 zmmword ptr [rdi + \page + \chunk + \part + (\reg - 16) * 64], zmm\reg
                .endr
            .endr
        .endr
    .endr
    cmp r10, r9
    ja .Lcopy_8k_next
    mov rdi, rax
    mov rsi, r8
    mov rcx, r9
    rep movsb
    ret

.Lcopy_8k_other:
    cmp rdx, 262144
    jb .Lcopy_evex512_first
    jmp .Lcopy_evex512_rep
.size evex512.memcpy_evex512, . - evex512.memcpy_evex512

.pushsection .data.str_mempcpy, "aw", @progbits
.balign 8
.Lslot_mempcpy:
mempcpy_slot:
    .quad mempcpy_large
.popsection
.pushsection .data.rel.ro.str_mempcpy, "aw", @progbits
.balign 8
.Lmempcpy_entries:
mempcpy_entries:
    .quad mempcpy_large, mempcpy_large, .Lmempcpy_avx2, .Lmempcpy_avx2_jcc
    .quad .Lmempcpy_evex, .Lmempcpy_evex_jcc, .Lmempcpy_evex512
mempcpy_entries_end:
.popsection
.irp family, copy_no, copy_of
.pushsection .data.str_\family, "aw", @progbits
.balign 8
.Lslot_\family\()_3:
\family\()_slot_3:
    .quad \family\()_rep_sse2
.Lslot_\family\()_cut_2:
\family\()_cut_2:
    .quad -1
.ifc \family,copy_of
copy_of_slot_4:
    .quad copy_of_loop_sse2
copy_of_cut_3:
    .quad -1
.endif
.popsection
.endr
