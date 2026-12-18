library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity stage_ex1 is
    port (
        read_data1_in : in  std_logic_vector(31 downto 0);
        read_data2_in : in  std_logic_vector(31 downto 0);
        imm_ext_in    : in  std_logic_vector(31 downto 0);
        alu_src_in    : in  std_logic;
        alu_op_in     : in  std_logic_vector(3 downto 0);
        ccr_in        : in  std_logic_vector(2 downto 0);
        fwd_a_sel     : in  std_logic_vector(1 downto 0);
        fwd_b_sel     : in  std_logic_vector(1 downto 0);
        ex2_alu1_val  : in  std_logic_vector(31 downto 0);
        mem_alu1_val  : in  std_logic_vector(31 downto 0);
        wb_data_val   : in  std_logic_vector(31 downto 0);
        alu1_res_out  : out std_logic_vector(31 downto 0);
        fwd_b_data    : out std_logic_vector(31 downto 0);
        flags_out     : out std_logic_vector(2 downto 0)
    );
end entity stage_ex1;

architecture rtl of stage_ex1 is

    signal forward_a : std_logic_vector(31 downto 0);
    signal forward_b : std_logic_vector(31 downto 0);
    signal alu_b     : std_logic_vector(31 downto 0);
    signal imm_hi    : std_logic_vector(15 downto 0);

begin

    -- Forward A MUX
    with fwd_a_sel select
        forward_a <=
            read_data1_in when "00",
            wb_data_val   when "01",
            ex2_alu1_val  when "10",
            mem_alu1_val  when "11",
            read_data1_in when others;

    -- Forward B MUX
    with fwd_b_sel select
        forward_b <=
            read_data2_in when "00",
            wb_data_val   when "01",
            ex2_alu1_val  when "10",
            mem_alu1_val  when "11",
            read_data2_in when others;

    -- Immediate extension: LDM (the only alu_src='1' + PASS_B instruction)
    -- loads Imm<15:0> zero-extended; all other immediates stay sign-extended.
    imm_hi <= (others => '0') when alu_op_in = ALU_PASS_B
              else (others => imm_ext_in(15));

    -- ALU Source MUX
    alu_b <= (imm_hi & imm_ext_in(15 downto 0)) when alu_src_in = '1'
             else forward_b;

    -- Forwarded register value
    fwd_b_data <= forward_b;

    -- ALU1
    ALU1_inst : entity work.alu1
        port map (
            op_a      => forward_a,
            op_b      => alu_b,
            alu_op    => alu_op_in,
            carry_in  => ccr_in(FLAG_C),
            result    => alu1_res_out,
            flags_out => flags_out
        );

end architecture rtl;
