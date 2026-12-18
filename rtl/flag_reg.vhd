library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity flag_reg is
    port (
        clk            : in  std_logic;
        rst_n          : in  std_logic;
        valid_in       : in  std_logic;
        branch_taken       : in  std_logic;
        flags_in       : in  std_logic_vector(2 downto 0);
        flag_en        : in  std_logic;
        clear_flags    : in  std_logic_vector(2 downto 0);
        store_flags    : in  std_logic;
        preserve_flags : in  std_logic;
        ccr_out        : out std_logic_vector(2 downto 0)
    );
end entity flag_reg;

architecture rtl of flag_reg is

    signal ccr : std_logic_vector(2 downto 0);
    signal reserved_flags : std_logic_vector(2 downto 0);

begin

    process(clk, rst_n)
    begin

        if rst_n = '0' then

            ccr <= (others => '0');
            reserved_flags <= (others => '0');

        elsif rising_edge(clk) then

            if (valid_in = '1' or branch_taken='1')then

                if store_flags = '1' then
                    reserved_flags <= ccr;
                end if;

                if preserve_flags = '1' then
                    ccr <= reserved_flags;
                else

                    for i in 0 to 2 loop

                        if clear_flags(i) = '1' then
                            ccr(i) <= '0';

                        elsif flag_en = '1' then
                            ccr(i) <= flags_in(i);

                        end if;

                    end loop;

                end if;

            end if;

        end if;

    end process;

    ccr_out <= ccr;

end architecture rtl;

