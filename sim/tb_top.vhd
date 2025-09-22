library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_top is
end tb_top;

architecture sim of tb_top is
  signal clk : std_logic := '0';
  signal rst : std_logic := '1';

  component TOP is
    port(
      CLK: in std_logic;
      RST: in std_logic;
      DBG_DMEM_WREN : out std_logic;
      DBG_DMEM_ADDR : out std_logic_vector(9 downto 0);
      DBG_DMEM_DIN  : out std_logic_vector(15 downto 0)
    );
  end component;

  signal dbg_wren : std_logic;
  signal dbg_addr : std_logic_vector(9 downto 0);
  signal dbg_din  : std_logic_vector(15 downto 0);
begin
  -- Clock: 10ns period
  clk <= not clk after 5 ns;

  -- Reset pulse
  process
  begin
    rst <= '1';
    wait for 50 ns;
    rst <= '0';
    wait;
  end process;

  UUT: TOP port map(
    CLK => clk,
    RST => rst,
    DBG_DMEM_WREN => dbg_wren,
    DBG_DMEM_ADDR => dbg_addr,
    DBG_DMEM_DIN  => dbg_din
  );

  -- Simple checker: watch for stores to address 0x000
  process(clk)
  begin
    if rising_edge(clk) then
      if dbg_wren = '1' and dbg_addr = (others => '0') then
        report "STORE to 0x000: data=" & integer'image(to_integer(unsigned(dbg_din(7 downto 0)))) severity note;
        if dbg_din(7 downto 0) = x"88" then
          report "PASS: Final expected result (0x88) written to data memory" severity note;
        end if;
      end if;
    end if;
  end process;

end sim;
