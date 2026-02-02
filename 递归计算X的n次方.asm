
start:
    mov al, 2   ; X = 2
    mov bl, 5   ; n = 5
    call power  ; 调用递归函数，结果保存在 AX 
    mov bx, ax  ;结果在BX

    mov ax,4c00h
    int 21h

; power 函数：递归计算 X^n
; 入口参数：
;   AL = X 
;   BL = n 
; 返回值：
;   AX = X^n

power proc
    cmp bl, 0       ; 如果 n == 0
    jne recur_case
    mov ax, 1       ; 则返回 1
    ret

recur_case:
    push ax         ; 保存当前 X
    dec bl          ; n = n - 1
    call power      ; 递归调用 power(X, n-1)
    pop bx          ; 恢复原始 X 到 BL
    mul bl          ; AX = AL * BL （即 X * X^(n-1)）
    ret
power endp

end start