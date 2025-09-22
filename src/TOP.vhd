library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity TOP is
  port(
    CLK   : in  std_logic;
    RST   : in  std_logic;
    -- Debug/visibility ports (optional for hardware)
    DBG_DMEM_WREN : out std_logic;
    DBG_DMEM_ADDR : out std_logic_vector(9 downto 0);
    DBG_DMEM_DIN  : out std_logic_vector(15 downto 0)
  );
end TOP;

architecture rtl of TOP is
  component DATAPATH is
    port(
      CLK, RST      : in  std_logic;
      IR            : in  std_logic_vector(15 downto 0);
      RFINSEL       : in  std_logic_vector(2 downto 0);
      AOP           : in  std_logic_vector(2 downto 0);
      ASEL          : in  std_logic_vector(2 downto 0);
      BSEL          : in  std_logic_vector(2 downto 0);
      PCSEL         : in  std_logic_vector(1 downto 0);
      DestSel       : in  std_logic_vector(1 downto 0);
      LDPC          : in  std_logic;
      PADEXT        : in  std_logic;
      SrcASEL       : in  std_logic;
      WE            : in  std_logic;
      AregSEL       : in  std_logic;
      SrcOrDest     : in  std_logic;
      CI            : in  std_logic;
      SA            : in  std_logic;
      RF_PC_RES     : in  std_logic;
      Q0SEL         : in  std_logic;
      SLR           : in  std_logic;
      LDQ           : in  std_logic;
      LDA           : in  std_logic;
      LDMOST        : in  std_logic;
      AbeforeSEL    : in  std_logic;
      LDLEAST       : in  std_logic;
      wren          : in  std_logic;
      SL            : in  std_logic;
      SR            : in  std_logic;
      SRSEL         : in  std_logic;
      Q_twos_SEL    : in  std_logic;
      DMEM_ADDR     : out std_logic_vector(9 downto 0);
      DMEM_DIN      : out std_logic_vector(15 downto 0);
      DMEM_DOUT     : in  std_logic_vector(15 downto 0);
      IMEM_ADDR     : out std_logic_vector(9 downto 0);
      Z, N, CO, OVF : out std_logic;
      A_OUT         : out std_logic_vector(7 downto 0);
      Q_OUT         : out std_logic_vector(7 downto 0);
      RF_A_OUT      : out std_logic_vector(7 downto 0);
      RF_B_OUT      : out std_logic_vector(7 downto 0)
    );
  end component;
  component INSTR_MEM is
    generic(DEPTH : integer := 1024);
    port(CLK: in std_logic; ADDR: in std_logic_vector(9 downto 0); DOUT: out std_logic_vector(15 downto 0));
  end component;
  component DATA_MEM is
    generic(DEPTH : integer := 1024);
    port(CLK: in std_logic; WREN: in std_logic; ADDR: in std_logic_vector(9 downto 0); DIN: in std_logic_vector(15 downto 0); DOUT: out std_logic_vector(15 downto 0));
  end component;

  -- Interconnects
  signal imem_addr  : std_logic_vector(9 downto 0);
  signal instr      : std_logic_vector(15 downto 0);
  signal dmem_addr  : std_logic_vector(9 downto 0);
  signal dmem_din   : std_logic_vector(15 downto 0);
  signal dmem_dout  : std_logic_vector(15 downto 0);

  -- Controller <-> datapath control signals
  signal s_RFINSEL    : std_logic_vector(2 downto 0);
  signal s_AOP        : std_logic_vector(2 downto 0);
  signal s_ASEL       : std_logic_vector(2 downto 0);
  signal s_BSEL       : std_logic_vector(2 downto 0);
  signal s_PCSEL      : std_logic_vector(1 downto 0);
  signal s_DestSel    : std_logic_vector(1 downto 0);
  signal s_LDPC       : std_logic;
  signal s_PADEXT     : std_logic;
  signal s_SrcASEL    : std_logic;
  signal s_WE         : std_logic;
  signal s_AregSEL    : std_logic;
  signal s_SrcOrDest  : std_logic;
  signal s_CI         : std_logic;
  signal s_SA         : std_logic;
  signal s_RF_PC_RES  : std_logic;
  signal s_Q0SEL      : std_logic;
  signal s_SLR        : std_logic;
  signal s_LDQ        : std_logic;
  signal s_LDA        : std_logic;
  signal s_LDMOST     : std_logic;
  signal s_AbeforeSEL : std_logic;
  signal s_LDLEAST    : std_logic;
  signal s_WREN       : std_logic;
  signal s_SL         : std_logic;
  signal s_SR         : std_logic;
  signal s_SRSEL      : std_logic;
  signal s_QTWOS      : std_logic;

  -- Observability and controller inputs
  signal Z_s, N_s, CO_s, OVF_s : std_logic;
  signal A_s, Q_s, RFA_s, RFB_s : std_logic_vector(7 downto 0);
  signal Qm1_s : std_logic;

  -- Controller decode from instruction
  signal opcode   : std_logic_vector(4 downto 0);
  signal funct    : std_logic_vector(1 downto 0);
  signal mode     : std_logic;

  component DIV is
    port(
      OPCODE  : in std_logic_vector(4 downto 0);
      FUNCT   : in std_logic_vector(1 downto 0);
      MODE,Z,N,RUN : in std_logic;
      A, M, Ab, Q  : in std_logic_vector(7 downto 0);
      RESET, CLK, Qm1 : in std_logic;
      RES     : out std_logic;
      RFINSEL, AOP, ASEL, BSEL : out std_logic_vector(2 downto 0);
      PCSEL, DestSel : out std_logic_vector(1 downto 0);
      LDPC, PADEXT, SrcASEL, WE, AregSEL,
      SrcOrDest, CI, SA, RF_PC_RES, Q0SEL,
      SLR, LDQ, LDA, LDMOST, AbeforeSEL,
      LDLEAST, wren, SL, SR, SRSEL, Q_twos_SEL : out std_logic;
      STATEA : out std_logic_vector(22 downto 0);
      DIV_STATEA : out std_logic_vector(14 downto 0);
      ADDI_STATEA : out std_logic_vector(3 downto 0)
    );
  end component;
begin
  U_IMEM: INSTR_MEM port map(CLK => CLK, ADDR => imem_addr, DOUT => instr);
  U_DMEM: DATA_MEM  port map(CLK => CLK, WREN => s_WREN, ADDR => dmem_addr, DIN => dmem_din, DOUT => dmem_dout);
  DBG_DMEM_WREN <= s_WREN;
  DBG_DMEM_ADDR <= dmem_addr;
  DBG_DMEM_DIN  <= dmem_din;

  -- Decode instruction fields for controller
  opcode <= instr(15 downto 11);
  funct  <= instr(1 downto 0);
  mode   <= instr(0);

  -- Controller instance (RUN low to run continuously)
  U_CTRL: DIV port map(
    OPCODE => opcode,
    FUNCT  => funct,
    MODE   => mode,
    Z => Z_s,
    N => N_s,
    RUN => '0',
    A => A_s,
    M => RFB_s,
    Ab => A_s,
    Q => Q_s,
    RESET => RST,
    CLK => CLK,
    Qm1 => Qm1_s,
    RES => open,
    RFINSEL => s_RFINSEL,
    AOP => s_AOP,
    ASEL => s_ASEL,
    BSEL => s_BSEL,
    PCSEL => s_PCSEL,
    DestSel => s_DestSel,
    LDPC => s_LDPC,
    PADEXT => s_PADEXT,
    SrcASEL => s_SrcASEL,
    WE => s_WE,
    AregSEL => s_AregSEL,
    SrcOrDest => s_SrcOrDest,
    CI => s_CI,
    SA => s_SA,
    RF_PC_RES => s_RF_PC_RES,
    Q0SEL => s_Q0SEL,
    SLR => s_SLR,
    LDQ => s_LDQ,
    LDA => s_LDA,
    LDMOST => s_LDMOST,
    AbeforeSEL => s_AbeforeSEL,
    LDLEAST => s_LDLEAST,
    wren => s_WREN,
    SL => s_SL,
    SR => s_SR,
    SRSEL => s_SRSEL,
    Q_twos_SEL => s_QTWOS,
    STATEA => open,
    DIV_STATEA => open,
    ADDI_STATEA => open
  );

  U_DP: DATAPATH port map(
    CLK => CLK, RST => RST,
    IR => instr,
    RFINSEL => s_RFINSEL,
    AOP => s_AOP,
    ASEL => s_ASEL,
    BSEL => s_BSEL,
    PCSEL => s_PCSEL,
    DestSel => s_DestSel,
    LDPC => s_LDPC,
    PADEXT => s_PADEXT,
    SrcASEL => s_SrcASEL,
    WE => s_WE,
    AregSEL => s_AregSEL,
    SrcOrDest => s_SrcOrDest,
    CI => s_CI,
    SA => s_SA,
    RF_PC_RES => s_RF_PC_RES,
    Q0SEL => s_Q0SEL,
    SLR => s_SLR,
    LDQ => s_LDQ,
    LDA => s_LDA,
    LDMOST => s_LDMOST,
    AbeforeSEL => s_AbeforeSEL,
    LDLEAST => s_LDLEAST,
    wren => s_WREN,
    SL => s_SL,
    SR => s_SR,
    SRSEL => s_SRSEL,
    Q_twos_SEL => s_QTWOS,
    DMEM_ADDR => dmem_addr,
    DMEM_DIN => dmem_din,
    DMEM_DOUT => dmem_dout,
    IMEM_ADDR => imem_addr,
    Z => Z_s, N => N_s, CO => CO_s, OVF => OVF_s,
    A_OUT => A_s, Q_OUT => Q_s, RF_A_OUT => RFA_s, RF_B_OUT => RFB_s, Qm1_OUT => Qm1_s
  );
end rtl;
