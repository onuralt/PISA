
library ieee;
use ieee.std_logic_1164.all;
entity busmux313 is
   port(
      a,b,c: in std_logic_vector(2 downto 0);
      s: in std_logic_vector(1 downto 0);
      x: out std_logic_vector(2 downto 0)
   );
end busmux313;

architecture behavioral of busmux313 is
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
