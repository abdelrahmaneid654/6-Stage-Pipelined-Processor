--------------------------------------------------------------------------------
-- File        : reg_ex2_mem.vhd
-- Description : EX2/MEM Pipeline Register â€” Total = 91 bits
--               Data (79 bits) + Control (12 bits).
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use work.pkg_cpu.all;

entity reg_ex2_mem is
    port (
        clk               : in  std_logic;
        rst_n             : in  std_logic;
        en                : in  std_logic;
        -- Data Inputs (79 bits)
        alu1_val_in       : in  std_logic_vector(31 downto 0);
        eff_addr_in       : in  std_logic_vector(31 downto 0);
        pc_val_in         : in  std_logic_vector(11 downto 0);
        write_addr_in     : in  std_logic_vector(2 downto 0);
        -- Control Inputs (12 bits)
        reg_write_in      : in  std_logic;
        mem_to_reg_in     : in  std_logic;
        mem_read_in       : in  std_logic;
        mem_write_in      : in  std_logic;
        mem_addr_sel_in   : in  std_logic_vector(2 downto 0);
        mem_wdata_sel_in  : in  std_logic_vector(1 downto 0);
        sp_en_in          : in  std_logic;
        sp_op_in          : in  std_logic;
        out_en_in         : in  std_logic;
        is_interrupt_in   : in  std_logic;
        hw_int_push_pc_in : in  std_logic; -- modified by eid
        int_read_pc_in    : in  std_logic; -- modified by eid
        is_ret_in         : in  std_logic;
        valid_in          : in  std_logic;
        -- Data Outputs (79 bits)
        alu1_val_out      : out std_logic_vector(31 downto 0);
        eff_addr_out      : out std_logic_vector(31 downto 0);
        pc_val_out        : out std_logic_vector(11 downto 0);
        write_addr_out    : out std_logic_vector(2 downto 0);
        -- Control Outputs (12 bits)
        reg_write_out     : out std_logic;
        mem_to_reg_out    : out std_logic;
        mem_read_out      : out std_logic;
        mem_write_out     : out std_logic;
        mem_addr_sel_out  : out std_logic_vector(2 downto 0);
        mem_wdata_sel_out : out std_logic_vector(1 downto 0);
        sp_en_out         : out std_logic;
        sp_op_out         : out std_logic;
        out_en_out        : out std_logic;
        is_interrupt_out  : out std_logic;
        hw_int_push_pc_out: out std_logic; -- modified by eid
        int_read_pc_out   : out std_logic; -- modified by eid
        is_ret_out        : out std_logic;
        valid_out         : out std_logic
    );
end entity reg_ex2_mem;

architecture rtl of reg_ex2_mem is
begin
    process(clk, rst_n)
    begin
        if rst_n = '0' then
            alu1_val_out      <= (others => '0');
            eff_addr_out      <= (others => '0');
            pc_val_out        <= (others => '0');
            write_addr_out    <= (others => '0');
            reg_write_out     <= '0';
            mem_to_reg_out    <= '0';
            mem_read_out      <= '0';
            mem_write_out     <= '0';
            mem_addr_sel_out  <= MADDR_PC;
            mem_wdata_sel_out <= "00";
            sp_en_out         <= '0';
            sp_op_out         <= '0';
            out_en_out        <= '0';
            is_interrupt_out  <= '0';
            hw_int_push_pc_out<= '0'; -- modified by eid
            int_read_pc_out   <= '0'; -- modified by eid
            is_ret_out        <= '0';
            valid_out         <= '0';
        elsif rising_edge(clk) then
            if en = '1' then
                alu1_val_out      <= alu1_val_in;
                eff_addr_out      <= eff_addr_in;
                pc_val_out        <= pc_val_in;
                write_addr_out    <= write_addr_in;
                reg_write_out     <= reg_write_in;
                mem_to_reg_out    <= mem_to_reg_in;
                mem_read_out      <= mem_read_in;
                mem_write_out     <= mem_write_in;
                mem_addr_sel_out  <= mem_addr_sel_in;
                mem_wdata_sel_out <= mem_wdata_sel_in;
                sp_en_out         <= sp_en_in;
                sp_op_out         <= sp_op_in;
                out_en_out        <= out_en_in;
                is_interrupt_out  <= is_interrupt_in;
                hw_int_push_pc_out<= hw_int_push_pc_in; -- modified by eid
                int_read_pc_out   <= int_read_pc_in;    -- modified by eid
                is_ret_out        <= is_ret_in;
                valid_out         <= valid_in;
            end if;
        end if;
    end process;
end architecture rtl;

