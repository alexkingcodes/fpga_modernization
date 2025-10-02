library ieee;
use ieee.std_logic_1164.all;

entity cdc_sync_pulse is
  port (
    dst_clk   : in  std_logic;
    dst_rst_n : in  std_logic;
    async_p   : in  std_logic;  -- from source domain
    dst_pulse : out std_logic   -- 1-cycle pulse in dst domain
  );
end;

architecture rtl of cdc_sync_pulse is
  signal ff1, ff2 : std_logic := '0';
begin
  process(dst_clk, dst_rst_n)
  begin
    if dst_rst_n = '0' then
      ff1 <= '0';
      ff2 <= '0';
    elsif rising_edge(dst_clk) then
      ff1 <= async_p;
      ff2 <= ff1;
    end if;
  end process;

  -- rising-edge detect (safe in dst domain)
  dst_pulse <= ff1 and (not ff2);
end architecture;
