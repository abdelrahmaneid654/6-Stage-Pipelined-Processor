.org 0
.word 16

.org 16
LDM R1, 202
    LDM R2, 49
    STD R2, -2(R1)
    LDD R3, -2(R1)
    PUSH R3
    LDM R4, 71
    PUSH R4
    POP R5
    POP R6
    OUT R6
    JMP 0x070
.org 112
    HLT
    INC R7
    OUT R7

