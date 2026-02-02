.MODEL SMALL       ;有错误
.STACK 100H

.DATA
    STRING DB 'aB1&!', '#'  ; 示例输入字符串
    NUM DB 25 DUP('$')              ; 数字字符存储区
    BCHAR DB 25 DUP('$')            ; 大写字母存储区
    LCHAR DB 25 DUP('$')            ; 小写字母存储区
    OTHER DB 25 DUP('$')            ; 其他字符存储区

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA SI, STRING                  ; SI指向输入字符串
    LEA DI, NUM                     ; DI指向NUM数组起始位置
    LEA BX, BCHAR                   ; BX指向BCHAR数组起始位置
    LEA DX, LCHAR                   ; DX指向LCHAR数组起始位置
    LEA CX, OTHER                   ; CX指向OTHER数组起始位置

NEXT_CHAR:
    LODSB                           ; 从SI指向的位置加载字符到AL，并递增SI
    CMP AL, '#'                     ; 检查是否到达结束符
    JE END_PROGRAM                  ; 如果是结束符，则结束程序

    CMP AL, '0'                     ; 判断是否为数字
    JB NOT_DIGIT
    CMP AL, '9'
    JA NOT_DIGIT
    STOSB                           ; 存储到NUM数组并递增DI
    JMP NEXT_CHAR

NOT_DIGIT:
    CMP AL, 'A'                     ; 判断是否为大写字母
    JB NOT_UPPER
    CMP AL, 'Z'
    JA NOT_UPPER
    XCHG BX, DI                     ; 交换BX和DI以便使用STOSB指令
    STOSB                           ; 存储到BCHAR数组并递增BX
    XCHG BX, DI                     ; 交换回来
    JMP NEXT_CHAR

NOT_UPPER:
    CMP AL, 'a'                     ; 判断是否为小写字母
    JB NOT_LOWER
    CMP AL, 'z'
    JA NOT_LOWER
    XCHG DX, DI                     ; 交换DX和DI以便使用STOSB指令
    STOSB                           ; 存储到LCHAR数组并递增DX
    XCHG DX, DI                     ; 交换回来
    JMP NEXT_CHAR

NOT_LOWER:
    XCHG CX, DI                     ; 交换CX和DI以便使用STOSB指令
    STOSB                           ; 存储到OTHER数组并递增CX
    XCHG CX, DI                     ; 交换回来
    JMP NEXT_CHAR

END_PROGRAM:
    MOV AH, 4CH
    INT 21H                         ; 结束程序
MAIN ENDP
END MAIN