.org 0
.word 10

.org 10
LDM R1, FFFF
    SHL R1, 10
    IADD R1, R1, -1
    INC R2
    SUB R3, R2, R1
    AND R4, R3, R2
    NOT R4
    SETC
    SHR R4, 1
    SHL R4, 0
    JC 022
    HLT
    LDM R5, 1
    SHL R5, 20
    JC 029
    HLT
    JZ 02C
    HLT
    CMP R2, R4
    OUT R4
    JMP 070
.org 70
    HLT
    INC R7
    OUT R7

