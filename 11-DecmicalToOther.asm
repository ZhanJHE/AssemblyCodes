.MODEL SMALL
.STACK 100H

.DATA
    msg1    DB  'Enter a decimal number: $'
    msg2    DB  0DH,0AH,'Enter P (2, 8, or 16): $'
    msg3    DB  0DH,0AH,'The result is: $'
    buffer1 DB  7, 0, 7 DUP('$')      ; 缓冲区1存储十进制数字符串 (最大6位数)
    buffer2 DB  3, 0, 3 DUP('$')      ; 缓冲区2存储进制P (最大2位数)
    result  DB  17 DUP('$')           ; 结果缓冲区 (二进制最多16位 + 结束符)
    num     DW  0                     ; 转换后的十进制数
    base    DW  0                     ; 进制P
    CRLF    DB  0DH,0AH,'$'           

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    
    ; 提示输入十进制数
    LEA DX, msg1
    CALL PRINT_STR
    
    ; 读取十进制数字符串
    LEA DX, buffer1
    CALL READ_STR
    
    ; 转换十进制字符串为数字
    LEA SI, buffer1 + 2          ; 指向输入字符串
    MOV CL, buffer1 + 1           ; 字符串长度
    CALL ATOI                    ; AX = 转换后的数字
    MOV num, AX
    
    ; 提示输入进制P
    LEA DX, msg2
    CALL PRINT_STR
    
    ; 读取进制P字符串
    LEA DX, buffer2
    CALL READ_STR
    
    ; 转换进制字符串为数字
    LEA SI, buffer2 + 2          ; 指向进制字符串
    MOV CL, buffer2 + 1           ; 字符串长度
    CALL ATOI                    ; AX = 进制值
    MOV base, AX
    
    ; 转换十进制数为P进制字符串
    MOV AX, num                  ; 待转换数字
    MOV BL, BYTE PTR base        ; 目标进制
    LEA DI, result               ; 结果缓冲区
    CALL ITOA_P
    
    ; 显示结果
    LEA DX, msg3
    CALL PRINT_STR
    LEA DX, result
    CALL PRINT_STR
    
    ; 程序结束
    MOV AH, 4CH
    INT 21H
MAIN ENDP

;打印字符串
;输入
PRINT_STR PROC
    PUSH AX
    MOV AH, 9
    INT 21H
    POP AX
    RET
PRINT_STR ENDP

;读取字符串 (使用0AH功能)
;DX
READ_STR PROC
    PUSH AX
    MOV AH, 0AH
    INT 21H
    POP AX
    RET
READ_STR ENDP

; 子程序：字符串转整数 (ATOI)
; 输入：SI = 字符串地址, CL = 字符串长度
; 输出：AX = 转换后的数字
ATOI PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    
    XOR AX, AX           ; 清空AX
    XOR BH, BH           ; 清除高位
    MOV BL, 10           ; 进制10
    JCXZ ATOI_DONE       ; 如果长度为0，跳过
    
    MOV CH, 0            ; CX = CL (长度)
    ATOI_LOOP:
        MOV DL, [SI]     ; 获取字符
        INC SI
        CMP DL, '0'
        JB  ATOI_NEXT     ; 跳过无效字符
        CMP DL, '9'
        JA  ATOI_NEXT
        
        SUB DL, '0'       ; ASCII转数字
        PUSH DX           ; 保存数字
        MUL BX            ; AX = AX * 10
        POP DX
        ADD AX, DX        ; 加上当前位
    ATOI_NEXT:
        LOOP ATOI_LOOP   ; 下一字符
    
    ATOI_DONE:
    POP SI
    POP DX
    POP CX
    POP BX
    RET
ATOI ENDP

; 子程序：整数转指定进制字符串 (ITOA_P)
; 输入：AX = 数字, BL = 进制, DI = 结果缓冲区地址
ITOA_P PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    
    XOR CX, CX           ; 字符计数器清零
    MOV SI, DI           ; 保存缓冲区起始位置
    XOR BH, BH           ; 清除高位 (BX = BL)
    MOV DX, 0            ; 高位清零
    
    ; 处理0的情况
    CMP AX, 0
    JNE ITOA_LOOP
    MOV BYTE PTR [DI], '0'
    INC DI
    JMP ITOA_END
    
    ITOA_LOOP:
        CMP AX, 0         ; 商是否为0？
        JE ITOA_POP        ; 是，开始弹出字符
        DIV BX            ; AX / BX -> 商在AX，余数在DX
        PUSH DX           ; 保存余数
        INC CX            ; 计数加1
        XOR DX, DX        ; 清零DX准备下一次除法
        JMP ITOA_LOOP
    
    ITOA_POP:
        POP DX            ; 取出余数
        CMP DL, 10
        JB  DIGIT         ; <10 则跳转
        ADD DL, 'A'-10    ; 转换为A-F
        JMP STORE
    DIGIT:
        ADD DL, '0'       ; 转换为0-9
    STORE:
        MOV [DI], DL      ; 存储字符
        INC DI
        LOOP ITOA_POP      ; 弹出所有字符
    
    ITOA_END:
    MOV BYTE PTR [DI], '$' ; 字符串结束符
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
ITOA_P ENDP

END MAIN