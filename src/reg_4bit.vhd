library ieee;
use ieee.std_logic_1164.all;

entity reg_4bit is
  port (
    i_RST : in  std_logic;
    i_CLK   : in  std_logic;
    i_ENA   : in  std_logic;
    i_D     : in  std_logic_vector(3 downto 0);
    o_Q     : out std_logic_vector(3 downto 0)
  );
end reg_4bit;

architecture arch_1 of reg_4bit is
begin
  process (i_RST, i_CLK)
  begin
    if (i_RST = '1') then
      o_Q <= (others => '0');
    elsif (rising_edge(i_CLK)) then
      if (i_ENA = '1') then
        o_Q <= i_D;
      end if;
    end if;
  end process;
end arch_1;