# =============================================================================
# File: synthesis/genus_script.tcl
# Tool: Cadence Genus 21.19 (Stylus CUI) — Non-DFT Functional Flow
# Target: top_spi2apb_uart on SKY130 (sky130_scl_9T_0.0.3)
# =============================================================================

set_multi_cpu_usage -local_cpu 8
set_db hdl_track_filename_row_col true
set_db lp_power_unit mW
set_db init_lib_search_path {../pdk/lib ../pdk/lef}
set_db init_hdl_search_path {../rtl}

read_libs sky130_ss_1.62_125_nldm.lib

# Cấm các cell lỗi trong PDK sky130_scl_9T_0.0.3:
#   - ICGX1, XNOR2X1: thiếu trong sky130_scl_9T.gds
#   - DFFSX1, NOR4X2, TBUFX8: gốc Y trong GDS bị dịch -0.195 um so với LEF (gây open/short LVS)
#   - SDFF* (không DFT), TBUF*, DLY*
foreach pat {*ICGX1* *XNOR2X1* *DFFSX1* *NOR4X2* *TBUFX8* *SDFF* *TBUF* *DLY*} {
    set cells [get_db lib_cells $pat]
    if {[llength $cells] > 0} {
        puts "INFO: Avoiding [llength $cells] cells matching $pat"
        set_db $cells .avoid true
    }
}

read_hdl -v2001 {baud_rate_gen.v uart_tx.v uart_rx.v apb_uart.v spi2apb.v top_spi2apb_uart.v}
elaborate top_spi2apb_uart
check_design -unresolved > reports/check_design.rpt

read_sdc ../constraints/constraints_top.sdc
check_timing_intent > reports/check_timing_intent.rpt

set_db remove_assigns true
set_db syn_generic_effort high
set_db syn_map_effort     high
set_db syn_opt_effort     high

syn_generic
syn_map
syn_opt

report_qor                 > reports/qor.rpt
report_timing -max_paths 20 > reports/timing.rpt
report_area                > reports/area.rpt
report_gates               > reports/gates.rpt
report_power               > reports/power.rpt

write_db      top_spi2apb_uart -to_file outputs/design.db
write_netlist > outputs/top_spi2apb_uart_syn.v
write_sdc     > outputs/top_spi2apb_uart_syn.sdc
write_sdf -timescale ns -nonegchecks -recrem split -edges check_edge -setuphold split \
  > outputs/mapped.sdf

# Tự động sinh script Conformal LEC chính chủ từ Genus (kèm fv.json cho phase-inversion)
write_do_lec -golden_design rtl \
  -revised_design outputs/top_spi2apb_uart_syn.v \
  -logfile ../equivalence_checking/reports/lec_synth_genus.log \
  > ../equivalence_checking/lec_synth_genus.do

write_do_lec -golden_design rtl \
  -revised_design ../physical_design/outputs/top_spi2apb_uart_layout.v \
  -logfile ../equivalence_checking/reports/lec_layout_genus.log \
  > ../equivalence_checking/lec_layout_genus.do

puts "=== GENUS SYNTHESIS COMPLETED ==="
exit
