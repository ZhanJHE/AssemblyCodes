.model small
.stack 100h
.data
    prompt db 'Enter the number of rows for the triangle: $'
    newline db 0dh, 0ah, '$'
.code
main proc
    mov ax, @data     ; 初始化数据段寄存器
    mov ds, ax

    ; 显示提示信息
    lea dx, prompt
    mov ah, 9
    int 21h

    ; 读取用户输入
    mov ah, 1         ; 函数号1：读取字符
    int 21h
    sub al, '0'       ; 将字符转换为数字
    mov bl, al        ; 存储行数

    ; 换行
    lea dx, newline
    mov ah, 9
    int 21h

    ; 外层循环控制行数
    xor ch, ch        ; 行号从0开始
outer_loop:
    cmp ch, bl        ; 比较当前行号和总行数
    jge end_program   ; 如果当前行号 >= 总行数，结束程序

    ; 内层循环打印空格
    mov cl, bl        ; 获取总行数
    sub cl, ch        ; 计算需要打印的空格数
inner_space_loop:
    dec cl            ; 减少计数器
    js print_stars    ; 如果cl < 0，跳转到打印星号
    mov dl, ' '
    mov ah, 2
    int 21h
    jmp inner_space_loop

print_stars:
    mov cl, ch        ; 获取当前行号
    shl cl, 1         ; 计算需要打印的星号数 (2 * 行号)
    inc cl            ; 加1 (2 * 行号 + 1)

inner_star_loop:
    dec cl            ; 减少计数器
    js next_row       ; 如果cl < 0，跳转到下一行
    mov dl, '*'
    mov ah, 2
    int 21h
    jmp inner_star_loop

next_row:
    ; 换行
    lea dx, newline
    mov ah, 9
    int 21h

    inc ch            ; 增加行号
    jmp outer_loop

end_program:
    ; 退出程序
    mov ah, 4Ch
    int 21h
main endp
end main



