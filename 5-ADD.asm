
; 数据段定义
DATA SEGMENT
    A DB 10H,28H,39H ;
    B DB 30H,43H,90H ;
    SIZE DW 03H
    DEST DB 100 DUP(0) ;->40 6B C9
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
    ;初始化指向数据位置 
    LEA SI,[A]
    ADD SI,SIZE
    DEC SI
    LEA DI,[B]
    ADD DI,SIZE
    DEC DI 
    LEA BX,[DEST]
    ADD BX,SIZE
    DEC BX
    MOV CX,SIZE
    CALC_LOOP:
        ;计算
        MOV AH,[SI]
        MOV AL,[DI]
        ADC AH,AL
        MOV [BX],AH 
        ;换下个位置
        DEC SI
        DEC DI
        DEC BX
    LOOP CALC_LOOP
        
        
        
        
    
                                    
                                    

    ; 返回 DOS (POP IP AND POP CS)        
    MOV AH,4CH
    INT 21H

    MAIN ENDP

    
    

CODE ENDS

END MAIN