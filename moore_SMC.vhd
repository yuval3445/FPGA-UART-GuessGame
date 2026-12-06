library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity moore_SMC is
    port (
        resetN    : in  std_logic;
        clk       : in  std_logic;
        t1        : in  std_logic;
        write_din : in  std_logic;
        eoc       : in  std_logic;
        te,set_tx,ena_tx,clr_tx,ena_load,ena_shift,ena_dcount,clr_dcount,tx_ready : out std_logic
    );
end entity moore_SMC;

architecture arc_moore_SMC of moore_SMC is
    type state_type is (idle, send_start, clear_timer, send_data, test_eoc, shift_count, send_stop);
    signal current_state, next_state : state_type;
begin
    process(resetN, clk)
    begin
        if resetN = '0' then
            current_state <= idle;
        elsif rising_edge(clk) then
            current_state <= next_state;
        end if;
    end process;

    process(current_state, write_din, t1, eoc)
    begin
        next_state <= current_state;
        te         <= '0';
        set_tx     <= '0';
        ena_tx     <= '0';
        clr_tx     <= '0';
        ena_load   <= '0';
        ena_shift  <= '0';
        ena_dcount <= '0';
        clr_dcount <= '0';
        tx_ready   <= '0';
        case current_state is
            when idle =>
                tx_ready   <= '1';
                ena_load   <= '1';
                clr_dcount <= '1';
                if write_din = '1' then
                    next_state <= send_start;
                else
                    next_state <= idle;
                end if;
            when send_start =>
                te     <= '1';
                clr_tx <= '1';
                if t1 = '1' then
                    next_state <= clear_timer;
                else
                    next_state <= send_start;
                end if;
            when clear_timer =>
            ena_tx     <= '1';
                next_state <= send_data;
            when send_data =>
                te     <= '1';
                ena_tx <= '1';
                if t1 = '1' then
                    next_state <= test_eoc;
                else
                    next_state <= send_data;
                end if;
            when test_eoc =>
                if eoc = '1' then
                    next_state <= send_stop;
                else
                    next_state <= shift_count;
                end if;
            when shift_count =>
                ena_shift  <= '1';
                ena_dcount <= '1';
                next_state <= send_data;
            when send_stop =>
                te     <= '1';
                set_tx <= '1';
                if t1 = '1' then
                    next_state <= idle;
                else
                    next_state <= send_stop;
                end if;
            when others =>
                next_state <= idle;
        end case;
    end process;
end architecture arc_moore_SMC;