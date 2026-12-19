.subsection 207
.balign 64, 0xcc
.space 32, 0xcc
.type read_caches, @function
read_caches:
    push rbx
    push rbp
    xor r8d, r8d
    .balign 16
.Lread_caches_0:
    mov eax, esi
    mov ecx, r8d
    cpuid
    mov ebp, eax
    and ebp, 31
    je .Lread_caches_3
    mov r11d, eax
    shr r11d, 5
    and r11d, 7
    mov r9d, ebx
    and r9d, 4095
    lea r10d, [r9 + 1]
    mov r9d, ebx
    shr r9d, 12
    and r9d, 1023
    inc r9d
    shr ebx, 22
    inc ebx
    inc rcx
    imul r10, r9
    imul r10, rbx
    imul r10, rcx
    shr r10, 10
    cmp r11d, 1
    je .Lread_caches_4
.Lread_caches_1:
    cmp r11d, 2
    jne .Lread_caches_6
    mov dword ptr [rdi + 60], r10d
    test edx, 2
    je .Lread_caches_2
    or dword ptr [rdi + 72], 1
    .balign 32
.Lread_caches_2:
    inc r8d
    cmp r8d, 16
    jb .Lread_caches_0
.Lread_caches_3:
    pop rbp
    pop rbx
    ret
.Lread_caches_4:
    cmp ebp, 1
    jne .Lread_caches_7
.Lread_caches_5:
    mov dword ptr [rdi + 56], r10d
    jmp .Lread_caches_2
.Lread_caches_6:
    cmp r11d, 3
    jne .Lread_caches_2
    shr eax, 14
    and eax, 4095
    inc eax
    mov dword ptr [rdi + 64], r10d
    mov dword ptr [rdi + 68], eax
    test edx, 2
    je .Lread_caches_2
    or dword ptr [rdi + 72], 2
    jmp .Lread_caches_2
.Lread_caches_7:
    cmp ebp, 3
    jne .Lread_caches_1
    jmp .Lread_caches_5
.size read_caches, . - read_caches

.subsection 208
.balign 64, 0xcc
.space 32, 0xcc
.globl str_dispatch
.type str_dispatch, @function
str_dispatch:
.Llocal_str_dispatch:
    push rbx
    push rbp
    push r12
    push r13
    sub rsp, 96
    xor eax, eax
    xor ecx, ecx
    cpuid
    mov dword ptr [rsp], eax
    mov dword ptr [rsp + 4], ebx
    mov dword ptr [rsp + 8], edx
    mov dword ptr [rsp + 12], ecx
    mov eax, 1
    xor ecx, ecx
    cpuid
    mov dword ptr [rsp + 16], eax
    mov dword ptr [rsp + 20], ecx
    mov dword ptr [rsp + 24], 0
    mov dword ptr [rsp + 28], 0
    mov dword ptr [rsp + 32], 0
    mov dword ptr [rsp + 36], 0
    cmp dword ptr [rsp], 7
    jb .Lstr_dispatch_0
    mov eax, 7
    xor ecx, ecx
    cpuid
    mov dword ptr [rsp + 24], ebx
    mov dword ptr [rsp + 28], ecx
    mov dword ptr [rsp + 32], edx
    test eax, eax
    je .Lstr_dispatch_0
    mov eax, 7
    mov ecx, 1
    cpuid
    mov dword ptr [rsp + 36], eax
.Lstr_dispatch_0:
    mov eax, 0x80000001
    xor ecx, ecx
    cpuid
    mov dword ptr [rsp + 40], ecx
    mov dword ptr [rsp + 44], 0
    mov dword ptr [rsp + 48], 0
    mov dword ptr [rsp + 56], 0
    mov dword ptr [rsp + 60], 0
    mov dword ptr [rsp + 64], 0
    mov dword ptr [rsp + 68], 0
    mov dword ptr [rsp + 72], 0
    mov eax, 0x80000000
    xor ecx, ecx
    cpuid
    mov r13d, eax
    cmp r13d, 0x80000021
    jb .Lstr_dispatch_1
    mov eax, 0x80000021
    xor ecx, ecx
    cpuid
    mov dword ptr [rsp + 44], eax
.Lstr_dispatch_1:
    mov eax, 0x80000002
    xor ecx, ecx
    cpuid
    xor r10d, r10d
    cmp r13d, 0x80000004
    setae r10b
    xor r9d, r9d
    cmp eax, 0x74726956
    sete r9b
    and r10d, r9d
    xor r8d, r8d
    cmp ebx, 0x416c6175
    sete r8b
    and r10d, r8d
    xor edi, edi
    cmp ecx, 0x656c7070
    sete dil
    and r10d, edi
    mov dword ptr [rsp + 52], r10d
    mov eax, 0x8000000
    and eax, dword ptr [rsp + 20]
    je .Lstr_dispatch_2
    xor ecx, ecx
    xgetbv
    mov dword ptr [rsp + 48], eax
.Lstr_dispatch_2:
    cmp dword ptr [rsp + 4], 0x68747541
    jne .Lstr_dispatch_29
    cmp dword ptr [rsp + 8], 0x69746e65
    jne .Lstr_dispatch_30
    xor esi, esi
    cmp dword ptr [rsp + 12], 0x444d4163
    sete sil
.Lstr_dispatch_3:
    test esi, esi
    je .Lstr_dispatch_31
    cmp r13d, 0x8000001d
    jb .Lstr_dispatch_31
    mov eax, 0x400000
    and eax, dword ptr [rsp + 40]
    je .Lstr_dispatch_31
    lea rdi, [rsp]
    mov esi, 0x8000001d
    call read_caches
.Lstr_dispatch_4:
    cmp dword ptr [rsp + 56], 0
    jne .Lstr_dispatch_5
    cmp r13d, 0x80000005
    jb .Lstr_dispatch_5
    mov eax, 0x80000005
    xor ecx, ecx
    cpuid
    shr ecx, 24
    mov dword ptr [rsp + 56], ecx
.Lstr_dispatch_5:
    cmp dword ptr [rsp + 60], 0
    jne .Lstr_dispatch_32
.Lstr_dispatch_6:
    cmp r13d, 0x80000006
    jb .Lstr_dispatch_8
    mov eax, 0x80000006
    xor ecx, ecx
    cpuid
    cmp dword ptr [rsp + 60], 0
    jne .Lstr_dispatch_7
    shr ecx, 16
    mov dword ptr [rsp + 60], ecx
.Lstr_dispatch_7:
    cmp dword ptr [rsp + 64], 0
    jne .Lstr_dispatch_8
    mov eax, edx
    shr eax, 18
    shl eax, 9
    mov dword ptr [rsp + 64], eax
.Lstr_dispatch_8:
    cmp dword ptr [rsp + 4], 0x68747541
    jne .Lstr_dispatch_33
    cmp dword ptr [rsp + 8], 0x69746e65
    jne .Lstr_dispatch_34
    xor r12d, r12d
    cmp dword ptr [rsp + 12], 0x444d4163
    sete r12b
.Lstr_dispatch_9:
    xor eax, eax
    mov ecx, 32
    test r12d, r12d
    cmovne eax, ecx
    cmp dword ptr [rsp], 7
    jae .Lstr_dispatch_35
.Lstr_dispatch_10:
    mov ecx, eax
    and ecx, 0xfffffff0
    cmp dword ptr [rsp + 52], 0
    cmovne eax, ecx
    mov dword ptr [rsp + 76], eax
    mov ecx, dword ptr [rsp + 56]
    mov eax, 15
    test ecx, ecx
    je .Lstr_dispatch_11
    shl rcx, 10
    mov rax, rcx
    shr rax, 1
    lea rax, [rcx + rax]
    bsr rcx, rax
    xor ecx, 63
    mov eax, 63
    sub eax, ecx
.Lstr_dispatch_11:
    mov dword ptr [rsp + 80], eax
    mov ecx, dword ptr [rsp + 60]
    mov eax, 18
    test ecx, ecx
    je .Lstr_dispatch_12
    shl rcx, 10
    mov rax, rcx
    shr rax, 1
    lea rax, [rcx + rax]
    bsr rcx, rax
    xor ecx, 63
    mov eax, 63
    sub eax, ecx
.Lstr_dispatch_12:
    mov dword ptr [rsp + 84], eax
    mov ecx, dword ptr [rsp + 64]
    mov eax, 24
    test ecx, ecx
    je .Lstr_dispatch_13
    shl rcx, 10
    mov rax, rcx
    shr rax, 1
    lea rax, [rcx + rax]
    bsr rcx, rax
    xor ecx, 63
    mov eax, 63
    sub eax, ecx
.Lstr_dispatch_13:
    mov dword ptr [rsp + 88], eax
    mov eax, dword ptr [rsp + 64]
    test eax, eax
    je .Lstr_dispatch_14
    cmp dword ptr [rsp + 20], 0x80000000
    jb .Lstr_dispatch_38
    mov ecx, eax
    shr ecx, 3
    cmp eax, 0x2000
    cmovae eax, ecx
.Lstr_dispatch_14:
    mov ecx, dword ptr [rsp + 60]
    cmp eax, ecx
    cmova ecx, eax
    mov eax, 20
    test ecx, ecx
    je .Lstr_dispatch_15
    shl rcx, 10
    mov rax, rcx
    shr rax, 1
    lea rax, [rcx + rax]
    bsr rcx, rax
    xor ecx, 63
    mov eax, 63
    sub eax, ecx
.Lstr_dispatch_15:
    mov dword ptr [rsp + 92], eax
#ifdef STR_BENCH
    mov rsi, rsp
    lea rdi, [rip + bench_host]
    mov ecx, 12
    rep movsq
#endif
    mov ecx, dword ptr [rsp + 76]
    test ecx, 4
    je .Lstr_dispatch_39
    mov eax, 6
    test ecx, 8
    je .Lstr_dispatch_40
.Lstr_dispatch_16:
    imul r10, rax, 200
    lea r11, [rip + .Lmempcpy_entries]
    mov r11, qword ptr [r11 + rax*8]
    mov qword ptr [rip + .Lslot_mempcpy], r11
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax]
    mov qword ptr [rip + chosen_cfg], rax
    lea rax, [rip + str_bundles]
    mov eax, dword ptr [r10 + rax + 8]
    mov dword ptr [rip + chosen_cfg + 8], eax
    lea rax, [rip + chosen_cfg]
    lea r9, [rax + 16]
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 16]
    mov qword ptr [r9], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 24]
    mov qword ptr [rip + chosen_cfg + 24], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 32]
    mov qword ptr [rip + chosen_cfg + 32], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 40]
    mov qword ptr [rip + chosen_cfg + 40], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 48]
    mov qword ptr [rip + chosen_cfg + 48], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 56]
    mov qword ptr [rip + chosen_cfg + 56], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 64]
    mov qword ptr [rip + chosen_cfg + 64], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 72]
    mov qword ptr [rip + chosen_cfg + 72], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 80]
    mov qword ptr [rip + chosen_cfg + 80], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 88]
    mov qword ptr [rip + chosen_cfg + 88], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 96]
    mov qword ptr [rip + chosen_cfg + 96], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 104]
    mov qword ptr [rip + chosen_cfg + 104], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 112]
    mov qword ptr [rip + chosen_cfg + 112], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 120]
    mov qword ptr [rip + chosen_cfg + 120], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 128]
    mov qword ptr [rip + chosen_cfg + 128], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 136]
    mov qword ptr [rip + chosen_cfg + 136], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 144]
    mov qword ptr [rip + chosen_cfg + 144], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 152]
    mov qword ptr [rip + chosen_cfg + 152], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 160]
    mov qword ptr [rip + chosen_cfg + 160], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 168]
    mov qword ptr [rip + chosen_cfg + 168], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 176]
    mov qword ptr [rip + chosen_cfg + 416], rax
    lea rdi, [rsp + 76]
    mov esi, 9
    call pick_copy_no
    mov r8, rax
    mov qword ptr [rip + chosen_cfg + 176], r8
    mov qword ptr [rip + chosen_cfg + 184], r8
    mov qword ptr [rip + chosen_cfg + 192], r8
    mov qword ptr [rip + chosen_cfg + 320], -1
    mov qword ptr [rip + chosen_cfg + 328], -1
    xor edx, edx
    mov esi, 10
    .balign 16
.Lstr_dispatch_17:
    lea rdi, [rsp + 76]
    call pick_copy_no
    cmp rax, r8
    je .Lstr_dispatch_19
    cmp edx, 2
    jae .Lstr_dispatch_19
    mov ecx, esi
    mov edi, 1
    shl rdi, cl
    lea rcx, [rip + chosen_cfg]
    mov qword ptr [rcx + rdx*8 + 320], rdi
    inc edx
    mov ecx, edx
    cmp edx, 3
    jae .Lstr_dispatch_41
    .balign 16
.Lstr_dispatch_18:
    lea rdi, [rip + chosen_cfg]
    mov qword ptr [rdi + rcx*8 + 176], rax
    inc ecx
    mov r8, rax
    cmp ecx, 3
    jb .Lstr_dispatch_18
    .balign 16
.Lstr_dispatch_19:
    inc esi
    cmp esi, 64
    jb .Lstr_dispatch_17
    lea rdi, [rsp + 76]
    mov esi, 9
    call pick_copy_of
    mov r8, rax
    mov qword ptr [rip + chosen_cfg + 200], r8
    mov qword ptr [rip + chosen_cfg + 208], r8
    mov qword ptr [rip + chosen_cfg + 216], r8
    mov qword ptr [rip + chosen_cfg + 336], -1
    mov qword ptr [rip + chosen_cfg + 344], -1
    xor edx, edx
    mov esi, 10
    .balign 32
.Lstr_dispatch_20:
    lea rdi, [rsp + 76]
    call pick_copy_of
    cmp rax, r8
    je .Lstr_dispatch_22
    cmp edx, 2
    jae .Lstr_dispatch_22
    mov ecx, esi
    mov edi, 1
    shl rdi, cl
    lea rcx, [rip + chosen_cfg]
    mov qword ptr [rcx + rdx*8 + 336], rdi
    inc edx
    mov ecx, edx
    cmp edx, 3
    jae .Lstr_dispatch_42
    .balign 32
.Lstr_dispatch_21:
    lea rdi, [rip + chosen_cfg]
    mov qword ptr [rdi + rcx*8 + 200], rax
    inc ecx
    mov r8, rax
    cmp ecx, 3
    jb .Lstr_dispatch_21
    .balign 32
.Lstr_dispatch_22:
    inc esi
    cmp esi, 64
    jb .Lstr_dispatch_20
    lea rdi, [rsp + 76]
    mov esi, 9
    call pick_copy_ob
    mov qword ptr [rip + chosen_cfg + 224], rax
    mov qword ptr [rip + chosen_cfg + 232], rax
    mov qword ptr [rip + chosen_cfg + 240], rax
    mov qword ptr [rip + chosen_cfg + 352], -1
    mov qword ptr [rip + chosen_cfg + 360], -1
    mov esi, 9
    call pick_fill
    mov r8, rax
    mov qword ptr [rip + chosen_cfg + 248], r8
    mov qword ptr [rip + chosen_cfg + 256], r8
    mov qword ptr [rip + chosen_cfg + 264], r8
    mov qword ptr [rip + chosen_cfg + 368], -1
    mov qword ptr [rip + chosen_cfg + 376], -1
    xor edx, edx
    mov esi, 10
.Lstr_dispatch_23:
    lea rdi, [rsp + 76]
    call pick_fill
    cmp rax, r8
    je .Lstr_dispatch_25
    cmp edx, 2
    jae .Lstr_dispatch_25
    mov ecx, esi
    mov edi, 1
    shl rdi, cl
    lea rcx, [rip + chosen_cfg]
    mov qword ptr [rcx + rdx*8 + 368], rdi
    inc edx
    mov ecx, edx
    cmp edx, 3
    jae .Lstr_dispatch_43
    .balign 32
.Lstr_dispatch_24:
    lea rdi, [rip + chosen_cfg]
    mov qword ptr [rdi + rcx*8 + 248], rax
    inc ecx
    mov r8, rax
    cmp ecx, 3
    jb .Lstr_dispatch_24
    .balign 32
.Lstr_dispatch_25:
    inc esi
    cmp esi, 64
    jb .Lstr_dispatch_23
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 184]
    mov qword ptr [rip + chosen_cfg + 272], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 184]
    mov qword ptr [rip + chosen_cfg + 280], rax
    lea rax, [rip + str_bundles]
    mov rax, qword ptr [r10 + rax + 184]
    mov qword ptr [rip + chosen_cfg + 288], rax
    mov qword ptr [rip + chosen_cfg + 384], -1
    mov qword ptr [rip + chosen_cfg + 392], -1
    lea rdi, [rsp + 76]
    mov esi, 4
    call pick_chr
    mov r8, rax
    mov qword ptr [rip + chosen_cfg + 296], r8
    mov qword ptr [rip + chosen_cfg + 304], r8
    mov qword ptr [rip + chosen_cfg + 312], r8
    mov qword ptr [rip + chosen_cfg + 400], -1
    mov qword ptr [rip + chosen_cfg + 408], -1
    xor edx, edx
    mov esi, 5
    .balign 16
.Lstr_dispatch_26:
    lea rdi, [rsp + 76]
    call pick_chr
    cmp rax, r8
    je .Lstr_dispatch_28
    cmp edx, 2
    jae .Lstr_dispatch_28
    mov ecx, esi
    mov edi, 1
    shl rdi, cl
    lea rcx, [rip + chosen_cfg]
    mov qword ptr [rcx + rdx*8 + 400], rdi
    inc edx
    mov ecx, edx
    cmp edx, 3
    jae .Lstr_dispatch_44
    .balign 16
.Lstr_dispatch_27:
    lea rdi, [rip + chosen_cfg]
    mov qword ptr [rdi + rcx*8 + 296], rax
    inc ecx
    mov r8, rax
    cmp ecx, 3
    jb .Lstr_dispatch_27
    .balign 16
.Lstr_dispatch_28:
    inc esi
    cmp esi, 64
    jb .Lstr_dispatch_26
    lea rdi, [rip + .Lslot_memcpy]
    mov rsi, r9
    mov ecx, 51
    rep movsq
    mov qword ptr [rip + .Lslot_copy_of_cut_2], -1
    mov rax, qword ptr [rip + chosen_cfg + 344]
    cmp rax, -1
    je .Lstr_dispatch_of3_done
    tzcnt esi, eax
    inc esi
.Lstr_dispatch_of3:
    lea rdi, [rsp + 76]
    call pick_copy_of
    cmp rax, qword ptr [rip + chosen_cfg + 216]
    jne .Lstr_dispatch_of3_found
    inc esi
    cmp esi, 64
    jb .Lstr_dispatch_of3
    jmp .Lstr_dispatch_of3_done
.Lstr_dispatch_of3_found:
    mov qword ptr [rip + .Lslot_copy_of_3], rax
    mov ecx, esi
    mov eax, 1
    shl rax, cl
    mov qword ptr [rip + .Lslot_copy_of_cut_2], rax
.Lstr_dispatch_of3_done:
    mov dword ptr [rip + chosen_ready], 1
    add rsp, 96
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret
.Lstr_dispatch_29:
    xor esi, esi
    jmp .Lstr_dispatch_3
.Lstr_dispatch_30:
    xor esi, esi
    jmp .Lstr_dispatch_3
.Lstr_dispatch_31:
    cmp dword ptr [rsp], 4
    jb .Lstr_dispatch_4
    lea rdi, [rsp]
    mov esi, 4
    call read_caches
    jmp .Lstr_dispatch_4
.Lstr_dispatch_32:
    cmp dword ptr [rsp + 64], 0
    je .Lstr_dispatch_6
    jmp .Lstr_dispatch_8
.Lstr_dispatch_33:
    xor r12d, r12d
    jmp .Lstr_dispatch_9
.Lstr_dispatch_34:
    xor r12d, r12d
    jmp .Lstr_dispatch_9
.Lstr_dispatch_35:
    cmp dword ptr [rsp + 4], 0x756e6547
    jne .Lstr_dispatch_45
    cmp dword ptr [rsp + 8], 0x49656e69
    jne .Lstr_dispatch_46
    xor ebp, ebp
    cmp dword ptr [rsp + 12], 0x6c65746e
    sete bpl
.Lstr_dispatch_36:
    mov esi, dword ptr [rsp + 16]
    mov r9d, esi
    shr r9d, 8
    and r9d, 15
    mov ecx, esi
    shr ecx, 20
    and ecx, 255
    lea ecx, [r9 + rcx]
    cmp r9d, 15
    cmove r9d, ecx
    mov ecx, esi
    shr ecx, 4
    and ecx, 15
    shr esi, 12
    and esi, 240
    lea r8d, [rcx + rsi]
    mov edi, dword ptr [rsp + 20]
    mov esi, dword ptr [rsp + 24]
    mov ecx, dword ptr [rsp + 40]
    mov r10d, eax
    or r10d, 16
    test esi, 512
    cmovne eax, r10d
    mov r11d, 16
    and r11d, dword ptr [rsp + 32]
    mov r10d, eax
    or r10d, 128
    test r11d, r11d
    cmovne eax, r10d
    mov r11d, dword ptr [rsp + 36]
    mov r10d, eax
    or r10d, 256
    test r11d, 1024
    cmovne eax, r10d
    mov r10d, eax
    or r10d, 512
    test r11d, 4096
    cmovne eax, r10d
    mov r11d, 2
    and r11d, dword ptr [rsp + 72]
    mov r10d, eax
    or r10d, 1024
    test r11d, r11d
    cmovne eax, r10d
    test ebp, ebp
    setne bl
    je .Lstr_dispatch_37
    mov r11d, 0xfff0fff
    and r11d, dword ptr [rsp + 16]
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 4]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 8]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 12]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 16]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 20]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 24]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 28]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 32]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 36]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 40]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 44]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 48]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 52]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 56]
    cmove eax, r10d
    mov r10d, eax
    or r10d, 64
    cmp r11d, dword ptr [rip + jcc_erratum + 60]
    cmove eax, r10d
.Lstr_dispatch_37:
    mov r10d, edi
    not r10d
    test r10d, 0x980201
    jne .Lstr_dispatch_10
    test edi, 0x2000
    je .Lstr_dispatch_10
    test ecx, 1
    je .Lstr_dispatch_10
    mov r10d, eax
    or r10d, 1
    not edi
    test edi, 0x38401000
    jne .Lstr_dispatch_47
    mov edi, esi
    not edi
    test edi, 40
    jne .Lstr_dispatch_47
    test esi, 256
    je .Lstr_dispatch_48
    test ecx, 32
    je .Lstr_dispatch_48
    mov ecx, 6
    and ecx, dword ptr [rsp + 48]
    cmp ecx, 6
    je .Lstr_dispatch_49
    mov eax, r10d
    jmp .Lstr_dispatch_10
.Lstr_dispatch_38:
    cmp dword ptr [rsp + 68], 0
    je .Lstr_dispatch_14
    mov ecx, dword ptr [rsp + 68]
    xor edx, edx
    div ecx
    jmp .Lstr_dispatch_14
.Lstr_dispatch_39:
    mov eax, dword ptr [rsp + 76]
    test ecx, 2
    je .Lstr_dispatch_50
    mov edx, 2
    mov ecx, 3
    test eax, 64
    cmovne edx, ecx
    mov eax, edx
    jmp .Lstr_dispatch_16
.Lstr_dispatch_40:
    mov eax, 64
    and eax, dword ptr [rsp + 76]
    mov eax, 4
    mov ecx, 5
    cmovne eax, ecx
    jmp .Lstr_dispatch_16
.Lstr_dispatch_41:
    mov r8, rax
    jmp .Lstr_dispatch_19
.Lstr_dispatch_42:
    mov r8, rax
    jmp .Lstr_dispatch_22
.Lstr_dispatch_43:
    mov r8, rax
    jmp .Lstr_dispatch_25
.Lstr_dispatch_44:
    mov r8, rax
    jmp .Lstr_dispatch_28
.Lstr_dispatch_45:
    xor ebp, ebp
    jmp .Lstr_dispatch_36
.Lstr_dispatch_46:
    xor ebp, ebp
    jmp .Lstr_dispatch_36
.Lstr_dispatch_47:
    mov eax, r10d
    jmp .Lstr_dispatch_10
.Lstr_dispatch_48:
    mov eax, r10d
    jmp .Lstr_dispatch_10
.Lstr_dispatch_49:
    mov edi, eax
    or edi, 3
    mov ecx, esi
    not ecx
    test ecx, 0x50010000
    jne .Lstr_dispatch_51
    test esi, 0x20000
    je .Lstr_dispatch_52
    cmp esi, 0x80000000
    jb .Lstr_dispatch_52
    mov ecx, 224
    and ecx, dword ptr [rsp + 48]
    cmp ecx, 224
    jne .Lstr_dispatch_53
    cmp r9d, 6
    sete cl
    and cl, bl
    cmp r8d, 85
    sete sil
    and cl, sil
    mov esi, eax
    or esi, 7
    or eax, 15
    test cl, cl
    cmovne eax, esi
    jmp .Lstr_dispatch_10
.Lstr_dispatch_50:
    and eax, 1
    jmp .Lstr_dispatch_16
.Lstr_dispatch_51:
    mov eax, edi
    jmp .Lstr_dispatch_10
.Lstr_dispatch_52:
    mov eax, edi
    jmp .Lstr_dispatch_10
.Lstr_dispatch_53:
    mov eax, edi
    jmp .Lstr_dispatch_10
.size str_dispatch, . - str_dispatch

.subsection 209
.balign 64, 0xcc
.globl str_choose
.type str_choose, @function
str_choose:
    cmp dword ptr [rip + chosen_ready], 0
    jne .Lstr_choose_0
    call .Llocal_str_dispatch
    lea rax, [rip + chosen_cfg]
    ret
.Lstr_choose_0:
    lea rax, [rip + chosen_cfg]
    ret
.size str_choose, . - str_choose

.subsection 210
.balign 64, 0xcc
.type select_table, @function
select_table:
    jmp .Llocal_str_dispatch
.size select_table, . - select_table
