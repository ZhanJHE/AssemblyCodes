; 数据段定义
DATA SEGMENT
    SOURCE DB 1,2,7,2,3
    SIZE DW 5
    MAX DB 0
    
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
    
    XOR AX,AX
    LEA BX,[SOURCE]
    MOV CX,SIZE
    CIRCLE:
    CMP AL,[BX]
    JA SKIP_MOV
    MOV AL,[BX]
    SKIP_MOV:
    INC BX
    LOOP CIRCLE
    MOV MAX,AL
  
                               
                                    

    ; 返回 DOS (POP IP AND POP CS)        
    MOV AH,4CH
    INT 21H

    MAIN ENDP

    
    

CODE ENDS

END MAIN