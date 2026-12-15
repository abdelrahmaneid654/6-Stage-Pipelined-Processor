--------------------------------------------------------------------------------
-- File        : control_unit.vhd
-- Owner       : [P3] Member 3
-- Description : Main Instruction Decoder + Multi-Cycle Control FSM.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity control_unit is
  port (
    clk           : in std_logic;
    rst_n         : in std_logic;
    opcode        : in std_logic_vector(5 downto 0);
    index_bit     : in std_logic;
    valid_in      : in std_logic;
    intr_in       : in std_logic;
    pipeline_busy : in std_logic;
    branch_taken  : in  std_logic; -- bec if we have HLT, we need to ignore it and make the branch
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
    alu_op         : out std_logic_vector(3 downto 0); -- was 4 downto 0
    flags_en       : out std_logic;
    jz             : out std_logic;
    jn             : out std_logic;
    jc             : out std_logic;
    call_instr     : out std_logic;
    store_flags    : out std_logic;
    restore_flags  : out std_logic;
    out_en         : out std_logic;
    is_interrupt   : out std_logic;
    --       swap_first     : out std_logic;
    select_in : out std_logic;
    --valid_out : out std_logic;
    -- Sequencing & Datapath Selectors
    read2_src   : out std_logic;
    swap_active : out std_logic;
    is_hlt      : out std_logic;
    fetch_imm   : out std_logic
  );
end entity control_unit;


architecture rtl of control_unit is
-- TODO [P3]: Implement instruction decoder and multi-cycle FSM (SWAP, 2-Word, INT, RTI, INTR.IN)
type states is (
  normal, reset, branch_wait_1cycle, fetch_imm_cycle, INT, HU_send_valid_0, push_pc_plus1, 
  normal_int, rti_state, get_pc, write_pc, wait_1cycle_state, hw_intr, push_pc
);
signal state_reg, state_next: states;
begin

  process(clk, rst_n)
  begin
    if rst_n = '0' then
      state_reg <= normal;
    elsif rising_edge(clk) then
      state_reg <= state_next;
    end if;
  end process;

  process(all)
  begin

  end process;

    process(all)
    begin

        ------------------------------------------------
        -- 1. Default values
        ------------------------------------------------

        reg_write     <= '0';
        mem_to_reg    <= '0';
        mem_read      <= '0';
        mem_write     <= '0';

        mem_addr_sel  <= MADDR_PC;
        mem_wdata_sel <= '0';

        sp_en         <= '0';
        sp_op         <= '0';

        alu_src       <= '0';
        alu_op        <= ALU_NOP;

        flags_en      <= '0';

        jz            <= '0';
        jn            <= '0';
        jc            <= '0';

        call_instr    <= '0';
        store_flags   <= '0';
        restore_flags <= '0';

        out_en        <= '0';
        select_in     <= '0';
        read2_src     <= '0';

        valid_out     <= '0';
        swap_active   <= '0';
        fetch_imm <= '0';
        is_hlt <= '0';
        is_interrupt <= '0';


        ------------------------------------------------
        -- 2. Instruction validation
        ------------------------------------------------

        if valid_in = '1' then

            case opcode is

                when OP_NOP =>

                    --valid_out <= '1';


                when OP_HLT =>

                    --valid_out <= '1';
                    is_hlt <= '1';

                when OP_SETC =>

                    alu_op   <= ALU_SETC;
                    flags_en <= '1';

                    --valid_out <= '1';

                when OP_NOT =>

                    alu_op    <= ALU_NOT;
                    reg_write <= '1';
                    flags_en  <= '1';

                   --valid_out <= '1';

                when OP_INC =>

                    alu_op    <= ALU_INC;
                    reg_write <= '1';
                    flags_en  <= '1';

                   --valid_out <= '1';

                when OP_OUT =>

                    alu_op   <= ALU_PASS_A;
                    out_en   <= '1';
                    read2_src <= '1';

                    --valid_out <= '1';

                when OP_IN =>

                    alu_op    <= ALU_PASS_A;
                    select_in <= '1';
                    reg_write <= '1';

                    --valid_out <= '1';


                ----------------------------------------
                -- MOV
                ----------------------------------------

                when OP_MOV =>

                    alu_op    <= ALU_PASS_A;
                    reg_write <= '1';

                    --valid_out <= '1';


                ----------------------------------------
                -- ADD
                ----------------------------------------

                when OP_ADD =>

                    alu_op    <= ALU_ADD;
                    reg_write <= '1';
                    flags_en  <= '1';

                    --valid_out <= '1';


                ----------------------------------------
                -- SUB
                ----------------------------------------

                when OP_SUB =>

                    alu_op    <= ALU_SUB;
                    reg_write <= '1';
                    flags_en  <= '1';

                    --valid_out <= '1';


                ----------------------------------------
                -- AND
                ----------------------------------------

                when OP_AND =>

                    alu_op    <= ALU_AND;
                    reg_write <= '1';
                    flags_en  <= '1';

                    --valid_out <= '1';


                ----------------------------------------
                -- IADD
                ----------------------------------------

                when OP_IADD =>

                    alu_op    <= ALU_ADD;
                    alu_src   <= '1';
                    reg_write <= '1';
                    flags_en  <= '1';
                    fetch_imm <= '1';

                    --valid_out <= '1';


                ----------------------------------------
                -- CMP
                ----------------------------------------

                when OP_CMP =>

                    alu_op   <= ALU_SUB;
                    flags_en <= '1';

                    -- No register write for CMP

                    --valid_out <= '1';


                ----------------------------------------
                -- SHL
                ----------------------------------------

                when OP_SHL =>

                    alu_op    <= ALU_SHL;
                    alu_src   <= '1';
                    reg_write <= '1';
                    flags_en  <= '1';
                    fetch_imm <= '1';

                    --valid_out <= '1';


                ----------------------------------------
                -- SHR
                ----------------------------------------

                when OP_SHR =>

                    alu_op    <= ALU_SHR;
                    alu_src   <= '1';
                    reg_write <= '1';
                    flags_en  <= '1';
                    fetch_imm <= '1';

                    --valid_out <= '1';


                ----------------------------------------
                -- PUSH
                ----------------------------------------

                when OP_PUSH =>

                    alu_op        <= ALU_PASS_A;
                    read2_src     <= '1';

                    mem_write     <= '1';
                    mem_addr_sel  <= MADDR_SP;
                    mem_wdata_sel <= '0';

                    sp_en         <= '1';
                    sp_op         <= DEC_SP; -- Decrement SP

                    --valid_out <= '1';



                ----------------------------------------
                -- POP
                ----------------------------------------

                when OP_POP =>

                    mem_read     <= '1';
                    mem_addr_sel <= MADDR_SP_PLUS1;

                    sp_en        <= '1';
                    sp_op        <= INC_SP; -- Increment SP

                    reg_write    <= '1';
                    mem_to_reg   <= '1';

                    --valid_out <= '1';


                ----------------------------------------
                -- LDM
                ----------------------------------------

                when OP_LDM =>

                    alu_op    <= ALU_PASS_B;
                    alu_src   <= '1';
                    reg_write <= '1';
                    fetch_imm <= '1';

                    --valid_out <= '1';


                ----------------------------------------
                -- LDD
                ----------------------------------------

                when OP_LDD =>

                    mem_read     <= '1';
                    mem_addr_sel <= MADDR_ALU2;

                    reg_write    <= '1';
                    mem_to_reg   <= '1';

                    --valid_out <= '1';


                ----------------------------------------
                -- STD
                ----------------------------------------

                when OP_STD =>

                    alu_op       <= ALU_PASS_A;

                    mem_write    <= '1';
                    mem_addr_sel <= MADDR_ALU2;

                    mem_wdata_sel <= '0';
                    --valid_out <= '1';



                ----------------------------------------
                -- JZ
                ----------------------------------------

                when OP_JZ =>

                    jz <= '1';
                    fetch_imm <= '1';

                  --valid_out <= '1';

                ----------------------------------------
                -- JN
                ----------------------------------------

                when OP_JN =>

                    jn <= '1';
                    fetch_imm <= '1';

                    --valid_out <= '1';


                ----------------------------------------
                -- JC
                ----------------------------------------

                when OP_JC =>

                    jc <= '1';
                    fetch_imm <= '1';


                    --valid_out <= '1';

                ----------------------------------------
                -- JMP
                ----------------------------------------

                when OP_JMP =>

                    call_instr <= '1';
                    fetch_imm <= '1';

                    --valid_out <= '1';


                ----------------------------------------
                -- CALL
                ----------------------------------------

                when OP_CALL =>

                    call_instr    <= '1';
                    fetch_imm <= '1';

                    mem_write     <= '1';
                    mem_addr_sel  <= MADDR_SP;
                    mem_wdata_sel <= '1';

                    sp_en         <= '1';
                    sp_op         <= DEC_SP; -- Decrement SP


                    --valid_out <= '1';

                ----------------------------------------
                -- RET
                ----------------------------------------

                when OP_RET =>

                    mem_read     <= '1';
                    mem_addr_sel <= MADDR_SP_PLUS1;

                    sp_en        <= '1';
                    sp_op        <= INC_SP; -- Increment SP

                    --valid_out <= '1';


                when OP_INT =>

                case index_bit is
                  when '0' => 
                    mem_addr_sel <= MADDR_VEC_2;
                  when '1' => 
                    mem_addr_sel <= MADDR_VEC_3;
                end case;

                  is_interrupt <= '1';

                  mem_read      <= '1';
                  mem_write     <= '1';

                  sp_en         <= '1';
                  sp_op         <= DEC_SP;

                  store_flags <= '1';

                when OP_RTI =>

                mem_read      <= '1';
                mem_addr_sel <= MADDR_SP_PLUS1;

                  restore_flags <= '1';

                  sp_en         <= '1';
                  sp_op         <= INC_SP;

                when others =>

                    --valid_out <= '0';

            end case;

        end if;

    end process;

end architecture rtl;