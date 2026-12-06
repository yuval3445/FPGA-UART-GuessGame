library ieee;
use ieee.std_logic_1164.all;

entity hex_to_7seg is
    port (
        hex_digit : in  std_logic_vector(3 downto 0);
        seg       : out std_logic_vector(6 downto 0)
    );
end entity hex_to_7seg;

architecture arc_hex_to_7seg of hex_to_7seg is
begin
    process(hex_digit)
    begin
        case hex_digit is
            when "0000" => seg <= "0000001";
            when "0001" => seg <= "1001111";
            when "0010" => seg <= "0010010";
            when "0011" => seg <= "0000110";
            when "0100" => seg <= "1001100";
            when "0101" => seg <= "0100100";
            when "0110" => seg <= "0100000";
            when "0111" => seg <= "0001111";
            when "1000" => seg <= "0000000";
            when "1001" => seg <= "0000100";
            when "1010" => seg <= "0001000";
            when "1011" => seg <= "1100000";
            when "1100" => seg <= "0110001";
            when "1101" => seg <= "1000010";
            when "1110" => seg <= "0110000";
            when "1111" => seg <= "0111000";
            when others => seg <= "1111111";
        end case;
    end process;
end architecture arc_hex_to_7seg;