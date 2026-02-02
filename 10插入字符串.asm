.model small
.stack 100h
.data
    STRING1 db 'Hello World!', '$'
    STRING2 db ' zhan', '$'
    buffer db  '$$$$$$$$$$'      ; 临时缓冲区
    prompt db 'orignal sets: $'
    insert_prompt db 'inserted sets: $'
    newline db 13, 10, '$'    ; 换行符
    length1 dw 1
    length2 dw 1

.code
main proc
    mov ax, @data
    mov ds, ax
    mov es, ax              ; 设置 ES 寄存器为数据段
    mov cx,0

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
calculate_string1_length:
    mov al ,[si]
    inc si                   
    cmp al, '$'
    je end_calculate_string1_length
    inc cx                  
    jmp calculate_string1_length   
    
end_calculate_string1_length:
    mov length1 , cx
    ; 计算 STRING2 的长度
    lea si, STRING2
    xor cx, cx              ; 清零 CX
calculate_string2_length:
    mov al, [si]                   ; AL = [SI], SI++   
    inc si
    cmp al, '$'
    je end_calculate_string2_length
    inc cx                  ; CX 记录 STRING2 的长度
    jmp calculate_string2_length   
    
    
end_calculate_string2_length:
    mov length2, cx
    ; 计算插入位置
    mov bl, 5        ; BL = 插入位置

    ; 移动 STRING1 中的字符以腾出空间
    lea si, STRING1         ; SI 指向 STRING1 的起始位置
    add si, bx              ; SI 指向插入位置
    lea di, buffer          ; DI 指向临时缓冲区
move_characters:
    mov al, [si]                   ; AL = [SI], SI++ 
    inc si
    mov [di] ,al                   ; [DI] = AL, DI++  
    inc di
    cmp al ,'$'
    jne move_characters

    ; 将 STRING2 插入到 STRING1 中
    lea si, STRING2         ; SI 指向 STRING2 的起始位置
    lea di, STRING1         ; DI 指向 STRING1 的起始位置
    add di, bx              ; DI 指向插入位置
insert_string2:
    mov al,[si]                   ; AL = [SI], SI++ 
    inc si
    mov [di],al
    inc di
                      ; [DI] = AL, DI++
    cmp al, '$'
    jne insert_string2

    ; 将临时缓冲区的内容复制回 STRING1
    lea si, buffer          ; SI 指向临时缓冲区
    lea di, STRING1         ; DI 指向 STRING1 的插入位置 + STRING2 的长度
    add di, length2              ; DI += STRING2 的长度 
    add di, 5
copy_back:
    mov al,[si]                   ; AL = [SI], SI++   
    inc si
    mov [di],al                   ; [DI] = AL, DI++ 
    inc di
    cmp al, '$'
    jne copy_back

    ; 添加字符串结束符
    mov byte ptr [di-1], '$'

    ; 显示插入后的字符串
    lea dx, insert_prompt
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



