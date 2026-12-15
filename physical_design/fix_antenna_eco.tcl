# =============================================================================
# File: physical_design/fix_antenna_eco.tcl
# Fix the single via4 Process Antenna violation on CTS_5 (u_spi2apb_apb_err_reg/CK)
# and re-verify DRC, Connectivity, Antenna, Timing, and re-export all deliverables.
# =============================================================================

set DESIGN "top_spi2apb_uart"
set_multi_cpu_usage -local_cpu 8
read_db dbs/${DESIGN}_final

# Route clock net CTS_5 within met2..met4 (zero via4 -> zero antenna violation!)
set_db route_design_detail_fix_antenna true
set_db route_design_antenna_diode_insertion false
set_db route_design_with_timing_driven true
set_db route_design_with_si_driven true
set_db route_design_strict_honor_route_rule true

set_db [get_db nets CTS_5] .top_preferred_layer 4
set_db [get_db nets CTS_5] .bottom_preferred_layer 2
set_db [get_db nets CTS_5] .wires.status routed
set_db [get_db nets CTS_5] .vias.status routed
delete_routes -net CTS_5 -type regular

deselect_obj -all
select_obj [get_db nets CTS_5]
set_db route_design_selected_net_only true
route_design -global_detail
deselect_obj -all
set_db route_design_selected_net_only false
set_db route_design_strict_honor_route_rule false

route_eco -fix_drc

reset_parasitics
extract_rc

time_design -post_route       -report_dir reports/05_postroute_setup
time_design -post_route -hold -report_dir reports/05_postroute_hold
report_timing -max_paths 20 -late  > reports/05_timing_setup.rpt
report_timing -max_paths 20 -early > reports/05_timing_hold.rpt
report_summary -no_html -out_file reports/05_summary.rpt

check_drc             -out_file reports/05_drc.rpt
check_connectivity    -out_file reports/05_connectivity.rpt
check_process_antenna -out_file reports/05_antenna.rpt

write_db dbs/${DESIGN}_final

write_netlist outputs/${DESIGN}_layout.v
write_netlist -phys -exclude_leaf_cells outputs/${DESIGN}_layout_pg.v
write_sdc     outputs/${DESIGN}_layout.sdc
write_def -routing outputs/${DESIGN}_layout.def

write_parasitics -spef_file outputs/${DESIGN}_rcworst.spef.gz -rc_corner rc_rcworst
write_parasitics -spef_file outputs/${DESIGN}_cworst.spef.gz  -rc_corner rc_cworst
write_parasitics -spef_file outputs/${DESIGN}_rcbest.spef.gz  -rc_corner rc_rcbest
write_parasitics -spef_file outputs/${DESIGN}_cbest.spef.gz   -rc_corner rc_cbest

write_sdf outputs/${DESIGN}_layout_ss.sdf \
    -view view_ss_rcworst -recompute_delaycal \
    -edges check_edge -map_setuphold split -map_recrem split \
    -target_application verilog

write_sdf outputs/${DESIGN}_layout_ff.sdf \
    -view view_ff_rcbest -recompute_delaycal \
    -edges check_edge -map_setuphold split -map_recrem split \
    -target_application verilog

write_stream outputs/${DESIGN}.gds \
    -lib_name DesignLib \
    -map_file ../pdk/map/streamOut.map \
    -merge {../pdk/gds/sky130_scl_9T.gds} \
    -unit 1000 \
    -mode all

puts "=== ANTENNA ECO + FINAL GDSII STREAM-OUT COMPLETED ==="
exit
