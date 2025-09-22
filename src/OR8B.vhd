
library ieee;
use ieee.std_logic_1164.all;
entity OR8B is
   port(   A,B : in std_logic_vector(7 downto 0);
          R : out std_logic_vector(7 downto 0));
end OR8B;

architecture struct of OR8B is

begin

   R(0) <= A(0) or B(0);
   R(1) <= A(1) or B(1);
   R(2) <= A(2) or B(2);
   R(3) <= A(3) or B(3);
   R(4) <= A(4) or B(4);
   R(5) <= A(5) or B(5);
   R(6) <= A(6) or B(6);
   R(7) <= A(7) or B(7);

end struct;
