--------------------------------------------------------------------------------
-- File        : reg_hold.vhd
-- Description : Hold_Reg (IF -> ID Parallel Holding Register) â€” Total = 65 bits
--               32-bit instr_registered + 32-bit PC_registered + 1-bit Valid.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use work.pkg_cpu.all;

entity reg_hold is
    port (
        clk       : in  std_logic;
        rst_n     : in  std_logic;
        hold_en   : in  std_logic;
        flush     : in  std_logic;
        instr_in  : in  std_logic_vector(31 downto 0);
        pc_in     : in  std_logic_vector(31 downto 0);
        valid_in  : in  std_logic;
        instr_out : out std_logic_vector(31 downto 0);
        pc_out    : out std_logic_vector(31 downto 0);
        valid_out : out std_logic
    );
end entity reg_hold;

architecture rtl of reg_hold is
begin
    process(clk, rst_n)
    begin
        if rst_n = '0' then
            instr_out <= (others => '0');
            pc_out    <= (others => '0');
            valid_out <= '0';
        elsif rising_edge(clk) then
            if flush = '1' then
                instr_out <= (others => '0');
                valid_out <= '0';
            elsif hold_en = '1' then
                instr_out <= instr_in;
                pc_out    <= pc_in;
                valid_out <= valid_in;
            end if;
        end if;
    end process;
end architecture rtl;
