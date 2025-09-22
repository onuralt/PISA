
library ieee;
use ieee.std_logic_1164.all;
entity busmux51 is
   port(
      a,b,c,d,e: in std_logic_vector(7 downto 0);
      s: in std_logic_vector(2 downto 0);
      x: out std_logic_vector(7 downto 0)
   );
end busmux51;

architecture behavioral of busmux51 is
begin
process(s,a,b,c,d,e)
begin

case s is
   when "000" => x <= a;
   when "001" => x <= b;
   when "010" => x <= c;
   when "011" => x <= d;
   when "100" => x <= e;
   when others => x <= e;
end case;
end process;
end behavioral;
