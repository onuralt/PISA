
entity PCEXT is
port( QTIN         :    in std_logic_vector(3 downto 0);
      PCEXTOUT     :    out std_logic_vector(9 downto 0)
      );
end PCEXT;

architecture behavioral of PCEXT is

signal content :       std_logic_vector(9 downto 0);

begin

content    <= "000000" & QTIN;

PCEXTOUT <= content;

end behavioral;
