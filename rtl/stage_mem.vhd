library ieee;
use ieee.std_logic_1164.all;
use work.pkg_cpu.all;

entity stage_mem is
    port (
        clk, rst_n, valid_in, int_save_pc : in std_logic;
        mem_read_in, mem_write_in : in std_logic;
        stack_access_in : in std_logic;
        vector_read : in std_logic;
        vector_addr : in std_logic_vector(1 downto 0);
        alu1_val_in : in std_logic_vector(31 downto 0);
        if_pc_in : in std_logic_vector(31 downto 0);
        eff_addr_in : in std_logic_vector(11 downto 0);
        ram_we_out : out std_logic;
        ram_addr_out : out std_logic_vector(11 downto 0);
        ram_wdata_out : out std_logic_vector(31 downto 0);
        mem_busy_out : out std_logic
    );
end entity;

architecture rtl of stage_mem is
    signal sp_value, sp_step_value : std_logic_vector(31 downto 0);
    signal mem_active, push_stack, pop_stack, from_ea, from_pc : std_logic;
begin
    mem_active <= valid_in and (mem_write_in or mem_read_in);
    push_stack <= int_save_pc or (valid_in and stack_access_in and mem_write_in);
    pop_stack <= valid_in and stack_access_in and mem_read_in;
    mem_busy_out <= vector_read or int_save_pc or mem_active;
    ram_we_out <= (mem_write_in and valid_in) or int_save_pc;
    from_ea <= mem_active and not stack_access_in;
    from_pc <= not mem_busy_out;

    sp : entity work.sp_unit
        port map (
            clk => clk, rst_n => rst_n, sp_en => push_stack or pop_stack, sp_op => not pop_stack,
            sp_out => sp_value, sp_next => sp_step_value
        );

    -- Reset and interrupt vector reads own RAM only with the pipeline clear.
    ram_addr_out <= (if_pc_in(11 downto 0) and (11 downto 0 => from_pc)) or
                    (eff_addr_in and (11 downto 0 => from_ea)) or
                    (sp_value(11 downto 0) and (11 downto 0 => push_stack)) or
                    (sp_step_value(11 downto 0) and (11 downto 0 => pop_stack)) or
                    ("0000000000" & (vector_addr and (1 downto 0 => vector_read)));

    ram_wdata_out <= if_pc_in when int_save_pc = '1' else alu1_val_in;
end architecture;
