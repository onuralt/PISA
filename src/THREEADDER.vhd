
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_signed.all;
entity THREEADDER is
   port(   U,V    : in std_logic_vector(2 downto 0);
         R     : out std_logic_vector(2 downto 0)
         );
end THREEADDER;

architecture behavior of THREEADDER is

begin

R <= U + V;

end behavior;
