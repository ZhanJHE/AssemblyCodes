
; 数据段定义
DATA SEGMENT
    
    STRING DB '12345ABCDE$'
    POSITION DW 5
    INSERT DB 'ZHAN$'
    BUFFER DB 50 DUP('$')
    
    CRLF   DB 0DH,0AH,'$' 
    ERROR_PROMPT DB 0AH,0DH,'WRONG INPUT ERROR',0AH,0DH,'$'
    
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
    
    
    LEA DI,[BUFFER]
    
    ;转移插入前原字符
    LEA SI,[STRING]
    MOV CX,POSITION
    LOOP1:
        MOV AL,[SI]
        MOV [DI],AL
        INC DI
        INC SI
    LOOP LOOP1
    ;转移插入的字符
    LEA SI,[INSERT]
    LOOP2:
        MOV AL,[SI]
        CMP AL,'$'
        JE OK_LOOP2
        MOV [DI],AL
        INC DI
        INC SI
        JMP LOOP2
    OK_LOOP2:
    ;转移插入后原字符
    LEA SI,[STRING]
    ADD SI,POSITION
    LOOP3:
        MOV AL,[SI]
        MOV [DI],AL
        INC DI
        INC SI
        CMP AL,'$'
        JE OK_LOOP3
        JMP LOOP3
    OK_LOOP3:
                                  
                                    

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