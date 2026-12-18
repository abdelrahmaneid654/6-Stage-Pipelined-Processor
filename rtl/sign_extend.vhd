--------------------------------------------------------------------------------
-- File        : sign_extend.vhd
-- Owner       : [P2] Member 2
-- Description : Sign-extends 16-bit immediate / offset to 32 bits.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity sign_extend is
  port (
imm_in  : in std_logic_vector(15 downto 0);
imm_out : out std_logic_vector(31 downto 0)
  );
end entity sign_extend;

architecture rtl of sign_extend is
begin
  imm_out <= std_logic_vector(resize(signed(imm_in), 32));
end architecture rtl;
