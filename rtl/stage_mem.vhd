--------------------------------------------------------------------------------
-- File        : stage_mem.vhd
-- Owner       : [P1] Member 1
-- Description : Stage 5 (Memory Access) wrapping sp_unit and unified RAM Address/Data MUXes.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity stage_mem is
    port (
        clk              : in  std_logic;
        rst_n            : in  std_logic;
        valid_in         : in  std_logic;
        mem_read_in      : in  std_logic;
        mem_write_in     : in  std_logic;
        mem_addr_sel_in  : in  std_logic_vector(2 downto 0);
        mem_wdata_sel_in : in  std_logic;
        sp_en_in         : in  std_logic;
        sp_op_in         : in  std_logic;
        alu1_val_in      : in  std_logic_vector(31 downto 0);
        eff_addr_in      : in  std_logic_vector(31 downto 0);
        pc_val_in        : in  std_logic_vector(11 downto 0);
        if_pc_in         : in  std_logic_vector(11 downto 0);
        ram_we_out       : out std_logic;
        ram_addr_out     : out std_logic_vector(11 downto 0);
        ram_wdata_out    : out std_logic_vector(31 downto 0);
        mem_busy_out     : out std_logic
    );
end entity stage_mem;

architecture rtl of stage_mem is
begin
    -- TODO [P1]: Instantiate sp_unit and implement Mem_Addr_Sel & Mem_WData_Sel MUXes
end architecture rtl;
