--------------------------------------------------------------------------------
-- File        : sp_unit.vhd
-- Description : 12-bit Stack Pointer initialized to 4095 (0xFFF) with SP +/- 1.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity sp_unit is
<<<<<<< HEAD
  port (
    clk      : in std_logic;
    rst_n    : in std_logic;
    sp_en    : in std_logic;
    sp_op    : in std_logic;
    sp_out   : out std_logic_vector(11 downto 0);
    sp_plus1 : out std_logic_vector(11 downto 0)
  );
=======
    port (
        clk      : in  std_logic;
        rst_n    : in  std_logic;
        sp_en    : in  std_logic;
        sp_op    : in  std_logic;
        sp_out   : out std_logic_vector(31 downto 0);
        sp_plus1 : out std_logic_vector(31 downto 0)
    );
>>>>>>> 0e2a3ae189e1a5c566c60ae8646730fb7ad75dd1
end entity sp_unit;

architecture rtl of sp_unit is
    signal sp_reg: unsigned(31 downto 0);
begin
<<<<<<< HEAD
  -- TODO [P1]: Implement SP register (reset to SP_INIT_VAL) and SP +/- 1
=======
    sp_out<=std_logic_vector(sp_reg);
    sp_plus1<=std_logic_vector(sp_reg + 1) ;
    process(clk,rst_n)begin
        if(rst_n='0')then 
          sp_reg<=x"00000FFF";
        elsif(rising_edge(clk))then

            if(sp_en='1' and sp_op='1')then
                sp_reg<=sp_reg+1;
            elsif (sp_en='1' and sp_op='0')then
                sp_reg<=sp_reg-1;
            end if;    

        end if;
    end process;
>>>>>>> 0e2a3ae189e1a5c566c60ae8646730fb7ad75dd1
end architecture rtl;
