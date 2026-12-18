.org 0
.word 16

.org 16
LDM R1, 0xFFFF
    SHL R1, 16
    IADD R1, R1, -1
    INC R2
    SUB R3, R2, R1
    AND R4, R3, R2
    NOT R4
    SETC
    SHR R4, 1
    SHL R4, 0
    JC 0x022
    HLT
    LDM R5, 1
    SHL R5, 32
    JC 0x029
    HLT
    JZ 0x02C
    HLT
    CMP R2, R4
    OUT R4
    JMP 0x070
.org 112
    HLT
    INC R7
    OUT R7

