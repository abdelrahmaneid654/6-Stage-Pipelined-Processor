.org 0
.word 16

.org 16
LDM R1, 3
    LDM R2, 4
    ADD R3, R1, R2
    ADD R3, R3, R2
    SUB R4, R3, R1
    IADD R5, R4, 192
    STD R3, 0(R5)
    LDD R6, 0(R5)
    OUT R6
    JMP 0x070
.org 112
    HLT
    INC R7
    OUT R7

