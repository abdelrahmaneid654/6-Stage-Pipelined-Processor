.org 0
.word 0x00010010
.word 160
.word 0
.word 0
.org 16
LDM R0, 200
    LDD R1, 0(R0)
    ADD R2, R1, R1
    INC R2
    OUT R2
    JMP 0x070
.org 112
    HLT
    INC R7
    OUT R7
.org 160
    INC R3
    RTI
    INC R7
.org 200
.word 20
