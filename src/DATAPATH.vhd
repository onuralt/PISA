library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DATAPATH is
  port(
    CLK, RST      : in  std_logic;
    -- Instruction interface
    IR            : in  std_logic_vector(15 downto 0);
    -- Control signals (from controller)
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
    AregSEL       : in  std_logic; -- 0: from ALU, 1: from RF A
    SrcOrDest     : in  std_logic; -- 0: base dest, 1: dest+1 (pair)
    CI            : in  std_logic;
    SA            : in  std_logic;
    RF_PC_RES     : in  std_logic;
    Q0SEL         : in  std_logic; -- reserved
    SLR           : in  std_logic;
    LDQ           : in  std_logic;
    LDA           : in  std_logic;
    LDMOST        : in  std_logic;
    AbeforeSEL    : in  std_logic; -- reserved
    LDLEAST       : in  std_logic;
    wren          : in  std_logic;
    SL            : in  std_logic;
    SR            : in  std_logic;
    SRSEL         : in  std_logic; -- reserved
    Q_twos_SEL    : in  std_logic; -- reserved
    -- Data memory interface
    DMEM_ADDR     : out std_logic_vector(9 downto 0);
    DMEM_DIN      : out std_logic_vector(15 downto 0);
    DMEM_DOUT     : in  std_logic_vector(15 downto 0);
    -- Instruction memory address
    IMEM_ADDR     : out std_logic_vector(9 downto 0);
    -- ALU flags
    Z, N, CO, OVF : out std_logic;
    -- Observability
    A_OUT         : out std_logic_vector(7 downto 0);
    Q_OUT         : out std_logic_vector(7 downto 0);
    RF_A_OUT      : out std_logic_vector(7 downto 0);
    RF_B_OUT      : out std_logic_vector(7 downto 0);
    Qm1_OUT       : out std_logic
  );
end DATAPATH;

architecture struct of DATAPATH is
  -- Components
  component RF is
    generic (l : INTEGER := 8; w : INTEGER := 8; m : INTEGER := 3);
    Port ( RST, WE : in STD_LOGIC;
           SrcAdrA, SrcAdrB, DstAdr : in STD_LOGIC_VECTOR(m-1 DOWNTO 0);
           clk : in STD_LOGIC;
           DataIn : in STD_LOGIC_VECTOR(w-1 DOWNTO 0);
           DataOutA, DataOutB : out STD_LOGIC_VECTOR(w-1 DOWNTO 0));
  end component;

  component busmux21 is
    port(a,b: in std_logic_vector(2 downto 0); s: in std_logic; x: out std_logic_vector(2 downto 0));
  end component;
  component busmux31 is
    port(a,b,c: in std_logic_vector(9 downto 0); s: in std_logic_vector(1 downto 0); x: out std_logic_vector(9 downto 0));
  end component;
  component busmux41 is
    port(a,b,c,d: in std_logic_vector(7 downto 0); s: in std_logic_vector(1 downto 0); x: out std_logic_vector(7 downto 0));
  end component;
  component busmux61 is
    port(a,b,c,d,e,f: in std_logic_vector(7 downto 0); s: in std_logic_vector(2 downto 0); x: out std_logic_vector(7 downto 0));
  end component;
  component busmux71 is
    port(a,b,c,d,e,f,g: in std_logic_vector(7 downto 0); s: in std_logic_vector(2 downto 0); x: out std_logic_vector(7 downto 0));
  end component;
  component busmux318 is
    port(a,b,c: in std_logic_vector(7 downto 0); s: in std_logic_vector(1 downto 0); x: out std_logic_vector(7 downto 0));
  end component;
  component THREEADDER is
    port(U,V: in std_logic_vector(2 downto 0); R: out std_logic_vector(2 downto 0));
  end component;
  component PCADDER is
    port(U: in std_logic_vector(9 downto 0); R: out std_logic_vector(9 downto 0));
  end component;
  component TENADDER is
    port(U,V: in std_logic_vector(9 downto 0); NEG: in std_logic; R: out std_logic_vector(9 downto 0));
  end component;
  component PCEXT is
    port(QTIN: in std_logic_vector(3 downto 0); PCEXTOUT: out std_logic_vector(9 downto 0));
  end component;
  component EXT is
    port(QTIN: in std_logic_vector(3 downto 0); PADEXT: in std_logic; EXTOUT: out std_logic_vector(7 downto 0));
  end component;
  component ALU is
    port(AOP: in std_logic_vector(2 downto 0);
         U,V: in std_logic_vector(7 downto 0);
         CI: in std_logic;
         R: out std_logic_vector(7 downto 0);
         Z,N,CO,OVF: out std_logic);
  end component;
  component AREG is
    port(SL, SR, SIR, SIL, CLK, RST, LDA: in std_logic;
         SOR: out std_logic;
         DINLD: in unsigned(7 downto 0);
         DOUTLD: out unsigned(7 downto 0));
  end component;
  component QREG is
    port(SL, SR, SIR, SIL, CLK, RST, LDQ: in std_logic;
         SOR, SOL: out std_logic;
         DINLD: in unsigned(7 downto 0);
         DOUTLD: out unsigned(7 downto 0));
  end component;
  component dflipflop is
    port(Q: out std_logic; Clk: in std_logic; reset: in std_logic; D: in std_logic);
  end component;
  component SHLSHA is
    port(SLR, CLK, RST,SA : in std_logic;
         Shamt :in unsigned (3 downto 0);
         DINLD : in unsigned(7 downto 0);
         DOUTLD : out unsigned(7 downto 0));
  end component;
  component MEMDATAREG is
    port(CLK, RST, LDMOST, LDLEAST: in std_logic;
         D_HI_IN, D_LO_IN: in std_logic_vector(7 downto 0);
         D_HI_OUT, D_LO_OUT: out std_logic_vector(7 downto 0);
         D16_OUT: out std_logic_vector(15 downto 0));
  end component;
  component PC is
    port(CLK, RST, LDPC : in std_logic;
         DINLD : in unsigned(9 downto 0);
         DOUTLD : out unsigned(9 downto 0));
  end component;

  -- Instruction field slices
  signal OPCODE  : std_logic_vector(4 downto 0);
  signal SRC1    : std_logic_vector(2 downto 0);
  signal SRC2    : std_logic_vector(2 downto 0);
  signal DEST    : std_logic_vector(2 downto 0);
  signal FUNCT   : std_logic_vector(1 downto 0);
  signal QUANT   : std_logic_vector(3 downto 0);
  signal MODE    : std_logic;

  -- RF address/control
  signal rf_SrcAdrA  : std_logic_vector(2 downto 0);
  signal rf_SrcAdrB  : std_logic_vector(2 downto 0);
  signal rf_DstBase  : std_logic_vector(2 downto 0);
  signal rf_DstPlus1 : std_logic_vector(2 downto 0);
  signal rf_DstSel   : std_logic_vector(2 downto 0);

  -- RF data
  signal rf_DataIn   : std_logic_vector(7 downto 0);
  signal rf_DataOutA : std_logic_vector(7 downto 0);
  signal rf_DataOutB : std_logic_vector(7 downto 0);

  -- PC path
  signal pc_cur      : std_logic_vector(9 downto 0);
  signal pc_next_seq : std_logic_vector(9 downto 0);
  signal pc_ext_rel  : std_logic_vector(9 downto 0);
  signal pc_direct   : std_logic_vector(9 downto 0);
  signal pc_next_sel : std_logic_vector(9 downto 0);

  -- ALU/IMM
  signal ext8        : std_logic_vector(7 downto 0);
  signal alu_U       : std_logic_vector(7 downto 0);
  signal alu_V       : std_logic_vector(7 downto 0);
  signal alu_R       : std_logic_vector(7 downto 0);

  -- A,Q
  signal A_q         : std_logic_vector(7 downto 0);
  signal Q_q         : std_logic_vector(7 downto 0);
  signal A_sor       : std_logic;
  signal Q_sor, Q_sol: std_logic;
  signal Qm1         : std_logic;

  -- Shifter
  signal sh_out      : std_logic_vector(7 downto 0);

  -- Mem join
  signal mem_hi_q, mem_lo_q : std_logic_vector(7 downto 0);
  signal mem_join           : std_logic_vector(15 downto 0);

begin
  -- Instruction fields (MSB..LSB): Opcode[15..11], Src1[10..8], Src2[7..5], Dest[4..2], Funct[1..0]
  OPCODE <= IR(15 downto 11);
  SRC1   <= IR(10 downto 8);
  SRC2   <= IR(7 downto 5);
  DEST   <= IR(4 downto 2);
  FUNCT  <= IR(1 downto 0);
  QUANT  <= IR(4 downto 1);
  MODE   <= IR(0);

  -- Register File addressing
  SRC_A_MUX: busmux21 port map(a => SRC1, b => SRC2, s => SrcASEL, x => rf_SrcAdrA);
  rf_SrcAdrB <= SRC2;

  -- Base destination selection: 00: dest, 01: src1, 10: src2, 11: dest (default)
  -- Implement with busmux313 over 3-bit, but we can use simple concurrent selects via when-else
  rf_DstBase <= DEST when DestSel = "00" else
                SRC1 when DestSel = "01" else
                SRC2 when DestSel = "10" else
                DEST;
  -- Pair (+1) support
  ADD_ONE: THREEADDER port map(U => rf_DstBase, V => "001", R => rf_DstPlus1);
  rf_DstSel <= rf_DstPlus1 when SrcOrDest = '1' else rf_DstBase;

  -- Register File
  RF0: RF port map(
    RST => RF_PC_RES, WE => WE,
    SrcAdrA => rf_SrcAdrA,
    SrcAdrB => rf_SrcAdrB,
    DstAdr => rf_DstSel,
    clk => CLK,
    DataIn => rf_DataIn,
    DataOutA => rf_DataOutA,
    DataOutB => rf_DataOutB
  );

  RF_A_OUT <= rf_DataOutA;
  RF_B_OUT <= rf_DataOutB;

  -- Immediate extend (for ADDQ etc.)
  UEXT: EXT port map(QTIN => QUANT, PADEXT => PADEXT, EXTOUT => ext8);

  -- A register input select: 0: ALU result, 1: RF A
  AINSEL: busmux41 port map(a => alu_R, b => rf_DataOutA, c => (others => '0'), d => (others => '0'), s => ("0" & AregSEL), x => a_in_sel);
  -- A register
  AREG0: AREG port map(
    SL => SL, SR => SR, SIR => '0', SIL => '0', CLK => CLK, RST => RST, LDA => LDA,
    SOR => A_sor,
    DINLD => unsigned(a_in_sel),
    DOUTLD => unsigned(A_q)
  );
  -- Expose A
  A_OUT <= A_q;

  -- Q register
  QREG0: QREG port map(
    SL => SL, SR => SR, SIR => '0', SIL => '0', CLK => CLK, RST => RST, LDQ => LDQ,
    SOR => Q_sor, SOL => Q_sol,
    DINLD => unsigned(rf_DataOutB),
    DOUTLD => unsigned(Q_q)
  );
  Q_OUT <= Q_q;
  QM1FF: dflipflop port map(Q => Qm1, Clk => CLK, reset => RST, D => Q_sor);
  Qm1_OUT <= Qm1;

  -- ALU inputs via muxes: sources: RF_A, RF_B, A, Q, EXT, ZERO
  ALU_U_SEL: busmux61 port map(
    a => rf_DataOutA, b => rf_DataOutB, c => A_q, d => Q_q, e => ext8, f => (others => '0'),
    s => ASEL, x => alu_U);
  ALU_V_SEL: busmux61 port map(
    a => rf_DataOutA, b => rf_DataOutB, c => A_q, d => Q_q, e => ext8, f => (others => '0'),
    s => BSEL, x => alu_V);

  UALU: ALU port map(AOP => AOP, U => alu_U, V => alu_V, CI => CI, R => alu_R, Z => Z, N => N, CO => CO, OVF => OVF);

  -- Shifter: shift amount is QUANT
  USH: SHLSHA port map(SLR => SLR, CLK => CLK, RST => RST, SA => SA, Shamt => unsigned(QUANT), DINLD => unsigned(rf_DataOutB), DOUTLD => unsigned(sh_out));

  -- Mem join registers: write bytes from ALU or RF
  UMD: MEMDATAREG port map(CLK => CLK, RST => RST, LDMOST => LDMOST, LDLEAST => LDLEAST,
                           D_HI_IN => alu_R, D_LO_IN => rf_DataOutA,
                           D_HI_OUT => mem_hi_q, D_LO_OUT => mem_lo_q, D16_OUT => mem_join);
  DMEM_DIN <= mem_join;

  -- RF writeback select (7:1): ALU, SHL, DMEM_LO, DMEM_HI, Q, A, IMM
  RFWB: busmux71 port map(
    a => alu_R,
    b => sh_out,
    c => DMEM_DOUT(7 downto 0),
    d => DMEM_DOUT(15 downto 8),
    e => Q_q,
    f => A_q,
    g => ext8,
    s => RFINSEL,
    x => rf_DataIn
  );

  -- Data memory address: bank from QUANT(1 downto 0) + RF_B
  DMEM_ADDR <= QUANT(1 downto 0) & rf_DataOutB;

  -- Program counter and next address logic
  -- PC current value
  PC0: PC port map(CLK => CLK, RST => RF_PC_RES, LDPC => LDPC, DINLD => unsigned(pc_next_sel), DOUTLD => unsigned(pc_cur));
  IMEM_ADDR <= pc_cur;
  -- PC + 2
  U_PCADD: PCADDER port map(U => pc_cur, R => pc_next_seq);
  -- PC relative extension from QUANT and MODE sign
  U_PCEXT: PCEXT port map(QTIN => QUANT, PCEXTOUT => pc_ext_rel);
  U_TENADD: TENADDER port map(U => pc_next_seq, V => pc_ext_rel, NEG => MODE, R => pc_ext_rel);
  -- Direct address from instruction [10..1]
  pc_direct <= IR(10 downto 1);
  -- Select next PC
  U_PCSEL: busmux31 port map(a => pc_next_seq, b => pc_ext_rel, c => pc_direct, s => PCSEL, x => pc_next_sel);

end struct;
