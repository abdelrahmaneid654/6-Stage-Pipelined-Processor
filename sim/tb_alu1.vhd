library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;
use work.pkg_cpu.all;

entity tb_alu1 is
end entity;

architecture test of tb_alu1 is
    subtype word is std_logic_vector(31 downto 0);
    type word_list is array (natural range <>) of word;
    constant operands : word_list := (x"00000000", x"00000001", x"00000002",
        x"7FFFFFFF", x"80000000", x"80000001", x"FFFFFFFF", x"A53C69D2");
    signal a, b, result : word := (others => '0');
    signal opcode : std_logic_vector(3 downto 0) := ALU_NOP;
    signal carry_in : std_logic := '0';
    signal flags : std_logic_vector(2 downto 0);
begin
    dut : entity work.alu1 port map (a, b, opcode, carry_in, result, flags);

    stimulus : process
        procedure check(expected : word; carry : std_logic) is
        begin
            wait for 1 ns;
            assert result = expected and flags(FLAG_C) = carry and
                   flags(FLAG_N) = expected(31) and
                   ((flags(FLAG_Z) = '1') = (expected = x"00000000"))
                report "ALU mismatch, opcode " & to_hstring(opcode) &
                       ", A=" & to_hstring(a) & ", B=" & to_hstring(b)
                severity failure;
        end procedure;
        variable extended : unsigned(32 downto 0);
        variable shifted_carry : std_logic;
    begin
        for left_operand in operands'range loop
            a <= operands(left_operand);
            carry_in <= '0';
            for right_operand in operands'range loop
                b <= operands(right_operand);
                opcode <= ALU_ADD;
                extended := resize(unsigned(operands(left_operand)), 33) +
                            resize(unsigned(operands(right_operand)), 33);
                check(std_logic_vector(extended(31 downto 0)), extended(32));
                opcode <= ALU_SUB;
                extended := resize(unsigned(operands(left_operand)), 33) -
                            resize(unsigned(operands(right_operand)), 33);
                check(std_logic_vector(extended(31 downto 0)), extended(32));
                opcode <= ALU_AND;
                check(operands(left_operand) and operands(right_operand), '0');
                opcode <= ALU_PASS_A;
                check(operands(left_operand), '0');
                opcode <= ALU_PASS_B;
                check(operands(right_operand), '0');
                opcode <= ALU_NOT;
                check(not operands(left_operand), '0');
            end loop;
            opcode <= ALU_INC;
            extended := resize(unsigned(operands(left_operand)), 33) + 1;
            check(std_logic_vector(extended(31 downto 0)), extended(32));

            for carry in std_logic range '0' to '1' loop
                carry_in <= carry;
                for count in 0 to 65 loop
                    b <= std_logic_vector(to_unsigned(count, 32));
                    opcode <= ALU_SHL;
                    if count = 0 then
                        shifted_carry := carry;
                    elsif count <= 32 then
                        shifted_carry := operands(left_operand)(32 - count);
                    else
                        shifted_carry := '0';
                    end if;
                    check(std_logic_vector(shift_left(unsigned(operands(left_operand)), count)), shifted_carry);
                    opcode <= ALU_SHR;
                    check(std_logic_vector(shift_right(unsigned(operands(left_operand)), count)), carry);
                end loop;
                b <= x"00010000";
                opcode <= ALU_SHL;
                check(x"00000000", '0');
                opcode <= ALU_SHR;
                check(x"00000000", carry);
            end loop;
        end loop;
        report "PASS: shared ALU arithmetic and shift boundaries";
        finish;
        wait;
    end process;
end architecture;
