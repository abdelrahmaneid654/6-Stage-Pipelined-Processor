--------------------------------------------------------------------------------
-- File        : ram_m10k.vhd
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
    type ram is array (0 to 4095) of std_logic_vector(31 downto 0);
    signal  ram1 :ram :=(others=>(others=>'0'));
begin
    process(clk) begin
        if(rising_edge(clk))then
            if(we='1')then
                ram1(to_integer(unsigned(addr)))<=data_in;
            else
                data_out<=ram1(to_integer(unsigned(addr)));
            end if;
        end if;
    end process;
end architecture rtl;
