
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity receiver is
   generic ( 
      clockfreq : integer := 50000000;
      baud      : integer := 9600 
   );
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
end receiver;

architecture arc_receiver of receiver is

   constant t1_count : integer :=  clockfreq / baud      - 2; 
   constant t2_count : integer := (clockfreq / baud) / 2 - 2; 

   signal tcount : std_logic_vector(12 downto 0); 
   signal te     : std_logic; 
   signal t1     : std_logic; 
   signal t2     : std_logic; 

   signal dcount     : std_logic_vector(2 downto 0); 
   signal dcount_ena : std_logic; 
   signal dcount_clr : std_logic; 
   signal eoc        : std_logic; 

   signal dint       : std_logic_vector(7 downto 0);
   signal shift_ena  : std_logic; 
   signal dout_ena   : std_logic; 
   signal rxs        : std_logic; 

   type state is ( 
     idle,         -- Waiting for a falling edge on RX
     start_wait,   -- Waiting for the middle of the start bit
     start_chk,    -- Verifying it's a valid start bit
     data_wait,    -- Waiting for the middle of a data bit
     data_chk,     -- Checking if we reached the last data bit
     data_count,   -- Shifting the new bit in and incrementing the counter
     stop_wait,    -- Waiting for the middle of the stop bit
     stop_chk,     -- Making sure the stop bit is actually high
     break_wait,   -- Waiting out a framing error (line stayed low)
     update_out,   -- Updating the output register with the new byte
     tell_out      -- Notifying the system that new data is ready
   );

   signal present_state, next_state : state;

begin

   -- Synchronize the asynchronous RX input to the system clock
   process(clk, resetN)
   begin
      if resetN = '0' then
         rxs <= '1';
      elsif rising_edge(clk) then
         rxs <= rx;
      end if;
   end process;

   -- Baud rate timer
   process(clk, resetN)
   begin
      if resetN = '0' then
         tcount <= (others => '0');
      elsif rising_edge(clk) then
         if te = '1' then
            tcount <= tcount + 1;
         else
            tcount <= (others => '0');
         end if;
      end if;
   end process;
   
   t1 <= '1' when tcount = t1_count else '0';
   t2 <= '1' when tcount = t2_count else '0';

   -- Data bit counter (0 to 7)
   process(clk, resetN)
   begin
      if resetN = '0' then
         dcount <= (others => '0');
      elsif rising_edge(clk) then
         if dcount_clr = '1' then
            dcount <= (others => '0');
         elsif dcount_ena = '1' then
            dcount <= dcount + 1;
         end if;
      end if;
   end process;
   
   eoc <= '1' when dcount = "111" else '0';

   -- Internal shift register (LSB first)
   process(clk, resetN)
   begin
      if resetN = '0' then
         dint <= (others => '0');
      elsif rising_edge(clk) then
         if shift_ena = '1' then
            dint <= rxs & dint(7 downto 1);
         end if;
      end if;
   end process;

   -- Output data register
   process(clk, resetN)
   begin
      if resetN = '0' then
         dout <= (others => '0');
      elsif rising_edge(clk) then
         if dout_ena = '1' then
            dout <= dint;
         end if;
      end if;
   end process;

   -- Data ready flag management
   process(clk, resetN)
   begin
      if resetN = '0' then
         dout_ready <= '0';
      elsif rising_edge(clk) then
         if dout_ena = '1' then
            dout_ready <= '1';
         elsif read_dout = '1' then
            dout_ready <= '0';
         end if;
      end if;
   end process;

   -- State machine registers
   process(clk, resetN)
   begin
      if resetN = '0' then
         present_state <= idle;
      elsif rising_edge(clk) then
         present_state <= next_state;
      end if;
   end process;

   -- State machine logic
   process(present_state, rxs, t1, t2, eoc)
   begin
      -- Default assignments to prevent latch inference
      next_state <= present_state;
      te <= '1';
      dcount_clr <= '0';
      dcount_ena <= '0';
      shift_ena <= '0';
      dout_ena <= '0';
      dout_new <= '0';
      rx_ready <= '0';

      case present_state is
         when idle =>
            te <= '0';
            dcount_clr <= '1';
            rx_ready <= '1';
            
            -- Detected a falling edge, might be a start bit
            if rxs = '0' then
               next_state <= start_wait;
            end if;
            
         when start_wait =>
            if t2 = '1' then
               next_state <= start_chk;
            end if;
            
         when start_chk =>
            te <= '0';
            if rxs = '0' then
               next_state <= data_wait;
            else
               next_state <= idle; -- False alarm, back to idle
            end if;
            
         when data_wait =>
            if t1 = '1' then
               next_state <= data_chk;
            end if;
            
         when data_chk =>
            te <= '0';
            shift_ena <= '1';
            next_state <= data_count;
            
         when data_count =>
            te <= '0';
            if eoc = '1' then
               next_state <= stop_wait;
            else
               dcount_ena <= '1';
               next_state <= data_wait;
            end if;
            
         when stop_wait =>
            if t1 = '1' then
               next_state <= stop_chk;
            end if;
            
         when stop_chk =>
            te <= '0';
            if rxs = '1' then
               next_state <= update_out;
            else
               next_state <= break_wait; -- Framing error detected
            end if;
            
         when break_wait =>
            te <= '0';
            if rxs = '1' then
               next_state <= idle;
            end if;
            
         when update_out =>
            te <= '0';
            dout_ena <= '1';
            next_state <= tell_out;
            
         when tell_out =>
            te <= '0';
            dout_new <= '1'; -- Fire a quick pulse to indicate data is ready
            next_state <= idle;
            
      end case;
   end process;

end arc_receiver;