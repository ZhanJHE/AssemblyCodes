; 子程序：DEC_TO_BASE
; 功能：将十进制数转换为P(2/8/16)进制
; 入口参数：
;   AX - 十进制数
;   DL - 进制P(2/8/16)
; 出口参数：
;   SI - 指向存储结果的缓冲区
; 使用寄存器：
;   AX - 被除数
;   DX - 余数
;   CX - 计数器
.DATA
result db  '$$$$$$$$$$$$$$$$$'
.CODE
start:          
MOV AX, 20
MOV DL, 16
LEA SI, result
call DEC_TO_BASE
MOV AX, 4c00h
INT 21H
DEC_TO_BASE PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV  BL,DL
    MOV CX, 0       ; 结果计数器
    ;MOV BX, 10      ; 临时基数(用于转换)
    
CONVERT_LOOP:
    ;XOR DX, DX      ; 清空DX 
    MOV DL,BL 
    DIV DL          ; AX/DL -> 商在AL, 余数在AH
    MOV DL, AH
    MOV AH, 0
    MOV DH, 0 
    PUSH DX         ; 保存余数
    INC CX          ; 计数器加1
    CMP AX, 0       ; 商是否为0?
    JNE CONVERT_LOOP
    
PRINT_LOOP:
    POP DX          ; 取出余数
    ADD DL, '0'     ; 转换为ASCII
    CMP DL, '9'     ; 检查是否需要转为A-F
    JBE STORE_CHAR
    ADD DL, 7       ; A-F调整
    
STORE_CHAR:
    MOV [SI], DL    ; 存储字符
    INC SI          ; 下一个位置
    LOOP PRINT_LOOP
    
    ;MOV BYTE PTR [SI], 0  ; 字符串结束符
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DEC_TO_BASE ENDP