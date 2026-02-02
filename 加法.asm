DATA SEGMENT
    A DW 1234H   ; 第一个数
    B DW 5678H   ; 第二个数
DATA ENDS

CODE SEGMENT
ASSUME CS:CODE, DS:DATA
START:
    MOV AX, DATA      ; 初始化数据段寄存器
    MOV DS, AX

    ; 加载A和B的值到寄存器
    MOV AX, A         ; AX = A的值（1234H）
    ADD AX, B         ; AX = AX + B（1234H + 5678H = 68ACH，CF=1）

    ; 结果存回A的起始地址（覆盖原值）
    MOV A, AX         ; A = 68ACH（低16位结果，进位CF=1被忽略）

    ; 结束程序
    MOV AH, 4CH
    INT 21H
CODE ENDS
END START