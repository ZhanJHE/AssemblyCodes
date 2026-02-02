.MODEL SMALL
.STACK 100H

.DATA
    promptX  DB  'Enter base (X): $'
    promptN  DB  0DH, 0AH, 'Enter exponent (n): $'
    resultMsg DB 0DH, 0AH, 'X^n = $'
    bufferX  DB  7, 0, 7 DUP('$')
    bufferN  DB  7, 0, 7 DUP('$')
    base     DW  ?
    exponent DW  ?
    res_low  DW  ?
    res_high DW  ?

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    XOR BP, BP              ; 初始化BP
    
    ; 输入基数X
    LEA DX, promptX
    CALL PRINT_STR
    LEA DX, bufferX
    CALL READ_STR
    LEA SI, bufferX + 2
    MOV CL, bufferX + 1
    CALL ATOI
    MOV base, AX
    
    ; 输入指数n
    LEA DX, promptN
    CALL PRINT_STR
    LEA DX, bufferN
    CALL READ_STR
    LEA SI, bufferN + 2
    MOV CL, bufferN + 1
    CALL ATOI
    MOV exponent, AX
    
    ; 调用指数函数
    MOV AX, base
    MOV CX, exponent
    CALL POWER
    
    ; 显示结果
    LEA DX, resultMsg
    CALL PRINT_STR
    MOV DX, res_high
    MOV AX, res_low
    CALL PRINT_NUM
    
    ; 程序结束
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; 递归指数函数
POWER PROC
    CMP CX, 0
    JNE RECURSE
    MOV res_low, 1
    MOV res_high, 0
    RET

RECURSE:
    PUSH AX
    PUSH CX
    DEC CX
    CALL POWER
    POP CX
    POP BX
    
    MOV AX, res_low
    MUL BX
    MOV SI, AX
    MOV DI, DX
    
    MOV AX, res_high
    MUL BX
    ADD AX, DI
    ADC DX, 0
    
    MOV res_low, SI
    MOV res_high, AX
    RET
POWER ENDP

; 打印字符串
PRINT_STR PROC
    PUSH AX
    MOV AH, 9
    INT 21H
    POP AX
    RET
PRINT_STR ENDP

; 读取字符串
READ_STR PROC
    PUSH AX
    MOV AH, 0AH
    INT 21H
    POP AX
    RET
READ_STR ENDP

; 字符串转整数
ATOI PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    
    XOR AX, AX
    MOV BX, 10
    JCXZ ATOI_END
    MOV CH, 0
    
ATOI_LOOP:
    MOV DL, [SI]
    INC SI
    CMP DL, '0'
    JB ATOI_NEXT
    CMP DL, '9'
    JA ATOI_NEXT
    SUB DL, '0'
    PUSH DX
    MUL BX
    POP DX
    ADD AX, DX
ATOI_NEXT:
    LOOP ATOI_LOOP
    
ATOI_END:
    POP SI
    POP DX
    POP CX
    POP BX
    RET
ATOI ENDP

; 32位无符号整数输出（十进制）
PRINT_NUM PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    
    ; 检查是否为0
    MOV CX, AX
    OR CX, DX
    JNZ NOT_ZERO
    MOV DL, '0'
    MOV AH, 2
    INT 21H
    JMP PRINT_END
    
NOT_ZERO:
    XOR BP, BP          ; 使用BP作为计数器
    
    ; 保存原始值
    MOV SI, AX          ; 低16位
    MOV DI, DX          ; 高16位
    
DIGIT_LOOP:
    ; 设置除数10
    MOV CX, 10
    
    ; 先除高16位
    MOV AX, DI          ; 高16位
    XOR DX, DX
    DIV CX              ; AX=商(高), DX=余数
    MOV DI, AX          ; 保存新商高
    
    ; 再除低16位（结合高位的余数）
    MOV AX, SI          ; 低16位
    ; DX已为高16位除后的余数
    DIV CX              ; AX=商(低), DX=余数(0-9)
    MOV SI, AX          ; 保存新商低
    
    ; 保存余数
    ADD DL, '0'         ; 转换为ASCII
    PUSH DX
    INC BP              ; 计数器增加
    
    ; 检查商是否为0
    MOV AX, DI
    OR AX, SI
    JNZ DIGIT_LOOP
    
    ; 输出数字
    MOV CX, BP
PRINT_DIGITS:
    POP DX
    MOV AH, 2
    INT 21H
    LOOP PRINT_DIGITS

PRINT_END:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    RET
PRINT_NUM ENDP

END MAIN