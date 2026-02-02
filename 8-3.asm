.MODEL SMALL
.STACK 100H

.DATA
BUFFER DB -5, 12, -3, 8, 25, -7, 15, 0   ; 示例数据
COUNT  DB 8                               ; 数据数量
PLUS   DB 8 DUP(0)                        ; 存放正数的缓冲区

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    
    LEA SI, BUFFER       ; SI指向BUFFER
    LEA DI, PLUS         ; DI指向PLUS
    MOV CL, COUNT        ; 将 COUNT 的值加载到 CL
    XOR CH, CH           ; 清零 CH，确保 CX 的高 8 位为 0
    XOR BX, BX           ; BX用于记录正数个数

; 第一步：筛选出正数并存入PLUS缓冲区
FILTER_POSITIVE:
    MOV AL, [SI]         ; 取一个字节数据到AL
    CMP AL, 0            ; 检查是否为正数
    JLE NOT_POSITIVE     ; 如果不是正数，跳过
    MOV [DI], AL         ; 将正数存入PLUS缓冲区
    INC DI               ; 移动到下一个位置
    INC BX               ; 正数计数器加1
NOT_POSITIVE:
    INC SI               ; 移动到下一个数据
    LOOP FILTER_POSITIVE ; 循环处理所有数据

; 第二步：对PLUS缓冲区中的正数进行排序（冒泡排序）
    MOV CX, BX           ; CX = 正数数量
    DEC CX               ; 冒泡排序需要比较次数为N-1
SORT_LOOP:
    LEA SI, PLUS         ; SI指向PLUS缓冲区
    MOV DX, CX           ; DX保存内层循环计数器
INNER_LOOP:
    MOV AL, [SI]         ; 取当前字节
    MOV BL, [SI+1]       ; 取下一个字节
    CMP AL, BL           ; 比较两个字节
    JGE NO_SWAP          ; 如果前一个大于等于后一个，不需要交换
    XCHG AL, BL          ; 否则交换
    MOV [SI], AL         ; 写回交换后的值
    MOV [SI+1], BL
NO_SWAP:
    INC SI               ; 移动到下一个字节
    DEC DX               ; 内层循环计数器减1
    JNZ INNER_LOOP       ; 如果内层循环未完成，继续
    LOOP SORT_LOOP       ; 外层循环

; 程序结束
    MOV AH, 4CH          ; 结束程序
    INT 21H

MAIN ENDP
END MAIN