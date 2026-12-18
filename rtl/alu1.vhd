library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

-- Area-optimised ALU1.
--   * ADD / SUB / INC share ONE 32-bit adder  (SUB = A + ~B + 1, INC = A + 0 + 1)
--   * SHL / SHR share ONE barrel shifter      (SHL = reverse -> shift right -> reverse)
-- Functionally identical to the original alu1 (same result, same C/N/Z),
-- including: C = borrow for SUB, SHL carry = last bit shifted out,
-- SHR leaves C unchanged, shift amount >= 32 gives 0.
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

    -- adder
    signal add_b    : std_logic_vector(31 downto 0);
    signal add_cin  : std_logic;
    signal add_sum  : unsigned(33 downto 0);   -- {carry, result(31:0), junk}

    -- shifter
    signal is_shl   : std_logic;
    signal rev_a    : std_logic_vector(31 downto 0);
    signal sh_in    : std_logic_vector(31 downto 0);
    signal sh_big   : std_logic;               -- amount >= 32
    signal sh_n     : integer range 0 to 31;
    signal sh_w     : unsigned(32 downto 0);
    signal sh_s     : unsigned(32 downto 0);
    signal sh_data  : std_logic_vector(31 downto 0);
    signal sh_rev   : std_logic_vector(31 downto 0);
    signal sh_carry : std_logic;

    signal res      : std_logic_vector(31 downto 0);
    signal c_out    : std_logic;

begin

    ----------------------------------------------------------------------------
    -- Single adder / subtractor / incrementer
    ----------------------------------------------------------------------------
    add_b   <= op_b       when alu_op = ALU_ADD else
               not op_b   when alu_op = ALU_SUB else
               (others => '0');                           -- ALU_INC

    add_cin <= '1' when (alu_op = ALU_SUB or alu_op = ALU_INC) else '0';

    -- carry-in trick: append cin as an extra LSB on both operands
    add_sum <= unsigned('0' & op_a & '1') + unsigned('0' & add_b & add_cin);

    ----------------------------------------------------------------------------
    -- Single barrel shifter (logical shift right on a possibly reversed input)
    ----------------------------------------------------------------------------
    is_shl <= '1' when alu_op = ALU_SHL else '0';

    gen_rev : for i in 0 to 31 generate
        rev_a(i) <= op_a(31 - i);
    end generate;

    sh_in  <= rev_a when is_shl = '1' else op_a;

    sh_big <= '0' when op_b(31 downto 5) = (26 downto 0 => '0') else '1';
    sh_n   <= to_integer(unsigned(op_b(4 downto 0)));

    sh_w   <= unsigned(sh_in & '0');                      -- bit0 = 0
    sh_s   <= shift_right(sh_w, sh_n);

    sh_data <= (others => '0') when sh_big = '1' else std_logic_vector(sh_s(32 downto 1));

    gen_unrev : for i in 0 to 31 generate
        sh_rev(i) <= sh_data(31 - i);
    end generate;

    -- SHL carry: last bit shifted out (a(32-n)); n=0 keeps carry; n=32 -> a(0); n>32 -> 0
    sh_carry <= op_a(0)  when op_b = x"00000020" else
                '0'      when sh_big = '1'       else
                carry_in when sh_n = 0           else
                sh_s(0);

    ----------------------------------------------------------------------------
    -- Result / carry select
    ----------------------------------------------------------------------------
    process (all)
    begin
        res   <= (others => '0');
        c_out <= carry_in;

        case alu_op is
            when ALU_PASS_A =>
                res <= op_a;

            when ALU_PASS_B =>
                res <= op_b;

            when ALU_NOT =>
                res <= not op_a;

            when ALU_INC | ALU_ADD =>
                res   <= std_logic_vector(add_sum(32 downto 1));
                c_out <= add_sum(33);

            when ALU_SUB =>
                res   <= std_logic_vector(add_sum(32 downto 1));
                c_out <= not add_sum(33);                 -- C = borrow

            when ALU_AND =>
                res <= op_a and op_b;

            when ALU_SHL =>
                res   <= sh_rev;
                c_out <= sh_carry;

            when ALU_SHR =>
                res <= sh_data;                           -- C unchanged

            when ALU_SETC =>
                c_out <= '1';

            when others =>
                null;
        end case;
    end process;

    result <= res;

    flags_out(FLAG_C) <= c_out;
    flags_out(FLAG_N) <= res(31);
    flags_out(FLAG_Z) <= '1' when res = x"00000000" else '0';

end architecture rtl;