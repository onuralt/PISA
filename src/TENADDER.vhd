
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_signed.all;
entity TENADDER is
   port(   U,V    : in std_logic_vector(9 downto 0);
         NEG    : in std_logic;
         R     : out std_logic_vector(9 downto 0)
         );
end TENADDER;

architecture behavior of TENADDER is
begin
process(NEG)
begin
case NEG is
when '0' =>
R <= U + V;
when '1' =>
R <= U - V;
end case;
end process;
end behavior;
