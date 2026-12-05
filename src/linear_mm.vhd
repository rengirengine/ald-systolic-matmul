library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mm_pkg.all;

-- One row of N multiply-accumulate units. a(i,k) is broadcast to all columns,
-- so a product takes about N^2 cycles.
entity linear_mm is
  generic (N : integer := 4);
  port (
    clk, rst, start : in  std_logic;
    a, b            : in  mat_t(0 to N-1, 0 to N-1);
    c               : out accmat_t(0 to N-1, 0 to N-1);
    done            : out std_logic
  );
end entity;

architecture rtl of linear_mm is
  type state_t is (IDLE, MAC, FIN);
  type accvec_t is array (0 to N-1) of signed(ACC_W-1 downto 0);
  signal state      : state_t := IDLE;
  signal areg, breg : mat_t(0 to N-1, 0 to N-1);
  signal creg       : accmat_t(0 to N-1, 0 to N-1);
  signal acc        : accvec_t := (others => (others => '0'));
  signal i, k       : integer range 0 to N-1 := 0;
  signal done_i     : std_logic := '0';
begin
  done <= done_i;
  c    <= creg;

  -- psl default clock is rising_edge(clk);
  -- psl assert never (done = '1' and state = MAC)
  --   report "linear: done asserted while computing";
  -- psl assert always ((state = IDLE and start = '1' and rst = '0') -> next (state = MAC))
  --   report "linear: start not accepted from idle";
  -- psl assert always ((done = '1' and start = '0' and rst = '0') -> next (done = '1'))
  --   report "linear: done dropped before next start";

  process (clk)
    variable p : signed(ACC_W-1 downto 0);
  begin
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
              i <= 0; k <= 0;
              acc <= (others => (others => '0'));
              done_i <= '0';
              state <= MAC;
            end if;
          when MAC =>
            for j in 0 to N-1 loop
              p := resize(areg(i, k) * breg(k, j), ACC_W);
              if k = N-1 then
                creg(i, j) <= acc(j) + p;
                acc(j) <= (others => '0');
              else
                acc(j) <= acc(j) + p;
              end if;
            end loop;
            if k = N-1 then
              k <= 0;
              if i = N-1 then state <= FIN; else i <= i + 1; end if;
            else
              k <= k + 1;
            end if;
          when FIN =>
            done_i <= '1';
            state  <= IDLE;
        end case;
      end if;
    end if;
  end process;
end architecture;
