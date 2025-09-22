library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DATA_MEM is
  generic(
    DEPTH : integer := 1024
  );
  port(
    CLK   : in  std_logic;
    WREN  : in  std_logic;
    ADDR  : in  std_logic_vector(9 downto 0);
    DIN   : in  std_logic_vector(15 downto 0);
    DOUT  : out std_logic_vector(15 downto 0)
  );
end DATA_MEM;

architecture rtl of DATA_MEM is
  type ram_t is array (0 to DEPTH-1) of std_logic_vector(15 downto 0);
  signal ram : ram_t := (others => (others => '0'));

  -- Quartus initialization attribute (optional): set to data.mif if you have one
  attribute ram_init_file : string;
  attribute ram_init_file of ram : signal is "mem/data.mif";

begin
  process(CLK)
  begin
    if rising_edge(CLK) then
      if WREN = '1' then
        ram(to_integer(unsigned(ADDR))) <= DIN;
      end if;
      DOUT <= ram(to_integer(unsigned(ADDR)));
    end if;
  end process;
end rtl;
