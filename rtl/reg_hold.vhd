library ieee;
use ieee.std_logic_1164.all;

entity reg_hold is
    port (
        clk, rst_n, hold_en, flush : in std_logic;
        instr_in : in std_logic_vector(15 downto 0);
        instr_out : out std_logic_vector(15 downto 0);
        valid_out : out std_logic
    );
end entity reg_hold;

architecture rtl of reg_hold is
begin
    process(clk, rst_n)
    begin
        if rst_n = '0' then
            valid_out <= '0';
        elsif rising_edge(clk) then
            if flush = '1' then
                valid_out <= '0';
            elsif hold_en = '1' then
                valid_out <= '1';
            end if;
        end if;
    end process;

    -- Invalid payload is ignored, so these data flops need no reset or flush.
    process(clk)
    begin
        if rising_edge(clk) and hold_en = '1' then
            instr_out <= instr_in;
        end if;
    end process;
end architecture rtl;
