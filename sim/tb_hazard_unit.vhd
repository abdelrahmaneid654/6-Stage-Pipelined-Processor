library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

entity tb_hazard_unit is
end entity;

architecture sim of tb_hazard_unit is
    signal mem_busy, fetch_imm, id_valid, ex1_valid, ex2_valid : std_logic := '0';
    signal hold_valid, use_a, use_b, swap_first, serial_int, branch_taken : std_logic := '0';
    signal return_ex2, return_mem, return_wb, stop_fetch, software_flush : std_logic := '0';
    signal intr_pc_write, halt_ex2, halted : std_logic := '0';
    signal pc_write, hold_en, hold_flush, direct_instr, flush_decode : std_logic;
    signal fetch_instr, fetch_immediate, issue, ex1_advance, empty : std_logic;
    signal pc_src : std_logic_vector(1 downto 0);
begin
    dut : entity work.hazard_unit
        port map (
            mem_busy => mem_busy, fetch_imm => fetch_imm, id_valid => id_valid,
            ex1_valid => ex1_valid, ex2_valid => ex2_valid, mem_valid => '0', wb_valid => '0',
            hold_valid => hold_valid, id_use_rsrc1 => use_a, id_use_rsrc2 => use_b,
            id_rsrc1 => "001", id_rsrc2 => "010", ex1_rdst => "001", ex2_rdst => "010",
            ex1_load => '1', ex2_load => '1', swap_first => swap_first, serial_int => serial_int,
            branch_taken => branch_taken, return_ex2 => return_ex2, return_mem => return_mem,
            return_wb => return_wb, stop_fetch => stop_fetch, intr_pc_write => intr_pc_write,
            software_flush => software_flush, booting => '0', reset_pc_write => '0',
            halt_ex2 => halt_ex2, halted => halted, pc_write => pc_write, pc_src => pc_src,
            hold_en => hold_en, hold_flush => hold_flush, direct_instr => direct_instr,
            flush_decode => flush_decode, fetch_instr => fetch_instr, fetch_immediate => fetch_immediate,
            id_ex1_valid_out => issue, ex1_ex2_valid_out => ex1_advance, pipeline_empty => empty, ex1_match => open, ex2_match => open
        );

    stimulus : process
    begin
        wait for 1 ns;
        assert empty = '1' and fetch_instr = '1' and pc_write = '1' severity failure;

        id_valid <= '1';
        ex1_valid <= '1';
        ex2_valid <= '1';
        mem_busy <= '1';
        wait for 1 ns;
        assert issue = '1' and empty = '0' and hold_en = '0' and pc_write = '0'
            report "RAM busy must block fetch without blocking an independent one-word issue"
            severity failure;

        use_a <= '1';
        wait for 1 ns;
        assert hold_en = '1' and issue = '0' and ex1_advance = '1'
            report "EX1 load-use must bubble EX1 while the older load advances" severity failure;

        use_a <= '0';
        use_b <= '1';
        wait for 1 ns;
        assert hold_en = '1' and issue = '0' and ex1_advance = '1'
            report "EX2 load-use on the second operand was missed" severity failure;

        use_b <= '0';
        fetch_imm <= '1';
        stop_fetch <= '1';
        wait for 1 ns;
        assert hold_en = '1' and issue = '0' and pc_write = '0' and fetch_immediate = '0'
            report "A blocked immediate must leave the PC and opcode intact" severity failure;

        mem_busy <= '0';
        hold_valid <= '1';
        wait for 1 ns;
        assert direct_instr = '0' and hold_flush = '1' and issue = '1' and pc_write = '1' and
               fetch_immediate = '1' and fetch_instr = '0'
            report "Interrupt drain must admit the held opcode's immediate" severity failure;

        fetch_imm <= '0';
        swap_first <= '1';
        wait for 1 ns;
        assert issue = '1' and hold_flush = '0' and pc_write = '0' severity failure;
        swap_first <= '0';
        wait for 1 ns;
        assert issue = '1' and hold_flush = '1' and pc_write = '0' severity failure;

        stop_fetch <= '0';
        serial_int <= '1';
        wait for 1 ns;
        assert issue = '1' and pc_write = '0' and fetch_instr = '0'
            report "INT issue must leave its successor in PC for EX1" severity failure;
        serial_int <= '0';

        branch_taken <= '1';
        wait for 1 ns;
        assert pc_write = '1' and pc_src = "01" and flush_decode = '1' and
               ex1_advance = '0' and issue = '0' severity failure;

        branch_taken <= '0';
        return_ex2 <= '1';
        wait for 1 ns;
        assert flush_decode = '1' and pc_write = '0' severity failure;
        return_ex2 <= '0';
        return_mem <= '1';
        wait for 1 ns;
        assert flush_decode = '1' and pc_write = '0' severity failure;
        return_mem <= '0';
        return_wb <= '1';
        wait for 1 ns;
        assert pc_write = '1' and pc_src = "10" and fetch_instr = '0' severity failure;

        return_wb <= '0';
        software_flush <= '1';
        wait for 1 ns;
        assert flush_decode = '1' and issue = '0' and ex1_advance = '0' and
               pc_write = '1' and pc_src = "11" severity failure;

        software_flush <= '0';
        halt_ex2 <= '1';
        wait for 1 ns;
        assert hold_flush = '1' and pc_write = '0' and ex1_advance = '0' severity failure;
        halt_ex2 <= '0';
        halted <= '1';
        stop_fetch <= '0';
        wait for 1 ns;
        assert pc_write = '0' and issue = '0' severity failure;

        halted <= '0';
        stop_fetch <= '1';
        intr_pc_write <= '1';
        wait for 1 ns;
        assert pc_write = '1' and pc_src = "10" and fetch_instr = '0' severity failure;

        report "PASS: hazard arbitration";
        finish;
        wait;
    end process;
end architecture;
