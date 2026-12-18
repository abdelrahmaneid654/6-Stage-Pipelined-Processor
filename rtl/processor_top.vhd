library ieee;
use ieee.std_logic_1164.all;
use work.pkg_cpu.all;

entity processor_top is
    generic (
        INIT_FILE : string := "program.mem";
        MIF_FILE : string := "program.mif"
    );
    port (
        clk, rst_n, intr_in : in std_logic;
        in_port : in std_logic_vector(31 downto 0);
        out_port : out std_logic_vector(31 downto 0)
    );
end entity processor_top;

architecture structural of processor_top is
    subtype word is std_logic_vector(31 downto 0);
    subtype address is std_logic_vector(11 downto 0);
    subtype reg_addr is std_logic_vector(2 downto 0);

    type ex1_bundle is record
        read_data1 : word;
        read_data2 : word;
        pc_val : word;
        write_addr : reg_addr;
        rsrc1_addr : reg_addr;
        rsrc2_addr : reg_addr;
        reg_write : std_logic;
        mem_to_reg : std_logic;
        mem_read : std_logic;
        mem_write : std_logic;
        mem_addr_sel : reg_addr;
        mem_wdata_sel : std_logic;
        sp_en : std_logic;
        sp_op : std_logic;
        alu_src : std_logic;
        alu_op : std_logic_vector(3 downto 0);
        flag_en : reg_addr;
        jz : std_logic;
        jn : std_logic;
        jc : std_logic;
        call_instr : std_logic;
        is_interrupt : std_logic;
        preserve_flags : std_logic;
        out_en : std_logic;
        swap_first : std_logic;
        use_src1 : std_logic;
        valid : std_logic;
    end record;
    signal ex1 : ex1_bundle;

    type ex2_bundle is record
        read_data2 : word;
        pc_val : word;
        write_addr : reg_addr;
        reg_write : std_logic;
        mem_to_reg : std_logic;
        mem_read : std_logic;
        mem_write : std_logic;
        mem_addr_sel : reg_addr;
        mem_wdata_sel : std_logic;
        sp_en : std_logic;
        sp_op : std_logic;
        flag_en : reg_addr;
        jz : std_logic;
        jn : std_logic;
        jc : std_logic;
        call_instr : std_logic;
        is_interrupt : std_logic;
        preserve_flags : std_logic;
        out_en : std_logic;
        swap_first : std_logic;
        valid : std_logic;
        alu1_val : word;
    end record;
    signal ex2 : ex2_bundle;

    type mem_bundle is record
        alu1_val : word;
        eff_addr : address;
        pc_val : word;
        write_addr : reg_addr;
        reg_write : std_logic;
        mem_to_reg : std_logic;
        mem_read : std_logic;
        mem_write : std_logic;
        mem_addr_sel : reg_addr;
        mem_wdata_sel : std_logic;
        sp_en : std_logic;
        sp_op : std_logic;
        out_en : std_logic;
        valid : std_logic;
    end record;
    signal mem : mem_bundle;

    type wb_bundle is record
        alu1_val : word;
        write_addr : reg_addr;
        reg_write : std_logic;
        mem_to_reg : std_logic;
        out_en : std_logic;
        valid : std_logic;
    end record;
    signal wb : wb_bundle;
    signal id : ex1_bundle;
    type boot_state is (ResetRead, ResetLoad, Running);
    signal boot : boot_state;
    signal booting, reset_read, reset_pc_write : std_logic;
    signal ram_addr, eff_addr : address;
    signal pc, fetched_pc, hold_pc, interrupt_pc : word;
    signal branch_target : word;
    signal ram_q, ram_d, instr, hold_instr, rf_a, wb_result : word;
    signal immediate, alu_immediate, immediate_raw, ex2_immediate, ex1_result, ex1_forward_b : word;
    signal ram_we, ram_re, fetch_instr, fetch_immediate, immediate_response, fetched_valid : std_logic;
    signal pc_write, hold_en, hold_flush, hold_valid, direct_instr, flush_decode : std_logic;
    signal id_valid, ex1_to_ex2, ex2_to_mem, use_src2, fetch_imm, mem_busy : std_logic;
    signal id_hlt, ex1_hlt, ex2_hlt, halt_ex2, halted : std_logic;
    signal ex1_index, ex2_index : std_logic;
    signal ex1_flags, ex2_flags, flag_mask, clear_flags : reg_addr;
    signal ccr : std_logic_vector(3 downto 0);
    signal branch_taken, return_ex2, return_mem, return_wb, rti_complete : std_logic;
    signal mem_rti, wb_rti, rf_we : std_logic;
    signal pipeline_empty, stop_fetch, software_int, software_flush : std_logic;
    signal int_save_pc, intr_vector_read, intr_load_pc : std_logic;
    signal intr_vector, mem_vector : reg_addr;
    signal intr_vector_code, pc_src, fwd_a, fwd_b : std_logic_vector(1 downto 0);
begin
    booting <= '0' when boot = Running else '1';
    reset_read <= '1' when boot = ResetRead else '0';
    reset_pc_write <= '1' when boot = ResetLoad else '0';
    process(clk, rst_n)
    begin
        if rst_n = '0' then
            boot <= ResetRead;
            halted <= '0';
            immediate_response <= '0';
            ex1_index <= '0';
            ex2_index <= '0';
            ex1_hlt <= '0';
            ex2_hlt <= '0';
            mem_rti <= '0';
            wb_rti <= '0';
            return_mem <= '0';
            return_wb <= '0';
            ex2_immediate <= (others => '0');
            ex2_flags <= (others => '0');
        elsif rising_edge(clk) then
            case boot is
                when ResetRead => boot <= ResetLoad;
                when ResetLoad => boot <= Running;
                when Running => null;
            end case;
            if halt_ex2 = '1' then
                halted <= '1';
            end if;
            immediate_response <= fetch_immediate;
            ex1_index <= instr(16);
            ex2_index <= ex1_index;
            ex1_hlt <= id_hlt;
            ex2_hlt <= ex1_hlt;
            mem_rti <= ex2.preserve_flags;
            wb_rti <= mem_rti;
            return_mem <= return_ex2;
            return_wb <= return_mem;
            ex2_immediate <= immediate;
            ex2_flags <= ex1_flags;
        end if;
    end process;

    halt_ex2 <= ex2.valid and ex2_hlt;
    return_ex2 <= ex2.valid and ex2.mem_read and ex2.sp_en and not ex2.reg_write;
    rti_complete <= return_wb and wb_rti;
    software_int <= ex2.valid and ex2.is_interrupt;
    ex2_to_mem <= ex2.valid and not software_flush;

    hazard : entity work.hazard_unit
        port map (
            mem_busy => mem_busy, fetch_imm => fetch_imm, id_valid => id_valid,
            ex1_valid => ex1.valid, ex2_valid => ex2.valid, mem_valid => mem.valid,
            wb_valid => wb.valid, hold_valid => hold_valid, id_use_rsrc1 => id.use_src1,
            id_use_rsrc2 => use_src2, id_rsrc1 => id.rsrc1_addr, id_rsrc2 => id.rsrc2_addr,
            ex1_rdst => ex1.write_addr, ex2_rdst => ex2.write_addr,
            ex1_load => ex1.mem_to_reg, ex2_load => ex2.mem_to_reg, swap_first => id.swap_first,
            branch_taken => branch_taken, return_ex2 => return_ex2, return_mem => return_mem,
            return_wb => return_wb, stop_fetch => stop_fetch, intr_pc_write => intr_load_pc,
            software_flush => software_flush, booting => booting, reset_pc_write => reset_pc_write,
            halt_ex2 => halt_ex2, halted => halted, pc_write => pc_write, pc_src => pc_src,
            hold_en => hold_en, hold_flush => hold_flush, direct_instr => direct_instr,
            flush_decode => flush_decode, fetch_instr => fetch_instr, fetch_immediate => fetch_immediate,
            id_ex1_valid_out => id.valid, ex1_ex2_valid_out => ex1_to_ex2,
            pipeline_empty => pipeline_empty
        );

    interrupts : entity work.interrupt_unit
        port map (
            clk => clk, rst_n => rst_n, intr_in => intr_in, enabled => not (booting or halted or halt_ex2),
            pipeline_empty => pipeline_empty, software_int => software_int,
            software_index => ex2_index, rti_complete => rti_complete, next_pc => pc,
            software_pc => ex2.pc_val, stop_fetch => stop_fetch, software_flush => software_flush,
            int_save_pc => int_save_pc, load_pc => intr_load_pc, vector_read => intr_vector_read,
            vector_sel => intr_vector_code, return_pc => interrupt_pc
        );

    fetch : entity work.stage_if
        port map (
            clk => clk, rst_n => rst_n, pc_write => pc_write, fetch_instr => fetch_instr,
            pc_src => pc_src, imm_target => branch_target, mem_target => ram_q,
            pc_out => pc, fetched_pc => fetched_pc, if_valid_out => fetched_valid
        );

    hold : entity work.reg_hold
        port map (
            clk => clk, rst_n => rst_n, hold_en => hold_en, flush => hold_flush,
            instr_in => ram_q, pc_in => fetched_pc, valid_in => fetched_valid,
            instr_out => hold_instr, pc_out => hold_pc, valid_out => hold_valid
        );

    decode : entity work.stage_id
        port map (
            clk => clk, rst_n => rst_n, if_valid_in => fetched_valid, hold_valid_in => hold_valid,
            direct_instr => direct_instr, issue => id.valid, flush => flush_decode,
            ram_instr_in => ram_q, hold_instr_in => hold_instr, fetched_pc => fetched_pc,
            hold_pc => hold_pc, rf_rdata1 => rf_a, in_port_data => in_port,
            instr_out => instr, read_data1_out => id.read_data1,
            pc_val_out => id.pc_val, rf_raddr1 => id.rsrc1_addr, rf_raddr2 => id.rsrc2_addr,
            write_addr_out => id.write_addr, reg_write => id.reg_write, mem_to_reg => id.mem_to_reg,
            mem_read => id.mem_read, mem_write => id.mem_write, mem_addr_sel => id.mem_addr_sel,
            mem_wdata_sel => id.mem_wdata_sel, sp_en => id.sp_en, sp_op => id.sp_op,
            alu_src => id.alu_src, alu_op => id.alu_op, flag_en => id.flag_en, jz => id.jz,
            jn => id.jn, jc => id.jc, call_instr => id.call_instr, is_interrupt => id.is_interrupt,
            restore_flags => id.preserve_flags, out_en => id.out_en, swap_first => id.swap_first,
            is_hlt => id_hlt, fetch_imm => fetch_imm, id_valid_raw => id_valid,
            use_src1 => id.use_src1, use_src2 => use_src2
        );

    registers : entity work.reg_file
        port map (
            clk => clk, rst_n => rst_n, reg_write => rf_we,
            read_addr1 => id.rsrc1_addr, read_addr2 => id.rsrc2_addr,
            write_addr => wb.write_addr, write_data => wb_result,
            read_data1 => rf_a, read_data2 => id.read_data2
        );

    reg_id_ex1_inst : entity work.reg_id_ex1
        port map (
            clk => clk, rst_n => rst_n, en => '1', flush => flush_decode,
            read_data1_in => id.read_data1, read_data1_out => ex1.read_data1,
            read_data2_in => id.read_data2, read_data2_out => ex1.read_data2,
            pc_val_in => id.pc_val, pc_val_out => ex1.pc_val,
            write_addr_in => id.write_addr, write_addr_out => ex1.write_addr,
            rsrc1_addr_in => id.rsrc1_addr, rsrc1_addr_out => ex1.rsrc1_addr,
            rsrc2_addr_in => id.rsrc2_addr, rsrc2_addr_out => ex1.rsrc2_addr,
            reg_write_in => id.reg_write, reg_write_out => ex1.reg_write,
            mem_to_reg_in => id.mem_to_reg, mem_to_reg_out => ex1.mem_to_reg,
            mem_read_in => id.mem_read, mem_read_out => ex1.mem_read,
            mem_write_in => id.mem_write, mem_write_out => ex1.mem_write,
            mem_addr_sel_in => id.mem_addr_sel, mem_addr_sel_out => ex1.mem_addr_sel,
            mem_wdata_sel_in => id.mem_wdata_sel, mem_wdata_sel_out => ex1.mem_wdata_sel,
            sp_en_in => id.sp_en, sp_en_out => ex1.sp_en,
            sp_op_in => id.sp_op, sp_op_out => ex1.sp_op,
            alu_src_in => id.alu_src, alu_src_out => ex1.alu_src,
            alu_op_in => id.alu_op, alu_op_out => ex1.alu_op,
            flag_en_in => id.flag_en, flag_en_out => ex1.flag_en,
            jz_in => id.jz, jz_out => ex1.jz,
            jn_in => id.jn, jn_out => ex1.jn,
            jc_in => id.jc, jc_out => ex1.jc,
            call_instr_in => id.call_instr, call_instr_out => ex1.call_instr,
            is_interrupt_in => id.is_interrupt, is_interrupt_out => ex1.is_interrupt,
            preserve_flags_in => id.preserve_flags, preserve_flags_out => ex1.preserve_flags,
            out_en_in => id.out_en, out_en_out => ex1.out_en,
            swap_first_in => id.swap_first, swap_first_out => ex1.swap_first,
            use_src1_in => id.use_src1, use_src1_out => ex1.use_src1,
            valid_in => id.valid, valid_out => ex1.valid
        );

    forwarding : entity work.forwarding_unit
        port map (
            id_ex1_rsrc1 => ex1.rsrc1_addr, id_ex1_rsrc2 => ex1.rsrc2_addr,
            id_ex1_use_a => ex1.use_src1, id_ex1_swap_first => ex1.swap_first,
            ex1_ex2_valid => ex2.valid, ex1_ex2_regwr => ex2.reg_write,
            ex1_ex2_mem_read => ex2.mem_read, ex1_ex2_swap_first => ex2.swap_first,
            ex1_ex2_rdst => ex2.write_addr, ex2_mem_valid => mem.valid,
            ex2_mem_regwr => mem.reg_write, ex2_mem_mem_read => mem.mem_read,
            ex2_mem_rdst => mem.write_addr, mem_wb_valid => wb.valid,
            mem_wb_regwr => wb.reg_write, mem_wb_rdst => wb.write_addr,
            fwd_a_sel => fwd_a, fwd_b_sel => fwd_b
        );

    extend_immediate : entity work.sign_extend
        port map (imm_in => ram_q(15 downto 0), imm_out => immediate_raw);
    immediate <= immediate_raw when immediate_response = '1' else (others => '0');
    alu_immediate <= x"0000" & immediate(15 downto 0) when ex1.alu_op /= ALU_ADD else immediate;
    flag_mask <= ex1.flag_en and "011" when
        ex1.alu_op = ALU_SHL and immediate = x"00000000" else ex1.flag_en;

    execute1 : entity work.stage_ex1
        port map (
            read_data1_in => ex1.read_data1, read_data2_in => ex1.read_data2,
            imm_ext_in => alu_immediate, alu_src_in => ex1.alu_src, alu_op_in => ex1.alu_op,
            ccr_in => ccr(2 downto 0), fwd_a_sel => fwd_a, fwd_b_sel => fwd_b,
            ex2_alu1_val => ex2.alu1_val, mem_alu1_val => mem.alu1_val, wb_data_val => wb_result,
            alu1_res_out => ex1_result, fwd_b_data => ex1_forward_b, flags_out => ex1_flags
        );

    reg_ex1_ex2_inst : entity work.reg_ex1_ex2
        port map (
            clk => clk, rst_n => rst_n, en => '1', flush => flush_decode,
            read_data2_in => ex1_forward_b, read_data2_out => ex2.read_data2,
            pc_val_in => ex1.pc_val, pc_val_out => ex2.pc_val,
            write_addr_in => ex1.write_addr, write_addr_out => ex2.write_addr,
            reg_write_in => ex1.reg_write, reg_write_out => ex2.reg_write,
            mem_to_reg_in => ex1.mem_to_reg, mem_to_reg_out => ex2.mem_to_reg,
            mem_read_in => ex1.mem_read, mem_read_out => ex2.mem_read,
            mem_write_in => ex1.mem_write, mem_write_out => ex2.mem_write,
            mem_addr_sel_in => ex1.mem_addr_sel, mem_addr_sel_out => ex2.mem_addr_sel,
            mem_wdata_sel_in => ex1.mem_wdata_sel, mem_wdata_sel_out => ex2.mem_wdata_sel,
            sp_en_in => ex1.sp_en, sp_en_out => ex2.sp_en,
            sp_op_in => ex1.sp_op, sp_op_out => ex2.sp_op,
            flag_en_in => flag_mask, flag_en_out => ex2.flag_en,
            jz_in => ex1.jz, jz_out => ex2.jz,
            jn_in => ex1.jn, jn_out => ex2.jn,
            jc_in => ex1.jc, jc_out => ex2.jc,
            call_instr_in => ex1.call_instr, call_instr_out => ex2.call_instr,
            is_interrupt_in => ex1.is_interrupt, is_interrupt_out => ex2.is_interrupt,
            preserve_flags_in => ex1.preserve_flags, preserve_flags_out => ex2.preserve_flags,
            out_en_in => ex1.out_en, out_en_out => ex2.out_en,
            swap_first_in => ex1.swap_first, swap_first_out => ex2.swap_first,
            valid_in => ex1_to_ex2, valid_out => ex2.valid,
            alu1_val_in => ex1_result, alu1_val_out => ex2.alu1_val
        );

    execute2 : entity work.stage_ex2
        port map (
            valid_in => ex2.valid, read_data2_in => ex2.read_data2, imm_ext_in => ex2_immediate,
            ccr_in => ccr(2 downto 0), jz_in => ex2.jz, jn_in => ex2.jn, jc_in => ex2.jc,
            call_instr_in => ex2.call_instr, eff_addr_out => eff_addr,
            clear_flags => clear_flags, branch_taken => branch_taken, branch_target => branch_target
        );

    flags : entity work.flag_reg
        port map (
            clk => clk, rst_n => rst_n, valid_in => ex2.valid, flags_in => ex2_flags,
            flag_en => ex2.flag_en, clear_flags => clear_flags, store_flags => int_save_pc,
            preserve_flags => rti_complete, ccr_out => ccr
        );

    reg_ex2_mem_inst : entity work.reg_ex2_mem
        port map (
            clk => clk, rst_n => rst_n, en => '1',
            alu1_val_in => ex2.alu1_val, alu1_val_out => mem.alu1_val,
            eff_addr_in => eff_addr, eff_addr_out => mem.eff_addr,
            pc_val_in => ex2.pc_val, pc_val_out => mem.pc_val,
            write_addr_in => ex2.write_addr, write_addr_out => mem.write_addr,
            reg_write_in => ex2.reg_write, reg_write_out => mem.reg_write,
            mem_to_reg_in => ex2.mem_to_reg, mem_to_reg_out => mem.mem_to_reg,
            mem_read_in => ex2.mem_read, mem_read_out => mem.mem_read,
            mem_write_in => ex2.mem_write, mem_write_out => mem.mem_write,
            mem_addr_sel_in => ex2.mem_addr_sel, mem_addr_sel_out => mem.mem_addr_sel,
            mem_wdata_sel_in => ex2.mem_wdata_sel, mem_wdata_sel_out => mem.mem_wdata_sel,
            sp_en_in => ex2.sp_en, sp_en_out => mem.sp_en,
            sp_op_in => ex2.sp_op, sp_op_out => mem.sp_op,
            out_en_in => ex2.out_en, out_en_out => mem.out_en,
            valid_in => ex2_to_mem, valid_out => mem.valid
        );

    mem_vector <= MADDR_VEC_0 when reset_read = '1' else intr_vector;
    memory_stage : entity work.stage_mem
        port map (
            clk => clk, rst_n => rst_n, valid_in => mem.valid, int_save_pc => int_save_pc,
            mem_read_in => mem.mem_read, mem_write_in => mem.mem_write,
            mem_addr_sel_in => mem.mem_addr_sel, mem_wdata_sel_in => mem.mem_wdata_sel,
            vector_read => reset_read or intr_vector_read, hw_rst_sel => mem_vector,
            sp_en_in => mem.sp_en, sp_op_in => mem.sp_op, alu1_val_in => mem.alu1_val,
            eff_addr_in => mem.eff_addr, pc_val_in => mem.pc_val, if_pc_in => pc,
            interrupt_pc => interrupt_pc, ram_we_out => ram_we, ram_addr_out => ram_addr,
            ram_wdata_out => ram_d, mem_busy_out => mem_busy
        );

    with intr_vector_code select
        intr_vector <= MADDR_VEC_1 when "10", MADDR_VEC_2 when "00", MADDR_VEC_3 when others;

    ram_re <= mem_busy or fetch_instr or fetch_immediate;
    memory : entity work.ram_m10k
        generic map (INIT_FILE => INIT_FILE, MIF_FILE => MIF_FILE)
        port map (clk => clk, we => ram_we, addr => ram_addr, data_in => ram_d, data_out => ram_q, re => ram_re);

    reg_mem_wb_inst : entity work.reg_mem_wb
        port map (
            clk => clk, rst_n => rst_n,
            alu1_val_in => mem.alu1_val, alu1_val_out => wb.alu1_val,
            write_addr_in => mem.write_addr, write_addr_out => wb.write_addr,
            reg_write_in => mem.reg_write, reg_write_out => wb.reg_write,
            mem_to_reg_in => mem.mem_to_reg, mem_to_reg_out => wb.mem_to_reg,
            out_en_in => mem.out_en, out_en_out => wb.out_en,
            valid_in => mem.valid, valid_out => wb.valid
        );

    writeback : entity work.stage_wb
        port map (
            clk => clk, rst_n => rst_n, valid_in => wb.valid, reg_write_in => wb.reg_write,
            mem_to_reg_in => wb.mem_to_reg, out_en_in => wb.out_en, alu1_val_in => wb.alu1_val,
            mem_data_in => ram_q, write_addr_in => wb.write_addr, rf_we_out => rf_we,
            rf_waddr_out => open, rf_wdata_out => wb_result, out_port => out_port
        );
end architecture structural;
