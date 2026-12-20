%include "io64.inc"

section .data
    ; --- Part 1A: General-Purpose Registers variables ---
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    ; --- Part 2B: Array for Memory Addressing ---
    numbers     dq 10, 20, 30, 40, 50

    ; --- Part 4: Bitwise Operations variables ---
    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    ; --- Variables to store retrieved memory values (Part 2B) ---
    res_direct      resq 1
    res_indirect    resq 1
    res_based_idx   resq 1
    res_disp_1      resq 1
    res_disp_2      resq 1
    res_disp_4      resq 1

    ; --- Variables to store bitwise operation results (Part 4) ---
    res_and         resb 1
    res_or          resb 1
    res_xor         resb 1
    res_not         resb 1

section .text
    global main

main:
    mov rbp, rsp        ; for correct debugging in SASM

    ; =========================================================================
    ; 1) Register Operations and Organization
    ; =========================================================================

    ; --- Part A, Task 1: Register Assignment ---
    mov rax, [value_a]      ; RAX = 100 (0x64)
    mov rbx, [value_b]      ; RBX = 250 (0xFA)
    mov rcx, [value_c]      ; RCX = 500 (0x1F4)
    mov al,  [byte_data]    ; AL  = 0x3A (lower 8 bits of RAX)
    mov dx,  [word_data]    ; DX  = 0x1234 (lower 16 bits of RDX)

    ; --- Part A, Task 2: Register Relationships ---
    ; Put breakpoint here to inspect RAX, EAX, AX, AH, AL
    mov rax, 0x123456789ABCDEF0
    nop                     ; Inspect RAX = 0x123456789ABCDEF0

    mov al, 0x55            ; Modify lowest 8 bits (AL)
    nop                     ; Inspect RAX = 0x123456789ABCDE55

    mov ax, 0x1122          ; Modify lowest 16 bits (AX)
    nop                     ; Inspect RAX = 0x123456789ABC1122

    mov eax, 0xAABBCCDD     ; Modify lower 32 bits (EAX) -> ZEROES upper 32 bits!
    nop                     ; Inspect RAX = 0x00000000AABBCCDD

    ; =========================================================================
    ; 2) Addressing Modes
    ; =========================================================================

    ; --- Part A: Register and Immediate Addressing ---
    mov rax, rbx            ; Register addressing: dest = RAX, src = RBX
    mov rcx, 100            ; Immediate addressing: dest = RCX, src = 100
    mov rdx, 0x1234         ; Immediate addressing: dest = RDX, src = 0x1234

    ; --- Part B, Task 1: Direct Memory Addressing ---
    mov rax, [numbers]          ; Load numbers[0] (10) directly
    mov [res_direct], rax

    ; --- Part B, Task 2: Register Indirect Addressing ---
    lea rbx, [numbers]          ; Load effective address of array into RBX
    mov rax, [rbx]              ; Access first element through [RBX]
    mov [res_indirect], rax

    ; --- Part B, Task 3: Based-Indexed Addressing ---
    lea rbx, [numbers]          ; Base address
    mov rcx, 2                  ; Index = 2 (3rd element)
    mov rax, [rbx + rcx*8]      ; Scale = 8 bytes (64-bit integer) -> 30
    mov [res_based_idx], rax

    ; --- Part B, Task 4: Displacement and Indexed Addressing ---
    lea rbx, [numbers]
    ; Second element: numbers[1] (offset 8 bytes)
    mov rax, [rbx + 8]          ; 20
    mov [res_disp_1], rax

    ; Third element: numbers[2] (base + index*scale + displacement)
    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]  ; 1*8 + 8 = 16 -> numbers[2] = 30
    mov [res_disp_2], rax

    ; Fifth element: numbers[4] (offset 32 bytes)
    mov rax, [rbx + 32]         ; 4*8 = 32 -> numbers[4] = 50
    mov [res_disp_4], rax

    ; =========================================================================
    ; 3) Processor Flags
    ; =========================================================================

    ; --- Part A: Zero Flag (ZF) ---
    mov rax, 25
    sub rax, 25                 ; Result = 0 -> ZF=1, CF=0, SF=0, OF=0
    nop                        

    ; --- Part B & C: Carry Flag (CF) and Sign Flag (SF) ---
    mov ax, 3
    sub ax, 5                   ; Result = 0xFFFE (-2) -> ZF=0, CF=1, SF=1, OF=0
    nop                        

    ; --- Part D: Overflow Flag (OF) ---
    mov al, 127
    add al, 1                   ; Result = 0x80 (-128) -> ZF=0, CF=0, SF=1, OF=1
    nop                        

    ; =========================================================================
    ; 4) Bitwise Operations
    ; =========================================================================

    ; --- Part A: AND ---
    mov al, [bit_a]             ; 0x3C (0011 1100)
    and al, [bit_b]             ; 0x0F (0000 1111) -> 0x0C (0000 1100)
    mov [res_and], al

    ; --- Part B: OR ---
    mov al, [bit_a]             ; 0x3C (0011 1100)
    or  al, [bit_b]             ; 0x0F (0000 1111) -> 0x3F (0011 1111)
    mov [res_or], al

    ; --- Part C: XOR ---
    mov al, [bit_a]             ; 0x3C (0011 1100)
    xor al, [bit_b]             ; 0x0F (0000 1111) -> 0x33 (0011 0011)
    mov [res_xor], al

    ; --- Part D: NOT ---
    mov al, [bit_a]             ; 0x3C (0011 1100)
    not al                      ; -> 0xC3 (1100 0011) (does NOT affect flags)
    mov [res_not], al

    ; Exit cleanly
    xor eax, eax
    ret