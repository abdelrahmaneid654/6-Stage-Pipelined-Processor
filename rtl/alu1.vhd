library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity alu1 is
    port (
        op_a, op_b : in std_logic_vector(31 downto 0);
        alu_op : in std_logic_vector(3 downto 0);
        carry_in : in std_logic;
        result : out std_logic_vector(31 downto 0);
        flags_out : out std_logic_vector(2 downto 0)
    );
end entity alu1;

architecture rtl of alu1 is
    signal subtract, increment : std_logic;
    signal shift_left_op, shift_enable, count_high_zero : std_logic;
    signal count_in_range, count_is_32 : std_logic;
    signal logic_enable, arithmetic_enable, logic_ignore_a, logic_ignore_b, logic_invert : std_logic;
    signal add_b, oriented, shifted, shift_result, logic_result, res : std_logic_vector(31 downto 0);
    signal sum : unsigned(33 downto 0);
    signal barrel : unsigned(32 downto 0);
    signal shift_amount : natural range 0 to 31;
    signal left_carry : std_logic;
begin
    subtract <= '1' when alu_op = ALU_SUB else '0';
    increment <= '1' when alu_op = ALU_INC else '0';
    add_b(0) <= (op_b(0) xor subtract) or increment;
    addend : for i in 1 to 31 generate
        add_b(i) <= (op_b(i) xor subtract) and not increment;
    end generate;
    -- The extra low bit injects +1 for subtraction into the same carry chain.
    sum <= unsigned('0' & op_a & '1') + unsigned('0' & add_b & subtract);

    shift_left_op <= '1' when alu_op = ALU_SHL else '0';
    count_high_zero <= '1' when op_b(31 downto 6) = (31 downto 6 => '0') else '0';
    count_in_range <= count_high_zero and not op_b(5);
    count_is_32 <= count_high_zero and op_b(5) when shift_amount = 0 else '0';
    shift_enable <= count_in_range when alu_op = ALU_SHL or alu_op = ALU_SHR else '0';
    shift_amount <= to_integer(unsigned(op_b(4 downto 0)))
                    when alu_op = ALU_SHL or alu_op = ALU_SHR else 0;

    -- Reversing the order of bits allows SHL to use the same right barrel as SHR.
    -- Its extra low bit receives the last discarded bit.
    barrel <= shift_right(unsigned(oriented & '0'), shift_amount);
    shifted <= std_logic_vector(barrel(32 downto 1));
    orient_bits : for bit_index in 0 to 31 generate
        oriented(bit_index) <= op_a(31 - bit_index) when shift_left_op = '1' else op_a(bit_index);
        shift_result(bit_index) <= shifted(31 - bit_index) when shift_left_op = '1' else shifted(bit_index);
    end generate;
    left_carry <= op_a(0) when count_is_32 = '1' else
                  '0' when count_in_range = '0' else
                  carry_in when shift_amount = 0 else barrel(0);

    -- Pass A/B, NOT and AND share one bitwise truth function. The result
    -- selector has three sources: logical, arithmetic and shift.
    logic_ignore_a <= '1' when alu_op = ALU_PASS_B else '0';
    logic_ignore_b <= '0' when alu_op = ALU_AND or alu_op = ALU_PASS_B else '1';
    logic_invert <= '1' when alu_op = ALU_NOT else '0';
    logic_enable <= '1' when alu_op = ALU_PASS_A or alu_op = ALU_PASS_B or
                             alu_op = ALU_NOT or alu_op = ALU_AND else '0';
    arithmetic_enable <= '1' when alu_op = ALU_ADD or alu_op = ALU_SUB or alu_op = ALU_INC else '0';
    select_result : for i in 0 to 31 generate
        logic_result(i) <= ((op_a(i) or logic_ignore_a) and (op_b(i) or logic_ignore_b)) xor logic_invert;
        res(i) <= (logic_enable and logic_result(i)) or
                  (arithmetic_enable and sum(i + 1)) or
                  (shift_enable and shift_result(i));
    end generate;

    with alu_op select
        flags_out(FLAG_C) <= sum(33) xor subtract when ALU_ADD | ALU_SUB | ALU_INC,
                             left_carry when ALU_SHL,
                             '1' when ALU_SETC,
                             carry_in when others;
    flags_out(FLAG_N) <= res(31);
    flags_out(FLAG_Z) <= '1' when res = x"00000000" else '0';
    result <= res;
end architecture rtl;
