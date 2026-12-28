.subsection 2
.balign 64, 0xcc
.globl str_memset
.type str_memset, @function
str_memset:
.Llocal_str_memset:
    jmp qword ptr [rip + .Lslot_memset]
.size str_memset, . - str_memset

.subsection 15
.balign 64, 0xcc
.type base.memset_sse2, @function
base.memset_sse2:
    cmp rdx, 32
    ja .Lbase.memset_sse2_0
    cmp rdx, 8
    jb .Lbase.memset_sse2_1
    cmp rdx, 16
    jb .Lbase.memset_sse2_2
    movd xmm0, esi
    punpcklbw xmm0, xmm0
    pshuflw xmm0, xmm0, 0
    pshufd xmm0, xmm0, 0
    movdqu xmmword ptr [rdi], xmm0
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lbase.memset_sse2_0:
    cmp rdx, 64
    ja .Lbase.memset_sse2_3
    movd xmm0, esi
    punpcklbw xmm0, xmm0
    pshuflw xmm0, xmm0, 0
    pshufd xmm0, xmm0, 0
    movdqu xmmword ptr [rdi], xmm0
    movdqu xmmword ptr [rdi + 16], xmm0
    movdqu xmmword ptr [rdi + rdx - 32], xmm0
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lbase.memset_sse2_1:
    cmp rdx, 4
    jb .Lbase.memset_sse2_4
    movzx eax, sil
    imul eax, eax, 0x1010101
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], eax
    mov rax, rdi
    ret
.Lbase.memset_sse2_2:
    movzx ecx, sil
    mov rax, 0x101010101010101
    imul rcx, rax
    mov qword ptr [rdi], rcx
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lbase.memset_sse2_3:
    cmp rdx, 128
    ja .Lbase.memset_sse2_5
    movd xmm0, esi
    punpcklbw xmm0, xmm0
    pshuflw xmm0, xmm0, 0
    pshufd xmm0, xmm0, 0
    movdqu xmmword ptr [rdi], xmm0
    movdqu xmmword ptr [rdi + 16], xmm0
    movdqu xmmword ptr [rdi + 32], xmm0
    movdqu xmmword ptr [rdi + 48], xmm0
    movdqu xmmword ptr [rdi + rdx - 64], xmm0
    movdqu xmmword ptr [rdi + rdx - 48], xmm0
    movdqu xmmword ptr [rdi + rdx - 32], xmm0
    movdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lbase.memset_sse2_4:
    test rdx, rdx
    {disp32} je .Lbase.memset_sse2_8
    mov byte ptr [rdi], sil
    mov rax, rdx
    shr rax, 1
    mov byte ptr [rdi + rax], sil
    mov byte ptr [rdi + rdx - 1], sil
    mov rax, rdi
    ret
.Lbase.memset_sse2_5:
    cmp rdx, 512
    ja .Lbase.memset_sse2_9
    movd xmm0, esi
    punpcklbw xmm0, xmm0
    pshuflw xmm0, xmm0, 0
    pshufd xmm0, xmm0, 0
    lea rdx, [rdi + rdx]
    lea rcx, [rdx - 64]
    lea rax, [rdi + 64]
    and rax, -16
    movdqu xmmword ptr [rdi], xmm0
    movdqu xmmword ptr [rdi + 16], xmm0
    movdqu xmmword ptr [rdi + 32], xmm0
    movdqu xmmword ptr [rdi + 48], xmm0
    cmp rax, rcx
    jae .Lbase.memset_sse2_7
    .balign 16
.Lbase.memset_sse2_6:
    movdqa xmmword ptr [rax], xmm0
    movdqa xmmword ptr [rax + 16], xmm0
    movdqa xmmword ptr [rax + 32], xmm0
    movdqa xmmword ptr [rax + 48], xmm0
    add rax, 64
    cmp rax, rcx
    jb .Lbase.memset_sse2_6
.Lbase.memset_sse2_7:
    movdqu xmmword ptr [rcx], xmm0
    movdqu xmmword ptr [rdx - 48], xmm0
    movdqu xmmword ptr [rdx - 32], xmm0
    movdqu xmmword ptr [rdx - 16], xmm0
    mov rax, rdi
    ret
.Lbase.memset_sse2_8:
    mov rax, rdi
    ret
.Lbase.memset_sse2_9:
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_0]
    ja .Lbase.memset_sse2_10
    jmp qword ptr [rip + .Lslot_fill_0]
.Lbase.memset_sse2_10:
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_1]
    ja .Lbase.memset_sse2_11
    jmp qword ptr [rip + .Lslot_fill_1]
.Lbase.memset_sse2_11:
    jmp qword ptr [rip + .Lslot_fill_2]
.size base.memset_sse2, . - base.memset_sse2

.subsection 27
.balign 64, 0xcc
.type sse42.memset_sse42, @function
sse42.memset_sse42:
    cmp rdx, 32
    ja .Lsse42.memset_sse42_0
    cmp rdx, 8
    jb .Lsse42.memset_sse42_1
    cmp rdx, 16
    jb .Lsse42.memset_sse42_2
    pxor xmm0, xmm0
    movd xmm1, esi
    pshufb xmm1, xmm0
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm1
    mov rax, rdi
    ret
.Lsse42.memset_sse42_0:
    cmp rdx, 64
    ja .Lsse42.memset_sse42_3
    pxor xmm0, xmm0
    movd xmm1, esi
    pshufb xmm1, xmm0
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + 16], xmm1
    movdqu xmmword ptr [rdi + rdx - 32], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm1
    mov rax, rdi
    ret
.Lsse42.memset_sse42_1:
    cmp rdx, 4
    jb .Lsse42.memset_sse42_4
    movzx eax, sil
    imul eax, eax, 0x1010101
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], eax
    mov rax, rdi
    ret
.Lsse42.memset_sse42_2:
    movzx ecx, sil
    mov rax, 0x101010101010101
    imul rcx, rax
    mov qword ptr [rdi], rcx
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lsse42.memset_sse42_3:
    cmp rdx, 128
    ja .Lsse42.memset_sse42_5
    pxor xmm0, xmm0
    movd xmm1, esi
    pshufb xmm1, xmm0
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + 16], xmm1
    movdqu xmmword ptr [rdi + 32], xmm1
    movdqu xmmword ptr [rdi + 48], xmm1
    movdqu xmmword ptr [rdi + rdx - 64], xmm1
    movdqu xmmword ptr [rdi + rdx - 48], xmm1
    movdqu xmmword ptr [rdi + rdx - 32], xmm1
    movdqu xmmword ptr [rdi + rdx - 16], xmm1
    mov rax, rdi
    ret
.Lsse42.memset_sse42_4:
    test rdx, rdx
    {disp32} je .Lsse42.memset_sse42_8
    mov byte ptr [rdi], sil
    mov rax, rdx
    shr rax, 1
    mov byte ptr [rdi + rax], sil
    mov byte ptr [rdi + rdx - 1], sil
    mov rax, rdi
    ret
.Lsse42.memset_sse42_5:
    cmp rdx, 512
    ja .Lsse42.memset_sse42_9
    pxor xmm0, xmm0
    movd xmm1, esi
    pshufb xmm1, xmm0
    lea rdx, [rdi + rdx]
    lea rcx, [rdx - 64]
    lea rax, [rdi + 64]
    and rax, -16
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + 16], xmm1
    movdqu xmmword ptr [rdi + 32], xmm1
    movdqu xmmword ptr [rdi + 48], xmm1
    cmp rax, rcx
    jae .Lsse42.memset_sse42_7
    .balign 32
.Lsse42.memset_sse42_6:
    movdqa xmmword ptr [rax], xmm1
    movdqa xmmword ptr [rax + 16], xmm1
    movdqa xmmword ptr [rax + 32], xmm1
    movdqa xmmword ptr [rax + 48], xmm1
    add rax, 64
    cmp rax, rcx
    jb .Lsse42.memset_sse42_6
.Lsse42.memset_sse42_7:
    movdqu xmmword ptr [rcx], xmm1
    movdqu xmmword ptr [rdx - 48], xmm1
    movdqu xmmword ptr [rdx - 32], xmm1
    movdqu xmmword ptr [rdx - 16], xmm1
    mov rax, rdi
    ret
.Lsse42.memset_sse42_8:
    mov rax, rdi
    ret
.Lsse42.memset_sse42_9:
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_0]
    ja .Lsse42.memset_sse42_10
    jmp qword ptr [rip + .Lslot_fill_0]
.Lsse42.memset_sse42_10:
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_1]
    ja .Lsse42.memset_sse42_11
    jmp qword ptr [rip + .Lslot_fill_1]
.Lsse42.memset_sse42_11:
    jmp qword ptr [rip + .Lslot_fill_2]
.size sse42.memset_sse42, . - sse42.memset_sse42

.subsection 39
.balign 64, 0xcc
.type avx2.memset_avx2, @function
avx2.memset_avx2:
    cmp rdx, 32
    ja .Lavx2.memset_avx2_0
    cmp rdx, 8
    jb .Lavx2.memset_avx2_1
    cmp rdx, 16
    jb .Lavx2.memset_avx2_2
    vmovd xmm0, esi
    vpbroadcastb xmm0, xmm0
    vmovdqu xmmword ptr [rdi], xmm0
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2.memset_avx2_0:
    cmp rdx, 128
    ja .Lavx2.memset_avx2_3
    vmovd xmm0, esi
    vpbroadcastb ymm0, xmm0
    vmovdqu ymmword ptr [rdi], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    cmp rdx, 64
    {disp32} jbe .Lavx2.memset_avx2_4
    vmovdqu ymmword ptr [rdi + 32], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.memset_avx2_1:
    cmp rdx, 4
    jb .Lavx2.memset_avx2_5
    movzx eax, sil
    imul eax, eax, 0x1010101
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], eax
    mov rax, rdi
    ret
.Lavx2.memset_avx2_2:
    movzx ecx, sil
    mov rax, 0x101010101010101
    imul rcx, rax
    mov qword ptr [rdi], rcx
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lavx2.memset_avx2_3:
    cmp rdx, 256
    ja .Lavx2.memset_avx2_6
    vmovd xmm0, esi
    vpbroadcastb ymm0, xmm0
    vmovdqu ymmword ptr [rdi], ymm0
    vmovdqu ymmword ptr [rdi + 32], ymm0
    vmovdqu ymmword ptr [rdi + 64], ymm0
    vmovdqu ymmword ptr [rdi + 96], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 128], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 96], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.memset_avx2_4:
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.memset_avx2_5:
    test rdx, rdx
    je .Lavx2.memset_avx2_7
    mov byte ptr [rdi], sil
    mov rax, rdx
    shr rax, 1
    mov byte ptr [rdi + rax], sil
    mov byte ptr [rdi + rdx - 1], sil
    mov rax, rdi
    ret
.Lavx2.memset_avx2_6:
    cmp rdx, 512
    {disp32} ja .Lavx2.memset_avx2_8
    vmovd xmm0, esi
    vpbroadcastb ymm0, xmm0
    vmovdqu ymmword ptr [rdi], ymm0
    vmovdqu ymmword ptr [rdi + 32], ymm0
    vmovdqu ymmword ptr [rdi + 64], ymm0
    vmovdqu ymmword ptr [rdi + 96], ymm0
    vmovdqu ymmword ptr [rdi + 128], ymm0
    vmovdqu ymmword ptr [rdi + 160], ymm0
    vmovdqu ymmword ptr [rdi + 192], ymm0
    vmovdqu ymmword ptr [rdi + 224], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 256], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 224], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 192], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 160], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 128], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 96], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2.memset_avx2_7:
    mov rax, rdi
    ret
.Lavx2.memset_avx2_8:
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_0]
    ja .Lavx2.memset_avx2_9
    jmp qword ptr [rip + .Lslot_fill_0]
.Lavx2.memset_avx2_9:
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_1]
    ja .Lavx2.memset_avx2_10
    jmp qword ptr [rip + .Lslot_fill_1]
.Lavx2.memset_avx2_10:
    jmp qword ptr [rip + .Lslot_fill_2]
.size avx2.memset_avx2, . - avx2.memset_avx2

.subsection 51
.balign 64, 0xcc
.type avx2_jcc.memset_avx2_jcc, @function
avx2_jcc.memset_avx2_jcc:
    cmp rdx, 32
    ja .Lavx2_jcc.memset_avx2_jcc_0
    cmp rdx, 8
    jb .Lavx2_jcc.memset_avx2_jcc_1
    cmp rdx, 16
    jb .Lavx2_jcc.memset_avx2_jcc_2
    vmovd xmm0, esi
    vpbroadcastb xmm0, xmm0
    vmovdqu xmmword ptr [rdi], xmm0
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Lavx2_jcc.memset_avx2_jcc_0:
    cmp rdx, 128
    ja .Lavx2_jcc.memset_avx2_jcc_3
    vmovd xmm0, esi
    vpbroadcastb ymm0, xmm0
    vmovdqu ymmword ptr [rdi], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    cmp rdx, 64
    {disp32} jbe .Lavx2_jcc.memset_avx2_jcc_4
    vmovdqu ymmword ptr [rdi + 32], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.memset_avx2_jcc_1:
    cmp rdx, 4
    {disp32} jb .Lavx2_jcc.memset_avx2_jcc_5
    movzx eax, sil
    imul eax, eax, 0x1010101
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], eax
    mov rax, rdi
    ret
.Lavx2_jcc.memset_avx2_jcc_2:
    movzx ecx, sil
    mov rax, 0x101010101010101
    imul rcx, rax
    mov qword ptr [rdi], rcx
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Lavx2_jcc.memset_avx2_jcc_3:
    .balign 32
    cmp rdx, 256
    ja .Lavx2_jcc.memset_avx2_jcc_6
    vmovd xmm0, esi
    vpbroadcastb ymm0, xmm0
    vmovdqu ymmword ptr [rdi], ymm0
    vmovdqu ymmword ptr [rdi + 32], ymm0
    vmovdqu ymmword ptr [rdi + 64], ymm0
    vmovdqu ymmword ptr [rdi + 96], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 128], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 96], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.memset_avx2_jcc_4:
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.memset_avx2_jcc_5:
    test rdx, rdx
    je .Lavx2_jcc.memset_avx2_jcc_7
    mov byte ptr [rdi], sil
    mov rax, rdx
    shr rax, 1
    mov byte ptr [rdi + rax], sil
    mov byte ptr [rdi + rdx - 1], sil
    mov rax, rdi
    ret
.Lavx2_jcc.memset_avx2_jcc_6:
    cmp rdx, 512
    {disp32} ja .Lavx2_jcc.memset_avx2_jcc_8
    vmovd xmm0, esi
    vpbroadcastb ymm0, xmm0
    vmovdqu ymmword ptr [rdi], ymm0
    vmovdqu ymmword ptr [rdi + 32], ymm0
    vmovdqu ymmword ptr [rdi + 64], ymm0
    vmovdqu ymmword ptr [rdi + 96], ymm0
    vmovdqu ymmword ptr [rdi + 128], ymm0
    vmovdqu ymmword ptr [rdi + 160], ymm0
    vmovdqu ymmword ptr [rdi + 192], ymm0
    vmovdqu ymmword ptr [rdi + 224], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 256], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 224], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 192], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 160], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 128], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 96], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 64], ymm0
    vmovdqu ymmword ptr [rdi + rdx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.Lavx2_jcc.memset_avx2_jcc_7:
    mov rax, rdi
    ret
.Lavx2_jcc.memset_avx2_jcc_8:
    .balign 32
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_0]
    ja .Lavx2_jcc.memset_avx2_jcc_9
    jmp qword ptr [rip + .Lslot_fill_0]
.Lavx2_jcc.memset_avx2_jcc_9:
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_1]
    ja .Lavx2_jcc.memset_avx2_jcc_10
    jmp qword ptr [rip + .Lslot_fill_1]
.Lavx2_jcc.memset_avx2_jcc_10:
    .balign 32
    jmp qword ptr [rip + .Lslot_fill_2]
.size avx2_jcc.memset_avx2_jcc, . - avx2_jcc.memset_avx2_jcc

.subsection 63
.balign 64, 0xcc
.type evex.memset_evex, @function
evex.memset_evex:
    cmp rdx, 32
    ja .Levex.memset_evex_0
    cmp rdx, 8
    jb .Levex.memset_evex_1
    cmp rdx, 16
    jb .Levex.memset_evex_2
    vpbroadcastb xmm0, esi
    vmovdqu xmmword ptr [rdi], xmm0
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Levex.memset_evex_0:
    cmp rdx, 128
    ja .Levex.memset_evex_3
    vpbroadcastb ymm16, esi
    vmovdqu64 ymmword ptr [rdi], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    cmp rdx, 64
    jbe .Levex.memset_evex_4
    vmovdqu64 ymmword ptr [rdi + 32], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm16
    mov rax, rdi
    ret
.Levex.memset_evex_1:
    cmp rdx, 4
    {disp32} jb .Levex.memset_evex_5
    movzx eax, sil
    imul eax, eax, 0x1010101
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], eax
    mov rax, rdi
    ret
.Levex.memset_evex_2:
    movzx ecx, sil
    mov rax, 0x101010101010101
    imul rcx, rax
    mov qword ptr [rdi], rcx
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Levex.memset_evex_3:
    cmp rdx, 256
    ja .Levex.memset_evex_6
    vpbroadcastb ymm16, esi
    vmovdqu64 ymmword ptr [rdi], ymm16
    vmovdqu64 ymmword ptr [rdi + 32], ymm16
    vmovdqu64 ymmword ptr [rdi + 64], ymm16
    vmovdqu64 ymmword ptr [rdi + 96], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 128], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 96], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex.memset_evex_4:
    mov rax, rdi
    ret
.Levex.memset_evex_5:
    test rdx, rdx
    je .Levex.memset_evex_7
    mov byte ptr [rdi], sil
    mov rax, rdx
    shr rax, 1
    mov byte ptr [rdi + rax], sil
    mov byte ptr [rdi + rdx - 1], sil
    mov rax, rdi
    ret
.Levex.memset_evex_6:
    cmp rdx, 512
    {disp32} ja .Levex.memset_evex_8
    vpbroadcastb ymm16, esi
    vmovdqu64 ymmword ptr [rdi], ymm16
    vmovdqu64 ymmword ptr [rdi + 32], ymm16
    vmovdqu64 ymmword ptr [rdi + 64], ymm16
    vmovdqu64 ymmword ptr [rdi + 96], ymm16
    vmovdqu64 ymmword ptr [rdi + 128], ymm16
    vmovdqu64 ymmword ptr [rdi + 160], ymm16
    vmovdqu64 ymmword ptr [rdi + 192], ymm16
    vmovdqu64 ymmword ptr [rdi + 224], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 256], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 224], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 192], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 160], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 128], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 96], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex.memset_evex_7:
    mov rax, rdi
    ret
.Levex.memset_evex_8:
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_0]
    ja .Levex.memset_evex_9
    jmp qword ptr [rip + .Lslot_fill_0]
.Levex.memset_evex_9:
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_1]
    ja .Levex.memset_evex_10
    jmp qword ptr [rip + .Lslot_fill_1]
.Levex.memset_evex_10:
    jmp qword ptr [rip + .Lslot_fill_2]
.size evex.memset_evex, . - evex.memset_evex

.subsection 75
.balign 64, 0xcc
.type evex_jcc.memset_evex_jcc, @function
evex_jcc.memset_evex_jcc:
    cmp rdx, 32
    ja .Levex_jcc.memset_evex_jcc_0
    cmp rdx, 8
    jb .Levex_jcc.memset_evex_jcc_1
    cmp rdx, 16
    jb .Levex_jcc.memset_evex_jcc_2
    vpbroadcastb xmm0, esi
    vmovdqu xmmword ptr [rdi], xmm0
    vmovdqu xmmword ptr [rdi + rdx - 16], xmm0
    mov rax, rdi
    ret
.Levex_jcc.memset_evex_jcc_0:
    cmp rdx, 128
    ja .Levex_jcc.memset_evex_jcc_3
    vpbroadcastb ymm16, esi
    vmovdqu64 ymmword ptr [rdi], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    cmp rdx, 64
    jbe .Levex_jcc.memset_evex_jcc_4
    vmovdqu64 ymmword ptr [rdi + 32], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm16
    mov rax, rdi
    .balign 32
    ret
.Levex_jcc.memset_evex_jcc_1:
    cmp rdx, 4
    {disp32} jb .Levex_jcc.memset_evex_jcc_5
    movzx eax, sil
    imul eax, eax, 0x1010101
    mov dword ptr [rdi], eax
    mov dword ptr [rdi + rdx - 4], eax
    mov rax, rdi
    ret
.Levex_jcc.memset_evex_jcc_2:
    movzx ecx, sil
    mov rax, 0x101010101010101
    imul rcx, rax
    mov qword ptr [rdi], rcx
    mov qword ptr [rdi + rdx - 8], rcx
    mov rax, rdi
    ret
.Levex_jcc.memset_evex_jcc_3:
    .balign 32
    cmp rdx, 256
    ja .Levex_jcc.memset_evex_jcc_6
    vpbroadcastb ymm16, esi
    vmovdqu64 ymmword ptr [rdi], ymm16
    vmovdqu64 ymmword ptr [rdi + 32], ymm16
    vmovdqu64 ymmword ptr [rdi + 64], ymm16
    vmovdqu64 ymmword ptr [rdi + 96], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 128], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 96], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex_jcc.memset_evex_jcc_4:
    mov rax, rdi
    ret
.Levex_jcc.memset_evex_jcc_5:
    test rdx, rdx
    je .Levex_jcc.memset_evex_jcc_7
    mov byte ptr [rdi], sil
    mov rax, rdx
    shr rax, 1
    mov byte ptr [rdi + rax], sil
    mov byte ptr [rdi + rdx - 1], sil
    mov rax, rdi
    ret
.Levex_jcc.memset_evex_jcc_6:
    cmp rdx, 512
    {disp32} ja .Levex_jcc.memset_evex_jcc_8
    vpbroadcastb ymm16, esi
    vmovdqu64 ymmword ptr [rdi], ymm16
    vmovdqu64 ymmword ptr [rdi + 32], ymm16
    vmovdqu64 ymmword ptr [rdi + 64], ymm16
    vmovdqu64 ymmword ptr [rdi + 96], ymm16
    vmovdqu64 ymmword ptr [rdi + 128], ymm16
    vmovdqu64 ymmword ptr [rdi + 160], ymm16
    vmovdqu64 ymmword ptr [rdi + 192], ymm16
    vmovdqu64 ymmword ptr [rdi + 224], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 256], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 224], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 192], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 160], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 128], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 96], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 64], ymm16
    vmovdqu64 ymmword ptr [rdi + rdx - 32], ymm16
    mov rax, rdi
    ret
.Levex_jcc.memset_evex_jcc_7:
    mov rax, rdi
    ret
.Levex_jcc.memset_evex_jcc_8:
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_0]
    ja .Levex_jcc.memset_evex_jcc_9
    jmp qword ptr [rip + .Lslot_fill_0]
.Levex_jcc.memset_evex_jcc_9:
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_1]
    ja .Levex_jcc.memset_evex_jcc_10
    .balign 32
    jmp qword ptr [rip + .Lslot_fill_1]
.Levex_jcc.memset_evex_jcc_10:
    jmp qword ptr [rip + .Lslot_fill_2]
.size evex_jcc.memset_evex_jcc, . - evex_jcc.memset_evex_jcc

.macro fill_evex512_edges width
    vpbroadcastb zmm16, esi
    mov rcx, rdi
    lea r8, [rdi + rdx - \width]
    and rcx, -64
    and r8, -64
    vmovdqu64 zmmword ptr [rdi], zmm16
    .set .Loff\@, 64
    .rept (\width / 64) - 1
        vmovdqu64 zmmword ptr [rcx + .Loff\@], zmm16
        .set .Loff\@, .Loff\@ + 64
    .endr
    cmp rcx, r8
    je 1f
    .set .Loff\@, 0
    .rept \width / 64
        vmovdqu64 zmmword ptr [r8 + .Loff\@], zmm16
        .set .Loff\@, .Loff\@ + 64
    .endr
1:
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm16
    mov rax, rdi
    ret
.endm

.subsection 87
.balign 64, 0xcc
.type evex512.memset_evex512, @function
evex512.memset_evex512:
    cmp rdx, 512
    ja .Levex512.memset_evex512_5
    cmp edx, 64
    ja .Lfill_other_size
    test edx, edx
    je .Lfill_short_return
    /* A masked-off access to the next page can still be expensive.
       Replicate bit 11 of the address to select a shift of 0 or 64-n.
       In the upper half of the page, end the window at dst+n. */
    vpbroadcastb zmm16, esi
    mov r8d, 64
    sub r8d, edx
    mov eax, edi
    shl eax, 20
    sar eax, 31
    and r8d, eax
    mov rcx, -2
    dec edx
    bzhi rcx, rcx, rdx
    /* Move the window back and shift the interior mask forward.
       The scalar stores cover the two ends even for n <= 2. */
    shlx rcx, rcx, r8
    neg r8
    kmovq k1, rcx
    vmovdqu8 zmmword ptr [rdi + r8]{k1}, zmm16
    mov byte ptr [rdi], sil
    mov byte ptr [rdi + rdx], sil
.Lfill_short_return:
    mov rax, rdi
    ret
.balign 64, 0xcc
.Lfill_other_size:
    cmp edx, 128
    ja .Levex512.memset_evex512_3
    vpbroadcastb zmm16, esi
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm16
    vmovdqu64 zmmword ptr [rdi], zmm16
    mov rax, rdi
    ret
.balign 32, 0xcc
.Levex512.memset_evex512_3:
    cmp edx, 256
    ja .Levex512.memset_evex512_4
    vpbroadcastb zmm16, esi
    vmovdqu64 zmmword ptr [rdi + rdx - 128], zmm16
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm16
    vmovdqu64 zmmword ptr [rdi], zmm16
    vmovdqu64 zmmword ptr [rdi + 64], zmm16
    mov rax, rdi
    ret
.balign 32, 0xcc
.Levex512.memset_evex512_4:
    vpbroadcastb zmm16, esi
    vmovdqu64 zmmword ptr [rdi + rdx - 256], zmm16
    vmovdqu64 zmmword ptr [rdi + rdx - 192], zmm16
    vmovdqu64 zmmword ptr [rdi + rdx - 128], zmm16
    vmovdqu64 zmmword ptr [rdi + rdx - 64], zmm16
    vmovdqu64 zmmword ptr [rdi], zmm16
    vmovdqu64 zmmword ptr [rdi + 64], zmm16
    vmovdqu64 zmmword ptr [rdi + 128], zmm16
    vmovdqu64 zmmword ptr [rdi + 192], zmm16
    mov rax, rdi
    ret
.balign 64, 0xcc
.Levex512.memset_evex512_5:
    cmp rdx, 1024
    ja .Lfill_evex512_2048
    fill_evex512_edges 512
.Lfill_evex512_2048:
    cmp rdx, 2048
    ja .Lfill_evex512_4096
    fill_evex512_edges 1024
.Lfill_evex512_4096:
    cmp rdx, 4096
    ja .Lfill_evex512_large
    fill_evex512_edges 2048
.Lfill_evex512_large:
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_0]
    ja .Levex512.memset_evex512_6
    lea rax, [rip + fill_rep]
    cmp qword ptr [rip + .Lslot_fill_0], rax
    jne .Lfill_evex512_other
    vpbroadcastb zmm16, esi
    mov r8, rdi
    mov rcx, rdx
    mov eax, esi
    lea r9, [rdi + rdx]
    and r9d, 63
    sub rcx, r9
    vmovdqu64 zmmword ptr [r8 + rdx - 64], zmm16
    rep stosb
    mov rax, r8
    ret
.Lfill_evex512_other:
    jmp qword ptr [rip + .Lslot_fill_0]
.Levex512.memset_evex512_6:
    cmp rdx, qword ptr [rip + .Lslot_fill_cut_1]
    ja .Levex512.memset_evex512_7
    jmp qword ptr [rip + .Lslot_fill_1]
.Levex512.memset_evex512_7:
    cmp rdx, qword ptr [rip + fill_cut_2]
    ja .Lfill_evex512_last
    jmp qword ptr [rip + .Lslot_fill_2]
.Lfill_evex512_last:
    jmp qword ptr [rip + fill_slot_3]
.size evex512.memset_evex512, . - evex512.memset_evex512

.pushsection .data.str_fill, "aw", @progbits
.balign 8
.Lslot_fill_3:
fill_slot_3:
    .quad fill_rep
.Lslot_fill_cut_2:
fill_cut_2:
    .quad -1
.popsection
