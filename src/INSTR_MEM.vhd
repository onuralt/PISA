library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity INSTR_MEM is
  generic(
    DEPTH : integer := 1024
  );
  port(
    CLK   : in  std_logic;
    ADDR  : in  std_logic_vector(9 downto 0);
    DOUT  : out std_logic_vector(15 downto 0)
  );
end INSTR_MEM;

architecture rtl of INSTR_MEM is
  type rom_t is array (0 to DEPTH-1) of std_logic_vector(15 downto 0);
  signal rom : rom_t := (others => (others => '0'));

  -- Quartus initialization attribute (optional): use result.mif produced by assembler
  attribute rom_init_file : string;
  attribute rom_init_file of rom : signal is "mem/result.mif";

  signal addr_q : unsigned(9 downto 0);
begin
  process(CLK)
  begin
    if rising_edge(CLK) then
      addr_q <= unsigned(ADDR);
      DOUT <= rom(to_integer(unsigned(ADDR)));
    end if;
  end process;
end rtl;
