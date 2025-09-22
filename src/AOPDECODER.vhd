
library ieee;
use ieee.std_logic_1164.all;
entity AOPDECODER is
   port(
      AOP : in std_logic_vector (2 downto 0);
      OP, ASEL, INSWITCH, XORSEL, OVFCONT : out std_logic;
      RESSEL : out std_logic_vector (1 downto 0));
end AOPDECODER;

architecture behavior of AOPDECODER is

begin


    OP <= '0' when AOP = "000" else
    '1' when AOP = "001" else
    '1' when AOP = "010" else
    null;
    OVFCONT <= '1' when AOP = "000" else
    '1' when AOP = "001" else
    '1' when AOP = "010" else
    '0';
    ASEL <= '1' when AOP = "100" else
    '0' when AOP = "101" else
    null;
    INSWITCH <= '1' when AOP = "000" else
    '1' when AOP = "001" else
    '0' when AOP = "010" else
    null;
    XORSEL <= '1' when AOP = "111" else
    '0' when AOP = "110" else
    null;
    RESSEL <= "00" when AOP = "011" else
    "01" when AOP = "100" else
    "01" when     AOP = "101" else
    "10" when AOP = "110" else
    "10" when AOP = "111" else
    "11" when AOP = "000" else
    "11" when AOP = "001" else
    "11" when AOP = "010" else
    null;

end behavior;
