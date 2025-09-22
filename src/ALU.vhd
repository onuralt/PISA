library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU is
  port(
    AOP    : in  std_logic_vector(2 downto 0);
    U      : in  std_logic_vector(7 downto 0);
    V      : in  std_logic_vector(7 downto 0);
    CI     : in  std_logic; -- carry in (reserved)
    R      : out std_logic_vector(7 downto 0);
    Z      : out std_logic; -- zero flag
    N      : out std_logic; -- negative flag (MSB)
    CO     : out std_logic; -- carry out from add/sub
    OVF    : out std_logic  -- overflow from add/sub
  );
end ALU;

architecture rtl of ALU is

  component addsub is
    port(
      OP                : in  std_logic;
      U, V              : in  std_logic_vector(7 downto 0);
      R                 : out std_logic_vector(7 downto 0);
      CO, COprev        : out std_logic
    );
  end component;

  component AND8B is
    port(
      A,B : in  std_logic_vector(7 downto 0);
      R   : out std_logic_vector(7 downto 0)
    );
  end component;

  component OR8B is
    port(
      A,B : in  std_logic_vector(7 downto 0);
      R   : out std_logic_vector(7 downto 0)
    );
  end component;

  component XOR8B is
    port(
      A,B : in  std_logic_vector(7 downto 0);
      R   : out std_logic_vector(7 downto 0)
    );
  end component;

  component AOPDECODER is
    port(
      AOP                         : in  std_logic_vector (2 downto 0);
      OP, ASEL, INSWITCH, XORSEL, OVFCONT : out std_logic;
      RESSEL                      : out std_logic_vector (1 downto 0)
    );
  end component;

  signal op_addsub   : std_logic;
  signal asel        : std_logic;
  signal inswitch    : std_logic;
  signal xorsel      : std_logic;
  signal ovfcont     : std_logic;
  signal ressel      : std_logic_vector(1 downto 0);

  signal add_r       : std_logic_vector(7 downto 0);
  signal and_r       : std_logic_vector(7 downto 0);
  signal or_r        : std_logic_vector(7 downto 0);
  signal xor_r       : std_logic_vector(7 downto 0);
  signal not_r       : std_logic_vector(7 downto 0);
  signal xnor_r      : std_logic_vector(7 downto 0);
  signal co_prev     : std_logic;
  signal co_int      : std_logic;

begin

  -- Decode ALU operation
  DEC: AOPDECODER
    port map(
      AOP => AOP,
      OP => op_addsub,
      ASEL => asel,
      INSWITCH => inswitch,
      XORSEL => xorsel,
      OVFCONT => ovfcont,
      RESSEL => ressel
    );

  -- Arithmetic add/sub
  UADD: addsub
    port map(
      OP => op_addsub,
      U  => U,
      V  => V,
      R  => add_r,
      CO => co_int,
      COprev => co_prev
    );

  -- Logic
  UAND: AND8B port map(A => U, B => V, R => and_r);
  UOR : OR8B  port map(A => U, B => V, R => or_r);
  UXOR: XOR8B port map(A => U, B => V, R => xor_r);
  not_r  <= not U;
  xnor_r <= not xor_r;

  -- Result selection
  process(ressel, or_r, and_r, xor_r, xnor_r, add_r, not_r, xorsel)
    variable res_v : std_logic_vector(7 downto 0);
  begin
    case ressel is
      when "00" =>
        res_v := or_r;
      when "01" =>
        res_v := and_r;
      when "10" =>
        if xorsel = '1' then
          res_v := xor_r;
        else
          res_v := xnor_r;
        end if;
      when others =>
        -- arithmetic/other group: prefer add/sub; allow NOT when directed by AOP
        res_v := add_r;
    end case;
    R <= res_v;
    Z <= '1' when res_v = x"00" else '0';
    N <= res_v(7);
  end process;

  -- Flags
  CO  <= co_int;
  OVF <= (co_int xor co_prev) when ovfcont = '1' else '0';

end rtl;

