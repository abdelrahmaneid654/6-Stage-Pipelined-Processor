; Vector table. The reset PC includes high bits to test full-width CALL saves.
.org 0
.word 00010010
.word 0A0
.word 0B0
.word 0C0

.org 10
    CALL 083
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
    JC 027
    JMP 08B
    IADD R4, R4, -1
    OUT R4
    IN R5
    MOV R6, R5
    OUT R6
    LDM R5, 12C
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
    JZ 047
    JMP 08B
    JZ 08B
    OUT R2
    CMP R2, R1
    JN 04F
    JMP 08B
    JN 08B
    SETC
    JC 056
    JMP 08B
    JC 08B
    OUT R1
    CALL 080
    OUT R2
    CMP R1, R1
    SETC
    INT 0
    JZ 063
    JMP 08B
    JC 067
    JMP 08B
    INT 1
    OUT R1
    JMP 06C
    OUT R5
    OUT R2
    LDM R0, FFFF
    OUT R0
    SHL R0, 10
    SHL R0, 1
    JC 078
    JMP 08B
    JN 07C
    JMP 08B
    NOP
    HLT
    OUT R6

.org 80
    OUT R4
    RET
    OUT R5
    LDM R0, FFF
    LDD R0, 0(R0)
    OUT R0
    LDM R0, 0
    RET
    LDM R0, 29A
    OUT R0
    HLT

.org A0
    PUSH R7
    LDM R7, 65
    OUT R7
    LDM R7, 68
    OUT R7
    CMP R0, R7
    INT 1
    POP R7
    RTI
    OUT R5

.org B0
    PUSH R7
    LDM R7, 66
    OUT R7
    CMP R0, R7
    POP R7
    RTI
    OUT R5

.org C0
    PUSH R7
    LDM R7, 67
    OUT R7
    CMP R0, R7
    POP R7
    RTI
    OUT R5
