
entity SHLSHA is
port( SLR, CLK, RST,SA : in std_logic;
      Shamt :in unsigned (3 downto 0);
      DINLD : in unsigned(7 downto 0);
      DOUTLD : out unsigned(7 downto 0)
      );
end SHLSHA;

architecture behavioral of SHLSHA is
signal content : unsigned(7 downto 0);
signal stype   : unsigned(1 downto 0);



begin
stype <= SLR & SA;
process(CLK)

begin

if rising_edge(CLK) then
case RST is
when '1' => content <= "00000000";
when others => null;
end case;

case stype is
                when "00" =>
                      DOUTLD <= unsigned(shift_right(unsigned(DINLD),
to_integer(Shamt)));
                when "01" =>
                      DOUTLD <= unsigned
(to_stdlogicvector(to_bitvector(std_logic_vector(DINLD)) sra to_integer(Shamt)));
                when "10" =>
                      DOUTLD <= DINLD sll to_integer(Shamt);
                when others => null;
            end case;

end if;


end process;

end behavioral;
