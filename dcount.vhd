library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity dcount is
    port (
        en      : in  std_logic;
        clr 	: in  std_logic;
        clk     : in  std_logic;
		clrN     : in  std_logic;
        eoc      : out std_logic
    );
end entity dcount;

architecture arc_dcount of dcount is
    signal count : integer range 0 to 7 ;
begin
    process(clrN, clk)
    begin
        if clrN = '0' then
            count <= 0;
        elsif rising_edge(clk) then
            if clr='1' then
			count<=0;
			elsif en='1' then
				if count/=7 then
				count <=count+1;
				else 
				count <=0;
				end if;
			end if;
        end if;
    end process;
	eoc <= '1' when count = 7 else '0';
end architecture arc_dcount;