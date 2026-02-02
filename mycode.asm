.model small
.stack 100h
.data
    ; 乘数 1 (3 字节)
    multiplier1 db 10h, 10h, 10h
    ; 乘数 2 (3 字节)
    multiplier2 db 10h, 10h, 10h
    ; 结果 (6 字节)
    result db 0, 0, 0, 0, 0, 0
    ; 消息字符串
    result_msg db 'Result: $' 
    ; 指定字节数
    size dw 3; \
    
    address dw 0
   
.code
main proc
    ; 初始化数据段寄存器
    mov ax, @data
    mov ds, ax

    ; 设置 SI 和 DI 指向乘数 CX存放字节数 BX指向结果 
    lea si,result
    mov bx,si
    lea si, multiplier1
    lea di, multiplier2
    mov cx,size
  
    ;调用多字节计算           
    CALL MULBYTECALC
    lea si,result
    mov cx,size
    add ax,ax 
    
    lea si,result
    mov cx,size
    add cx,cx
print_loop:

    call print_digit
    inc si  
    mov al ,[si]
    loop print_loop


    mov ah,4Ch
    int 21h
    
main endp

MULBYTECALC proc 
    push ax             ; 保存 AX
    push bx             ; 保存 BX
    push cx             ; 保存 CX
    push dx             ; 保存 DX
    push si             ; 保存 SI
    push di             ; 保存 DI
    
     
    mov dx,cx 
    lea bx,result
outer_loop: 
    push cx
    mov cx,dx
    inner_loop:
    ; 无符号乘法 AL * BL -> AX
    push bx 
    mov al,[si]
    mov bl,[di]
    mul bl 
    pop bx
    xchg al,ah
    add [bx],ax 
    inc bx
    inc di
    loop inner_loop
    pop cx
    sub bx,cx
    inc bx
    sub di,dx
    inc si
    loop outer_loop 
    pop di              ; 恢复 DI
    pop si              ; 恢复 SI
    pop dx              ; 恢复 DX
    pop cx              ; 恢复 CX
    pop bx              ; 恢复 BX
    pop ax              ; 恢复 AX
    ret
MULBYTECALC endp

print_digit proc
    push ax
    push dx

    add al, '0'         ; 转换为 ASCII 字符
    mov dl, al
    mov ah, 02h         ; DOS 打印字符功能
    int 21h

    pop dx
    pop ax
    ret
print_digit endp
