library ieee;
use ieee.std_logic_1164.all;

entity interrupt_unit is
    port (
        clk, rst_n, intr_in, enabled, pipeline_empty : in std_logic;
        software_int, software_index, rti_complete : in std_logic;
        next_pc, software_pc : in std_logic_vector(31 downto 0);
        stop_fetch, software_flush, int_save_pc, load_pc : out std_logic;
        vector_read : out std_logic;
        vector_sel : out std_logic_vector(1 downto 0);
        return_pc : out std_logic_vector(31 downto 0)
    );
end entity;

architecture rtl of interrupt_unit is
    type states is (Idle, Drain, PushPC, ReadVector, LoadPC);
    signal state : states;
    signal pending, intr_previous, in_handler, software : std_logic;
    signal vector_index : std_logic;
    signal saved_software_pc : std_logic_vector(31 downto 0);
    signal new_request, hardware_ready : std_logic;
begin
    new_request <= intr_in and not intr_previous;
    hardware_ready <= enabled and not in_handler and (pending or new_request);
    software_flush <= '1' when software_int = '1' and in_handler = '0' and
                                   (state = Idle or state = Drain) else '0';
    stop_fetch <= '1' when state /= Idle else hardware_ready;
    int_save_pc <= '1' when state = PushPC else '0';
    vector_read <= '1' when state = ReadVector else '0';
    load_pc <= '1' when state = LoadPC else '0';
    vector_sel <= "01" when software = '0' else '1' & vector_index;
    -- Hardware fetch is frozen through PushPC, so the drained PC is stable.
    return_pc <= saved_software_pc when software = '1' else next_pc;

    process(clk, rst_n)
    begin
        if rst_n = '0' then
            state <= Idle;
            pending <= '0';
            intr_previous <= '0';
            in_handler <= '0';
            software <= '0';
            vector_index <= '0';
            saved_software_pc <= (others => '0');
        elsif rising_edge(clk) then
            intr_previous <= intr_in;
            -- Latch a request only while idle. Keep an accepted hardware request
            -- if an older software INT must execute first. Never queue a new one
            -- while entering an interrupt or running its handler.
            if new_request = '1' and state = Idle and in_handler = '0' then
                pending <= '1';
            end if;
            if rti_complete = '1' then
                in_handler <= '0';
            end if;

            case state is
                when Idle | Drain =>
                    -- A software INT already in EX2 is older than a hardware request.
                    if software_flush = '1' then
                        software <= '1';
                        vector_index <= software_index;
                        saved_software_pc <= software_pc;
                        state <= Drain;
                    elsif state = Idle and hardware_ready = '1' then
                        software <= '0';
                        state <= Drain;
                    elsif state = Drain and enabled = '0' then
                        state <= Idle;
                    elsif state = Drain and pipeline_empty = '1' then
                        if software = '0' then
                            pending <= '0';
                        end if;
                        state <= PushPC;
                    end if;
                when PushPC => state <= ReadVector;
                when ReadVector => state <= LoadPC;
                when LoadPC =>
                    in_handler <= '1';
                    state <= Idle;
            end case;
        end if;
    end process;
end architecture;
