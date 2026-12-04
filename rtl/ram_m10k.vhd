--------------------------------------------------------------------------------
-- File        : ram_m10k.vhd
-- Owner       : [P1] Member 1
-- Description : Unified 4096 x 32-bit Synchronous M10K Memory (Von-Neumann).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity ram_m10k is
    generic (
        INIT_FILE : string := "program.mem"
    );
    port (
        clk      : in  std_logic;
        we       : in  std_logic;
        addr     : in  std_logic_vector(11 downto 0);
        data_in  : in  std_logic_vector(31 downto 0);
        data_out : out std_logic_vector(31 downto 0)
    );
end entity ram_m10k;

architecture rtl of ram_m10k is
begin
    -- TODO [P1]: Implement 4096x32 synchronous M10K RAM
end architecture rtl;
