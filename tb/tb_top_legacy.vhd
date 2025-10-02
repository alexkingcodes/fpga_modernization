library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_top_legacy is end;
architecture sim of tb_top_legacy is
  signal clk_a, clk_b : std_logic := '0';
  signal rst_n        : std_logic := '0';
  signal en           : std_logic := '0';
  signal d_in         : std_logic_vector(7 downto 0) := (others => '0');
  signal d_out        : std_logic_vector(7 downto 0);
  signal a_pulse      : std_logic := '0';
  signal b_event      : std_logic;

  constant Ta : time := 10 ns; -- 100 MHz
  constant Tb : time := 5 ns;  -- 200 MHz
begin
  clk_a <= not clk_a after Ta/2;
  clk_b <= not clk_b after Tb/2;

  uut: entity work.top_legacy
    port map (
      clk_a => clk_a, clk_b => clk_b, rst_n => rst_n,
      en => en, d_in => d_in, d_out => d_out,
      a_pulse => a_pulse, b_event => b_event
    );

  -- reset
  process
  begin
    rst_n <= '0';
    wait for 50 ns;
    rst_n <= '1';
    wait;
  end process;

  -- Stimulus: toggle en near clk edges, drive pulses
  process
  begin
    wait until rst_n = '1';
    -- 1) Toggle en; cause gated-clock hazards
    en <= '1'; d_in <= x"AA"; wait for 30 ns;
    en <= '0'; wait for 17 ns;  -- off-phase → gated pulse hazards
    en <= '1'; d_in <= x"55"; wait for 25 ns;

    -- 2) Generate a few async pulses in A domain
    wait for 20 ns; a_pulse <= '1'; wait for 5 ns;  a_pulse <= '0';
    wait for 13 ns; a_pulse <= '1'; wait for 5 ns;  a_pulse <= '0';
    wait for 7 ns;  a_pulse <= '1'; wait for 5 ns;  a_pulse <= '0';

    wait for 100 ns;
    assert false report "tb_top_legacy finished" severity note;
    wait;
  end process;

  -- Basic checks (we expect these can fail/behave inconsistently in legacy)
  process(clk_b)
  begin
    if rising_edge(clk_b) and rst_n = '1' then
      if b_event = '1' then
        report "LEGACY: b_event observed (may be metastable in real HW)" severity note;
      end if;
    end if;
  end process;
end architecture;
