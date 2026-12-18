--------------------------------------------------------------------------------
-- File        : sp_unit.vhd
-- Description : 32-bit Stack Pointer initialized to 4095 (0xFFF) with SP +/- 1.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity sp_unit is
  port (
    clk      : in std_logic;
    rst_n    : in std_logic;
    sp_en    : in std_logic;
    sp_op    : in std_logic;
    sp_out   : out std_logic_vector(31 downto 0);
    sp_next  : out std_logic_vector(31 downto 0)
  );
end entity sp_unit;

architecture rtl of sp_unit is
  signal sp_reg, next_value, step : unsigned(31 downto 0);
begin
  sp_out   <= std_logic_vector(sp_reg);
  -- +1 for POP/RET/RTI and -1 for PUSH/CALL/INT use one carry chain.
  step <= (31 downto 1 => sp_op, 0 => '1');
  next_value <= sp_reg + step;
  sp_next <= std_logic_vector(next_value);
  process (clk, rst_n)begin
    if (rst_n = '0') then
      sp_reg <= unsigned(x"00000" & SP_INIT_VAL);
    elsif (rising_edge(clk)) then

      if sp_en = '1' then
        sp_reg <= next_value;
      end if;

    end if;
  end process;
end architecture rtl;
