--------------------------------------------------------------------------------
-- File        : processor_top.vhd
-- Owner       : [P4] Member 4
-- Description : Top-level structural integration of all 6 stages, 5 pipeline registers, ram_m10k, reg_file, hazard_unit, and forwarding_unit.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity processor_top is
    generic (
        INIT_FILE : string := "program.mem"
    );
    port (
        clk      : in  std_logic;
        rst_n    : in  std_logic;
        intr_in  : in  std_logic;
        in_port  : in  std_logic_vector(31 downto 0);
        out_port : out std_logic_vector(31 downto 0)
    );
end entity processor_top;

architecture structural of processor_top is
begin
    -- TODO [P4]: Instantiate ram_m10k, reg_file, the 6 stage_* modules, the 5 reg_* modules, forwarding_unit, and hazard_unit
end architecture structural;
