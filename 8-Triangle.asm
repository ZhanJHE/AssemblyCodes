
; 数据段定义
DATA SEGMENT
    PROMPT DB 'INPUT N:(0~9,A~H)',0AH,0DH,'$'
    N DB 0
    OUTER_SPACES DB 0
    STARS DB 1
    ERR DB 'WRONG INPUT',0AH,0DH,'$'
    ENTER DB 0AH,0DH,'$'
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
    ;GET N IN AL
    MOV AH,00H
    INT 16H
    ;ASCII -> NUM
    CMP AL,'0'
    JB ERR_TABLE
    SUB AL,'0'
    CMP AL,09H
    JBE SKIP1:
    SUB AL,'A'-'0'
    ADD AL,0AH
    SKIP1:
    ;STORE
    MOV N,AL
    
    ;打印换行
        LEA DX,[ENTER]
        MOV AH,09H
        INT 21H
        POP CX
    ;PRINT
    MOV CL,N
    XOR CH,CH
    PER_ROW:
        PUSH CX
        ;打印外部空格
        MOV DL,' '
        PRINT_OUEER:    
            MOV AH,02H
            INT 21H
        LOOP PRINT_OUEER:
        ;打印*
        MOV DL,'*'
        MOV CL,STARS
        XOR CH,CH
        PRINT_INNER:
            MOV AH,02H
            INT 21H
        LOOP PRINT_INNER
        ADD STARS,2
        ;打印换行
        LEA DX,[ENTER]
        MOV AH,09H
        INT 21H
        POP CX
    LOOP PER_ROW
    
    
                               
                                    

    ; 返回 DOS (POP IP AND POP CS)        
    MOV AH,4CH
    INT 21H
    
    ERR_TABLE:
    LEA DX,[ERR]
    MOV AH,09H
    INT 21H
    MOV AH,4CH
    INT 21H
    MAIN ENDP

    
    

CODE ENDS

END MAIN