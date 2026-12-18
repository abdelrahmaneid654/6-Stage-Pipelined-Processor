library ieee;
use ieee.std_logic_1164.all;
use work.pkg_cpu.all;

entity control_unit is
    port (
        clk, rst_n, valid_in, issue, flush : in std_logic;
        opcode : in std_logic_vector(5 downto 0);
        reg_write, mem_to_reg, mem_read, mem_write : out std_logic;
        mem_addr_sel : out std_logic_vector(2 downto 0);
        mem_wdata_sel, sp_en, sp_op, alu_src : out std_logic;
        alu_op : out std_logic_vector(3 downto 0);
        flag_en : out std_logic_vector(2 downto 0);
        jz, jn, jc, call_instr, is_interrupt, restore_flags : out std_logic;
        out_en, select_in, swap_first, swap_second, is_hlt, fetch_imm : out std_logic;
        use_src1, use_src2 : out std_logic
    );
end entity;

architecture rtl of control_unit is
    signal second : std_logic;
begin
    process(clk, rst_n)
    begin
        if rst_n = '0' then
            second <= '0';
        elsif rising_edge(clk) then
            if flush = '1' then
                second <= '0';
            elsif issue = '1' and opcode = OP_SWAP then
                second <= not second;
            end if;
        end if;
    end process;

    swap_first  <= valid_in and not second when opcode = OP_SWAP else '0';
    swap_second <= valid_in and second when opcode = OP_SWAP else '0';
    fetch_imm <= valid_in when opcode = OP_IADD or opcode = OP_SHL or
        opcode = OP_SHR or opcode = OP_LDM or opcode = OP_LDD or
        opcode = OP_STD or opcode = OP_JZ or opcode = OP_JN or
        opcode = OP_JC or opcode = OP_JMP or opcode = OP_CALL else '0';

    process(all)
    begin
        reg_write <= '0';
        mem_to_reg <= '0';
        mem_read <= '0';
        mem_write <= '0';
        mem_addr_sel <= MADDR_PC;
        mem_wdata_sel <= '0';
        sp_en <= '0';
        sp_op <= INC_SP;
        alu_src <= '0';
        alu_op <= ALU_NOP;
        flag_en <= "000";
        jz <= '0';
        jn <= '0';
        jc <= '0';
        call_instr <= '0';
        is_interrupt <= '0';
        restore_flags <= '0';
        out_en <= '0';
        select_in <= '0';
        is_hlt <= '0';
        use_src1 <= '0';
        use_src2 <= '0';

        if valid_in = '1' then
            case opcode is
                when OP_HLT =>
                    is_hlt <= '1';
                when OP_SETC =>
                    alu_op <= ALU_SETC;
                    flag_en <= "100";
                when OP_NOT | OP_INC =>
                    reg_write <= '1';
                    use_src1 <= '1';
                    if opcode = OP_NOT then
                        alu_op <= ALU_NOT;
                        flag_en <= "011";
                    else
                        alu_op <= ALU_INC;
                        flag_en <= "111";
                    end if;
                when OP_OUT | OP_PUSH =>
                    alu_op <= ALU_PASS_A;
                    use_src1 <= '1';
                    if opcode = OP_OUT then
                        out_en <= '1';
                    else
                        mem_write <= '1';
                        mem_addr_sel <= MADDR_SP;
                        sp_en <= '1';
                        sp_op <= DEC_SP;
                    end if;
                when OP_IN =>
                    alu_op <= ALU_PASS_A;
                    reg_write <= '1';
                    select_in <= '1';
                when OP_MOV | OP_SWAP =>
                    alu_op <= ALU_PASS_A;
                    reg_write <= '1';
                    use_src1 <= '1';
                    -- Check both original operands before issuing the first write.
                    use_src2 <= swap_first;
                when OP_ADD | OP_SUB | OP_AND | OP_CMP =>
                    use_src1 <= '1';
                    use_src2 <= '1';
                    reg_write <= '1';
                    flag_en <= "111";
                    case opcode is
                        when OP_ADD => alu_op <= ALU_ADD;
                        when OP_SUB => alu_op <= ALU_SUB;
                        when OP_AND => alu_op <= ALU_AND; flag_en <= "011";
                        when others => alu_op <= ALU_SUB; reg_write <= '0';
                    end case;
                when OP_IADD | OP_SHL | OP_SHR =>
                    alu_src <= '1';
                    reg_write <= '1';
                    use_src1 <= '1';
                    flag_en <= "111";
                    case opcode is
                        when OP_IADD => alu_op <= ALU_ADD;
                        when OP_SHL => alu_op <= ALU_SHL;
                        when others => alu_op <= ALU_SHR; flag_en <= "011";
                    end case;
                when OP_LDM =>
                    alu_op <= ALU_PASS_B;
                    alu_src <= '1';
                    reg_write <= '1';
                when OP_LDD | OP_STD =>
                    mem_addr_sel <= MADDR_ALU2;
                    use_src2 <= '1';
                    if opcode = OP_LDD then
                        mem_read <= '1';
                        mem_to_reg <= '1';
                        reg_write <= '1';
                    else
                        alu_op <= ALU_PASS_A;
                        use_src1 <= '1';
                        mem_write <= '1';
                    end if;
                when OP_JZ => jz <= '1';
                when OP_JN => jn <= '1';
                when OP_JC => jc <= '1';
                when OP_JMP => call_instr <= '1';
                when OP_CALL =>
                    call_instr <= '1';
                    mem_write <= '1';
                    mem_addr_sel <= MADDR_SP;
                    mem_wdata_sel <= '1';
                    sp_en <= '1';
                    sp_op <= DEC_SP;
                when OP_POP | OP_RET | OP_RTI =>
                    mem_read <= '1';
                    mem_addr_sel <= MADDR_SP_PLUS1;
                    sp_en <= '1';
                    if opcode = OP_POP then
                        reg_write <= '1';
                        mem_to_reg <= '1';
                    elsif opcode = OP_RTI then
                        restore_flags <= '1';
                    end if;
                when OP_INT => is_interrupt <= '1';
                when others => null;
            end case;
        end if;
    end process;
end architecture;
