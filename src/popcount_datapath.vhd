library ieee;
use ieee.std_logic_1164.all;

entity popcount_datapath is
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
end popcount_datapath;

architecture arch_1 of popcount_datapath is

  component mux2x1_8bits is
    port (
      i_SEL : in  std_logic;
      i_D0  : in  std_logic_vector(7 downto 0);
      i_D1  : in  std_logic_vector(7 downto 0);
      o_Y   : out std_logic_vector(7 downto 0)
    );
  end component;

  component reg_8bit is
    port (
      i_RST : in  std_logic;
      i_CLK : in  std_logic;
      i_ENA : in  std_logic;
      i_D   : in  std_logic_vector(7 downto 0);
      o_Q   : out std_logic_vector(7 downto 0)
    );
  end component;

  component shifter_8bit is
    port (
      i_A : in  std_logic_vector(7 downto 0);
      o_Y : out std_logic_vector(7 downto 0)
    );
  end component;

  component compEq_8bit is
    port (
      i_A   : in  std_logic_vector(7 downto 0);
      o_EQ0 : out std_logic
    );
  end component;

  component lsb_1bit is
    port (
      i_A   : in  std_logic_vector(7 downto 0);
      o_LSB : out std_logic
    );
  end component;

  component adder_inc_4bit is
    port (
      i_A : in  std_logic_vector(3 downto 0);
      o_Y : out std_logic_vector(3 downto 0)
    );
  end component;

  component mux2x1_4bits is
    port (
      i_SEL : in  std_logic;
      i_D0  : in  std_logic_vector(3 downto 0);
      i_D1  : in  std_logic_vector(3 downto 0);
      o_Y   : out std_logic_vector(3 downto 0)
    );
  end component;

  component reg_4bit is
    port (
      i_RST : in  std_logic;
      i_CLK : in  std_logic;
      i_ENA : in  std_logic;
      i_D   : in  std_logic_vector(3 downto 0);
      o_Q   : out std_logic_vector(3 downto 0)
    );
  end component;

  signal w_MUX_X_Y    : std_logic_vector(7 downto 0);
  signal w_REG_X_Q    : std_logic_vector(7 downto 0);
  signal w_SHIFT_Y    : std_logic_vector(7 downto 0);
  signal w_ADD_CONT_Y : std_logic_vector(3 downto 0);
  signal w_MUX_CONT_Y : std_logic_vector(3 downto 0);
  signal w_REG_CONT_Q : std_logic_vector(3 downto 0);

begin

  -- Caminho superior (X)
  u_MUX_X : mux2x1_8bits
    port map (
      i_SEL => i_X_SEL,
      i_D0  => w_SHIFT_Y,
      i_D1  => i_X,
      o_Y   => w_MUX_X_Y
    );

  u_REG_X : reg_8bit
    port map (
      i_RST => i_RST,
      i_CLK => i_CLK,
      i_ENA => i_X_ENA,
      i_D   => w_MUX_X_Y,
      o_Q   => w_REG_X_Q
    );

  u_SHIFT_X : shifter_8bit
    port map (
      i_A => w_REG_X_Q,
      o_Y => w_SHIFT_Y
    );

  u_CMP_X : compEq_8bit
    port map (
      i_A   => w_REG_X_Q,
      o_EQ0 => o_X_EQ_0
    );

  u_LSB_X : lsb_1bit
    port map (
      i_A   => w_REG_X_Q,
      o_LSB => o_X_LSB
    );

  -- Caminho inferior (CONT e D)
  u_ADD_CONT : adder_inc_4bit
    port map (
      i_A => w_REG_CONT_Q,
      o_Y => w_ADD_CONT_Y
    );

  u_MUX_CONT : mux2x1_4bits
    port map (
      i_SEL => i_CONT_SEL,
      i_D0  => w_ADD_CONT_Y,
      i_D1  => "0000",
      o_Y   => w_MUX_CONT_Y
    );

  u_REG_CONT : reg_4bit
    port map (
      i_RST => i_RST,
      i_CLK => i_CLK,
      i_ENA => i_CONT_ENA,
      i_D   => w_MUX_CONT_Y,
      o_Q   => w_REG_CONT_Q
    );

  u_REG_D : reg_4bit
    port map (
      i_RST => i_RST,
      i_CLK => i_CLK,
      i_ENA => i_D_LD,
      i_D   => w_REG_CONT_Q,
      o_Q   => o_D
    );

end arch_1;