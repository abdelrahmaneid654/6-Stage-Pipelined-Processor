.org 0
.word 10

.org 10
LDM R1, 3
    LDM R2, 4
    ADD R3, R1, R2
    ADD R3, R3, R2
    SUB R4, R3, R1
    IADD R5, R4, C0
    STD R3, 0(R5)
    LDD R6, 0(R5)
    OUT R6
    LDM R1, 55
    NOP
    NOP
    MOV R0, R1 ; Decode issues at the edge that writes R1 back.
    JMP 070
.org 70
    HLT
    INC R7
    OUT R7

