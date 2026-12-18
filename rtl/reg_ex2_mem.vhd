--------------------------------------------------------------------------------
-- File        : reg_ex2_mem.vhd
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use work.pkg_cpu.all;

entity reg_ex2_mem is
    port (
        clk               : in  std_logic;
        rst_n             : in  std_logic;
        alu1_val_in       : in  std_logic_vector(31 downto 0);
        eff_addr_in       : in  std_logic_vector(11 downto 0);
        write_addr_in     : in  std_logic_vector(2 downto 0);
        reg_write_in      : in  std_logic;
        mem_read_in       : in  std_logic;
        mem_write_in      : in  std_logic;
        mem_addr_sel_in   : in  std_logic_vector(2 downto 0);
        out_en_in         : in  std_logic;
        valid_in          : in  std_logic;
        alu1_val_out      : out std_logic_vector(31 downto 0);
        eff_addr_out      : out std_logic_vector(11 downto 0);
        write_addr_out    : out std_logic_vector(2 downto 0);
        reg_write_out     : out std_logic;
        mem_read_out      : out std_logic;
        mem_write_out     : out std_logic;
        mem_addr_sel_out  : out std_logic_vector(2 downto 0);
        out_en_out        : out std_logic;
        valid_out         : out std_logic
    );
end entity reg_ex2_mem;

architecture rtl of reg_ex2_mem is
begin
    process(clk, rst_n)
    begin
        if rst_n = '0' then
            valid_out <= '0';
        elsif rising_edge(clk) then
            valid_out <= valid_in;
        end if;
    end process;

    -- Only validity must reset. Invalid payload cannot change architectural state.
    process(clk)
    begin
        if rising_edge(clk) then
            alu1_val_out      <= alu1_val_in;
            eff_addr_out      <= eff_addr_in;
            write_addr_out    <= write_addr_in;
            reg_write_out     <= reg_write_in;
            mem_read_out      <= mem_read_in;
            mem_write_out     <= mem_write_in;
            mem_addr_sel_out  <= mem_addr_sel_in;
            out_en_out        <= out_en_in;
        end if;
    end process;
end architecture rtl;
