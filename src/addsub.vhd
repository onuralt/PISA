
library ieee;
use ieee.std_logic_1164.all;
entity addsub is
   port( OP: in std_logic;
          U,V : in std_logic_vector(7 downto 0);
          R : out std_logic_vector(7 downto 0);
          CO, COprev : out std_logic);
end addsub;

architecture struct of addsub is
component Full_Adder is
  port( X, Y, Cin : in std_logic;
        sum, Cout : out std_logic);
end component;
signal C1, C2, C3, C4, C5, C6, C7, C8: std_logic;
signal TMP: std_logic_vector(7 downto 0);

begin

   TMP(0)<= OP xor V(0);
   TMP(1)<= OP xor V(1);
   TMP(2)<= OP xor V(2);
   TMP(3)<= OP xor V(3);
   TMP(4)<= OP xor V(4);
   TMP(5)<= OP xor V(5);
   TMP(6)<= OP xor V(6);
   TMP(7)<= OP xor V(7);

   FA0:Full_Adder port map(U(0),TMP(0),OP, R(0),C1);-- R0
   FA1:Full_Adder port map(U(1),TMP(1),C1, R(1),C2);-- R1
   FA2:Full_Adder port map(U(2),TMP(2),C2, R(2),C3);-- R2
   FA3:Full_Adder port map(U(3),TMP(3),C3, R(3),C4);-- R3
   FA4:Full_Adder port map(U(4),TMP(4),C4, R(4),C5);-- R4
   FA5:Full_Adder port map(U(5),TMP(5),C5, R(5),C6);-- R5
   FA6:Full_Adder port map(U(6),TMP(6),C6, R(6),C7);-- R6
   FA7:Full_Adder port map(U(7),TMP(7),C7, R(7),C8);-- R7

   CO <= C8;
   COprev <= C7;

end struct;
