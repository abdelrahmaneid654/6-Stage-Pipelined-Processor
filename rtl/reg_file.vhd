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
        clk        : in  std_logic;
        rst_n      : in  std_logic;
        reg_write  : in  std_logic;
        read_addr1 : in  std_logic_vector(2 downto 0);
        read_addr2 : in  std_logic_vector(2 downto 0);
        write_addr : in  std_logic_vector(2 downto 0);
        write_data : in  std_logic_vector(31 downto 0);
        read_data1 : out std_logic_vector(31 downto 0);
        read_data2 : out std_logic_vector(31 downto 0)
    );
end entity reg_file;

architecture rtl of reg_file is
begin
    -- TODO [P2]: Implement 8x32 register array + internal WB -> ID bypass
end architecture rtl;
