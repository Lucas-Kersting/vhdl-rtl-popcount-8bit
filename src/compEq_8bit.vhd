library ieee;
use ieee.std_logic_1164.all;

entity compEq_8bit is
  port (
    i_A   : in  std_logic_vector(7 downto 0);
    o_EQ0 : out std_logic
  );
end compEq_8bit;

architecture arch_1 of compEq_8bit is
begin
  o_EQ0 <= '1' when (i_A = "00000000") else '0';
end arch_1;