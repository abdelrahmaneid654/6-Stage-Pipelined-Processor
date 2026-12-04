--------------------------------------------------------------------------------
-- File        : flag_reg.vhd
-- Owner       : [P2] Member 2
-- Description : CCR (C, N, Z) + Flag_Register_reserved + branch flag clearing.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity flag_reg is
    port (
        clk            : in  std_logic;
        rst_n          : in  std_logic;
        valid_in       : in  std_logic;
        flags_in       : in  std_logic_vector(2 downto 0);
        flag_en        : in  std_logic_vector(2 downto 0);
        clear_flags    : in  std_logic_vector(2 downto 0);
        store_flags    : in  std_logic;
        preserve_flags : in  std_logic;
        ccr_out        : out std_logic_vector(2 downto 0)
    );
end entity flag_reg;

architecture rtl of flag_reg is
begin
    -- TODO [P2]: Implement CCR and Flag_Register_reserved
end architecture rtl;
