# 3-Corner VCD Power Report (SS 1.62V/125C, TT 1.80V/25C, FF 1.98V/0C)
set DESIGN "top_spi2apb_uart"
set_multi_cpu_usage -local_cpu 8
read_db dbs/${DESIGN}_final
reset_power_activity
read_activity_file -format vcd -scope tb_gls/dut ../gate_level_simulation/mapped.vcd
propagate_activity
set_analysis_view -setup {view_ss_rcworst view_tt} -hold {view_ff_rcbest}
report_power -view view_ss_rcworst -out_file reports/06_power_vcd_ss.rpt
report_power -view view_tt         -out_file reports/06_power_vcd_tt.rpt
report_power -view view_ff_rcbest  -out_file reports/06_power_vcd_ff.rpt
puts "=== 3-CORNER VCD POWER COMPLETED ==="
exit
