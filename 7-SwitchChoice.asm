; 0:48 A:65 a:97
; 数据段定义
DATA SEGMENT
    X DB 0
    Y DB 0
    PROMPT1 DB 0AH,0DH,'INPUT X&Y:',0AH,0DH,'$'
    PROMPT2 DB 0AH,0DH,'INPUT CHOICE:A/B/C/D:',0AH,0DH,'$'
    DEST   DB 100 DUP('$')  ; 预留100字节并初始化为 '$' 
    CHOICE DB 0  
    RESULT DW 10 DUP('$')
    PROMPT_ERR DB 0AH,0DH,'ERROR INPUT',0AH,0DH,'$'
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
    ; 打印输入提示1
    LEA DX,[PROMPT1]
    MOV AH,09H
    INT 21H
    ; 获取输入X,Y
    MOV AH,00H
    INT 16H
    MOV X,AL
    MOV AH,00H
    INT 16H
    MOV Y,AL
    ; 打印输入提示2
    LEA DX,[PROMPT2]
    MOV AH,09H
    INT 21H
    ; 获取选项A/B/C/D
    MOV AH,00H
    INT 16H
    MOV CHOICE,AL 
    ;ASCII-TO-DIGIT
    CMP X,'A'
    JAE LETTER_DO_X
    ;0~10   
    SUB X,'0'
    JMP SKIP_LETTER_X
    LETTER_DO_X:;A~F
    SUB X,'A'
    ADD X,0AH
    SKIP_LETTER_X:
    
    CMP Y,'A'
    JAE LETTER_DO_Y
    ;0~10   
    SUB Y,'0'
    JMP SKIP_LETTER_Y
    LETTER_DO_Y:;A~F
    SUB Y,'A'
    ADD Y,0AH
    SKIP_LETTER_Y:
    
    ; 匹配选项
    CMP CHOICE,'A'
    JB ERR_TABLE;
    JA SKIP_A
    ;A
    MOV AL,X
    ADD AL,Y
    XOR AH,AH
    MOV RESULT,AX
    SKIP_A:
    ;B
    CMP CHOICE,'B' 
    JB AFTER_CHOICE
    JA SKIP_B
    MOV AL,X
    MOV BL,Y
    CMP AL,BL
    JA SKIP_B_SWAP
    XCHG AL,BL
    SKIP_B_SWAP:
    SUB AL,BL    
    XOR AH,AH
    MOV RESULT,AX
    SKIP_B:
    ;C 
    CMP CHOICE,'C' 
    JB AFTER_CHOICE
    JNE SKIP_C
    MOV AL,X
    MOV BL,Y
    MUL BL ;AL*BL->AX 
    MOV RESULT,AX
    SKIP_C:
    ;D  
    CMP CHOICE,'D'
    JB AFTER_CHOICE  
    XOR AX,AX 
    
    MOV AL,X
    MOV BL,Y
    DIV BL
    XOR AH,AH
    MOV RESULT,AX
    
    AFTER_CHOICE:
    ;DIGIT-TO-ASCII
    CMP BYTE PTR RESULT,09H
    JA BE_LETTER
    JMP BE_NUMBER
    BE_LETTER:
    ADD BYTE PTR RESULT,'A'
    SUB RESULT,09H
    JMP AFTER_D_A
    BE_NUMBER:
    ADD BYTE PTR RESULT,'0'
    JMP AFTER_D_A
    
    AFTER_D_A:
    ;打印结果
    LEA DX,RESULT
    MOV AH,09H
    INT 21H
                    
                                    

    ; 返回 DOS (POP IP AND POP CS)        
    MOV AH,4CH
    INT 21H
    ; 异常处理分支
    ERR_TABLE: 
    LEA DX,[PROMPT_ERR]
    MOV AH,09H
    INT 21H
    MOV AH,4CH
    INT 21H
    MAIN ENDP

    
    

CODE ENDS

END MAIN