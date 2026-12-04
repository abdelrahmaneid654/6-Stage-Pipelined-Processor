--------------------------------------------------------------------------------
-- File        : stage_id.vhd
-- Owner       : [P3] Member 3
-- Description : Stage 2 (Instruction Decode) wrapping control_unit and sign_extend.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity stage_id is
    port (
        clk            : in  std_logic;
        rst_n          : in  std_logic;
        ram_instr_in   : in  std_logic_vector(31 downto 0);
        hold_instr_in  : in  std_logic_vector(31 downto 0);
        if_pc_in       : in  std_logic_vector(11 downto 0);
        hold_pc_in     : in  std_logic_vector(11 downto 0);
        if_valid_in    : in  std_logic;
        hold_valid_in  : in  std_logic;
        direct_instr   : in  std_logic;
        id_flush       : in  std_logic;
        intr_in        : in  std_logic;
        pipeline_busy  : in  std_logic;
        -- Register File Interface
        rf_raddr1      : out std_logic_vector(2 downto 0);
        rf_raddr2      : out std_logic_vector(2 downto 0);
        rf_rdata1      : in  std_logic_vector(31 downto 0);
        rf_rdata2      : in  std_logic_vector(31 downto 0);
        in_port_data   : in  std_logic_vector(31 downto 0);
        -- Data Outputs
        read_data1_out : out std_logic_vector(31 downto 0);
        read_data2_out : out std_logic_vector(31 downto 0);
        imm_ext_out    : out std_logic_vector(31 downto 0);
        pc_val_out     : out std_logic_vector(11 downto 0);
        write_addr_out : out std_logic_vector(2 downto 0);
        rsrc1_addr_out : out std_logic_vector(2 downto 0);
        rsrc2_addr_out : out std_logic_vector(2 downto 0);
        -- Control Outputs
        reg_write      : out std_logic;
        mem_to_reg     : out std_logic;
        mem_read       : out std_logic;
        mem_write      : out std_logic;
        mem_addr_sel   : out std_logic_vector(2 downto 0);
        mem_wdata_sel  : out std_logic;
        sp_en          : out std_logic;
        sp_op          : out std_logic;
        alu_src        : out std_logic;
        alu_op         : out std_logic_vector(3 downto 0);
        flag_en        : out std_logic_vector(2 downto 0);
        jz             : out std_logic;
        jn             : out std_logic;
        jc             : out std_logic;
        call_instr     : out std_logic;
        store_flags    : out std_logic;
        preserve_flags : out std_logic;
        out_en         : out std_logic;
        swap_first     : out std_logic;
        select_in      : out std_logic;
        valid_out      : out std_logic;
        fetch_imm_out  : out std_logic;
        id_valid_raw   : out std_logic
    );
end entity stage_id;

architecture rtl of stage_id is
begin
    -- TODO [P3]: Connect Direct_instr MUX, control_unit, sign_extend, and source/dest MUXes
end architecture rtl;
