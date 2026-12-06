library ieee;
use ieee.std_logic_1164.all;

entity uart_top is
   port (
      clk     : in  std_logic;
      resetN  : in  std_logic;
      rx      : in  std_logic;
      tx      : out std_logic;
      hex0    : out std_logic_vector(6 downto 0);
      hex1    : out std_logic_vector(6 downto 0);
      hex2    : out std_logic_vector(6 downto 0);
      speaker : out std_logic;
      r_led   : out std_logic;
      g_led   : out std_logic;
      b_led   : out std_logic
   );
end entity uart_top;

architecture rtl of uart_top is

   component receiver is
      port ( 
         resetN     : in  std_logic;
         clk        : in  std_logic;
         rx         : in  std_logic;
         read_dout  : in  std_logic;
         rx_ready   : out std_logic;
         dout       : out std_logic_vector(7 downto 0);
         dout_new   : out std_logic;
         dout_ready : out std_logic 
      );
   end component;

   component transmitter is
      port (
         din       : in  std_logic_vector(7 downto 0);
         clk       : in  std_logic;
         resetN    : in  std_logic;
         write_din : in  std_logic;
         tx        : out std_logic;
         tx_ready  : out std_logic;
         hex0      : out std_logic_vector(6 downto 0);
         hex1      : out std_logic_vector(6 downto 0)
      );
   end component;

   component game_controller is
      port (
         clk        : in  std_logic;
         resetN     : in  std_logic;
         rx_data    : in  std_logic_vector(7 downto 0);
         rx_new     : in  std_logic;
         tx_ready   : in  std_logic;
         tx_data    : out std_logic_vector(7 downto 0);
         tx_send    : out std_logic;
         disp_guess : out std_logic_vector(7 downto 0);
         tries_left : out std_logic_vector(3 downto 0);
         sound_mode : out std_logic_vector(1 downto 0);
         r_led      : out std_logic;
         g_led      : out std_logic;
         b_led      : out std_logic
      );
   end component;

   component sound_gen is
      port (
         clk        : in  std_logic;
         resetN     : in  std_logic;
         sound_mode : in  std_logic_vector(1 downto 0);
         speaker    : out std_logic
      );
   end component;

   component hex_to_7seg is
      port (
         hex_digit : in  std_logic_vector(3 downto 0);
         seg       : out std_logic_vector(6 downto 0)
      );
   end component;

   signal rx_byte       : std_logic_vector(7 downto 0);
   signal rx_pulse      : std_logic;
   signal tx_byte       : std_logic_vector(7 downto 0);
   signal tx_trigger    : std_logic;
   signal tx_rdy        : std_logic;
   signal current_guess : std_logic_vector(7 downto 0);
   signal tries_sig     : std_logic_vector(3 downto 0);
   signal snd_mode_sig  : std_logic_vector(1 downto 0);

begin

   u_rx: receiver
      port map (
         clk        => clk,
         resetN     => resetN,
         rx         => rx,
         read_dout  => '0',
         rx_ready   => open,
         dout       => rx_byte,
         dout_new   => rx_pulse,
         dout_ready => open
      );

   u_game: game_controller
      port map (
         clk        => clk,
         resetN     => resetN,
         rx_data    => rx_byte,
         rx_new     => rx_pulse,
         tx_ready   => tx_rdy,
         tx_data    => tx_byte,
         tx_send    => tx_trigger,
         disp_guess => current_guess,
         tries_left => tries_sig,
         sound_mode => snd_mode_sig,
         r_led      => r_led,
         g_led      => g_led,
         b_led      => b_led
      );

   u_tx: transmitter
      port map (
         clk       => clk,
         resetN    => resetN,
         din       => tx_byte,
         write_din => not tx_trigger,
         tx        => tx,
         tx_ready  => tx_rdy,
         hex0      => open,
         hex1      => open
      );

   u_sound: sound_gen
      port map (
         clk        => clk,
         resetN     => resetN,
         sound_mode => snd_mode_sig,
         speaker    => speaker
      );

   u_hex0: hex_to_7seg
      port map (
         hex_digit => current_guess(3 downto 0),
         seg       => hex0
      );

   u_hex1: hex_to_7seg
      port map (
         hex_digit => current_guess(7 downto 4),
         seg       => hex1
      );

   u_hex2: hex_to_7seg
      port map (
         hex_digit => tries_sig,
         seg       => hex2
      );

end architecture rtl;
