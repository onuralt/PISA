
entity DIV is
port(
      OPCODE                                     :       in std_logic_vector(4 downto
0);
      FUNCT                                              :       in std_logic_vector(1
downto 0);
      MODE,Z,N,RUN                                       :   in std_logic;
      A, M, Ab, Q                                            : in std_logic_vector(7
downto 0);
      RESET, CLK, Qm1                                 : in std_logic;
      RES                                             : out std_logic;
      RFINSEL, AOP, ASEL, BSEL                       : out std_logic_vector(2
downto 0);
      PCSEL, DestSel                                 :       out std_logic_vector(1
downto 0);
      LDPC, PADEXT, SrcASEL, WE, AregSEL,
      SrcOrDest, CI, SA,RF_PC_RES, Q0SEL,
      SLR, LDQ, LDA, LDMOST, AbeforeSEL,
      LDLEAST, wren, SL, SR, SRSEL, Q_twos_SEL           :       out std_logic;

      STATEA                                     :       out std_logic_vector(22 downto
0);
      DIV_STATEA                                     :       out std_logic_vector(14
downto 0);
      ADDI_STATEA                                            :    out std_logic_vector(3
downto 0)

      );
end DIV;

architecture behavioral of DIV is
   constant ST_FETCH           : std_logic_vector   (22 downto 0) :=
"00000000000000000000001";
   constant ST_DECODE           : std_logic_vector   (22 downto 0) :=
"00000000000000000000010";
   constant ST_INSTRUCTION    : std_logic_vector   (22 downto 0) :=
"00000000000000000000100";




   constant INSTR_DIV           : std_logic_vector    (22 downto 0) :=
"00000000000000000001000";
   constant DIV_LOAD_Q          : std_logic_vector    (14 downto 0) :=
"000000000000001";
   constant DIV_STALL       : std_logic_vector    (14 downto 0) :=
"000000000000010";
   constant DIV_SHIFT           : std_logic_vector    (14 downto 0) :=
"000000000000100";
   constant   DIV_ACHECK       : std_logic_vector    (14 downto 0) :=
"000000000001000";
   constant   DIV_LOAD_A_INIT    : std_logic_vector    (14 downto 0) :=
"000000000010000";
   constant   DIV_AnM             : std_logic_vector    (14 downto 0) :=
"000000000100000";
   constant   DIV_LOAD_A       : std_logic_vector    (14 downto 0) :=
"000000001000000";
   constant   DIV_Ais0            : std_logic_vector    (14 downto 0) :=
"000000010000000";
   constant   DIV_MnQ             : std_logic_vector    (14 downto 0) :=
"000000100000000";
   constant   DIV_MnQLOAD          : std_logic_vector    (14 downto 0) :=
"000001000000000";
   constant   DIV_A_TWOS       : std_logic_vector    (14 downto 0) :=
"000010000000000";
   constant   DIV_Q_TWOS       : std_logic_vector    (14 downto 0) :=
"000100000000000";
   constant   DIV_WB_A            : std_logic_vector    (14 downto 0) :=
"001000000000000";
   constant   DIV_WB_Q            : std_logic_vector    (14 downto 0) :=
"010000000000000";
   constant   DIV_PC          : std_logic_vector    (14 downto 0) :=
"100000000000000";

   constant INSTR_ADDQ               :    std_logic_vector     (22 downto 0)      :=
"00000000000000000010000";
   constant ADDQ_LOAD_A      :       std_logic_vector   (3 downto 0)   := "0001";
   constant   ADDQ_STALL         :     std_logic_vector   (3 downto 0)    := "0010";
   constant   ADDQ_WB_A          :     std_logic_vector   (3 downto 0)    := "0100";
   constant   ADDQ_PC                  : std_logic_vector    (3 downto 0)    := "1000";

   constant INSTR_LOAD               :    std_logic_vector     (22 downto 0)      :=
"00000000000000000100000";
   constant   LOAD_READ          :       std_logic_vector   (3 downto 0)    := "0001";
   constant   LOAD_WB_1          :       std_logic_vector   (3 downto 0)    := "0010";
   constant   LOAD_WB_2          :       std_logic_vector   (3 downto 0)    := "0100";
   constant   LOAD_PC                    : std_logic_vector    (3 downto 0)    := "1000";

   constant INSTR_STORE      :       std_logic_vector        (22 downto 0)   :=
"00000000000000001000000";
   constant   STORE_WRITE_1          :    std_logic_vector  (3 downto 0)   := "0001";
   constant   STORE_WRITE_2          :    std_logic_vector  (3 downto 0)   := "0010";
   constant   STORE_WRITE_DM         :    std_logic_vector  (3 downto 0)   := "0100";
   constant   STORE_PC                   : std_logic_vector   (3 downto 0)   := "1000";

   constant INSTR_NOP                :    std_logic_vector     (22 downto 0)      :=
"00000000000000010000000";

   constant INSTR_SKIP               :    std_logic_vector     (22 downto 0)      :=
"00000000000000100000000";



   constant INSTR_BEQ                    :     std_logic_vector       (22 downto 0)    :=
"00000000000001000000000";
   constant INSTR_BNEQ                   :        std_logic_vector    (22 downto 0)    :=
"00000000000010000000000";
   constant INSTR_BLT                    :     std_logic_vector       (22 downto 0)    :=
"00000000000100000000000";
   constant INSTR_BGT                    :     std_logic_vector       (22 downto 0)    :=
"00000000001000000000000";

   constant INSTR_MOVE                   :     std_logic_vector       (22 downto 0)    :=
"00000000010000000000000";
   constant   MOVE_LDA                        :    std_logic_vector     (2 downto 0)        := "001";
   constant   MOVE_WB                         :    std_logic_vector     (2 downto 0)        := "010";
   constant   MOVE_PC                         :    std_logic_vector     (2 downto 0)        := "100";

   constant INSTR_SHL                    :     std_logic_vector       (22 downto 0)    :=
"00000000100000000000000";
   constant   SHL_INIT                        : std_logic_vector   (2 downto 0)   := "001";
   constant   SHL_WB             :           std_logic_vector  (2 downto 0)   := "010";
   constant   SHL_PC             :           std_logic_vector  (2 downto 0)   := "100";

   constant INSTR_SHA                    :     std_logic_vector       (22 downto 0)     :=
"00000001000000000000000";
   constant   SHA_INIT                        : std_logic_vector   (2 downto 0)   := "001";
   constant   SHA_WB             :           std_logic_vector  (2 downto 0)   := "010";
   constant   SHA_PC             :           std_logic_vector  (2 downto 0)   := "100";

   constant INSTR_MUL                    :     std_logic_vector       (22 downto 0)    :=
"00000010000000000000000";
   constant MUL_LOAD_Q                   :     std_logic_vector       (8 downto 0)     :=
"000000001";
   constant MUL_CHECK_Q          :       std_logic_vector   (8 downto 0)   := "000000010";
   constant MUL_ADD                  :     std_logic_vector   (8 downto 0)   :=
"000000100";
   constant MUL_SUB                  :        std_logic_vector       (8 downto 0)     :=
"000001000";
   constant MUL_SHIFT        :       std_logic_vector   (8 downto 0)    := "000010000";
   constant MUL_STALL        :       std_logic_vector   (8 downto 0)    := "000100000";
   constant MUL_WB_0                 : std_logic_vector    (8 downto 0)    :=
"001000000";
   constant MUL_WB_1                 :        std_logic_vector       (8 downto 0)      :=
"010000000";
   constant MUL_PC                   :        std_logic_vector       (8 downto 0)     :=
"100000000";

   constant INSTR_ADD                    :     std_logic_vector       (22 downto 0)    :=
"00000100000000000000000";
   constant ADD_LOAD_A                   :     std_logic_vector   (3 downto 0)    := "0001";
   constant   ADD_STALL              :        std_logic_vector   (3 downto 0)    := "0010";
   constant   ADD_WB_A                        : std_logic_vector    (3 downto 0)    := "0100";
   constant   ADD_PC             :           std_logic_vector   (3 downto 0)   := "1000";

   constant INSTR_SUB                    :     std_logic_vector       (22 downto 0)    :=
"00001000000000000000000";
   constant SUB_LOAD_A                   :     std_logic_vector   (3 downto 0)    := "0001";
   constant   SUB_STALL              :        std_logic_vector   (3 downto 0)    := "0010";
   constant   SUB_WB_A                        : std_logic_vector    (3 downto 0)    := "0100";
   constant   SUB_PC             :           std_logic_vector   (3 downto 0)   := "1000";



   constant INSTR_OR             :       std_logic_vector           (22 downto 0)       :=
"00010000000000000000000";
   constant OR_LOAD_A                        :     std_logic_vector  (3 downto 0)   := "0001";
   constant   OR_STALL                            : std_logic_vector   (3 downto 0)   := "0010";
   constant   OR_WB_A                             : std_logic_vector   (3 downto 0)   := "0100";
   constant   OR_PC                              : std_logic_vector   (3 downto 0)   := "1000";

   constant INSTR_AND                        :       std_logic_vector     (22 downto 0)      :=
"00100000000000000000000";
   constant AND_LOAD_A                       :     std_logic_vector   (3 downto 0)    := "0001";
   constant   AND_STALL                  :        std_logic_vector   (3 downto 0)    := "0010";
   constant   AND_WB_A                            : std_logic_vector    (3 downto 0)    := "0100";
   constant   AND_PC                 :           std_logic_vector   (3 downto 0)   := "1000";

   constant INSTR_XOR                        :       std_logic_vector     (22 downto 0)      :=
"01000000000000000000000";
   constant XOR_LOAD_A                       :     std_logic_vector   (3 downto 0)    := "0001";
   constant   XOR_STALL                  :        std_logic_vector   (3 downto 0)    := "0010";
   constant   XOR_WB_A                            : std_logic_vector    (3 downto 0)    := "0100";
   constant   XOR_PC                 :           std_logic_vector   (3 downto 0)   := "1000";

   constant INSTR_NOT                        :       std_logic_vector     (22 downto 0)      :=
"10000000000000000000000";
   constant NOT_LOAD_A                       :     std_logic_vector   (3 downto 0)    := "0001";
   constant   NOT_STALL                  :        std_logic_vector   (3 downto 0)    := "0010";
   constant   NOT_WB_A                            : std_logic_vector    (3 downto 0)    := "0100";
   constant   NOT_PC                 :           std_logic_vector   (3 downto 0)   := "1000";



   signal DIV_STATE          :       std_logic_vector             (14 downto 0)        :=
"000000000000001";
   signal     ADDQ_STATE              : std_logic_vector    (3 downto 0)   := "0001";
   signal LOAD_STATE         :       std_logic_vector  (3 downto 0)    := "0001";
   signal STORE_STATE                 : std_logic_vector    (3 downto 0)   := "0001";
   signal MOVE_STATE         :       std_logic_vector  (2 downto 0)    := "001";
   signal SHL_STATE          :       std_logic_vector  (2 downto 0)    := "001";
   signal SHA_STATE          :       std_logic_vector  (2 downto 0)    := "001";
   signal MUL_STATE          :       std_logic_vector  (8 downto 0)    := "000000001";
   signal     ADD_STATE               : std_logic_vector    (3 downto 0)   := "0001";
   signal     SUB_STATE               : std_logic_vector    (3 downto 0)   := "0001";
   signal     AND_STATE               : std_logic_vector    (3 downto 0)   := "0001";
   signal     OR_STATE                   : std_logic_vector    (3 downto 0)   := "0001";
   signal     XOR_STATE               : std_logic_vector    (3 downto 0)   := "0001";
   signal     NOT_STATE               : std_logic_vector    (3 downto 0)   := "0001";

   signal     STATE                              :    std_logic_vector     (22 downto 0)      :=
"00000000000000000000001";
   signal COUNT                      : std_logic_vector                 (3 downto 0)     := "0000";
   signal     QFLAG                     : std_logic                                        := '0';
   signal     AFLAG                     : std_logic                                        := '0';
   signal     ADDFLAG                    : std_logic                                        := '0';
   signal     Q_SIGN                 : std_logic                                        := '0';
   signal     flag_once               : std_logic                                        := '0';

   begin

   process(CLK,RESET)



variable cond               : std_logic_vector (1 downto 0);
variable TIMES               : std_logic_vector (1 downto 0);
begin

   if (RESET = '0') then
      RF_PC_RES <= '0';
      if (CLK'EVENT AND CLK='1') then
      case    STATE is
         when    ST_FETCH   =>
                RES          <= '1';
                COUNT     <= "0000";
                PCSEL        <= "00";
                LDPC         <= '0';
                SrcASEL        <= '0';
                DestSEL        <= "00";
                SrcOrDest <= '0';
                WE          <= '0';
                RFINSEL        <= "000";
                ASEL         <= "000";
                BSEL         <= "000";
                AOP          <= "000";
                CI          <= '0';
                PADEXT    <= '0';
                LDA          <= '0';
                LDQ          <= '0';
                SRSEL        <= '0';
                SL          <= '0';
                SR          <= '0';
                wren         <= '0';
                LDLEAST        <= '0';
                LDMOST    <= '0';
                SA          <= '0';
                SLR          <= '0';
                AregSEL        <= '0';
                Q0SEL        <= '0';
                Q_twos_SEL <= '0';
                Q_SIGN    <= '0';
                flag_once <= '0';
                STATE <= ST_DECODE;

         when     ST_DECODE =>
                 RES          <= '0';
                 COUNT     <= "0000";
                 PCSEL        <= "00";
                 LDPC         <= '0';
                 SrcASEL       <= '0';
                 DestSEL       <= "00";
                 SrcOrDest <= '0';
                 WE          <= '0';
                 RFINSEL       <= "000";
                 ASEL         <= "000";
                 BSEL         <= "000";
                 AOP          <= "000";
                 CI          <= '0';
                 PADEXT    <= '0';
                 LDA          <= '0';
                 LDQ          <= '0';
                 SRSEL        <= '0';
                 SL          <= '0';



      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      Q_SIGN    <= '0';
      flag_once <= '0';
      STATE <= ST_INSTRUCTION;

when ST_INSTRUCTION =>

      if (OPCODE < "00101") then
      RES            <= '0';
      SrcASEL         <= '0';
      DestSEL         <= "00";
      SrcOrDest <= '0';
          case    (OPCODE & FUNCT)   is
             when    "0000010" =>
             flag_once <= '1';
             STATE <= INSTR_DIV;
             when    "0001000" =>
             STATE <= INSTR_ADD;
             when    "0001100" =>
             STATE <= INSTR_MOVE;
             when    "0000011" =>
             STATE <=    INSTR_MUL;
             when    "0001001" =>
             STATE <=    INSTR_NOP;
             when    "0000001" =>
             STATE <=    INSTR_SUB;
             when    "0000100" =>
             STATE <=    INSTR_OR;
             when    "0000101" =>
             STATE <=    INSTR_AND;
             when    "0000110" =>
             STATE <=    INSTR_XOR;
             when    "0000111" =>
             STATE <=    INSTR_NOT;
             --EKLENECEK--
             when others => NULL;
          end case;
      elsif (OPCODE >= "00101" ) and (OPCODE < "10001") then
      RES            <= '0';
      SrcASEL         <= '0';
      DestSEL         <= "01";
      SrcOrDest <= '0';
          case (OPCODE) is
             when "01000" =>
             STATE <= INSTR_ADDQ;
             when "00101" =>
             STATE <= INSTR_LOAD;
             when "00110" =>
             STATE <= INSTR_STORE;
             when "01011" =>
             ASEL          <= "010";



      BSEL         <= "010";
      AOP          <= "001";
      STATE <= INSTR_BEQ;
      when "01100" =>
      ASEL          <= "010";
      BSEL         <= "010";
      AOP          <= "001";
      STATE <= INSTR_BNEQ;
      when "01101" =>
      ASEL         <= "100";
      BSEL         <= "011";
      AOP          <= "001";
      STATE <= INSTR_BGT;
      when "01110" =>
      ASEL         <= "010";
      BSEL         <= "010";
      AOP          <= "001";
      STATE <= INSTR_BLT;
      when "01111" =>
      STATE <= INSTR_SHL;
      when "10000" =>
      STATE <= INSTR_SHA;
      --EKLENECEK--
      when others => NULL;
   end case;

else
RES           <= '0';
SrcASEL        <= '0';
DestSEL        <= "00";
SrcOrDest <= '0';
    case (OPCODE) is
       when "11011" =>
       STATE <= INSTR_SKIP;
       --EKLENECEK--
       when others => NULL;
    end case;
end if;


when INSTR_NOP =>
RES          <= '0';
PCSEL        <= "00";
if (RUN = '0')then
LDPC         <= '0';
STATE <= INSTR_NOP ;
else
LDPC         <= '0';
SrcASEL       <= '0';
DestSEL       <= "00";
SrcOrDest <= '0';
WE          <= '0';
RFINSEL       <= "000";
ASEL         <= "000";
BSEL         <= "000";
AOP          <= "000";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';



      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      STATE <= ST_FETCH;
      end if;
when INSTR_SHL =>
   case   SHL_STATE is
      when SHL_INIT =>
      if(MODE = '0') then
      SA          <= '0';
      SLR          <= '0';
      else
      SA          <= '0';
      SLR          <= '1';
      end if;
      RES          <= '0';
      PCSEL        <= "00";
      LDPC         <= '0';
      SrcASEL       <= '0';
      DestSEL       <= "01";
      SrcOrDest <= '0';
      WE          <= '0';
      RFINSEL       <= "100";
      ASEL         <= "000";
      BSEL         <= "000";
      AOP          <= "000";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      SHL_STATE <= SHL_WB;

      when SHL_WB   =>
      RES         <= '0';
      PCSEL       <= "00";
      LDPC        <= '0';
      SrcASEL      <= '0';
      DestSEL      <= "01";
      SrcOrDest <= '0';



WE          <= '1';
RFINSEL       <= "100";
ASEL         <= "000";
BSEL         <= "000";
AOP          <= "000";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';
LDQ          <= '0';
SRSEL        <= '0';
SL          <= '0';
SR          <= '0';
wren         <= '0';
LDLEAST       <= '0';
LDMOST    <= '0';
SA          <= '0';
SLR          <= '0';
AbeforeSEL <= '0';
AregSEL       <= '0';
Q0SEL        <= '0';
Q_twos_SEL <= '0';
SHL_STATE <= SHL_PC;

when SHL_PC    =>
RES          <= '0';
PCSEL        <= "00";
if (RUN = '0')then
LDPC         <= '0';
SHL_STATE <= SHL_PC ;
else
LDPC         <= '1';
SrcASEL       <= '0';
DestSEL       <= "00";
SrcOrDest <= '0';
WE          <= '0';
RFINSEL       <= "000";
ASEL         <= "000";
BSEL         <= "000";
AOP          <= "000";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';
LDQ          <= '0';
SRSEL        <= '0';
SL          <= '0';
SR          <= '0';
wren         <= '0';
LDLEAST       <= '0';
LDMOST    <= '0';
SA          <= '0';
SLR          <= '0';
AbeforeSEL <= '0';
AregSEL       <= '0';
Q0SEL        <= '0';
Q_twos_SEL <= '0';
STATE <= ST_FETCH;
SHL_STATE <= SHL_INIT;
end if;
when others => NULL;



end case;

when INSTR_SHA =>
   case   SHA_STATE is
      when SHA_INIT =>
      SA          <= '1';
      SLR          <= '0';
      RES          <= '0';
      PCSEL        <= "00";
      LDPC         <= '0';
      SrcASEL       <= '0';
      DestSEL       <= "01";
      SrcOrDest <= '0';
      WE          <= '0';
      RFINSEL       <= "100";
      ASEL         <= "000";
      BSEL         <= "000";
      AOP          <= "000";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      SHA_STATE <= SHA_WB;

      when SHA_WB    =>
      RES          <= '0';
      PCSEL        <= "00";
      LDPC         <= '0';
      SrcASEL       <= '0';
      DestSEL       <= "01";
      SrcOrDest <= '0';
      WE          <= '1';
      RFINSEL       <= "100";
      ASEL         <= "000";
      BSEL         <= "000";
      AOP          <= "000";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';



      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      SHA_STATE <= SHA_PC;

      when SHA_PC    =>
      RES          <= '0';
      PCSEL        <= "00";
      if (RUN = '0')then
      LDPC         <= '0';
      SHA_STATE <= SHA_PC ;
      else
      LDPC         <= '1';
      SrcASEL       <= '0';
      DestSEL       <= "00";
      SrcOrDest <= '0';
      WE          <= '0';
      RFINSEL       <= "000";
      ASEL         <= "000";
      BSEL         <= "000";
      AOP          <= "000";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      STATE <= ST_FETCH;
      SHA_STATE <= SHA_INIT;
      end if;
      when others => NULL;
end case;

when   INSTR_ADDQ =>
   case   ADDQ_STATE is
      when   ADDQ_LOAD_A =>
         if(MODE = '0') then
            AOP          <= "000";
         else
            AOP          <= "010";
         end if;
            RES          <= '0';
            PCSEL        <= "00";
            LDPC         <= '0';
            SrcASEL       <= '0';
            DestSEL       <= "00";
            SrcOrDest <= '0';
            WE          <= '0';
            RFINSEL       <= "000";



       ASEL         <= "011";
       BSEL         <= "010";
       CI          <= '0';
       PADEXT    <= '0';
       LDA          <= '1';
       LDQ          <= '0';
       SRSEL        <= '0';
       SL          <= '0';
       SR          <= '0';
       wren         <= '0';
       LDLEAST       <= '0';
       LDMOST    <= '0';
       SA          <= '0';
       SLR          <= '0';
       AbeforeSEL <= '0';
       AregSEL       <= '0';
       Q0SEL        <= '0';
       Q_twos_SEL <= '0';
       ADDQ_STATE <= ADDQ_STALL;

when   ADDQ_STALL =>
       RES           <= '0';
       PCSEL         <= "00";
       LDPC          <= '0';
       SrcASEL        <= '0';
       DestSEL        <= "00";
       SrcOrDest <= '0';
       WE          <= '0';
       RFINSEL        <= "000";
       ASEL          <= "011";
       BSEL          <= "010";
       AOP           <= "000";
       CI          <= '0';
       PADEXT    <= '0';
       LDA           <= '0';
       LDQ           <= '0';
       SRSEL         <= '0';
       SL          <= '0';
       SR          <= '0';
       wren          <= '0';
       LDLEAST        <= '0';
       LDMOST    <= '0';
       SA          <= '0';
       SLR           <= '0';
       AbeforeSEL <= '0';
       AregSEL        <= '0';
       Q0SEL         <= '0';
       Q_twos_SEL <= '0';
       ADDQ_STATE <= ADDQ_WB_A;

when ADDQ_WB_A =>
      RES          <= '0';
      LDA          <= '0';
      PCSEL        <= "00";
      LDPC         <= '0';
      SrcASEL       <= '0';
      DestSEL       <= "01";
      SrcOrDest <= '0';
      WE          <= '1';



            RFINSEL       <= "011";
            ASEL         <= "011";
            BSEL         <= "010";
            AOP          <= "000";
            CI          <= '0';
            PADEXT    <= '0';
            LDQ          <= '0';
            SRSEL        <= '0';
            SL          <= '0';
            SR          <= '0';
            wren         <= '0';
            LDLEAST       <= '0';
            LDMOST    <= '0';
            SA          <= '0';
            SLR          <= '0';
            AbeforeSEL <= '0';
            AregSEL       <= '0';
            Q0SEL        <= '0';
            Q_twos_SEL <= '0';
            ADDQ_STATE <= ADDQ_PC;

      when ADDQ_PC   =>
            RES          <= '0';
            PCSEL        <= "00";
            if (RUN = '0')then
            LDPC         <= '0';
            ADDQ_STATE <= ADDQ_PC ;
            else
            LDPC         <= '1';
            SrcASEL        <= '0';
            DestSEL        <= "00";
            SrcOrDest <= '0';
            WE          <= '0';
            RFINSEL        <= "000";
            ASEL         <= "000";
            BSEL         <= "000";
            AOP          <= "000";
            CI          <= '0';
            PADEXT    <= '0';
            LDA          <= '0';
            LDQ          <= '0';
            SRSEL        <= '0';
            SL          <= '0';
            SR          <= '0';
            wren         <= '0';
            LDLEAST        <= '0';
            LDMOST    <= '0';
            SA          <= '0';
            SLR          <= '0';
            AbeforeSEL <= '0';
            AregSEL        <= '0';
            Q0SEL        <= '0';
            Q_twos_SEL <= '0';
            STATE <= ST_FETCH;
            ADDQ_STATE <= ADDQ_LOAD_A;
            end if;
      when others => NULL;
end case;




when   INSTR_MOVE =>
   case   MOVE_STATE is
      when MOVE_LDA =>
      RES          <= '0';
      PCSEL        <= "00";
      LDPC         <= '0';
      SrcASEL        <= '0';
      DestSEL        <= "00";
      SrcOrDest <= '0';
      WE          <= '0';
      RFINSEL        <= "000";
      ASEL         <= "010";
      BSEL         <= "000";
      AOP          <= "000";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '1';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST        <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL        <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      MOVE_STATE <= MOVE_WB;

      when MOVE_WB   =>
      RES          <= '0';
       LDA          <= '0';
      PCSEL        <= "00";
      LDPC         <= '0';
      SrcASEL       <= '0';
      DestSEL       <= "00";
      SrcOrDest <= '0';
      WE          <= '1';
      RFINSEL       <= "011";
      ASEL         <= "010";
      BSEL         <= "000";
      AOP          <= "000";
      CI          <= '0';
      PADEXT    <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';



      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      MOVE_STATE <= MOVE_PC;

      when MOVE_PC   =>
      RES          <= '0';
      PCSEL        <= "00";
      if (RUN = '0')then
      LDPC         <= '0';
      MOVE_STATE <= MOVE_PC ;
      else
      LDPC         <= '1';
      SrcASEL       <= '0';
      DestSEL       <= "00";
      SrcOrDest <= '0';
      WE          <= '0';
      RFINSEL       <= "000";
      ASEL         <= "000";
      BSEL         <= "000";
      AOP          <= "000";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      STATE <= ST_FETCH;
      MOVE_STATE <= MOVE_LDA;
      end if;
      when others => NULL;
end case;

when INSTR_LOAD =>
      case    LOAD_STATE is
          when   LOAD_READ =>
      PCSEL         <= "00";
      LDPC          <= '0';
      SrcASEL        <= '0';
      DestSEL        <= "00";
      SrcOrDest <= '0';
      WE           <= '0';
      RFINSEL        <= "000";
      ASEL          <= "000";
      BSEL          <= "010";
      AOP           <= "000";
      CI           <= '0';
      PADEXT     <= '0';
      LDA           <= '0';
      LDQ           <= '0';



SRSEL         <= '0';
SL           <= '0';
SR           <= '0';
wren          <= '0';
LDLEAST        <= '0';
LDMOST     <= '0';
SA           <= '0';
SLR           <= '0';
AbeforeSEL <= '0';
AregSEL        <= '0';
Q0SEL         <= '0';
Q_twos_SEL <= '0';
LOAD_STATE      <= LOAD_WB_1;

when    LOAD_WB_1 =>
PCSEL         <= "00";
LDPC          <= '0';
SrcASEL        <= '0';
DestSEL        <= "01";
ASEL          <= "000";
BSEL          <= "010";
AOP           <= "000";
CI           <= '0';
PADEXT     <= '0';
LDA           <= '0';
LDQ           <= '0';
SRSEL         <= '0';
SL           <= '0';
SR           <= '0';
wren          <= '0';
LDLEAST        <= '0';
LDMOST     <= '0';
SA           <= '0';
SLR           <= '0';
AbeforeSEL <= '0';
AregSEL        <= '0';
Q0SEL         <= '0';
Q_twos_SEL <= '0';
RFINSEL        <= "000";
SrcOrDest <= '0';
WE           <= '1';
LOAD_STATE      <= LOAD_WB_2;

when    LOAD_WB_2 =>
PCSEL         <= "00";
LDPC          <= '0';
SrcASEL        <= '0';
DestSEL        <= "01";
ASEL          <= "000";
BSEL          <= "010";
AOP           <= "000";
CI           <= '0';
PADEXT     <= '0';
LDA           <= '0';
LDQ           <= '0';
SRSEL         <= '0';
SL           <= '0';
SR           <= '0';
wren          <= '0';



      LDLEAST        <= '0';
      LDMOST     <= '0';
      SA           <= '0';
      SLR           <= '0';
      AbeforeSEL <= '0';
      AregSEL        <= '0';
      Q0SEL         <= '0';
      Q_twos_SEL <= '0';
      RFINSEL        <= "001";
      SrcOrDest <= '1';
      WE           <= '1';
      LOAD_STATE      <= LOAD_PC;

      when LOAD_PC   =>
      RES          <= '0';
      PCSEL        <= "00";
      if (RUN = '0')then
      LDPC         <= '0';
      LOAD_STATE <= LOAD_PC ;
      else
      LDPC         <= '1';
      SrcASEL       <= '0';
      DestSEL       <= "00";
      SrcOrDest <= '0';
      WE          <= '0';
      RFINSEL       <= "000";
      ASEL         <= "000";
      BSEL         <= "010";
      AOP          <= "000";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      STATE <= ST_FETCH;
      LOAD_STATE <= LOAD_READ;
      end if;
      when others => NULL;
end case;

when INSTR_STORE =>
   case   STORE_STATE     is
      when    STORE_WRITE_1 =>
      PCSEL         <= "00";
      LDPC          <= '0';
      SrcASEL        <= '0';
      DestSEL        <= "00";
      SrcOrDest <= '0';



WE          <= '0';
RFINSEL       <= "000";
ASEL         <= "000";
BSEL         <= "010";
AOP          <= "000";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';
LDQ          <= '0';
SRSEL        <= '0';
SL          <= '0';
SR          <= '0';
wren         <= '0';
LDLEAST       <= '1';
LDMOST    <= '0';
SA          <= '0';
SLR          <= '0';
AbeforeSEL <= '0';
AregSEL       <= '0';
Q0SEL        <= '0';
Q_twos_SEL <= '0';
STORE_STATE    <= STORE_WRITE_2;

when    STORE_WRITE_2 =>
PCSEL         <= "00";
LDPC          <= '0';
SrcASEL        <= '1';
DestSEL        <= "00";
SrcOrDest <= '0';
WE           <= '0';
RFINSEL        <= "000";
ASEL          <= "000";
BSEL          <= "010";
AOP           <= "000";
CI           <= '0';
PADEXT     <= '0';
LDA           <= '0';
LDQ           <= '0';
SRSEL         <= '0';
SL           <= '0';
SR           <= '0';
wren          <= '0';
LDLEAST        <= '0';
LDMOST     <= '1';
SA           <= '0';
SLR           <= '0';
AbeforeSEL <= '0';
AregSEL        <= '0';
Q0SEL         <= '0';
Q_twos_SEL <= '0';
STORE_STATE <= STORE_WRITE_DM;


when    STORE_WRITE_DM =>
PCSEL         <= "00";
LDPC          <= '0';
SrcASEL        <= '0';
DestSEL        <= "00";
SrcOrDest <= '0';



      WE          <= '0';
      RFINSEL       <= "000";
      ASEL         <= "000";
      BSEL         <= "010";
      AOP          <= "000";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '1';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      STORE_STATE <= STORE_PC;

      when STORE_PC =>
      PCSEL        <= "00";
      if (RUN = '0')then
      LDPC         <= '0';
      STORE_STATE <= STORE_PC ;
      else
      LDPC         <= '1';
      SrcASEL       <= '0';
      DestSEL       <= "00";
      SrcOrDest <= '0';
      WE          <= '0';
      RFINSEL       <= "000";
      ASEL         <= "000";
      BSEL         <= "010";
      AOP          <= "000";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      STATE <= ST_FETCH;
      STORE_STATE <= STORE_WRITE_1;
      end if;
      when others => NULL;
end case;



when   INSTR_SKIP =>
      PCSEL        <= "01";
   if (RUN = '0')then
      LDPC         <= '0';
      STATE <= INSTR_SKIP ;
   else
      LDPC         <= '1';
      SrcASEL        <= '0';
      DestSEL        <= "00";
      SrcOrDest <= '0';
      WE          <= '0';
      RFINSEL        <= "000";
      ASEL         <= "000";
      BSEL         <= "000";
      AOP          <= "000";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST        <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL        <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      STATE <= ST_FETCH;
      end if;

when INSTR_BEQ =>
      if (Z = '1') then
      PCSEL        <= "10";
      else
      PCSEL        <= "00";
      end if;
      if (RUN = '0')then
      LDPC         <= '0';
      STATE <= INSTR_BEQ ;
      else
      LDPC         <= '1';
      SrcASEL       <= '0';
      DestSEL       <= "00";
      SrcOrDest <= '0';
      WE          <= '0';
      RFINSEL       <= "000";
      ASEL         <= "010";
      BSEL         <= "010";
      AOP          <= "001";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';



      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      STATE <= ST_FETCH;
      end if;

when INSTR_BNEQ =>
      if (Z = '0') then
      PCSEL        <= "10";
      else
      PCSEL        <= "00";
      end if;
      if (RUN = '0')then
      LDPC         <= '0';
      STATE <= INSTR_BNEQ ;
      else
      LDPC         <= '1';
      SrcASEL       <= '0';
      DestSEL       <= "00";
      SrcOrDest <= '0';
      WE          <= '0';
      RFINSEL       <= "000";
      ASEL         <= "010";
      BSEL         <= "010";
      AOP          <= "001";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '1';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      STATE <= ST_FETCH;
      end if;

when INSTR_BLT =>
      if (N = '1') then
      PCSEL        <= "10";
      else
      PCSEL        <= "00";
      end if;



      if (RUN = '0')then
      LDPC         <= '0';
      STATE <= INSTR_BLT ;
      else
      LDPC         <= '1';
      SrcASEL       <= '0';
      DestSEL       <= "00";
      SrcOrDest <= '0';
      WE          <= '0';
      RFINSEL       <= "000";
      ASEL         <= "010";
      BSEL         <= "010";
      AOP          <= "001";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '1';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      STATE <= ST_FETCH;
      end if;

when INSTR_BGT =>
      if (N = '1') then
      PCSEL        <= "10";
      else
      PCSEL        <= "00";
      end if;
      if (RUN = '0')then
      LDPC         <= '0';
      STATE <= INSTR_BGT ;
      else
      LDPC         <= '1';
      SrcASEL       <= '0';
      DestSEL       <= "00";
      SrcOrDest <= '0';
      WE          <= '0';
      RFINSEL       <= "000";
      ASEL         <= "100";
      BSEL         <= "011";
      AOP          <= "001";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';



       LDLEAST       <= '1';
       LDMOST    <= '0';
       SA          <= '0';
       SLR          <= '0';
       AbeforeSEL <= '0';
       AregSEL       <= '0';
       Q0SEL        <= '0';
       Q_twos_SEL <= '0';
       STATE <= ST_FETCH;
       end if;

when    INSTR_DIV =>
       case    DIV_STATE is
           when   DIV_LOAD_Q =>
       if (COUNT < "1000") then
       RES           <= '0';
       PCSEL         <= "00";
       LDPC          <= '0';
       SrcASEL        <= '0';
       DestSEL        <= "00";
       SrcOrDest <= '0';
       WE           <= '0';
       RFINSEL        <= "000";
       ASEL          <= "000";
       BSEL          <= "000";
       AOP           <= "000";
       CI           <= '0';
       PADEXT     <= '0';
       LDA           <= '0';
       LDQ           <= '1';
       SRSEL         <= '0';
       SL           <= '0';
       SR           <= '0';
       wren          <= '0';
       LDLEAST        <= '0';
       LDMOST     <= '0';
       SA           <= '0';
       SLR           <= '0';
       AbeforeSEL <= '0';
       AregSEL        <= '0';
       Q_twos_SEL <= '0';
       if (QFLAG = '1') then
           Q0SEL        <= '1';
           QFLAG     <= '0';
           DIV_STATE <= DIV_SHIFT;
       else
           Q0SEL     <= '0';
           DIV_STATE <= DIV_STALL;
       end if;
       else
       Q_twos_SEL <= '0';
       Q0SEL         <= '1';
       LDQ           <= '1';
       DIV_STATE <= DIV_MnQ;
       end if;

       when DIV_STALL =>
       RES         <= '0';
       PCSEL       <= "00";



LDPC         <= '0';
SrcASEL       <= '0';
DestSEL       <= "00";
SrcOrDest <= '0';
WE          <= '0';
RFINSEL       <= "000";
ASEL         <= "000";
BSEL         <= "000";
AOP          <= "000";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';
LDQ          <= '0';
SRSEL        <= '0';
SL          <= '0';
SR          <= '0';
wren         <= '0';
LDLEAST       <= '0';
LDMOST    <= '0';
SA          <= '0';
SLR          <= '0';
AbeforeSEL <= '0';
AregSEL       <= '0';
Q0SEL        <= '0';
Q_twos_SEL <= '0';
if (ADDFLAG = '1') then
DIV_STATE <= DIV_Ais0;
ADDFLAG     <= '0';
else
DIV_STATE <= DIV_ACHECK;
end if;

when    DIV_ACHECK =>
if (flag_once = '1') then
flag_once <= '0';
if (Q(7) = '1') then
Q_SIGN <= '1';
end if;
end if;
if (Q(7) = '1') then
RES           <= '0';
PCSEL         <= "00";
LDPC          <= '0';
SrcASEL        <= '0';
DestSEL        <= "00";
SrcOrDest <= '0';
WE           <= '0';
RFINSEL        <= "000";
ASEL          <= "101";
BSEL          <= "001";
AOP           <= "000";
CI           <= '0';
PADEXT     <= '0';
LDA           <= '0';
LDQ           <= '0';
SRSEL         <= '0';
SL           <= '0';
SR           <= '0';
wren          <= '0';



LDLEAST       <= '0';
LDMOST    <= '0';
SA          <= '0';
SLR          <= '0';
AbeforeSEL <= '0';
AregSEL       <= '0';
Q0SEL        <= '0';
Q_twos_SEL <= '0';
DIV_STATE <= DIV_LOAD_A_INIT;
else
DIV_STATE <= DIV_SHIFT;
end if;

when    DIV_LOAD_A_INIT    =>
if (COUNT < "1000") then
if (AFLAG = '1') then
    AregSEL    <= '1';
    AFLAG      <= '0';
else
ASEL          <= "101";
BSEL          <= "001";
AregSEL        <= '0';
end if;
RES           <= '0';
PCSEL         <= "00";
LDPC          <= '0';
SrcASEL        <= '0';
DestSEL        <= "00";
SrcOrDest <= '0';
WE           <= '0';
RFINSEL        <= "000";
AOP           <= "000";
CI           <= '0';
PADEXT     <= '0';
LDA           <= '1';
LDQ           <= '0';
SRSEL         <= '0';
SL           <= '0';
SR           <= '0';
wren          <= '0';
LDLEAST        <= '0';
LDMOST     <= '0';
SA           <= '0';
SLR           <= '0';
AbeforeSEL <= '0';
Q0SEL         <= '0';
Q_twos_SEL <= '0';
DIV_STATE <= DIV_SHIFT;
else
LDA           <= '1';
DIV_STATE <= DIV_MnQ;
end if;


when   DIV_SHIFT =>
if (COUNT < "1000") then
RES          <= '0';
PCSEL        <= "00";
LDPC         <= '0';



SrcASEL       <= '0';
DestSEL       <= "00";
SrcOrDest <= '0';
WE          <= '0';
RFINSEL       <= "000";
ASEL         <= "000";
BSEL         <= "000";
AOP          <= "000";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';
LDQ          <= '0';
SRSEL        <= '0';
SL          <= '1';
SR          <= '0';
wren         <= '0';
LDLEAST       <= '0';
LDMOST    <= '0';
SA          <= '0';
SLR          <= '0';
AbeforeSEL <= '1';
AregSEL       <= '0';
Q0SEL        <= '0';
Q_twos_SEL <= '0';

DIV_STATE <= DIV_AnM;

else
DIV_STATE <= DIV_MnQ;
end if;

when    DIV_AnM     =>
if(A(7) = M(7)) then
RES           <= '0';
PCSEL         <= "00";
LDPC          <= '0';
SrcASEL         <= '0';
DestSEL         <= "00";
SrcOrDest <= '0';
WE           <= '0';
RFINSEL         <= "000";
ASEL          <= "101";
BSEL          <= "011";
AOP           <= "001";
CI           <= '0';
PADEXT     <= '0';
LDA           <= '0';
LDQ           <= '0';
SRSEL         <= '0';
SL           <= '0';
SR           <= '0';
wren          <= '0';
LDLEAST         <= '1';
LDMOST     <= '0';
SA           <= '0';
SLR           <= '0';
AbeforeSEL <= '1';
AregSEL         <= '0';
Q0SEL         <= '0';



ADDFLAG       <= '1';
Q_twos_SEL <= '0';
DIV_STATE <= DIV_LOAD_A;

else
RES          <= '0';
PCSEL        <= "00";
LDPC         <= '0';
SrcASEL       <= '0';
DestSEL       <= "00";
SrcOrDest <= '0';
WE          <= '0';
RFINSEL       <= "000";
ASEL         <= "101";
BSEL         <= "011";
AOP          <= "000";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';
LDQ          <= '0';
SRSEL        <= '0';
SL          <= '0';
SR          <= '0';
wren         <= '0';
LDLEAST       <= '1';
LDMOST    <= '0';
SA          <= '0';
SLR          <= '0';
AbeforeSEL <= '1';
AregSEL       <= '0';
Q0SEL        <= '0';
ADDFLAG       <= '1';
Q_twos_SEL <= '0';
DIV_STATE <= DIV_LOAD_A;
end if;

when    DIV_LOAD_A =>
RES           <= '0';
PCSEL         <= "00";
LDPC          <= '0';
SrcASEL        <= '0';
DestSEL        <= "00";
SrcOrDest <= '0';
WE           <= '0';
RFINSEL        <= "011";
CI           <= '0';
PADEXT     <= '0';
LDA           <= '1';
LDQ           <= '0';
SRSEL         <= '0';
SL           <= '0';
SR           <= '0';
wren          <= '0';
LDLEAST        <= '0';
LDMOST     <= '0';
SA           <= '0';
SLR           <= '0';
AregSEL        <= '0';
Q0SEL         <= '0';



Q_twos_SEL <= '0';
DIV_STATE <= DIV_STALL;

when DIV_Ais0 =>
if (A = "00000000") then
RES          <= '0';
PCSEL        <= "00";
LDPC         <= '0';
SrcASEL       <= '0';
DestSEL       <= "00";
SrcOrDest <= '0';
WE          <= '0';
RFINSEL       <= "000";
ASEL         <= "000";
BSEL         <= "000";
AOP          <= "000";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';
LDQ          <= '0';
SRSEL        <= '0';
SL          <= '0';
SR          <= '0';
wren         <= '0';
LDLEAST       <= '0';
LDMOST    <= '0';
SA          <= '0';
SLR          <= '0';
AbeforeSEL <= '0';
AregSEL       <= '0';
Q0SEL        <= '1';
QFLAG        <= '1';
Q_twos_SEL <= '0';
COUNT <= COUNT+1;
DIV_STATE <= DIV_LOAD_Q;

elsif (A(7) = Ab(7)) then
RES          <= '0';
PCSEL        <= "00";
LDPC         <= '0';
SrcASEL       <= '0';
DestSEL       <= "00";
SrcOrDest <= '0';
WE          <= '0';
RFINSEL       <= "000";
ASEL         <= "000";
BSEL         <= "000";
AOP          <= "000";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';
LDQ          <= '0';
SRSEL        <= '0';
SL          <= '0';
SR          <= '0';
wren         <= '0';
LDLEAST       <= '0';
LDMOST    <= '0';
SA          <= '0';



SLR          <= '0';
AbeforeSEL <= '0';
AregSEL       <= '0';
Q0SEL        <= '1';
QFLAG        <= '1';
Q_twos_SEL <= '0';
COUNT <= COUNT+1;
DIV_STATE <= DIV_LOAD_Q;

else
COUNT <= COUNT+1;
DIV_STATE <= DIV_LOAD_A_INIT;
AregSEL       <= '1';
AFLAG         <= '1';

end if;

when DIV_MnQ =>
RES          <= '0';
PCSEL        <= "00";
LDPC         <= '0';
SrcASEL       <= '0';
DestSEL       <= "00";
SrcOrDest <= '0';
WE          <= '0';
RFINSEL       <= "011";
ASEL         <= "000";
BSEL         <= "000";
AOP          <= "000";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';
LDQ          <= '0';
SRSEL        <= '0';
SL          <= '0';
SR          <= '0';
wren         <= '0';
LDLEAST       <= '0';
LDMOST    <= '0';
SA          <= '0';
SLR          <= '0';
AbeforeSEL <= '0';
AregSEL       <= '0';
Q0SEL        <= '0';
Q_twos_SEL <= '1';
if (Q_SIGN = '0') then
if (M(7) = Q(7)) then
DIV_STATE <= DIV_WB_A;
else
DIV_STATE <= DIV_Q_TWOS;
end if;
elsif (M(7) = '1') then
DIV_STATE <= DIV_WB_A;
else
DIV_STATE <= DIV_Q_TWOS;
end if;

when      DIV_MnQLOAD     =>
RES             <= '0';



PCSEL        <= "00";
LDPC         <= '0';
SrcASEL       <= '0';
DestSEL       <= "00";
SrcOrDest <= '0';
WE          <= '0';
RFINSEL       <= "000";
ASEL         <= "000";
BSEL         <= "100";
AOP          <= "001";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';
LDQ          <= '1';
SRSEL        <= '0';
SL          <= '0';
SR          <= '0';
wren         <= '0';
LDLEAST       <= '0';
LDMOST    <= '0';
SA          <= '0';
SLR          <= '0';
AbeforeSEL <= '0';
AregSEL       <= '0';
Q_twos_SEL <= '1';
DIV_STATE <= DIV_WB_A;

when DIV_Q_TWOS       =>

RES          <= '0';
PCSEL        <= "00";
LDPC         <= '0';
SrcASEL       <= '0';
DestSEL       <= "00";
SrcOrDest <= '0';
WE          <= '0';
RFINSEL       <= "000";
ASEL         <= "000";
BSEL         <= "100";
AOP          <= "001";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';
LDQ          <= '0';
SRSEL        <= '0';
SL          <= '0';
SR          <= '0';
wren         <= '0';
LDLEAST       <= '0';
LDMOST    <= '0';
SA          <= '0';
SLR          <= '0';
AbeforeSEL <= '0';
AregSEL       <= '0';
Q0SEL        <= '0';
Q_twos_SEL <= '1';
DIV_STATE <= DIV_MnQLOAD;





when DIV_WB_A =>
RES          <= '0';
PCSEL        <= "00";
LDPC         <= '0';
SrcASEL       <= '0';
DestSEL       <= "00";
SrcOrDest <= '0';
WE          <= '1';
RFINSEL       <= "011";
ASEL         <= "000";
BSEL         <= "000";
AOP          <= "000";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';
LDQ          <= '0';
SRSEL        <= '0';
SL          <= '0';
SR          <= '0';
wren         <= '0';
LDLEAST       <= '0';
LDMOST    <= '0';
SA          <= '0';
SLR          <= '0';
AbeforeSEL <= '0';
AregSEL       <= '0';
Q0SEL        <= '0';
Q_twos_SEL <= '0';
DIV_STATE <= DIV_WB_Q;


when DIV_WB_Q =>
RES          <= '0';
PCSEL        <= "00";
LDPC         <= '0';
SrcASEL       <= '0';
DestSEL       <= "10";
SrcOrDest <= '0';
WE          <= '1';
RFINSEL       <= "010";
ASEL         <= "000";
BSEL         <= "000";
AOP          <= "000";
CI          <= '0';
PADEXT    <= '0';
LDA          <= '0';
LDQ          <= '0';
SRSEL        <= '0';
SL          <= '0';
SR          <= '0';
wren         <= '0';
LDLEAST       <= '0';
LDMOST    <= '0';
SA          <= '0';
SLR          <= '0';
AbeforeSEL <= '0';
AregSEL       <= '0';
Q0SEL        <= '0';
Q_twos_SEL <= '0';



               DIV_STATE <= DIV_PC;

               when DIV_PC    =>
               RES          <= '0';
               PCSEL        <= "00";
               if (RUN = '0')then
               LDPC         <= '0';
               DIV_STATE <= DIV_PC ;
               else
               LDPC         <= '1';
               SrcASEL       <= '0';
               DestSEL       <= "00";
               SrcOrDest <= '0';
               WE          <= '0';
               RFINSEL       <= "000";
               ASEL         <= "000";
               BSEL         <= "000";
               AOP          <= "000";
               CI          <= '0';
               PADEXT    <= '0';
               LDA          <= '0';
               LDQ          <= '0';
               SRSEL        <= '0';
               SL          <= '0';
               SR          <= '0';
               wren         <= '0';
               LDLEAST       <= '0';
               LDMOST    <= '0';
               SA          <= '0';
               SLR          <= '0';
               AbeforeSEL <= '0';
               AregSEL       <= '0';
               Q0SEL        <= '0';
               Q_twos_SEL <= '0';
               STATE <= ST_FETCH;
               DIV_STATE <= DIV_LOAD_Q;
               end if;
               when others => NULL;
end case;

            when   INSTR_MUL =>
            case MUL_STATE is
               when   MUL_LOAD_Q =>
                     RES          <= '0';
                     COUNT     <= "0000";
                     PCSEL        <= "00";
                     LDPC         <= '0';
                     SrcASEL        <= '0';
                     DestSEL        <= "00";
                     SrcOrDest <= '0';
                     WE          <= '0';
                     RFINSEL        <= "000";
                     ASEL         <= "000";
                     BSEL         <= "000";
                     AOP          <= "000";
                     CI          <= '0';
                     PADEXT    <= '0';
                     LDA          <= '0';
                     LDQ          <= '1';



      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      MUL_STATE <= MUL_STALL;

when   MUL_CHECK_Q      =>
   if (COUNT = "1000")     then
      MUL_STATE <= MUL_STALL;
   else
      RES           <= '0';
      PCSEL         <= "00";
      LDPC          <= '0';
      SrcASEL         <= '0';
      DestSEL         <= "00";
      SrcOrDest <= '0';
      WE           <= '0';
      RFINSEL         <= "000";
      ASEL          <= "000";
      BSEL          <= "000";
      AOP           <= "000";
      CI           <= '0';
      PADEXT     <= '0';
      LDA           <= '0';
      LDQ           <= '0';
      SRSEL         <= '0';
      SL           <= '0';
      SR           <= '0';
      wren          <= '0';
      LDLEAST         <= '0';
      LDMOST     <= '0';
      SA           <= '0';
      SLR           <= '0';
      AbeforeSEL <= '0';
      AregSEL         <= '0';
      Q0SEL         <= '0';
      Q_twos_SEL <= '0';
      cond    := Q(0)    & Qm1;
      case    cond    is
          when   "00"    =>
             MUL_STATE <= MUL_SHIFT;
          when   "01"    =>
             MUL_STATE <= MUL_ADD;
          when   "10"    =>
             MUL_STATE <= MUL_SUB;
          when   "11"    =>
             MUL_STATE <= MUL_SHIFT;
          end case;
   end if;

   when   MUL_ADD   =>



       RES          <= '0';
       PCSEL        <= "00";
       LDPC         <= '0';
       SrcASEL       <= '0';
       DestSEL       <= "00";
       SrcOrDest <= '0';
       WE          <= '0';
       RFINSEL       <= "000";
       ASEL         <= "101";
       BSEL         <= "011";
       AOP          <= "000";
       CI          <= '0';
       PADEXT    <= '0';
       LDA          <= '1';
       LDQ          <= '0';
       SRSEL        <= '0';
       SL          <= '0';
       SR          <= '0';
       wren         <= '0';
       LDLEAST       <= '0';
       LDMOST    <= '0';
       SA          <= '0';
       SLR          <= '0';
       AbeforeSEL <= '0';
       AregSEL       <= '0';
       Q0SEL        <= '0';
       Q_twos_SEL <= '0';
       MUL_STATE <= MUL_SHIFT;

when    MUL_SUB    =>
       RES          <= '0';
       PCSEL        <= "00";
       LDPC         <= '0';
       SrcASEL       <= '0';
       DestSEL       <= "00";
       SrcOrDest <= '0';
       WE          <= '0';
       RFINSEL       <= "000";
       ASEL         <= "101";
       BSEL         <= "011";
       AOP          <= "001";
       CI          <= '0';
       PADEXT    <= '0';
       LDA          <= '1';
       LDQ          <= '0';
       SRSEL        <= '0';
       SL          <= '0';
       SR          <= '0';
       wren         <= '0';
       LDLEAST       <= '0';
       LDMOST    <= '0';
       SA          <= '0';
       SLR          <= '0';
       AbeforeSEL <= '0';
       AregSEL       <= '0';
       Q0SEL        <= '0';
       Q_twos_SEL <= '0';
       MUL_STATE <= MUL_SHIFT;




when   MUL_SHIFT =>
   TIMES := "10";
   if (COUNT = "1000")   then
      MUL_STATE <= MUL_STALL;
   else
      RES          <= '0';
      PCSEL        <= "00";
      LDPC         <= '0';
      SrcASEL       <= '0';
      DestSEL       <= "00";
      SrcOrDest <= '0';
      WE          <= '0';
      RFINSEL       <= "000";
      ASEL         <= "000";
      BSEL         <= "000";
      AOP          <= "000";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '1';
      SL          <= '0';
      SR          <= '1';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
      COUNT <= COUNT + '1';
      MUL_STATE <= MUL_STALL;
   end if;

when    MUL_STALL =>
       RES          <= '0';
       PCSEL        <= "00";
       LDPC         <= '0';
       SrcASEL       <= '0';
       DestSEL       <= "00";
       SrcOrDest <= '0';
       WE          <= '0';
       RFINSEL       <= "000";
       ASEL         <= "000";
       BSEL         <= "000";
       AOP          <= "000";
       CI          <= '0';
       PADEXT    <= '0';
       LDA          <= '0';
       LDQ          <= '0';
       SRSEL        <= '0';
       SL          <= '0';
       SR          <= '0';
       wren         <= '0';
       LDLEAST       <= '0';
       LDMOST    <= '0';
       SA          <= '0';



       SLR          <= '0';
       AbeforeSEL <= '0';
       AregSEL       <= '0';
       Q0SEL        <= '0';
       Q_twos_SEL <= '0';
       if (COUNT = "1000")   then
          MUL_STATE <=   MUL_WB_0;
       elsif (TIMES = "00") then
          MUL_STATE <= MUL_CHECK_Q;
       else
          TIMES := TIMES - '1';
          MUL_STATE <= MUL_STALL;
       end if;

when   MUL_WB_0   =>
      RES          <= '0';
      PCSEL        <= "00";
      LDPC         <= '0';
      SrcASEL       <= '0';
      DestSEL       <= "00";
      SrcOrDest <= '0';
      WE          <= '1';
      RFINSEL       <= "010";
      ASEL         <= "000";
      BSEL         <= "000";
      AOP          <= "000";
      CI          <= '0';
      PADEXT    <= '0';
      LDA          <= '0';
      LDQ          <= '0';
      SRSEL        <= '0';
      SL          <= '0';
      SR          <= '0';
      wren         <= '0';
      LDLEAST       <= '0';
      LDMOST    <= '0';
      SA          <= '0';
      SLR          <= '0';
      AbeforeSEL <= '0';
      AregSEL       <= '0';
      Q0SEL        <= '0';
      Q_twos_SEL <= '0';
MUL_STATE <= MUL_WB_1;

when    MUL_WB_1   =>
       RES          <= '0';
       PCSEL        <= "00";
       LDPC         <= '0';
       SrcASEL       <= '0';
       DestSEL       <= "10";
       SrcOrDest <= '0';
       WE          <= '1';
       RFINSEL       <= "011";
       ASEL         <= "000";
       BSEL         <= "000";
       AOP          <= "000";
       CI          <= '0';
       PADEXT    <= '0';
       LDA          <= '0';



                LDQ          <= '0';
                SRSEL        <= '0';
                SL          <= '0';
                SR          <= '0';
                wren         <= '0';
                LDLEAST       <= '0';
                LDMOST    <= '0';
                SA          <= '0';
                SLR          <= '0';
                AbeforeSEL <= '0';
                AregSEL       <= '0';
                Q0SEL        <= '0';
                Q_twos_SEL <= '0';
                MUL_STATE <= MUL_PC;

         when    MUL_PC =>
                RES           <= '0';
                PCSEL         <= "00";
                if (RUN = '0')then
                LDPC          <= '0';
                MUL_STATE <= MUL_PC ;
                else
                LDPC          <= '1';
                SrcASEL        <= '0';
                DestSEL        <= "00";
                SrcOrDest <= '0';
                WE           <= '0';
                RFINSEL        <= "000";
                ASEL          <= "000";
                BSEL          <= "000";
                AOP           <= "000";
                CI           <= '0';
                PADEXT     <= '0';
                LDA           <= '0';
                LDQ           <= '0';
                SRSEL         <= '0';
                SL           <= '0';
                SR           <= '0';
                wren          <= '0';
                LDLEAST        <= '0';
                LDMOST     <= '0';
                SA           <= '0';
                SLR           <= '0';
                AbeforeSEL <= '0';
                AregSEL        <= '0';
                Q0SEL         <= '0';
                Q_twos_SEL <= '0';
                STATE         <= ST_FETCH;
                MUL_STATE <= MUL_LOAD_Q;
                end if;

      when others => NULL;
end case;

when   INSTR_ADD =>
   case   ADD_STATE is
      when   ADD_LOAD_A =>
            RES          <= '0';
            PCSEL        <= "00";



   LDPC         <= '0';
   SrcASEL       <= '0';
   DestSEL       <= "00";
   SrcOrDest <= '0';
   WE          <= '0';
   RFINSEL       <= "000";
   ASEL         <= "010";
   BSEL         <= "010";
   AOP          <= "000";
   CI          <= '0';
   PADEXT    <= '0';
   LDA          <= '1';
   LDQ          <= '0';
   SRSEL        <= '0';
   SL          <= '0';
   SR          <= '0';
   wren         <= '0';
   LDLEAST       <= '0';
   LDMOST    <= '0';
   SA          <= '0';
   SLR          <= '0';
   AbeforeSEL <= '0';
   AregSEL       <= '0';
   Q0SEL        <= '0';
   Q_twos_SEL <= '0';
   ADD_STATE <= ADD_STALL;

when   ADD_STALL =>
       RES           <= '0';
       PCSEL         <= "00";
       LDPC          <= '0';
       SrcASEL        <= '0';
       DestSEL        <= "00";
       SrcOrDest <= '0';
       WE           <= '0';
       RFINSEL        <= "000";
       ASEL          <= "000";
       BSEL          <= "000";
       AOP           <= "000";
       CI           <= '0';
       PADEXT    <= '0';
       LDA           <= '0';
       LDQ           <= '0';
       SRSEL         <= '0';
       SL           <= '0';
       SR           <= '0';
       wren          <= '0';
       LDLEAST        <= '0';
       LDMOST    <= '0';
       SA           <= '0';
       SLR           <= '0';
       AbeforeSEL <= '0';
       AregSEL        <= '0';
       Q0SEL         <= '0';
       Q_twos_SEL <= '0';
       ADD_STATE <= ADD_WB_A;

when    ADD_WB_A   =>
       RES          <= '0';



       LDA          <= '0';
       PCSEL        <= "00";
       LDPC         <= '0';
       SrcASEL       <= '0';
       DestSEL       <= "00";
       SrcOrDest <= '0';
       WE          <= '1';
       RFINSEL       <= "011";
       ASEL         <= "000";
       BSEL         <= "000";
       AOP          <= "000";
       CI          <= '0';
       PADEXT    <= '0';
       LDQ          <= '0';
       SRSEL        <= '0';
       SL          <= '0';
       SR          <= '0';
       wren         <= '0';
       LDLEAST       <= '0';
       LDMOST    <= '0';
       SA          <= '0';
       SLR          <= '0';
       AbeforeSEL <= '0';
       AregSEL       <= '0';
       Q0SEL        <= '0';
       Q_twos_SEL <= '0';
       ADD_STATE <= ADD_PC;

when    ADD_PC =>
       RES           <= '0';
       PCSEL         <= "00";
       if (RUN = '0')then
       LDPC          <= '0';
       ADD_STATE <= ADD_PC ;
       else
       LDPC          <= '1';
       SrcASEL        <= '0';
       DestSEL        <= "00";
       SrcOrDest <= '0';
       WE           <= '0';
       RFINSEL        <= "000";
       ASEL          <= "000";
       BSEL          <= "000";
       AOP           <= "000";
       CI           <= '0';
       PADEXT     <= '0';
       LDA           <= '0';
       LDQ           <= '0';
       SRSEL         <= '0';
       SL           <= '0';
       SR           <= '0';
       wren          <= '0';
       LDLEAST        <= '0';
       LDMOST     <= '0';
       SA           <= '0';
       SLR           <= '0';
       AbeforeSEL <= '0';
       AregSEL        <= '0';
       Q0SEL         <= '0';



                Q_twos_SEL <= '0';
                STATE <= ST_FETCH;
                ADD_STATE <= ADD_LOAD_A;
                end if;

         when others => NULL;

         end case;

when   INSTR_SUB =>
   case   SUB_STATE is
      when   SUB_LOAD_A =>
            RES           <= '0';
            PCSEL         <= "00";
            LDPC          <= '0';
            SrcASEL        <= '0';
            DestSEL        <= "00";
            SrcOrDest <= '0';
            WE           <= '0';
            RFINSEL        <= "000";
            ASEL          <= "010";
            BSEL          <= "010";
            AOP           <= "001";
            CI           <= '0';
            PADEXT     <= '0';
            LDA           <= '1';
            LDQ           <= '0';
            SRSEL         <= '0';
            SL           <= '0';
            SR           <= '0';
            wren          <= '0';
            LDLEAST        <= '0';
            LDMOST     <= '0';
            SA           <= '0';
            SLR           <= '0';
            AbeforeSEL <= '0';
            AregSEL        <= '0';
            Q0SEL         <= '0';
            Q_twos_SEL <= '0';
            SUB_STATE <= SUB_STALL;

         when   SUB_STALL =>
                RES           <= '0';
                PCSEL         <= "00";
                LDPC          <= '0';
                SrcASEL        <= '0';
                DestSEL        <= "00";
                SrcOrDest <= '0';
                WE           <= '0';
                RFINSEL        <= "000";
                ASEL          <= "000";
                BSEL          <= "000";
                AOP           <= "000";
                CI           <= '0';
                PADEXT    <= '0';
                LDA           <= '0';
                LDQ           <= '0';
                SRSEL         <= '0';
                SL           <= '0';



       SR          <= '0';
       wren         <= '0';
       LDLEAST       <= '0';
       LDMOST    <= '0';
       SA          <= '0';
       SLR          <= '0';
       AbeforeSEL <= '0';
       AregSEL       <= '0';
       Q0SEL        <= '0';
       Q_twos_SEL <= '0';
       SUB_STATE <= SUB_WB_A;

when    SUB_WB_A   =>
       RES          <= '0';
       LDA          <= '0';
       PCSEL        <= "00";
       LDPC         <= '0';
       SrcASEL       <= '0';
       DestSEL       <= "00";
       SrcOrDest <= '0';
       WE          <= '1';
       RFINSEL       <= "011";
       ASEL         <= "000";
       BSEL         <= "000";
       AOP          <= "000";
       CI          <= '0';
       PADEXT    <= '0';
       LDQ          <= '0';
       SRSEL        <= '0';
       SL          <= '0';
       SR          <= '0';
       wren         <= '0';
       LDLEAST       <= '0';
       LDMOST    <= '0';
       SA          <= '0';
       SLR          <= '0';
       AbeforeSEL <= '0';
       AregSEL       <= '0';
       Q0SEL        <= '0';
       Q_twos_SEL <= '0';
       SUB_STATE <= SUB_PC;

when    SUB_PC =>
       RES          <= '0';
       PCSEL        <= "00";
       if (RUN = '0')then
       LDPC         <= '0';
       SUB_STATE <= SUB_PC ;
       else
       LDPC         <= '1';
       SrcASEL       <= '0';
       DestSEL       <= "00";
       SrcOrDest <= '0';
       WE          <= '0';
       RFINSEL       <= "000";
       ASEL         <= "000";
       BSEL         <= "000";
       AOP          <= "000";
       CI          <= '0';



                PADEXT    <= '0';
                LDA          <= '0';
                LDQ          <= '0';
                SRSEL        <= '0';
                SL          <= '0';
                SR          <= '0';
                wren         <= '0';
                LDLEAST       <= '0';
                LDMOST    <= '0';
                SA          <= '0';
                SLR          <= '0';
                AbeforeSEL <= '0';
                AregSEL       <= '0';
                Q0SEL        <= '0';
                Q_twos_SEL <= '0';
                STATE <= ST_FETCH;
                SUB_STATE <= SUB_LOAD_A;
                end if;

         when others => NULL;

         end case;

when   INSTR_OR   =>
   case   OR_STATE is
      when   OR_LOAD_A =>
            RES          <= '0';
            PCSEL        <= "00";
            LDPC         <= '0';
            SrcASEL       <= '0';
            DestSEL       <= "00";
            SrcOrDest <= '0';
            WE          <= '0';
            RFINSEL       <= "000";
            ASEL         <= "010";
            BSEL         <= "010";
            AOP          <= "011";
            CI          <= '0';
            PADEXT    <= '0';
            LDA          <= '1';
            LDQ          <= '0';
            SRSEL        <= '0';
            SL          <= '0';
            SR          <= '0';
            wren         <= '0';
            LDLEAST       <= '0';
            LDMOST    <= '0';
            SA          <= '0';
            SLR          <= '0';
            AbeforeSEL <= '0';
            AregSEL       <= '0';
            Q0SEL        <= '0';
            Q_twos_SEL <= '0';
            OR_STATE <= OR_STALL;

         when   OR_STALL =>
                RES           <= '0';
                PCSEL         <= "00";
                LDPC          <= '0';



       SrcASEL       <= '0';
       DestSEL       <= "00";
       SrcOrDest <= '0';
       WE          <= '0';
       RFINSEL       <= "000";
       ASEL         <= "000";
       BSEL         <= "000";
       AOP          <= "000";
       CI          <= '0';
       PADEXT    <= '0';
       LDA          <= '0';
       LDQ          <= '0';
       SRSEL        <= '0';
       SL          <= '0';
       SR          <= '0';
       wren         <= '0';
       LDLEAST       <= '0';
       LDMOST    <= '0';
       SA          <= '0';
       SLR          <= '0';
       AbeforeSEL <= '0';
       AregSEL       <= '0';
       Q0SEL        <= '0';
       Q_twos_SEL <= '0';
       OR_STATE <= OR_WB_A;

when    OR_WB_A    =>
       RES          <= '0';
       LDA          <= '0';
       PCSEL        <= "00";
       LDPC         <= '0';
       SrcASEL       <= '0';
       DestSEL       <= "00";
       SrcOrDest <= '0';
       WE          <= '1';
       RFINSEL       <= "011";
       ASEL         <= "000";
       BSEL         <= "000";
       AOP          <= "000";
       CI          <= '0';
       PADEXT    <= '0';
       LDQ          <= '0';
       SRSEL        <= '0';
       SL          <= '0';
       SR          <= '0';
       wren         <= '0';
       LDLEAST       <= '0';
       LDMOST    <= '0';
       SA          <= '0';
       SLR          <= '0';
       AbeforeSEL <= '0';
       AregSEL       <= '0';
       Q0SEL        <= '0';
       Q_twos_SEL <= '0';
       OR_STATE <= OR_PC;

when    OR_PC   =>
       RES           <= '0';
       PCSEL         <= "00";



               if (RUN = '0')then
               LDPC         <= '0';
               OR_STATE <= OR_PC ;
               else
               LDPC         <= '1';
               SrcASEL       <= '0';
               DestSEL       <= "00";
               SrcOrDest <= '0';
               WE          <= '0';
               RFINSEL       <= "000";
               ASEL         <= "000";
               BSEL         <= "000";
               AOP          <= "000";
               CI          <= '0';
               PADEXT    <= '0';
               LDA          <= '0';
               LDQ          <= '0';
               SRSEL        <= '0';
               SL          <= '0';
               SR          <= '0';
               wren         <= '0';
               LDLEAST       <= '0';
               LDMOST    <= '0';
               SA          <= '0';
               SLR          <= '0';
               AbeforeSEL <= '0';
               AregSEL       <= '0';
               Q0SEL        <= '0';
               Q_twos_SEL <= '0';
               STATE <= ST_FETCH;
               OR_STATE <= OR_LOAD_A;
               end if;

         when others => NULL;

         end case;

when   INSTR_XOR =>
   case   XOR_STATE is
      when   XOR_LOAD_A =>
            RES           <= '0';
            PCSEL         <= "00";
            LDPC          <= '0';
            SrcASEL        <= '0';
            DestSEL        <= "00";
            SrcOrDest <= '0';
            WE           <= '0';
            RFINSEL        <= "000";
            ASEL          <= "010";
            BSEL          <= "010";
            AOP           <= "110";
            CI           <= '0';
            PADEXT     <= '0';
            LDA           <= '1';
            LDQ           <= '0';
            SRSEL         <= '0';
            SL           <= '0';
            SR           <= '0';
            wren          <= '0';



   LDLEAST       <= '0';
   LDMOST    <= '0';
   SA          <= '0';
   SLR          <= '0';
   AbeforeSEL <= '0';
   AregSEL       <= '0';
   Q0SEL        <= '0';
   Q_twos_SEL <= '0';
   XOR_STATE <= XOR_STALL;

when   XOR_STALL =>
       RES           <= '0';
       PCSEL         <= "00";
       LDPC          <= '0';
       SrcASEL        <= '0';
       DestSEL        <= "00";
       SrcOrDest <= '0';
       WE           <= '0';
       RFINSEL        <= "000";
       ASEL          <= "000";
       BSEL          <= "000";
       AOP           <= "000";
       CI           <= '0';
       PADEXT    <= '0';
       LDA           <= '0';
       LDQ           <= '0';
       SRSEL         <= '0';
       SL           <= '0';
       SR           <= '0';
       wren          <= '0';
       LDLEAST        <= '0';
       LDMOST    <= '0';
       SA           <= '0';
       SLR           <= '0';
       AbeforeSEL <= '0';
       AregSEL        <= '0';
       Q0SEL         <= '0';
       Q_twos_SEL <= '0';
       XOR_STATE <= XOR_WB_A;

when    XOR_WB_A   =>
       RES          <= '0';
       LDA          <= '0';
       PCSEL        <= "00";
       LDPC         <= '0';
       SrcASEL       <= '0';
       DestSEL       <= "00";
       SrcOrDest <= '0';
       WE          <= '1';
       RFINSEL       <= "011";
       ASEL         <= "000";
       BSEL         <= "000";
       AOP          <= "000";
       CI          <= '0';
       PADEXT    <= '0';
       LDQ          <= '0';
       SRSEL        <= '0';
       SL          <= '0';
       SR          <= '0';



                wren         <= '0';
                LDLEAST       <= '0';
                LDMOST    <= '0';
                SA          <= '0';
                SLR          <= '0';
                AbeforeSEL <= '0';
                AregSEL       <= '0';
                Q0SEL        <= '0';
                Q_twos_SEL <= '0';
                XOR_STATE <= XOR_PC;

         when    XOR_PC =>
                RES           <= '0';
                PCSEL         <= "00";
                if (RUN = '0')then
                LDPC          <= '0';
                XOR_STATE <= XOR_PC ;
                else
                LDPC          <= '1';
                SrcASEL        <= '0';
                DestSEL        <= "00";
                SrcOrDest <= '0';
                WE           <= '0';
                RFINSEL        <= "000";
                ASEL          <= "000";
                BSEL          <= "000";
                AOP           <= "000";
                CI           <= '0';
                PADEXT     <= '0';
                LDA           <= '0';
                LDQ           <= '0';
                SRSEL         <= '0';
                SL           <= '0';
                SR           <= '0';
                wren          <= '0';
                LDLEAST        <= '0';
                LDMOST     <= '0';
                SA           <= '0';
                SLR           <= '0';
                AbeforeSEL <= '0';
                AregSEL        <= '0';
                Q0SEL         <= '0';
                Q_twos_SEL <= '0';
                STATE <= ST_FETCH;
                XOR_STATE <= XOR_LOAD_A;
                end if;

         when others => NULL;

         end case;

when   INSTR_AND =>
   case   AND_STATE is
      when   AND_LOAD_A =>
            RES          <= '0';
            PCSEL        <= "00";
            LDPC         <= '0';
            SrcASEL        <= '0';
            DestSEL        <= "00";



   SrcOrDest <= '0';
   WE          <= '0';
   RFINSEL       <= "000";
   ASEL         <= "010";
   BSEL         <= "010";
   AOP          <= "100";
   CI          <= '0';
   PADEXT    <= '0';
   LDA          <= '1';
   LDQ          <= '0';
   SRSEL        <= '0';
   SL          <= '0';
   SR          <= '0';
   wren         <= '0';
   LDLEAST       <= '0';
   LDMOST    <= '0';
   SA          <= '0';
   SLR          <= '0';
   AbeforeSEL <= '0';
   AregSEL       <= '0';
   Q0SEL        <= '0';
   Q_twos_SEL <= '0';
   AND_STATE <= AND_STALL;

when   AND_STALL =>
       RES           <= '0';
       PCSEL         <= "00";
       LDPC          <= '0';
       SrcASEL        <= '0';
       DestSEL        <= "00";
       SrcOrDest <= '0';
       WE           <= '0';
       RFINSEL        <= "000";
       ASEL          <= "000";
       BSEL          <= "000";
       AOP           <= "000";
       CI           <= '0';
       PADEXT    <= '0';
       LDA           <= '0';
       LDQ           <= '0';
       SRSEL         <= '0';
       SL           <= '0';
       SR           <= '0';
       wren          <= '0';
       LDLEAST        <= '0';
       LDMOST    <= '0';
       SA           <= '0';
       SLR           <= '0';
       AbeforeSEL <= '0';
       AregSEL        <= '0';
       Q0SEL         <= '0';
       Q_twos_SEL <= '0';
       AND_STATE <= AND_WB_A;

when    AND_WB_A   =>
       RES          <= '0';
       LDA          <= '0';
       PCSEL        <= "00";
       LDPC         <= '0';



       SrcASEL       <= '0';
       DestSEL       <= "00";
       SrcOrDest <= '0';
       WE          <= '1';
       RFINSEL       <= "011";
       ASEL         <= "000";
       BSEL         <= "000";
       AOP          <= "000";
       CI          <= '0';
       PADEXT    <= '0';
       LDQ          <= '0';
       SRSEL        <= '0';
       SL          <= '0';
       SR          <= '0';
       wren         <= '0';
       LDLEAST       <= '0';
       LDMOST    <= '0';
       SA          <= '0';
       SLR          <= '0';
       AbeforeSEL <= '0';
       AregSEL       <= '0';
       Q0SEL        <= '0';
       Q_twos_SEL <= '0';
       AND_STATE <= AND_PC;

when    AND_PC =>
       RES           <= '0';
       PCSEL         <= "00";
       if (RUN = '0')then
       LDPC          <= '0';
       AND_STATE <= AND_PC ;
       else
       LDPC          <= '1';
       SrcASEL        <= '0';
       DestSEL        <= "00";
       SrcOrDest <= '0';
       WE           <= '0';
       RFINSEL        <= "000";
       ASEL          <= "000";
       BSEL          <= "000";
       AOP           <= "000";
       CI           <= '0';
       PADEXT     <= '0';
       LDA           <= '0';
       LDQ           <= '0';
       SRSEL         <= '0';
       SL           <= '0';
       SR           <= '0';
       wren          <= '0';
       LDLEAST        <= '0';
       LDMOST     <= '0';
       SA           <= '0';
       SLR           <= '0';
       AbeforeSEL <= '0';
       AregSEL        <= '0';
       Q0SEL         <= '0';
       Q_twos_SEL <= '0';
       STATE <= ST_FETCH;
       AND_STATE <= AND_LOAD_A;



                end if;

         when others => NULL;

         end case;

when   INSTR_NOT =>
   case   NOT_STATE is
      when   NOT_LOAD_A =>
            RES           <= '0';
            PCSEL         <= "00";
            LDPC          <= '0';
            SrcASEL        <= '0';
            DestSEL        <= "00";
            SrcOrDest <= '0';
            WE           <= '0';
            RFINSEL        <= "000";
            ASEL          <= "010";
            BSEL          <= "001";
            AOP           <= "101";
            CI           <= '0';
            PADEXT     <= '0';
            LDA           <= '1';
            LDQ           <= '0';
            SRSEL         <= '0';
            SL           <= '0';
            SR           <= '0';
            wren          <= '0';
            LDLEAST        <= '0';
            LDMOST     <= '0';
            SA           <= '0';
            SLR           <= '0';
            AbeforeSEL <= '0';
            AregSEL        <= '0';
            Q0SEL         <= '0';
            Q_twos_SEL <= '0';
            NOT_STATE <= NOT_STALL;

         when   NOT_STALL =>
                RES           <= '0';
                PCSEL         <= "00";
                LDPC          <= '0';
                SrcASEL        <= '0';
                DestSEL        <= "00";
                SrcOrDest <= '0';
                WE           <= '0';
                RFINSEL        <= "000";
                ASEL          <= "000";
                BSEL          <= "000";
                AOP           <= "000";
                CI           <= '0';
                PADEXT    <= '0';
                LDA           <= '0';
                LDQ           <= '0';
                SRSEL         <= '0';
                SL           <= '0';
                SR           <= '0';
                wren          <= '0';
                LDLEAST        <= '0';



       LDMOST    <= '0';
       SA          <= '0';
       SLR          <= '0';
       AbeforeSEL <= '0';
       AregSEL       <= '0';
       Q0SEL        <= '0';
       Q_twos_SEL <= '0';
       NOT_STATE <= NOT_WB_A;

when    NOT_WB_A   =>
       RES          <= '0';
       LDA          <= '0';
       PCSEL        <= "00";
       LDPC         <= '0';
       SrcASEL       <= '0';
       DestSEL       <= "00";
       SrcOrDest <= '0';
       WE          <= '1';
       RFINSEL       <= "011";
       ASEL         <= "000";
       BSEL         <= "000";
       AOP          <= "000";
       CI          <= '0';
       PADEXT    <= '0';
       LDQ          <= '0';
       SRSEL        <= '0';
       SL          <= '0';
       SR          <= '0';
       wren         <= '0';
       LDLEAST       <= '0';
       LDMOST    <= '0';
       SA          <= '0';
       SLR          <= '0';
       AbeforeSEL <= '0';
       AregSEL       <= '0';
       Q0SEL        <= '0';
       Q_twos_SEL <= '0';
       NOT_STATE <= NOT_PC;

when    NOT_PC =>
       RES           <= '0';
       PCSEL         <= "00";
       if (RUN = '0')then
       LDPC          <= '0';
       NOT_STATE <= NOT_PC ;
       else
       LDPC          <= '1';
       SrcASEL        <= '0';
       DestSEL        <= "00";
       SrcOrDest <= '0';
       WE           <= '0';
       RFINSEL        <= "000";
       ASEL          <= "000";
       BSEL          <= "000";
       AOP           <= "000";
       CI           <= '0';
       PADEXT     <= '0';
       LDA           <= '0';
       LDQ           <= '0';



                              SRSEL        <= '0';
                              SL          <= '0';
                              SR          <= '0';
                              wren         <= '0';
                              LDLEAST       <= '0';
                              LDMOST    <= '0';
                              SA          <= '0';
                              SLR          <= '0';
                              AbeforeSEL <= '0';
                              AregSEL       <= '0';
                              Q0SEL        <= '0';
                              Q_twos_SEL <= '0';
                              STATE <= ST_FETCH;
                              NOT_STATE <= NOT_LOAD_A;
                              end if;

                        when others => NULL;

                        end case;

   when OTHERS =>
   STATE <= ST_FETCH;

   end case;
   STATEA <= STATE;
   DIV_STATEA <= DIV_STATE;
   ADDI_STATEA <= ADDQ_STATE;

   end if;

   else
   RF_PC_RES <= '1';
   STATE <= ST_FETCH;
   DIV_STATE <= DIV_LOAD_Q;
   ADDQ_STATE <= ADDQ_LOAD_A;
   LOAD_STATE <= LOAD_READ;
   STORE_STATE <= STORE_WRITE_1;
   MOVE_STATE <= MOVE_LDA;
   SHL_STATE <= SHL_INIT;
   SHA_STATE <= SHA_INIT;
   MUL_STATE <= MUL_LOAD_Q;
   ADD_STATE <= ADDQ_LOAD_A;
   SUB_STATE <= SUB_LOAD_A;
   OR_STATE <= OR_LOAD_A;
   AND_STATE <= AND_LOAD_A;
   XOR_STATE <= XOR_LOAD_A;
   NOT_STATE <= NOT_LOAD_A;

   end if;
   end process;
end behavioral;
