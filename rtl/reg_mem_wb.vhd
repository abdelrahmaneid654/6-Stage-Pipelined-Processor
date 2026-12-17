--------------------------------------------------------------------------------
-- File        : reg_mem_wb.vhd
-- Description : MEM/WB Pipeline Register â€” Total = 39 bits
--               Data (35 bits) + Control (4 bits).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use work.pkg_cpu.all;

entity reg_mem_wb is
    port (
        clk            : in  std_logic;
        rst_n          : in  std_logic;
        -- Data Inputs (35 bits)
        alu1_val_in    : in  std_logic_vector(31 downto 0);
        write_addr_in  : in  std_logic_vector(2 downto 0);
        -- Control Inputs (4 bits)
        reg_write_in   : in  std_logic;
        mem_to_reg_in  : in  std_logic;
        out_en_in      : in  std_logic;
        is_ret_in      : in  std_logic;
        valid_in       : in  std_logic;
        -- Data Outputs (35 bits)
        alu1_val_out   : out std_logic_vector(31 downto 0);
        write_addr_out : out std_logic_vector(2 downto 0);
        -- Control Outputs (4 bits)
        reg_write_out  : out std_logic;
        mem_to_reg_out : out std_logic;
        out_en_out     : out std_logic;
        is_ret_out     : out std_logic;
        valid_out      : out std_logic
    );
end entity reg_mem_wb;

architecture rtl of reg_mem_wb is
begin
    process(clk, rst_n)
    begin
        if rst_n = '0' then
            alu1_val_out   <= (others => '0');
            write_addr_out <= (others => '0');
            reg_write_out  <= '0';
            mem_to_reg_out <= '0';
            out_en_out     <= '0';
            is_ret_out     <= '0';
            valid_out      <= '0';
        elsif rising_edge(clk) then
            alu1_val_out   <= alu1_val_in;
            write_addr_out <= write_addr_in;
            reg_write_out  <= reg_write_in;
            mem_to_reg_out <= mem_to_reg_in;
            out_en_out     <= out_en_in;
            is_ret_out     <= is_ret_in;
            valid_out      <= valid_in;
        end if;
    end process;
end architecture rtl;

