.model small
.stack 100h
.data
    STRING1 db 'Hello the World!', '$'
    POSITION dw 5             ; 删除位置
    LENGTH_TO_DEL dw 4     ; 要删除的子串长度
    prompt db 'orign sets: $'
    delete_prompt db 'after del: $'
    newline db 13, 10, '$'    ; 换行符

.code
main proc
    mov ax, @data
    mov ds, ax
    mov es, ax              ; 设置 ES 寄存器为数据段

    ; 显示原始字符串
    lea dx, prompt
    mov ah, 9
    int 21h

    lea dx, STRING1
    mov ah, 9
    int 21h

    ; 显示换行符
    lea dx, newline
    mov ah, 9
    int 21h

    ; 计算 STRING1 的长度
    lea si, STRING1
    xor cx, cx              ; 清零 CX
calculate_string1_length:
    mov al ,[si]                   
    inc si
    cmp al, '$'
    je end_calculate_string1_length
    inc cx                  ; CX 记录 STRING1 的长度
    jmp calculate_string1_length
end_calculate_string1_length:

    ; 获取删除位置和要删除的子串长度
    ;mov bl, POSITION        ; BL = 删除位置
   ; mov bh, LENGTH_TO_DEL ; BH = 要删除的子串长度

    ; 移动 STRING1 中的字符以覆盖要删除的子串
    lea si, STRING1         ; SI 指向 STRING1 的起始位置
    add si, POSITION              ; SI 指向删除位置 + 要删除的子串长度 
    add si,LENGTH_TO_DEL
    lea di, STRING1         ; DI 指向 STRING1 的删除位置
    add di, 5 
    mov cx ,0
move_characters:
    mov al ,[si]                   ; AL = [SI], SI++    
    inc si
    mov [di],al                   ; [DI] = AL, DI++ 
    inc di
    inc cx
    cmp cx, 14
    jne move_characters

    ; 添加字符串结束符
    mov byte ptr [di], '$'

    ; 显示删除后的字符串
    lea dx, delete_prompt
    mov ah, 9
    int 21h

    lea dx, STRING1
    mov ah, 9
    int 21h

    ; 显示换行符
    lea dx, newline
    mov ah, 9
    int 21h

    ; 结束程序
    mov ah, 4Ch
    int 21h
main endp
end main



