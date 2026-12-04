--------------------------------------------------------------------------------
-- File        : stage_ex1.vhd
-- Owner       : [P2] Member 2
-- Description : Stage 3 (Execute 1) wrapping ForwardA/B MUXes, Alu_src MUX, and alu1.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity stage_ex1 is
    port (
        read_data1_in : in  std_logic_vector(31 downto 0);
        read_data2_in : in  std_logic_vector(31 downto 0);
        imm_ext_in    : in  std_logic_vector(31 downto 0);
        alu_src_in    : in  std_logic;
        alu_op_in     : in  std_logic_vector(3 downto 0);
        ccr_in        : in  std_logic_vector(2 downto 0);
        fwd_a_sel     : in  std_logic_vector(1 downto 0);
        fwd_b_sel     : in  std_logic_vector(1 downto 0);
        ex2_alu1_val  : in  std_logic_vector(31 downto 0);
        mem_alu1_val  : in  std_logic_vector(31 downto 0);
        wb_data_val   : in  std_logic_vector(31 downto 0);
        alu1_res_out  : out std_logic_vector(31 downto 0);
        fwd_b_data    : out std_logic_vector(31 downto 0);
        flags_out     : out std_logic_vector(2 downto 0)
    );
end entity stage_ex1;

architecture rtl of stage_ex1 is
begin
    -- TODO [P2]: Connect ForwardA/B MUXes, Alu_src MUX, and alu1
end architecture rtl;
