.org 0
.word 10

.org 10
LDM R1, C8
    LDD R2, 0(R1)
    ADD R3, R2, R2
    PUSH R3
    ; Let PUSH leave MEM before the POP, so the adjacent ADD sees POP in EX1 and EX2.
    NOP
    NOP
    NOP
    POP R4
    ADD R5, R2, R4
    OUT R5
    JMP 070
.org 70
    HLT
    INC R7
    OUT R7
.org C8
.word 11
