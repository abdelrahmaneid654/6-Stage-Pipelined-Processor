--------------------------------------------------------------------------------
-- File        : pkg_cpu.vhd
-- Owner       : Shared (Team 11)
-- Description : Global constants, 6-bit opcodes, ALU operation codes, and
--               memory address selectors (standard std_logic_vector constants).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

package pkg_cpu is

    -- =========================================================================
    -- Architectural Widths & Constants
    -- =========================================================================
    constant DATA_WIDTH     : integer := 32;
    constant ADDR_WIDTH     : integer := 12;   -- 4096 x 32-bit M10K Memory
    constant RAM_DEPTH      : integer := 4096;
    constant REG_ADDR_WIDTH : integer := 3;    -- 8 Registers (R0 .. R7)
    constant OPCODE_WIDTH   : integer := 6;
    constant IMM_WIDTH      : integer := 16;

    constant SP_INIT_VAL    : std_logic_vector(11 downto 0) := x"FFF"; -- 4095

    -- Flag Bit Indices in CCR (C = bit 2, N = bit 1, Z = bit 0)
    constant FLAG_Z : integer := 0;
    constant FLAG_N : integer := 1;
    constant FLAG_C : integer := 2;

    -- =========================================================================
    -- 6-Bit Instruction Opcodes (Bits [31:26])
    -- =========================================================================
    -- Group 00: System & One-Operand Instructions
    constant OP_NOP  : std_logic_vector(5 downto 0) := "000000";
    constant OP_HLT  : std_logic_vector(5 downto 0) := "000001";
    constant OP_SETC : std_logic_vector(5 downto 0) := "000010";
    constant OP_NOT  : std_logic_vector(5 downto 0) := "000011";
    constant OP_INC  : std_logic_vector(5 downto 0) := "000100";
    constant OP_OUT  : std_logic_vector(5 downto 0) := "000101";
    constant OP_IN   : std_logic_vector(5 downto 0) := "000110";

    -- Group 01: Register-Register & Immediate ALU Instructions
    constant OP_MOV  : std_logic_vector(5 downto 0) := "010000";
    constant OP_SWAP : std_logic_vector(5 downto 0) := "010001";
    constant OP_ADD  : std_logic_vector(5 downto 0) := "010010";
    constant OP_SUB  : std_logic_vector(5 downto 0) := "010011";
    constant OP_AND  : std_logic_vector(5 downto 0) := "010100";
    constant OP_IADD : std_logic_vector(5 downto 0) := "010101"; -- 2 Words
    constant OP_CMP  : std_logic_vector(5 downto 0) := "010110";
    constant OP_SHL  : std_logic_vector(5 downto 0) := "010111"; -- 2 Words
    constant OP_SHR  : std_logic_vector(5 downto 0) := "011000"; -- 2 Words

    -- Group 10: Stack & Memory Access Instructions
    constant OP_PUSH : std_logic_vector(5 downto 0) := "100000";
    constant OP_POP  : std_logic_vector(5 downto 0) := "100001";
    constant OP_LDM  : std_logic_vector(5 downto 0) := "100010"; -- 2 Words
    constant OP_LDD  : std_logic_vector(5 downto 0) := "100011"; -- 2 Words
    constant OP_STD  : std_logic_vector(5 downto 0) := "100100"; -- 2 Words

    -- Group 11: Branch, Jump, Call/Return & Interrupt Instructions
    constant OP_JZ   : std_logic_vector(5 downto 0) := "110000"; -- 2 Words
    constant OP_JN   : std_logic_vector(5 downto 0) := "110001"; -- 2 Words
    constant OP_JC   : std_logic_vector(5 downto 0) := "110010"; -- 2 Words
    constant OP_JMP  : std_logic_vector(5 downto 0) := "110011"; -- 2 Words
    constant OP_CALL : std_logic_vector(5 downto 0) := "110100"; -- 2 Words
    constant OP_RET  : std_logic_vector(5 downto 0) := "110101";
    constant OP_INT  : std_logic_vector(5 downto 0) := "110110";
    constant OP_RTI  : std_logic_vector(5 downto 0) := "110111";

    -- =========================================================================
    -- ALU_1 Operation Codes (4-bit AluOp)
    -- =========================================================================
    constant ALU_PASS_A : std_logic_vector(3 downto 0) := "0000"; -- MOV, SWAP, OUT, PUSH, STD
    constant ALU_PASS_B : std_logic_vector(3 downto 0) := "0001"; -- LDM (passes Imm)
    constant ALU_NOT    : std_logic_vector(3 downto 0) := "0010"; -- NOT
    constant ALU_INC    : std_logic_vector(3 downto 0) := "0011"; -- INC
    constant ALU_ADD    : std_logic_vector(3 downto 0) := "0100"; -- ADD, IADD
    constant ALU_SUB    : std_logic_vector(3 downto 0) := "0101"; -- SUB, CMP
    constant ALU_AND    : std_logic_vector(3 downto 0) := "0110"; -- AND
    constant ALU_SHL    : std_logic_vector(3 downto 0) := "0111"; -- SHL
    constant ALU_SHR    : std_logic_vector(3 downto 0) := "1000"; -- SHR
    constant ALU_SETC   : std_logic_vector(3 downto 0) := "1001"; -- SETC
    constant ALU_NOP    : std_logic_vector(3 downto 0) := "1111";

    -- =========================================================================
    -- Memory Address MUX Selectors (Mem_Addr_Sel[2:0])
    -- =========================================================================
    constant MADDR_VEC_0    : std_logic_vector(2 downto 0) := "000"; -- 12'd0 (Reset vector)
    constant MADDR_VEC_1    : std_logic_vector(2 downto 0) := "001"; -- 12'd1 (HW Interrupt)
    constant MADDR_VEC_2    : std_logic_vector(2 downto 0) := "010"; -- 12'd2 (INT 0)
    constant MADDR_VEC_3    : std_logic_vector(2 downto 0) := "011"; -- 12'd3 (INT 1)
    constant MADDR_SP       : std_logic_vector(2 downto 0) := "100"; -- SP (PUSH, CALL, INT)
    constant MADDR_SP_PLUS1 : std_logic_vector(2 downto 0) := "101"; -- SP + 1 (POP, RET, RTI)
    constant MADDR_ALU2     : std_logic_vector(2 downto 0) := "110"; -- ALU_2 (LDD, STD)
    constant MADDR_PC       : std_logic_vector(2 downto 0) := "111"; -- PC (Instruction Fetch)
    constant INC_SP         : std_logic := '0';
    constant DEC_SP         : std_logic := '1';

end package pkg_cpu;

library ieee;
use ieee.std_logic_1164.all;
use work.pkg_cpu.RAM_DEPTH;

package pkg_cpu_storage is
    -- Storage types are shared with the simulation assertions.
    type regs_array is array (0 to 7) of std_logic_vector(31 downto 0);
    type ram_words is array (0 to RAM_DEPTH - 1) of std_logic_vector(31 downto 0);

end package pkg_cpu_storage;
