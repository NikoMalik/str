.subsection 103
.balign 64, 0xcc
.type fill_loop_sse2, @function
fill_loop_sse2:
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
    jae .Lfill_loop_sse2_1
    .balign 32
.Lfill_loop_sse2_0:
    movdqa xmmword ptr [rax], xmm0
    movdqa xmmword ptr [rax + 16], xmm0
    movdqa xmmword ptr [rax + 32], xmm0
    movdqa xmmword ptr [rax + 48], xmm0
    add rax, 64
    cmp rax, rcx
    jb .Lfill_loop_sse2_0
.Lfill_loop_sse2_1:
    movdqu xmmword ptr [rcx], xmm0
    movdqu xmmword ptr [rdx - 48], xmm0
    movdqu xmmword ptr [rdx - 32], xmm0
    movdqu xmmword ptr [rdx - 16], xmm0
    mov rax, rdi
    ret
.size fill_loop_sse2, . - fill_loop_sse2

.subsection 104
.balign 64, 0xcc
.type fill_nt_sse2, @function
fill_nt_sse2:
    movd xmm0, esi
    punpcklbw xmm0, xmm0
    pshuflw xmm0, xmm0, 0
    pshufd xmm0, xmm0, 0
    lea rdx, [rdi + rdx]
    lea rcx, [rdx - 64]
    mov rax, rdi
    and rax, -64
    add rax, 64
    movdqu xmmword ptr [rdi], xmm0
    movdqu xmmword ptr [rdi + 16], xmm0
    movdqu xmmword ptr [rdi + 32], xmm0
    movdqu xmmword ptr [rdi + 48], xmm0
    cmp rax, rcx
    jae .Lfill_nt_sse2_1
    .balign 32
.Lfill_nt_sse2_0:
    movntdq xmmword ptr [rax], xmm0
    movntdq xmmword ptr [rax + 16], xmm0
    movntdq xmmword ptr [rax + 32], xmm0
    movntdq xmmword ptr [rax + 48], xmm0
    add rax, 64
    cmp rax, rcx
    jb .Lfill_nt_sse2_0
.Lfill_nt_sse2_1:
    sfence
    movdqu xmmword ptr [rcx], xmm0
    movdqu xmmword ptr [rdx - 48], xmm0
    movdqu xmmword ptr [rdx - 32], xmm0
    movdqu xmmword ptr [rdx - 16], xmm0
    mov rax, rdi
    ret
.size fill_nt_sse2, . - fill_nt_sse2

.subsection 113
.balign 64, 0xcc
.type fill_rep, @function
fill_rep:
.type jcc.fill_rep, @function
jcc.fill_rep:
    mov r8, rdi
    mov eax, esi
    mov rcx, rdx
    rep stosb
    mov rax, r8
    ret
.size fill_rep, . - fill_rep
.size jcc.fill_rep, . - jcc.fill_rep

.subsection 114
.balign 64, 0xcc
.type fill_loop_sse42, @function
fill_loop_sse42:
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
    jae .Lfill_loop_sse42_1
    .balign 32
.Lfill_loop_sse42_0:
    movdqa xmmword ptr [rax], xmm1
    movdqa xmmword ptr [rax + 16], xmm1
    movdqa xmmword ptr [rax + 32], xmm1
    movdqa xmmword ptr [rax + 48], xmm1
    add rax, 64
    cmp rax, rcx
    jb .Lfill_loop_sse42_0
.Lfill_loop_sse42_1:
    movdqu xmmword ptr [rcx], xmm1
    movdqu xmmword ptr [rdx - 48], xmm1
    movdqu xmmword ptr [rdx - 32], xmm1
    movdqu xmmword ptr [rdx - 16], xmm1
    mov rax, rdi
    ret
.size fill_loop_sse42, . - fill_loop_sse42

.subsection 115
.balign 64, 0xcc
.type fill_nt_sse42, @function
fill_nt_sse42:
    pxor xmm0, xmm0
    movd xmm1, esi
    pshufb xmm1, xmm0
    lea rdx, [rdi + rdx]
    lea rcx, [rdx - 64]
    mov rax, rdi
    and rax, -64
    add rax, 64
    movdqu xmmword ptr [rdi], xmm1
    movdqu xmmword ptr [rdi + 16], xmm1
    movdqu xmmword ptr [rdi + 32], xmm1
    movdqu xmmword ptr [rdi + 48], xmm1
    cmp rax, rcx
    jae .Lfill_nt_sse42_1
    .balign 32
.Lfill_nt_sse42_0:
    movntdq xmmword ptr [rax], xmm1
    movntdq xmmword ptr [rax + 16], xmm1
    movntdq xmmword ptr [rax + 32], xmm1
    movntdq xmmword ptr [rax + 48], xmm1
    add rax, 64
    cmp rax, rcx
    jb .Lfill_nt_sse42_0
.Lfill_nt_sse42_1:
    sfence
    movdqu xmmword ptr [rcx], xmm1
    movdqu xmmword ptr [rdx - 48], xmm1
    movdqu xmmword ptr [rdx - 32], xmm1
    movdqu xmmword ptr [rdx - 16], xmm1
    mov rax, rdi
    ret
.size fill_nt_sse42, . - fill_nt_sse42

.subsection 128
.balign 64, 0xcc
.type fill_loop_avx2, @function
fill_loop_avx2:
.type jcc.fill_loop_avx2, @function
jcc.fill_loop_avx2:
    vmovd xmm0, esi
    vpbroadcastb ymm0, xmm0
    lea rdx, [rdi + rdx]
    lea rcx, [rdx - 128]
    lea rax, [rdi + 128]
    and rax, -32
    vmovdqu ymmword ptr [rdi], ymm0
    vmovdqu ymmword ptr [rdi + 32], ymm0
    vmovdqu ymmword ptr [rdi + 64], ymm0
    vmovdqu ymmword ptr [rdi + 96], ymm0
    cmp rax, rcx
    jae .Lfill_loop_avx2_1
    .balign 32
.Lfill_loop_avx2_0:
    vmovdqa ymmword ptr [rax], ymm0
    vmovdqa ymmword ptr [rax + 32], ymm0
    vmovdqa ymmword ptr [rax + 64], ymm0
    vmovdqa ymmword ptr [rax + 96], ymm0
    sub rax, -128
    cmp rax, rcx
    jb .Lfill_loop_avx2_0
.Lfill_loop_avx2_1:
    vmovdqu ymmword ptr [rcx], ymm0
    vmovdqu ymmword ptr [rdx - 96], ymm0
    vmovdqu ymmword ptr [rdx - 64], ymm0
    vmovdqu ymmword ptr [rdx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.size fill_loop_avx2, . - fill_loop_avx2
.size jcc.fill_loop_avx2, . - jcc.fill_loop_avx2

.subsection 129
.balign 64, 0xcc
.type fill_nt_avx2, @function
fill_nt_avx2:
.type jcc.fill_nt_avx2, @function
jcc.fill_nt_avx2:
    vmovd xmm0, esi
    vpbroadcastb ymm0, xmm0
    lea rdx, [rdi + rdx]
    lea rcx, [rdx - 128]
    mov rax, rdi
    and rax, -64
    add rax, 64
    vmovdqu ymmword ptr [rdi], ymm0
    vmovdqu ymmword ptr [rdi + 32], ymm0
    cmp rax, rcx
    jae .Lfill_nt_avx2_1
    .balign 16
.Lfill_nt_avx2_0:
    vmovntdq ymmword ptr [rax], ymm0
    vmovntdq ymmword ptr [rax + 32], ymm0
    vmovntdq ymmword ptr [rax + 64], ymm0
    vmovntdq ymmword ptr [rax + 96], ymm0
    sub rax, -128
    cmp rax, rcx
    jb .Lfill_nt_avx2_0
.Lfill_nt_avx2_1:
    sfence
    vmovdqu ymmword ptr [rcx], ymm0
    vmovdqu ymmword ptr [rdx - 96], ymm0
    vmovdqu ymmword ptr [rdx - 64], ymm0
    vmovdqu ymmword ptr [rdx - 32], ymm0
    mov rax, rdi
    vzeroupper
    ret
.size fill_nt_avx2, . - fill_nt_avx2
.size jcc.fill_nt_avx2, . - jcc.fill_nt_avx2

.subsection 143
.balign 64, 0xcc
.type fill_loop_evex, @function
fill_loop_evex:
    vpbroadcastb ymm16, esi
    lea rdx, [rdi + rdx]
    lea rcx, [rdx - 128]
    lea rax, [rdi + 128]
    and rax, -32
    vmovdqu64 ymmword ptr [rdi], ymm16
    vmovdqu64 ymmword ptr [rdi + 32], ymm16
    vmovdqu64 ymmword ptr [rdi + 64], ymm16
    vmovdqu64 ymmword ptr [rdi + 96], ymm16
    cmp rax, rcx
    jae .Lfill_loop_evex_1
    .balign 32
.Lfill_loop_evex_0:
    vmovdqa64 ymmword ptr [rax], ymm16
    vmovdqa64 ymmword ptr [rax + 32], ymm16
    vmovdqa64 ymmword ptr [rax + 64], ymm16
    vmovdqa64 ymmword ptr [rax + 96], ymm16
    sub rax, -128
    cmp rax, rcx
    jb .Lfill_loop_evex_0
.Lfill_loop_evex_1:
    vmovdqu64 ymmword ptr [rcx], ymm16
    vmovdqu64 ymmword ptr [rdx - 96], ymm16
    vmovdqu64 ymmword ptr [rdx - 64], ymm16
    vmovdqu64 ymmword ptr [rdx - 32], ymm16
    mov rax, rdi
    ret
.size fill_loop_evex, . - fill_loop_evex

.subsection 151
.balign 64, 0xcc
.type fill_loop_evex512, @function
fill_loop_evex512:
    vpbroadcastb zmm16, esi
    lea rdx, [rdi + rdx]
    lea rcx, [rdx - 256]
    lea rax, [rdi + 256]
    and rax, -64
    vmovdqu64 zmmword ptr [rdi], zmm16
    vmovdqu64 zmmword ptr [rdi + 64], zmm16
    vmovdqu64 zmmword ptr [rdi + 128], zmm16
    vmovdqu64 zmmword ptr [rdi + 192], zmm16
    cmp rax, rcx
    jae .Lfill_loop_evex512_1
    .balign 32
.Lfill_loop_evex512_0:
    vmovdqa64 zmmword ptr [rax], zmm16
    vmovdqa64 zmmword ptr [rax + 64], zmm16
    vmovdqa64 zmmword ptr [rax + 128], zmm16
    vmovdqa64 zmmword ptr [rax + 192], zmm16
    add rax, 256
    cmp rax, rcx
    jb .Lfill_loop_evex512_0
.Lfill_loop_evex512_1:
    vmovdqu64 zmmword ptr [rcx], zmm16
    vmovdqu64 zmmword ptr [rdx - 192], zmm16
    vmovdqu64 zmmword ptr [rdx - 128], zmm16
    vmovdqu64 zmmword ptr [rdx - 64], zmm16
    mov rax, rdi
    ret
.size fill_loop_evex512, . - fill_loop_evex512

.subsection 152
.balign 64, 0xcc
.type fill_nt_evex512, @function
fill_nt_evex512:
.type jcc.fill_nt_evex512, @function
jcc.fill_nt_evex512:
    vpbroadcastb zmm16, esi
    lea rdx, [rdi + rdx]
    lea rcx, [rdx - 256]
    mov rax, rdi
    and rax, -64
    add rax, 64
    vmovdqu64 zmmword ptr [rdi], zmm16
    cmp rax, rcx
    jae .Lfill_nt_evex512_1
    .balign 16
.Lfill_nt_evex512_0:
    vmovntdq zmmword ptr [rax], zmm16
    vmovntdq zmmword ptr [rax + 64], zmm16
    vmovntdq zmmword ptr [rax + 128], zmm16
    vmovntdq zmmword ptr [rax + 192], zmm16
    add rax, 256
    cmp rax, rcx
    jb .Lfill_nt_evex512_0
.Lfill_nt_evex512_1:
    sfence
    vmovdqu64 zmmword ptr [rcx], zmm16
    vmovdqu64 zmmword ptr [rdx - 192], zmm16
    vmovdqu64 zmmword ptr [rdx - 128], zmm16
    vmovdqu64 zmmword ptr [rdx - 64], zmm16
    mov rax, rdi
    ret
.size fill_nt_evex512, . - fill_nt_evex512
.size jcc.fill_nt_evex512, . - jcc.fill_nt_evex512

.subsection 168
.balign 64, 0xcc
.type jcc.fill_loop_evex, @function
jcc.fill_loop_evex:
    vpbroadcastb ymm16, esi
    lea rdx, [rdi + rdx]
    lea rcx, [rdx - 128]
    lea rax, [rdi + 128]
    and rax, -32
    vmovdqu64 ymmword ptr [rdi], ymm16
    vmovdqu64 ymmword ptr [rdi + 32], ymm16
    vmovdqu64 ymmword ptr [rdi + 64], ymm16
    vmovdqu64 ymmword ptr [rdi + 96], ymm16
    cmp rax, rcx
    jae .Ljcc.fill_loop_evex_1
    .balign 32
.Ljcc.fill_loop_evex_0:
    vmovdqa64 ymmword ptr [rax], ymm16
    vmovdqa64 ymmword ptr [rax + 32], ymm16
    vmovdqa64 ymmword ptr [rax + 64], ymm16
    vmovdqa64 ymmword ptr [rax + 96], ymm16
    sub rax, -128
    .balign 32
    cmp rax, rcx
    jb .Ljcc.fill_loop_evex_0
.Ljcc.fill_loop_evex_1:
    vmovdqu64 ymmword ptr [rcx], ymm16
    vmovdqu64 ymmword ptr [rdx - 96], ymm16
    vmovdqu64 ymmword ptr [rdx - 64], ymm16
    vmovdqu64 ymmword ptr [rdx - 32], ymm16
    mov rax, rdi
    ret
.size jcc.fill_loop_evex, . - jcc.fill_loop_evex
