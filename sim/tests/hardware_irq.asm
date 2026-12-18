.org 0
.word 00010010
.word A0
.word 0
.word 0
.org 10
LDM R0, C8
    LDD R1, 0(R0)
    ADD R2, R1, R1
    INC R2
    OUT R2
    JMP 070
.org 70
    HLT
    INC R7
    OUT R7
.org A0
    INC R3
    RTI
    INC R7
.org C8
.word 14
