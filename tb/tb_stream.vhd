library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use std.env.all;
use work.mm_pkg.all;

entity tb_stream is
  generic (N : integer := 4);
end entity;

architecture sim of tb_stream is
  constant TCLK : time := 10 ns;
  signal clk, rst, in_valid, out_valid : std_logic := '0';
  signal in_data, out_data : std_logic_vector(DATA_W-1 downto 0) := (others => '0');
begin
  dut : entity work.mm_stream
    generic map (N => N)
    port map (clk => clk, rst => rst, in_valid => in_valid, in_data => in_data,
              out_valid => out_valid, out_data => out_data);

  clk <= not clk after TCLK/2;

  process
    file fa, fe : text;
    variable ln : line;
    variable nf, wf, tf, v, exp, got : integer;
    variable errs : integer := 0;
    variable word : std_logic_vector(ACC_W-1 downto 0);
  begin
    rst <= '1'; wait for 4*TCLK; rst <= '0';
    wait until rising_edge(clk);

    file_open(fa, "input.txt", read_mode);
    file_open(fe, "expected.txt", read_mode);
    readline(fa, ln); read(ln, nf);
    readline(fa, ln); read(ln, wf);
    readline(fa, ln); read(ln, tf);
    assert nf = N and wf = DATA_W report "config mismatch" severity failure;

    for t in 0 to tf-1 loop
      -- stream A then B, one word per cycle
      in_valid <= '1';
      for x in 0 to 2*N*N-1 loop
        readline(fa, ln); read(ln, v);
        in_data <= std_logic_vector(to_signed(v, DATA_W));
        wait until rising_edge(clk);
      end loop;
      in_valid <= '0';

      wait until rising_edge(clk) and out_valid = '1';

      -- collect N*N words, four bytes each, most significant first
      for e in 0 to N*N-1 loop
        word := (others => '0');
        for k in 0 to ACC_W/DATA_W-1 loop
          word := word(ACC_W-DATA_W-1 downto 0) & out_data;
          wait until rising_edge(clk);
        end loop;
        readline(fe, ln); read(ln, exp);
        got := to_integer(signed(word));
        if got /= exp then
          errs := errs + 1;
          report "mismatch t=" & integer'image(t) & " e=" & integer'image(e) &
                 " got=" & integer'image(got) & " exp=" & integer'image(exp)
            severity error;
        end if;
      end loop;
      wait until rising_edge(clk);
    end loop;

    file_close(fa); file_close(fe);
    report "stream N=" & integer'image(N) &
           " errors=" & integer'image(errs) severity note;
    assert errs = 0 report "FAILED" severity failure;
    finish;
  end process;
end architecture;
