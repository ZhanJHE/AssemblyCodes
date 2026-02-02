.model small
.stack 100h
.data
    sum dw 0          ; 存储累加和
    n   dw 1          ; 初始值为1
    result db 'Sum: $'
.code
main proc
    mov ax, @data     ; 初始化数据段寄存器
    mov ds, ax

    mov cx, 0         ; 清除计数器cx
    mov bx, 0         ; 清除bx，用于存储n*(n+1)

calculate:
    mov ax, n         ; 将n加载到al
    mul ax            ; 计算n*n，结果在ax中
    add ax, n         ; 加上n得到n*(n+1)            
    mov bx, ax        ; 结果放入bx

    cmp bx, 200       ; 比较n*(n+1)是否大于200
    ja display_result ; 如果大于200，跳转到display_result

    mov ax, sum       ; 将sum加载到ax
    add ax, bx        ; 加上当前项n*(n+1)
    mov sum, ax       ; 更新sum

    inc n             ; 增加n
    jmp calculate     ; 继续循环

display_result:
    lea dx, result    ; 加载字符串地址到dx
    mov ah, 9         ; 函数号9：打印字符串
    int 21h           ; 调用dos中断

    mov ax, sum       ; 将sum加载到ax
    call print_num    ; 打印sum

    mov ah, 4Ch       ; 函数号4Ch：退出程序
    int 21h           ; 调用dos中断
main endp

; 打印数字子程序
print_num proc
    push ax           ; 保存ax
    push bx           ; 保存bx
    push cx           ; 保存cx
    push dx           ; 保存dx

    mov cx, 0         ; 清空cx，用于记录位数
    mov bx, 10        ; 设置基数为10

divide_loop:
    xor dx, dx        ; 清空dx
    div bx            ; 除以10，商在ax，余数在dx
    push dx           ; 保存余数
    inc cx            ; 递增位数计数器
    test ax, ax       ; 测试ax是否为零
    jnz divide_loop   ; 不为零继续循环

print_loop:
    pop dx            ; 弹出一个字符
    add dl, '0'       ; 转换为ASCII码
    mov ah, 2         ; 函数号2：打印字符
    int 21h           ; 调用dos中断
    loop print_loop   ; 循环直到所有位都被打印

    pop dx            ; 恢复dx
    pop cx            ; 恢复cx
    pop bx            ; 恢复bx
    pop ax            ; 恢复ax
    ret               ; 返回调用者
print_num endp

end main



