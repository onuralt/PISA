
entity PREINSTDEC is
   Port (S: in STD_LOGIC_VECTOR(22 downto 0);
         DISP: out STD_LOGIC_VECTOR(6 downto 0));
end PREINSTDEC;

architecture Behavior of PREINSTDEC is
begin
process(S)
begin
        case S is
        when "00000000000000000000001" =>
        DISP <= "1111001";
        when "00000000000000000000010" =>
        DISP <= "0100100";
        when "00000000000000000000100" =>
        DISP <= "0110000";
        when others =>
        DISP <= "1000000";

       end case;
end process;
end Behavior;
