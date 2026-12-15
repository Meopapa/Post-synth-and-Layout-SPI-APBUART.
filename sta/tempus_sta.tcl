set DESIGN "top_spi2apb_uart"
set_multi_cpu_usage -localCpu 8

read_view_definition tempus_mmmc.tcl
read_verilog ../physical_design/outputs/${DESIGN}_layout.v
set_top_module ${DESIGN}

read_spef -rc_corner rc_rcworst ../physical_design/outputs/${DESIGN}_rcworst.spef.gz
read_spef -rc_corner rc_cworst  ../physical_design/outputs/${DESIGN}_cworst.spef.gz
read_spef -rc_corner rc_rcbest  ../physical_design/outputs/${DESIGN}_rcbest.spef.gz
read_spef -rc_corner rc_cbest   ../physical_design/outputs/${DESIGN}_cbest.spef.gz

set_delay_cal_mode -SIAware true
set_si_mode -enable_delay_report true -enable_glitch_report true
set_analysis_mode -analysisType onChipVariation -cppr both -asyncChecks async
update_timing -full

report_analysis_coverage             > reports/01_coverage_mmmc.rpt
report_constraint -all_violators     > reports/01_violators_mmmc.rpt
report_timing -view view_ss_rcworst -late  -max_paths 20 > reports/01_setup_ss_rcworst.rpt
report_timing -view view_ss_cworst  -late  -max_paths 20 > reports/02_setup_ss_cworst.rpt
report_timing -view view_ff_rcbest  -early -max_paths 20 > reports/03_hold_ff_rcbest.rpt
report_timing -view view_ff_cbest   -early -max_paths 20 > reports/04_hold_ff_cbest.rpt

# Signal Integrity Crosstalk Noise & Glitch Report
catch { report_noise -view view_ss_rcworst -failure -out_file reports/05_si_noise_ss.rpt } err1
if {$err1 ne ""} { puts "INFO report_noise ss: $err1"; catch { report_noise -failure > reports/05_si_noise_ss.rpt } }
catch { report_noise -view view_ff_rcbest  -failure -out_file reports/05_si_noise_ff.rpt } err2
if {$err2 ne ""} { puts "INFO report_noise ff: $err2" }

# Extracted Timing Models (ETM .lib) for Hard IP Macro Delivery
catch { do_extract_model ../physical_design/outputs/${DESIGN}_ss.lib -view view_ss_rcworst } e_ss
if {$e_ss ne ""} { puts "INFO ETM ss: $e_ss" }
catch { do_extract_model ../physical_design/outputs/${DESIGN}_ff.lib -view view_ff_rcbest } e_ff
if {$e_ff ne ""} { puts "INFO ETM ff: $e_ff" }

puts "=== TEMPUS 23.14 SI-AWARE MMMC STA + NOISE + ETM COMPLETED ==="
exit
