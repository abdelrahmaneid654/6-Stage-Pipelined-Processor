.org 0
.word 10

.org 10
LDM R1, CA
    LDM R2, 31
    STD R2, -2(R1)
    LDD R3, -2(R1)
    PUSH R3
    LDM R4, 47
    PUSH R4
    POP R5
    POP R6
    OUT R6
    JMP 070
.org 70
    HLT
    INC R7
    OUT R7

