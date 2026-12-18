.org 0
.word 10

.org 10
LDM R1, C8
    LDD R2, 0(R1)
    ADD R3, R2, R2
    STD R3, 1(R1)
    INC R4
    IADD R5, R3, 3
    OUT R5
    JMP 070
.org 70
    HLT
    INC R7
    OUT R7
.org C8
.word B
