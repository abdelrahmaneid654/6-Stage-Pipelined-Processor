.org 0
.word 00010010

.org 10
CALL 080
    OUT R1
    JMP 070
.org 80
    INC R1
    CALL 090
    INC R1
    RET
    INC R7
.org 90
    IADD R1, R1, A
    RET
    INC R7
.org 70
    HLT
    INC R7
    OUT R7

