library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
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

    -- Used by simulation only (reads the text .mem file with textio).
    -- Quartus cannot evaluate this at synthesis, so the call is hidden from it
    -- with translate_off/on below.
    impure function load_ram(filename : string) return ram is
        file     f   : text open read_mode is filename;
        variable l   : line;
        variable tmp : ram := (others => (others => '0'));
        variable val : bit_vector(31 downto 0);
        variable idx : integer := 0;
        variable ok  : boolean;
    begin
        while not endfile(f) and idx < 4096 loop
            readline(f, l);
            hread(l, val, ok);
            if ok then
                tmp(idx) := to_stdlogicvector(val);
                idx := idx + 1;
            end if;
        end loop;
        return tmp;
    end function load_ram;

    signal ram1 : ram
-- synthesis translate_off
        := load_ram(INIT_FILE)
-- synthesis translate_on
    ;

    attribute ramstyle : string;
    attribute ramstyle of ram1 : signal is "M10K";

begin
    process(clk)
    begin
        if rising_edge(clk) then
            if we = '1' then
                ram1(to_integer(unsigned(addr))) <= data_in;
            else
                data_out <= ram1(to_integer(unsigned(addr)));
            end if;
        end if;
    end process;
end architecture rtl;