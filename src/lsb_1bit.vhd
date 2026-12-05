library ieee;
use ieee.std_logic_1164.all;

entity lsb_1bit is
  port (
    i_A   : in  std_logic_vector(7 downto 0);
    o_LSB : out std_logic
  );
end lsb_1bit;

architecture arch_1 of lsb_1bit is
begin
  o_LSB <= i_A(0);
end arch_1;