
; 数据段定义
DATA SEGMENT
    STRING DB '1a2B3d23cKKLm0','$'
    NUMBER DB 10 DUP('$')  
    LCHAR DB 10 DUP('$')
    BCHAR DB 10 DUP('$')
    OTHER DB 10 DUP('$')
    L_PTR DB 0
    B_PTR DB 0
    O_PTR DB 0
    N_PTR DB 0  
DATA ENDS             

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
    ;分支判断
    LEA DI,[STRING]
    BEGIN:
    XOR CX,CX
    XOR BX,BX 
    XOR AX,AX
    MOV AL,[DI]
    INC DI
    CMP AL,'$'
    JE CLOSE
    CMP AL,'0'
    JB PUSH_OTHER
    CMP AL,'9'
    JBE PUSH_NUMBER
    CMP AL,'A'
    JB PUSH_OTHER
    CMP AL,'Z'
    JBE PUSH_BCHAR
    CMP AL,'a'
    JB PUSH_OTHER
    CMP AL,'z'
    JBE PUSH_LCHAR 
    JMP PUSH_OTHER
    
    CLOSE:
    ; 返回 DOS (POP IP AND POP CS)        
    MOV AH,4CH
    INT 21H
    ;各个分支实现
    PUSH_OTHER:
        XOR BX,BX
        MOV BL,O_PTR
        INC O_PTR
        LEA SI,[OTHER] 
        MOV [SI+BX],AL
        JMP BEGIN 
    PUSH_BCHAR: 
        XOR BX,BX
        MOV BL,B_PTR
        INC B_PTR
        LEA SI,[BCHAR]
        MOV [SI+BX],AL
        JMP BEGIN 
    PUSH_LCHAR:
        XOR BX,BX
        MOV BL,L_PTR
        INC L_PTR
        LEA SI,[LCHAR]
        
        MOV [SI+BX],AL
        JMP BEGIN 
    PUSH_NUMBER:
        XOR BX,BX
        MOV BL,N_PTR
        INC N_PTR        
        LEA SI,[NUMBER]
        MOV [SI+BX],AL
        JMP BEGIN    
    MAIN ENDP

    
    

CODE ENDS

END MAIN