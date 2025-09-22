
entity EXT is
port( QTIN         : in std_logic_vector(3 downto 0);
      PADEXT :    in std_logic;
      EXTOUT :    out std_logic_vector(7 downto 0)
      );
end EXT;

architecture behavioral of EXT is

signal content :     std_logic_vector(7 downto 0);

begin

content    <= "0000" & QTIN when (PADEXT='0') else
            QTIN(3) & QTIN(3) & QTIN(3) & QTIN(3) & QTIN when (PADEXT='1') else
            null;

EXTOUT <= content;

end behavioral;
