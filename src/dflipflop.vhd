
entity dflipflop is
   port(
      Q       : out      std_logic;
      Clk : in      std_logic;
      reset : in      std_logic;
      D       : in     std_logic
         );
end dflipflop;
architecture Behavioral of dflipflop is
begin
   process(Clk,reset)
   begin
      if(reset='0') then
         Q <= '0';
      elsif(rising_edge(Clk)) then
         Q <= D;
      end if;
   end process;
end Behavioral;
