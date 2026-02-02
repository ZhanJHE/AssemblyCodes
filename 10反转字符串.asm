.model small
.stack 100h
.data
    input db 10 dup('$') ; 输入缓冲区
    output db 10 dup('$') ; 输出缓冲区
    prompt db 'please  input: $'
    newline db 13, 10, '$' ; 换行符

.code
main proc
    mov ax, @data
    mov ds, ax

    ; 显示提示信息
    lea dx, prompt
    mov ah, 9
    int 21h

    ; 初始化输入缓冲区指针
    lea si, input
    mov cx, 0
read_loop:
    mov ah, 1
    int 21h    
    cmp al, 13          ; 回车键 ASCII 码为 13
    je process_string   ; 如果是回车，则处理字符串
    cmp al, ' '         ; 空格字符 ASCII 码为 32
    je read_loop        ; 跳过空格继续读取
    mov [si], al        ; 将非空格字符存储到 SI 指向的位置        
    inc si
    inc cx 
    jmp read_loop       ; 继续读取下一个字符

process_string:
    dec si              ; 回退一个位置，因为最后一个字符是多余的
    ; 显示换行符
    lea dx, newline
    mov ah, 9
    int 21h
    ; 反转字符串
    lea di, output
    mov cx ,si
    inc cx
reverse_loop: 
    mov al, [si]               ; AL = [SI], SI++
    dec si 
    mov ah ,0Eh
    int 10h             
    cmp cx ,0
    je skip
    loop reverse_loop   
skip:
  

    

    ; 显示反转后的字符串
    lea dx, output
    mov ah, 9
    int 21h

    ; 结束程序
    mov ah, 4Ch
    int 21h
main endp
end main



