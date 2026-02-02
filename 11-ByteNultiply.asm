;DATA-------------------------------------
DATA SEGMENT
    A DB 12H,34H,65H
    B DB 12H,56H,0AH
    RESULT DB 10 DUP(0)
    HBUFFER DB 0
    LBUFFER DB 0
    LENGTH DW 0003H
    TMP DB 0
    ;DEFAULT
    CRLF   DB 0DH,0AH,'$' 
    ERROR_PROMPT DB 0AH,0DH,'WRONG INPUT ERROR',0AH,0DH,'$'
    SPACE DB '   $'
DATA ENDS             


;STACK-------------------------------------
STACK SEGMENT STACK 
    DB 100H DUP(0)  ;256BYTE
STACK ENDS
;EXTRA DATA--------------------------------
EXTRADATA SEGMENT
    DB 100 DUP(0)
EXTRADATA ENDS

;CODE--------------------------------------
CODE SEGMENT
    MAIN PROC 

    ;Initialization
    ASSUME CS:CODE, DS:DATA, SS:STACK, ES:EXTRADATA
    ;DS                                                14D CD69 F9F2
    MOV AX, DATA      
    MOV DS, AX       
    ;SS AND SP
    MOV AX, STACK     
    MOV SS, AX      
    MOV SP, 100H      
    ;ES
    MOV AX,EXTRADATA
    MOV ES,AX 
    
    ;Ö¸Ïò
    LEA SI,[A]
    LEA DI,[B]
    LEA BX,[RESULT]                                                        
    MOV CX,LENGTH
    
    OUTER_LOOP:
        PUSH CX
        MOV CX,LENGTH
        INNER_LOOP:
            ;CALC
            MOV AH,[SI];HBUFFER
            MOV AL,[DI];LBUFFER
            MUL AH;AH*AL = AX
            
         
            ;ADD
            ADD [BX],AH
            JNC SKIP_CF1:
            DEC BX
            INC [BX]
            INC BX
            SKIP_CF1:
            INC BX
            ADD [BX],AL
            JNC SKIP_CF2:
            DEC BX
            INC [BX]
            INC BX
            SKIP_CF2:
            DEC BX
            ;Iter   
            INC DI
            INC BX
        LOOP INNER_LOOP
        DEC BX
        DEC BX
        LEA DI,[B]
        INC SI
        POP CX
    LOOP OUTER_LOOP

    
    CALL HEX_PRINT
                               
                                    

    ;RETURN     
    MOV AH,4CH
    INT 21H

    MAIN ENDP
    
    HEX_PRINT PROC
        MOV AX,LENGTH
        ADD AX,AX
        MOV LENGTH,AX        
        LEA DI,[RESULT]
        MOV CX,LENGTH
        PRINT_LOOP:
            
            MOV AL,[DI]
            XOR AH,AH
            MOV BH,10H
            CMP AL,10H
            JB SKIP_DIV
            DIV BH;AX/BH = AL...AH
            XCHG AL,AH
            ;SHR AH,04H
            JMP DIV_OK
            SKIP_DIV:
            XOR AH,AH
            
            DIV_OK:
            MOV TMP,AL
            ;P1 H
            MOV DL,AH
            XOR AH,AH
            ADD DL,'0'
            CMP DL,'9'
            JBE SKIP_LETTER1
            ADD DL,'A'-'0'-0AH
            SKIP_LETTER1:
            MOV AH,02H
            INT 21H 
            
            ;P2 L 
           
            MOV DL,TMP
            ADD DL,'0'
            CMP DL,'9'
            JBE SKIP_LETTER2
            ADD DL,'A'-'0'-0AH
            SKIP_LETTER2:
            MOV AH,02H
            INT 21H 
            
            ;Iter
            INC DI
        LOOP PRINT_LOOP
        RET    
    HEX_PRINT ENDP
    
    ;ERROR
    LEA DX,[ERROR_PROMPT]
    MOV AH,09H
    INT 21H
    MOV AH,4CH
    INT 21H

CODE ENDS

END MAIN