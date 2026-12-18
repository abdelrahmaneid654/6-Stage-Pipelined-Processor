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
    signal subtract, shift_left_op, count_in_range, count_is_32 : std_logic;
    signal add_b, oriented, shifted, shift_result, res : std_logic_vector(31 downto 0);
    signal sum : unsigned(33 downto 0);
    signal barrel : unsigned(32 downto 0);
    signal shift_amount : natural range 0 to 31;
    signal left_carry : std_logic;
begin
    subtract <= '1' when alu_op = ALU_SUB else '0';
    add_b <= x"00000001" when alu_op = ALU_INC else
             not op_b when subtract = '1' else op_b;
    -- The extra low bit injects +1 for subtraction into the same carry chain.
    sum <= unsigned('0' & op_a & '1') + unsigned('0' & add_b & subtract);

    shift_left_op <= '1' when alu_op = ALU_SHL else '0';
    count_in_range <= '1' when op_b(31 downto 5) = (31 downto 5 => '0') else '0';
    count_is_32 <= '1' when op_b = x"00000020" else '0';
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

    with alu_op select
        res <= op_a when ALU_PASS_A,
               op_b when ALU_PASS_B,
               not op_a when ALU_NOT,
               std_logic_vector(sum(32 downto 1)) when ALU_ADD | ALU_SUB | ALU_INC,
               op_a and op_b when ALU_AND,
               shift_result and (31 downto 0 => count_in_range) when ALU_SHL | ALU_SHR,
               (others => '0') when others;

    with alu_op select
        flags_out(FLAG_C) <= sum(33) xor subtract when ALU_ADD | ALU_SUB | ALU_INC,
                             left_carry when ALU_SHL,
                             '1' when ALU_SETC,
                             carry_in when others;
    flags_out(FLAG_N) <= res(31);
    flags_out(FLAG_Z) <= '1' when res = x"00000000" else '0';
    result <= res;
end architecture rtl;
