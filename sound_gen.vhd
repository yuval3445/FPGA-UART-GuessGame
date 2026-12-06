library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity sound_gen is
   port (
      clk        : in  std_logic;
      resetN     : in  std_logic;
      sound_mode : in  std_logic_vector(1 downto 0);
      speaker    : out std_logic
   );
end sound_gen;

architecture arc_sound of sound_gen is
   signal tone_cnt   : std_logic_vector(16 downto 0);
   signal dur_cnt    : std_logic_vector(23 downto 0);
   signal spk_toggle : std_logic;
   signal limit      : std_logic_vector(16 downto 0);
   signal active     : std_logic;
   signal mode_reg   : std_logic_vector(1 downto 0);
begin

   process(clk, resetN)
   begin
      if resetN = '0' then
         dur_cnt  <= (others => '0');
         active   <= '0';
         mode_reg <= "00";
      elsif rising_edge(clk) then
         if sound_mode /= "00" then
            dur_cnt  <= (others => '1');
            active   <= '1';
            mode_reg <= sound_mode;
         elsif dur_cnt > 0 then
            dur_cnt <= dur_cnt - 1;
            active  <= '1';
         else
            active   <= '0';
            mode_reg <= "00";
         end if;
      end if;
   end process;

   limit <= "01100001101010000" when mode_reg = "01" else
            "10111110101111000" when mode_reg = "10" else
            "00110000110101000" when dur_cnt(21) = '1' else
            "00100111000100000";

   process(clk, resetN)
   begin
      if resetN = '0' then
         tone_cnt   <= (others => '0');
         spk_toggle <= '0';
      elsif rising_edge(clk) then
         if active = '1' then
            if tone_cnt >= limit then
               tone_cnt   <= (others => '0');
               spk_toggle <= not spk_toggle;
            else
               tone_cnt <= tone_cnt + 1;
            end if;
         else
            tone_cnt   <= (others => '0');
            spk_toggle <= '0';
         end if;
      end if;
   end process;

   speaker <= spk_toggle;

end arc_sound;
