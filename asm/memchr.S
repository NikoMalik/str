.subsection 10
.balign 64, 0xcc
.globl str_memchr
.type str_memchr, @function
str_memchr:
    mov rax, qword ptr [rip + .Lslot_memchr]
    lea rcx, [rip + evex512.memchr_evex512]
    cmp rcx, rax
    je evex512.memchr_evex512
    jmp rax
.size str_memchr, . - str_memchr

.subsection 20
.balign 64, 0xcc
.space 32, 0xcc
.type base.memchr_sse2, @function
base.memchr_sse2:
    test rdx, rdx
    je .Lbase.memchr_sse2_2
    movd xmm1, esi
    punpcklbw xmm1, xmm1
    pshuflw xmm1, xmm1, 0
    pshufd xmm1, xmm1, 0
    mov r8d, edi
    and r8d, 4095
    cmp r8d, 4080
    ja .Lbase.memchr_sse2_3
    movdqu xmm0, xmmword ptr [rdi]
    pcmpeqb xmm0, xmm1
    pmovmskb eax, xmm0
    test eax, eax
    je .Lbase.memchr_sse2_4
.Lbase.memchr_sse2_0:
    tzcnt ecx, eax
.Lbase.memchr_sse2_1:
    lea rsi, [rdi + rcx]
    xor eax, eax
    cmp rcx, rdx
    cmovb rax, rsi
    ret
.Lbase.memchr_sse2_2:
    xor eax, eax
    ret
.Lbase.memchr_sse2_3:
    mov rax, rdi
    and rax, -16
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmmword ptr [rax]
    pmovmskb eax, xmm0
    mov ecx, edi
    and ecx, 15
    shr eax, cl
    test eax, eax
    jne .Lbase.memchr_sse2_0
    mov eax, 4096
    sub rax, r8
    cmp rdx, rax
    ja .Lbase.memchr_sse2_5
    xor eax, eax
    ret
.Lbase.memchr_sse2_4:
    cmp rdx, 16
    ja .Lbase.memchr_sse2_5
    xor eax, eax
    ret
.Lbase.memchr_sse2_5:
    mov rax, rdi
    and rax, -16
    lea rcx, [rax + 16]
    pcmpeqb xmm1, xmmword ptr [rcx]
    pmovmskb eax, xmm1
    sub rcx, rdi
    test eax, eax
    je .Lbase.memchr_sse2_6
    tzcnt eax, eax
    lea rcx, [rcx + rax]
    jmp .Lbase.memchr_sse2_1
.Lbase.memchr_sse2_6:
    lea rax, [rcx + 16]
    cmp rax, rdx
    jb .Lbase.memchr_sse2_7
    xor eax, eax
    ret
.Lbase.memchr_sse2_7:
    jmp chr_loop_sse2
.size base.memchr_sse2, . - base.memchr_sse2

.subsection 32
.balign 64, 0xcc
.space 32, 0xcc
.type sse42.memchr_sse42, @function
sse42.memchr_sse42:
    test rdx, rdx
    je .Lsse42.memchr_sse42_2
    pxor xmm0, xmm0
    movd xmm1, esi
    pshufb xmm1, xmm0
    mov r8d, edi
    and r8d, 4095
    cmp r8d, 4080
    ja .Lsse42.memchr_sse42_3
    movdqu xmm0, xmmword ptr [rdi]
    pcmpeqb xmm0, xmm1
    pmovmskb eax, xmm0
    test eax, eax
    je .Lsse42.memchr_sse42_4
.Lsse42.memchr_sse42_0:
    tzcnt ecx, eax
.Lsse42.memchr_sse42_1:
    lea rsi, [rdi + rcx]
    xor eax, eax
    cmp rcx, rdx
    cmovb rax, rsi
    ret
.Lsse42.memchr_sse42_2:
    xor eax, eax
    ret
.Lsse42.memchr_sse42_3:
    mov rax, rdi
    and rax, -16
    movdqa xmm0, xmm1
    pcmpeqb xmm0, xmmword ptr [rax]
    pmovmskb eax, xmm0
    mov ecx, edi
    and ecx, 15
    shr eax, cl
    test eax, eax
    jne .Lsse42.memchr_sse42_0
    mov eax, 4096
    sub rax, r8
    cmp rdx, rax
    ja .Lsse42.memchr_sse42_5
    xor eax, eax
    ret
.Lsse42.memchr_sse42_4:
    cmp rdx, 16
    ja .Lsse42.memchr_sse42_5
    xor eax, eax
    ret
.Lsse42.memchr_sse42_5:
    mov rax, rdi
    and rax, -16
    lea rcx, [rax + 16]
    pcmpeqb xmm1, xmmword ptr [rcx]
    pmovmskb eax, xmm1
    sub rcx, rdi
    test eax, eax
    je .Lsse42.memchr_sse42_6
    tzcnt eax, eax
    lea rcx, [rcx + rax]
    jmp .Lsse42.memchr_sse42_1
.Lsse42.memchr_sse42_6:
    lea rax, [rcx + 16]
    cmp rax, rdx
    jb .Lsse42.memchr_sse42_7
    xor eax, eax
    ret
.Lsse42.memchr_sse42_7:
    jmp chr_loop_sse2
.size sse42.memchr_sse42, . - sse42.memchr_sse42

.macro memchr_entry_avx2 bundle, tail
.type \bundle\().memchr_\bundle, @function
\bundle\().memchr_\bundle:
    mov r8, rdi
    and r8, -64
    lea eax, [rdi + 64]
    test eax, 4032
    cmovnz r8, rdi
    test rdx, rdx
    je .L\bundle\().chr_empty
    vmovd xmm1, esi
    vpbroadcastb ymm1, xmm1
    vpcmpeqb ymm0, ymm1, ymmword ptr [r8]
    vpcmpeqb ymm2, ymm1, ymmword ptr [r8 + 32]
    xor r8d, edi
    vpmovmskb eax, ymm0
    vpmovmskb ecx, ymm2
    shl rcx, 32
    or rax, rcx
    shrx rax, rax, r8
    mov ecx, 64
    sub ecx, r8d
    cmp rdx, rcx
    ja .L\bundle\().chr_long
    bzhi rcx, rax, rdx
    tzcnt rax, rcx
    lea rax, [rdi + rax]
    cmovc rax, rcx
    vzeroupper
    ret
.L\bundle\().chr_long:
    tzcnt rax, rax
    jc .L\bundle\().chr_next
    lea rax, [rdi + rax]
    vzeroupper
    ret
.L\bundle\().chr_empty:
    xor eax, eax
    ret
.L\bundle\().chr_hit:
    tzcnt ecx, ecx
    lea r8, [rdi + rcx]
    xor eax, eax
    cmp rcx, rdx
    cmovb rax, r8
    vzeroupper
    ret
.L\bundle\().chr_miss:
    xor eax, eax
    vzeroupper
    ret
.L\bundle\().chr_next:
    lea r8, [rdi + 64]
    and r8, -64
    sub rdi, r8
    add rdx, rdi
    vpcmpeqb ymm0, ymm1, ymmword ptr [r8]
    vpmovmskb ecx, ymm0
    mov rdi, r8
    test ecx, ecx
    jne .L\bundle\().chr_hit
    cmp rdx, 32
    jbe .L\bundle\().chr_miss
    vpcmpeqb ymm0, ymm1, ymmword ptr [r8 + 32]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .L\bundle\().chr_hit32
    cmp rdx, 64
    jbe .L\bundle\().chr_miss
    vpcmpeqb ymm0, ymm1, ymmword ptr [r8 + 64]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .L\bundle\().chr_hit64
    cmp rdx, 96
    jbe .L\bundle\().chr_miss
    lea rdi, [r8 + 96]
    add rdx, -96
    vpcmpeqb ymm0, ymm1, ymmword ptr [rdi]
    vpmovmskb ecx, ymm0
    test ecx, ecx
    jne .L\bundle\().chr_hit
    cmp rdx, 32
    jbe .L\bundle\().chr_miss
    lea ecx, [rdi + 32]
    and rcx, 127
    sub rdi, rcx
    add rdx, rcx
    jmp \tail
.L\bundle\().chr_hit32:
    lea rdi, [r8 + 32]
    sub rdx, 32
    jmp .L\bundle\().chr_hit
.L\bundle\().chr_hit64:
    lea rdi, [r8 + 64]
    sub rdx, 64
    jmp .L\bundle\().chr_hit
.size \bundle\().memchr_\bundle, . - \bundle\().memchr_\bundle
.endm

.subsection 44
.balign 64, 0xcc
.space 32, 0xcc
memchr_entry_avx2 avx2, chr_loop_avx2

.subsection 56
.balign 64, 0xcc
.space 32, 0xcc
memchr_entry_avx2 avx2_jcc, jcc.chr_loop_avx2

.subsection 68
.balign 64, 0xcc
.space 32, 0xcc
.type evex.memchr_evex512, @function
evex.memchr_evex512:
    test rdx, rdx
    je .Levex.memchr_evex512_0
    vpbroadcastb zmm16, esi
    mov r8d, edi
    and r8d, 4095
    cmp r8d, 4032
    ja .Levex.memchr_evex512_1
    vpcmpeqb k0, zmm16, zmmword ptr [rdi]
    kmovq rax, k0
    cmp rdx, 64
    ja .Levex.memchr_evex512_4
    bzhi rcx, rax, rdx
    tzcnt rax, rcx
    lea rdx, [rdi + rax]
    xor eax, eax
    test rcx, rcx
    cmovne rax, rdx
    ret
.Levex.memchr_evex512_0:
    xor eax, eax
    ret
.Levex.memchr_evex512_1:
    mov rax, rdi
    and rax, -64
    vpcmpeqb k0, zmm16, zmmword ptr [rax]
    kmovq rax, k0
    shrx rax, rax, rdi
    test rax, rax
    je .Levex.memchr_evex512_5
.Levex.memchr_evex512_2:
    tzcnt rcx, rax
.Levex.memchr_evex512_3:
    lea rsi, [rdi + rcx]
    xor eax, eax
    cmp rcx, rdx
    cmovb rax, rsi
    ret
.Levex.memchr_evex512_4:
    test rax, rax
    je .Levex.memchr_evex512_6
    tzcnt rax, rax
    lea rax, [rdi + rax]
    ret
.Levex.memchr_evex512_5:
    mov ecx, 4096
    sub rcx, r8
    cmp rdx, rcx
    ja .Levex.memchr_evex512_8
    xor eax, eax
    ret
.Levex.memchr_evex512_6:
    mov rax, rdi
    and rax, -64
    lea rcx, [rax + 64]
.Levex.memchr_evex512_7:
    mov rax, rcx
    sub rax, rdi
    sub rdx, rax
    vpcmpeqb k0, zmm16, zmmword ptr [rcx]
    kmovq rax, k0
    mov rdi, rdx
    test rax, rax
    jne .Levex.memchr_evex512_9
    cmp rdx, 64
    jbe .Levex.memchr_evex512_10
    lea rdi, [rdx - 64]
    vpcmpeqb k0, zmm16, zmmword ptr [rcx + 64]
    kmovq rax, k0
    test rax, rax
    jne .Levex.memchr_evex512_11
    cmp rdi, 64
    jbe .Levex.memchr_evex512_12
    lea rdi, [rcx + 96]
    add rdx, -96
    cmp rdx, qword ptr [rip + .Lslot_chr_cut_0]
    ja .Levex.memchr_evex512_13
    jmp qword ptr [rip + .Lslot_chr_0]
.Levex.memchr_evex512_8:
    vpcmpeqb k0, zmm16, zmmword ptr [rdi + rcx]
    kmovq rax, k0
    test rax, rax
    je .Levex.memchr_evex512_14
    tzcnt rax, rax
    lea rcx, [rcx + rax]
    jmp .Levex.memchr_evex512_3
.Levex.memchr_evex512_9:
    mov rdx, rdi
    mov rdi, rcx
    jmp .Levex.memchr_evex512_2
.Levex.memchr_evex512_10:
    xor eax, eax
    ret
.Levex.memchr_evex512_11:
    add rcx, 64
    jmp .Levex.memchr_evex512_9
.Levex.memchr_evex512_12:
    xor eax, eax
    ret
.Levex.memchr_evex512_13:
    cmp rdx, qword ptr [rip + .Lslot_chr_cut_1]
    ja .Levex.memchr_evex512_15
    jmp qword ptr [rip + .Lslot_chr_1]
.Levex.memchr_evex512_14:
    mov eax, 0x1040
    sub rax, r8
    lea rcx, [rdi + rcx + 64]
    cmp rdx, rax
    ja .Levex.memchr_evex512_7
    xor eax, eax
    ret
.Levex.memchr_evex512_15:
    jmp qword ptr [rip + .Lslot_chr_2]
.size evex.memchr_evex512, . - evex.memchr_evex512

.subsection 80
.balign 64, 0xcc
.space 32, 0xcc
.type evex_jcc.memchr_evex512_jcc, @function
evex_jcc.memchr_evex512_jcc:
    test rdx, rdx
    je .Levex_jcc.memchr_evex512_jcc_0
    vpbroadcastb zmm16, esi
    mov r8d, edi
    and r8d, 4095
    cmp r8d, 4032
    ja .Levex_jcc.memchr_evex512_jcc_1
    vpcmpeqb k0, zmm16, zmmword ptr [rdi]
    kmovq rax, k0
    cmp rdx, 64
    ja .Levex_jcc.memchr_evex512_jcc_4
    bzhi rcx, rax, rdx
    tzcnt rax, rcx
    lea rdx, [rdi + rax]
    xor eax, eax
    test rcx, rcx
    cmovne rax, rdx
    ret
.Levex_jcc.memchr_evex512_jcc_0:
    xor eax, eax
    ret
.Levex_jcc.memchr_evex512_jcc_1:
    mov rax, rdi
    and rax, -64
    vpcmpeqb k0, zmm16, zmmword ptr [rax]
    kmovq rax, k0
    shrx rax, rax, rdi
    test rax, rax
    je .Levex_jcc.memchr_evex512_jcc_5
.Levex_jcc.memchr_evex512_jcc_2:
    tzcnt rcx, rax
.Levex_jcc.memchr_evex512_jcc_3:
    lea rsi, [rdi + rcx]
    xor eax, eax
    cmp rcx, rdx
    cmovb rax, rsi
    ret
.Levex_jcc.memchr_evex512_jcc_4:
    test rax, rax
    je .Levex_jcc.memchr_evex512_jcc_6
    tzcnt rax, rax
    lea rax, [rdi + rax]
    ret
.Levex_jcc.memchr_evex512_jcc_5:
    mov ecx, 4096
    sub rcx, r8
    cmp rdx, rcx
    ja .Levex_jcc.memchr_evex512_jcc_8
    xor eax, eax
    ret
.Levex_jcc.memchr_evex512_jcc_6:
    mov rax, rdi
    and rax, -64
    lea rcx, [rax + 64]
.Levex_jcc.memchr_evex512_jcc_7:
    mov rax, rcx
    sub rax, rdi
    sub rdx, rax
    vpcmpeqb k0, zmm16, zmmword ptr [rcx]
    kmovq rax, k0
    mov rdi, rdx
    test rax, rax
    jne .Levex_jcc.memchr_evex512_jcc_9
    .balign 32
    cmp rdx, 64
    jbe .Levex_jcc.memchr_evex512_jcc_10
    lea rdi, [rdx - 64]
    vpcmpeqb k0, zmm16, zmmword ptr [rcx + 64]
    kmovq rax, k0
    test rax, rax
    jne .Levex_jcc.memchr_evex512_jcc_11
    .balign 32
    cmp rdi, 64
    jbe .Levex_jcc.memchr_evex512_jcc_12
    lea rdi, [rcx + 96]
    add rdx, -96
    cmp rdx, qword ptr [rip + .Lslot_chr_cut_0]
    ja .Levex_jcc.memchr_evex512_jcc_13
    jmp qword ptr [rip + .Lslot_chr_0]
.Levex_jcc.memchr_evex512_jcc_8:
    vpcmpeqb k0, zmm16, zmmword ptr [rdi + rcx]
    kmovq rax, k0
    test rax, rax
    je .Levex_jcc.memchr_evex512_jcc_14
    tzcnt rax, rax
    lea rcx, [rcx + rax]
    jmp .Levex_jcc.memchr_evex512_jcc_3
.Levex_jcc.memchr_evex512_jcc_9:
    mov rdx, rdi
    mov rdi, rcx
    jmp .Levex_jcc.memchr_evex512_jcc_2
.Levex_jcc.memchr_evex512_jcc_10:
    xor eax, eax
    ret
.Levex_jcc.memchr_evex512_jcc_11:
    add rcx, 64
    jmp .Levex_jcc.memchr_evex512_jcc_9
.Levex_jcc.memchr_evex512_jcc_12:
    xor eax, eax
    ret
.Levex_jcc.memchr_evex512_jcc_13:
    cmp rdx, qword ptr [rip + .Lslot_chr_cut_1]
    ja .Levex_jcc.memchr_evex512_jcc_15
    .balign 32
    jmp qword ptr [rip + .Lslot_chr_1]
.Levex_jcc.memchr_evex512_jcc_14:
    mov eax, 0x1040
    sub rax, r8
    lea rcx, [rdi + rcx + 64]
    cmp rdx, rax
    ja .Levex_jcc.memchr_evex512_jcc_7
    xor eax, eax
    ret
.Levex_jcc.memchr_evex512_jcc_15:
    .balign 32
    jmp qword ptr [rip + .Lslot_chr_2]
.size evex_jcc.memchr_evex512_jcc, . - evex_jcc.memchr_evex512_jcc

.subsection 92
.balign 64, 0xcc
.space 32, 0xcc
.type evex512.memchr_evex512, @function
evex512.memchr_evex512:
    vpbroadcastb zmm16, esi
    mov r8d, edi
    and r8d, 4095
    cmp r8d, 4032
    ja .Levex512.memchr_evex512_1
    cmp rdx, 64
    jbe .Levex512.memchr_evex512_4
    vpcmpeqb k0, zmm16, zmmword ptr [rdi]
    kmovq rax, k0
    test rax, rax
    je .Levex512.memchr_evex512_6
    tzcnt rax, rax
    lea rax, [rdi + rax]
    ret
.Levex512.memchr_evex512_4:
    test rdx, rdx
    je .Levex512.memchr_evex512_0
    vpcmpeqb k0, zmm16, zmmword ptr [rdi]
    kmovq rax, k0
    bzhi rcx, rax, rdx
    tzcnt rax, rcx
    lea rax, [rdi + rax]
    cmovc rax, rcx
    ret
.Levex512.memchr_evex512_0:
    xor eax, eax
    ret
.Levex512.memchr_evex512_1:
    test rdx, rdx
    je .Levex512.memchr_evex512_0
    mov rax, rdi
    and rax, -64
    vpcmpeqb k0, zmm16, zmmword ptr [rax]
    kmovq rax, k0
    shrx rax, rax, rdi
    test rax, rax
    je .Levex512.memchr_evex512_5
.Levex512.memchr_evex512_2:
    tzcnt rcx, rax
.Levex512.memchr_evex512_3:
    lea rsi, [rdi + rcx]
    xor eax, eax
    cmp rcx, rdx
    cmovb rax, rsi
    ret
.Levex512.memchr_evex512_5:
    mov ecx, 4096
    sub rcx, r8
    cmp rdx, rcx
    ja .Levex512.memchr_evex512_8
    xor eax, eax
    ret
.Levex512.memchr_evex512_6:
    mov rax, rdi
    and rax, -64
    lea rcx, [rax + 64]
.Levex512.memchr_evex512_7:
    mov rax, rcx
    sub rax, rdi
    sub rdx, rax
    vpcmpeqb k0, zmm16, zmmword ptr [rcx]
    kortestq k0, k0
    jne .Levex512.memchr_evex512_9
    cmp rdx, 64
    jbe .Levex512.memchr_evex512_10
    vpcmpeqb k0, zmm16, zmmword ptr [rcx + 64]
    kortestq k0, k0
    jne .Levex512.memchr_evex512_11
    cmp rdx, 128
    jbe .Levex512.memchr_evex512_10
    vpcmpeqb k0, zmm16, zmmword ptr [rcx + 128]
    kortestq k0, k0
    jne .Lchr_hit128
    cmp rdx, 192
    jbe .Levex512.memchr_evex512_10
    vpcmpeqb k0, zmm16, zmmword ptr [rcx + 192]
    kortestq k0, k0
    jne .Lchr_hit192
    cmp rdx, 256
    jbe .Levex512.memchr_evex512_10
    lea rdi, [rcx + 256]
    and rdi, -256
    sub rdi, 32
    sub rcx, rdi
    add rdx, rcx
    cmp rdx, qword ptr [rip + .Lslot_chr_cut_0]
    ja .Levex512.memchr_evex512_13
    jmp qword ptr [rip + .Lslot_chr_0]
.Levex512.memchr_evex512_8:
    vpcmpeqb k0, zmm16, zmmword ptr [rdi + rcx]
    kmovq rax, k0
    test rax, rax
    je .Levex512.memchr_evex512_14
    tzcnt rax, rax
    lea rcx, [rcx + rax]
    jmp .Levex512.memchr_evex512_3
.Levex512.memchr_evex512_9:
    kmovq rax, k0
    mov rdi, rcx
    jmp .Levex512.memchr_evex512_2
.Levex512.memchr_evex512_10:
    xor eax, eax
    ret
.Levex512.memchr_evex512_11:
    add rcx, 64
    sub rdx, 64
    jmp .Levex512.memchr_evex512_9
.Lchr_hit128:
    sub rcx, -128
    sub rdx, 128
    jmp .Levex512.memchr_evex512_9
.Lchr_hit192:
    add rcx, 192
    sub rdx, 192
    jmp .Levex512.memchr_evex512_9
.Levex512.memchr_evex512_13:
    cmp rdx, qword ptr [rip + .Lslot_chr_cut_1]
    ja .Levex512.memchr_evex512_15
    jmp qword ptr [rip + .Lslot_chr_1]
.Levex512.memchr_evex512_14:
    mov eax, 0x1040
    sub rax, r8
    lea rcx, [rdi + rcx + 64]
    cmp rdx, rax
    ja .Levex512.memchr_evex512_7
    xor eax, eax
    ret
.Levex512.memchr_evex512_15:
    jmp qword ptr [rip + .Lslot_chr_2]
.size evex512.memchr_evex512, . - evex512.memchr_evex512

.subsection 96
.balign 64, 0xcc
.type chr_loop_sse2, @function
chr_loop_sse2:
    lea rax, [rdi + 32]
    and rax, -16
    mov rcx, 0x7fffffffffffffff
    cmp rdx, rcx
    cmovb rcx, rdx
    movd xmm6, esi
    punpcklbw xmm6, xmm6
    pshuflw xmm6, xmm6, 0
    pshufd xmm6, xmm6, 0
    lea rdx, [rdi + rcx]
    lea rcx, [rdi + rcx]
    .balign 32
.Lchr_loop_sse2_0:
    mov rsi, rcx
    sub rsi, rax
    test eax, 63
    je .Lchr_loop_sse2_1
    cmp rsi, 16
    jl .Lchr_loop_sse2_1
    movdqa xmm0, xmm6
    pcmpeqb xmm0, xmmword ptr [rax]
    pmovmskb esi, xmm0
    mov rdi, rax
    test esi, esi
    jne .Lchr_loop_sse2_6
    add rax, 16
    jmp .Lchr_loop_sse2_0
.Lchr_loop_sse2_1:
    and rsi, -64
    lea rdi, [rax + rsi]
    mov r8, rax
    cmp rax, rdi
    je .Lchr_loop_sse2_3
.Lchr_loop_sse2_2:
    movdqa xmm5, xmm6
    pcmpeqb xmm5, xmmword ptr [rax]
    movdqa xmm4, xmm6
    pcmpeqb xmm4, xmmword ptr [rax + 16]
    movdqa xmm3, xmm6
    pcmpeqb xmm3, xmmword ptr [rax + 32]
    movdqa xmm2, xmm6
    pcmpeqb xmm2, xmmword ptr [rax + 48]
    movdqa xmm1, xmm5
    por xmm1, xmm4
    movdqa xmm0, xmm3
    por xmm0, xmm2
    por xmm1, xmm0
    pmovmskb esi, xmm1
    test esi, esi
    jne .Lchr_loop_sse2_8
    add rax, 64
    mov r8, rax
    cmp rax, rdi
    jne .Lchr_loop_sse2_2
.Lchr_loop_sse2_3:
    mov rdi, rcx
    sub rdi, rax
    cmp rdi, 16
    jl .Lchr_loop_sse2_9
    mov rdi, rax
    jmp .Lchr_loop_sse2_5
    .balign 32
.Lchr_loop_sse2_4:
    add rax, 16
    mov rdi, rcx
    sub rdi, rax
    cmp rdi, 16
    jl .Lchr_loop_sse2_9
    mov rdi, rax
.Lchr_loop_sse2_5:
    movdqa xmm0, xmm6
    pcmpeqb xmm0, xmmword ptr [rax]
    pmovmskb esi, xmm0
    test esi, esi
    je .Lchr_loop_sse2_4
.Lchr_loop_sse2_6:
    mov rax, rdi
.Lchr_loop_sse2_7:
    tzcnt ecx, esi
    lea rax, [rax + rcx]
    ret
.Lchr_loop_sse2_8:
    pmovmskb ecx, xmm5
    pmovmskb eax, xmm4
    shl rax, 16
    lea rcx, [rcx + rax]
    pmovmskb eax, xmm3
    shl rax, 32
    lea rcx, [rcx + rax]
    pmovmskb eax, xmm2
    shl rax, 48
    lea rax, [rcx + rax]
    tzcnt rax, rax
    lea rax, [r8 + rax]
    ret
.Lchr_loop_sse2_9:
    cmp rax, rdx
    jae .Lchr_loop_sse2_10
    movdqu xmm0, xmmword ptr [rdx - 16]
    pcmpeqb xmm0, xmm6
    pmovmskb esi, xmm0
    mov ecx, 16
    sub rcx, rdi
    shr esi, cl
    test esi, esi
    jne .Lchr_loop_sse2_7
    xor eax, eax
    ret
.Lchr_loop_sse2_10:
    xor eax, eax
    ret
.size chr_loop_sse2, . - chr_loop_sse2

.subsection 120
.balign 64, 0xcc
.type chr_loop_avx2, @function
chr_loop_avx2:
.type jcc.chr_loop_avx2, @function
jcc.chr_loop_avx2:
    lea rax, [rdi + 32]
    and rax, -32
    mov rcx, 0x7fffffffffffffff
    cmp rdx, rcx
    cmovb rcx, rdx
    vmovd xmm6, esi
    vpbroadcastb ymm6, xmm6
    lea rcx, [rdi + rcx]
    .balign 16
.Lchr_loop_avx2_0:
    test eax, 127
    je .Lchr_loop_avx2_1
    cmp rax, rcx
    jae .Lchr_loop_avx2_1
    vpcmpeqb ymm0, ymm6, ymmword ptr [rax]
    vpmovmskb edx, ymm0
    mov rsi, rax
    test edx, edx
    jne .Lchr_loop_avx2_4
    add rax, 32
    jmp .Lchr_loop_avx2_0
.Lchr_loop_avx2_1:
    mov rsi, rax
    cmp rax, rcx
    jae .Lchr_loop_avx2_3
    .balign 32
.Lchr_loop_avx2_2:
    vpcmpeqb ymm5, ymm6, ymmword ptr [rax]
    vpcmpeqb ymm4, ymm6, ymmword ptr [rax + 32]
    vpcmpeqb ymm3, ymm6, ymmword ptr [rax + 64]
    vpcmpeqb ymm2, ymm6, ymmword ptr [rax + 96]
    vpor ymm1, ymm5, ymm4
    vpor ymm0, ymm3, ymm2
    vpor ymm0, ymm1, ymm0
    vpmovmskb edx, ymm0
    test edx, edx
    jne .Lchr_loop_avx2_6
    sub rax, -128
    mov rsi, rax
    cmp rax, rcx
    jb .Lchr_loop_avx2_2
.Lchr_loop_avx2_3:
    xor eax, eax
    vzeroupper
    ret
.Lchr_loop_avx2_4:
    tzcnt eax, edx
.Lchr_loop_avx2_5:
    lea rdx, [rsi + rax]
    xor eax, eax
    cmp rdx, rcx
    cmovb rax, rdx
    vzeroupper
    ret
.Lchr_loop_avx2_6:
    vpmovmskb edx, ymm5
    test edx, edx
    jne .Lchr_loop_avx2_4
    vpmovmskb eax, ymm4
    test eax, eax
    je .Lchr_loop_avx2_7
    tzcnt eax, eax
    add rax, 32
    jmp .Lchr_loop_avx2_5
.Lchr_loop_avx2_7:
    vpmovmskb eax, ymm3
    test eax, eax
    je .Lchr_loop_avx2_8
    tzcnt eax, eax
    add rax, 64
    jmp .Lchr_loop_avx2_5
.Lchr_loop_avx2_8:
    vpmovmskb eax, ymm2
    tzcnt eax, eax
    add rax, 96
    jmp .Lchr_loop_avx2_5
.size chr_loop_avx2, . - chr_loop_avx2
.size jcc.chr_loop_avx2, . - jcc.chr_loop_avx2

.subsection 138
.balign 64, 0xcc
.type chr_loop_evex, @function
chr_loop_evex:
    mov rax, 0x7fffffffffffffff
    cmp rdx, rax
    cmovb rax, rdx
    vpbroadcastb ymm22, esi
    lea rcx, [rdi + rax]
    add rdi, 32
    mov rsi, rdi
    and rsi, -16
    and rdi, -32
    vpcmpeqb k0, ymm22, ymmword ptr [rdi]
    kmovd edx, k0
    sub rsi, rdi
    mov eax, 0xffffffff
    shlx eax, eax, esi
    and edx, eax
    je .Lchr_loop_evex_1
    tzcnt eax, edx
    lea rdx, [rdi + rax]
.Lchr_loop_evex_0:
    xor eax, eax
    cmp rdx, rcx
    cmovb rax, rdx
    ret
.Lchr_loop_evex_1:
    lea rdx, [rdi + 32]
    .balign 32
.Lchr_loop_evex_2:
    test edx, 127
    je .Lchr_loop_evex_3
    cmp rdx, rcx
    jae .Lchr_loop_evex_3
    vpcmpeqb k0, ymm22, ymmword ptr [rdx]
    kortestd k0, k0
    jne .Lchr_loop_evex_6
    add rdx, 32
    jmp .Lchr_loop_evex_2
.Lchr_loop_evex_3:
    mov rsi, rdx
    cmp rdx, rcx
    jae .Lchr_loop_evex_5
    .balign 16
.Lchr_loop_evex_4:
    vpxord ymm21, ymm22, ymmword ptr [rdx]
    vpxord ymm20, ymm22, ymmword ptr [rdx + 32]
    vpxord ymm19, ymm22, ymmword ptr [rdx + 64]
    vpxord ymm18, ymm22, ymmword ptr [rdx + 96]
    vpminub ymm17, ymm21, ymm20
    vpminub ymm16, ymm19, ymm18
    vpminub ymm16, ymm17, ymm16
    vptestnmb k0, ymm16, ymm16
    kortestd k0, k0
    jne .Lchr_loop_evex_8
    sub rdx, -128
    mov rsi, rdx
    cmp rdx, rcx
    jb .Lchr_loop_evex_4
.Lchr_loop_evex_5:
    xor eax, eax
    ret
.Lchr_loop_evex_6:
    kmovd eax, k0
    tzcnt eax, eax
    mov rsi, rdx
.Lchr_loop_evex_7:
    lea rdx, [rsi + rax]
    jmp .Lchr_loop_evex_0
.Lchr_loop_evex_8:
    vptestnmb k0, ymm21, ymm21
    kmovd eax, k0
    test eax, eax
    je .Lchr_loop_evex_9
    tzcnt eax, eax
    jmp .Lchr_loop_evex_7
.Lchr_loop_evex_9:
    vptestnmb k0, ymm20, ymm20
    kmovd eax, k0
    test eax, eax
    je .Lchr_loop_evex_10
    tzcnt eax, eax
    add rax, 32
    jmp .Lchr_loop_evex_7
.Lchr_loop_evex_10:
    vptestnmb k0, ymm19, ymm19
    kmovd eax, k0
    test eax, eax
    je .Lchr_loop_evex_11
    tzcnt eax, eax
    add rax, 64
    jmp .Lchr_loop_evex_7
.Lchr_loop_evex_11:
    vptestnmb k0, ymm18, ymm18
    kmovd eax, k0
    tzcnt eax, eax
    add rax, 96
    jmp .Lchr_loop_evex_7
.size chr_loop_evex, . - chr_loop_evex

.subsection 145
.balign 64, 0xcc
.type chr_loop_evex512, @function
chr_loop_evex512:
    mov rax, 0x7fffffffffffffff
    cmp rdx, rax
    cmovb rax, rdx
    vpbroadcastb zmm22, esi
    lea rcx, [rdi + rax]
    lea rdx, [rdi + 32]
    test dl, 255
    je .Lchr_loop_evex512_3
    add rdi, 32
    mov rsi, rdi
    and rsi, -16
    and rdi, -64
    vpcmpeqb k0, zmm22, zmmword ptr [rdi]
    kmovq rdx, k0
    sub rsi, rdi
    mov rax, -1
    shlx rax, rax, rsi
    and rdx, rax
    je .Lchr_loop_evex512_1
    tzcnt rax, rdx
    lea rdx, [rdi + rax]
.Lchr_loop_evex512_0:
    xor eax, eax
    cmp rdx, rcx
    cmovb rax, rdx
    ret
.Lchr_loop_evex512_1:
    lea rdx, [rdi + 64]
.Lchr_loop_evex512_2:
    test edx, 255
    je .Lchr_loop_evex512_3
    cmp rdx, rcx
    jae .Lchr_loop_evex512_3
    vpcmpeqb k0, zmm22, zmmword ptr [rdx]
    kortestq k0, k0
    jne .Lchr_loop_evex512_6
    add rdx, 64
    jmp .Lchr_loop_evex512_2
.Lchr_loop_evex512_3:
    mov rsi, rdx
    cmp rdx, rcx
    jae .Lchr_loop_evex512_5
    .balign 16
.Lchr_loop_evex512_4:
    vpxord zmm21, zmm22, zmmword ptr [rdx]
    vpxord zmm20, zmm22, zmmword ptr [rdx + 64]
    vpxord zmm19, zmm22, zmmword ptr [rdx + 128]
    vpxord zmm18, zmm22, zmmword ptr [rdx + 192]
    vpminub zmm17, zmm21, zmm20
    vpminub zmm16, zmm19, zmm18
    vpminub zmm16, zmm17, zmm16
    vptestnmb k0, zmm16, zmm16
    kortestq k0, k0
    jne .Lchr_loop_evex512_8
    add rdx, 256
    mov rsi, rdx
    cmp rdx, rcx
    jb .Lchr_loop_evex512_4
.Lchr_loop_evex512_5:
    xor eax, eax
    ret
.Lchr_loop_evex512_6:
    kmovq rax, k0
    tzcnt rax, rax
    mov rsi, rdx
.Lchr_loop_evex512_7:
    lea rdx, [rsi + rax]
    jmp .Lchr_loop_evex512_0
.Lchr_loop_evex512_8:
    vptestnmb k0, zmm21, zmm21
    kmovq rax, k0
    test rax, rax
    je .Lchr_loop_evex512_9
    tzcnt rax, rax
    jmp .Lchr_loop_evex512_7
.Lchr_loop_evex512_9:
    vptestnmb k0, zmm20, zmm20
    kmovq rax, k0
    test rax, rax
    je .Lchr_loop_evex512_10
    tzcnt rax, rax
    add rax, 64
    jmp .Lchr_loop_evex512_7
.Lchr_loop_evex512_10:
    vptestnmb k0, zmm19, zmm19
    kmovq rax, k0
    test rax, rax
    je .Lchr_loop_evex512_11
    tzcnt rax, rax
    sub rax, -128
    jmp .Lchr_loop_evex512_7
.Lchr_loop_evex512_11:
    vptestnmb k0, zmm18, zmm18
    kmovq rax, k0
    tzcnt rax, rax
    add rax, 192
    jmp .Lchr_loop_evex512_7
.size chr_loop_evex512, . - chr_loop_evex512

.subsection 161
.balign 64, 0xcc
.type jcc.chr_loop_evex, @function
jcc.chr_loop_evex:
    mov rax, 0x7fffffffffffffff
    cmp rdx, rax
    cmovb rax, rdx
    vpbroadcastb ymm22, esi
    lea rcx, [rdi + rax]
    add rdi, 32
    mov rsi, rdi
    and rsi, -16
    and rdi, -32
    vpcmpeqb k0, ymm22, ymmword ptr [rdi]
    kmovd edx, k0
    sub rsi, rdi
    mov eax, 0xffffffff
    shlx eax, eax, esi
    and edx, eax
    je .Ljcc.chr_loop_evex_1
    tzcnt eax, edx
    lea rdx, [rdi + rax]
.Ljcc.chr_loop_evex_0:
    xor eax, eax
    cmp rdx, rcx
    cmovb rax, rdx
    ret
.Ljcc.chr_loop_evex_1:
    lea rdx, [rdi + 32]
    .balign 32
.Ljcc.chr_loop_evex_2:
    test edx, 127
    je .Ljcc.chr_loop_evex_3
    cmp rdx, rcx
    jae .Ljcc.chr_loop_evex_3
    vpcmpeqb k0, ymm22, ymmword ptr [rdx]
    kortestd k0, k0
    jne .Ljcc.chr_loop_evex_6
    add rdx, 32
    .balign 32
    jmp .Ljcc.chr_loop_evex_2
.Ljcc.chr_loop_evex_3:
    mov rsi, rdx
    cmp rdx, rcx
    jae .Ljcc.chr_loop_evex_5
    .balign 16
.Ljcc.chr_loop_evex_4:
    vpxord ymm21, ymm22, ymmword ptr [rdx]
    vpxord ymm20, ymm22, ymmword ptr [rdx + 32]
    vpxord ymm19, ymm22, ymmword ptr [rdx + 64]
    vpxord ymm18, ymm22, ymmword ptr [rdx + 96]
    vpminub ymm17, ymm21, ymm20
    vpminub ymm16, ymm19, ymm18
    vpminub ymm16, ymm17, ymm16
    vptestnmb k0, ymm16, ymm16
    kortestd k0, k0
    jne .Ljcc.chr_loop_evex_8
    sub rdx, -128
    mov rsi, rdx
    cmp rdx, rcx
    jb .Ljcc.chr_loop_evex_4
.Ljcc.chr_loop_evex_5:
    xor eax, eax
    ret
.Ljcc.chr_loop_evex_6:
    kmovd eax, k0
    tzcnt eax, eax
    mov rsi, rdx
.Ljcc.chr_loop_evex_7:
    lea rdx, [rsi + rax]
    jmp .Ljcc.chr_loop_evex_0
.Ljcc.chr_loop_evex_8:
    vptestnmb k0, ymm21, ymm21
    kmovd eax, k0
    test eax, eax
    je .Ljcc.chr_loop_evex_9
    tzcnt eax, eax
    .balign 32
    jmp .Ljcc.chr_loop_evex_7
.Ljcc.chr_loop_evex_9:
    vptestnmb k0, ymm20, ymm20
    kmovd eax, k0
    test eax, eax
    je .Ljcc.chr_loop_evex_10
    tzcnt eax, eax
    add rax, 32
    jmp .Ljcc.chr_loop_evex_7
.Ljcc.chr_loop_evex_10:
    vptestnmb k0, ymm19, ymm19
    kmovd eax, k0
    test eax, eax
    je .Ljcc.chr_loop_evex_11
    tzcnt eax, eax
    add rax, 64
    jmp .Ljcc.chr_loop_evex_7
.Ljcc.chr_loop_evex_11:
    vptestnmb k0, ymm18, ymm18
    kmovd eax, k0
    tzcnt eax, eax
    add rax, 96
    jmp .Ljcc.chr_loop_evex_7
.size jcc.chr_loop_evex, . - jcc.chr_loop_evex

.subsection 162
.balign 64, 0xcc
.type jcc.chr_loop_evex512, @function
jcc.chr_loop_evex512:
    mov rax, 0x7fffffffffffffff
    cmp rdx, rax
    cmovb rax, rdx
    vpbroadcastb zmm22, esi
    lea rcx, [rdi + rax]
    add rdi, 32
    mov rsi, rdi
    and rsi, -16
    and rdi, -64
    vpcmpeqb k0, zmm22, zmmword ptr [rdi]
    kmovq rdx, k0
    sub rsi, rdi
    mov rax, -1
    shlx rax, rax, rsi
    and rdx, rax
    je .Ljcc.chr_loop_evex512_1
    tzcnt rax, rdx
    lea rdx, [rdi + rax]
.Ljcc.chr_loop_evex512_0:
    xor eax, eax
    cmp rdx, rcx
    cmovb rax, rdx
    ret
.Ljcc.chr_loop_evex512_1:
    lea rdx, [rdi + 64]
.Ljcc.chr_loop_evex512_2:
    test edx, 255
    je .Ljcc.chr_loop_evex512_3
    cmp rdx, rcx
    jae .Ljcc.chr_loop_evex512_3
    vpcmpeqb k0, zmm22, zmmword ptr [rdx]
    kortestq k0, k0
    jne .Ljcc.chr_loop_evex512_6
    add rdx, 64
    .balign 32
    jmp .Ljcc.chr_loop_evex512_2
.Ljcc.chr_loop_evex512_3:
    mov rsi, rdx
    cmp rdx, rcx
    jae .Ljcc.chr_loop_evex512_5
    .balign 16
.Ljcc.chr_loop_evex512_4:
    vpxord zmm21, zmm22, zmmword ptr [rdx]
    vpxord zmm20, zmm22, zmmword ptr [rdx + 64]
    vpxord zmm19, zmm22, zmmword ptr [rdx + 128]
    vpxord zmm18, zmm22, zmmword ptr [rdx + 192]
    vpminub zmm17, zmm21, zmm20
    vpminub zmm16, zmm19, zmm18
    vpminub zmm16, zmm17, zmm16
    vptestnmb k0, zmm16, zmm16
    kortestq k0, k0
    jne .Ljcc.chr_loop_evex512_8
    add rdx, 256
    mov rsi, rdx
    cmp rdx, rcx
    jb .Ljcc.chr_loop_evex512_4
.Ljcc.chr_loop_evex512_5:
    xor eax, eax
    ret
.Ljcc.chr_loop_evex512_6:
    kmovq rax, k0
    tzcnt rax, rax
    mov rsi, rdx
.Ljcc.chr_loop_evex512_7:
    lea rdx, [rsi + rax]
    jmp .Ljcc.chr_loop_evex512_0
.Ljcc.chr_loop_evex512_8:
    vptestnmb k0, zmm21, zmm21
    kmovq rax, k0
    .balign 32
    test rax, rax
    je .Ljcc.chr_loop_evex512_9
    tzcnt rax, rax
    jmp .Ljcc.chr_loop_evex512_7
.Ljcc.chr_loop_evex512_9:
    vptestnmb k0, zmm20, zmm20
    kmovq rax, k0
    test rax, rax
    je .Ljcc.chr_loop_evex512_10
    tzcnt rax, rax
    add rax, 64
    jmp .Ljcc.chr_loop_evex512_7
.Ljcc.chr_loop_evex512_10:
    vptestnmb k0, zmm19, zmm19
    kmovq rax, k0
    test rax, rax
    je .Ljcc.chr_loop_evex512_11
    tzcnt rax, rax
    sub rax, -128
    jmp .Ljcc.chr_loop_evex512_7
.Ljcc.chr_loop_evex512_11:
    vptestnmb k0, zmm18, zmm18
    kmovq rax, k0
    tzcnt rax, rax
    add rax, 192
    jmp .Ljcc.chr_loop_evex512_7
.size jcc.chr_loop_evex512, . - jcc.chr_loop_evex512
