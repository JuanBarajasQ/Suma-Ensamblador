; Compilar con: nasm -f bin programa.asm -o suma.com
org 100h

section .data
    msg1    db "Operador 1: ", 0
    msg2    db "Operador 2: ", 0
    msg_f1  db "Presione F1 para sumar...", 0
    msg_res db "Suma: ", 0
    msg_err db "Tecla invalida", 0
    num1    dw 0
    num2    dw 0
    res     dw 0

section .text

start:
    ; --- OPERADOR 1 (AZUL CLARO) ---
    mov bl, 0Bh             
    mov dx, msg1
    call print_color
    call read_num_multi     ; Lee múltiples dígitos
    mov [num1], ax
    call newline

    ; --- OPERADOR 2 (ROJO CLARO) ---
    mov bl, 0Ch             
    mov dx, msg2
    call print_color
    call read_num_multi
    mov [num2], ax
    call newline

    ; --- CONFIRMACIÓN ---
    mov bl, 07h             
    mov dx, msg_f1
    call print_color

    mov ah, 00h
    int 16h                 
    cmp ah, 3Bh             ; F1 Scan Code
    jne tecla_invalida

    call newline

    ; --- RESULTADO (AMARILLO) ---
    mov ax, [num1]
    add ax, [num2]
    mov [res], ax

    mov bl, 0Eh             
    mov dx, msg_res
    call print_color
    
    mov ax, [res]
    call print_any_num      ; Imprime números de cualquier tamaño
    jmp exit

tecla_invalida:
    call newline
    mov bl, 07h
    mov dx, msg_err
    call print_color

exit:
    mov ax, 4C00h           
    int 21h

; --- SUBRUTINAS DE ENTRADA/SALIDA ---

; Lee un número de varios dígitos hasta presionar ENTER
read_num_multi:
    xor bx, bx              ; BX almacenará el número final
.loop:
    mov ah, 01h             ; Leer carácter con eco
    int 21h
    cmp al, 0Dh             ; ¿Es Enter?
    je .done
    sub al, '0'
    mov ah, 0
    mov cx, ax              ; Guardar dígito actual
    
    mov ax, bx
    mov dx, 10
    mul dx                  ; Multiplicar total actual por 10
    add ax, cx              ; Sumar nuevo dígito
    mov bx, ax
    jmp .loop
.done:
    mov ax, bx
    ret

; Imprime números de hasta 5 dígitos (0-65535)
print_any_num:
    mov cx, 0               ; Contador de dígitos
    mov bx, 10              ; Divisor
.stack_loop:
    xor dx, dx
    div bx                  ; AX / 10, residuo en DX
    push dx                 ; Guardar dígito en la pila
    inc cx
    test ax, ax
    jnz .stack_loop
.print_loop:
    pop dx
    add dl, '0'             ; Convertir a ASCII
    mov ah, 02h
    int 21h
    loop .print_loop
    ret

; --- SUBRUTINAS DE FORMATO ---

print_color:
    mov si, dx
.next_char:
    lodsb
    cmp al, 0
    je .done
    mov ah, 09h
    mov cx, 1
    int 10h
    mov ah, 0Eh
    int 10h
    jmp .next_char
.done:
    ret

newline:
    mov ah, 0Eh
    mov al, 0Dh
    int 10h
    mov al, 0Ah
    int 10h
    ret