.org 0
.word 10
.word A0
.word 0
.word 0
.org 10
LDM R1, C8
    LDM R2, 5B
    STD R2, 0(R1)
    PUSH R2
    SETC
    OUT R2
    JMP 070
.org 70
    HLT
    INC R7
    OUT R7
.org A0
    INC R6
    RTI
