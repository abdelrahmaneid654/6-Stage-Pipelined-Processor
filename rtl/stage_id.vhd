--------------------------------------------------------------------------------
-- File        : stage_id.vhd
-- Owner       : [P3] Member 3
-- Description : Stage 2 (Instruction Decode) wrapping control_unit and sign_extend.
--               Updated: id_flush removed, pass-through CU outputs wired directly.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity stage_id is
  port (
    clk              : in std_logic;
    rst_n            : in std_logic;
    ram_instr_in     : in std_logic_vector(31 downto 0); -- instruction directly from memory
    hold_instr_in    : in std_logic_vector(31 downto 0); -- instruction from hold register
    pc_in            : in std_logic_vector(11 downto 0); -- pc
    pc_plus1_in      : in std_logic_vector(11 downto 0); -- pc + 1
    -- hold_pc_in    : in std_logic_vector(11 downto 0); -- [ASK] currently unused
    if_valid_in      : in std_logic;
    hold_valid_in    : in std_logic;
    direct_instr     : in std_logic;
    cu_valid_in      : in std_logic; -- from hazard_unit.cu_valid_in
    intr_in          : in std_logic; -- control_unit.hw_intr_in
    pipeline_busy    : in std_logic; -- [ASK] unused inside control_unit
    branch_taken     : in std_logic; -- control_unit.branch_taken
    interrupt_in_mem : in std_logic; -- control_unit.interrupt_in_mem
    -- Register File Interface
    rf_raddr1        : out std_logic_vector(2 downto 0);
    rf_raddr2        : out std_logic_vector(2 downto 0);
    rf_rdata1        : in  std_logic_vector(31 downto 0);
    rf_rdata2        : in  std_logic_vector(31 downto 0);
    in_port_data     : in  std_logic_vector(31 downto 0);
    -- Data Outputs
    read_data1_out   : out std_logic_vector(31 downto 0);
    read_data2_out   : out std_logic_vector(31 downto 0);
    imm_ext_out      : out std_logic_vector(31 downto 0);
    pc_val_out       : out std_logic_vector(11 downto 0);
    write_addr_out   : out std_logic_vector(2 downto 0);
    rsrc1_addr_out   : out std_logic_vector(2 downto 0);
    rsrc2_addr_out   : out std_logic_vector(2 downto 0);
    -- Control Outputs
    reg_write        : out std_logic;
    mem_to_reg       : out std_logic;
    mem_read         : out std_logic;
    mem_write        : out std_logic;
    mem_addr_sel     : out std_logic_vector(2 downto 0);
    mem_wdata_sel    : out std_logic_vector(1 downto 0);
    sp_en            : out std_logic;
    sp_op            : out std_logic;
    alu_src          : out std_logic;
    alu_op           : out std_logic_vector(3 downto 0);
    flags_en         : out std_logic;
    jz               : out std_logic;
    jn               : out std_logic;
    jc               : out std_logic;
    call_instr       : out std_logic;
    store_flags      : out std_logic;
    preserve_flags   : out std_logic; -- from control_unit.restore_flags
    out_en           : out std_logic;
    is_interrupt     : out std_logic;
    is_interrupt_sw  : out std_logic;
    is_interrupt_hw  : out std_logic;
    hw_PC_sel        : out std_logic; -- [ASK] unassigned inside control_unit
    hw_last_instr    : out std_logic; -- [ASK] always '0' inside control_unit
    pc_src_int       : out std_logic;
    ret_rti_out      : out std_logic;
    is_swap_first    : out std_logic;
    is_hlt           : out std_logic;
    swap_active      : out std_logic; -- [ASK] unused in processor_top
    select_in        : out std_logic; -- [ASK] unused after ID
    valid_out        : out std_logic; -- [ASK] identical to id_valid_raw after removing id_flush
    fetch_imm_out    : out std_logic;
    id_valid_raw     : out std_logic
  );
end entity stage_id;

architecture rtl of stage_id is
  signal instr_mux_out    : std_logic_vector(31 downto 0);
  -- signal id_valid_raw_sig : std_logic;
  -- signal cu_valid_eff     : std_logic;

  -- Internal signals only for ports read inside stage_id (safe in both VHDL-93 & VHDL-2008)
  signal read2_src_sig    : std_logic;
  signal select_in_sig    : std_logic;
  signal swap_active_sig  : std_logic;
  signal call_instr_sig   : std_logic;

  signal op1_addr         : std_logic_vector(2 downto 0);
  signal op2_addr         : std_logic_vector(2 downto 0);
begin
  -- Select instruction & valid between direct RAM fetch and Hold_Reg
  instr_mux_out    <= ram_instr_in when direct_instr = '1' else hold_instr_in;
  -- id_valid_raw_sig <= if_valid_in  when direct_instr = '1' else hold_valid_in;
  -- cu_valid_eff     <= id_valid_raw_sig and cu_valid_in;

  -- Both valid outputs now carry the raw valid (flushing is done by hu_id_ex1_valid)
  id_valid_raw <= id_valid_raw_sig;
  valid_out    <= id_valid_raw_sig;

  -- Sign Extend (16-bit immediate -> 32-bit)
  u_sign_extend : entity work.sign_extend
    port map (
      imm_in  => instr_mux_out(15 downto 0),
      imm_out => imm_ext_out
    );

  -- Source & Destination Address MUXes (selectors kept as-is)
  op1_addr       <= instr_mux_out(22 downto 20);
  op2_addr       <= instr_mux_out(19 downto 17) when read2_src_sig = '1' else
                    instr_mux_out(25 downto 23);
  rf_raddr1      <= op1_addr;
  rf_raddr2      <= op2_addr;
  rsrc1_addr_out <= op1_addr;
  rsrc2_addr_out <= op2_addr;

  write_addr_out <= instr_mux_out(25 downto 23) when swap_active_sig = '0' else
                    instr_mux_out(22 downto 20);

  -- Data & PC MUXes (selectors kept as-is)
  read_data1_out <= in_port_data when select_in_sig = '1' else rf_rdata1;
  read_data2_out <= rf_rdata2;
  pc_val_out     <= pc_plus1_in  when call_instr_sig = '0' else pc_in;

  -- Control Unit (pass-through outputs wired directly)
  u_control_unit : entity work.control_unit
    port map (
      clk              => clk,
      rst_n            => rst_n,
      opcode           => instr_mux_out(31 downto 26),
      index_bit        => instr_mux_out(16),
      valid_in         => cu_valid_eff,
      hw_intr_in       => intr_in,
      pipeline_busy    => pipeline_busy,
      branch_taken     => branch_taken,
      interrupt_in_mem => interrupt_in_mem,
      reg_write        => reg_write,
      mem_to_reg       => mem_to_reg,
      mem_read         => mem_read,
      mem_write        => mem_write,
      mem_addr_sel     => mem_addr_sel,
      mem_wdata_sel    => mem_wdata_sel,
      sp_en            => sp_en,
      sp_op            => sp_op,
      alu_src          => alu_src,
      alu_op           => alu_op,
      flags_en         => flags_en,
      jz               => jz,
      jn               => jn,
      jc               => jc,
      call_instr       => call_instr_sig,
      store_flags      => store_flags,
      restore_flags    => preserve_flags,
      out_en           => out_en,
      is_interrupt     => is_interrupt,
      is_interrupt_sw  => is_interrupt_sw,
      is_interrupt_hw  => is_interrupt_hw,
      hw_PC_sel        => hw_PC_sel,
      hw_last_instr    => hw_last_instr,
      pc_src_int       => pc_src_int,
      ret_rti_out      => ret_rti_out,
      select_in        => select_in_sig,
      read2_src        => read2_src_sig,
      swap_active      => swap_active_sig,
      is_swap_first    => is_swap_first,
      is_hlt           => is_hlt,
      fetch_imm        => fetch_imm_out
    );

  -- Drive outputs that are also read internally
  call_instr  <= call_instr_sig;
  select_in   <= select_in_sig;
  swap_active <= swap_active_sig;
end architecture rtl;