.org 0
.word 16

.org 16
LDM R1, 0x8000
    IADD R2, R1, -1
    SHR R2, 4
    SHL R2, 4
    LDM R3, 202
    STD R2, -2(R3)
    LDD R4, -2(R3)
    OUT R4
    JMP 0x070
.org 112
    HLT
    INC R7
    OUT R7

