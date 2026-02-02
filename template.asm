;DATA-------------------------------------
DATA SEGMENT
    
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
    ;DS
    MOV AX, DATA      
    MOV DS, AX       
    ;SS AND SP
    MOV AX, STACK     
    MOV SS, AX      
    MOV SP, 100H      
    ;ES
    MOV AX,EXTRADATA
    MOV ES,AX 
    
    
    
                               
                                    

    ;RETURN     
    MOV AH,4CH
    INT 21H

    MAIN ENDP
    
    SUBPROC PROC
        
    SUBPROC ENDP
    
    ;ERROR
    LEA DX,[ERROR_PROMPT]
    MOV AH,09H
    INT 21H
    MOV AH,4CH
    INT 21H

CODE ENDS

END MAIN