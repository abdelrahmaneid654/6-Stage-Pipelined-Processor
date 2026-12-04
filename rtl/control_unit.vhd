--------------------------------------------------------------------------------
-- File        : control_unit.vhd
-- Owner       : [P3] Member 3
-- Description : Main Instruction Decoder + Multi-Cycle Control FSM.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity control_unit is
    port (
        clk            : in  std_logic;
        rst_n          : in  std_logic;
        opcode         : in  std_logic_vector(5 downto 0);
        idx_bit        : in  std_logic;
        valid_in       : in  std_logic;
        intr_in        : in  std_logic;
        pipeline_busy  : in  std_logic;
        -- Decoded Control Signals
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
        -- Sequencing & Datapath Selectors
        read2_src      : out std_logic;
        swap_active    : out std_logic;
        fetch_imm      : out std_logic
    );
end entity control_unit;

architecture rtl of control_unit is
begin
    -- TODO [P3]: Implement instruction decoder and multi-cycle FSM (SWAP, 2-Word, INT, RTI, INTR.IN)
end architecture rtl;
