
library ieee;
use ieee.std_logic_1164.all;
entity AND8B is
   port(   A,B : in std_logic_vector(7 downto 0);
         R : out std_logic_vector(7 downto 0));
end AND8B;

architecture struct of AND8B is

begin

   R(0) <= A(0) and B(0);
   R(1) <= A(1) and B(1);
   R(2) <= A(2) and B(2);
   R(3) <= A(3) and B(3);
   R(4) <= A(4) and B(4);
   R(5) <= A(5) and B(5);
   R(6) <= A(6) and B(6);
   R(7) <= A(7) and B(7);

end struct;
