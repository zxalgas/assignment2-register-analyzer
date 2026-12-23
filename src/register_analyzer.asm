section .data
    value_a dq 100
    value_b dq 250
    value_c dq 500
    byte_data db 0x3A
    word_data dw 0x1234
    numbers dq 10, 20, 30, 40, 50

    direct_result dq 0
    indirect_result dq 0
    indexed_result dq 0
    second_element dq 0
    third_element dq 0
    fifth_element dq 0

    bit_a db 0x3C
    bit_b db 0x0F

    and_result db 0
    or_result db 0
    xor_result db 0
    not_result db 0

section .text
    global main

main:
    push rbp
    mov rbp, rsp
    push rbx

    ; Load values from memory
    mov rax, [rel value_a]
    mov rbx, [rel value_b]
    mov rcx, [rel value_c]
    mov al, [rel byte_data]
    mov dx, [rel word_data]

    ; RAX register relationships
    mov rax, 0x123456789ABCDEF0
    mov al, 0x55
    mov ax, 0x1122
    mov eax, 0xAABBCCDD   ; Clear the high 32 bits

    ; RBX register relationships
    mov rbx, 0x123456789ABCDEF0
    mov bl, 0x55
    mov bx, 0x1122
    mov ebx, 0xAABBCCDD   ; Clear the high 32 bits

    ; RCX register relationships
    mov rcx, 0x123456789ABCDEF0
    mov cl, 0x55
    mov cx, 0x1122
    mov ecx, 0xAABBCCDD   ; Clear the high 32 bits

    ; RDX register relationships
    mov rdx, 0x123456789ABCDEF0
    mov dl, 0x55
    mov dx, 0x1122
    mov edx, 0xAABBCCDD   ; Clear the high 32 bits

    ; Register and immediate addressing
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234

    ; Direct memory addressing
    mov rax, [rel numbers]
    mov [rel direct_result], rax

    ; Register indirect addressing
    lea rbx, [rel numbers]
    mov rax, [rbx]
    mov [rel indirect_result], rax

    ; Each array element occupies eight bytes
    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [rel indexed_result], rax

    ; Displacement and indexed addressing
    mov rax, [rbx + 8]
    mov [rel second_element], rax

    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]
    mov [rel third_element], rax

    mov rax, [rbx + rcx*8 + 24]
    mov [rel fifth_element], rax

    ; Break on each NOP to inspect flags
    mov rax, 25
    sub rax, 25
    nop

    ; Unsigned borrow and negative signed result
    mov ax, 3
    sub ax, 5
    nop

    ; Signed byte overflow
    mov al, 127
    add al, 1
    nop

    ; Clear RAX before bitwise operations
    mov rax, 0

    ; AND operation
    mov al, [rel bit_a]
    and al, [rel bit_b]
    mov [rel and_result], al
    nop

    ; OR operation
    mov al, [rel bit_a]
    or al, [rel bit_b]
    mov [rel or_result], al
    nop

    ; XOR operation
    mov al, [rel bit_a]
    xor al, [rel bit_b]
    mov [rel xor_result], al
    nop

    ; NOT operation
    mov al, [rel bit_a]
    not al
    mov [rel not_result], al
    nop

    ; Restore registers and exit
    pop rbx
    pop rbp
    xor eax, eax
    ret
