.model small
.stack 100h
.data
    num1 dw 1234h     ; 第一个数
    num2 dw 5678h     ; 第二个数
    result_low dw ?   ; 存储乘积的低16位
    result_high dw ?  ; 存储乘积的高16位
.code
main proc
    mov ax, @data
    mov ds, ax
    
    call multiply     ; 调用乘法子程序
    
    lea si, result_high ; 加载结果地址到SI寄存器
    call print_hex    ; 调用打印十六进制子程序
    
    lea si, result_low  ; 加载结果地址到SI寄存器
    call print_hex    ; 调用打印十六进制子程序
    
    mov ah, 4Ch       ; DOS退出函数
    int 21h           ; 中断调用
main endp

; 乘法子程序
multiply proc
    mov ax, num1      ; 将第一个数加载到AX
    mul num2          ; AX * num2 -> DX:AX
    mov result_low, ax  ; 将低16位存储到结果变量
    mov result_high, dx ; 将高16位存储到结果变量
    ret               ; 返回主程序
multiply endp

; 打印十六进制子程序
print_hex proc
    mov cx, 4         ; 循环次数（每个WORD有4个十六进制数字）
print_loop:
    rol word ptr [si], 4 ; 左旋4位以便逐个取出最高四位
    mov al, [si]      ; 取出当前字节
    and al, 0Fh       ; 取最低四位
    add al, '0'       ; 转换为ASCII码
    cmp al, '9'
    jbe not_alpha     ; 如果小于等于'9'则跳过
    add al, 7         ; 否则转换为'A'-'F'
not_alpha:
    mov dl, al        ; 准备显示字符
    mov ah, 02h       ; DOS显示字符函数
    int 21h           ; 中断调用
    loop print_loop   ; 继续循环
    ret               ; 返回主程序
print_hex endp

end main



