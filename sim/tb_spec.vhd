library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;
use work.pkg_cpu_storage.all;

entity tb_spec is
    generic (
        TEST_NAME : string := "all_instructions";
        INIT_FILE : string := "work/spec/all_instructions.mem"
    );
end entity;

architecture sim of tb_spec is
    subtype word is std_logic_vector(31 downto 0);
    constant CLOCK_PERIOD : time := 10 ns;
    signal clk : std_logic := '0';
    signal rst_n, intr : std_logic := '0';
    signal in_port : word := x"0000002B";
    signal out_port : word;
    signal done, passed, monitor_failed : boolean := false;
    signal blocked_load, blocked_immediate, independent_issue : natural := 0;
    signal hold_captures, swap_starts, irq_pushes, irq_vectors, irq_loads : natural := 0;
    signal returns, rtis : natural := 0;
    signal ex2_bypasses, mem_bypasses, wb_bypasses : natural := 0;
    signal same_edge_reads : natural := 0;
    signal last_return_pc, last_halt_next : word := (others => '0');
begin
    clk <= not clk after CLOCK_PERIOD / 2;
    dut : entity work.processor_top
        generic map (INIT_FILE => INIT_FILE)
        port map (clk, rst_n, intr, in_port, out_port);

    watchdog : process
    begin
        wait for 3500 ns;
        assert done report TEST_NAME & ": timeout waiting for completion" severity error;
        wait;
    end process;

    monitor : process
        alias pc is << signal .tb_spec.dut.pc : word >>;
        alias halted is << signal .tb_spec.dut.halted : std_logic >>;
        alias halt_ex2 is << signal .tb_spec.dut.halt_ex2 : std_logic >>;
        alias load_use is << signal .tb_spec.dut.hazard.load_use : std_logic >>;
        alias hold_en is << signal .tb_spec.dut.hold_en : std_logic >>;
        alias hold_flush is << signal .tb_spec.dut.hold_flush : std_logic >>;
        alias hold_valid is << signal .tb_spec.dut.hold_valid : std_logic >>;
        alias hold_instr is << signal .tb_spec.dut.hold_instr : std_logic_vector(15 downto 0) >>;
        alias id_valid is << signal .tb_spec.dut.id_valid : std_logic >>;
        alias issue is << signal .tb_spec.dut.decode.issue : std_logic >>;
        alias fetch_imm is << signal .tb_spec.dut.fetch_imm : std_logic >>;
        alias fetch_immediate is << signal .tb_spec.dut.fetch_immediate : std_logic >>;
        alias fetch_instr is << signal .tb_spec.dut.fetch_instr : std_logic >>;
        alias mem_busy is << signal .tb_spec.dut.mem_busy : std_logic >>;
        alias ram_q is << signal .tb_spec.dut.ram_q : word >>;
        alias pc_write is << signal .tb_spec.dut.pc_write : std_logic >>;
        alias pc_src is << signal .tb_spec.dut.pc_src : std_logic_vector(1 downto 0) >>;
        alias branch_target is << signal .tb_spec.dut.branch_target : std_logic_vector(15 downto 0) >>;
        alias swap_first is << signal .tb_spec.dut.decode.swap_first : std_logic >>;
        alias pipeline_empty is << signal .tb_spec.dut.pipeline_empty : std_logic >>;
        alias push_irq is << signal .tb_spec.dut.int_save_pc : std_logic >>;
        alias irq_read is << signal .tb_spec.dut.intr_vector_read : std_logic >>;
        alias irq_load is << signal .tb_spec.dut.intr_load_pc : std_logic >>;
        alias ret_redirect is << signal .tb_spec.dut.return_wb : std_logic >>;
        alias rti_complete is << signal .tb_spec.dut.rti_complete : std_logic >>;
        alias ram_we is << signal .tb_spec.dut.ram_we : std_logic >>;
        alias ram_re is << signal .tb_spec.dut.ram_re : std_logic >>;
        alias fwd_a is << signal .tb_spec.dut.fwd_a_mask : std_logic_vector(3 downto 0) >>;
        alias fwd_b is << signal .tb_spec.dut.fwd_b_mask : std_logic_vector(3 downto 0) >>;
        alias wb_writes is << signal .tb_spec.dut.rf_we : std_logic >>;
        alias wb_dst is << signal .tb_spec.dut.writeback.write_addr_in : std_logic_vector(2 downto 0) >>;
        alias id_src_a is << signal .tb_spec.dut.hazard.id_rsrc1 : std_logic_vector(2 downto 0) >>;
        alias id_use_a is << signal .tb_spec.dut.hazard.id_use_rsrc1 : std_logic >>;
        alias ex1_valid is << signal .tb_spec.dut.hazard.ex1_valid : std_logic >>;
        variable expected_pc, saved_instr_pc : word;
        variable ex1_next_pc, ex2_next_pc : word;
        variable saved_instr : std_logic_vector(15 downto 0);
        variable check_hold, prior_push, prior_vector : boolean := false;

        procedure check(condition : boolean; message : string) is
        begin
            if not condition then
                monitor_failed <= true;
                assert false report TEST_NAME & ": " & message severity error;
            end if;
        end procedure;
    begin
        wait until rising_edge(clk);
        if rst_n = '0' then
            prior_push := false;
            prior_vector := false;
        else
            expected_pc := pc;
            if pc_write = '1' then
                case pc_src is
                    when "00" =>
                        check((fetch_instr xor fetch_immediate) = '1', "PC advanced without a fetch grant");
                        expected_pc := std_logic_vector(unsigned(pc) + 1);
                    when "01" => expected_pc := x"0000" & branch_target;
                    when "10" => expected_pc := ram_q;
                    when "11" => expected_pc := ex2_next_pc;
                    when others => check(false, "invalid PC selector");
                end case;
            end if;
            check(not (mem_busy = '1' and (fetch_instr = '1' or fetch_immediate = '1')),
                  "two owners tried to access the shared RAM");
            if halted = '1' then
                check(pc_write = '0' and ram_we = '0' and ram_re = '0',
                      "halted processor accessed RAM or wrote PC");
            end if;
            if load_use = '1' and hold_flush = '0' then
                blocked_load <= blocked_load + 1;
                check(issue = '0' and pc_write = '0', "load-use must bubble EX1 and hold PC");
            end if;
            if id_valid = '1' and mem_busy = '1' and fetch_imm = '1' and hold_flush = '0' then
                blocked_immediate <= blocked_immediate + 1;
                check(issue = '0' and fetch_immediate = '0', "opcode issued without its immediate");
            end if;
            if issue = '1' and fetch_imm = '0' and mem_busy = '1' then
                independent_issue <= independent_issue + 1;
            end if;
            if issue = '1' and id_use_a = '1' and wb_writes = '1' and id_src_a = wb_dst then
                same_edge_reads <= same_edge_reads + 1;
            end if;
            if ex1_valid = '1' then
                if fwd_a = "0100" or fwd_b = "0100" then
                    ex2_bypasses <= ex2_bypasses + 1;
                end if;
                if fwd_a = "1000" or fwd_b = "1000" then
                    mem_bypasses <= mem_bypasses + 1;
                end if;
                if fwd_a = "0010" or fwd_b = "0010" then
                    wb_bypasses <= wb_bypasses + 1;
                end if;
            end if;
            if swap_first = '1' and issue = '1' then
                swap_starts <= swap_starts + 1;
            end if;
            if halt_ex2 = '1' then
                last_halt_next <= ex2_next_pc;
            end if;
            -- Shadow the two pipeline boundaries for the expected HLT address.
            -- HLT no longer carries an architectural PC payload.
            ex2_next_pc := ex1_next_pc;
            ex1_next_pc := pc;
            if ret_redirect = '1' then
                returns <= returns + 1;
            end if;
            if rti_complete = '1' then
                rtis <= rtis + 1;
            end if;
            if push_irq = '1' then
                check(pipeline_empty = '1' and ram_we = '1', "interrupt pushed before the pipeline drained");
                irq_pushes <= irq_pushes + 1;
                last_return_pc <= pc;
            end if;
            if irq_read = '1' then
                check(prior_push and ram_we = '0' and ram_re = '1', "interrupt vector read was mistimed");
                irq_vectors <= irq_vectors + 1;
            end if;
            if irq_load = '1' then
                check(prior_vector and pc_write = '1', "interrupt PC load did not follow the vector read");
                irq_loads <= irq_loads + 1;
            end if;
            prior_push := push_irq = '1';
            prior_vector := irq_read = '1';

            check_hold := hold_en = '1' or (hold_valid = '1' and hold_flush = '0');
            if hold_en = '1' then
                hold_captures <= hold_captures + 1;
                saved_instr := ram_q(31 downto 16);
                saved_instr_pc := pc;
            elsif check_hold then
                saved_instr := hold_instr;
                saved_instr_pc := pc;
            end if;

            wait for 1 ns;
            check(pc = expected_pc, "wrong PC after rising edge");
            if check_hold then
                check(hold_valid = '1' and hold_instr = saved_instr and pc = saved_instr_pc,
                      "Hold Register lost the instruction, PC, or valid bit");
            end if;
        end if;
    end process;

    stimulus : process
        alias pc is << signal .tb_spec.dut.pc : word >>;
        alias sp is << signal .tb_spec.dut.memory_stage.sp_value : word >>;
        alias ccr is << signal .tb_spec.dut.ccr : std_logic_vector(3 downto 0) >>;
        alias regs is << signal .tb_spec.dut.registers.regs : regs_array >>;
        alias ram is << signal .tb_spec.dut.memory.ram1 : ram_words >>;
        alias halted is << signal .tb_spec.dut.halted : std_logic >>;
        alias load_use is << signal .tb_spec.dut.hazard.load_use : std_logic >>;
        alias pipeline_empty is << signal .tb_spec.dut.pipeline_empty : std_logic >>;
        variable failures : natural := 0;
        variable reset_vector : word := x"00000010";
        variable frozen_pc : word;

        procedure check(condition : boolean; message : string) is
        begin
            if not condition then
                failures := failures + 1;
                assert false report TEST_NAME & ": " & message severity error;
            end if;
        end procedure;

        procedure expect(actual, expected : word; field : string) is
        begin
            check(actual = expected,
                  field & " expected " & to_hstring(expected) & ", got " & to_hstring(actual));
        end procedure;

        procedure reg_value(index, expected : natural) is
        begin
            expect(regs(index), std_logic_vector(to_unsigned(expected, 32)), "R" & integer'image(index));
        end procedure;

        procedure reset_and_boot is
        begin
            rst_n <= '0';
            intr <= '0';
            wait until falling_edge(clk);
            wait until falling_edge(clk);
            expect(pc, x"00000000", "reset PC");
            expect(sp, x"00000FFF", "reset SP");
            expect(out_port, x"00000000", "reset OUT");
            check(ccr = "0000" and halted = '0', "reset failed to clear flags or HLT");
            for index in regs'range loop
                reg_value(index, 0);
            end loop;
            rst_n <= '1';
            wait until falling_edge(clk);
            wait until falling_edge(clk);
            expect(pc, reset_vector, "PC from reset vector");
        end procedure;

        procedure await_halt(halt_successor : word) is
        begin
            loop
                wait until falling_edge(clk);
                exit when halted = '1';
            end loop;
            expect(last_halt_next, halt_successor, "resolved HLT address plus one");
            frozen_pc := pc;
            for cycle in 1 to 8 loop
                wait until falling_edge(clk);
                expect(pc, frozen_pc, "PC while halted");
            end loop;
            check(pipeline_empty = '1', "pipeline did not drain after HLT");
        end procedure;

        procedure check_hlt_state is
        begin
            reg_value(2, 91);
            reg_value(6, 0);
            reg_value(7, 0);
            expect(sp, x"00000FFE", "SP after PUSH");
            expect(ram(200), x"0000005B", "stored data");
            expect(ram(4095), x"0000005B", "stack word");
            expect(out_port, x"0000005B", "older OUT before HLT");
            check(ccr = "0100" and irq_pushes = 0, "HLT state or interrupt count");
        end procedure;
    begin
        if TEST_NAME = "all_instructions" or TEST_NAME = "call_ret" or TEST_NAME = "hardware_irq" then
            reset_vector := x"00010010";
        elsif TEST_NAME = "software_irq" then
            reset_vector := x"00020010";
        end if;
        reset_and_boot;
        if TEST_NAME = "hardware_irq" then
            wait until falling_edge(clk) and load_use = '1';
            intr <= '1';
            for cycle in 1 to 12 loop
                wait until falling_edge(clk);
            end loop;
            intr <= '0';
        end if;

        if TEST_NAME = "all_instructions" then
            await_halt(x"0000007E");
        else
            await_halt(x"00000071");
            reg_value(7, 0);
        end if;
        if TEST_NAME /= "hlt_reset" then
            expect(sp, x"00000FFF", "final SP");
        end if;

        if TEST_NAME = "all_instructions" then
            expect(regs(0), x"FFFE0000", "R0");
            reg_value(1, 18); reg_value(2, 5); reg_value(3, 8);
            reg_value(4, 13); reg_value(5, 300); reg_value(6, 16); reg_value(7, 18);
            expect(ram(299), x"0000000D", "data memory");
            expect(out_port, x"0000FFFF", "final OUT");
            check(ccr = "0000" and returns = 4 and rtis = 2, "final flags or return counts");
        elsif TEST_NAME = "alu_flags" then
            expect(regs(1), x"FFFEFFFF", "R1");
            expect(regs(3), x"00010002", "SUB result");
            expect(regs(4), x"7FFFFFFF", "logical SHR result");
            reg_value(5, 0);
            expect(out_port, x"7FFFFFFF", "final OUT");
            check(ccr = "0110", "CMP must set N and borrow");
        elsif TEST_NAME = "forwarding" then
            reg_value(0, 16#55#); -- Same-edge WB then EX1 register-array read.
            check(same_edge_reads > 0, "WB/write and Decode issue never shared an edge");
            reg_value(3, 11); reg_value(4, 8); reg_value(5, 200); reg_value(6, 11);
            expect(ram(200), x"0000000B", "forwarded store address/data");
            expect(out_port, x"0000000B", "final OUT");
            check(ex2_bypasses > 0 and mem_bypasses > 0 and wb_bypasses > 0,
                  "EX2, MEM and WB forwarding must all be exercised");
        elsif TEST_NAME = "load_use" then
            reg_value(2, 17); reg_value(3, 34); reg_value(4, 34); reg_value(5, 51);
            expect(ram(4095), x"00000022", "stack word");
            expect(out_port, x"00000033", "final OUT");
            check(blocked_load >= 3, "expected load-use stall cycles were not exercised");
        elsif TEST_NAME = "structural" then
            reg_value(3, 3); reg_value(4, 42); reg_value(5, 42);
            expect(ram(200), x"0000001D", "first store");
            expect(ram(201), x"0000002A", "second store");
            expect(out_port, x"0000002A", "final OUT");
            check(blocked_immediate > 0 and independent_issue > 0, "both structural cases must be exercised");
        elsif TEST_NAME = "two_word" then
            expect(regs(1), x"00008000", "zero-extended LDM");
            expect(regs(2), x"00007FF0", "IADD and shifts");
            expect(regs(4), x"00007FF0", "negative-offset LDD");
            expect(ram(200), x"00007FF0", "negative-offset STD");
            expect(out_port, x"00007FF0", "final OUT");
        elsif TEST_NAME = "hold" then
            reg_value(3, 22); reg_value(4, 1); reg_value(5, 25);
            expect(ram(201), x"00000016", "stored result");
            expect(out_port, x"00000019", "final OUT");
            check(blocked_load > 0 and blocked_immediate > 0 and hold_captures >= 2,
                  "both held-opcode causes must be exercised");
        elsif TEST_NAME = "swap" then
            reg_value(1, 17); reg_value(2, 7); reg_value(3, 24);
            expect(out_port, x"00000018", "final OUT");
            check(swap_starts = 2 and blocked_load > 0, "both SWAPs and the preceding POP dependency");
        elsif TEST_NAME = "branches" then
            reg_value(6, 0);
            expect(ram(200), x"00000000", "wrong-path store destination");
            expect(out_port, x"0000000E", "final OUT");
            check(ccr = "0000", "taken branches must clear the tested flags");
        elsif TEST_NAME = "memory_stack" then
            reg_value(3, 49); reg_value(5, 71); reg_value(6, 49);
            expect(ram(200), x"00000031", "negative-offset store");
            expect(ram(4095), x"00000031", "first pushed word");
            expect(ram(4094), x"00000047", "second pushed word");
            expect(out_port, x"00000031", "final OUT");
        elsif TEST_NAME = "call_ret" then
            reg_value(1, 12);
            expect(ram(4095), x"00010012", "full-width outer return address");
            expect(ram(4094), x"00000083", "inner return address");
            expect(out_port, x"0000000C", "final OUT");
            check(returns = 2 and rtis = 0, "CALL/RET redirect count");
        elsif TEST_NAME = "hardware_irq" then
            reg_value(1, 20); reg_value(2, 41); reg_value(3, 1);
            expect(ram(4095), x"00010015", "stacked next PC after admitted ADD");
            expect(last_return_pc, x"00010015", "hardware interrupt return PC");
            expect(out_port, x"00000029", "final OUT");
            check(irq_pushes = 1 and irq_vectors = 1 and irq_loads = 1 and rtis = 1,
                  "held request must be accepted exactly once");
        elsif TEST_NAME = "software_irq" then
            reg_value(2, 7);
            reg_value(1, 11); reg_value(3, 31); reg_value(4, 47); reg_value(5, 9); reg_value(6, 10);
            expect(ram(4095), x"00020015", "full-width stacked INT 1 return address");
            expect(out_port, x"0000000B", "final OUT");
            check(ex2_bypasses > 0 and mem_bypasses > 0 and wb_bypasses > 0,
                  "EX2, MEM and WB forwarding must all be exercised");
            check(irq_pushes = 2 and irq_vectors = 2 and irq_loads = 2 and rtis = 2,
                  "both software vectors must be serviced");
        elsif TEST_NAME = "rti_flags" then
            reg_value(2, 2);
            expect(out_port, x"00000001", "final OUT");
            check(ccr = "0000" and rtis = 2, "both RTIs must restore flags used by the branches");
        elsif TEST_NAME = "hlt_reset" then
            check_hlt_state;
            intr <= '1';
            for cycle in 1 to 12 loop
                wait until falling_edge(clk);
                expect(pc, frozen_pc, "PC with IRQ while halted");
            end loop;
            check_hlt_state;
            rst_n <= '0';
            wait until falling_edge(clk);
            expect(ram(200), x"0000005B", "RAM must survive reset");
            reset_and_boot;
            await_halt(x"00000071");
            check_hlt_state;
        else
            check(false, "unknown test name");
        end if;

        passed <= failures = 0 and not monitor_failed;
        done <= true;
        wait;
    end process;
end architecture;
