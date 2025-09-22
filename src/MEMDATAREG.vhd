library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity MEMDATAREG is
  port(
    CLK      : in  std_logic;
    RST      : in  std_logic;
    LDMOST   : in  std_logic;
    LDLEAST  : in  std_logic;
    D_HI_IN  : in  std_logic_vector(7 downto 0);
    D_LO_IN  : in  std_logic_vector(7 downto 0);
    D_HI_OUT : out std_logic_vector(7 downto 0);
    D_LO_OUT : out std_logic_vector(7 downto 0);
    D16_OUT  : out std_logic_vector(15 downto 0)
  );
end MEMDATAREG;

architecture rtl of MEMDATAREG is
  component MEMREG is
    Port ( RST, LOAD : in STD_LOGIC;
           clk : in STD_LOGIC;
           D : in STD_LOGIC_VECTOR(7 DOWNTO 0);
           O : out STD_LOGIC_VECTOR(7 DOWNTO 0));
  end component;

  signal hi_q, lo_q : std_logic_vector(7 downto 0);
begin
  HI: MEMREG port map(RST => RST, LOAD => LDMOST, clk => CLK, D => D_HI_IN, O => hi_q);
  LO: MEMREG port map(RST => RST, LOAD => LDLEAST, clk => CLK, D => D_LO_IN, O => lo_q);

  D_HI_OUT <= hi_q;
  D_LO_OUT <= lo_q;
  D16_OUT  <= hi_q & lo_q;
end rtl;

