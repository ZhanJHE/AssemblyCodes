
; 数据段定义
DATA SEGMENT
    BUF1 DW 8005H;  -5
    BUF2 DW 0000H;FFFAH  ; 符号位不变，其他位按位取反
    BUF3 DW 0000H;FFFBH  ; 反码 + 1
DATA ENDS             

;-------------------------------------
; 堆栈段定义
STACK SEGMENT STACK 
    DB 100H DUP(0)  ; 256 字节的堆栈空间
STACK ENDS



;--------------------------------------
; 代码段定义
CODE SEGMENT
    MAIN PROC 

    ; 设置段寄存器
    ASSUME CS:CODE, DS:DATA, SS:STACK
    
    ; 初始化数据段寄存器 DS
    MOV AX, DATA      
    MOV DS, AX       
    ; 初始化堆栈段寄存器 SS 和 SP
    MOV AX, STACK     
    MOV SS, AX      
    MOV SP, 100H      
    
    MOV AX,BUF1 ;1000...0101
    TEST AX,0FFFFH 
    JNS SKIP_CONVERT
    NOT AX   ;0111...1010
    OR AX,8000H ;1111...1010
    MOV BX,1
    ADD BX,AX ;1111...1011
    MOV BUF2,AX
    MOV BUF3,BX  
    ; 返回 DOS (POP IP AND POP CS)        
    MOV AH,4CH
    INT 21H
    SKIP_CONVERT:
    MOV BUF2,AX
    MOV BUF3,AX
    
    
  
                               
                                    

    ; 返回 DOS (POP IP AND POP CS)        
    MOV AH,4CH
    INT 21H

    MAIN ENDP

    
    

CODE ENDS

END MAIN