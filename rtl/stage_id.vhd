library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity stage_id is
    port (
        clk, rst_n, if_valid_in, hold_valid_in, direct_instr : in std_logic;
        issue, flush : in std_logic;
        ram_instr_in, hold_instr_in : in std_logic_vector(31 downto 0);
        fetched_pc, hold_pc : in std_logic_vector(31 downto 0);
        rf_rdata1, in_port_data : in std_logic_vector(31 downto 0);
        instr_out, read_data1_out : out std_logic_vector(31 downto 0);
        pc_val_out : out std_logic_vector(31 downto 0);
        rf_raddr1, rf_raddr2, write_addr_out : out std_logic_vector(2 downto 0);
        reg_write, mem_to_reg, mem_read, mem_write : out std_logic;
        mem_addr_sel : out std_logic_vector(2 downto 0);
        mem_wdata_sel, sp_en, sp_op, alu_src : out std_logic;
        alu_op : out std_logic_vector(3 downto 0);
        flag_en : out std_logic_vector(2 downto 0);
        jz, jn, jc, call_instr, is_interrupt, restore_flags : out std_logic;
        out_en, swap_first, is_hlt, fetch_imm : out std_logic;
        id_valid_raw, use_src1, use_src2 : out std_logic
    );
end entity;

architecture rtl of stage_id is
    signal instr_pc : std_logic_vector(31 downto 0);
    signal opcode : std_logic_vector(5 downto 0);
    signal swap_second, select_in : std_logic;
begin
    instr_out <= (others => '0') when id_valid_raw = '0' else
                 ram_instr_in when direct_instr = '1' else hold_instr_in;
    instr_pc <= fetched_pc when direct_instr = '1' else hold_pc;
    id_valid_raw <= if_valid_in when direct_instr = '1' else hold_valid_in;
    opcode <= instr_out(31 downto 26);

    rf_raddr1 <= instr_out(25 downto 23) when swap_second = '1' or
                  opcode = OP_NOT or opcode = OP_INC or opcode = OP_SHL or opcode = OP_SHR or
                  opcode = OP_OUT or opcode = OP_PUSH else
                 instr_out(22 downto 20);
    rf_raddr2 <= instr_out(25 downto 23) when opcode = OP_SWAP else
                 instr_out(19 downto 17);
    write_addr_out <= instr_out(22 downto 20) when swap_second = '1' else instr_out(25 downto 23);

    read_data1_out <= in_port_data when select_in = '1' else rf_rdata1;
    pc_val_out <= std_logic_vector(unsigned(instr_pc) + 2) when opcode = OP_CALL else
                  std_logic_vector(unsigned(instr_pc) + 1);

    decoder : entity work.control_unit
        port map (
            clk => clk, rst_n => rst_n, valid_in => id_valid_raw, issue => issue,
            flush => flush, opcode => opcode, reg_write => reg_write,
            mem_to_reg => mem_to_reg, mem_read => mem_read, mem_write => mem_write,
            mem_addr_sel => mem_addr_sel, mem_wdata_sel => mem_wdata_sel,
            sp_en => sp_en, sp_op => sp_op, alu_src => alu_src, alu_op => alu_op,
            flag_en => flag_en, jz => jz, jn => jn, jc => jc, call_instr => call_instr,
            is_interrupt => is_interrupt, restore_flags => restore_flags,
            out_en => out_en, select_in => select_in, swap_first => swap_first,
            swap_second => swap_second, is_hlt => is_hlt, fetch_imm => fetch_imm,
            use_src1 => use_src1, use_src2 => use_src2
        );
end architecture;
