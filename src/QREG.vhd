
entity QREG is
port( SL, SR, SIR, SIL, CLK, RST, LDQ : in std_logic;
      SOR, SOL   : out std_logic;
      DINLD : in unsigned(7 downto 0);
      DOUTLD : out unsigned(7 downto 0)
      );
end QREG;

architecture behavioral of QREG is
signal content : unsigned(7 downto 0);

begin
SOL <= content(7);

process(CLK)

begin

if rising_edge(CLK) then
case RST is
when '1' => content <= "00000000";
when others => null;
end case;



case LDQ is
when '1' => content <= DINLD;
when others => null;
end case;

if (SR = '1') then
SOR <= content(0);
content <= shift_right(unsigned(content), 1);
case SIR is
when '1' => content(7) <= '1';
when '0' => content(7) <= '0';
when others => null;
end case;
end if;

if (SL = '1') then
content <=shift_left(unsigned(content), 1);
--case SIL is
--when '1' => content(0) <= '1';
--when '0' => content(0) <= '0';
--when others => null;
--end case;
end if;

end if;

end process;


DOUTLD <= content;

end behavioral;
