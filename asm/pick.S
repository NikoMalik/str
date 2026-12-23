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

/* Local to pick_walk. The AMD machines in the fleet have the same ISA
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

.subsection 211
.balign 64, 0xcc
.type pick_walk, @function
pick_walk:
    mov r8d, dword ptr [rdi]
    mov eax, dword ptr [rdi + F_L2]
    cmp r8d, STR_SSE42|STR_AVX2|STR_ERMS|STR_FSRM
    jne .Lpick_large_l3
    cmp dword ptr [rdi + F_L3_SHARE], eax
    jne .Lpick_large_l3
    add eax, 2
    cmp dword ptr [rdi + F_L3], eax
    jne .Lpick_try
    or r8d, N150_PROFILE
    jmp .Lpick_try
.Lpick_large_l3:
    add eax, 3
    cmp dword ptr [rdi + F_L3_SHARE], eax
    jb .Lpick_try
    or r8d, LARGE_L3_SHARE
    jmp .Lpick_try
.Lpick_next:
    add rdx, 16
.Lpick_try:
    mov eax, r8d
    and eax, dword ptr [rdx]
    cmp eax, dword ptr [rdx]
    jne .Lpick_next
    movsx ecx, byte ptr [rdx + 4]
    movsx eax, byte ptr [rdx + 5]
    test ecx, ecx
    js 1f
    add eax, dword ptr [rdi + rcx]
1:
    cmp esi, eax
    jl .Lpick_next
    movsx ecx, byte ptr [rdx + 6]
    movsx eax, byte ptr [rdx + 7]
    test ecx, ecx
    js 2f
    add eax, dword ptr [rdi + rcx]
2:
    cmp esi, eax
    jl .Lpick_next
    mov rdx, qword ptr [rdx + 8]
    mov eax, 4
    mov ecx, 3
    test r8d, STR_SSE42
    cmovnz eax, ecx
    mov ecx, 2
    test r8d, STR_AVX2
    cmovnz eax, ecx
    test r8d, STR_AVX512
    jz 3f
    mov eax, 1
    test r8d, STR_ZMM
    jz 3f
    xor eax, eax
3:
    shr r8d, 6
    and r8d, 1
    lea eax, [r8 + rax*2]
    mov rax, qword ptr [rdx + rax*8]
    pop r8
    pop rdx
    ret
.size pick_walk, . - pick_walk

.irp fam, copy_no, copy_of, copy_ob, fill, chr
.type pick_\fam, @function
pick_\fam:
    push rdx
    push r8
    lea rdx, [rip + pick_rules_\fam]
    jmp pick_walk
.size pick_\fam, . - pick_\fam
.endr

#include "pick_rules.S"
