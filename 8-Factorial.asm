
; 数据段定义
DATA SEGMENT
CURRENT DB 1
NEXT DB 2
RESULT DW 0
BUFFER DB '0000,$'    
DATA ENDS
TMP DW 0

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
    
    MOV CX,0C7H
    OUTER_LOOP:
        PUSH CX
        ;计算当前循环的结构
        MOV AH,CURRENT
        MOV AL,NEXT
        MUL AH ;AH*AL = AX
        ADD RESULT,AX
        MOV AX,RESULT
        MOV TMP,AX
        ;增加到下一位
        INC CURRENT
        INC NEXT
        ;按字节转换为ASCII
        LEA DI,[BUFFER]
        ADD DI,3
        MOV BL,10H 
        MOV CX,0004H
            BIT_LOOP:
            MOV AX,TMP
            DIV BL;AX/BL = AL...AH
            MOV DL,AH
            XOR AH,AH
            MOV TMP,AX
            ADD DL,'0'
            CMP DL,'9'
            JBE SKIP1
            ADD DL,'A'-'0'
            SUB DL,0AH
            SKIP1:
            ;存入缓冲区
            MOV BYTE PTR [DI],DL
            DEC DI
            LOOP BIT_LOOP
            ;打印缓冲区
            LEA DX,[BUFFER]
            MOV AH,09H
            INT 21H
            POP CX
    LOOP OUTER_LOOP
    MAIN ENDP
    

CODE ENDS

END MAIN