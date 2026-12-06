library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity shift_reg is
port(
	clk,resetN,SE,PL : in std_logic;
	din : in std_logic_vector ( 7 downto 0);
	dint_0 : out std_logic);
	end entity shift_reg;
	
	architecture arc_shift_reg of shift_reg is
	signal dint : std_logic_vector ( 7 downto 0);
begin
process(clk,resetN)
begin
	if resetN='0' then
		dint<="00000000";
	elsif rising_edge(clk) then
		if PL='1' then
			dint<=din;
		elsif SE='1' then
			dint <= '0' & dint(7 downto 1);
		end if;
	end if;
	end process;
	dint_0<=dint(0);
		
end architecture arc_shift_reg;