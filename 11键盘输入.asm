                       .model small
.stack 100h
.data
    scan_msg db 'SCAN     ASCII      CHAR', 0dh, 0ah, '$'
    format_msg db '   $'
    space_msg db '        $'

.code
main proc
    mov ax, @data
    mov ds, ax

    ; Print header
    lea dx, scan_msg
    mov ah, 09h
    int 21h

print_loop:
    ; Wait for key press and get scan code and ASCII code
    mov ah, 00h
    int 16h

    ; Convert scan code to string and print
    mov bx, ax
    call print_scan_code

    ; Print spaces between columns
    lea dx, space_msg
    mov ah, 09h
    int 21h

    ; Convert ASCII code to string and print
    mov al, bl
    call print_ascii_code

    ; Print spaces between columns
    lea dx, space_msg
    mov ah, 09h
    int 21h

    ; Print character
    mov dl, bh
    mov ah, 02h
    int 21h

    ; New line
    mov dl, 0dh
    mov ah, 02h
    int 21h
    mov dl, 0ah
    mov ah, 02h
    int 21h

    jmp print_loop

exit_program:
    mov ah, 4Ch
    int 21h

; Subroutine to print a byte as a two-digit hexadecimal number
print_hex_byte proc
    push ax
    shr al, 4
    call print_hex_nibble
    pop ax
    and al, 0Fh
    call print_hex_nibble
    ret
print_hex_byte endp

; Subroutine to print a nibble as a hexadecimal digit
print_hex_nibble proc
    add al, 30h
    cmp al, 39h
    jbe .print_digit
    add al, 7h
.print_digit:
    mov dl, al
    mov ah, 02h
    int 21h
    ret
print_hex_nibble endp

; Subroutine to print scan code in hexadecimal
print_scan_code proc
    push ax
    mov al, bh
    call print_hex_byte
    pop ax
    ret
print_scan_code endp

; Subroutine to print ASCII code in decimal
print_ascii_code proc
    push ax
    xor cx, cx
    mov al, bl
    mov cl, 100d
    div cl
    add al, 30h
    mov dl, al
    mov ah, 02h
    int 21h

    mov al, ah
    xor ah, ah
    mov cl, 10d
    div cl
    add al, 30h
    mov dl, al
    mov ah, 02h
    int 21h

    mov al, ah
    add al, 30h
    mov dl, al
    mov ah, 02h
    int 21h
    pop ax
    ret
print_ascii_code endp

end main



