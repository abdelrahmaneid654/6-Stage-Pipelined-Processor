library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity alu2 is
    port (
        base_reg   : in  std_logic_vector(11 downto 0);
        offset_ext : in  std_logic_vector(11 downto 0);
        eff_addr   : out std_logic_vector(11 downto 0)
    );
end entity alu2;

architecture rtl of alu2 is
begin

    eff_addr <= std_logic_vector(unsigned(base_reg) + unsigned(offset_ext));

end architecture rtl;
