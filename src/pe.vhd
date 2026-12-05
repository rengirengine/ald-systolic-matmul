library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mm_pkg.all;

-- Processing element: acc += a*b, and the operands move on, a east and b south.
entity pe is
  port (
    clk, rst, en, clr : in  std_logic;
    a_in, b_in        : in  signed(DATA_W-1 downto 0);
    a_out, b_out      : out signed(DATA_W-1 downto 0);
    acc               : out signed(ACC_W-1 downto 0)
  );
end entity;

architecture rtl of pe is
  signal ra, rb : signed(DATA_W-1 downto 0) := (others => '0');
  signal sum    : signed(ACC_W-1 downto 0)  := (others => '0');
begin
  process (clk) begin
    if rising_edge(clk) then
      if rst = '1' then
        ra  <= (others => '0');
        rb  <= (others => '0');
        sum <= (others => '0');
      elsif en = '1' then
        ra <= a_in;
        rb <= b_in;
        if clr = '1' then
          sum <= (others => '0');
        else
          sum <= sum + resize(a_in * b_in, ACC_W);
        end if;
      end if;
    end if;
  end process;

  a_out <= ra;
  b_out <= rb;
  acc   <= sum;
end architecture;
