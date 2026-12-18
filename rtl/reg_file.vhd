--------------------------------------------------------------------------------
-- File        : reg_file.vhd
-- Description : 8 x 32-bit Register File, 2 read ports, 1 write port,
--               WB->ID bypass.
--
-- USE_MLAB = true  : two identical copies of the array (one per read port) are
--                    inferred as MLAB LUT-RAM with asynchronous read. This is
--                    much smaller than 256 flip-flops + two 8:1 mux trees.
--                    Trade-off: RAM cannot be cleared by rst_n. Registers hold
--                    0 only at power-up / start of simulation (initial value).
-- USE_MLAB = false : original flip-flop version (rst_n clears all registers).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity reg_file is
  port (
    clk        : in std_logic;
    rst_n      : in std_logic;
    reg_write  : in std_logic;
    read_addr1 : in std_logic_vector(2 downto 0);
    read_addr2 : in std_logic_vector(2 downto 0);
    write_addr : in std_logic_vector(2 downto 0);
    write_data : in std_logic_vector(31 downto 0);
    read_data1 : out std_logic_vector(31 downto 0);
    read_data2 : out std_logic_vector(31 downto 0)
  );
end entity reg_file;

architecture rtl of reg_file is
  constant USE_MLAB : boolean := true;

  type regs_array is array(0 to 7) of std_logic_vector(31 downto 0);

  -- "regs" keeps the same name as before so existing wave do-files still work
  signal regs   : regs_array := (others => (others => '0'));
  signal regs_b : regs_array := (others => (others => '0')); -- 2nd read port copy

  attribute ramstyle : string;
  attribute ramstyle of regs   : signal is "MLAB, no_rw_check";
  attribute ramstyle of regs_b : signal is "MLAB, no_rw_check";

  signal raw1 : std_logic_vector(31 downto 0);
  signal raw2 : std_logic_vector(31 downto 0);
begin

  gen_mlab : if USE_MLAB generate
    process (clk)
    begin
      if rising_edge(clk) then
        if reg_write = '1' then
          regs  (to_integer(unsigned(write_addr))) <= write_data;
          regs_b(to_integer(unsigned(write_addr))) <= write_data;
        end if;
      end if;
    end process;

    raw1 <= regs  (to_integer(unsigned(read_addr1)));
    raw2 <= regs_b(to_integer(unsigned(read_addr2)));
  end generate;

  gen_ff : if not USE_MLAB generate
    process (clk, rst_n)
    begin
      if rst_n = '0' then
        regs <= (others => (others => '0'));
      elsif rising_edge(clk) then
        if reg_write = '1' then
          regs(to_integer(unsigned(write_addr))) <= write_data;
        end if;
      end if;
    end process;

    raw1 <= regs(to_integer(unsigned(read_addr1)));
    raw2 <= regs(to_integer(unsigned(read_addr2)));
  end generate;

  -- WB -> ID bypass (unchanged behaviour)
  read_data1 <= write_data when (reg_write = '1' and read_addr1 = write_addr) else raw1;
  read_data2 <= write_data when (reg_write = '1' and read_addr2 = write_addr) else raw2;

end architecture rtl;