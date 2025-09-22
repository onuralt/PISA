
entity RDIVDEC is
   Port (S: in STD_LOGIC_VECTOR(22 downto 0);
         DISP: out STD_LOGIC_VECTOR(6 downto 0));
end RDIVDEC;

architecture Behavior of RDIVDEC   is
begin


process(S)
begin
        case S is
        when "00000000000000000001000" =>
        DISP <= "1111001";
        when "00000010000000000000000" =>
        DISP <= "0100100";
        when "00000100000000000000000" =>
        DISP <= "0110000";
        when "00001000000000000000000" =>
        DISP <= "0011001";
        when "00010000000000000000000" =>
        DISP <= "0010010";
        when "01000000000000000000000" =>
        DISP <= "0000010";
        when "00100000000000000000000" =>
        DISP <= "1111000";
        when "10000000000000000000000" =>
        DISP <= "0000000";
        when "00000000010000000000000" =>
        DISP <= "0010000";
        when "00000000000000010000000" =>
        DISP <= "0001000";
        when others =>
        DISP <= "1000000";

       end case;
end process;
end Behavior;
