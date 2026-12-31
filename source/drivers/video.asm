BITS 16

get_cursor_position:
    mov ah, 0x03
    mov bh, 0
    int 0x10

    ret

set_cursor_position:
    push ax
    push bx

    mov ah, 0x02 ; Set cursor position
    mov bh, 0x00 ; Video Page
    int 0x10

    pop bx
    pop ax
    ret

print_centered_string:
    call get_centered_x_offset
    call set_cursor_position
    call print_string
    ret

set_default_color:
    mov byte [color], COLOR_GRAY
    mov byte [background_color], COLOR_BLACK
    ret

new_line:
    add dh, 2
    cmp dh, [rows]
    jae .scroll_up

    jmp .done
.scroll_up:
    pusha
    mov al, 1
    call scroll_up
    popa

    dec dh
    jmp .done
.done:
    dec dh
    call set_cursor_position
    ret

print_string:
    pusha
    mov bh, 0x00 ; Video Page

    mov al, [background_color]
    shl al, 4
    or al, [color]

    mov bl, al
.next:
    lodsb ; Load the SI character in AL
    test al, al ; Check for the final string token (0)
    jz .done

    push bx
    mov bl, [stop_at_space]
    cmp bl, 1
    pop bx
    je .check_space

    jmp .print_char
.check_space:
    cmp al, ' '
    je .done

    jmp .print_char
.print_char:
    ; Print the Character
    mov ah, 0x09 ; Write Character and Attribute
    mov cx, 1 ; Times of printing characters
    int 0x10

    ; Move the cursor
    inc dl ; dl+=1
    call set_cursor_position ; Update cursor position

    push ax
    mov al, [single_char]
    cmp al, 0x01
    pop ax
    je .done

    jmp .next
.done:
    mov [saved_dl], dl

    popa
    ret

get_centered_x_offset:
    push si
    call str_len
    pop si
    
    mov ax, [columns]
    shr ax, 1
    
    mov bx, cx
    shr bx, 1
    
    sub ax, bx
    mov dl, al
    ret

set_center_x:
    xor dx, dx
    mov ax, [columns]
    mov bx, 2
    div bx

    mov dl, al
    ret

set_center_string:
    push si
    call str_len
    pop si

    xor dx, dx
    mov ax, cx
    mov bx, 2
    div bx

    sub dl, al
    ret

return_screen_dimension:
    ; Columns
    mov ah, 0x0F
    int 0x10
    movzx ax, ah ; AH extended in AX
    mov [columns], ax

    ; Rows
    mov ax, 0x1130
    mov bh, 0
    int 0x10
    mov al, dl ; DL = Rows - 1
    inc al ; AL = DL + 1 (Rows)
    mov [rows], ax

    ret

clear_screen:
    mov ah, 0x00
    mov al, 0x03
    int 0x10
    ret

scroll_up:
    pusha
    ; Background and Foreign Color
    mov bh, [background_color]
    shl bh, 4
    or bh, COLOR_GRAY

    mov ch, 1 ; CH = Upper Row (1)
    mov cl, 0 ; CL = Left Column (0)
    mov dh, [rows] ; DH = Lower Row (24)
    dec dh
    mov dl, [columns] ; DL = Right Column (79)
    dec dl

    mov ah, 0x06
    int 0x10

    mov [saved_dh], al
    popa

    sub dh, [saved_dh]
    call set_cursor_position
    ret