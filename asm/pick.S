.set STR_SSE42, 1
.set STR_AVX2, 2
.set STR_AVX512, 4
.set STR_ZMM, 8
.set STR_ERMS, 16
.set STR_AMD, 32
.set STR_JCC, 64
.set STR_FSRM, 128
.set STR_FSRS, 256
.set STR_FZRM, 512
.set STR_L3_INCL, 1024
.set STR_FAST_REP, 2048

/* Local to the picker. The AMD machines in the fleet have the same ISA
   flags as the 9800X3D, but a smaller L3 share relative to L2. */
.set LARGE_L3_SHARE, 1 << 31

/* Match the N150's exact flags and rounded cache ratios. AVX2 and
   FSRM alone would also match CPUs with wider vectors or a larger LLC. */
.set N150_PROFILE, 1 << 30

.set F_NONE, -1
.set F_L1, 4
.set F_L2, 8
.set F_L3, 12
.set F_L3_SHARE, 16

.macro RULE flags, f1, d1, f2, d2, kernels
    .long \flags
    .byte \f1, \d1, \f2, \d2
    .quad \kernels
.endm

/* Twice the kernel row, indexed by SSE42, AVX2, AVX512 and ZMM.
   ZMM only selects the wide row in conjunction with AVX512.
   The low bit of the final index selects the JCC alternative. */
.pushsection .rodata
.balign 16
.Lkernel_index:
    .byte 8, 6, 4, 4, 2, 2, 2, 2
    .byte 8, 6, 4, 4, 0, 0, 0, 0
.popsection

.subsection 211
.balign 64, 0xcc
.type pick_prepare, @function
pick_prepare:
    mov r9d, dword ptr [rdi]
    mov eax, r9d
    and eax, 15
    lea rcx, [rip + .Lkernel_index]
    movzx r10d, byte ptr [rcx + rax]
    bt r9d, 6
    adc r10d, 0
    mov eax, dword ptr [rdi + F_L2]
    mov ecx, dword ptr [rdi + F_L3_SHARE]
    sub ecx, eax
    cmp ecx, 3
    jl .Lpick_small
    or r9d, LARGE_L3_SHARE
.Lpick_done:
    /* A rule is eligible if none of its required flags are missing. */
    not r9d
    ret
.Lpick_small:
    test ecx, ecx
    jne .Lpick_done
    cmp r9d, STR_SSE42|STR_AVX2|STR_ERMS|STR_FSRM
    jne .Lpick_done
    add eax, 2
    cmp dword ptr [rdi + F_L3], eax
    jne .Lpick_done
    or r9d, N150_PROFILE
    jmp .Lpick_done
.size pick_prepare, . - pick_prepare

/* R9D holds missing flags and R10D the kernel index for all families.
   Matching rules stay eligible as the class increases. Earlier rules
   with the right flags can only take priority once a failed lower bound
   is reached. Return the earliest such class in EDX, or 64 at the end. */
.balign 16
.type pick_walk, @function
pick_walk:
    mov edx, 64
.Lpick_rule:
    test dword ptr [r11], r9d
    jne .Lpick_next
    movsx ecx, byte ptr [r11 + 4]
    movsx eax, byte ptr [r11 + 5]
    test ecx, ecx
    js 1f
    add eax, dword ptr [rdi + rcx]
1:
    cmp esi, eax
    jl .Lpick_later
    movsx ecx, byte ptr [r11 + 6]
    movsx eax, byte ptr [r11 + 7]
    test ecx, ecx
    js 2f
    add eax, dword ptr [rdi + rcx]
2:
    cmp esi, eax
    jl .Lpick_later
    mov rax, qword ptr [r11 + 8]
    mov rax, qword ptr [rax + r10*8]
    ret
.Lpick_later:
    cmp eax, edx
    cmovl edx, eax
.Lpick_next:
    add r11, 16
    jmp .Lpick_rule
.size pick_walk, . - pick_walk

/* Standalone pickers take the same facts and class as the C model. */
.irp fam, copy_no, copy_of, copy_ob, fill, chr
.type pick_\fam, @function
pick_\fam:
    call pick_prepare
    lea r11, [rip + pick_rules_\fam]
    jmp pick_walk
.size pick_\fam, . - pick_\fam
.endr

#include "pick_rules.S"
