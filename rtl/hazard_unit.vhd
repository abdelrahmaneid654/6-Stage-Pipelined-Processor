library ieee;
use ieee.std_logic_1164.all;

entity hazard_unit is
    port (
        mem_busy, fetch_imm, id_valid, ex1_valid, ex2_valid, mem_valid, wb_valid : in std_logic;
        hold_valid, id_use_rsrc1, id_use_rsrc2 : in std_logic;
        id_rsrc1, id_rsrc2, ex1_rdst, ex2_rdst : in std_logic_vector(2 downto 0);
        ex1_load, ex2_load, swap_first, serial_int, branch_taken : in std_logic;
        return_ex2, return_mem, return_wb : in std_logic;
        stop_fetch, intr_pc_write, software_flush : in std_logic;
        booting, reset_pc_write, halt_ex2, halted : in std_logic;
        pc_write : out std_logic;
        pc_src : out std_logic_vector(1 downto 0);
        hold_en, hold_flush, direct_instr, flush_decode : out std_logic;
        fetch_instr, fetch_immediate, id_ex1_valid_out, ex1_ex2_valid_out : out std_logic;
        pipeline_empty : out std_logic;
        ex1_match, ex2_match : out std_logic_vector(1 downto 0)
    );
end entity;

architecture rtl of hazard_unit is
    signal load_use : std_logic;
    signal younger_kill : std_logic;
begin
    ex1_match(0) <= '1' when ex1_rdst = id_rsrc1 else '0';
    ex1_match(1) <= '1' when ex1_rdst = id_rsrc2 else '0';
    ex2_match(0) <= '1' when ex2_rdst = id_rsrc1 else '0';
    ex2_match(1) <= '1' when ex2_rdst = id_rsrc2 else '0';

    load_use <= '1' when id_valid = '1' and (
        (ex1_valid = '1' and ex1_load = '1' and
            ((id_use_rsrc1 = '1' and ex1_match(0) = '1') or
             (id_use_rsrc2 = '1' and ex1_match(1) = '1'))) or
        (ex2_valid = '1' and ex2_load = '1' and
            ((id_use_rsrc1 = '1' and ex2_match(0) = '1') or
             (id_use_rsrc2 = '1' and ex2_match(1) = '1')))) else '0';

    younger_kill <= branch_taken or return_ex2 or return_mem or return_wb or
                    software_flush or halt_ex2;
    flush_decode <= younger_kill;
    id_ex1_valid_out <= id_valid and not (load_use or younger_kill or halted or booting or
                                        (fetch_imm and mem_busy));
    ex1_ex2_valid_out <= ex1_valid and not younger_kill;

    fetch_immediate <= id_ex1_valid_out and fetch_imm;

    fetch_instr <= not (booting or halted or younger_kill or stop_fetch or mem_busy or
                        load_use or swap_first or fetch_imm or serial_int);

    pc_write <= reset_pc_write or intr_pc_write or return_wb or branch_taken or
                software_flush or fetch_instr or fetch_immediate;

    pc_src <= "10" when reset_pc_write = '1' or intr_pc_write = '1' or return_wb = '1' else
              "11" when software_flush = '1' else
              "01" when branch_taken = '1' else "00";

    hold_en <= id_valid and not (hold_valid or younger_kill) and
               (not id_ex1_valid_out or swap_first);

    hold_flush <= younger_kill or (hold_valid and id_ex1_valid_out and not swap_first);

    direct_instr <= not hold_valid;
    
    pipeline_empty <= not (id_valid or ex1_valid or ex2_valid or mem_valid or wb_valid);
end architecture;
