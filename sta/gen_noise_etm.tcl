set DESIGN "top_spi2apb_uart"
set_multi_cpu_usage -localCpu 8
read_view_definition tempus_mmmc.tcl
read_verilog ../physical_design/outputs/${DESIGN}_layout.v
set_top_module ${DESIGN}

set_analysis_view -setup {view_ss_rcworst} -hold {view_ss_rcworst}
read_spef -rc_corner rc_rcworst ../physical_design/outputs/${DESIGN}_rcworst.spef.gz
set_delay_cal_mode -SIAware true
set_analysis_mode -analysisType onChipVariation -cppr both -asyncChecks async
update_timing -full
do_extract_model ../physical_design/outputs/${DESIGN}_ss.lib -view view_ss_rcworst

set_analysis_view -setup {view_ff_rcbest} -hold {view_ff_rcbest}
read_spef -rc_corner rc_rcbest ../physical_design/outputs/${DESIGN}_rcbest.spef.gz
update_timing -full
do_extract_model ../physical_design/outputs/${DESIGN}_ff.lib -view view_ff_rcbest
puts "=== PARASITIC-ACCURATE ETM .lib COMPLETED ==="
exit
