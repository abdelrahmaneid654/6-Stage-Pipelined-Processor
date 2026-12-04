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
begin
    -- TODO [P4]: Implement MemtoReg MUX and OUT.PORT output logic
end architecture rtl;
