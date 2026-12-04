.MODEL SMALL
.STACK 100H
.DATA
    buffer     DB 5, 0, 5 DUP(?)
    num1       DW 0
    num2       DW 0
    operator   DB ?
    result     DW 0
    remainder  DW 0
    neg_flag   DB 0
    has_rem    DB 0
    result_str DB 7 DUP('$')

    prompt1    DB 'Enter first number (1-4 digits): $'
    prompt2    DB 0Dh, 0Ah, 'Enter operator (+ - * / %): $'
    prompt3    DB 0Dh, 0Ah, 'Enter second number (1-4 digits): $'
    result_msg DB 0Dh, 0Ah, 'Result: $'
    rem_msg    DB ' remainder $'
    again_msg  DB 0Dh, 0Ah, 'Another calculation? (Y/N): $'
    newline    DB 0Dh, 0Ah, '$'

    error_op   DB 0Dh, 0Ah, 'Invalid operator! Please enter +, -, *, / or %$'
    err_num    DB 0Dh, 0Ah, 'Error: Enter positive whole numbers only$'
    err_div0   DB 0Dh, 0Ah, 'Error: Division by zero$'
    err_mulov  DB 0Dh, 0Ah, 'Error: Multiplication overflow$'

.CODE
main PROC
    mov ax, @DATA
    mov ds, ax

start_calc:
    mov neg_flag, 0
    mov has_rem, 0

read_num1:
    mov ah, 09h
    lea dx, prompt1
    int 21h
    mov ah, 0Ah
    lea dx, buffer
    int 21h
    call validate_num
    jc read_num1
    call extract_num
    mov num1, ax

read_op:
    mov ah, 09h
    lea dx, prompt2
    int 21h
    mov ah, 01h
    int 21h
    mov operator, al
    cmp al, '+'
    je op_ok
    cmp al, '-'
    je op_ok
    cmp al, '*'
    je op_ok
    cmp al, '/'
    je op_ok
    cmp al, '%'
    je op_ok
    mov ah, 09h
    lea dx, error_op
    int 21h
    jmp read_op

op_ok:
    mov ah, 09h
    lea dx, prompt3
    int 21h

read_num2:
    mov ah, 0Ah
    lea dx, buffer
    int 21h
    call validate_num
    jc read_num2
    call extract_num
    mov num2, ax

    cmp operator, '/'
    je check_zero
    cmp operator, '%'
    je check_zero
    jmp compute

check_zero:
    cmp num2, 0
    jne compute
    mov ah, 09h
    lea dx, err_div0
    int 21h
    jmp ask_again

compute:
    mov al, operator
    cmp al, '+'
    je do_add
    cmp al, '-'
    je do_sub
    cmp al, '*'
    je do_mul
    cmp al, '/'
    je do_div
    jmp do_mod

do_add:
    mov ax, num1
    add ax, num2
    mov result, ax
    jmp show_res

do_sub:
    mov ax, num1
    cmp ax, num2
    jae sub_positive
    mov ax, num2
    sub ax, num1
    mov neg_flag, 1
    jmp sub_store
sub_positive:
    sub ax, num2
sub_store:
    mov result, ax
    jmp show_res

do_mul:
    mov ax, num1
    xor dx, dx
    mul num2
    cmp dx, 0
    jne mul_over
    mov result, ax
    jmp show_res

mul_over:
    mov ah, 09h
    lea dx, err_mulov
    int 21h
    jmp ask_again

do_div:
    mov ax, num1
    xor dx, dx
    div num2
    mov result, ax
    mov remainder, dx
    mov has_rem, 1
    jmp show_res

do_mod:
    mov ax, num1
    xor dx, dx
    div num2
    mov result, dx
    jmp show_res

show_res:
    mov ah, 09h
    lea dx, result_msg
    int 21h
    mov ax, result
    lea di, result_str
    call num_to_str
    mov ah, 09h
    lea dx, result_str
    int 21h
    cmp has_rem, 1
    jne ask_again
    cmp remainder, 0
    je ask_again
    mov ah, 09h
    lea dx, rem_msg
    int 21h
    mov ax, remainder
    lea di, result_str
    call num_to_str
    mov ah, 09h
    lea dx, result_str
    int 21h

ask_again:
    mov ah, 09h
    lea dx, again_msg
    int 21h
    mov ah, 01h
    int 21h
    or al, 20h
    cmp al, 'y'
    jne exit
    mov ah, 09h
    lea dx, newline
    int 21h
    jmp start_calc

exit:
    mov ah, 4Ch
    int 21h
main ENDP

validate_num PROC
    mov dl, [buffer+1]
    cmp dl, 1
    jb bad_input
    lea si, buffer+2
chk_loop:
    mov al, [si]
    cmp al, 13
    je valid_ok
    cmp al, '0'
    jb bad_input
    cmp al, '9'
    ja bad_input
    inc si
    jmp chk_loop
valid_ok:
    clc
    ret
bad_input:
    mov ah, 09h
    lea dx, err_num
    int 21h
    mov ah, 09h
    lea dx, newline
    int 21h
    stc
    ret
validate_num ENDP

extract_num PROC
    xor ax, ax
    xor bh, bh
    mov cx, 10
    lea si, buffer+2
ext_loop:
    mov bl, [si]
    cmp bl, 13
    je ext_done
    sub bl, '0'
    mul cx
    add ax, bx
    inc si
    jmp ext_loop
ext_done:
    ret
extract_num ENDP

num_to_str PROC
    mov bx, 10
    xor cx, cx
    cmp neg_flag, 1
    jne push_loop
    mov byte ptr [di], '-'
    inc di
push_loop:
    xor dx, dx
    div bx
    push dx
    inc cx
    cmp ax, 0
    jne push_loop
pop_loop:
    pop dx
    add dl, '0'
    mov [di], dl
    inc di
    loop pop_loop
    mov byte ptr [di], '$'
    ret
num_to_str ENDP

END main
