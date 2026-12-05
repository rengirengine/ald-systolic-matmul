library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mm_pkg.all;

-- M x M matrix product on a fixed N x N systolic array, M a multiple of N.
-- The output tile (ti, tj) stays in the array's accumulators while the tk
-- tiles of A and B stream through; then the tile is copied out and the next
-- one begins.
entity tiled_mm is
  generic (N : integer := 4; M : integer := 8);
  port (
    clk, rst, start : in  std_logic;
    a, b            : in  mat_t(0 to M-1, 0 to M-1);
    c               : out accmat_t(0 to M-1, 0 to M-1);
    done            : out std_logic
  );
end entity;

architecture rtl of tiled_mm is
  constant TN : integer := M / N;   -- tiles per dimension

  type state_t is (IDLE, LOAD, WAIT_TILE, COPY, FIN);
  signal state      : state_t := IDLE;
  signal areg, breg : mat_t(0 to M-1, 0 to M-1);
  signal creg       : accmat_t(0 to M-1, 0 to M-1);
  signal ti, tj, tk : integer range 0 to TN-1 := 0;
  signal done_i     : std_logic := '0';

  signal at, bt   : mat_t(0 to N-1, 0 to N-1);
  signal ct       : accmat_t(0 to N-1, 0 to N-1);
  signal s_start  : std_logic;
  signal s_accum  : std_logic;
  signal s_done   : std_logic;
begin
  assert M >= N and M mod N = 0
    report "M must be a positive multiple of N" severity failure;

  done <= done_i;
  c    <= creg;

  -- current tiles of A and B, selected from the operand registers
  cut : for x in 0 to N-1 generate
    cuty : for y in 0 to N-1 generate
      at(x, y) <= areg(ti*N + x, tk*N + y);
      bt(x, y) <= breg(tk*N + x, tj*N + y);
    end generate;
  end generate;

  s_start <= '1' when state = LOAD else '0';
  s_accum <= '0' when tk = 0 else '1';

  core : entity work.systolic_array
    generic map (N => N)
    port map (
      clk => clk, rst => rst, start => s_start, accum => s_accum,
      a => at, b => bt, c => ct, done => s_done
    );

  -- psl default clock is rising_edge(clk);
  -- psl assert never (done = '1' and state /= IDLE and state /= FIN)
  --   report "tiled: done asserted while computing";
  -- psl assert always ((state = IDLE and start = '1' and rst = '0') -> next (state = LOAD))
  --   report "tiled: start not accepted from idle";
  -- psl assert always ((state = COPY) -> next (state /= COPY))
  --   report "tiled: copy state lasted more than one cycle";
  -- psl assert always ((done = '1' and start = '0' and rst = '0') -> next (done = '1'))
  --   report "tiled: done dropped before next start";

  process (clk) begin
    if rising_edge(clk) then
      if rst = '1' then
        state  <= IDLE;
        done_i <= '0';
      else
        case state is
          when IDLE =>
            if start = '1' then
              areg <= a;
              breg <= b;
              ti <= 0; tj <= 0; tk <= 0;
              done_i <= '0';
              state <= LOAD;
            end if;
          when LOAD =>
            state <= WAIT_TILE;
          when WAIT_TILE =>
            if s_done = '1' then
              if tk = TN-1 then
                state <= COPY;
              else
                tk <= tk + 1;
                state <= LOAD;
              end if;
            end if;
          when COPY =>
            for x in 0 to N-1 loop
              for y in 0 to N-1 loop
                creg(ti*N + x, tj*N + y) <= ct(x, y);
              end loop;
            end loop;
            tk <= 0;
            if tj = TN-1 and ti = TN-1 then
              state <= FIN;
            elsif tj = TN-1 then
              tj <= 0; ti <= ti + 1; state <= LOAD;
            else
              tj <= tj + 1; state <= LOAD;
            end if;
          when FIN =>
            done_i <= '1';
            state  <= IDLE;
        end case;
      end if;
    end if;
  end process;
end architecture;
