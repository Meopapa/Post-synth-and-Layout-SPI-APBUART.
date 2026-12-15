# =============================================================================
# File: physical_design/finish_postroute.tcl
# Resume from dbs/postCTSopt: Route, Fix Setup/Hold & Async Reset Removal (ECO),
# Fillers, DRC/Conn/Antenna, Save Final DB, Multi-Corner SPEF & SS/FF SDF
# =============================================================================

set DESIGN "top_spi2apb_uart"
set_multi_cpu_usage -local_cpu 8

read_db dbs/postCTSopt

# Ensure async recovery/removal checks are active during optimization & timing
set_db timing_analysis_async_checks async
set_db timing_analysis_type ocv
set_db timing_analysis_cppr both

# 1. NanoRoute Detailed Routing
set_db route_design_with_timing_driven true
set_db route_design_with_si_driven true
set_db route_design_detail_fix_antenna true
set_db route_design_detail_end_iteration 20
set_db route_design_top_routing_layer 5
set_db route_design_bottom_routing_layer 1
route_design -global_detail

# 2. Post-Route RC Extraction & Setup Optimization
set_db extract_rc_engine post_route
set_db extract_rc_effort_level medium
set_db extract_rc_coupled true
extract_rc

opt_design -post_route

# 3. Fix Async Reset Removal (-0.228 ns on rst_sync_reg[1]/Q -> presetn_sync)
#    Inserting delay at root of presetn_sync fixes all 212 /RN pins at once!
set_db [get_db base_cells DLY*] .dont_use false
set rst_net [get_db [get_db pins rst_sync_reg[1]/Q] .net.name]
puts "INFO: Adding Removal-fix buffer on reset sync root net: $rst_net"
if {$rst_net ne ""} {
    eco_add_repeater -net $rst_net -cells BUFX2 -name eco_rst_removal_buf1
    set rst_net2 [get_db [get_db pins rst_sync_reg[1]/Q] .net.name]
    eco_add_repeater -net $rst_net2 -cells BUFX2 -name eco_rst_removal_buf2
    place_eco
    route_eco
}

# 4. Post-Route Hold & Removal Optimization (target +50 ps positive margin for Tempus)
set_db opt_hold_target_slack 0.050
opt_design -post_route -hold

# 5. Insert Fillers & Final DRC-Clean ECO Route
add_fillers -base_cells {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} \
    -prefix FILLER -mark_fixed
route_eco -fix_drc

# 6. Final RC Extraction & Signoff Checks inside Innovus
reset_parasitics
extract_rc

time_design -post_route       -report_dir reports/05_postroute_setup
time_design -post_route -hold -report_dir reports/05_postroute_hold
report_timing -max_paths 20 -late  > reports/05_timing_setup.rpt
report_timing -max_paths 20 -early > reports/05_timing_hold.rpt
report_area                        > reports/05_area.rpt
report_summary -no_html -out_file reports/05_summary.rpt

check_drc             -out_file reports/05_drc.rpt
check_connectivity    -out_file reports/05_connectivity.rpt
check_process_antenna -out_file reports/05_antenna.rpt

# 7. Save Final DB FIRST, then export Netlists, SDC, DEF, 4-Corner SPEF & SS/FF SDF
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

puts "=== FINISH POSTROUTE WITH ECO REMOVAL FIX COMPLETED ==="
exit
