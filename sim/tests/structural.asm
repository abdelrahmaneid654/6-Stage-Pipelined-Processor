.org 0
.word 10

.org 10
LDM R1, C8
    LDM R2, 1D
    STD R2, 0(R1)
    INC R3
    IADD R4, R2, D
    STD R4, 1(R1)
    INC R3
    INC R3
    LDD R5, 1(R1)
    OUT R5
    JMP 070
.org 70
    HLT
    INC R7
    OUT R7

