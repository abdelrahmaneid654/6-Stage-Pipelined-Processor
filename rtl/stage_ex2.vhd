--------------------------------------------------------------------------------
-- File        : stage_ex2.vhd
-- Owner       : [P2] Member 2
-- Description : Stage 4 (Execute 2) wrapping ForwardC MUX, alu2, flag_reg, and Branch gates.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity stage_ex2 is
    port (
        clk               : in  std_logic;
        rst_n             : in  std_logic;
        valid_in          : in  std_logic;
        read_data2_in     : in  std_logic_vector(31 downto 0);
        imm_ext_in        : in  std_logic_vector(31 downto 0);
        flags_alu1_in     : in  std_logic_vector(2 downto 0);
        flag_en_in        : in  std_logic_vector(2 downto 0);
        jz_in             : in  std_logic;
        jn_in             : in  std_logic;
        jc_in             : in  std_logic;
        call_instr_in     : in  std_logic;
        store_flags_in    : in  std_logic;
        preserve_flags_in : in  std_logic;
        fwd_c_sel         : in  std_logic_vector(1 downto 0);
        mem_alu1_val      : in  std_logic_vector(31 downto 0);
        wb_data_val       : in  std_logic_vector(31 downto 0);
        eff_addr_out      : out std_logic_vector(31 downto 0);
        ccr_out           : out std_logic_vector(2 downto 0);
        branch_taken      : out std_logic;
        branch_target     : out std_logic_vector(11 downto 0)
    );
end entity stage_ex2;

architecture rtl of stage_ex2 is
begin
    -- TODO [P2]: Connect ForwardC MUX, alu2, flag_reg, and branch resolution logic
end architecture rtl;
