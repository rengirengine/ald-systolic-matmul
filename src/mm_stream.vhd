library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mm_pkg.all;

-- Byte-serial wrapper that keeps the pin count within what a real FPGA offers.
-- A and then B arrive one word per cycle, and C leaves one byte per cycle,
-- most significant byte first. The CORE generic selects the multiplier
-- inside, so all three cores are timed behind the same interface.
entity mm_stream is
  generic (N : integer := 4; CORE : string := "systolic");
  port (
    clk, rst  : in  std_logic;
    in_valid  : in  std_logic;
    in_data   : in  std_logic_vector(DATA_W-1 downto 0);
    out_valid : out std_logic;
    out_data  : out std_logic_vector(DATA_W-1 downto 0)
  );
end entity;

architecture rtl of mm_stream is
  type state_t is (LOAD_A, LOAD_B, KICK, WAIT_DONE, UNLOAD);
  signal state      : state_t := LOAD_A;
  signal areg, breg : mat_t(0 to N-1, 0 to N-1);
  signal cmat       : accmat_t(0 to N-1, 0 to N-1);
  signal i, j       : integer range 0 to N-1 := 0;
  signal b          : integer range 0 to ACC_W/DATA_W - 1 := 0;
  signal s_start    : std_logic;
  signal s_done     : std_logic;
begin
  s_start   <= '1' when state = KICK else '0';
  out_valid <= '1' when state = UNLOAD else '0';

  gen_sys : if CORE = "systolic" generate
    mul : entity work.systolic_array generic map (N => N)
      port map (clk => clk, rst => rst, start => s_start,
                a => areg, b => breg, c => cmat, done => s_done);
  end generate;
  gen_nai : if CORE = "naive" generate
    mul : entity work.naive_mm generic map (N => N)
      port map (clk => clk, rst => rst, start => s_start,
                a => areg, b => breg, c => cmat, done => s_done);
  end generate;
  gen_lin : if CORE = "linear" generate
    mul : entity work.linear_mm generic map (N => N)
      port map (clk => clk, rst => rst, start => s_start,
                a => areg, b => breg, c => cmat, done => s_done);
  end generate;

  -- current output byte, most significant first
  process (all)
    variable w : std_logic_vector(ACC_W-1 downto 0);
  begin
    w := std_logic_vector(cmat(i, j));
    case b is
      when 0      => out_data <= w(31 downto 24);
      when 1      => out_data <= w(23 downto 16);
      when 2      => out_data <= w(15 downto 8);
      when others => out_data <= w(7 downto 0);
    end case;
  end process;

  process (clk) begin
    if rising_edge(clk) then
      if rst = '1' then
        state <= LOAD_A;
        i <= 0; j <= 0; b <= 0;
      else
        case state is
          when LOAD_A =>
            if in_valid = '1' then
              areg(i, j) <= signed(in_data);
              if j = N-1 then
                j <= 0;
                if i = N-1 then i <= 0; state <= LOAD_B; else i <= i + 1; end if;
              else
                j <= j + 1;
              end if;
            end if;
          when LOAD_B =>
            if in_valid = '1' then
              breg(i, j) <= signed(in_data);
              if j = N-1 then
                j <= 0;
                if i = N-1 then i <= 0; state <= KICK; else i <= i + 1; end if;
              else
                j <= j + 1;
              end if;
            end if;
          when KICK =>
            state <= WAIT_DONE;
          when WAIT_DONE =>
            if s_done = '1' then
              i <= 0; j <= 0; b <= 0;
              state <= UNLOAD;
            end if;
          when UNLOAD =>
            if b = ACC_W/DATA_W - 1 then
              b <= 0;
              if j = N-1 then
                j <= 0;
                if i = N-1 then i <= 0; state <= LOAD_A; else i <= i + 1; end if;
              else
                j <= j + 1;
              end if;
            else
              b <= b + 1;
            end if;
        end case;
      end if;
    end if;
  end process;
end architecture;
