.org 0
.word 10
.word 0
.word A0
.word 0
.org 10
LDM R1, 1
    CMP R1, R1
    SETC
    INT 0
    JZ 018
    HLT
    JC 01B
    HLT
    CMP R0, R1
    SETC
    INT 0
    JN 021
    HLT
    JC 024
    HLT
    OUT R1
    JMP 070
.org 70
    HLT
    INC R7
    OUT R7
.org A0
    INC R2
    RTI
    INC R7
