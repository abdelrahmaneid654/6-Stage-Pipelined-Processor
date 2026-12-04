--------------------------------------------------------------------------------
-- File        : pc_unit.vhd
-- Owner       : [P1] Member 1
-- Description : 12-bit Program Counter, PC+1 adder, PC_Src MUX, and Saved_PC register.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity pc_unit is
    port (
        clk          : in  std_logic;
        rst_n        : in  std_logic;
        pc_write     : in  std_logic;
        pc_src       : in  std_logic_vector(1 downto 0);
        imm_target   : in  std_logic_vector(11 downto 0);
        mem_target   : in  std_logic_vector(11 downto 0);
        save_pc_en   : in  std_logic;
        saved_pc_in  : in  std_logic_vector(11 downto 0);
        pc_out       : out std_logic_vector(11 downto 0);
        pc_plus1_out : out std_logic_vector(11 downto 0);
        saved_pc_out : out std_logic_vector(11 downto 0)
    );
end entity pc_unit;

architecture rtl of pc_unit is
begin
    -- TODO [P1]: Implement PC register, PC+1, Saved_PC, and PC_Src MUX
end architecture rtl;
