
; 数据段定义
DATA SEGMENT
LENGTH1 DW 0
LENGTH2 DW 0
MAX_LENGTH DW 0
STRING1 DB 30 DUP('$')
STRING2 DB 30 DUP('$')
PROMPT DB 0DH,0AH,'PLEASE INPUT:',0DH,0AH,'$' 
ENTER DB 0DH,0AH,'$'  
DATA ENDS             
SPACES DB 0
;-------------------------------------
; 堆栈段定义
STACK SEGMENT STACK 
    DB 100H DUP(0)  ; 256 字节的堆栈空间
STACK ENDS

EXTRADATA SEGMENT
    EDATA DB 100 DUP(0)
EXTRADATA ENDS

;--------------------------------------
; 代码段定义
CODE SEGMENT
    MAIN PROC 

    ; 设置段寄存器
    ASSUME CS:CODE, DS:DATA, SS:STACK, ES:EXTRADATA
    ; 初始化数据段寄存器 DS
    MOV AX, DATA      
    MOV DS, AX       
    ; 初始化堆栈段寄存器 SS 和 SP
    MOV AX, STACK     
    MOV SS, AX      
    MOV SP, 100H      
    ; 初始化额外数据段寄存器
    MOV AX,EXTRADATA
    MOV ES,AX 
    ;START
    ;PROMPT
    LEA DX,[PROMPT]
    MOV AH,09H
    INT 21H
    ;GET
    LEA DX,[STRING1]
    MOV AH,0AH
    INT 21H
    ;PROMPT
    LEA DX,[PROMPT]
    MOV AH,09H
    INT 21H
    ;GET
    LEA DX,[STRING2]
    MOV AH,0AH
    INT 21H
    ;计算最大长度并取短的字符串在SI，长的在DI
    XOR AX,AX
    MOV AL,[STRING1+1]
    MOV LENGTH1,AX
    MOV AL,[STRING2+1]
    MOV LENGTH2,AX
    CMP LENGTH1,AX
    LEA SI,[STRING1+2]
    LEA DI,[STRING2+2]
    JB SKIP1
    JE PRINT
    MOV AX,LENGTH1
    XCHG SI,DI
    SKIP1:
    MOV MAX_LENGTH,AX
    ;PRINT 0DH 0AH
    LEA DX,[ENTER]
    MOV AH,09H
    INT 21H
    ;打印空格补齐
    XOR AX,AX
    XOR BX,BX
    MOV AX,LENGTH1
    MOV BX,LENGTH2
    CMP AX,BX 
    JA SKIP2
    XCHG AX,BX
    SKIP2:   
    SUB AX,BX
    MOV CX,AX
    MOV DL,' '
    MOV AH,02H 
    SPACE_LOOP: 
    INT 21H
    LOOP SPACE_LOOP
    ;PRINT SHORT 
    MOV DX,SI
    MOV AH,09H
    INT 21H 
    PRINT:
    ;PRINT 0DH 0AH
    LEA DX,[ENTER]
    MOV AH,09H
    INT 21H
    ;PRINT SHORT 
    MOV DX,DI
    MOV AH,09H
    INT 21H
    ;RETURN
    MOV AH,4CH
    INT 21H
    MAIN ENDP
    
CODE ENDS

END MAIN