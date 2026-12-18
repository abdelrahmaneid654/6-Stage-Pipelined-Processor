library ieee;
use ieee.std_logic_1164.all;

entity stage_if is
    port (
        clk, rst_n, pc_write, fetch_instr : in std_logic;
        pc_src : in std_logic_vector(1 downto 0);
        imm_target : in std_logic_vector(15 downto 0);
        mem_target, int_return : in std_logic_vector(31 downto 0);
        pc_out : out std_logic_vector(31 downto 0);
        if_valid_out : out std_logic
    );
end entity;

architecture rtl of stage_if is
begin
    pc : entity work.pc_unit
        port map (
            clk => clk, rst_n => rst_n, pc_write => pc_write, pc_src => pc_src,
            imm_target => imm_target, mem_target => mem_target, int_return => int_return, pc_out => pc_out
        );

    process(clk, rst_n)
    begin
        if rst_n = '0' then
            if_valid_out <= '0';
        elsif rising_edge(clk) then
            if_valid_out <= fetch_instr;
        end if;
    end process;
end architecture;
