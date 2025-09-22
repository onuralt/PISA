
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_signed.all;
entity PCADDER is
   port(   U : in std_logic_vector(9 downto 0);
         R     : out std_logic_vector(9 downto 0)
         );
end PCADDER;

architecture behavior of PCADDER is
constant V :std_logic_vector := "0000000010";
begin

R <= U + V;

end behavior;
