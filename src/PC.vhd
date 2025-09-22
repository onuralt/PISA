
entity PC is
port( CLK, RST, LDPC : in std_logic;
      DINLD : in unsigned(9 downto 0);
      DOUTLD : out unsigned(9 downto 0)
      );
end PC;

architecture behavioral of PC is
signal content : unsigned(9 downto 0);

begin


process(CLK,RST)

begin

if (RST = '0') then

if rising_edge(CLK) then
case LDPC is
when '1' => content <= DINLD;
when others => content <= content;
end case;

end if;


else
content <= "0000000000";

end if;
end process;


DOUTLD <= content;

end behavioral;
