library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity alu1 is
    port (
        op_a      : in  std_logic_vector(31 downto 0);
        op_b      : in  std_logic_vector(31 downto 0);
        alu_op    : in  std_logic_vector(3 downto 0);
        carry_in  : in  std_logic;
        result    : out std_logic_vector(31 downto 0);
        flags_out : out std_logic_vector(2 downto 0)
    );
end entity alu1;

architecture rtl of alu1 is

    signal temp : unsigned(32 downto 0);
    signal res  : std_logic_vector(31 downto 0);

    signal shift_amount : integer range 0 to 32;
    signal left_carry : std_logic;

begin

    shift_amount <= 0 when alu_op /= ALU_SHL and alu_op /= ALU_SHR else
                    32 when unsigned(op_b) >= 32
                    else to_integer(unsigned(op_b(4 downto 0)));

    left_carry <= carry_in when shift_amount = 0 else
                   '0' when unsigned(op_b) > 32 else
                   op_a(32 - shift_amount);

    with alu_op select
        temp <=
            unsigned(carry_in & op_a)
                when ALU_PASS_A,

            unsigned(carry_in & op_b)
                when ALU_PASS_B,

            unsigned(carry_in & (not op_a))
                when ALU_NOT,

            unsigned('0' & op_a) + 1
                when ALU_INC,

            unsigned('0' & op_a) + unsigned('0' & op_b)
                when ALU_ADD,

            unsigned('0' & op_a) - unsigned('0' & op_b)
                when ALU_SUB,

            unsigned(carry_in & (op_a and op_b))
                when ALU_AND,

            left_carry & shift_left(unsigned(op_a), shift_amount)
                when ALU_SHL,

            carry_in & shift_right(unsigned(op_a), shift_amount)
                when ALU_SHR,

            unsigned'('1' & x"00000000")
                when ALU_SETC,

            unsigned'(carry_in & x"00000000")
                when others;

    res <= std_logic_vector(temp(31 downto 0));

    result <= res;

    flags_out(FLAG_C) <= temp(32);

    flags_out(FLAG_N) <= res(31);

    flags_out(FLAG_Z) <= '1' when res = x"00000000"
                         else '0';

end architecture rtl;