library ieee;
use ieee.std_logic_1164.all;
use work.pkg_cpu.all;

entity stage_ex2 is
    port (
        valid_in : in std_logic;
        read_data2_in : in std_logic_vector(11 downto 0);
        imm_ext_in : in std_logic_vector(15 downto 0);
        ccr_in : in std_logic_vector(2 downto 0);
        jz_in, jn_in, jc_in, call_instr_in : in std_logic;
        eff_addr_out : out std_logic_vector(11 downto 0);
        clear_flags : out std_logic_vector(2 downto 0);
        branch_taken : out std_logic;
        branch_target : out std_logic_vector(31 downto 0)
    );
end entity;

architecture rtl of stage_ex2 is
begin
    -- EX1 forwards the base before it is latched with this instruction.
    address_adder : entity work.alu2
        port map (base_reg => read_data2_in, offset_ext => imm_ext_in(11 downto 0), eff_addr => eff_addr_out);

    clear_flags(FLAG_Z) <= valid_in and jz_in and ccr_in(FLAG_Z);
    clear_flags(FLAG_N) <= valid_in and jn_in and ccr_in(FLAG_N);
    clear_flags(FLAG_C) <= valid_in and jc_in and ccr_in(FLAG_C);
    branch_taken <= (valid_in and call_instr_in) or
                    clear_flags(FLAG_Z) or clear_flags(FLAG_N) or clear_flags(FLAG_C);
    branch_target <= x"0000" & imm_ext_in;
end architecture;
