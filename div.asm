
; 数据段定义
DATA SEGMENT
    SOURCE DB 100 DUP(0)
    DEST   DB 100 DUP('$')  ; 预留100字节并初始化为 '$'
DATA ENDS             

;-------------------------------------
; 堆栈段定义
STACK SEGMENT STACK
    DB 100H DUP(0)  ; 256 字节的堆栈空间
STACK ENDS

EXTRADATA SEGMENT 
    
EXTRADATA ENDS

;--------------------------------------
; 代码段定义
CODE SEGMENT
    MAIN PROC 

    ; 设置段寄存器
    ASSUME CS:CODET, DS:DATA, SS:STACK, ES:EXTRADATA
    ;
    MOV BL,254
    MOV CL,8
    MOV AL,BL
    MOV BL,CL
    XOR AH,AH
    DIV BL ;AX/BL = AL...AH
    MOV BL,2
    XOR AH,AH
    MUL BL ; BL*AL = AX
    MOV DX,AX
                                    
                                    
    
    ; 中断返回操作系统        
    MOV AH,4CH
    INT 21H

    MAIN ENDP

    
    

CODE ENDS

END MAIN