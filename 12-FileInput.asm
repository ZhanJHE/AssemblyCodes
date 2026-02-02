STACK SEGMENT PARA STACK 'STACK'
    DB 256 DUP(0)   ; 定义256字节的堆栈空间
STACK ENDS

DATA SEGMENT PARA PUBLIC 'DATA'
    ; 提示信息
    PROMPT_MSG DB 'INPUT FILENAME(EMUINPUT): $'
    CONTINUE_MSG DB 'PRESS SPACE CONTINUE$'
    ERROR_OPEN_MSG DB 'ERR:FAILOPEN$'
    ERROR_READ_MSG DB 'ERR:FAILREAD!$'
    END_OF_FILE_MSG DB 'FILE CLOSE!$'
    
    ; 输入缓冲区
    FILENAME DB 20 DUP(0)  ; 存储文件名
    BUFFER DB 256 DUP(0)   ; 文件读取缓冲区
    FILE_HANDLE DW ?        ; 文件句柄
    
    ; 其他变量
    CRLF DB 0DH, 0AH, '$'  ; 换行符
DATA ENDS

CODE SEGMENT PARA PUBLIC 'CODE'
    ASSUME CS:CODE, DS:DATA, SS:STACK

MAIN PROC FAR
    ; 初始化数据段
    MOV AX, DATA
    MOV DS, AX
    
    ; 显示提示信息
    CALL DISPLAY_PROMPT
    
    ; 获取文件名
    CALL GET_FILENAME
    
    ; 打开文件
    CALL OPEN_FILE
    JC OPEN_ERROR
    
    ; 读取并显示文件内容
    CALL DISPLAY_FILE
    
    ; 关闭文件
    MOV AH, 3EH
    MOV BX, FILE_HANDLE
    INT 21H
    
    ; 显示结束信息
    LEA DX, END_OF_FILE_MSG
    MOV AH, 09H
    INT 21H
    
    ; 程序结束
    MOV AH, 4CH
    INT 21H
    
OPEN_ERROR:
    ; 显示打开文件错误信息
    LEA DX, ERROR_OPEN_MSG
    MOV AH, 09H
    INT 21H
    
    ; 程序结束
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; 显示提示信息
DISPLAY_PROMPT PROC NEAR
    LEA DX, PROMPT_MSG
    MOV AH, 09H
    INT 21H
    RET
DISPLAY_PROMPT ENDP

; 获取文件名
GET_FILENAME PROC NEAR
    MOV CX, 20          ; 最大字符数
    LEA DI, FILENAME    ; 目标地址
    
GET_CHAR:
    MOV AH, 01H         ; 读取一个字符
    INT 21H
    
    CMP AL, 0DH         ; 检查是否回车
    JE END_INPUT
    
    MOV [DI], AL        ; 存储字符
    INC DI
    LOOP GET_CHAR
    
END_INPUT:
    MOV BYTE PTR [DI], 0 ; 添加字符串结束符
    RET
GET_FILENAME ENDP

; 打开文件
OPEN_FILE PROC NEAR
    LEA DX, FILENAME
    MOV AH, 3DH         ; 打开文件功能
    MOV AL, 0           ; 只读模式
    INT 21H
    MOV FILE_HANDLE, AX ; 保存文件句柄
    RET
OPEN_FILE ENDP

; 显示文件内容
DISPLAY_FILE PROC NEAR
    
READ_LINE:
    
    ; 读取一行
    MOV AH, 3FH         ; 读取文件功能
    MOV BX, FILE_HANDLE
    MOV CX, 1           ; 每次读取1个字符
    LEA DX, BUFFER
    INT 21H
    JC READ_ERROR       ; 如果出错
    
    CMP AX, 0           ; 检查是否到达文件末尾
    JE END_OF_FILE
    
    ; 显示字符
    MOV DL, [BUFFER]
    MOV AH, 02H
    INT 21H
    
    ; 检查是否是换行符
    CMP BYTE PTR [BUFFER], 0DH ; 回车
    JE PAUSE_LINE
    
    ;CMP BYTE PTR [BUFFER], 0AH ; 换行
    ;JE PAUSE_LINE
    
    JMP READ_LINE       ; 继续读取
    
PAUSE_LINE:
    ; 显示换行
    LEA DX, CRLF
    MOV AH, 09H
    INT 21H
    
    ; 显示继续提示
    LEA DX, CONTINUE_MSG
    MOV AH, 09H
    INT 21H
    
    ; 等待空格键
WAIT_SPACE:
    MOV AH, 01H         ; 读取键盘输入
    INT 21H
    
    CMP AL, ' '         ; 检查是否是空格
    JNE WAIT_SPACE
    
    ; 显示换行
    LEA DX, CRLF
    MOV AH, 09H
    INT 21H
    
    JMP READ_LINE       ; 继续读取下一行
    
READ_ERROR:
    ; 显示读取错误信息
    LEA DX, ERROR_READ_MSG
    MOV AH, 09H
    INT 21H
    
    ; 关闭文件
    MOV AH, 3EH
    MOV BX, FILE_HANDLE
    INT 21H
    
    ; 退出程序
    MOV AH, 4CH
    INT 21H
    
END_OF_FILE:
    RET
DISPLAY_FILE ENDP

CODE ENDS
END MAIN