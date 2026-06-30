library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package mm_pkg is
  constant DATA_W : integer := 8;    -- input width
  constant ACC_W  : integer := 32;   -- accumulator width

  type mat_t    is array (natural range <>, natural range <>) of signed(DATA_W-1 downto 0);
  type accmat_t is array (natural range <>, natural range <>) of signed(ACC_W-1 downto 0);
end package;
