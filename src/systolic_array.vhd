library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mm_pkg.all;

-- NxN output-stationary systolic array: C = A*B
entity systolic_array is
  generic (N : integer := 4);
  port (
    clk, rst, start : in  std_logic;
    a, b            : in  mat_t(0 to N-1, 0 to N-1);
    c               : out accmat_t(0 to N-1, 0 to N-1);
    done            : out std_logic
  );
end entity;

architecture rtl of systolic_array is
  type state_t is (IDLE, CLEAR, RUN, FIN);
  signal state : state_t := IDLE;
  signal cnt   : integer range 0 to 4*N := 0;

  signal areg, breg : mat_t(0 to N-1, 0 to N-1);
  signal acc_s      : accmat_t(0 to N-1, 0 to N-1);

  signal a_bus : mat_t(0 to N-1, 0 to N);   -- a flows west -> east
  signal b_bus : mat_t(0 to N, 0 to N-1);   -- b flows north -> south

  signal en, clr : std_logic;
  signal done_i  : std_logic := '0';
begin
  en   <= '1' when state = CLEAR or state = RUN else '0';
  clr  <= '1' when state = CLEAR else '0';
  done <= done_i;
  c    <= acc_s;

  -- skewed edge feed: row i of A and col i of B delayed by i cycles
  feed : for i in 0 to N-1 generate
    a_bus(i, 0) <= areg(i, cnt-i) when state = RUN and cnt >= i and cnt < i+N else (others => '0');
    b_bus(0, i) <= breg(cnt-i, i) when state = RUN and cnt >= i and cnt < i+N else (others => '0');
  end generate;

  rows : for i in 0 to N-1 generate
    cols : for j in 0 to N-1 generate
      cell : entity work.pe port map (
        clk => clk, rst => rst, en => en, clr => clr,
        a_in => a_bus(i, j), b_in => b_bus(i, j),
        a_out => a_bus(i, j+1), b_out => b_bus(i+1, j),
        acc => acc_s(i, j)
      );
    end generate;
  end generate;

  process (clk) begin
    if rising_edge(clk) then
      if rst = '1' then
        state  <= IDLE;
        done_i <= '0';
      else
        case state is
          when IDLE =>
            if start = '1' then
              areg   <= a;
              breg   <= b;
              done_i <= '0';
              state  <= CLEAR;
            end if;
          when CLEAR =>
            cnt   <= 0;
            state <= RUN;
          when RUN =>
            if cnt = 3*(N-1) then
              state <= FIN;
            else
              cnt <= cnt + 1;
            end if;
          when FIN =>
            done_i <= '1';
            state  <= IDLE;
        end case;
      end if;
    end if;
  end process;
end architecture;
