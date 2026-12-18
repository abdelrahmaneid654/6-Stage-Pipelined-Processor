.org 0
.word 16
.word 0
.word 160
.word 0
.org 16
LDM R1, 1
    CMP R1, R1
    SETC
    INT 0
    JZ 0x018
    HLT
    JC 0x01B
    HLT
    CMP R0, R1
    SETC
    INT 0
    JN 0x021
    HLT
    JC 0x024
    HLT
    OUT R1
    JMP 0x070
.org 112
    HLT
    INC R7
    OUT R7
.org 160
    INC R2
    RTI
    INC R7
