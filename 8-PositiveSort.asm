
; 数据段定义
DATA SEGMENT
    ERROR_PROMPT DB 0AH,0DH,'WRONG INPUT ERROR',0AH,0DH,'$'
    BUFFER DB 81H,83H,12H,34H,89H,0AFH,9DH,00H,56H,33H,11H
    PLUS   DB 20 DUP(0)  ; 预留100字节并初始化为 '$'
    SIZE DW 0BH
    NUM DW 0H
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
    
    ;初始化
    LEA DI,[BUFFER]
    LEA SI,[PLUS]
    
    ;取出正数到PLUS
    MOV CX,SIZE
    FATCH:
        XOR AX,AX 
        MOV AL,[DI]
        INC DI
        TEST AL,80H
        JS SKIP1
        CMP AL,0000H
        JE SKIP1
        MOV [SI],AL
        INC SI
        INC NUM
        SKIP1: 
    LOOP FATCH
        
    ;冒泡排序PLUS
    MOV CX,NUM
    DEC CX
    OUTER_LOOP:
        PUSH CX
        LEA SI,[PLUS]
        LEA DI,[PLUS]
        INC DI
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