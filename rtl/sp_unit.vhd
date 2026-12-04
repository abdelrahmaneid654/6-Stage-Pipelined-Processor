--------------------------------------------------------------------------------
-- File        : sp_unit.vhd
-- Owner       : [P1] Member 1
-- Description : 12-bit Stack Pointer initialized to 4095 (0xFFF) with SP +/- 1.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity sp_unit is
    port (
        clk      : in  std_logic;
        rst_n    : in  std_logic;
        sp_en    : in  std_logic;
        sp_op    : in  std_logic;
        sp_out   : out std_logic_vector(11 downto 0);
        sp_plus1 : out std_logic_vector(11 downto 0)
    );
end entity sp_unit;

architecture rtl of sp_unit is
begin
    -- TODO [P1]: Implement SP register (reset to SP_INIT_VAL) and SP +/- 1
end architecture rtl;
