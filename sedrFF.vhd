library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity sedrFF is
    port (
		clk		: in  std_logic;
        preN    : in  std_logic;
        S       : in  std_logic;
        E       : in  std_logic;
        D 		: in  std_logic;
        R       : in  std_logic;
        Q : out std_logic
    );
end entity sedrFF;

architecture arc_sedrFF of sedrFF is
begin
    process(preN, clk)
    begin
		if preN = '0' then
            Q <= '1';
        elsif rising_edge(clk) then
            if S = '1' then
				Q <= '1';
            elsif R = '1' then
                Q <= '0';
            elsif E = '1' then
                Q <= D;
            end if;
        end if;
    end process;
end architecture arc_sedrFF;