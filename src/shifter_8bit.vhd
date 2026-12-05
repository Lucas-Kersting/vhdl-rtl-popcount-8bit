library ieee;
use ieee.std_logic_1164.all;

entity shifter_8bit is
  port (
    i_A : in  std_logic_vector(7 downto 0);
    o_Y : out std_logic_vector(7 downto 0)
  );
end shifter_8bit;

architecture arch_1 of shifter_8bit is
begin
  o_Y <= '0' & i_A(7 downto 1);
end arch_1;