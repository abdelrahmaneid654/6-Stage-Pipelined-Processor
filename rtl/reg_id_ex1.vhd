--------------------------------------------------------------------------------
-- File        : reg_id_ex1.vhd
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use work.pkg_cpu.all;

entity reg_id_ex1 is
    port (
        clk                : in  std_logic;
        rst_n              : in  std_logic;
        read_data1_in      : in  std_logic_vector(31 downto 0);
        read_data2_in      : in  std_logic_vector(31 downto 0);
        write_addr_in      : in  std_logic_vector(2 downto 0);
        rsrc1_addr_in      : in  std_logic_vector(2 downto 0);
        rsrc2_addr_in      : in  std_logic_vector(2 downto 0);
        reg_write_in       : in  std_logic;
        mem_read_in        : in  std_logic;
        mem_write_in       : in  std_logic;
        mem_addr_sel_in    : in  std_logic_vector(2 downto 0);
        alu_src_in         : in  std_logic;
        alu_op_in          : in  std_logic_vector(3 downto 0);
        flag_en_in         : in  std_logic_vector(2 downto 0);
        jz_in              : in  std_logic;
        jn_in              : in  std_logic;
        jc_in              : in  std_logic;
        call_instr_in      : in  std_logic;
        is_interrupt_in     : in  std_logic;
        preserve_flags_in  : in  std_logic;
        out_en_in          : in  std_logic;
        swap_first_in      : in  std_logic;
        use_src1_in       : in  std_logic;
        valid_in           : in  std_logic;
        read_data1_out     : out std_logic_vector(31 downto 0);
        read_data2_out     : out std_logic_vector(31 downto 0);
        write_addr_out     : out std_logic_vector(2 downto 0);
        rsrc1_addr_out     : out std_logic_vector(2 downto 0);
        rsrc2_addr_out     : out std_logic_vector(2 downto 0);
        reg_write_out      : out std_logic;
        mem_read_out       : out std_logic;
        mem_write_out      : out std_logic;
        mem_addr_sel_out   : out std_logic_vector(2 downto 0);
        alu_src_out        : out std_logic;
        alu_op_out         : out std_logic_vector(3 downto 0);
        flag_en_out        : out std_logic_vector(2 downto 0);
        jz_out             : out std_logic;
        jn_out             : out std_logic;
        jc_out             : out std_logic;
        call_instr_out     : out std_logic;
        is_interrupt_out    : out std_logic;
        preserve_flags_out : out std_logic;
        out_en_out         : out std_logic;
        swap_first_out     : out std_logic;
        use_src1_out      : out std_logic;
        valid_out          : out std_logic
    );
end entity reg_id_ex1;

architecture rtl of reg_id_ex1 is
begin
    process(clk, rst_n)
    begin
        if rst_n = '0' then
            valid_out <= '0';
        elsif rising_edge(clk) then
            valid_out <= valid_in;
        end if;
    end process;

    -- Only validity must reset. Invalid payload cannot change architectural state.
    process(clk)
    begin
        if rising_edge(clk) then
            read_data1_out     <= read_data1_in;
            read_data2_out     <= read_data2_in;
            write_addr_out     <= write_addr_in;
            rsrc1_addr_out     <= rsrc1_addr_in;
            rsrc2_addr_out     <= rsrc2_addr_in;
            reg_write_out      <= reg_write_in;
            mem_read_out       <= mem_read_in;
            mem_write_out      <= mem_write_in;
            mem_addr_sel_out   <= mem_addr_sel_in;
            alu_src_out        <= alu_src_in;
            alu_op_out         <= alu_op_in;
            flag_en_out        <= flag_en_in;
            jz_out             <= jz_in;
            jn_out             <= jn_in;
            jc_out             <= jc_in;
            call_instr_out     <= call_instr_in;
            is_interrupt_out    <= is_interrupt_in;
            preserve_flags_out <= preserve_flags_in;
            out_en_out         <= out_en_in;
            swap_first_out     <= swap_first_in;
            use_src1_out      <= use_src1_in;
        end if;
    end process;
end architecture rtl;
