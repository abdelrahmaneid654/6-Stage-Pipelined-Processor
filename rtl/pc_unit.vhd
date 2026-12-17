--------------------------------------------------------------------------------
-- File        : pc_unit.vhd
-- Owner       : [P1] Member 1
-- Description : 12-bit Program Counter, PC+1 adder, PC_Src MUX, and Saved_PC register.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity pc_unit is
  port (
    clk          : in std_logic;
    rst_n        : in std_logic;
    pc_write     : in std_logic;
    pc_src       : in std_logic_vector(1 downto 0);
    imm_target   : in std_logic_vector(11 downto 0);
    mem_target   : in std_logic_vector(11 downto 0); -- Mem_result
    pc_out       : out std_logic_vector(11 downto 0);
    pc_plus1_out : out std_logic_vector(11 downto 0)
  );
end entity pc_unit;

architecture rtl of pc_unit is
  signal pc_signal       : std_logic_vector(11 downto 0);
  signal pc_plus1_signal : std_logic_vector(11 downto 0);
  signal next_pc         : std_logic_vector(11 downto 0);

begin
  -- TODO [P1]: Implement PC register, PC+1, Saved_PC, and PC_Src MUX

  pc_plus1_signal <= std_logic_vector(unsigned(pc_signal) + 1);

  with pc_src select
    next_pc <=
    pc_plus1_signal when "00",
    imm_target when "01",
    mem_target when "10",
    pc_plus1_signal when others;

  process (clk, rst_n)
  begin
    if (rst_n = '0') then
      pc_signal       <= (others => '0');
      -- pc_plus1_signal <= (others => '0');

    elsif (rising_edge(clk)) then
      if (pc_write = '1') then
        pc_signal <= next_pc;
      end if;
    end if;
  end process;

  pc_out       <= pc_signal;
  pc_plus1_out <= pc_plus1_signal;

end architecture rtl;

