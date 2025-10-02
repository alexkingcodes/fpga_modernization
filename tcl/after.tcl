set PART xc7a35tcsg324-1

file mkdir ./reports/after

create_project modern_after ./vivado_after -part $PART -force
set_msg_config -id {Synth 8-} -new_severity {WARNING}

read_vhdl ./src/modern/cdc_sync_pulse.vhd
read_vhdl ./src/modern/top_modern.vhd
read_xdc  ./xdc/top.xdc
synth_design -top top_modern -part $PART

report_utilization    -file ./reports/after/utilization.rpt
report_timing_summary -delay_type max -max_paths 10 -file ./reports/after/timing.rpt
catch { report_cdc -name cdc_after -details -verbose -file ./reports/after/cdc.rpt }
report_drc -file ./reports/after/drc.rpt
write_checkpoint ./reports/after/post_synth.dcp
