.subsection 234

.macro move_nt isa, width, vec, load, stream
.balign 32, 0xcc
.type copy_of_nt_\isa, @function
copy_of_nt_\isa:
    mov rax, rsi
    sub rax, rdi
    cmp rax, 256
    jb copy_of_loop_\isa
    jmp copy_no_nt_\isa
.size copy_of_nt_\isa, . - copy_of_nt_\isa

.balign 32, 0xcc
.type copy_ob_nt_\isa, @function
copy_ob_nt_\isa:
    mov rax, rdi
    sub rax, rsi
    cmp rax, 256
    jb copy_ob_loop_\isa

    lea rcx, [rdi + rdx - 1]
    and rcx, -64
    mov r8, rcx
    sub r8, rax
    lea r9, [rdi + 4 * \width]
    .irp i, 4, 5, 6, 7
        \load \vec\i, [rsi + (\i - 4) * \width]
    .endr
    .irp i, 8, 9, 10, 11
        .if (\i - 8) * \width < 64
            \load \vec\i, [rsi + rdx - 64 + (\i - 8) * \width]
        .endif
    .endr

    .balign 32
.Lback_nt_\isa:
    .irp i, 0, 1, 2, 3
        \load \vec\i, [r8 - (\i + 1) * \width]
    .endr
    .irp i, 0, 1, 2, 3
        \stream [rcx - (\i + 1) * \width], \vec\i
    .endr
    sub r8, 4 * \width
    sub rcx, 4 * \width
    cmp rcx, r9
    ja .Lback_nt_\isa
    sfence

    .irp i, 8, 9, 10, 11
        .if (\i - 8) * \width < 64
            \load [rdi + rdx - 64 + (\i - 8) * \width], \vec\i
        .endif
    .endr
    .irp i, 7, 6, 5, 4
        \load [rdi + (\i - 4) * \width], \vec\i
    .endr
    mov rax, rdi
    .if \width > 16
        vzeroupper
    .endif
    ret
.size copy_ob_nt_\isa, . - copy_ob_nt_\isa

.ifnc \isa,sse2
    .set jcc.copy_of_nt_\isa, copy_of_nt_\isa
    .set jcc.copy_ob_nt_\isa, copy_ob_nt_\isa
.endif
.endm

move_nt sse2, 16, xmm, movdqu, movntdq
move_nt avx2, 32, ymm, vmovdqu, vmovntdq
move_nt evex, 32, ymm, vmovdqu64, vmovntdq
move_nt evex512, 64, zmm, vmovdqu64, vmovntdq
