library ieee;
use ieee.std_logic_1164.all;

entity popcount_control is
  port (
    i_RST      : in  std_logic;
    i_CLK      : in  std_logic;
    i_GO       : in  std_logic;
    i_X_EQ_0   : in  std_logic;
    i_X_LSB    : in  std_logic;
    o_RDY      : out std_logic;
    o_X_SEL    : out std_logic;
    o_X_ENA    : out std_logic;
    o_CONT_SEL : out std_logic;
    o_CONT_ENA : out std_logic;
    o_D_LD     : out std_logic
  );
end popcount_control;

architecture arch_1 of popcount_control is
  type t_STATE is (s_S0, s_S1, s_S2, s_S3, s_S4, s_S5, s_S6, s_S7);
  signal r_STATE : t_STATE;
  signal w_NEXT  : t_STATE;
begin

  -- Registrador de estado
  p_STATE : process (i_RST, i_CLK)
  begin
    if (i_RST = '1') then
      r_STATE <= s_S0;
    elsif (rising_edge(i_CLK)) then
      r_STATE <= w_NEXT;
    end if;
  end process;

  -- Funcao de transicao de estado
  p_NEXT : process (r_STATE, i_GO, i_X_EQ_0, i_X_LSB)
  begin
    case (r_STATE) is
      when s_S0 =>
        if (i_GO = '1') then
          w_NEXT <= s_S1;
        else
          w_NEXT <= s_S0;
        end if;

      when s_S1 =>
        w_NEXT <= s_S2;

      when s_S2 =>
        if (i_X_EQ_0 = '1') then
          w_NEXT <= s_S6;
        else
          w_NEXT <= s_S3;
        end if;

      when s_S3 =>
        if (i_X_LSB = '1') then
          w_NEXT <= s_S4;
        else
          w_NEXT <= s_S5;
        end if;

      when s_S4 =>
        w_NEXT <= s_S5;

      when s_S5 =>
        w_NEXT <= s_S2;

      when s_S6 =>
        w_NEXT <= s_S7;

      when s_S7 =>
        if (i_GO = '1') then
          w_NEXT <= s_S7;
        else
          w_NEXT <= s_S0;
        end if;

      when others =>
        w_NEXT <= s_S0;
    end case;
  end process;

  -- Funcao de saida Moore
  p_OUT : process (r_STATE)
  begin
    o_RDY      <= '0';
    o_X_SEL    <= '0';
    o_X_ENA    <= '0';
    o_CONT_SEL <= '0';
    o_CONT_ENA <= '0';
    o_D_LD     <= '0';

    case (r_STATE) is
      when s_S0 =>
        o_RDY <= '1';

      when s_S1 =>
        o_X_SEL    <= '1';
        o_X_ENA    <= '1';
        o_CONT_SEL <= '1';
        o_CONT_ENA <= '1';

      when s_S2 =>
        o_RDY <= '0';

      when s_S3 =>
        o_RDY <= '0';

      when s_S4 =>
        o_CONT_SEL <= '0';
        o_CONT_ENA <= '1';

      when s_S5 =>
        o_X_SEL <= '0';
        o_X_ENA <= '1';

      when s_S6 =>
        o_D_LD <= '1';

      when s_S7 =>
        o_RDY <= '0';

      when others =>
        o_RDY <= '0';
    end case;
  end process;

end arch_1;