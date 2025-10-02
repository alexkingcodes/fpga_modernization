set PART xc7a35tcsg324-1   ;# adjust for your device if desired

file mkdir ./reports/before

create_project modern_before ./vivado_before -part $PART -force
set_msg_config -id {Synth 8-} -new_severity {WARNING}

read_vhdl ./src/legacy/top_legacy.vhd
read_xdc  ./xdc/top.xdc
synth_design -top top_legacy -part $PART

report_utilization    -file ./reports/before/utilization.rpt
report_timing_summary -delay_type max -max_paths 10 -file ./reports/before/timing.rpt
catch { report_cdc -name cdc_before -details -verbose -file ./reports/before/cdc.rpt }
report_drc -file ./reports/before/drc.rpt
write_checkpoint ./reports/before/post_synth.dcp

# Optional implementation for realistic timing:
# opt_design; place_design; route_design
# report_timing_summary -delay_type max -max_paths 10 -file ./reports/before/timing_impl.rpt
