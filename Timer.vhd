library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity Timer is
    port (
        clk    : in  std_logic;
        resetN : in  std_logic;
        te     : in  std_logic;
        t1   : out std_logic
    );
end entity Timer;

architecture arc_Timer of Timer is
	constant baudrate : integer :=9600;
	constant clk_freq : integer :=50000000;
	constant clk_per_bit : integer:=clk_freq/baudrate;
    signal count : integer range 0 to clk_per_bit-1 ;
begin
    process(resetN, clk)
    begin
        if resetN = '0' then
            count <= 0;
			t1<='0';
        elsif rising_edge(clk) then
            if (te = '1') then
                if (count /= clk_per_bit-1) then
                    count <= count + 1;
					t1<='0';
                else
                    count <= clk_per_bit-1;
					t1<='1';
                end if;
            else 
                count <= 0;
				t1<='0';
            end if;
        end if;
    end process;
end architecture arc_Timer;