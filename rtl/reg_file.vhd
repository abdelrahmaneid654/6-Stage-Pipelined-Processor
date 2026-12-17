--------------------------------------------------------------------------------
-- File        : reg_file.vhd
-- Owner       : [P2] Member 2
-- Description : 8 x 32-bit Register File with 2 read ports, 1 write port, and WB->ID bypass.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity reg_file is
  port (
    clk        : in std_logic;
    rst_n      : in std_logic;
    reg_write  : in std_logic; -- enable signal from the control unit
    read_addr1 : in std_logic_vector(2 downto 0);
    read_addr2 : in std_logic_vector(2 downto 0);
    write_addr : in std_logic_vector(2 downto 0);
    write_data : in std_logic_vector(31 downto 0);
    read_data1 : out std_logic_vector(31 downto 0);
    read_data2 : out std_logic_vector(31 downto 0)
  );
end entity reg_file;

architecture rtl of reg_file is

  type regs_array is array(0 to 7) of std_logic_vector(31 downto 0);
  signal regs : regs_array;

begin
  -- TODO [P2]: Implement 8x32 register array + internal WB -> ID bypass

  process (clk, rst_n)
  begin
    if (rst_n = '0') then
      regs <= (others => (others => '0'));
    elsif (rising_edge(clk)) then
      if (reg_write = '1') then
        regs(to_integer(unsigned(write_addr))) <= write_data;
      end if;
    end if;
  end process;
  read_data1 <= write_data when (reg_write = '1' and read_addr1 = write_addr)
    else
    regs(to_integer(unsigned(read_addr1)));

  read_data2 <= write_data when (reg_write = '1' and read_addr2 = write_addr)
    else
    regs(to_integer(unsigned(read_addr2)));
end architecture rtl;

