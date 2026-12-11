--------------------------------------------------------------------------------
-- File        : hazard_unit.vhd
-- Owner       : [P4] Member 4
-- Description : Hazard Detection Unit (Load-Use, Structural, Control Flush, Hold_En).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity hazard_unit is
    port (
        mem_busy          : in  std_logic;
        fetch_imm         : in  std_logic;
        branch_taken      : in  std_logic;
        id_rsrc1          : in  std_logic_vector(2 downto 0);
        id_rsrc2          : in  std_logic_vector(2 downto 0);
        ex1_mem_read      : in  std_logic;
        ex1_rdst          : in  std_logic_vector(2 downto 0);
        ex2_mem_read      : in  std_logic;
        ex2_rdst          : in  std_logic_vector(2 downto 0);
        pc_write          : out std_logic;
        pc_src            : out std_logic_vector(1 downto 0);
        hold_en           : out std_logic;
        direct_instr      : out std_logic;
        if_id_valid_out   : out std_logic;
        id_ex1_valid_out  : out std_logic;
        ex1_ex2_valid_out : out std_logic
    );
end entity hazard_unit;
end entity hazard_unit;

architecture rtl of hazard_unit is
begin
    -- pc_write <= '1' when (branch_taken = '1') else
    --         '0' when (hold_en = '1' or mem_busy = '1' or intr_pending = '1') else
    --         '1';
    -- TODO [P4]: Implement Load-Use, Structural, Control Flush, Hold_En, and Pipeline_busy
end architecture rtl;
