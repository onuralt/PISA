
library ieee;
use ieee.std_logic_1164.all;
entity busmux318 is
   port(
      a,b,c: in std_logic_vector(7 downto 0);
      s: in std_logic_vector(1 downto 0);
      x: out std_logic_vector(7 downto 0)
   );
end busmux318;

architecture behavioral of busmux318 is
begin
process(s,a,b,c)
begin

case s is
   when "00" => x <= a;
   when "01" => x <= b;
   when "10" => x <= c;
   when others => x <= c;
end case;
end process;
end behavioral;
