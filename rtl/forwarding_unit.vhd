library ieee;
use ieee.std_logic_1164.all;

entity forwarding_unit is
    port (
        id_ex1_rsrc1, id_ex1_rsrc2 : in std_logic_vector(2 downto 0);
        id_ex1_use_a, id_ex1_swap_first : in std_logic;
        ex1_ex2_valid, ex1_ex2_regwr, ex1_ex2_mem_read, ex1_ex2_swap_first : in std_logic;
        ex1_ex2_rdst : in std_logic_vector(2 downto 0);
        ex2_mem_valid, ex2_mem_regwr, ex2_mem_mem_read : in std_logic;
        ex2_mem_rdst : in std_logic_vector(2 downto 0);
        mem_wb_valid, mem_wb_regwr : in std_logic;
        mem_wb_rdst : in std_logic_vector(2 downto 0);
        fwd_a_sel, fwd_b_sel : out std_logic_vector(1 downto 0)
    );
end entity;

architecture rtl of forwarding_unit is
    signal ex2_write, mem_write, wb_write : std_logic;
    signal a_sel : std_logic_vector(1 downto 0);

    function select_source(
        source, ex2_dst, mem_dst, wb_dst : std_logic_vector(2 downto 0);
        ex2_en, mem_en, wb_en, ex2_load, mem_load : std_logic
    ) return std_logic_vector is
    begin
        if ex2_en = '1' and source = ex2_dst then
            if ex2_load = '0' then
                return "10";
            end if;
        elsif mem_en = '1' and source = mem_dst then
            if mem_load = '0' then
                return "11";
            end if;
        elsif wb_en = '1' and source = wb_dst then
            return "01";
        end if;
        return "00";
    end function;
begin
    -- When the second SWAP operation is in EX1, ignore the first write in EX2.
    ex2_write <= ex1_ex2_valid and ex1_ex2_regwr and
                 not (ex1_ex2_swap_first and not id_ex1_swap_first);
    mem_write <= ex2_mem_valid and ex2_mem_regwr;
    wb_write <= mem_wb_valid and mem_wb_regwr;
    a_sel <= select_source(id_ex1_rsrc1, ex1_ex2_rdst, ex2_mem_rdst, mem_wb_rdst,
                           ex2_write, mem_write, wb_write, ex1_ex2_mem_read, ex2_mem_mem_read);
    fwd_a_sel <= a_sel when id_ex1_use_a = '1' else "00";
    fwd_b_sel <= select_source(id_ex1_rsrc2, ex1_ex2_rdst, ex2_mem_rdst, mem_wb_rdst,
                               ex2_write, mem_write, wb_write, ex1_ex2_mem_read, ex2_mem_mem_read);
end architecture;
