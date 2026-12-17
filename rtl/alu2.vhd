--------------------------------------------------------------------------------
-- File        : alu2.vhd
-- Owner       : [P2] Member 2
-- Description : Secondary 32-bit Address Adder (EX2) computing Base + Offset.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity alu2 is
    port (
        base_reg   : in  std_logic_vector(31 downto 0);
        offset_ext : in  std_logic_vector(31 downto 0);
        eff_addr   : out std_logic_vector(11 downto 0) -- adam made it just 12 bits, because address is 12 bits
    );
end entity alu2;

architecture rtl of alu2 is
    signal sum: std_logic_vector(31 downto 0);
begin

    sum <= std_logic_vector(unsigned(base_reg) + unsigned(offset_ext));
    eff_addr <= sum(11 downto 0);

    -- TODO [P2]: Implement Base + Offset addition for LDD/STD
end architecture rtl;

