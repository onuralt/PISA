
library ieee;
use ieee.std_logic_1164.all;
entity XOR8B is
   port(   A,B : in std_logic_vector(7 downto 0);
         R : out std_logic_vector(7 downto 0));
end XOR8B;

architecture struct of XOR8B is

begin

   R(0) <= A(0) xor B(0);
   R(1) <= A(1) xor B(1);
   R(2) <= A(2) xor B(2);
   R(3) <= A(3) xor B(3);
   R(4) <= A(4) xor B(4);
   R(5) <= A(5) xor B(5);
   R(6) <= A(6) xor B(6);
   R(7) <= A(7) xor B(7);

end struct;
