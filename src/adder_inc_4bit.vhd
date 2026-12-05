library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adder_inc_4bit is
  port (
    i_A : in  std_logic_vector(3 downto 0);
    o_Y : out std_logic_vector(3 downto 0)
  );
end adder_inc_4bit;

architecture arch_1 of adder_inc_4bit is
begin
o_Y <= std_logic_vector(unsigned(i_A) + 1);
end arch_1;