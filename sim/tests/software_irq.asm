.org 0
.word 00020010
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
    ; Exercise MEM, EX2 and WB bypasses independently of INT timing.
    LDM R0, 2
    ADD R2, R0, R0
    INC R2
    NOP
    NOP
    ADD R2, R2, R0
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
