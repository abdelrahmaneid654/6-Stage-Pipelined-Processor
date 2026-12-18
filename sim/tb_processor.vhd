library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_processor is
end entity;

architecture sim of tb_processor is
    subtype word is std_logic_vector(31 downto 0);
    type output_sequence is array (natural range <>) of natural;
    constant expected : output_sequence :=
        (65554, 12, 7, 13, 43, 13, 18, 5, 18, 16, 18, 5, 18, 13, 5, 102, 103, 18, 5, 65535);
    signal clk : std_logic := '0';
    signal rst_n, intr : std_logic := '0';
    signal in_port : word := x"0000002B";
    signal out_port : word;
begin
    clk <= not clk after 5 ns;
    dut : entity work.processor_top
        generic map (INIT_FILE => "work/processor_test.mem")
        port map (clk => clk, rst_n => rst_n, intr_in => intr, in_port => in_port, out_port => out_port);

    stimulus : process
        alias in_handler is << signal .tb_processor.dut.interrupts.in_handler : std_logic >>;
        alias irq_entry_busy is << signal .tb_processor.dut.stop_fetch : std_logic >>;
        variable output_index, hardware_count, hardware_end_count : natural;
        variable last_output : word;
        variable second_request, busy_at_request : boolean;
    begin
        -- First establish normal behavior, then vary the rising edge of a held
        -- request across the entire program, including the halted state.
        for irq_cycle in 0 to 200 loop
            rst_n <= '0';
            intr <= '0';
            wait until falling_edge(clk);
            wait until falling_edge(clk);
            assert out_port = x"00000000" report "Reset did not clear OUT" severity failure;
            rst_n <= '1';
            last_output := out_port;
            output_index := 0;
            hardware_count := 0;
            hardware_end_count := 0;
            second_request := false;
            busy_at_request := false;

            for cycle in 1 to 300 loop
                if irq_cycle /= 0 and cycle = irq_cycle then
                    busy_at_request := in_handler = '1' or irq_entry_busy = '1';
                    intr <= '1';
                elsif cycle = irq_cycle + 9 then
                    intr <= '0';
                end if;
                -- A second edge during a handler must neither nest nor replay after RTI.
                if irq_cycle = 1 and hardware_count = 1 and not second_request and cycle > 10 then
                    intr <= '1';
                    second_request := true;
                end if;
                wait until falling_edge(clk);
                if out_port /= last_output then
                    last_output := out_port;
                    case out_port is
                        when x"00000065" =>
                            assert hardware_count = hardware_end_count
                                report "Hardware handler nested" severity failure;
                            hardware_count := hardware_count + 1;
                        when x"00000068" =>
                            hardware_end_count := hardware_end_count + 1;
                        when others =>
                            assert output_index < expected'length
                                report "Unexpected output after final OUT: " & to_hstring(out_port)
                                severity failure;
                            assert out_port = std_logic_vector(to_unsigned(expected(output_index), 32))
                                report "IRQ cycle " & integer'image(irq_cycle) & ", simulation cycle " &
                                       integer'image(cycle) & ", output " & integer'image(output_index) &
                                       " expected " & integer'image(expected(output_index)) &
                                       " got " & to_hstring(out_port) severity failure;
                            output_index := output_index + 1;
                    end case;
                end if;
            end loop;

            assert output_index = expected'length
                report "Program failed to complete at IRQ cycle " & integer'image(irq_cycle) &
                       ", completed outputs: " & integer'image(output_index) severity failure;
            assert hardware_count = hardware_end_count severity failure;
            if irq_cycle = 0 or irq_cycle = 200 or busy_at_request then
                assert hardware_count = 0 report "Unexpected IRQ service" severity failure;
            elsif irq_cycle = 1 then
                assert second_request and hardware_count = 1
                    report "Hardware request during the handler nested or replayed" severity failure;
            elsif irq_cycle < 120 then
                assert hardware_count = 1
                    report "Lost or repeated hardware interrupt at IRQ cycle " &
                           integer'image(irq_cycle) severity failure;
            else
                assert hardware_count <= 1 report "Repeated hardware request" severity failure;
            end if;
        end loop;
        report "PASS: baseline and 200 hardware interrupt timings";
        finish;
        wait;
    end process;
end architecture;
