--------------------------------------------------------------------------------
-- File        : reg_file.vhd
-- Owner       : [P2] Member 2
-- Description : 8 x 32-bit Register File with two asynchronous read ports and one synchronous write port.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;
use work.pkg_cpu_storage.regs_array;

entity reg_file is
  port (
    clk        : in std_logic;
    rst_n      : in std_logic;
    reg_write  : in std_logic; -- enable signal from the control unit
    read_en1, read_en2 : in std_logic;
    read_addr1 : in std_logic_vector(2 downto 0);
    read_addr2 : in std_logic_vector(2 downto 0);
    write_addr : in std_logic_vector(2 downto 0);
    write_data : in std_logic_vector(31 downto 0);
    read_data1 : out std_logic_vector(31 downto 0);
    read_data2 : out std_logic_vector(31 downto 0)
  );
end entity reg_file;

architecture rtl of reg_file is

  signal regs : regs_array;
  signal select_row1, select_row2 : std_logic_vector(0 to 7);

begin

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
  -- Fold the read enable into the address decoder so operand selection
  -- does not need to gate another 32-bit register-file result.
  decode_rows : for row in regs'range generate
    select_row1(row) <= read_en1 when read_addr1 = std_logic_vector(to_unsigned(row, 3)) else '0';
    select_row2(row) <= read_en2 when read_addr2 = std_logic_vector(to_unsigned(row, 3)) else '0';
  end generate;

  process(all)
    variable data1, data2 : std_logic_vector(31 downto 0);
  begin
    data1 := (others => '0');
    data2 := (others => '0');
    for row in regs'range loop
      data1 := data1 or (regs(row) and (31 downto 0 => select_row1(row)));
      data2 := data2 or (regs(row) and (31 downto 0 => select_row2(row)));
    end loop;
    read_data1 <= data1;
    read_data2 <= data2;
  end process;
end architecture rtl;
