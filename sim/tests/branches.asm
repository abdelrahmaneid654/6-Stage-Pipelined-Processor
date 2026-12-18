.org 0
.word 16

.org 16
LDM R1, 200
    LDM R2, 14
    CMP R2, R2
    JZ 0x01A
    STD R2, 0(R1)
    HLT
    JZ 0x02B
    CMP R0, R2
    JN 0x020
    HLT
    JN 0x02B
    SETC
    JC 0x026
    HLT
    JC 0x02B
    JMP 0x02D
    HLT
    INC R6
    HLT
    OUT R2
    JMP 0x070
.org 112
    HLT
    INC R7
    OUT R7

