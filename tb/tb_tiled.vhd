library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use std.env.all;
use work.mm_pkg.all;

entity tb_tiled is
  generic (N : integer := 4; M : integer := 8);
end entity;

architecture sim of tb_tiled is
  constant TCLK : time := 10 ns;
  signal clk, rst, start, done : std_logic := '0';
  signal a, b : mat_t(0 to M-1, 0 to M-1);
  signal c    : accmat_t(0 to M-1, 0 to M-1);
begin
  dut : entity work.tiled_mm
    generic map (N => N, M => M)
    port map (clk => clk, rst => rst, start => start, a => a, b => b, c => c, done => done);

  clk <= not clk after TCLK/2;

  process
    file fa, fe : text;
    variable ln : line;
    variable nf, wf, tf, v, exp, got, cyc : integer;
    variable errs : integer := 0;
  begin
    rst <= '1'; wait for 4*TCLK; rst <= '0';
    wait until rising_edge(clk);

    file_open(fa, "tiled_input.txt", read_mode);
    file_open(fe, "tiled_expected.txt", read_mode);
    readline(fa, ln); read(ln, nf);
    readline(fa, ln); read(ln, wf);
    readline(fa, ln); read(ln, tf);
    assert nf = M and wf = DATA_W report "config mismatch" severity failure;

    for t in 0 to tf-1 loop
      for i in 0 to M-1 loop
        for j in 0 to M-1 loop
          readline(fa, ln); read(ln, v); a(i, j) <= to_signed(v, DATA_W);
        end loop;
      end loop;
      for i in 0 to M-1 loop
        for j in 0 to M-1 loop
          readline(fa, ln); read(ln, v); b(i, j) <= to_signed(v, DATA_W);
        end loop;
      end loop;
      wait until rising_edge(clk);

      start <= '1'; wait until rising_edge(clk); start <= '0';
      cyc := 0;
      loop
        wait until rising_edge(clk);
        cyc := cyc + 1;
        exit when done = '1';
        assert cyc < 16*M*M*M/N + 256 report "timeout: done never asserted" severity failure;
      end loop;
      assert cyc = (M/N)*(M/N)*(M/N)*(3*N+2) + (M/N)*(M/N) + 2
        report "latency model broken: got " & integer'image(cyc) severity error;

      for i in 0 to M-1 loop
        for j in 0 to M-1 loop
          readline(fe, ln); read(ln, exp);
          got := to_integer(c(i, j));
          if got /= exp then
            errs := errs + 1;
            report "mismatch t=" & integer'image(t) &
                   " (" & integer'image(i) & "," & integer'image(j) & ")" &
                   " got=" & integer'image(got) & " exp=" & integer'image(exp)
              severity error;
          end if;
        end loop;
      end loop;
      wait until rising_edge(clk);
    end loop;

    file_close(fa); file_close(fe);
    report "tiled N=" & integer'image(N) & " M=" & integer'image(M) &
           " errors=" & integer'image(errs) &
           " cycles=" & integer'image(cyc) severity note;
    assert errs = 0 report "FAILED" severity failure;
    finish;
  end process;
end architecture;
