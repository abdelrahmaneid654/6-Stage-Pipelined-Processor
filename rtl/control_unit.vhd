--------------------------------------------------------------------------------
-- File        : control_unit.vhd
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
    hw_intr_in       : in std_logic;
    --pipeline_busy : in std_logic;
    branch_taken  : in  std_logic; -- bec if we have HLT, we need to ignore it and make the branch
    interrupt_in_mem : in std_logic;
    -- Decoded Control Signals
    reg_write      : out std_logic;
    mem_to_reg     : out std_logic;
    mem_read       : out std_logic;
    mem_write      : out std_logic;
    mem_addr_sel   : out std_logic_vector(2 downto 0);
    mem_wdata_sel  : out std_logic_vector(1 downto 0);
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
    is_interrupt_sw   : out std_logic;
    is_interrupt_hw   : out std_logic;
    HW_INT_Push_PC    : out std_logic; -- modified by eid
    INT_read_PC       : out std_logic; -- modified by eid
    --hw_PC_sel : out std_logic; -- asynchronus, 0 choose PC. default is 1
    --hw_last_instr : out std_logic;
    pc_src_int : out std_logic;
    ret_rti_out : out std_logic;
    --       swap_first     : out std_logic;
    select_in : out std_logic;
    --valid_out : out std_logic;
    -- Sequencing & Datapath Selectors
    read2_src   : out std_logic;
    swap_active : out std_logic;
    is_swap_first     : out std_logic;
    is_swap_second    : out std_logic;
    is_hlt      : out std_logic;
    rst_asserted :out std_logic;
    fetch_imm   : out std_logic
  );
end entity control_unit;


architecture rtl of control_unit is
-- TODO [P3]: Implement instruction decoder and multi-cycle FSM (SWAP, 2-Word, INT, RTI, INTR.IN)
type states is (
  normal, fetch_imm_cycle, sw_intr, HU_send_valid_0, 
  get_pc, write_pc, wait_1cycle_state, hw_intr_1, hw_intr_2, 
  push_pc, swap, branch_wait_1cycle , reset
);
signal state_reg, state_next: states;
signal hw_pending: std_logic := '0';
signal stored_index_bit : std_logic;
begin

  process(clk, rst_n)
  begin
    if rst_n = '0' then
      state_reg <= reset;
      hw_pending <= '0'; -- modified by eid
      stored_index_bit <= '0'; -- modified by eid
    elsif rising_edge(clk) then
      state_reg <= state_next;

      if state_reg = wait_1cycle_state then -- modification 2
        hw_pending <= '0'; -- modification 2
      elsif hw_intr_in = '1' then -- modified by eid
        hw_pending <= '1'; -- modified by eid
      end if; -- modified by eid

      if valid_in = '1' and state_reg = normal and hw_intr_in = '0' and branch_taken = '0' and opcode = OP_INT then -- modified by eid
        stored_index_bit <= index_bit; -- modified by eid
      end if; -- modified by eid
    end if;
  end process;


    process(all)
    begin

        reg_write     <= '0';
        mem_to_reg    <= '0';
        mem_read      <= '0';
        mem_write     <= '0';

        mem_addr_sel  <= MADDR_PC;
        mem_wdata_sel <= "00";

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

        --valid_out     <= '0';
        swap_active   <= '0';
        is_swap_first <= '0';
        is_swap_second <= '0';
        fetch_imm <= '0';
        is_hlt <= '0';
        is_interrupt <= '0';
        is_interrupt_hw <= '0';
        is_interrupt_sw <= '0';
        HW_INT_Push_PC <= '0'; -- modified by eid
        INT_read_PC <= '0'; -- modified by eid
        --hw_last_instr <= '0';
        pc_src_int <= '0';
        ret_rti_out <= '0';

        state_next <= state_reg;


        -- hw_pending moved to process(clk, rst_n) -- modified by eid
        if(state_reg=reset)then
            pc_src_int<='1';
            state_next<=normal;

        elsif(rst_n='1')then

        case state_reg is
            
            -- formulating instruction 2, to read from memory
            when sw_intr =>
                is_interrupt_sw <= '1'; -- to tell hu to send valid 0
                is_interrupt <= '1';
                INT_read_PC <= '1'; -- modified by eid
                
                mem_read <= '1';

                case stored_index_bit is
                    when '0' => 
                        mem_addr_sel <= MADDR_VEC_2;
                    when '1' => 
                        mem_addr_sel <= MADDR_VEC_3;
                    when others =>
                        null;
                    end case;


                if branch_taken = '1' then
                    state_next <= branch_wait_1cycle;
                else
                    state_next <= HU_send_valid_0;
                end if;

            when HU_send_valid_0 =>
                    is_interrupt_sw <= '1'; -- to tell hu to send valid 0

                    INT_read_PC     <= '1';
                    mem_read        <= '1';
                    if stored_index_bit = '0' then
                        mem_addr_sel <= MADDR_VEC_2;
                    else
                        mem_addr_sel <= MADDR_VEC_3;
                    end if;


                    if branch_taken = '1' then
                        state_next <= branch_wait_1cycle;
                    elsif interrupt_in_mem = '1' then
                        state_next <= push_pc;
                    else
                        state_next <= HU_send_valid_0;
                    end if;

            when push_pc =>
                if hw_pending = '1' then
                    is_interrupt_hw <= '1';
                else
                    is_interrupt_sw <= '1';
                end if;
                state_next <= get_pc;

            when get_pc =>
                if hw_pending = '1' then
                    is_interrupt_hw <= '1';
                else
                    is_interrupt_sw <= '1';
                end if;
                    state_next <= write_pc;

            when write_pc =>

                if hw_pending = '1' then
                    is_interrupt_hw <= '1';
                else
                    is_interrupt_sw <= '1';
                end if;

                pc_src_int <= '1';
                state_next <= wait_1cycle_state;     

            when wait_1cycle_state =>
                pc_src_int <= '0';
                is_interrupt_hw <= '0';  
                is_interrupt_sw <= '0'; 
                -- hw_pending <= '0'; moved to process(clk, rst_n) -- modified by eid
                state_next <= normal; 

            when hw_intr_1 =>
                is_interrupt_hw <= '1';
                is_interrupt <= '1';
                HW_INT_Push_PC <= '1'; -- modified by eid

                mem_write     <= '1';

                sp_en         <= '1';
                sp_op         <= DEC_SP;


                store_flags <= '1';
                mem_wdata_sel <= "10"; -- choose pc

                mem_addr_sel <= MADDR_SP;

                state_next <= hw_intr_2;

            when hw_intr_2 =>
                is_interrupt_hw <= '1';
                is_interrupt <= '1';
                INT_read_PC <= '1'; -- modified by eid

                mem_read     <= '1';

                mem_addr_sel <= MADDR_VEC_1;

                if interrupt_in_mem = '1' then
                    state_next <= push_pc;
                else
                    state_next <= hw_intr_2;

                end if;

            when swap =>
                    swap_active <= '0';
                    read2_src <= '1';
                    reg_write <= '1';
                    is_swap_second <='1';

                    alu_op <= ALU_PASS_A;
                    if branch_taken = '1' then
                        state_next <= branch_wait_1cycle;
                    elsif valid_in = '0' then        -- modification 2
                        state_next <= state_reg;     -- modification 2 (stay in swap during stall)
                    elsif hw_pending = '1' then
                        state_next <= hw_intr_1;
                    else
                        state_next <= normal;                       
                    end if;


            when fetch_imm_cycle =>
                    fetch_imm <= '1';
                    if branch_taken = '1' then
                        state_next <= branch_wait_1cycle;
                    elsif valid_in = '0' then        -- modification 2
                        state_next <= state_reg;     -- modification 2 (stay in fetch_imm_cycle during mem_busy)
                    elsif hw_pending = '1' then
                        state_next <= hw_intr_1;
                    else
                        state_next <= normal;                       
                    end if;

            when branch_wait_1cycle =>
                    state_next <= normal;

            when normal =>

                if hw_intr_in = '1' then
                    state_next <= hw_intr_1;
                elsif branch_taken = '1' then
                    state_next <= branch_wait_1cycle;

                elsif branch_taken = '0' then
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

                            alu_op   <= ALU_PASS_B;
                            out_en   <= '1';
                            read2_src <= '1';

                            --valid_out <= '1';

                        when OP_IN =>

                            alu_op    <= ALU_PASS_A;
                            select_in <= '1';
                            reg_write <= '1';

                            --valid_out <= '1';


                        when OP_MOV =>

                            alu_op    <= ALU_PASS_A;
                            reg_write <= '1';

                            --valid_out <= '1';

                        when OP_SWAP =>
                            swap_active <= '1';
                            reg_write <= '1';
                            alu_op <= ALU_PASS_B;
                            read2_src <= '1';
                            is_swap_first <= '1';

                            state_next <= swap;

                        when OP_ADD =>

                            alu_op    <= ALU_ADD;
                            reg_write <= '1';
                            flags_en  <= '1';

                            --valid_out <= '1';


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

                            state_next <= fetch_imm_cycle;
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

                            state_next <= fetch_imm_cycle;
                            --valid_out <= '1';


                        ----------------------------------------
                        -- SHR
                        ----------------------------------------

                        when OP_SHR =>

                            alu_op    <= ALU_SHR;
                            alu_src   <= '1';
                            reg_write <= '1';
                            flags_en  <= '1';

                            state_next <= fetch_imm_cycle;

                            --valid_out <= '1';


                        ----------------------------------------
                        -- PUSH
                        ----------------------------------------

                        when OP_PUSH =>

                            alu_op        <= ALU_PASS_B;
                            read2_src     <= '1';

                            mem_write     <= '1';
                            mem_addr_sel  <= MADDR_SP;
                            mem_wdata_sel <= "00";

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
                            
                            state_next <= fetch_imm_cycle;

                            --valid_out <= '1';


                        ----------------------------------------
                        -- LDD
                        ----------------------------------------

                        when OP_LDD =>

                            mem_read     <= '1';
                            mem_addr_sel <= MADDR_ALU2;

                            reg_write    <= '1';
                            mem_to_reg   <= '1';

                            state_next <= fetch_imm_cycle;
                            --valid_out <= '1';


                        ----------------------------------------
                        -- STD
                        ----------------------------------------

                        when OP_STD =>

                            alu_op       <= ALU_PASS_A;

                            mem_write    <= '1';
                            mem_addr_sel <= MADDR_ALU2;

                            mem_wdata_sel <= "00";

                            state_next <= fetch_imm_cycle;
                            --valid_out <= '1';



                        ----------------------------------------
                        -- JZ
                        ----------------------------------------

                        when OP_JZ =>

                            jz <= '1';

                            state_next <= fetch_imm_cycle;
                        --valid_out <= '1';

                        ----------------------------------------
                        -- JN
                        ----------------------------------------

                        when OP_JN =>

                            jn <= '1';

                            state_next <= fetch_imm_cycle;
                            --valid_out <= '1';


                        ----------------------------------------
                        -- JC
                        ----------------------------------------

                        when OP_JC =>

                            jc <= '1';

                            state_next <= fetch_imm_cycle;
                            --valid_out <= '1';

                        ----------------------------------------
                        -- JMP
                        ----------------------------------------

                        when OP_JMP =>

                            call_instr <= '1';
                            
                            state_next <= fetch_imm_cycle;
                            --valid_out <= '1';


                        ----------------------------------------
                        -- CALL
                        ----------------------------------------

                        when OP_CALL =>

                            call_instr    <= '1';

                            mem_write     <= '1';
                            mem_addr_sel  <= MADDR_SP;
                            mem_wdata_sel <= "01";

                            sp_en         <= '1';
                            sp_op         <= DEC_SP; -- Decrement SP

                            state_next <= fetch_imm_cycle;
                            --valid_out <= '1';

                        ----------------------------------------
                        -- RET
                        ----------------------------------------

                        when OP_RET =>

                            mem_read     <= '1';
                            mem_addr_sel <= MADDR_SP_PLUS1;

                            sp_en        <= '1';
                            sp_op        <= INC_SP; -- Increment SP

                            ret_rti_out <= '1';
                            --valid_out <= '1';


                        -- formulating first instruction, to write pc + 1
                        when OP_INT =>
                        -- stored_index_bit <= index_bit; moved to process(clk, rst_n) -- modified by eid

                        mem_write     <= '1';

                        sp_en         <= '1';
                        sp_op         <= DEC_SP;

                        is_interrupt <= '1';

                        store_flags <= '1';
                        mem_wdata_sel <= "01"; -- choose pc + 1

                        mem_addr_sel <= MADDR_SP;
                        state_next <= sw_intr;

                        when OP_RTI =>

                        mem_read      <= '1';
                        mem_addr_sel <= MADDR_SP_PLUS1;

                        restore_flags <= '1';

                        sp_en         <= '1';
                        sp_op         <= INC_SP;
                        
                        ret_rti_out <= '1';
                        when others =>

                            --valid_out <= '0'; 

                    end case;

                    if valid_in = '0' then       -- modification 2
                        state_next <= state_reg; -- modification 2
                    end if;                      -- modification 2
                end if;

            when others =>
                state_next<=state_reg;
            end case;
            -- end if; -- modification 2 (removed outer wrapper)

        else
            state_next<=reset;
        end if;
    end process;

end architecture rtl;