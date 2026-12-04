--------------------------------------------------------------------------------
-- File        : forwarding_unit.vhd
-- Owner       : [P4] Member 4
-- Description : Forwarding Unit (ForwardA, ForwardB, ForwardC + Swap_First lock).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity forwarding_unit is
    port (
        id_ex1_rsrc1  : in  std_logic_vector(2 downto 0);
        id_ex1_rsrc2  : in  std_logic_vector(2 downto 0);
        ex1_ex2_valid : in  std_logic;
        ex1_ex2_regwr : in  std_logic;
        ex1_ex2_rdst  : in  std_logic_vector(2 downto 0);
        ex1_ex2_rsrc2 : in  std_logic_vector(2 downto 0);
        swap_first    : in  std_logic;
        ex2_mem_valid : in  std_logic;
        ex2_mem_regwr : in  std_logic;
        ex2_mem_rdst  : in  std_logic_vector(2 downto 0);
        mem_wb_valid  : in  std_logic;
        mem_wb_regwr  : in  std_logic;
        mem_wb_rdst   : in  std_logic_vector(2 downto 0);
        fwd_a_sel     : out std_logic_vector(1 downto 0);
        fwd_b_sel     : out std_logic_vector(1 downto 0);
        fwd_c_sel     : out std_logic_vector(1 downto 0)
    );
end entity forwarding_unit;

architecture rtl of forwarding_unit is
begin
    -- TODO [P4]: Implement ForwardA, ForwardB, ForwardC priority equations
end architecture rtl;
