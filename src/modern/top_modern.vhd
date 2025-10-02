library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top_modern is
  port (
    clk_a   : in  std_logic;          -- 100 MHz (TB)
    clk_b   : in  std_logic;          -- 200 MHz (TB)
    rst_n   : in  std_logic;
    en      : in  std_logic;          -- clock enable (no gated clocks)
    d_in    : in  std_logic_vector(7 downto 0);
    d_out   : out std_logic_vector(7 downto 0);
    a_pulse : in  std_logic;          -- pulse in clk_a domain
    b_event : out std_logic           -- derived event in clk_b domain
  );
end entity;

architecture rtl of top_modern is
  signal reg_y     : std_logic_vector(7 downto 0) := (others => '0');
  signal b_evt     : std_logic := '0';
  signal b_pulse   : std_logic;
begin
  -- ✅ Use real clock + enable; assign all paths to avoid latches
  process(clk_a, rst_n)
  begin
    if rst_n = '0' then
      reg_y <= (others => '0');
    elsif rising_edge(clk_a) then
      -- default assign (no latch)
      reg_y <= reg_y;
      if en = '1' then
        if d_in(0) = '1' then
          reg_y <= d_in;
        else
          reg_y <= (others => '0'); -- explicit else → no latch
        end if;
      end if;
    end if;
  end process;

  d_out <= reg_y;

  -- ✅ CDC sync for pulse from A → B
  u_sync : entity work.cdc_sync_pulse
    port map (
      dst_clk   => clk_b,
      dst_rst_n => rst_n,
      async_p   => a_pulse,
      dst_pulse => b_pulse
    );

  process(clk_b, rst_n)
  begin
    if rst_n = '0' then
      b_evt <= '0';
    elsif rising_edge(clk_b) then
      -- generate 1-cycle event on synchronized pulse
      b_evt <= b_pulse;
    end if;
  end process;

  b_event <= b_evt;
end architecture;
