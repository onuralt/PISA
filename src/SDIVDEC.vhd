
entity SDIVDEC is
   Port (S: in STD_LOGIC_VECTOR(22 downto 0);
         DISP: out STD_LOGIC_VECTOR(6 downto 0));
end SDIVDEC;

architecture Behavior of SDIVDEC is
begin
process(S)
begin
        case S is
        when "00000000000000100000000" =>
        DISP <= "1111001";
        when others =>
        DISP <= "1000000";

       end case;
end process;
end Behavior;
