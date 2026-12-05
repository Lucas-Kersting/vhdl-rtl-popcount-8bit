library ieee;
use ieee.std_logic_1164.all;

entity popcount_top is
  port (
    i_RST : in  std_logic;
    i_CLK : in  std_logic;
    i_GO  : in  std_logic;
    i_X   : in  std_logic_vector(7 downto 0);
    o_RDY : out std_logic;
    o_D   : out std_logic_vector(3 downto 0)
  );
end popcount_top;

architecture arch_1 of popcount_top is

  component popcount_control is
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
  end component;

  component popcount_datapath is
    port (
      i_RST      : in  std_logic;
      i_CLK      : in  std_logic;
      i_X        : in  std_logic_vector(7 downto 0);
      i_X_SEL    : in  std_logic;
      i_X_ENA    : in  std_logic;
      i_CONT_SEL : in  std_logic;
      i_CONT_ENA : in  std_logic;
      i_D_LD     : in  std_logic;
      o_X_EQ_0   : out std_logic;
      o_X_LSB    : out std_logic;
      o_D        : out std_logic_vector(3 downto 0)
    );
  end component;

  signal w_CTRL_X_SEL    : std_logic;
  signal w_CTRL_X_ENA    : std_logic;
  signal w_CTRL_CONT_SEL : std_logic;
  signal w_CTRL_CONT_ENA : std_logic;
  signal w_CTRL_D_LD     : std_logic;
  signal w_DP_X_EQ_0     : std_logic;
  signal w_DP_X_LSB      : std_logic;

begin

  u_CONTROL : popcount_control
    port map (
      i_RST      => i_RST,
      i_CLK      => i_CLK,
      i_GO       => i_GO,
      i_X_EQ_0   => w_DP_X_EQ_0,
      i_X_LSB    => w_DP_X_LSB,
      o_RDY      => o_RDY,
      o_X_SEL    => w_CTRL_X_SEL,
      o_X_ENA    => w_CTRL_X_ENA,
      o_CONT_SEL => w_CTRL_CONT_SEL,
      o_CONT_ENA => w_CTRL_CONT_ENA,
      o_D_LD     => w_CTRL_D_LD
    );

  u_DATAPATH : popcount_datapath
    port map (
      i_RST      => i_RST,
      i_CLK      => i_CLK,
      i_X        => i_X,
      i_X_SEL    => w_CTRL_X_SEL,
      i_X_ENA    => w_CTRL_X_ENA,
      i_CONT_SEL => w_CTRL_CONT_SEL,
      i_CONT_ENA => w_CTRL_CONT_ENA,
      i_D_LD     => w_CTRL_D_LD,
      o_X_EQ_0   => w_DP_X_EQ_0,
      o_X_LSB    => w_DP_X_LSB,
      o_D        => o_D
    );

end arch_1;