library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
entity transmitter is
    port (
        din         : in  std_logic_vector(7 downto 0);
        clk         : in  std_logic;
        resetN      : in  std_logic;
        write_din   : in  std_logic;
        tx          : out std_logic;
        tx_ready    : out std_logic;
        hex0 : out std_logic_vector(6 downto 0);
		hex1 : out std_logic_vector(6 downto 0)
    );
end entity transmitter;
architecture arc_transmitter of transmitter is
    component shift_reg is
        port (
            clk    : in  std_logic;
            resetN : in  std_logic;
            SE     : in  std_logic;
            PL     : in  std_logic;
            din    : in  std_logic_vector(7 downto 0);
            dint_0 : out std_logic
        );
    end component;
    component Timer is
        port (
            clk    : in  std_logic;
            resetN : in  std_logic;
            te     : in  std_logic;
            t1     : out std_logic
        );
    end component;
    component dcount is
        port (
            en   : in  std_logic;
            clr  : in  std_logic;
            clk  : in  std_logic;
            clrN : in  std_logic;
            eoc  : out std_logic
        );
    end component;
    component moore_SMC is
        port (
            resetN     : in  std_logic;
            clk        : in  std_logic;
            t1         : in  std_logic;
            write_din  : in  std_logic;
            eoc        : in  std_logic;
            te         : out std_logic;
            set_tx     : out std_logic;
            ena_tx     : out std_logic;
            clr_tx     : out std_logic;
            ena_load   : out std_logic;
            ena_shift  : out std_logic;
            ena_dcount : out std_logic;
            clr_dcount : out std_logic;
            tx_ready   : out std_logic
        );
    end component;

    component sedrFF is
        port (
            clk  : in  std_logic;
            preN : in  std_logic;
            S    : in  std_logic;
            E    : in  std_logic;
            D    : in  std_logic;
            R    : in  std_logic;
            Q    : out std_logic
        );
    end component;
component hex_to_7seg is
        port (
            hex_digit : in  std_logic_vector(3 downto 0);
            seg       : out std_logic_vector(6 downto 0)
        );
    end component;
    signal t1_sig         : std_logic;
    signal te_sig         : std_logic;
    signal eoc_sig        : std_logic;
    signal ena_shift_sig  : std_logic;
    signal ena_load_sig   : std_logic;
    signal ena_dcount_sig : std_logic;
    signal clr_dcount_sig : std_logic;
    signal dint_0_sig     : std_logic;
    signal set_tx_sig     : std_logic;
    signal ena_tx_sig     : std_logic;
    signal clr_tx_sig     : std_logic;
    signal pl_sig         : std_logic;
    signal write_din_btn  : std_logic;
    signal write_din_d   : std_logic;
	signal write_pulse   : std_logic;

begin
	write_din_btn <= not write_din;
	process(clk, resetN) --in order to print only one pulse and not a lot of them
begin
    if resetN = '0' then
        write_din_d <= '0';
    elsif rising_edge(clk) then
        write_din_d <= write_din_btn;
    end if;
end process;
write_pulse <= write_din_btn and not write_din_d;
    pl_sig <= write_din_btn and ena_load_sig;
    u_hex0: hex_to_7seg
        port map (
            hex_digit => din(3 downto 0),
            seg       => hex0
        );

    u_hex1: hex_to_7seg
        port map (
            hex_digit => din(7 downto 4),
            seg       => hex1
        );
    u_shift_reg: shift_reg
        port map (
            clk    => clk,
            resetN => resetN,
            SE     => ena_shift_sig,
            PL     => pl_sig,
            din    => din,
            dint_0 => dint_0_sig
        );
    u_timer: Timer
        port map (
            clk    => clk,
            resetN => resetN,
            te     => te_sig,
            t1     => t1_sig
        );
    u_dcount: dcount
        port map (
            en   => ena_dcount_sig,
            clr  => clr_dcount_sig,
            clk  => clk,
            clrN => resetN,
            eoc  => eoc_sig
        );
    u_smc: moore_SMC
        port map (
            resetN     => resetN,
            clk        => clk,
            t1         => t1_sig,
            write_din  => write_pulse,
            eoc        => eoc_sig,
            te         => te_sig,
            set_tx     => set_tx_sig,
            ena_tx     => ena_tx_sig,
            clr_tx     => clr_tx_sig,
            ena_load   => ena_load_sig,
            ena_shift  => ena_shift_sig,
            ena_dcount => ena_dcount_sig,
            clr_dcount => clr_dcount_sig,
            tx_ready   => tx_ready
        );
    u_sedrFF: sedrFF
        port map (
            clk  => clk,
            preN => resetN,
            S    => set_tx_sig,
            E    => ena_tx_sig,
            D    => dint_0_sig,
            R    => clr_tx_sig,
            Q    => tx
        );
end architecture arc_transmitter;