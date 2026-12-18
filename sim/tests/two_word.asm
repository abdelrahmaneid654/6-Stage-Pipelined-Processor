.org 0
.word 10

.org 10
LDM R1, 8000
    IADD R2, R1, -1
    SHR R2, 4
    SHL R2, 4
    LDM R3, CA
    STD R2, -2(R3)
    LDD R4, -2(R3)
    OUT R4
    JMP 070
.org 70
    HLT
    INC R7
    OUT R7

