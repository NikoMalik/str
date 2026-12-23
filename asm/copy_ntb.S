.subsection 235

.macro copy_ntb_line src, dst, width, load, store, v0, v1, v2, v3
    \load \v0, [\src]
    .if \width <= 32
        \load \v1, [\src + \width]
    .endif
    .if \width == 16
        \load \v2, [\src + 32]
        \load \v3, [\src + 48]
    .endif
    \store [\dst], \v0
    .if \width <= 32
        \store [\dst + \width], \v1
    .endif
    .if \width == 16
        \store [\dst + 32], \v2
        \store [\dst + 48], \v3
    .endif
.endm

.macro copy_ntb isa, width, load, stream, regs:vararg
.balign 32, 0xcc
.type copy_no_ntb_\isa, @function
copy_no_ntb_\isa:
    lea r9, [rdi + 64]
    and r9, -64
    lea r8, [rdi + rdx - 65]
    and r8, -64
    mov rcx, rsi
    sub rcx, rdi
    lea rax, [r8 + rcx]
    add rcx, r9
    copy_ntb_line rsi, rdi, \width, \load, \load, \regs

    .balign 16
.Lntb_loop_\isa:
    copy_ntb_line rcx, r9, \width, \load, \stream, \regs
    copy_ntb_line rax, r8, \width, \load, \stream, \regs
    add rcx, 64
    sub rax, 64
    add r9, 64
    sub r8, 64
    cmp r9, r8
    jb .Lntb_loop_\isa
    jne .Lntb_tail_\isa
    copy_ntb_line rcx, r9, \width, \load, \stream, \regs
.Lntb_tail_\isa:
    sfence
    copy_ntb_line "rsi + rdx - 64", "rdi + rdx - 64", \width, \load, \load, \regs
    mov rax, rdi
    .ifc \isa,avx2
        vzeroupper
    .endif
    ret
.size copy_no_ntb_\isa, . - copy_no_ntb_\isa
.ifnc \isa,sse2
    .set jcc.copy_no_ntb_\isa, copy_no_ntb_\isa
.endif
.endm

copy_ntb sse2, 16, movdqu, movntdq, xmm3, xmm2, xmm1, xmm0
copy_ntb avx2, 32, vmovdqu, vmovntdq, ymm1, ymm0
copy_ntb evex, 32, vmovdqu64, vmovntdq, ymm17, ymm16
copy_ntb evex512, 64, vmovdqu64, vmovntdq, zmm16
