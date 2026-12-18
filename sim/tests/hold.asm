.org 0
.word 16

.org 16
LDM R1, 200
    LDD R2, 0(R1)
    ADD R3, R2, R2
    STD R3, 1(R1)
    INC R4
    IADD R5, R3, 3
    OUT R5
    JMP 0x070
.org 112
    HLT
    INC R7
    OUT R7
.org 200
.word 11
