--------------------------------------------------------------------------------
-- File        : reg_hold.vhd
-- Description : Hold_Reg (IF -> ID Parallel Holding Register) -- Total = 44 bits
--               32-bit instr_registered + 12-bit PC_registered.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use work.pkg_cpu.all;

entity reg_hold is
    port (
        clk       : in  std_logic;
        rst_n     : in  std_logic;
        hold_en   : in  std_logic;
        instr_in  : in  std_logic_vector(31 downto 0);
        pc_in     : in  std_logic_vector(11 downto 0);
        instr_out : out std_logic_vector(31 downto 0);
        pc_out    : out std_logic_vector(11 downto 0)
    );
end entity reg_hold;

architecture rtl of reg_hold is
begin
    process(clk, rst_n)
    begin
        if rst_n = '0' then
            instr_out <= (others => '0');
            pc_out    <= (others => '0');
        elsif rising_edge(clk) then
            if hold_en = '1' then
                instr_out <= instr_in;
                pc_out    <= pc_in;
            end if;
        end if;
    end process;
end architecture rtl;

