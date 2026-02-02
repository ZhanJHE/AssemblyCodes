
; 数据段定义
DATA SEGMENT
    A DB 1,2,3
    B DB 4,5,6 
    RESULT   DB 100 DUP(0)  ; 预留100字节并初始化为 '$' 
    SIZE DW 3
    ZERO_BIT DB 0 
    SPLIT_LOOP DW 0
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
    ;指向地址
    LEA SI,[A]
    LEA DI,[B] 
    XOR CX,CX
    MOV CX,SIZE
    LEA BX,[RESULT]
    OUTER_LOOP:
        PUSH CX
        MOV CX,SIZE
        INNER_LOOP:
            ;计算byte*byte = word 
            MOV AL,[SI]
            MUL [DI] ; [DI]*AL = AX
            XCHG AH,AL 
            XOR BX,BX
            MOV CL,ZERO_BIT
            ADD [BX],AX
            ;处理进位问题
            JNC SKIP_CF:
            INC BYTE PTR [BX-1]
            SKIP_CF:
            ;SI到下一个计算位置
            INC SI
            ;BX到下一个存放位置
            DEC BX
            
        LOOP INNER_LOOP 
        ;DI到下一个计算位置
        INC DI
        ;BX到下一个存放位置
        POP CX 
        SUB BX,CX
        INC BX       
    LOOP OUTER_LOOP
                                        
                                    

    ; 返回 DOS (POP IP AND POP CS)        
    MOV AH,4CH
    INT 21H

    MAIN ENDP

    
    

CODE ENDS

END MAIN