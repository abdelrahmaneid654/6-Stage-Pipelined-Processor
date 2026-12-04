--------------------------------------------------------------------------------
-- File        : stage_if.vhd
-- Owner       : [P1] Member 1
-- Description : Stage 1 (Instruction Fetch) wrapping pc_unit.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity stage_if is
    port (
        clk          : in  std_logic;
        rst_n        : in  std_logic;
        pc_write     : in  std_logic;
        pc_src       : in  std_logic_vector(1 downto 0);
        imm_target   : in  std_logic_vector(11 downto 0);
        mem_target   : in  std_logic_vector(11 downto 0);
        save_pc_en   : in  std_logic;
        saved_pc_in  : in  std_logic_vector(11 downto 0);
        if_flush     : in  std_logic;
        pc_out       : out std_logic_vector(11 downto 0);
        pc_plus1_out : out std_logic_vector(11 downto 0);
        if_valid_out : out std_logic
    );
end entity stage_if;

architecture rtl of stage_if is
begin
    -- TODO [P1]: Instantiate pc_unit and generate if_valid_out
end architecture rtl;
