.MODEL SMALL
.STACK 100H

.DATA
    PROMPT1 DB 'Enter first string: $'
    PROMPT2 DB 'Enter second string: $'
    BUFFER1 DB 26, 0, 25 DUP('$')      ; 输入缓冲区1
    BUFFER2 DB 26, 0, 25 DUP('$')      ; 输入缓冲区2
    ALIGN1 DB 26 DUP(' ')              ; 对齐缓冲区1，初始为空格
    ALIGN2 DB 26 DUP(' ')              ; 对齐缓冲区2，初始为空格
    NEWLINE DB 0DH, 0AH, '$'           ; 换行符

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    ; 显示提示信息并输入第一个字符串
    LEA DX, PROMPT1
    MOV AH, 09H
    INT 21H

    LEA DX, BUFFER1
    MOV AH, 0AH
    INT 21H
    ; 换行
    LEA DX, NEWLINE                   ; 加载换行符地址
    MOV AH, 09H
    INT 21H
    
    ; 显示提示信息并输入第二个字符串
    LEA DX, PROMPT2
    MOV AH, 09H
    INT 21H

    LEA DX, BUFFER2
    MOV AH, 0AH
    INT 21H
    ; 换行
    LEA DX, NEWLINE                   ; 加载换行符地址
    MOV AH, 09H
    INT 21H
    ; 对齐第一个字符串
    LEA SI, BUFFER1 + 1               ; 指向实际长度
    MOV CL, [SI]                      ; 获取字符串长度
    MOV CH, 0                         ; 清空CH
    LEA DI, ALIGN1 + 25               ; 指向对齐缓冲区末尾
    SUB DI, CX                        ; 计算目标位置
    LEA SI, BUFFER1 + 2               ; 指向实际字符串内容
COPY1:
    MOV AL, [SI]                      ; 从输入缓冲区复制字符
    MOV [DI], AL                      ; 写入对齐缓冲区
    INC SI                            ; 移动到下一个字符
    INC DI                            ; 移动到下一个位置
    LOOP COPY1
    MOV BYTE PTR [ALIGN1 + 25], '$'   ; 确保字符串以 `$` 结束

    ; 对齐第二个字符串
    LEA SI, BUFFER2 + 1               ; 指向实际长度
    MOV CL, [SI]                      ; 获取字符串长度
    MOV CH, 0                         ; 清空CH
    LEA DI, ALIGN2 + 25               ; 指向对齐缓冲区末尾
    SUB DI, CX                        ; 计算目标位置
    LEA SI, BUFFER2 + 2               ; 指向实际字符串内容
COPY2:
    MOV AL, [SI]                      ; 从输入缓冲区复制字符
    MOV [DI], AL                      ; 写入对齐缓冲区
    INC SI                            ; 移动到下一个字符
    INC DI                            ; 移动到下一个位置
    LOOP COPY2
    MOV BYTE PTR [ALIGN2 + 25], '$'   ; 确保字符串以 `$` 结束

    ; 显示第一个对齐字符串
    LEA DX, ALIGN1                    ; 加载对齐缓冲区地址
    MOV AH, 09H
    INT 21H

    ; 换行
    LEA DX, NEWLINE                   ; 加载换行符地址
    MOV AH, 09H
    INT 21H

    ; 显示第二个对齐字符串
    LEA DX, ALIGN2                    ; 加载对齐缓冲区地址
    MOV AH, 09H
    INT 21H

    ; 结束程序
    MOV AH, 4CH
    INT 21H
MAIN ENDP
END MAIN