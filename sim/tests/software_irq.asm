.org 0
.word 16
.word 0
.word 160
.word 176
.org 16
LDM R1, 9
    INT 0
    INC R1
    INT 1
    INC R1
    OUT R1
    JMP 0x070
.org 112
    HLT
    INC R7
    OUT R7
.org 160
    MOV R5, R1
    LDM R3, 31
    RTI
    INC R7
.org 176
    MOV R6, R1
    LDM R4, 47
    RTI
    INC R7
