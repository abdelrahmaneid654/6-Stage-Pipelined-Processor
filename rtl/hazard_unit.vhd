--------------------------------------------------------------------------------
-- File        : hazard_unit.vhd
-- Owner       : [P4] Member 4
-- Description : Hazard Detection Unit (Load-Use, Structural, Control Flush, Hold_En).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity hazard_unit is
    port (
        clk               : in  std_logic;
        rst_n             : in  std_logic;
        mem_busy          : in  std_logic;
        fetch_imm         : in  std_logic;
        is_hlt            : in  std_logic;
        is_interrupt_SW   : in  std_logic;
        is_interrupt_HW   : in  std_logic;
        is_swap_first     : in  std_logic;
        pc_src_interrupt  : in  std_logic;
        RTI_ret           : in  std_logic;
        wb_is_ret         : in  std_logic;
        branch_taken      : in  std_logic;
        id_rsrc1          : in  std_logic_vector(2 downto 0);
        id_rsrc2          : in  std_logic_vector(2 downto 0);
        ex1_mem_read      : in  std_logic;
        ex1_rdst          : in  std_logic_vector(2 downto 0);
        ex2_mem_read      : in  std_logic;
        ex2_rdst          : in  std_logic_vector(2 downto 0);
        pc_write          : out std_logic;
        pc_src            : out std_logic_vector(1 downto 0);
        hold_en           : out std_logic;
        valid_out         : out std_logic;
        direct_instr      : out std_logic;
        id_ex1_valid_out  : out std_logic;
        ex1_ex2_valid_out : out std_logic
    );
end entity hazard_unit;


architecture rtl of hazard_unit is
    signal load_use_hazard  : std_logic;
    signal stall            : std_logic;
    signal need_hold        : std_logic;
    signal is_holding       : std_logic; -- prev state of hold
    signal halted           : std_logic;
    signal flush_next       : std_logic; -- flush old word in decode after branch/PC-from-mem
    signal hw_stall         : std_logic; -- delays stall by 1 cycle for HW interrupt
    signal load_pc_from_mem : std_logic; -- PC load from RAM (INT / RET / RTI)
    signal rst_asserted     : std_logic;
begin
    load_pc_from_mem <= pc_src_interrupt or wb_is_ret;
    valid_out <= not(load_use_hazard or mem_busy or flush_next or RTI_ret or load_pc_from_mem);
    process(clk, rst_n) begin
        if (rst_n = '0') then
            halted <= '0';
        elsif rising_edge(clk) then
            if (branch_taken = '1') then
                halted <= '0';
            elsif (is_hlt = '1' and flush_next = '0' and fetch_imm = '0' and
                   load_pc_from_mem = '0' and hw_stall = '0' and
                   is_interrupt_SW = '0' and RTI_ret = '0') then
                halted <= '1';
            end if;
        end if;
    end process;

    load_use_hazard <= '1' when (
        (ex1_mem_read = '1' and (ex1_rdst = id_rsrc1 or ex1_rdst = id_rsrc2) and (fetch_imm = '0')) or
        (ex2_mem_read = '1' and (ex2_rdst = id_rsrc1 or ex2_rdst = id_rsrc2) and (fetch_imm = '0'))
    ) else '0';

    -- 1-bit FF to stall on the cycle after is_interrupt_HW rises
    process(clk, rst_n) begin
        if (rst_n = '0') then
            hw_stall <= '0';
        elsif rising_edge(clk) then
            if (is_interrupt_HW = '0' or flush_next = '1' or load_pc_from_mem = '1') then
                hw_stall <= '0'; -- clear when interrupt ends or on control flush
            elsif (mem_busy = '0' and load_use_hazard = '0' and is_swap_first = '0') then
                hw_stall <= '1'; -- stall next cycle after current ID instr enters EX1
            end if;
        end if;
    end process;

    stall     <= mem_busy or load_use_hazard or ((is_interrupt_SW or RTI_ret) and (not branch_taken)) or hw_stall;
    need_hold <= (stall or is_swap_first) and not (flush_next); -- prevent holding garbage word after flush

    process(clk, rst_n) begin
        if (rst_n = '0') then
            is_holding <= '0';
        elsif rising_edge(clk) then
            if (branch_taken = '1' or load_pc_from_mem = '1') then
                is_holding <= '0'; -- clear hold on jump/branch/RAM-PC flush
            else
                is_holding <= need_hold;
            end if;
        end if;
    end process;

    -- 1-bit FF to flush old word in decode for 1 cycle (sync RAM latency) until the new PC instr arrives
    process(clk, rst_n) begin
        if (rst_n = '0') then
            flush_next <= '0';
        elsif rising_edge(clk) then
            flush_next <= branch_taken or load_pc_from_mem or (flush_next and mem_busy);
        end if;
    end process;

    -- 4. Control outputs
    process(all) begin
        -- default
        if (fetch_imm = '1' and hw_stall = '1' and mem_busy = '0') then -- allow 2nd word immediate to enter decode
            pc_write <= '1';
        else
            pc_write <= not (need_hold or is_interrupt_HW); -- freeze PC on normal stall and immediately on HW INT
        end if;

        hold_en           <= need_hold and (not is_holding); -- allow storing instruction for only one cycle
        direct_instr      <= not is_holding;
        pc_src            <= "00"; -- PC + 1
        id_ex1_valid_out  <= not (stall or flush_next or fetch_imm);
        ex1_ex2_valid_out <= '1';

        if (branch_taken = '1') then
            pc_write          <= '1';
            hold_en           <= '0';
            pc_src            <= "01"; -- Branch/Jump target
            id_ex1_valid_out  <= '0';  -- flush second instruction after branch
            ex1_ex2_valid_out <= '0';  -- flush first instruction after branch
        

        elsif (load_pc_from_mem = '1') then
            pc_write         <= '1';
            hold_en          <= '0';
            pc_src           <= "10"; -- Load PC from RAM (ISR / RET / RTI)
            id_ex1_valid_out <= '0';

        elsif (flush_next = '1') then -- drop garbage word in decode & advance PC while fetching target/ISR/RET instr
            pc_write         <= not mem_busy; -- keep PC at Imm while CALL writes to stack
            hold_en          <= '0';
            id_ex1_valid_out <= '0';

        elsif (halted = '1' or is_hlt = '1') then
            pc_write         <= '0';
            hold_en          <= '0';
            id_ex1_valid_out <= '0';
        end if;
    end process;
end architecture rtl;

