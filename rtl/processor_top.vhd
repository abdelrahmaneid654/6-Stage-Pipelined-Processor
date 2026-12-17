--------------------------------------------------------------------------------
-- File        : processor_top.vhd
-- Owner       : [P4] Member 4
-- Description : Top-level structural integration (pc_unit directly; stage_if
--               removed, stages ID/EX1/EX2/MEM/WB, 4 pipeline registers +
--               reg_hold, ram_m10k, reg_file, flag_reg, forwarding_unit,
--               and hazard_unit).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity processor_top is
    generic (
        INIT_FILE : string := "program.mem"
    );
    port (
        clk      : in  std_logic;
        rst_n    : in  std_logic;
        intr_in  : in  std_logic;
        in_port  : in  std_logic_vector(31 downto 0);
        out_port : out std_logic_vector(31 downto 0)
    );
end entity processor_top;

architecture structural of processor_top is

    ----------------------------------------------------------------------------
    -- RAM & Register File Wires
    ----------------------------------------------------------------------------
    signal ram_we           : std_logic;
    signal ram_addr         : std_logic_vector(11 downto 0);
    signal ram_wdata        : std_logic_vector(31 downto 0);
    signal ram_data_out     : std_logic_vector(31 downto 0);

    signal rf_raddr1        : std_logic_vector(2 downto 0);
    signal rf_raddr2        : std_logic_vector(2 downto 0);
    signal rf_rdata1        : std_logic_vector(31 downto 0);
    signal rf_rdata2        : std_logic_vector(31 downto 0);
    signal wb_rf_we         : std_logic;
    signal wb_rf_waddr      : std_logic_vector(2 downto 0);
    signal wb_rf_wdata      : std_logic_vector(31 downto 0);

    ----------------------------------------------------------------------------
    -- IF (pc_unit directly) & HOLD Wires
    ----------------------------------------------------------------------------
    signal if_pc            : std_logic_vector(11 downto 0);
    signal if_pc_plus1      : std_logic_vector(11 downto 0);
    signal if_valid_out     : std_logic;

    signal hold_instr       : std_logic_vector(31 downto 0);
    signal hold_pc          : std_logic_vector(11 downto 0);
    signal hold_valid       : std_logic;

    ----------------------------------------------------------------------------
    -- ID Wires
    ----------------------------------------------------------------------------
    signal id_flush_sig     : std_logic;
    signal id_read_data1    : std_logic_vector(31 downto 0);
    signal id_read_data2    : std_logic_vector(31 downto 0);
    signal id_imm_ext       : std_logic_vector(31 downto 0);
    signal id_pc_val        : std_logic_vector(11 downto 0);
    signal id_write_addr    : std_logic_vector(2 downto 0);
    signal id_rsrc1         : std_logic_vector(2 downto 0);
    signal id_rsrc2         : std_logic_vector(2 downto 0);
    signal id_reg_write     : std_logic;
    signal id_mem_to_reg    : std_logic;
    signal id_mem_read      : std_logic;
    signal id_mem_write     : std_logic;
    signal id_mem_addr_sel  : std_logic_vector(2 downto 0);
    signal id_mem_wdata_sel : std_logic_vector(1 downto 0);
    signal id_sp_en         : std_logic;
    signal id_sp_op         : std_logic;
    signal id_alu_src       : std_logic;
    signal id_alu_op        : std_logic_vector(3 downto 0);
    signal id_flags_en      : std_logic;
    signal id_jz            : std_logic;
    signal id_jn            : std_logic;
    signal id_jc            : std_logic;
    signal id_call_instr    : std_logic;
    signal id_store_flags   : std_logic;
    signal id_pres_flags    : std_logic;
    signal id_out_en        : std_logic;
    signal id_is_interrupt  : std_logic;
    signal id_is_int_sw     : std_logic;
    signal id_is_int_hw     : std_logic;
    signal id_hw_pc_sel     : std_logic; -- [ASK] unassigned inside control_unit.vhd
    signal id_hw_last_instr : std_logic; -- [ASK] always '0' inside control_unit.vhd
    signal id_pc_src_int    : std_logic;
    signal id_is_ret        : std_logic;
    signal id_is_swap_fst   : std_logic;
    signal id_is_hlt        : std_logic;
    signal id_swap_active   : std_logic;
    signal id_select_in     : std_logic;
    signal id_valid_out     : std_logic;
    signal id_fetch_imm     : std_logic;
    signal id_valid_raw     : std_logic;
    signal id_pipe_busy     : std_logic := '0'; -- [ASK] unused inside control_unit.vhd

    ----------------------------------------------------------------------------
    -- ID/EX1 -> EX1 Wires
    ----------------------------------------------------------------------------
    signal id_ex1_valid_in  : std_logic;
    signal ex1_read_data1   : std_logic_vector(31 downto 0);
    signal ex1_read_data2   : std_logic_vector(31 downto 0);
    signal ex1_pc_val       : std_logic_vector(11 downto 0);
    signal ex1_write_addr   : std_logic_vector(2 downto 0);
    signal ex1_rsrc1        : std_logic_vector(2 downto 0);
    signal ex1_rsrc2        : std_logic_vector(2 downto 0);
    signal ex1_reg_write    : std_logic;
    signal ex1_mem_to_reg   : std_logic;
    signal ex1_mem_read     : std_logic;
    signal ex1_mem_write    : std_logic;
    signal ex1_mem_addr_sel : std_logic_vector(2 downto 0);
    signal ex1_mem_wdata_sel: std_logic_vector(1 downto 0);
    signal ex1_sp_en        : std_logic;
    signal ex1_sp_op        : std_logic;
    signal ex1_alu_src      : std_logic;
    signal ex1_alu_op       : std_logic_vector(3 downto 0);
    signal ex1_flag_en      : std_logic;
    signal ex1_jz           : std_logic;
    signal ex1_jn           : std_logic;
    signal ex1_jc           : std_logic;
    signal ex1_call_instr   : std_logic;
    signal ex1_store_flags  : std_logic;
    signal ex1_pres_flags   : std_logic;
    signal ex1_out_en       : std_logic;
    signal ex1_swap_first   : std_logic;
    signal ex1_select_in    : std_logic;
    signal ex1_is_interrupt : std_logic;
    signal ex1_is_ret       : std_logic;
    signal ex1_valid        : std_logic;

    signal ex1_alu1_res     : std_logic_vector(31 downto 0);
    signal ex1_fwd_b_data   : std_logic_vector(31 downto 0);
    signal ex1_flags_out    : std_logic_vector(2 downto 0);

    -- [ASK] Missing from reg_id_ex1.vhd / control_unit.vhd (needed by forwarding_unit):
    signal ex1_is_swap_snd  : std_logic := '0';

    ----------------------------------------------------------------------------
    -- EX1/EX2 -> EX2 Wires
    ----------------------------------------------------------------------------
    signal ex1_ex2_valid_in  : std_logic;
    signal ex2_alu1_val      : std_logic_vector(31 downto 0);
    signal ex2_read_data2    : std_logic_vector(31 downto 0);
    signal ex2_pc_val        : std_logic_vector(11 downto 0);
    signal ex2_write_addr    : std_logic_vector(2 downto 0);
    signal ex2_rsrc2         : std_logic_vector(2 downto 0);
    signal ex2_reg_write     : std_logic;
    signal ex2_mem_to_reg    : std_logic;
    signal ex2_mem_read      : std_logic;
    signal ex2_mem_write     : std_logic;
    signal ex2_mem_addr_sel  : std_logic_vector(2 downto 0);
    signal ex2_mem_wdata_sel : std_logic_vector(1 downto 0);
    signal ex2_sp_en         : std_logic;
    signal ex2_sp_op         : std_logic;
    signal ex2_flag_en       : std_logic;
    signal ex2_jz            : std_logic;
    signal ex2_jn            : std_logic;
    signal ex2_jc            : std_logic;
    signal ex2_call_instr    : std_logic;
    signal ex2_store_flags   : std_logic;
    signal ex2_pres_flags    : std_logic;
    signal ex2_out_en        : std_logic;
    signal ex2_swap_first    : std_logic;
    signal ex2_is_interrupt  : std_logic;
    signal ex2_is_ret        : std_logic;
    signal ex2_valid         : std_logic;

    signal ex2_eff_addr      : std_logic_vector(11 downto 0);
    signal ex2_eff_addr_32   : std_logic_vector(31 downto 0);
    signal ex2_ccr_out       : std_logic_vector(2 downto 0);
    signal ex2_branch_taken  : std_logic;
    signal ex2_branch_target : std_logic_vector(11 downto 0);

    -- [ASK] Missing from reg_ex1_ex2.vhd (needed by stage_ex2):
    signal ex2_imm_ext_sig   : std_logic_vector(31 downto 0) := (others => '0');
    signal ex2_flags_alu1    : std_logic_vector(2 downto 0)  := (others => '0');

    -- flag_reg wires [ASK: verify stage placement & clear_flags driver]
    signal ccr_reg_out       : std_logic_vector(2 downto 0);
    signal flag_clear_vec    : std_logic_vector(2 downto 0) := (others => '0');

    ----------------------------------------------------------------------------
    -- EX2/MEM -> MEM Wires
    ----------------------------------------------------------------------------
    signal mem_alu1_val      : std_logic_vector(31 downto 0);
    signal mem_eff_addr      : std_logic_vector(31 downto 0);
    signal mem_pc_val        : std_logic_vector(11 downto 0);
    signal mem_write_addr    : std_logic_vector(2 downto 0);
    signal mem_reg_write     : std_logic;
    signal mem_to_reg_mem    : std_logic;
    signal mem_read_mem      : std_logic;
    signal mem_write_mem     : std_logic;
    signal mem_addr_sel_mem  : std_logic_vector(2 downto 0);
    signal mem_wdata_sel_mem : std_logic_vector(1 downto 0);
    signal mem_sp_en         : std_logic;
    signal mem_sp_op         : std_logic;
    signal mem_out_en        : std_logic;
    signal mem_is_interrupt  : std_logic;
    signal mem_is_ret        : std_logic;
    signal mem_valid         : std_logic;
    signal mem_busy          : std_logic;

    -- [ASK] Missing drivers for stage_mem.vhd:
    signal mem_is_call       : std_logic := '0';
    signal mem_hw_rst_sel    : std_logic_vector(1 downto 0) := "11"; -- "11" = normal

    ----------------------------------------------------------------------------
    -- MEM/WB -> WB Wires
    ----------------------------------------------------------------------------
    signal wb_alu1_val       : std_logic_vector(31 downto 0);
    signal wb_write_addr     : std_logic_vector(2 downto 0);
    signal wb_reg_write      : std_logic;
    signal wb_mem_to_reg     : std_logic;
    signal wb_out_en         : std_logic;
    signal wb_is_ret         : std_logic;
    signal wb_is_ret_gated   : std_logic;
    signal wb_valid          : std_logic;

    ----------------------------------------------------------------------------
    -- Forwarding & Hazard Wires
    ----------------------------------------------------------------------------
    signal fwd_a_sel         : std_logic_vector(1 downto 0);
    signal fwd_b_sel         : std_logic_vector(1 downto 0);
    signal fwd_c_sel         : std_logic_vector(1 downto 0);

    signal hu_pc_write       : std_logic;
    signal hu_pc_src         : std_logic_vector(1 downto 0);
    signal hu_hold_en        : std_logic;
    signal hu_direct_instr   : std_logic;
    signal hu_cu_valid_in    : std_logic;
    signal hu_id_ex1_valid   : std_logic;
    signal hu_ex1_ex2_valid  : std_logic;
    signal hu_rti_ret        : std_logic;
    signal hu_ex1_mem_read   : std_logic;
    signal hu_ex2_mem_read   : std_logic;

begin

    ----------------------------------------------------------------------------
    -- Glue Logic
    ----------------------------------------------------------------------------
    -- Valid bit for fetched instruction (0 during reset until first clock edge)
    process(clk, rst_n)
    begin
        if rst_n = '0' then
            if_valid_out <= '0';
        elsif rising_edge(clk) then
            if_valid_out <= '1';
        end if;
    end process;

    ex2_eff_addr_32   <= (31 downto 12 => '0') & ex2_eff_addr; -- [ASK] 12b -> 32b

    wb_is_ret_gated   <= wb_is_ret and wb_valid;
    hu_rti_ret        <= (ex1_is_ret and ex1_valid) or
                         (ex2_is_ret and ex2_valid) or
                         (mem_is_ret and mem_valid);
    hu_ex1_mem_read   <= ex1_mem_read and ex1_valid;
    hu_ex2_mem_read   <= ex2_mem_read and ex2_valid;

    id_flush_sig      <= not hu_id_ex1_valid;
    id_ex1_valid_in   <= id_valid_out and hu_id_ex1_valid;

    ex1_ex2_valid_in  <= ex1_valid and hu_ex1_ex2_valid;


    ----------------------------------------------------------------------------
    -- 1. Unified Synchronous Memory (M10K)
    ----------------------------------------------------------------------------
    u_ram : entity work.ram_m10k
        generic map (
            INIT_FILE => INIT_FILE
        )
        port map (
            clk      => clk,
            we       => ram_we,
            addr     => ram_addr,
            data_in  => ram_wdata,
            data_out => ram_data_out
        );

    ----------------------------------------------------------------------------
    -- 2. Register File
    ----------------------------------------------------------------------------
    u_reg_file : entity work.reg_file
        port map (
            clk        => clk,
            rst_n      => rst_n,
            reg_write  => wb_rf_we,
            read_addr1 => rf_raddr1,
            read_addr2 => rf_raddr2,
            write_addr => wb_rf_waddr,
            write_data => wb_rf_wdata,
            read_data1 => rf_rdata1,
            read_data2 => rf_rdata2
        );

    ----------------------------------------------------------------------------
    -- 3. PC Unit (replaces removed stage_if.vhd)
    ----------------------------------------------------------------------------
    u_pc_unit : entity work.pc_unit
        port map (
            clk          => clk,
            rst_n        => rst_n,
            pc_write     => hu_pc_write,
            pc_src       => hu_pc_src,
            imm_target   => ex2_branch_target,
            mem_target   => ram_data_out(11 downto 0),
            pc_out       => if_pc,
            pc_plus1_out => if_pc_plus1
        );

    ----------------------------------------------------------------------------
    -- 4. Parallel Hold Register (IF -> ID)
    ----------------------------------------------------------------------------
    u_reg_hold : entity work.reg_hold
        port map (
            clk       => clk,
            rst_n     => rst_n,
            hold_en   => hu_hold_en,
            instr_in  => ram_data_out,
            pc_in     => if_pc,
            valid_in  => if_valid_out,
            instr_out => hold_instr,
            pc_out    => hold_pc,
            valid_out => hold_valid
        );

    ----------------------------------------------------------------------------
    -- 5. Stage 2: ID
    ----------------------------------------------------------------------------
    u_stage_id : entity work.stage_id
        port map (
            clk              => clk,
            rst_n            => rst_n,
            ram_instr_in     => ram_data_out,
            hold_instr_in    => hold_instr,
            pc_in            => if_pc,
            pc_plus1_in      => if_pc_plus1,
            if_valid_in      => if_valid_out,
            hold_valid_in    => hold_valid,
            direct_instr     => hu_direct_instr,
            id_flush         => id_flush_sig,
            cu_valid_in      => hu_cu_valid_in,
            intr_in          => intr_in,
            pipeline_busy    => id_pipe_busy,
            branch_taken     => ex2_branch_taken,
            interrupt_in_mem => mem_is_interrupt,
            rf_raddr1        => rf_raddr1,
            rf_raddr2        => rf_raddr2,
            rf_rdata1        => rf_rdata1,
            rf_rdata2        => rf_rdata2,
            in_port_data     => in_port,
            read_data1_out   => id_read_data1,
            read_data2_out   => id_read_data2,
            imm_ext_out      => id_imm_ext,
            pc_val_out       => id_pc_val,
            write_addr_out   => id_write_addr,
            rsrc1_addr_out   => id_rsrc1,
            rsrc2_addr_out   => id_rsrc2,
            reg_write        => id_reg_write,
            mem_to_reg       => id_mem_to_reg,
            mem_read         => id_mem_read,
            mem_write        => id_mem_write,
            mem_addr_sel     => id_mem_addr_sel,
            mem_wdata_sel    => id_mem_wdata_sel,
            sp_en            => id_sp_en,
            sp_op            => id_sp_op,
            alu_src          => id_alu_src,
            alu_op           => id_alu_op,
            flags_en         => id_flags_en,
            jz               => id_jz,
            jn               => id_jn,
            jc               => id_jc,
            call_instr       => id_call_instr,
            store_flags      => id_store_flags,
            preserve_flags   => id_pres_flags,
            out_en           => id_out_en,
            is_interrupt     => id_is_interrupt,
            is_interrupt_sw  => id_is_int_sw,
            is_interrupt_hw  => id_is_int_hw,
            hw_PC_sel        => id_hw_pc_sel,
            hw_last_instr    => id_hw_last_instr,
            pc_src_int       => id_pc_src_int,
            ret_rti_out      => id_is_ret,
            is_swap_first    => id_is_swap_fst,
            is_hlt           => id_is_hlt,
            swap_active      => id_swap_active,
            select_in        => id_select_in,
            valid_out        => id_valid_out,
            fetch_imm_out    => id_fetch_imm,
            id_valid_raw     => id_valid_raw
        );

    ----------------------------------------------------------------------------
    -- 6. ID/EX1 Pipeline Register
    ----------------------------------------------------------------------------
    u_reg_id_ex1 : entity work.reg_id_ex1
        port map (
            clk                => clk,
            rst_n              => rst_n,
            en                 => '1',
            read_data1_in      => id_read_data1,
            read_data2_in      => id_read_data2,
            pc_val_in          => id_pc_val,
            write_addr_in      => id_write_addr,
            rsrc1_addr_in      => id_rsrc1,
            rsrc2_addr_in      => id_rsrc2,
            reg_write_in       => id_reg_write,
            mem_to_reg_in      => id_mem_to_reg,
            mem_read_in        => id_mem_read,
            mem_write_in       => id_mem_write,
            mem_addr_sel_in    => id_mem_addr_sel,
            mem_wdata_sel_in   => id_mem_wdata_sel,
            sp_en_in           => id_sp_en,
            sp_op_in           => id_sp_op,
            alu_src_in         => id_alu_src,
            alu_op_in          => id_alu_op,
            flag_en_in         => id_flags_en,
            jz_in              => id_jz,
            jn_in              => id_jn,
            jc_in              => id_jc,
            call_instr_in      => id_call_instr,
            store_flags_in     => id_store_flags,
            preserve_flags_in  => id_pres_flags,
            out_en_in          => id_out_en,
            swap_first_in      => id_is_swap_fst,
            select_in_in       => id_select_in,
            is_interrupt_in    => id_is_interrupt,
            is_ret_in          => id_is_ret,
            valid_in           => id_ex1_valid_in,
            read_data1_out     => ex1_read_data1,
            read_data2_out     => ex1_read_data2,
            pc_val_out         => ex1_pc_val,
            write_addr_out     => ex1_write_addr,
            rsrc1_addr_out     => ex1_rsrc1,
            rsrc2_addr_out     => ex1_rsrc2,
            reg_write_out      => ex1_reg_write,
            mem_to_reg_out     => ex1_mem_to_reg,
            mem_read_out       => ex1_mem_read,
            mem_write_out      => ex1_mem_write,
            mem_addr_sel_out   => ex1_mem_addr_sel,
            mem_wdata_sel_out  => ex1_mem_wdata_sel,
            sp_en_out          => ex1_sp_en,
            sp_op_out          => ex1_sp_op,
            alu_src_out        => ex1_alu_src,
            alu_op_out         => ex1_alu_op,
            flag_en_out        => ex1_flag_en,
            jz_out             => ex1_jz,
            jn_out             => ex1_jn,
            jc_out             => ex1_jc,
            call_instr_out     => ex1_call_instr,
            store_flags_out    => ex1_store_flags,
            preserve_flags_out => ex1_pres_flags,
            out_en_out         => ex1_out_en,
            swap_first_out     => ex1_swap_first,
            select_in_out      => ex1_select_in,
            is_interrupt_out   => ex1_is_interrupt,
            is_ret_out         => ex1_is_ret,
            valid_out          => ex1_valid
        );

    ----------------------------------------------------------------------------
    -- 7. Stage 3: EX1
    ----------------------------------------------------------------------------
    u_stage_ex1 : entity work.stage_ex1
        port map (
            read_data1_in => ex1_read_data1,
            read_data2_in => ex1_read_data2,
            imm_ext_in    => id_imm_ext, -- [ASK] 2-word imm from ID while word1 is in EX1
            alu_src_in    => ex1_alu_src,
            alu_op_in     => ex1_alu_op,
            ccr_in        => ccr_reg_out,
            fwd_a_sel     => fwd_a_sel,
            fwd_b_sel     => fwd_b_sel,
            ex2_alu1_val  => ex2_alu1_val,
            mem_alu1_val  => mem_alu1_val,
            wb_data_val   => wb_rf_wdata,
            alu1_res_out  => ex1_alu1_res,
            fwd_b_data    => ex1_fwd_b_data,
            flags_out     => ex1_flags_out
        );

    ----------------------------------------------------------------------------
    -- 8. Flag Register (CCR) [ASK: confirm stage placement & clear_flags source]
    ----------------------------------------------------------------------------
    u_flag_reg : entity work.flag_reg
        port map (
            clk            => clk,
            rst_n          => rst_n,
            valid_in       => ex1_valid,
            flags_in       => ex1_flags_out,
            flag_en        => ex1_flag_en,
            clear_flags    => flag_clear_vec,
            store_flags    => ex1_store_flags,
            preserve_flags => ex1_pres_flags,
            ccr_out        => ccr_reg_out
        );

    ----------------------------------------------------------------------------
    -- 9. EX1/EX2 Pipeline Register
    ----------------------------------------------------------------------------
    u_reg_ex1_ex2 : entity work.reg_ex1_ex2
        port map (
            clk                => clk,
            rst_n              => rst_n,
            en                 => '1',
            alu1_val_in        => ex1_alu1_res,
            read_data2_in      => ex1_fwd_b_data,
            pc_val_in          => ex1_pc_val,
            write_addr_in      => ex1_write_addr,
            rsrc2_addr_in      => ex1_rsrc2,
            reg_write_in       => ex1_reg_write,
            mem_to_reg_in      => ex1_mem_to_reg,
            mem_read_in        => ex1_mem_read,
            mem_write_in       => ex1_mem_write,
            mem_addr_sel_in    => ex1_mem_addr_sel,
            mem_wdata_sel_in   => ex1_mem_wdata_sel,
            sp_en_in           => ex1_sp_en,
            sp_op_in           => ex1_sp_op,
            flag_en_in         => ex1_flag_en,
            jz_in              => ex1_jz,
            jn_in              => ex1_jn,
            jc_in              => ex1_jc,
            call_instr_in      => ex1_call_instr,
            store_flags_in     => ex1_store_flags,
            preserve_flags_in  => ex1_pres_flags,
            out_en_in          => ex1_out_en,
            swap_first_in      => ex1_swap_first,
            is_interrupt_in    => ex1_is_interrupt,
            is_ret_in          => ex1_is_ret,
            valid_in           => ex1_ex2_valid_in,
            alu1_val_out       => ex2_alu1_val,
            read_data2_out     => ex2_read_data2,
            pc_val_out         => ex2_pc_val,
            write_addr_out     => ex2_write_addr,
            rsrc2_addr_out     => ex2_rsrc2,
            reg_write_out      => ex2_reg_write,
            mem_to_reg_out     => ex2_mem_to_reg,
            mem_read_out       => ex2_mem_read,
            mem_write_out      => ex2_mem_write,
            mem_addr_sel_out   => ex2_mem_addr_sel,
            mem_wdata_sel_out  => ex2_mem_wdata_sel,
            sp_en_out          => ex2_sp_en,
            sp_op_out          => ex2_sp_op,
            flag_en_out        => ex2_flag_en,
            jz_out             => ex2_jz,
            jn_out             => ex2_jn,
            jc_out             => ex2_jc,
            call_instr_out     => ex2_call_instr,
            store_flags_out    => ex2_store_flags,
            preserve_flags_out => ex2_pres_flags,
            out_en_out         => ex2_out_en,
            swap_first_out     => ex2_swap_first,
            is_interrupt_out   => ex2_is_interrupt,
            is_ret_out         => ex2_is_ret,
            valid_out          => ex2_valid
        );

    ----------------------------------------------------------------------------
    -- 10. Stage 4: EX2
    ----------------------------------------------------------------------------
    u_stage_ex2 : entity work.stage_ex2
        port map (
            clk           => clk,
            rst_n         => rst_n,
            valid_in      => ex2_valid,
            read_data2_in => ex2_read_data2,
            imm_ext_in    => ex2_imm_ext_sig, -- [ASK] missing imm_ext in reg_ex1_ex2
            flags_alu1_in => ex2_flags_alu1,  -- [ASK] missing flags_alu1 in reg_ex1_ex2
            jz_in         => ex2_jz,
            jn_in         => ex2_jn,
            jc_in         => ex2_jc,
            call_instr_in => ex2_call_instr,
            fwd_c_sel     => fwd_c_sel,
            mem_alu1_val  => mem_alu1_val,
            wb_data_val   => wb_rf_wdata,
            eff_addr_out  => ex2_eff_addr,
            ccr_out       => ex2_ccr_out,
            branch_taken  => ex2_branch_taken,
            branch_target => ex2_branch_target
        );

    ----------------------------------------------------------------------------
    -- 11. EX2/MEM Pipeline Register
    ----------------------------------------------------------------------------
    u_reg_ex2_mem : entity work.reg_ex2_mem
        port map (
            clk               => clk,
            rst_n             => rst_n,
            en                => '1',
            alu1_val_in       => ex2_alu1_val,
            eff_addr_in       => ex2_eff_addr_32,
            pc_val_in         => ex2_pc_val,
            write_addr_in     => ex2_write_addr,
            reg_write_in      => ex2_reg_write,
            mem_to_reg_in     => ex2_mem_to_reg,
            mem_read_in       => ex2_mem_read,
            mem_write_in      => ex2_mem_write,
            mem_addr_sel_in   => ex2_mem_addr_sel,
            mem_wdata_sel_in  => ex2_mem_wdata_sel,
            sp_en_in          => ex2_sp_en,
            sp_op_in          => ex2_sp_op,
            out_en_in         => ex2_out_en,
            is_interrupt_in   => ex2_is_interrupt,
            is_ret_in         => ex2_is_ret,
            valid_in          => ex2_valid,
            alu1_val_out      => mem_alu1_val,
            eff_addr_out      => mem_eff_addr,
            pc_val_out        => mem_pc_val,
            write_addr_out    => mem_write_addr,
            reg_write_out     => mem_reg_write,
            mem_to_reg_out    => mem_to_reg_mem,
            mem_read_out      => mem_read_mem,
            mem_write_out     => mem_write_mem,
            mem_addr_sel_out  => mem_addr_sel_mem,
            mem_wdata_sel_out => mem_wdata_sel_mem,
            sp_en_out         => mem_sp_en,
            sp_op_out         => mem_sp_op,
            out_en_out        => mem_out_en,
            is_interrupt_out  => mem_is_interrupt,
            is_ret_out        => mem_is_ret,
            valid_out         => mem_valid
        );

    ----------------------------------------------------------------------------
    -- 12. Stage 5: MEM
    ----------------------------------------------------------------------------
    u_stage_mem : entity work.stage_mem
        port map (
            clk              => clk,
            rst_n            => rst_n,
            valid_in         => mem_valid,
            int_save_pc      => mem_is_interrupt,
            is_call          => mem_is_call,     -- [ASK] unused inside stage_mem
            mem_read_in      => mem_read_mem,
            mem_write_in     => mem_write_mem,
            mem_addr_sel_in  => mem_addr_sel_mem,
            mem_wdata_sel_in => mem_wdata_sel_mem,
            hw_rst_sel       => mem_hw_rst_sel,  -- [ASK] driver undefined
            sp_en_in         => mem_sp_en,
            sp_op_in         => mem_sp_op,
            alu1_val_in      => mem_alu1_val,
            eff_addr_in      => mem_eff_addr,
            pc_val_in        => mem_pc_val,
            if_pc_in         => if_pc,
            ram_we_out       => ram_we,
            ram_addr_out     => ram_addr,
            ram_wdata_out    => ram_wdata,
            mem_busy_out     => mem_busy
        );

    ----------------------------------------------------------------------------
    -- 13. MEM/WB Pipeline Register
    ----------------------------------------------------------------------------
    u_reg_mem_wb : entity work.reg_mem_wb
        port map (
            clk            => clk,
            rst_n          => rst_n,
            alu1_val_in    => mem_alu1_val,
            write_addr_in  => mem_write_addr,
            reg_write_in   => mem_reg_write,
            mem_to_reg_in  => mem_to_reg_mem,
            out_en_in      => mem_out_en,
            is_ret_in      => mem_is_ret,
            valid_in       => mem_valid,
            alu1_val_out   => wb_alu1_val,
            write_addr_out => wb_write_addr,
            reg_write_out  => wb_reg_write,
            mem_to_reg_out => wb_mem_to_reg,
            out_en_out     => wb_out_en,
            is_ret_out     => wb_is_ret,
            valid_out      => wb_valid
        );

    ----------------------------------------------------------------------------
    -- 14. Stage 6: WB
    ----------------------------------------------------------------------------
    u_stage_wb : entity work.stage_wb
        port map (
            clk           => clk,
            rst_n         => rst_n,
            valid_in      => wb_valid,
            reg_write_in  => wb_reg_write,
            mem_to_reg_in => wb_mem_to_reg,
            out_en_in     => wb_out_en,
            alu1_val_in   => wb_alu1_val,
            mem_data_in   => ram_data_out,
            write_addr_in => wb_write_addr,
            rf_we_out     => wb_rf_we,
            rf_waddr_out  => wb_rf_waddr,
            rf_wdata_out  => wb_rf_wdata,
            out_port      => out_port
        );

    ----------------------------------------------------------------------------
    -- 15. Forwarding Unit
    ----------------------------------------------------------------------------
    u_forwarding_unit : entity work.forwarding_unit
        port map (
            id_ex1_rsrc1          => ex1_rsrc1,
            id_ex1_rsrc2          => ex1_rsrc2,
            id_ex1_alu_src        => ex1_alu_src,
            id_ex1_is_swap_second => ex1_is_swap_snd, -- [ASK]
            ex1_ex2_valid         => ex2_valid,
            ex1_ex2_regwr         => ex2_reg_write,
            ex1_ex2_mem_read      => ex2_mem_read,
            ex1_ex2_rdst          => ex2_write_addr,
            ex1_ex2_rsrc2         => ex2_rsrc2,
            ex1_ex2_is_swap_first => ex2_swap_first,
            ex2_mem_valid         => mem_valid,
            ex2_mem_regwr         => mem_reg_write,
            ex2_mem_mem_read      => mem_read_mem,
            ex2_mem_rdst          => mem_write_addr,
            mem_wb_valid          => wb_valid,
            mem_wb_regwr          => wb_reg_write,
            mem_wb_rdst           => wb_write_addr,
            fwd_a_sel             => fwd_a_sel,
            fwd_b_sel             => fwd_b_sel,
            fwd_c_sel             => fwd_c_sel
        );

    ----------------------------------------------------------------------------
    -- 16. Hazard Detection Unit (uses hazard_unit.vhd, NOT hazardadham.vhd)
    ----------------------------------------------------------------------------
    u_hazard_unit : entity work.hazard_unit
        port map (
            clk               => clk,
            rst_n             => rst_n,
            mem_busy          => mem_busy,
            fetch_imm         => id_fetch_imm,
            is_hlt            => id_is_hlt,
            is_interrupt_SW   => id_is_int_sw,
            is_interrupt_HW   => id_is_int_hw,
            is_swap_first     => id_is_swap_fst,
            pc_src_interrupt  => id_pc_src_int,
            RTI_ret           => hu_rti_ret,
            wb_is_ret         => wb_is_ret_gated,
            branch_taken      => ex2_branch_taken,
            id_rsrc1          => id_rsrc1,
            id_rsrc2          => id_rsrc2,
            ex1_mem_read      => hu_ex1_mem_read,
            ex1_rdst          => ex1_write_addr,
            ex2_mem_read      => hu_ex2_mem_read,
            ex2_rdst          => ex2_write_addr,
            pc_write          => hu_pc_write,
            pc_src            => hu_pc_src,
            hold_en           => hu_hold_en,
            direct_instr      => hu_direct_instr,
            cu_valid_in       => hu_cu_valid_in,
            id_ex1_valid_out  => hu_id_ex1_valid,
            ex1_ex2_valid_out => hu_ex1_ex2_valid
        );

end architecture structural;
