; 数据段定义
DATA SEGMENT
    PROMPT DB 'SCAN ASCII CHAR',0DH,0AH,'$'
    SCAN DB 0  ;2BYTE
    SCAN_ASCII DB 10 DUP('$') ;3BYTE
    ASCII DB 0
    CHAR DB '$$' 
    ASCII_ASCII DB 10 DUP('$')
    CRLF   DB 0DH,0AH,'$' 
    ERROR_PROMPT DB 0AH,0DH,'WRONG INPUT ERROR',0AH,0DH,'$'
    SPACE DB '   $'
    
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
    
    ;INPUT
    MOV AH,00H
    INT 16H;AL:ASCII AH:SCAN
    MOV CHAR,AL
    MOV SCAN,AH
    
    ;->ASCII(DEC)
    LEA SI,[ASCII_ASCII]
    ADD SI,2
    XOR AX,AX
    MOV AL,CHAR
    MOV BL,0AH
    DIV BL;AX/BL=AL...AH   
    ADD AH,'0'
    MOV [SI],AH
    DEC SI
    XOR AH,AH
    DIV BL;AX/BL=AL...AH
    ADD AH,'0'
    MOV [SI],AH
    DEC SI
    XOR AH,AH
    DIV BL;AX/BL=AL...AH
    ADD AH,'0'
    MOV [SI],AH
    
    ;->SCAN(HEX)
    LEA SI,[SCAN_ASCII]
    INC SI
    XOR AX,AX
    MOV BX,10H
    MOV AL,SCAN
    MOV CX,02H
    DIV_LOOP:
        DIV BL;AX/BL=AL...AH
        CMP AH,09H
        JBE TO_NUM
        JA TO_LETTER
        
        TO_NUM:
        ADD AH,'0'
        JMP TO_OK
        
        TO_LETTER:
        ADD AH,'A'-0AH
        JMP TO_OK
        
        TO_OK:
        MOV [SI],AH
        DEC SI
        XOR AH,AH
     LOOP DIV_LOOP
     
     ;PROMPT
     LEA DX,[PROMPT]
     MOV AH,09H
     INT 21H
     ;PRINT_SCAN
     LEA DX,[SCAN_ASCII]
     MOV AH,09H
     INT 21H
     ;PRINT_SPACE
     LEA DX,[SPACE]
     MOV AH,09H
     INT 21H
     ;PRINT_ASCII
     LEA DX,[ASCII_ASCII]
     MOV AH,09H
     INT 21H
     ;PRINT_SPACE
     LEA DX,[SPACE]
     MOV AH,09H
     INT 21H
     ;PRINT_CHAR
     LEA DX,[CHAR]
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