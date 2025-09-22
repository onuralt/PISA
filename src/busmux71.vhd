
library ieee;
use ieee.std_logic_1164.all;
entity busmux71 is
   port(
      a,b,c,d,e,f,g: in std_logic_vector(7 downto 0);
      s: in std_logic_vector(2 downto 0);
      x: out std_logic_vector(7 downto 0)
   );
end busmux71;

architecture behavioral of busmux71 is
begin
process(s)
begin

case s is
   when "000" => x <= a;
   when "001" => x <= b;
   when "010" => x <= c;
   when "011" => x <= d;
   when "100" => x <= e;
   when "101" => x <= f;
   when "110" => x <= g;
   when others => x <= g;
end case;
end process;
end behavioral;
