 .model small
.stack 100h
.data
    buffer db '$$$$$$$$$$$$$$$$$$$$'        ; 缓冲区大小为100，初始长度为0
    size dw 5
    prompt db 'please input strings (enter): $'
    sorted_prompt db 'sorted: $'
    newline db 13, 10, '$'  ; 换行符

.code
main proc
    mov ax, @data
    mov ds, ax
    mov es, ax              ; 设置 ES 寄存器为数据段

    ; 显示提示信息
    lea dx, prompt
    mov ah, 9
    int 21h

    ; 读取字符串
    lea dx, buffer
    mov ah, 0Ah
    int 21h  
    


    ; 冒泡排序
    mov cx,size
    inc cx
    lea si, buffer        ; SI 指向字符串的第一个字符 
    add si,1
outer_loop:
    push cx                 ; 保存外层循环计数器  
    lea si,buffer
inner_loop:
    
    mov al, [si]            ; AL = 当前字符
    mov bl, [si+1]          ; BL = 下一个字符
    cmp al, bl              ; 比较当前字符和下一个字符
    jbe no_swap             ; 如果 AL <= BL，不交换
    xchg al, bl             ; 交换 AL 和 BL
    mov [si], al            ; 存储交换后的字符
    mov [si+1], bl          ; 存储交换后的字符
no_swap:
    inc si                  ; SI++    
    dec cx                  ; BX--     
    cmp cx,0
    je next_outer           ; 
    jmp inner_loop          ; 继续内层循环
next_outer:
    pop cx                  ; 恢复外层循环计数器  
    loop outer_loop         ; 继续外层循环

    ; 显示换行符
    lea dx, newline
    mov ah, 9
    int 21h

    ; 显示排序后的字符串
    lea dx, sorted_prompt
    mov ah, 9
    int 21h

    lea dx, buffer+2        ; DX 指向排序后的字符串
    mov ah, 9
    int 21h

end_program:
    ; 结束程序
    mov ah, 4Ch
    int 21h
main endp
end main



