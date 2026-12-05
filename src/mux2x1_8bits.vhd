library ieee;
use ieee.std_logic_1164.all;

entity mux2x1_8bits is
  port (
    i_SEL : in  std_logic;
    i_D0  : in  std_logic_vector(7 downto 0);
    i_D1  : in  std_logic_vector(7 downto 0);
    o_Y   : out std_logic_vector(7 downto 0)
  );
end mux2x1_8bits;

architecture arch_1 of mux2x1_8bits is
begin
  o_Y <= i_D1 when (i_SEL = '1') else i_D0;
end arch_1;