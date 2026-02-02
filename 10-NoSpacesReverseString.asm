
; 数据段定义
DATA SEGMENT
    ERROR_PROMPT DB 0AH,0DH,'WRONG INPUT ERROR',0AH,0DH,'$'
    BUFFER DB 60H,100 DUP('$')
    PLUS   DB 100 DUP('$') ;MAXSIZE:60H
    PROMPT DB 'INPUT STRING:',0DH,0AH,'$'
    LENGTH DW 0 
    CRLF   DB 0DH,0AH,'$'
DATA ENDS             

;-------------------------------------
; 堆栈段定义
STACK SEGMENT STACK 
    DB 100H DUP(0)  ; 256 字节的堆栈空间
STACK ENDS

EXTRADATA SEGMENT
    DB 100 DUP(0)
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
    
    ;PROMPT
    LEA DX,[PROMPT]
    MOV AH,09H
    INT 21H
    
    ;GET INPUT
    LEA DX,[BUFFER]
    MOV AH,0AH
    INT 21H
    
    ;GET LENGTH
    MOV DI,DX
    INC DI
    MOV AL,[DI]
    XOR AH,AH
    MOV LENGTH,AX
    
    ;CRLF
    LEA DX,[CRLF]
    MOV AH,09H
    INT 21H
    
    ;PRINT
    MOV CX,LENGTH
    LEA DI,[BUFFER]
    ADD DI,1
    ADD DI,LENGTH
    PRINT_LOOP:
        MOV DL,[DI]
        DEC DI
        CMP DL,' '
        JE SKIP1
        MOV AH,02H
        INT 21H
        SKIP1:
    LOOP PRINT_LOOP                               
                                    

    ; 返回 DOS (POP IP AND POP CS)        
    MOV AH,4CH
    INT 21H

    MAIN ENDP
    ;ERROR
    LEA DX,[ERROR_PROMPT]
    MOV AH,09H
    INT 21H
    MOV AH,4CH
    INT 21H

CODE ENDS

END MAIN