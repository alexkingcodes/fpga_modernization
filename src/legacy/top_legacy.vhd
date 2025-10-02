library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top_legacy is
  port (
    clk_a   : in  std_logic;          -- 100 MHz (TB)
    clk_b   : in  std_logic;          -- 200 MHz (TB)
    rst_n   : in  std_logic;
    en      : in  std_logic;          -- enables updates
    d_in    : in  std_logic_vector(7 downto 0);
    d_out   : out std_logic_vector(7 downto 0);
    a_pulse : in  std_logic;          -- async pulse produced in clk_a domain
    b_event : out std_logic           -- used in clk_b domain
  );
end entity;

architecture rtl of top_legacy is
  signal gclk  : std_logic;
  signal reg_y : std_logic_vector(7 downto 0);
  signal b_evt : std_logic;
begin
  -- ❌ GATED CLOCK (bad)
  gclk <= clk_a and en;

  -- ❌ LATCH: reg_y not assigned on all paths
  process(gclk, rst_n)
  begin
    if rst_n = '0' then
      reg_y <= (others => '0');
    elsif rising_edge(gclk) then
      if d_in(0) = '1' then
        reg_y <= d_in;  -- missing else -> latch behavior inference
      end if;
    end if;
  end process;

  d_out <= reg_y;

  -- ❌ CDC: directly use a_pulse in clk_b domain without synchronization
  process(clk_b, rst_n)
  begin
    if rst_n = '0' then
      b_evt <= '0';
    elsif rising_edge(clk_b) then
      b_evt <= a_pulse; -- unsafe crossing
    end if;
  end process;

  b_event <= b_evt;
end architecture;
