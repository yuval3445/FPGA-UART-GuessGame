library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity game_controller is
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
end game_controller;

architecture arc_game of game_controller is

   type state_type is (s_init, s_wait_guess, s_check, s_send_feedback, s_win, s_lose);
   signal present_state, next_state : state_type;

   signal random_cnt  : std_logic_vector(7 downto 0);
   signal secret_code : std_logic_vector(7 downto 0);
   signal lock_secret : std_logic;

   signal guess_reg   : std_logic_vector(7 downto 0);
   signal guess_ena   : std_logic;

   signal tries_cnt   : std_logic_vector(3 downto 0);
   signal tries_dec   : std_logic;
   signal tries_init  : std_logic;

   signal feedback_char : std_logic_vector(7 downto 0);

begin

   process(clk, resetN)
   begin
      if resetN = '0' then
         random_cnt  <= "01000001";
         secret_code <= "01000001";
      elsif rising_edge(clk) then
         random_cnt <= random_cnt + 1;
         if lock_secret = '1' then
            secret_code <= random_cnt;
         end if;
      end if;
   end process;

   process(clk, resetN)
   begin
      if resetN = '0' then
         guess_reg <= (others => '0');
      elsif rising_edge(clk) then
         if guess_ena = '1' then
            guess_reg <= rx_data;
         end if;
      end if;
   end process;

   disp_guess <= guess_reg;

   process(clk, resetN)
   begin
      if resetN = '0' then
         tries_cnt <= "0111";
      elsif rising_edge(clk) then
         if tries_init = '1' then
            tries_cnt <= "0111";
         elsif tries_dec = '1' then
            tries_cnt <= tries_cnt - 1;
         end if;
      end if;
   end process;

   tries_left <= tries_cnt;

   feedback_char <= "00101010" when guess_reg = secret_code else
                    "00100001" when tries_cnt = "0000"      else
                    "00111110" when guess_reg < secret_code else
                    "00111100";

   tx_data <= feedback_char;

   process(clk, resetN)
   begin
      if resetN = '0' then
         present_state <= s_init;
      elsif rising_edge(clk) then
         present_state <= next_state;
      end if;
   end process;

   process(present_state, rx_new, guess_reg, secret_code, tries_cnt, tx_ready)
   begin
      next_state  <= present_state;
      lock_secret <= '0';
      guess_ena   <= '0';
      tries_dec   <= '0';
      tries_init  <= '0';
      tx_send     <= '0';
      sound_mode  <= "00";
      r_led       <= '0';
      g_led       <= '0';
      b_led       <= '0';

      case present_state is
         when s_init =>
            tries_init <= '1';
            b_led      <= '1';
            if rx_new = '1' then
               lock_secret <= '1';
               guess_ena   <= '1';
               next_state  <= s_check;
            end if;

         when s_wait_guess =>
            b_led <= '1';
            if rx_new = '1' then
               guess_ena  <= '1';
               next_state <= s_check;
            end if;

         when s_check =>
            if guess_reg = secret_code then
               sound_mode <= "11";
               next_state <= s_send_feedback;
            else
               tries_dec <= '1';
               if guess_reg < secret_code then
                  sound_mode <= "01";
               else
                  sound_mode <= "10";
               end if;
               next_state <= s_send_feedback;
            end if;

         when s_send_feedback =>
            if tx_ready = '1' then
               tx_send <= '1';
               if guess_reg = secret_code then
                  next_state <= s_win;
               elsif tries_cnt = "0000" then
                  next_state <= s_lose;
               else
                  next_state <= s_wait_guess;
               end if;
            end if;

         when s_win =>
            g_led <= '1';
            if rx_new = '1' then
               next_state <= s_init;
            end if;

         when s_lose =>
            r_led <= '1';
            if rx_new = '1' then
               next_state <= s_init;
            end if;

      end case;
   end process;

end arc_game;
