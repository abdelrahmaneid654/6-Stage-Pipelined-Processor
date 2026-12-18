.org 0
.word 0x00010010

.org 16
CALL 0x080
    OUT R1
    JMP 0x070
.org 128
    INC R1
    CALL 0x090
    INC R1
    RET
    INC R7
.org 144
    IADD R1, R1, 10
    RET
    INC R7
.org 112
    HLT
    INC R7
    OUT R7

