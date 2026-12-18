library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity stage_ex1 is
    port (
        read_data1_in : in  std_logic_vector(31 downto 0);
        read_data2_in : in  std_logic_vector(31 downto 0);
        input_data, pc_data : in std_logic_vector(31 downto 0);
        use_input, use_pc : in std_logic;
        imm_ext_in    : in  std_logic_vector(31 downto 0);
        alu_src_in    : in  std_logic;
        alu_op_in     : in  std_logic_vector(3 downto 0);
        ccr_in        : in  std_logic_vector(2 downto 0);
        fwd_a_mask    : in  std_logic_vector(3 downto 0);
        fwd_b_mask    : in  std_logic_vector(3 downto 0);
        ex2_alu1_val  : in  std_logic_vector(31 downto 0);
        mem_alu1_val  : in  std_logic_vector(31 downto 0);
        wb_data_val   : in  std_logic_vector(31 downto 0);
        alu1_res_out  : out std_logic_vector(31 downto 0);
        fwd_b_data    : out std_logic_vector(31 downto 0);
        flags_out     : out std_logic_vector(2 downto 0)
    );
end entity stage_ex1;

architecture rtl of stage_ex1 is

    signal alu_a, alu_b : std_logic_vector(31 downto 0);
begin
    select_operand : for i in 0 to 31 generate
        alu_a(i) <= read_data1_in(i) or
                    (fwd_a_mask(1) and wb_data_val(i)) or
                    (fwd_a_mask(2) and ex2_alu1_val(i)) or
                    (fwd_a_mask(3) and mem_alu1_val(i)) or
                    (use_input and input_data(i)) or (use_pc and pc_data(i));
        alu_b(i) <= read_data2_in(i) or
                    (fwd_b_mask(1) and wb_data_val(i)) or
                    (fwd_b_mask(2) and ex2_alu1_val(i)) or
                    (fwd_b_mask(3) and mem_alu1_val(i)) or
                    (alu_src_in and imm_ext_in(i));
    end generate;

    -- LDD/STD select the forwarded register, so the address base can use ALU B.
    fwd_b_data <= alu_b;

    -- ALU1
    ALU1_inst : entity work.alu1
        port map (
            op_a      => alu_a,
            op_b      => alu_b,
            alu_op    => alu_op_in,
            carry_in  => ccr_in(FLAG_C),
            result    => alu1_res_out,
            flags_out => flags_out
        );

end architecture rtl;