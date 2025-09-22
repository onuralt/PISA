
library ieee;
use ieee.std_logic_1164.all;
entity busmux61 is
   port(
      a,b,c,d,e,f: in std_logic_vector(7 downto 0);
      s: in std_logic_vector(2 downto 0);
      x: out std_logic_vector(7 downto 0)
   );
end busmux61;

architecture behavioral of busmux61 is
begin
process(s,a,b,c,d,e,f)
begin

case s is
   when "000" => x <= a;
   when "001" => x <= b;
   when "010" => x <= c;
   when "011" => x <= d;
   when "100" => x <= e;
   when "101" => x <= f;
   when others => x <= f;
end case;
end process;
end behavioral;
