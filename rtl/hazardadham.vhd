library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity hazard_unit is
    port
    (
        -- Memory
        mem_busy  : in std_logic;
        fetch_imm : in std_logic;

        -- Valid Bits
        id_valid  : in std_logic;
        ex1_valid : in std_logic;
        ex2_valid : in std_logic;
        mem_valid : in std_logic;
        wb_valid  : in std_logic;

        -- Hold Register
        hold_valid : in std_logic;

        -- Source Registers
        id_rsrc1 : in std_logic_vector(2 downto 0);
        id_rsrc2 : in std_logic_vector(2 downto 0);

        id_use_rsrc1 : in std_logic;
        id_use_rsrc2 : in std_logic;

        -- EX1
        ex1_mem_read : in std_logic;
        ex1_rdst     : in std_logic_vector(2 downto 0);

        -- EX2
        ex2_mem_read : in std_logic;
        ex2_rdst     : in std_logic_vector(2 downto 0);

        -- SWAP
        swap_first : in std_logic;

        -- Branch
        branch_taken : in std_logic;

        -- RET and RTI
        return_ex2 : in std_logic;
        return_mem : in std_logic;
        return_wb  : in std_logic;

        -- Interrupt
        intr_pending   : in std_logic;
        intr_active    : in std_logic;
        intr_pc_write  : in std_logic;
        software_flush : in std_logic;

        -- PC Control
        pc_write : out std_logic;
        pc_src   : out std_logic_vector(1 downto 0);

        -- Hold Control
        hold_en      : out std_logic;
        hold_flush   : out std_logic;
        direct_instr : out std_logic;

        -- Pipeline Valid Control
        if_id_valid_out   : out std_logic;
        id_ex1_valid_out  : out std_logic;
        ex1_ex2_valid_out : out std_logic;

        -- Interrupt Control
        pipeline_empty : out std_logic
    );
end entity hazard_unit;


architecture arch of hazard_unit is

    signal load_use : std_logic;

begin

    --------------------------------------------------
    -- 1. Load-Use Hazard
    --------------------------------------------------

    load_use <= '1' when
        id_valid = '1' and
        (
            (
                ex1_valid = '1' and
                ex1_mem_read = '1' and
                (
                    (id_use_rsrc1 = '1' and
                     ex1_rdst = id_rsrc1)
                    or
                    (id_use_rsrc2 = '1' and
                     ex1_rdst = id_rsrc2)
                )
            )
            or
            (
                ex2_valid = '1' and
                ex2_mem_read = '1' and
                (
                    (id_use_rsrc1 = '1' and
                     ex2_rdst = id_rsrc1)
                    or
                    (id_use_rsrc2 = '1' and
                     ex2_rdst = id_rsrc2)
                )
            )
        )
        else '0';


    --------------------------------------------------
    -- 2. PC Write
    --------------------------------------------------

    pc_write <= '1' when intr_pc_write = '1'

                else '0' when intr_active = '1'

                else '1' when return_wb = '1'

                else '0' when return_ex2 = '1' or
                              return_mem = '1'

                else '0' when software_flush = '1'

                else '1' when branch_taken = '1'

                else '0' when intr_pending = '1' and
                              not (id_valid = '1' and
                                   fetch_imm = '1')

                else not mem_busy and
                     not load_use and
                     not swap_first;


    --------------------------------------------------
    -- 3. PC Source
    --------------------------------------------------

    pc_src <= "10" when intr_pc_write = '1' or
                        return_wb = '1'

              else "01" when branch_taken = '1'

              else "00";


    --------------------------------------------------
    -- 4. IF/ID Valid
    --------------------------------------------------

    if_id_valid_out <= '0' when
        intr_active = '1' or
        intr_pending = '1' or
        software_flush = '1' or
        return_ex2 = '1' or
        return_mem = '1' or
        return_wb = '1' or
        branch_taken = '1' or
        mem_busy = '1' or
        load_use = '1' or
        swap_first = '1' or
        (id_valid = '1' and fetch_imm = '1')

        else '1';


    --------------------------------------------------
    -- 5. ID/EX1 Valid
    --------------------------------------------------

    id_ex1_valid_out <= '0' when
        intr_active = '1' or
        software_flush = '1' or
        return_ex2 = '1' or
        return_mem = '1' or
        return_wb = '1' or
        branch_taken = '1' or
        load_use = '1' or
        (fetch_imm = '1' and mem_busy = '1')
        else id_valid;


    --------------------------------------------------
    -- 6. EX1/EX2 Valid
    --------------------------------------------------

    ex1_ex2_valid_out <= ex1_valid and
                         not branch_taken and
                         not return_ex2 and
                         not intr_active and
                         not software_flush;


    --------------------------------------------------
    -- 7. Hold Enable
    --------------------------------------------------

    hold_en <= '1' when
        intr_active = '0' and
        software_flush = '0' and
        branch_taken = '0' and
        return_ex2 = '0' and
        return_mem = '0' and
        return_wb = '0' and
        id_valid = '1' and
        hold_valid = '0' and
        (
            load_use = '1' or
            (fetch_imm = '1' and mem_busy = '1') or
            swap_first = '1'
        )

        else '0';


    --------------------------------------------------
    -- 8. Hold Flush
    --------------------------------------------------

    hold_flush <= '1' when
        branch_taken = '1' or
        return_ex2 = '1' or
        intr_active = '1' or
        software_flush = '1'

        else hold_valid and
             id_ex1_valid_out and
             not swap_first;


    --------------------------------------------------
    -- 9. Instruction Source
    --------------------------------------------------

    direct_instr <= not hold_valid;


    --------------------------------------------------
    -- 10. Pipeline Empty
    --------------------------------------------------

    pipeline_empty <= not
        (
            id_valid or
            ex1_valid or
            ex2_valid or
            mem_valid or
            wb_valid
        );

end architecture arch;