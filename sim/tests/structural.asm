.org 0
.word 16

.org 16
LDM R1, 200
    LDM R2, 29
    STD R2, 0(R1)
    INC R3
    IADD R4, R2, 13
    STD R4, 1(R1)
    INC R3
    INC R3
    LDD R5, 1(R1)
    OUT R5
    JMP 0x070
.org 112
    HLT
    INC R7
    OUT R7

