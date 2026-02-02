;DATA-------------------------------------
DATA SEGMENT
    PROMPT_TITLE DB 0DH,0AH,0DH,0AH,0DH,0AH,'    ----------------------TYPING GAME----------------------',0DH,0AH,0DH,0AH,'    PRESSING KEYBORAD TO CONTINNUE........',0DH,0AH,'    PRESS ESC TO RETURN$'
    ESC_PROMPT DB 0DH,0AH,'    GAME EXIT$'
    BEGIN_MIN DB 0;(BCD)
    BEGIN_SECOND DB 0;(BCD)
    BEGIN_MSEC DB 0;(BCD)
    END_MIN DB 0;(BCD)
    END_SECOND DB 0;(BCD)
    END_MSEC DB 0;(BCD)
    FILENAME DB 'EMU.txt',00H
    WORD DB 256H DUP('$')
    ROW DB 00H
    COLUMN DB 00H
    TMP DW 0000H
    TIME DW 0000H
    GRADE DW 0000H
    PROMPT_TIME DB 'USED TIME IS :$'
    PROMPT_GRADE DB 'GRADE IS :$'
    PROMPT_MISTAKE DB 'MISTAKE IS :$'
    MISTAKE DW 0000H
    
    ESCTIP DB 'YOU CAN PRESS ESC TO EXIT......$'
    ;DEFAULT
    CRLF   DB 0DH,0AH,'$' 
    ERROR_PROMPT DB 0AH,0DH,'    WRONG INPUT ERROR',0AH,0DH,'$'
    SPACE DB '   $'
DATA ENDS             

;STACK-------------------------------------
STACK SEGMENT STACK 
    DB 100H DUP(0)  ;256BYTE
STACK ENDS

;EXTRA DATA--------------------------------
EXTRADATA SEGMENT
    DB 100 DUP(0)
EXTRADATA ENDS

;CODE--------------------------------------
CODE SEGMENT
    MAIN PROC 

    ;Initialization
    ASSUME CS:CODE, DS:DATA, SS:STACK, ES:EXTRADATA
    ;DS
    MOV AX, DATA      
    MOV DS, AX       
    ;SS AND SP
    MOV AX, STACK     
    MOV SS, AX      
    MOV SP, 100H      
    ;ES
    MOV AX,EXTRADATA
    MOV ES,AX 
    
    CALL PRINT_BACKGROUND
    
    ;显示标题界面
    LEA DX,[PROMPT_TITLE]
    MOV AH,09H
    INT 21H
    
    ;获取输入字符
    MOV AH,00H
    INT 16H
    CMP AL,1BH;ESC
    JE ESC_GAME
    
    ;刷新显示
    CALL PRINT_BACKGROUND
    
    ;打开并读取数据
    CALL OPENREADFILE
    
    
    ;显示单数列的文本
    CALL PRINT_S_ROW 
    
    CALL START_GAME
    
    CALL COUNT_GRADE
    
    CALL PRINT_GRADE
    ;RETURN     
    MOV AH,4CH
    INT 21H

    MAIN ENDP

;________________________________________
PRINT_BACKGROUND PROC
    ;绘制边框
    MOV AH, 06H    ; 功能号：向上滚动窗口
    MOV AL, 00H    ; 滚动行数：0，意味着清除屏幕
    MOV BH, 30H    ; 属性：蓝色背景（没有设置前景色，默认使用当前前景色）
    MOV CH, 00H    ; 左上角行号
    MOV CL, 00H    ; 左上角列号
    MOV DH, 18H    ; 右下角行号
    MOV DL, 4FH    ; 右下角列号
    INT 10H        ; 调用BIOS视频服务
    
    MOV AH, 06H    ; 功能号：向上滚动窗口
    MOV AL, 00H    ; 滚动行数：0，意味着清除屏幕
    MOV BH, 20H    ; 属性：绿色背景
    MOV CH, 06H    ; 左上角行号
    MOV CL, 16H    ; 左上角列号
    MOV DH, 14H    ; 右下角行号
    MOV DL, 40H    ; 右下角列号
    INT 10H        ; 调用BIOS视频服务
    RET  
PRINT_BACKGROUND ENDP

;__________________________________________________
OPENREADFILE PROC
    MOV AH,3DH
    MOV AL,00H
    LEA DX,[FILENAME]
    INT 21H;OPEN FILE
    MOV BX,AX
    
    LEA DX,[WORD]
    MOV AH,3FH
    MOV CX,0C4H
    INT 21H
    ;MOV CX,05H
    ;READ_LOOP:
        ;PUSH CX 
;        MOV AH,3FH
;        MOV CX,2FH;31
;        INT 21H
;        ADD DX,2FH
;        INC DX
;        POP CX
;    LOOP READ_LOOP
    RET
OPENREADFILE ENDP

;______________________________
PRINT_S_ROW PROC
    MOV AH,02H
    MOV BH,00H
    MOV DH,06H;ROW
    MOV DL,16H;COLUMN
    PUSH DX
    MOV CX,05H
    INT 10H 
    MOV TMP,00H
ROW_LOOP:
    ;打印一行
    LEA DX,[WORD]
    ADD DX,TMP
    MOV AH,09H
    INT 21H
    ;换到下一行
    MOV AH,02H
    MOV BH,00H
    POP DX;ROW,COLUMN
    ADD DH,2;ROW +2
    ADD TMP,1FH;下一行文本指针
    PUSH DX
    INT 10H
    LOOP ROW_LOOP
    POP DX 
            
    RET
PRINT_S_ROW ENDP

;-------------------------------------------
START_GAME PROC
    ;获取开始时间
    MOV AH,2CH
    INT 21H;CH HOUR CL MIN DH SEC DL %SEC                                
    MOV BEGIN_MIN,CL
    MOV BEGIN_SECOND,DH
    MOV BEGIN_MSEC,Dl
    ;准备地址变量
    LEA SI,[WORD]
    MOV ROW,00H
    ;移动光标到起点
    MOV AH,02H
    MOV BH,00H
    MOV DH,07H;ROW
    MOV DL,16H;COLUMN
    MOV COLUMN,16H
    INT 10H
    MOV CX,14H
GAME_LOOP:
    ;获取输入
    MOV AH,00H
    INT 16H
    
    ;对比输入
    CMP AL,[SI]
    
    MOV BH,00H
    MOV BL,12h;
    JE SKIP_RED
    MOV BL,14H;
    INC MISTAKE
SKIP_RED:
    INC SI
    ;回显
    MOV AH,09H
    MOV DL,AL
    MOV CX,01H
    INT 10H
    ;向右移动光标
    ADD COLUMN,01H
    MOV AH,02H
    MOV BH,00H
    MOV DH,07H
    ADD DH,ROW
    MOV DL,COLUMN
    INT 10H
    ;是否换行？
    MOV DL,[SI]
    CMP DL,'$'
    JNE SKIP_LE
    ;移动光标到起点
    MOV AH,02H
    MOV BH,00H
    MOV DH,07H;ROW
    ADD ROW,02H ;设置为08H可以快速调试，正常02H
    ADD DH,ROW
    MOV DL,16H;COLUMN
    INT 10H
    MOV COLUMN,16H
    INC SI
    SKIP_LE:
    ;是否结束？
    CMP ROW,0AH
    JB SKIP_RET
        ;获取结束时间
        MOV AH,2CH
        INT 21H;CH HOUR CL MIN DH SEC DL %SEC                                
        MOV END_MIN,CL
        MOV END_SECOND,DH
        MOV END_MSEC,Dl
            
       RET
    SKIP_RET:
    JMP GAME_LOOP
START_GAME ENDP

;------------------------------- 
COUNT_GRADE PROC
    ;计算用时（秒）
    XOR AX,AX
    XOR BX,BX
    MOV AL,END_MIN
    SUB AL,BEGIN_MIN
    MOV BL,3CH
    MUL BL;*60 ->AX
    MOV BL,END_SECOND
    ADD AX,BX
    MOV BL,BEGIN_SECOND
    ADD AX,BX
    MOV TIME,AX
    ;计算得分
    MOV BX,3FFFH
    SUB BX,AX
    SUB BX,MISTAKE
    MOV GRADE,BX
    RET
COUNT_GRADE ENDP

; =============================================
PRINT_GRADE PROC
    ;移动光标到指定位置
    MOV AH,02H
    MOV BH,00H
    MOV DH,12H;ROW
    MOV DL,16H;COLUMN
    INT 10H
    ;打印得分
    LEA DX,[PROMPT_GRADE]
    MOV AH,09H
    INT 21H
    MOV AX,GRADE
    CALL PRINT_AX_AS_DECIMAL
    ;移动光标到指定位置
    MOV AH,02H
    MOV BH,00H
    MOV DH,13H;ROW
    MOV DL,16H;COLUMN
    INT 10H
    ;打印用时（秒）
    LEA DX,[PROMPT_TIME]
    MOV AH,09H
    INT 21H
    MOV AX,TIME
    CALL PRINT_AX_AS_DECIMAL
    ;移动光标到指定位置
    MOV AH,02H
    MOV BH,00H
    MOV DH,14H;ROW
    MOV DL,16H;COLUMN
    INT 10H
    ;打印错误数
    LEA DX,[PROMPT_MISTAKE]
    MOV AH,09H
    INT 21H
    MOV AX,MISTAKE
    CALL PRINT_AX_AS_DECIMAL
    RET
        
PRINT_GRADE ENDP

;----------------------------------------------
PRINT_AX_AS_DECIMAL PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV CX, 0      ; 计数器（打印的数字位数）
    MOV BX, 10     ; 除数 10

    ; 处理 AX=0 
    CMP AX, 0
    JE PRINT_ZERO

DIVIDE_LOOP:
    XOR DX, DX     ; 清空 DX
    DIV BX         ; AX / 10 = （AX）...（DX）
    PUSH DX        ; 保存余数（最低位数字）
    INC CX         ; 数字位数 +1
    CMP AX, 0      ; 如果商=0，结束
    JE REVERSE_PRINT
    JMP DIVIDE_LOOP

PRINT_ZERO:
    MOV DL, '0'
    MOV AH, 02H
    INT 21H
    JMP END_PRINT

REVERSE_PRINT:
    ; 反向打印数字（从高位到低位）
PRINT_LOOP:
    POP DX         ; 取出数字（从高位到低位）
    ADD DL, '0'    ; 转换为 ASCII
    MOV AH, 02H
    INT 21H
    LOOP PRINT_LOOP

END_PRINT:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_AX_AS_DECIMAL ENDP

;----------------------------------------
ESC_GAME:
    LEA DX,[ESC_PROMPT]
    MOV AH,09H
    INT 21H
    MOV AH,4CH
    INT 21H
    
    ;ERROR
    LEA DX,[ERROR_PROMPT]
    MOV AH,09H
    INT 21H
    MOV AH,4CH
    INT 21H 

CODE ENDS

END MAIN