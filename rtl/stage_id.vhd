--------------------------------------------------------------------------------
-- File        : stage_id.vhd
-- Owner       : [P3] Member 3
-- Description : Stage 2 (Instruction Decode) wrapping control_unit and sign_extend.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity stage_id is
  port (
    clk           : in std_logic;
    rst_n         : in std_logic;
    ram_instr_in  : in std_logic_vector(31 downto 0); -- the instruction direct form the memory 
    hold_instr_in : in std_logic_vector(31 downto 0); -- the instruction from the hold register 
    pc_in         : in std_logic_vector(11 downto 0); -- pc
    pc_plus1_in   : in std_logic_vector(11 downto 0); -- pc + 1
    --        hold_pc_in     : in  std_logic_vector(11 downto 0);
    if_valid_in   : in std_logic; -- tell us the instruction that come from the fetch stage , we will execute it or no
    hold_valid_in : in std_logic; -- tell us the instruction that come from the hold register, we will execute it or no
    direct_instr  : in std_logic; -- selector of the mux between memory instruction and hold register instruction
    id_flush      : in std_logic;
    intr_in       : in std_logic; -- it goes to the control unit
    pipeline_busy : in std_logic; -- it goes to the control unit
    -- Register File Interface
    rf_raddr1    : out std_logic_vector(2 downto 0); -- address of data1 , we will send it to the register file to get its data
    rf_raddr2    : out std_logic_vector(2 downto 0); -- address of data2 , we will send it to the register file to get its data
    rf_rdata1    : in std_logic_vector(31 downto 0); -- come from the register file
    rf_rdata2    : in std_logic_vector(31 downto 0); -- come from the register file
    in_port_data : in std_logic_vector(31 downto 0); -- Input port data
    -- Data Outputs  
    read_data1_out : out std_logic_vector(31 downto 0); -- data1 , it goes first for the mux that select between it and IN port using (select_in) selector , then the result goes to the ID/EX1 register
    read_data2_out : out std_logic_vector(31 downto 0); -- data2 , it goes to ID/EX1 register
    imm_ext_out    : out std_logic_vector(31 downto 0); -- the result of the sign extend for the imm value throw it for the EX1 stage
    pc_val_out     : out std_logic_vector(11 downto 0); -- result the selection from (pc and pc + 1) to the ID/EX1 register 
    write_addr_out : out std_logic_vector(2 downto 0); -- the destination address, it result from the mux that its selector is (swap_active) , then it goes to the ID/EX1 register  
    rsrc1_addr_out : out std_logic_vector(2 downto 0); -- address of the source1 out to go for the forwarding unit to determine if there is any dependencies
    rsrc2_addr_out : out std_logic_vector(2 downto 0); -- address of the source2 out to go for the forwarding unit to determine if there is any dependencies
    -- Control Outputs
    reg_write      : out std_logic; -- write enable , it goes to the ID/EX1 register
    mem_to_reg     : out std_logic; -- selector of the mux that in the write back stage , it goes to the ID/EX1 register
    mem_read       : out std_logic; -- read enable from the memory , it goes to the ID/EX1 register
    mem_write      : out std_logic; -- write enable in the memory , it goes to the ID/EX1 register
    mem_addr_sel   : out std_logic_vector(2 downto 0); -- the selector of the mux that select the address for the memeory , it goes to the ID/EX1 register
    mem_wdata_sel  : out std_logic; -- the selector of the mux that select the data for the memeory , it goes to the ID/EX1 register
    sp_en          : out std_logic; -- stack pointer enable to update its data
    sp_op          : out std_logic; -- select the operation that will performed on the sp (sp + 1) or (sp - 1)
    alu_src        : out std_logic; -- select the second operand for the alu (data2 or imm value) , it goes to the ID/EX1 register
    alu_op         : out std_logic_vector(4 downto 0); -- select the alu operation ,it goes to the ID/EX1 register
    flags_en       : out std_logic; -- it goes to the ID/EX1 register
    jz             : out std_logic; -- it goes to the ID/EX1 register
    jn             : out std_logic; -- it goes to the ID/EX1 register
    jc             : out std_logic; -- it goes to the ID/EX1 register
    call_instr     : out std_logic; -- (call / jump) it goes to the ID/EX1 register
    store_flags    : out std_logic; -- it goes to the ID/EX1 register
    preserve_flags : out std_logic; -- it goes to the ID/EX1 register
    out_en         : out std_logic; -- output port enable for update the out register data , it goes to the ID/EX1 register
    swap_active    : out std_logic; -- selector for the destination of the operation between Rdst , Rsrc1
    select_in      : out std_logic; -- select the first source between data1 and IN port data
    valid_out      : out std_logic; -- 
    fetch_imm_out  : out std_logic;
    id_valid_raw   : out std_logic -- the result of the selection between if_valid_in , hold_valid_in with the same selector (direct_instr)
  );
end entity stage_id;

architecture rtl of stage_id is
  component control_unit is
    port (
      clk           : in std_logic;
      rst_n         : in std_logic;
      opcode        : in std_logic_vector(5 downto 0);
      index_bit     : in std_logic; -- index bit instr[16]
      valid_in      : in std_logic;
      intr_in       : in std_logic;
      pipeline_busy : in std_logic;
      -- Decoded Control Signals
      reg_write      : out std_logic;
      mem_to_reg     : out std_logic;
      mem_read       : out std_logic;
      mem_write      : out std_logic;
      mem_addr_sel   : out std_logic_vector(2 downto 0);
      mem_wdata_sel  : out std_logic;
      sp_en          : out std_logic;
      sp_op          : out std_logic;
      alu_src        : out std_logic;
      alu_op         : out std_logic_vector(4 downto 0);
      flags_en       : out std_logic;
      jz             : out std_logic;
      jn             : out std_logic;
      jc             : out std_logic;
      call_instr     : out std_logic;
      store_flags    : out std_logic;
      preserve_flags : out std_logic;
      out_en         : out std_logic;
      --       swap_first     : out std_logic;
      select_in : out std_logic;
      valid_out : out std_logic;
      -- Sequencing & Datapath Selectors
      read2_src   : out std_logic;
      swap_active : out std_logic;
      fetch_imm   : out std_logic

    );
  end component;

  component sign_extend is
    port (
      imm_in  : in std_logic_vector(15 downto 0);
      imm_out : out std_logic_vector(31 downto 0)
    );
  end component;

  signal instr_mux_out    : std_logic_vector(31 downto 0);
  signal id_valid_raw_sig : std_logic;
  signal sn_extend        : std_logic_vector(15 downto 0);

  signal read2_src_signal   : std_logic;
  signal select_in_signal   : std_logic;
  signal swap_active_signal : std_logic;

  -- signal carry the address of the sources
  signal op1_addr : std_logic_vector(2 downto 0);
  signal op2_addr : std_logic_vector(2 downto 0);

  -- Control Signals
  signal reg_write_sig      : std_logic;
  signal mem_to_reg_sig     : std_logic;
  signal mem_read_sig       : std_logic;
  signal mem_write_sig      : std_logic;
  signal mem_addr_sel_sig   : std_logic_vector(2 downto 0);
  signal mem_wdata_sel_sig  : std_logic;
  signal sp_en_sig          : std_logic;
  signal sp_op_sig          : std_logic;
  signal alu_src_sig        : std_logic;
  signal alu_op_sig         : std_logic_vector(4 downto 0);
  signal flags_en_sig       : std_logic;
  signal jz_sig             : std_logic;
  signal jn_sig             : std_logic;
  signal jc_sig             : std_logic;
  signal call_instr_sig     : std_logic;
  signal store_flags_sig    : std_logic;
  signal preserve_flags_sig : std_logic;
  signal out_en_sig         : std_logic;
  signal valid_out_sig      : std_logic;

begin
  -- TODO [P3]: Connect Direct_instr MUX, control_unit, sign_extend, and source/dest MUXes

  -- the mux select the instruction from (hold register) or (direct from memory) 
  -- and also select the final valid which will pass it for the control unit
  instr_mux_out <= ram_instr_in when direct_instr = '1' else
    hold_instr_in;
  id_valid_raw_sig <= if_valid_in when direct_instr = '1' else
    hold_valid_in;
  id_valid_raw <= id_valid_raw_sig;

  -- send the bits of the imm to the sign extend
  sn_extend <= instr_mux_out(15 downto 0);
  sign_extend_entity : sign_extend
  port map
  (
    imm_in  => sn_extend,
    imm_out => imm_ext_out
  );
  --
  op1_addr <= instr_mux_out(22 downto 20);
  op2_addr <= instr_mux_out(19 downto 17) when read2_src_signal = '1' else
    instr_mux_out(25 downto 23);
  rf_raddr1      <= op1_addr;
  rf_raddr2      <= op2_addr;
  rsrc1_addr_out <= op1_addr;
  rsrc2_addr_out <= op2_addr;

  write_addr_out <= instr_mux_out(25 downto 23) when swap_active_signal = '0' else
    instr_mux_out(22 downto 20);

  read_data1_out <= in_port_data when select_in_signal = '1' else
    rf_rdata1;
  read_data2_out <= rf_rdata2;

  pc_val_out <= pc_plus1_in when call_instr_sig = '0' else
    pc_in;
  control_unit_entity : control_unit
  port map
  (
    clk            => clk,
    rst_n          => rst_n,
    opcode         => instr_mux_out(31 downto 26),
    index_bit      => instr_mux_out(16),
    valid_in       => id_valid_raw_sig,
    intr_in        => intr_in,
    pipeline_busy  => pipeline_busy,
    reg_write      => reg_write_sig,
    mem_to_reg     => mem_to_reg_sig,
    mem_read       => mem_read_sig,
    mem_write      => mem_write_sig,
    mem_addr_sel   => mem_addr_sel_sig,
    mem_wdata_sel  => mem_wdata_sel_sig,
    sp_en          => sp_en_sig,
    sp_op          => sp_op_sig,
    alu_src        => alu_src_sig,
    alu_op         => alu_op_sig,
    flags_en       => flags_en_sig,
    jz             => jz_sig,
    jn             => jn_sig,
    jc             => jc_sig,
    call_instr     => call_instr_sig,
    store_flags    => store_flags_sig,
    preserve_flags => preserve_flags_sig,
    out_en         => out_en_sig,
    select_in      => select_in_signal,
    valid_out      => valid_out_sig,
    read2_src      => read2_src_signal,
    swap_active    => swap_active_signal,
    fetch_imm      => fetch_imm_out
  );

  select_in   <= select_in_signal;
  swap_active <= swap_active_signal;
  -- Flush MUX (Zeroes out pipeline control signals when id_flush = '1')
  reg_write <= '0' when id_flush = '1' else
    reg_write_sig;
  mem_to_reg <= '0' when id_flush = '1' else
    mem_to_reg_sig;
  mem_read <= '0' when id_flush = '1' else
    mem_read_sig;
  mem_write <= '0' when id_flush = '1' else
    mem_write_sig;
  mem_addr_sel <= (others => '0') when id_flush = '1' else
    mem_addr_sel_sig;
  mem_wdata_sel <= '0' when id_flush = '1' else
    mem_wdata_sel_sig;
  sp_en <= '0' when id_flush = '1' else
    sp_en_sig;
  sp_op <= '0' when id_flush = '1' else
    sp_op_sig;
  alu_src <= '0' when id_flush = '1' else
    alu_src_sig;
  alu_op <= (others => '0') when id_flush = '1' else
    alu_op_sig;
  flags_en <= '0' when id_flush = '1' else
    flags_en_sig;
  jz <= '0' when id_flush = '1' else
    jz_sig;
  jn <= '0' when id_flush = '1' else
    jn_sig;
  jc <= '0' when id_flush = '1' else
    jc_sig;
  call_instr <= '0' when id_flush = '1' else
    call_instr_sig;
  store_flags <= '0' when id_flush = '1' else
    store_flags_sig;
  preserve_flags <= '0' when id_flush = '1' else
    preserve_flags_sig;
  out_en <= '0' when id_flush = '1' else
    out_en_sig;
  valid_out <= '0' when id_flush = '1' else
    valid_out_sig;
end architecture rtl;
