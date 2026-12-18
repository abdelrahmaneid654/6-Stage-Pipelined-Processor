library ieee;
use ieee.std_logic_1164.all;

entity forwarding_unit is
    port (
        rsrc1, rsrc2, wb_rdst : in std_logic_vector(2 downto 0);
        ex2_match, mem_match : in std_logic_vector(1 downto 0);
        use_reg_a, use_reg_b : in std_logic;
        ex2_writer, ex2_load, mem_writer, mem_load, wb_writer : in std_logic;
        fwd_a_mask, fwd_b_mask : out std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of forwarding_unit is
    signal ex2_hits, mem_hits, wb_hits, register_use : std_logic_vector(1 downto 0);
    type mask_pair is array (0 to 1) of std_logic_vector(3 downto 0);
    signal select_data : mask_pair;
begin
    register_use <= use_reg_b & use_reg_a;
    wb_hits(0) <= '1' when rsrc1 = wb_rdst and wb_writer = '1' else '0';
    wb_hits(1) <= '1' when rsrc2 = wb_rdst and wb_writer = '1' else '0';

    operand : for source in 0 to 1 generate
        ex2_hits(source) <= ex2_writer and ex2_match(source);
        mem_hits(source) <= mem_writer and mem_match(source) and not ex2_hits(source);
        -- A younger load blocks older matches even before its data is ready.
        select_data(source)(2) <= register_use(source) and ex2_hits(source) and not ex2_load;
        select_data(source)(3) <= register_use(source) and mem_hits(source) and not mem_load;
        select_data(source)(1) <= register_use(source) and wb_hits(source) and
                                  not (ex2_hits(source) or mem_hits(source));
        select_data(source)(0) <= register_use(source) and
                                  not (select_data(source)(1) or select_data(source)(2) or
                                       select_data(source)(3));
    end generate;
    fwd_a_mask <= select_data(0);
    fwd_b_mask <= select_data(1);
end architecture;
