.org 0
.word 10

.org 10
LDM R1, C8
    LDM R2, E
    CMP R2, R2
    JZ 01A
    STD R2, 0(R1)
    HLT
    JZ 02B
    CMP R0, R2
    JN 020
    HLT
    JN 02B
    SETC
    JC 026
    HLT
    JC 02B
    JMP 02D
    HLT
    INC R6
    HLT
    OUT R2
    JMP 070
.org 70
    HLT
    INC R7
    OUT R7

