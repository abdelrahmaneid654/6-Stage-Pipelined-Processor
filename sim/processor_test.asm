; Vector table. The reset PC includes high bits to test full-width CALL saves.
.org 0
.word 0x00010010
.word 0x0A0
.word 0x0B0
.word 0x0C0

.org 16
    CALL 0x083
    LDM R1, 5
    LDM R2, 7
    ADD R3, R1, R2
    OUT R3
    SUB R3, R3, R1
    INC R3
    MOV R4, R3
    NOT R4
    AND R4, R4, R2
    OUT R4
    SHL R4, 2
    SETC
    SHR R4, 1
    JC 0x027
    JMP 0x08B
    IADD R4, R4, -1
    OUT R4
    IN R5
    MOV R6, R5
    OUT R6
    LDM R5, 300
    STD R4, -1(R5)
    LDD R6, -1(R5)
    ADD R7, R6, R1
    OUT R6
    PUSH R7
    POP R2
    SWAP R1, R2
    OUT R1
    OUT R2
    SWAP R1, R1
    OUT R1
    PUSH R1
    IADD R6, R4, 3
    OUT R6
    POP R7
    OUT R7
    CMP R1, R1
    JZ 0x047
    JMP 0x08B
    JZ 0x08B
    OUT R2
    CMP R2, R1
    JN 0x04F
    JMP 0x08B
    JN 0x08B
    SETC
    JC 0x056
    JMP 0x08B
    JC 0x08B
    OUT R1
    CALL 0x080
    OUT R2
    CMP R1, R1
    SETC
    INT 0
    JZ 0x063
    JMP 0x08B
    JC 0x067
    JMP 0x08B
    INT 1
    OUT R1
    JMP 0x06C
    OUT R5
    OUT R2
    LDM R0, 0xFFFF
    OUT R0
    SHL R0, 16
    SHL R0, 1
    JC 0x078
    JMP 0x08B
    JN 0x07C
    JMP 0x08B
    NOP
    HLT
    OUT R6

.org 128
    OUT R4
    RET
    OUT R5
    LDM R0, 4095
    LDD R0, 0(R0)
    OUT R0
    LDM R0, 0
    RET
    LDM R0, 666
    OUT R0
    HLT

.org 160
    PUSH R7
    LDM R7, 101
    OUT R7
    LDM R7, 104
    OUT R7
    CMP R0, R7
    INT 1
    POP R7
    RTI
    OUT R5

.org 176
    PUSH R7
    LDM R7, 102
    OUT R7
    CMP R0, R7
    POP R7
    RTI
    OUT R5

.org 192
    PUSH R7
    LDM R7, 103
    OUT R7
    CMP R0, R7
    POP R7
    RTI
    OUT R5
