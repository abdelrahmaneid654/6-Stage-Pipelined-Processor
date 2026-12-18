.org 0
.word 10

.org 10
LDM R1, 7
    LDM R2, 11
    PUSH R2
    POP R2
    SWAP R1, R2
    JMP 01A
    SWAP R1, R2
    SWAP R1, R1
    ADD R3, R1, R2
    OUT R3
    JMP 070
.org 70
    HLT
    INC R7
    OUT R7

