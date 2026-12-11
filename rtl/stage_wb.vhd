--------------------------------------------------------------------------------
-- File        : stage_wb.vhd
-- Owner       : [P4] Member 4
-- Description : Stage 6 (Write-Back) implementing MemtoReg MUX and OUT.PORT register.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity stage_wb is
    port (
        clk           : in  std_logic;
        rst_n         : in  std_logic;
        valid_in      : in  std_logic;
        reg_write_in  : in  std_logic;
        mem_to_reg_in : in  std_logic;
        out_en_in     : in  std_logic;

        alu1_val_in   : in  std_logic_vector(31 downto 0);
        mem_data_in   : in  std_logic_vector(31 downto 0);
        write_addr_in : in  std_logic_vector(2 downto 0);
        rf_we_out     : out std_logic;
        rf_waddr_out  : out std_logic_vector(2 downto 0);
        rf_wdata_out  : out std_logic_vector(31 downto 0);
        out_port      : out std_logic_vector(31 downto 0)
    );
end entity stage_wb;
architecture rtl of stage_wb is
    signal out_reg :std_logic_vector(31 downto 0);
begin
    -- TODO [P4]: Implement MemtoReg MUX and OUT.PORT output logic
    rf_waddr_out<=write_addr_in ;
    rf_we_out<=reg_write_in and valid_in;
    out_port<=out_reg;

    with mem_to_reg_in select
        rf_wdata_out<=alu1_val_in when '0',
                    mem_data_in when others;

    process(clk,rst_n)begin
        if(rst_n='0')then
            out_reg<=(others =>'0');
        elsif(rising_edge(clk) )then
            if( valid_in='1' and out_en_in='1')then
            out_reg<=alu1_val_in;
            end if;
        end if;
    end process;
end architecture rtl;
