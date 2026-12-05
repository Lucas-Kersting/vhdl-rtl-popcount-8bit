library ieee;
use ieee.std_logic_1164.all;

entity testbench is
  -- empty
end testbench;

architecture arch_1 of testbench is

  signal w_RST : std_logic;
  signal w_CLK : std_logic := '0';
  signal w_GO  : std_logic := '0';
  signal w_X   : std_logic_vector(7 downto 0) := "00000000";
  signal w_RDY : std_logic;
  signal w_D   : std_logic_vector(3 downto 0);

  constant c_CLK_PERIOD : time := 1 ns;

begin

  u_POPCOUNT : entity work.popcount_top
    port map (
      i_RST => w_RST,
      i_CLK => w_CLK,
      i_GO  => w_GO,
      i_X   => w_X,
      o_RDY => w_RDY,
      o_D   => w_D
    );

  p_CLK : process
  begin
    w_CLK <= '0';
    wait for c_CLK_PERIOD / 2;
    w_CLK <= '1';
    wait for c_CLK_PERIOD / 2;
  end process;

  p_ESTIMULOS : process
  begin
    -- 1. Reset inicial (ativo em '1')
    w_RST <= '1';
    w_GO  <= '0';
    w_X   <= "00000000";
    wait for c_CLK_PERIOD;
    assert (w_RDY = '1') report "Fail 0: w_RDY deveria ser 1 apos reset" severity error;
    assert (w_D = "0000") report "Fail 1: w_D deveria ser 0000 apos reset" severity error;

    w_RST <= '0';
    wait for c_CLK_PERIOD;

    -- 2. Teste 1: i_X = "10110110" (5 bits em '1' -> o_D esperado = "0101")
    w_X  <= "10110110";
    w_GO <= '1';
    wait for c_CLK_PERIOD * 2;
    assert (w_RDY = '0') report "Fail 2: w_RDY deveria cair para 0 durante calculo" severity error;

    -- Aguarda 35 ciclos para concluir os 8 bits e estabilizar em s_S7
    wait for c_CLK_PERIOD * 35;
    assert (w_D = "0101") report "Fail 3: esperado w_D = 0101 (5) para i_X = 10110110" severity error;
    assert (w_RDY = '0') report "Fail 4: w_RDY deve permanecer 0 enquanto w_GO = 1" severity error;

    -- Libera w_GO para retornar a s_S0 (w_RDY volta para '1')
    w_GO <= '0';
    wait for c_CLK_PERIOD * 2;
    assert (w_RDY = '1') report "Fail 5: w_RDY deveria voltar para 1 apos w_GO = 0" severity error;
    assert (w_D = "0101") report "Fail 6: w_D deve manter 0101 em repouso" severity error;

    -- 3. Teste 2: i_X = "01101010" (4 bits em '1' -> o_D esperado = "0100")
    w_X  <= "01101010";
    w_GO <= '1';
    wait for c_CLK_PERIOD * 2;
    assert (w_RDY = '0') report "Fail 7: w_RDY deveria cair para 0 no Teste 2" severity error;
    assert (w_D = "0101") report "Fail 8: w_D nao deve mudar antes de terminar o Teste 2" severity error;

    -- Aguarda 35 ciclos para concluir os 8 bits e estabilizar em s_S7
    wait for c_CLK_PERIOD * 35;
    assert (w_D = "0100") report "Fail 9: esperado w_D = 0100 (4) para i_X = 01101010" severity error;
    assert (w_RDY = '0') report "Fail 10: w_RDY deve permanecer 0 enquanto w_GO = 1" severity error;

    -- Libera w_GO para retornar ao repouso
    w_GO <= '0';
    wait for c_CLK_PERIOD * 2;
    assert (w_RDY = '1') report "Fail 11: w_RDY deveria voltar para 1 ao final" severity error;

    assert false report "Test done." severity note;
    wait;
  end process;

end arch_1;