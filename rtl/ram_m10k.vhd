--------------------------------------------------------------------------------
-- File        : ram_m10k.vhd
-- Description : Unified 4096 x 32-bit Synchronous M10K Memory (Von-Neumann).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;
use work.pkg_cpu_storage.ram_words;
use std.textio.all;

entity ram_m10k is
    generic (
        INIT_FILE : string := "program.mem";
        MIF_FILE : string := "program.mif"
    );
    port (
        clk      : in  std_logic;
        we       : in  std_logic;
        addr     : in  std_logic_vector(11 downto 0);
        data_in  : in  std_logic_vector(31 downto 0);
        data_out : out std_logic_vector(31 downto 0);
        re       : in  std_logic := '1'
    );
end entity ram_m10k;

architecture rtl of ram_m10k is
    -- synthesis translate_off
    -- Each line contains one 32-bit hexadecimal word, starting at address zero.
    impure function initialize return ram_words is
        file image : text;
        variable status : file_open_status;
        variable row : line;
        variable contents : ram_words := (others => (others => '0'));
        variable word_value : std_logic_vector(31 downto 0);
        variable good : boolean;
    begin
        if INIT_FILE'length = 0 then
            return contents;
        end if;
        file_open(status, image, INIT_FILE, read_mode);
        if status = open_ok then
            for address in contents'range loop
                exit when endfile(image);
                readline(image, row);
                hread(row, word_value, good);
                assert good report "Invalid hexadecimal word in " & INIT_FILE severity failure;
                contents(address) := word_value;
            end loop;
            assert endfile(image) report "Memory image exceeds RAM depth" severity failure;
            file_close(image);
        else
            report "Memory image unavailable: " & INIT_FILE severity warning;
        end if;
        return contents;
    end function;
    -- synthesis translate_on

    signal ram1 : ram_words
    -- synthesis translate_off
        := initialize
    -- synthesis translate_on
        ;
    attribute ramstyle : string;
    attribute ram_init_file : string;
    attribute ramstyle of ram1 : signal is "M10K";
    attribute ram_init_file of ram1 : signal is MIF_FILE;
begin
    process(clk) begin
        if(rising_edge(clk))then
            if(we='1')then
                ram1(to_integer(unsigned(addr)))<=data_in;
            elsif re = '1' then
                data_out<=ram1(to_integer(unsigned(addr)));
            end if;
        end if;
    end process;
end architecture rtl;
