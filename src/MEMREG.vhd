
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
entity MEMREG is
 Port ( RST, LOAD : in STD_LOGIC;
 clk : in STD_LOGIC;
 D : in STD_LOGIC_VECTOR(7 DOWNTO 0);
 O : out STD_LOGIC_VECTOR(7 DOWNTO 0));
end MEMREG;
architecture Behavioral of MEMREG is
begin
p1: process(clk)
begin
if (clk'EVENT AND clk='1') then
for i in 7 downto 0 loop
if RST='1' then
O(i) <= '0';
elsif LOAD='1' then
O(i) <= D(i);
end if;
end loop;


end if;
end process p1;
end Behavioral;
