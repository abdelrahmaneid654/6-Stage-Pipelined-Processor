-- File        : stage_mem.vhd

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pkg_cpu.all;

entity stage_mem is
    port (
        clk              : in  std_logic;
        rst_n            : in  std_logic;
        valid_in         : in  std_logic;
        is_interrupt_in     : in  std_logic;
        HW_INT_Push_PC   : in  std_logic;
        INT_read_PC      : in  std_logic;
        is_call          : in  std_logic ;
        mem_read_in      : in  std_logic;
        mem_write_in     : in  std_logic;
        mem_addr_sel_in  : in  std_logic_vector(2 downto 0);
        mem_wdata_sel_in : in  std_logic_vector(1 downto 0);
        -- hw_rst_sel       : in  std_logic_vector(1 downto 0);
        sp_en_in         : in  std_logic;
        sp_op_in         : in  std_logic;
        alu1_val_in      : in  std_logic_vector(31 downto 0);
        eff_addr_in      : in  std_logic_vector(31 downto 0);
        pc_val_in        : in  std_logic_vector(11 downto 0); -- value of pc registered with current instruction in mem stage USED IN SW INT,CALL 
        if_pc_in         : in  std_logic_vector(11 downto 0); -- value of pc of the next instruction USED IN H/W INT
        is_interrupt_out : out std_logic;
        ram_we_out       : out std_logic;
        ram_addr_out     : out std_logic_vector(11 downto 0);
        ram_wdata_out    : out std_logic_vector(31 downto 0);
        mem_busy_out     : out std_logic -- send to control hazard
    );
end entity stage_mem;

architecture rtl of stage_mem is
    signal sp_value           : std_logic_vector(31 downto 0);
    signal sp_plus1_value     : std_logic_vector(31 downto 0);
    signal sp_en_valid        : std_logic;
    signal sp_op_final        : std_logic; --  Force PUSH direction on SP during H/W INT
    -- signal mem_we : std_logic; -- write enable for memory
    signal mem_active         : std_logic;
    signal mux_addr_valid     : std_logic_vector(2 downto 0);
    signal final_mem_addr_sel : std_logic_vector(2 downto 0);
    signal mem_mux_sel        : std_logic_vector(1 downto 0);
begin
    mem_mux_sel    <= mem_wdata_sel_in;
    sp_en_valid    <= (sp_en_in and valid_in) or HW_INT_Push_PC; -- enable SP update during H/W INT even if valid_in='0'
    sp_op_final    <= '1' when HW_INT_Push_PC = '1' else sp_op_in; --  Force PUSH op during H/W INT (check '0'/'1' in sp_unit)
    mem_active     <=(valid_in and (mem_write_in or mem_read_in)) or HW_INT_Push_PC or INT_read_pc;  -- frist cycle of rst or h/w intrrupt while choosing 3'd0 or 3'd1

    mem_busy_out   <= mem_active; -- to stop fetching instruction while using memory
    ram_we_out     <= (mem_write_in and (valid_in )) or HW_INT_Push_PC; --  force RAM write during H/W INT even if valid_in='0'
    
    mux_addr_valid <= MADDR_VEC_0     when rst_n ='0' else
                      MADDR_SP        when HW_INT_Push_PC = '1' else --  force Stack address during H/W INT
                      mem_addr_sel_in  when INT_read_pc ='1' else
                      mem_addr_sel_in when valid_in = '1'    else
                      "111";
                      
    final_mem_addr_sel<=mux_addr_valid;
    is_interrupt_out<=is_interrupt_in;
    sp : entity work.sp_unit 
      port map(
        clk      => clk,
        rst_n    => rst_n,
        sp_en    => sp_en_valid,
        sp_op    => sp_op_final, 
        sp_out   => sp_value,
        sp_plus1 => sp_plus1_value
    );


    -- with hw_rst_sel select
    --     final_mem_addr_sel <= MADDR_VEC_0    when "00",
    --                           MADDR_VEC_0    when "01",
    --                           MADDR_VEC_1    when "10",
    --                           mux_addr_valid when others; 


    with final_mem_addr_sel select
        ram_addr_out <= x"000"                      when MADDR_VEC_0,
                        x"001"                      when MADDR_VEC_1,
                        x"002"                      when MADDR_VEC_2,
                        x"003"                      when MADDR_VEC_3,
                        sp_value(11 downto 0)       when MADDR_SP,
                        sp_plus1_value(11 downto 0) when MADDR_SP_PLUS1,
                        eff_addr_in(11 downto 0)    when MADDR_ALU2,
                        if_pc_in                    when others; -- MADDR_PC ("111")


    with mem_mux_sel select
        ram_wdata_out <= alu1_val_in            when "00",        -- STD / PUSH (ALU1 data)
                         (x"00000" & pc_val_in) when "01",        -- CALL / Software INT (PC + 1 from EX2/MEM)
                         (x"00000" & if_pc_in)  when "10" | "11", -- Hardware INTR (Live PC from IF)
                         alu1_val_in            when others;     

    
end architecture rtl;

