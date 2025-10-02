# FPGA/VHDL Modernization (Sample)

## Sim
```bash
ghdl -a --std=08 src/legacy/top_legacy.vhd tb/tb_top_legacy.vhd
ghdl -e --std=08 tb_top_legacy
ghdl -r --std=08 tb_top_legacy --wave=sim/before.ghw

ghdl -a --std=08 src/modern/cdc_sync_pulse.vhd src/modern/top_modern.vhd tb/tb_top_modern.vhd
ghdl -e --std=08 tb_top_modern
ghdl -r --std=08 tb_top_modern --wave=sim/after.ghw
