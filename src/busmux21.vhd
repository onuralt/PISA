
library ieee;
use ieee.std_logic_1164.all;
entity busmux21 is
   port(
      a,b: in std_logic_vector(2 downto 0);
      s: in std_logic;
      x: out std_logic_vector(2 downto 0)
   );
end busmux21;

architecture behavioral of busmux21 is
begin
process(s,a,b)
begin

case s is
   when '0' => x <= a;
   when '1' => x <= b;
   when others => x <= b;
end case;
end process;
end behavioral;
