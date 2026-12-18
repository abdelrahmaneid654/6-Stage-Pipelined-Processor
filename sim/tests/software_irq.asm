.org 0
.word 10
.word 0
.word A0
.word B0
.org 10
LDM R1, 9
    INT 0
    INC R1
    INT 1
    INC R1
    OUT R1
    JMP 070
.org 70
    HLT
    INC R7
    OUT R7
.org A0
    MOV R5, R1
    LDM R3, 1F
    RTI
    INC R7
.org B0
    MOV R6, R1
    LDM R4, 2F
    RTI
    INC R7
