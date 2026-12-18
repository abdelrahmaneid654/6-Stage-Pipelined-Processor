.org 0
.word 16
.word 160
.word 0
.word 0
.org 16
LDM R1, 200
    LDM R2, 91
    STD R2, 0(R1)
    PUSH R2
    SETC
    OUT R2
    JMP 0x070
.org 112
    HLT
    INC R7
    OUT R7
.org 160
    INC R6
    RTI
