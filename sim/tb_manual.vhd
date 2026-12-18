library ieee;
use ieee.std_logic_1164.all;

entity tb_manual is
end entity;

architecture sim of tb_manual is

    signal clk      : std_logic := '0';
    signal rst_n    : std_logic := '0';
    signal intr     : std_logic := '0';
    signal in_port  : std_logic_vector(31 downto 0) := (others => '0');
    signal out_port : std_logic_vector(31 downto 0);

begin

    clk <= not clk after 5 ns;

    dut : entity work.processor_top
        generic map (
            INIT_FILE => "my_test.mem"
        )
        port map (
            clk      => clk,
            rst_n    => rst_n,
            intr_in  => intr,
            in_port  => in_port,
            out_port => out_port
        );

    stimulus : process
    begin
        rst_n <= '0';
        wait for 20 ns;

        rst_n <= '1';

        wait;
    end process;

end architecture;