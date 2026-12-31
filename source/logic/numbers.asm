short_temp db 0
result db 0

parse_string_to_number:
    mov byte [short_temp], 0x00

    pusha
    jmp .next
.next:
    lodsb ; Load the char from SI in AL

    test al, al
    jz .done
    cmp al, ' '
    je .done

    ; Digit Check (0-9)
    cmp al, '0'
    jb .error
    cmp al, '9'
    ja .error

    mov bl, [short_temp]

    ; bl * 10
    push ax
    mov al, bl ; AL = BL
    shl al, 1
    shl bl, 3
    add bl, al ; BL = (BL<<1) + (BL<<3) = BL * 10
    pop ax

    mov byte [short_temp], bl

    mov bl, al ; BL = AL
    sub bl, '0'

    add bl, [short_temp]
    mov byte [short_temp], bl

    jmp .next
.error:
    mov byte [short_temp], 0x00
    jmp .done
.done:
    popa
    ret

print_number:
    mov [cursor_x], dl
    mov [cursor_y], dh
    pusha

    mov al, bl
    xor ah, ah
    mov bx, 10 ; BX = 10
    xor cx, cx
.convert:
    xor dx, dx
    div bx ; AX = AX/BX, DX = digit
    push dx ; Save digit

    inc cx
    test ax, ax ; check if AX==0
    jnz .convert

    mov byte [single_char], 0x01
.print:
    pop ax ; AL = digit
    add al, '0'
    mov [digit_buffer], al
    mov si, digit_buffer

    mov dl, [cursor_x]
    mov dh, [cursor_y]
    push cx
    call print_string
    pop cx
    mov [cursor_x], dl
    mov [cursor_y], dh
    loop .print

    mov byte [single_char], 0
    popa
    ret