.org 0
.word 16

.org 16
LDM R1, 7
    LDM R2, 17
    PUSH R2
    POP R2
    SWAP R1, R2
    JMP 0x01A
    SWAP R1, R2
    SWAP R1, R1
    ADD R3, R1, R2
    OUT R3
    JMP 0x070
.org 112
    HLT
    INC R7
    OUT R7

