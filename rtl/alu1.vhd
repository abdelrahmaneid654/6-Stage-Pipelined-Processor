--------------------------------------------------------------------------------
-- File        : alu1.vhd
-- Owner       : [P2] Member 2
-- Description : Primary 32-bit Execution ALU (EX1) with Z, N, C flag generation.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity alu1 is
    port (
        op_a      : in  std_logic_vector(31 downto 0);
        op_b      : in  std_logic_vector(31 downto 0);
        alu_op    : in  std_logic_vector(3 downto 0);
        carry_in  : in  std_logic;
        result    : out std_logic_vector(31 downto 0);
        flags_out : out std_logic_vector(2 downto 0)
    );
end entity alu1;

architecture rtl of alu1 is
begin
    -- TODO [P2]: Implement ALU_1 operations and Z, N, C flags
end architecture rtl;
