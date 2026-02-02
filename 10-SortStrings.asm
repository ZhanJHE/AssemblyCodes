
; 数据段定义
DATA SEGMENT
    PROMPT DB 'INPUT STRING:',0AH,0DH,'$'  
    LENGTH DB 3
    BUFFER DB 50 DUP('$')
    
    CRLF   DB 0DH,0AH,'$' 
    ERROR_PROMPT DB 0DH,0AH,'WRONG INPUT ERROR',0DH,0AH,'$'
    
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
    ;GET BUFFER&LENGTH
    LEA DX,[BUFFER]
    MOV AH,0AH
    INT 21H
    LEA DI,[BUFFER]
    ADD DI,1
    MOV AL,[DI]
    MOV LENGTH,AL
    
    ;BUBBLE SORT
    XOR CX,CX
    MOV CL,LENGTH
    DEC CL
    OUTER_LOOP:
        PUSH CX
        LEA DI,[BUFFER]
        LEA SI,[BUFFER]
        ADD SI,2
        ADD DI,3
        INNER_LOOP:
            MOV AL,[SI]
            CMP AL,[DI]
            JAE SKIP2
            MOV BL,[DI]
            MOV [DI],AL
            MOV [SI],BL
            SKIP2:
            INC SI
            INC DI
            LOOP INNER_LOOP
        POP CX
    LOOP OUTER_LOOP
    ;CRLF
    LEA DI,[CRLF]
    MOV DX,DI
    MOV AH,09H
    INT 21H                                
    ;PRINT
    LEA DI,[BUFFER]
    MOV DX,DI
    ADD DX,2
    MOV AH,09H
    INT 21H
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