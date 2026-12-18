library ieee;
use ieee.std_logic_1164.all;
use work.pkg_cpu.all;

entity stage_mem is
    port (
        clk, rst_n, valid_in, int_save_pc : in std_logic;
        mem_read_in, mem_write_in : in std_logic;
        mem_addr_sel_in : in std_logic_vector(2 downto 0);
        mem_wdata_sel_in : in std_logic;
        vector_read : in std_logic;
        hw_rst_sel : in std_logic_vector(2 downto 0);
        sp_en_in, sp_op_in : in std_logic;
        alu1_val_in : in std_logic_vector(31 downto 0);
        pc_val_in, if_pc_in, interrupt_pc : in std_logic_vector(31 downto 0);
        eff_addr_in : in std_logic_vector(11 downto 0);
        ram_we_out : out std_logic;
        ram_addr_out : out std_logic_vector(11 downto 0);
        ram_wdata_out : out std_logic_vector(31 downto 0);
        mem_busy_out : out std_logic
    );
end entity;

architecture rtl of stage_mem is
    signal sp_value, sp_plus1_value : std_logic_vector(31 downto 0);
    signal sp_en_valid, sp_op_final, mem_active : std_logic;
    signal final_mem_addr_sel : std_logic_vector(2 downto 0);
begin
    sp_en_valid <= (sp_en_in and valid_in) or int_save_pc;
    sp_op_final <= DEC_SP when int_save_pc = '1' else sp_op_in;
    mem_active <= valid_in and (mem_write_in or mem_read_in);
    mem_busy_out <= vector_read or int_save_pc or mem_active;
    ram_we_out <= (mem_write_in and valid_in) or int_save_pc;

    final_mem_addr_sel <= hw_rst_sel when vector_read = '1' else
                          MADDR_SP when int_save_pc = '1' else
                          mem_addr_sel_in when mem_active = '1' else MADDR_PC;

    sp : entity work.sp_unit
        port map (
            clk => clk, rst_n => rst_n, sp_en => sp_en_valid, sp_op => sp_op_final,
            sp_out => sp_value, sp_plus1 => sp_plus1_value
        );

    with final_mem_addr_sel select
        ram_addr_out <= x"000" when MADDR_VEC_0,
                        x"001" when MADDR_VEC_1,
                        x"002" when MADDR_VEC_2,
                        x"003" when MADDR_VEC_3,
                        sp_value(11 downto 0) when MADDR_SP,
                        sp_plus1_value(11 downto 0) when MADDR_SP_PLUS1,
                        eff_addr_in when MADDR_ALU2,
                        if_pc_in(11 downto 0) when others;

    ram_wdata_out <= interrupt_pc when int_save_pc = '1' else
                     pc_val_in when mem_wdata_sel_in = '1' else alu1_val_in;
end architecture;
