--------------------------------------------------------------------------------
-- File        : stage_ex2.vhd
-- Owner       : [P2] Member 2
-- Description : Stage 4 (Execute 2) wrapping ForwardC MUX, alu2, flag_reg, and Branch gates.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity stage_ex2 is
    port (
        clk               : in  std_logic;
        rst_n             : in  std_logic;
        valid_in          : in  std_logic;
        read_data2_in     : in  std_logic_vector(31 downto 0);
        imm_ext_in        : in  std_logic_vector(31 downto 0);
        flags_alu1_in     : in  std_logic_vector(2 downto 0);
        --flag_en_in        : in  std_logic_vector(2 downto 0);
        jz_in             : in  std_logic;
        jn_in             : in  std_logic;
        jc_in             : in  std_logic;
        call_instr_in     : in  std_logic;
        --store_flags_in    : in  std_logic;
        --restore_flags_in : in  std_logic; 
        fwd_c_sel         : in  std_logic_vector(1 downto 0);
        mem_alu1_val      : in  std_logic_vector(31 downto 0);
        wb_data_val       : in  std_logic_vector(31 downto 0);
        eff_addr_out      : out std_logic_vector(11 downto 0); -- adam edited it also
        ccr_out           : out std_logic_vector(2 downto 0);
        branch_taken      : out std_logic;
        branch_target     : out std_logic_vector(11 downto 0)
    );
end entity stage_ex2;

architecture rtl of stage_ex2 is
    component alu2 is
        port(
        base_reg   : in  std_logic_vector(31 downto 0);
        offset_ext : in  std_logic_vector(31 downto 0);
        eff_addr   : out std_logic_vector(11 downto 0)
        );
    end component;
    signal temp_base_reg: std_logic_vector(31 downto 0);
begin

    alu2_comp: alu2 port map(temp_base_reg,imm_ext_in, eff_addr_out);

    process(all)
begin
    temp_base_reg <= (others => '0');

    if valid_in = '1' then

        if fwd_c_sel = "00" then
            temp_base_reg <= read_data2_in;

        elsif fwd_c_sel = "10" then
            temp_base_reg <= mem_alu1_val;

        else
            temp_base_reg <= wb_data_val;

        end if;

    end if;
end process;

    process(all)
    variable jmp_n, jmp_c, jmp_z : std_logic;
    begin
    -- Defaults
    branch_taken <= '0';
    branch_target <= (others => '0');
    ccr_out <= flags_alu1_in;

    jmp_n := '0';
    jmp_c := '0';
    jmp_z := '0';

    if valid_in = '1' then

        if call_instr_in = '0' then

            jmp_z := jz_in and flags_alu1_in(0);
            jmp_n := jn_in and flags_alu1_in(1);
            jmp_c := jc_in and flags_alu1_in(2);

            if jmp_n = '1' then
                ccr_out <= flags_alu1_in and "110";
            elsif jmp_c = '1' then
                ccr_out <= flags_alu1_in and "101";
            elsif jmp_z = '1' then
                ccr_out <= flags_alu1_in and "011";
            else
                ccr_out <= flags_alu1_in;
            end if;

            branch_taken <= jmp_n or jmp_c or jmp_z;

        else
            branch_taken <= '1';

        end if;

        branch_target <= imm_ext_in(11 downto 0);

    end if;
end process;


    -- TODO [P2]: Connect ForwardC MUX, alu2, flag_reg, and branch resolution logic
end architecture rtl;

