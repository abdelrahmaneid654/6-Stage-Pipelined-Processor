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
        id_ex1_rsrc1          : in  std_logic_vector(2 downto 0);
        id_ex1_rsrc2          : in  std_logic_vector(2 downto 0);
        id_ex1_alu_src        : in  std_logic;
        id_ex1_is_swap_second : in  std_logic;
        ex1_ex2_valid         : in  std_logic;
        ex1_ex2_regwr         : in  std_logic;
        ex1_ex2_mem_read      : in  std_logic;
        ex1_ex2_rdst          : in  std_logic_vector(2 downto 0);
        ex1_ex2_rsrc2         : in  std_logic_vector(2 downto 0);
        ex1_ex2_is_swap_first : in  std_logic;
        ex2_mem_valid         : in  std_logic;
        ex2_mem_regwr         : in  std_logic;
        ex2_mem_mem_read      : in  std_logic;
        ex2_mem_rdst          : in  std_logic_vector(2 downto 0);
        -- ex2_mem_is_swap_first : in  std_logic;
        mem_wb_valid          : in  std_logic;
        mem_wb_regwr          : in  std_logic;
        mem_wb_rdst           : in  std_logic_vector(2 downto 0);
        -- mem_wb_is_swap_first  : in  std_logic;
        fwd_a_sel             : out std_logic_vector(1 downto 0);
        fwd_b_sel             : out std_logic_vector(1 downto 0);
        fwd_c_sel             : out std_logic_vector(1 downto 0)
    );
end entity forwarding_unit;
architecture rtl of forwarding_unit is
    signal is_swap1 : std_logic;
begin
    is_swap<=id_ex1_is_swap_second and ex1_ex2_is_swap_first ; -- to prevent self foward while swapping


    --fwd_a_sel
    process(all)begin
        if((ex1_ex2_rdst=id_ex1_rsrc1)and ex1_ex2_regwr ='1' and ex1_ex2_valid='1'and is_swap='0' and ex1_ex2_mem_read='0')then
            fwd_a_sel<="10"; -- EX2_Alu1
        elsif((ex2_mem_rdst=id_ex1_rsrc1)and ex2_mem_regwr ='1' and ex2_mem_valid='1'and ex2_mem_mem_read='0')then
            fwd_a_sel<="11"; --MEM_Alu1
        elsif((mem_wb_rdst=id_ex1_rsrc1)and mem_wb_regwr ='1' and mem_wb_valid='1')then
            fwd_a_sel<="01"; --WB_Result
        else
            fwd_a_sel<="00"; --Read_data1
        end if;
    end process;


    --fwd_b_sel
    process(all)begin
        if((ex1_ex2_rdst=id_ex1_rsrc2)and ex1_ex2_regwr ='1' and ex1_ex2_valid='1'and is_swap='0' and ex1_ex2_mem_read='0' and id_ex1_alu_src='0')then
            fwd_b_sel<="10"; -- EX2_Alu1
        elsif((ex2_mem_rdst=id_ex1_rsrc2)and ex2_mem_regwr ='1' and ex2_mem_valid='1'and ex2_mem_mem_read='0' and id_ex1_alu_src='0')then
            fwd_b_sel<="11"; --MEM_Alu1
        elsif((mem_wb_rdst=id_ex1_rsrc2)and mem_wb_regwr ='1' and mem_wb_valid='1' and id_ex1_alu_src='0')then
            fwd_b_sel<="01"; --WB_Result
        else
            fwd_b_sel<="00"; --Read_data1
        end if;
    end process;

    --fwd_c_sel
    process(all)begin
        if((ex2_mem_rdst=ex1_ex2_rsrc2)and ex2_mem_regwr ='1' and ex2_mem_valid='1' and ex2_mem_mem_read='0')then
            fwd_c_sel<="10"; -- MEM_Alu1
        elsif((mem_wb_rdst=ex1_ex2_rsrc2)and mem_wb_regwr ='1' and mem_wb_valid='1')then
            fwd_c_sel<="01"; --WB_Result
        else
            fwd_c_sel<="00"; --Read_data2
        end if;
    end process;
end architecture rtl;
