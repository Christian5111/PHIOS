check_commands:
    ; Quit Command
    mov di, QUIT_COMMAND
    call check_command
    jz .quit

    ; Clear Command
    mov di, CLEAR_COMMAND
    call check_command
    jz .clear_command

    ; Shutdown Command
    mov di, SHUTDOWN_COMMAND
    call check_command
    jz .shutdown

    ; Print Command
    mov di, PRINT_COMMAND
    call check_command
    jz .print

    ; Color Command
    mov di, COLOR_COMMAND
    call check_command
    jz .color

    ; Help Command
    mov di, HELP_COMMAND
    call check_command
    jz help_command

    ; PHI Command
    mov di, PHI_COMMAND
    call check_command
    jz PHI_Command

    ; Cool Shutdown Command
    mov di, COOL_SHUTDOWN_COMMAND
    call check_command
    jz .shutdown

    ; Add Command
    mov di, ADD_COMMAND
    call check_command
    jz .add

    ; Last Operation Value Command
    mov di, LAST_OP_VAL_COMMAND
    call check_command
    jz .last_op_val

    ; MrGiallo8 Command
    mov di, MRGIALLO8_COMMAND
    call check_command
    jz .mr_giallo8

    jmp .unknown_command
.quit:
    call clear_screen
    jmp start_screen
.clear_command:
    call clear_screen
    jmp shell_screen
.shutdown:
    jmp shutdown
.print:
    mov al, [print_color]
    mov [color], al

    call get_next_argument

    mov si, [pointer]
    call print_string

    call new_line
    call set_cursor_position

    jmp shell_screen.loop
.color:
    call get_next_argument

    mov si, [pointer]
    call parse_hex_byte

    mov al, [calculated_color]
    mov [print_color], al

    jmp shell_screen.loop
.editor:
    jmp editor_screen
.mr_giallo8:
    mov si, MR_GIALLO_8
    call print_string
    call new_line
    call set_cursor_position

    jmp shell_screen.loop
.unknown_command:
    mov byte [color], 0xC
    mov si, UNKNOWN_COMMAND
    call print_string
    ret
.add:
    call add_command
    jmp shell_screen.loop
.last_op_val:
    mov bl, [last_op_val]
    call print_number
    call new_line
    jmp shell_screen.loop

; ============================
; ALL COMMANDS
; ============================
help_command:
    call .print_all_commands
    mov dh, [saved_dh]

    ret
.print_all_commands:
    pusha
    mov bx, command_list
.loop:
    mov si, [bx]
    test si, si
    jz .done
    
    call print_string
    call print_separator

    add bx, 2
    mov si, [bx]

    push dx
    mov dl, [saved_dl]
    call print_string
    pop dx

    call new_line
    add bx, 2

    jmp .loop
.done:
    dec dh
    mov [saved_dh], dh
    mov dl, 3
    call set_cursor_position

    popa
    ret

PHI_Command:
    call print_title
    mov dl, 0x00
    mov dh, 0x00

    jmp .color_1
.color_1:
    mov byte [color], COLOR_LIGHT_BLUE
    jmp .loop
.color_2:
    mov byte [color], COLOR_CYAN
    jmp .loop
.loop:
    call set_cursor_position
    inc dl
    inc dh

    mov si, PHI_STRING
    call print_string

    cmp dh, [columns]
    je .next

    jmp .loop
.next:
    inc dl
    mov dh, 0x00

    cmp byte [color], COLOR_LIGHT_BLUE
    je .color_2

    jmp .color_1

add_command:
    pusha
    mov byte [result], 0x00
    jmp .next
.next:
    call get_next_argument
    mov si, [pointer]

    cmp byte [si], 0
    je .done

    call parse_string_to_number
    mov al, [short_temp]
    add [result], al

    jmp .next
.done:
    mov bl, [result]
    mov byte [last_op_val], bl

    popa
    ret

shutdown:
    ; Initializing APM Connession
    mov ax, 0x5301
    xor bx, bx
    int 0x15

    ; Setting power state of all devices
    mov ax, 0x530E
    xor bx, bx
    mov cx, 0x0102
    int 0x15

    ; Power Off Command
    mov ax, 0x5307
    mov bx, 0x0001      ; All Devices
    mov cx, 0x0003      ; State: Off
    int 0x15

    ; Shutdown Failed
    jmp $

; ============================
; COMMANDS KEYWORDS
; ============================
HELP_COMMAND db 'help', 0
QUIT_COMMAND db 'quit', 0
CLEAR_COMMAND db 'clear', 0
SHUTDOWN_COMMAND db 'shutdown', 0
PRINT_COMMAND db 'print', 0
COLOR_COMMAND db 'color', 0
ADD_COMMAND db 'add', 0
LAST_OP_VAL_COMMAND db 'last_op_val', 0
PHI_COMMAND db 'phi', 0
EDITOR_COMMAND db 'editor', 0
UNKNOWN_COMMAND db 'Unknown Command.', 0

; ============================
; SECRET COMMANDS
; ============================
MRGIALLO8_COMMAND db 'mrgiallo8', 0
COOL_SHUTDOWN_COMMAND db 'asdfghjkl',0x3B,0x27, 0

; ============================
; COMMANDS DESCRIPTIONS
; ============================
HELP_DESCRIPTION db 'List available commands.', 0
QUIT_DESCRIPTION db 'Return to start menu.', 0
CLEAR_DESCRIPTION db 'Clear the screen.', 0
SHUTDOWN_DESCRIPTION db 'Shutdown the machine.', 0
PRINT_DESCRIPTION db 'Print a string, e.g: print PHI!', 0
COLOR_DESCRIPTION db 'Change the print color, e.g: color 5', 0
ADD_DESCRIPTION db 'Add the numbers and save the result in last_op_val.', 0
LAST_OP_VAL_DESCRIPTION db 'Print the last operation value.', 0

PHI_DESCRIPTION db 'Lock the machine in an infinite loop in which it prints phi.', 0
; EDITOR_DESC db 'Open the text editor.', 0

; ============================
; COMMANDS LIST
; ============================
command_list:
    dw HELP_COMMAND, HELP_DESCRIPTION
    dw QUIT_COMMAND, QUIT_DESCRIPTION
    dw CLEAR_COMMAND, CLEAR_DESCRIPTION
    dw SHUTDOWN_COMMAND, SHUTDOWN_DESCRIPTION
    dw PRINT_COMMAND, PRINT_DESCRIPTION
    dw COLOR_COMMAND, COLOR_DESCRIPTION
    dw ADD_COMMAND, ADD_DESCRIPTION
    dw LAST_OP_VAL_COMMAND, LAST_OP_VAL_DESCRIPTION
    dw PHI_COMMAND, PHI_DESCRIPTION
    dw 0, 0