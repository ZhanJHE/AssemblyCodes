DATA SEGMENT
    BUF DB 4, 10, 9   ; 示例数据（三个无符号字节）
    MAX DB 0            ; 存储最大值
DATA ENDS

CODE SEGMENT
ASSUME CS:CODE, DS:DATA
START:
    MOV AX, DATA        ; 初始化数据段寄存器
    MOV DS, AX

    ; 加载第一个数到 AL
    MOV AL, [BUF]       ; AL = BUF[0] = 10

    ; 比较 AL 与 BUF+1 的值
    CMP AL, [BUF+1]     
    JAE SKIP1           ; 若 AL >= BUF+1（CF=0 且 ZF=0），跳过更新，左大于右/CF==0就跳转
    MOV AL, [BUF+1]     ; 否则，AL = [BUF+1]

SKIP1:
    ; 比较 AL 与 BUF+2 的值
    CMP AL, [BUF+2]     
    JAE SKIP2           ; 若 AL >= BUF+2，跳过更新
    MOV AL, [BUF+2]     ; 否则，AL = [BUF+2]

SKIP2:
    ; 保存最大值到 MAX
    MOV [MAX], AL       ; AL ->MAX

    ; 结束程序
    MOV AH, 4CH
    INT 21H
CODE ENDS
END START