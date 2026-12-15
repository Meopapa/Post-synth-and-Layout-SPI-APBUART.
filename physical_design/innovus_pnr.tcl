# =============================================================================
# File: physical_design/innovus_pnr.tcl
# Tool: Cadence Innovus 21.19 (-stylus CUI)
# Design: top_spi2apb_uart on SKY130 (sky130_scl_9T_0.0.3) — Non-DFT, Option 5A
# Steps 8-12: Floorplan, PDN, Placement, CTS, Routing, Hold/Removal ECO, Filler,
#             DRC/Connectivity/Antenna, Multi-Corner SPEF, SS/FF SDF & Final DB
# =============================================================================

set DESIGN "top_spi2apb_uart"
set_multi_cpu_usage -local_cpu 8
set_db design_process_node 130
set_db init_power_nets  {VDD}
set_db init_ground_nets {VSS}

# 1. Init Design (.tlef MUST be first before .lef!)
read_mmmc     mmmc.tcl
read_physical -lef {../pdk/lef/sky130_scl_9T.tlef ../pdk/lef/sky130_scl_9T.lef}
read_netlist  ../synthesis/outputs/${DESIGN}_syn.v -top ${DESIGN}
init_design

# Avoid cells missing or Y-shifted in sky130_scl_9T.gds (ICGX1, XNOR2X1, DFFSX1, NOR4X2, TBUFX8), non-DFT (SDFF*), tri-state (TBUF*)
foreach pat {*ICGX1* *XNOR2X1* *DFFSX1* *NOR4X2* *TBUFX8* *SDFF* *TBUF*} {
    set c [get_db base_cells $pat]
    if {[llength $c] > 0} {
        set_db $c .dont_use true
    }
}

check_design -type all > reports/01_check_design.rpt

# 2. Step 8: Floorplanning (Option 5A — Hard IP Macro, 70% initial density, 6 um ring margin)
set_io_flow_flag 0
create_floorplan -core_margins_by die -site CoreSite -core_density_size 1.0 0.70 6.0 6.0 6.0 6.0

# Place IO Pins on met2 (separated from met3/met4 power rings to avoid shorts)
set in_pins  [get_db [get_db ports -if {.direction == in}]  .name]
set out_pins [get_db [get_db ports -if {.direction == out}] .name]
set_db assign_pins_edit_in_batch true
edit_pin -fix_overlap 1 -side left  -layer met2 -spread_type side -pin $in_pins
edit_pin -fix_overlap 1 -side right -layer met2 -spread_type side -pin $out_pins
set_db assign_pins_edit_in_batch false

# 3. Step 9: Power Planning (3-tier PDN: Core Ring met3/met4 + Stripes met4 + Followpins met1)
delete_global_net_connections
connect_global_net VDD -type pg_pin -pin_base_name VDD -inst_base_name *
connect_global_net VSS -type pg_pin -pin_base_name VSS -inst_base_name *
connect_global_net VDD -type tie_hi -inst_base_name *
connect_global_net VSS -type tie_lo -inst_base_name *

set_db add_rings_target default
set_db add_rings_skip_shared_inner_ring none
set_db add_rings_avoid_short 1
set_db add_rings_ignore_rows 0
set_db add_rings_extend_over_row 0
set_db add_rings_orthogonal_only true
set_db add_rings_stacked_via_top_layer met5
set_db add_rings_stacked_via_bottom_layer met1
add_rings -nets {VDD VSS} -type core_rings -follow core \
    -layer {top met3 bottom met3 left met4 right met4} \
    -width 1.2 -spacing 0.6 -offset 0.6

set_db add_stripes_ignore_block_check false
set_db add_stripes_stacked_via_top_layer met5
set_db add_stripes_stacked_via_bottom_layer met1
set_db add_stripes_orthogonal_only true
add_stripes -nets {VDD VSS} -layer met4 -direction vertical \
    -width 1.2 -spacing 0.6 -set_to_set_distance 30.0 \
    -start_from left -start_offset 10.0 \
    -pad_core_ring_top_layer_limit met5 -pad_core_ring_bottom_layer_limit met1 \
    -snap_wire_center_to_grid grid

set_db route_special_via_connect_to_shape {stripe ring}
route_special -connect {core_pin floating_stripe} \
    -layer_change_range {met1 met5} \
    -core_pin_target {first_after_row_end} \
    -crossover_via_layer_range {met1 met5} \
    -target_via_layer_range {met1 met5} \
    -nets {VDD VSS} -allow_jogging 1 -allow_layer_change 1

check_connectivity -nets {VDD VSS} -type special -out_file reports/02_pg_conn.rpt

# 4. Step 10: Placement & Pre-CTS Optimization
set_db place_design_floorplan_mode false
set_db place_global_ignore_scan true
set_db place_global_reorder_scan false
set_db place_global_cong_effort medium
set_db design_top_routing_layer met5
set_db design_bottom_routing_layer met1

place_opt_design

set_db add_tieoffs_cells {TIEHI TIELO}
set_db add_tieoffs_max_fanout 10
set_db add_tieoffs_max_distance 50
add_tieoffs -prefix TIE

set_db timing_analysis_type ocv
set_db timing_analysis_async_checks async
time_design -pre_cts -report_dir reports/03_prects_timing
write_db dbs/placeOpt

# 5. Step 11: Clock Tree Synthesis (CTS — CCOpt)
create_clock_tree_spec -out_file outputs/ccopt.spec
source outputs/ccopt.spec
set_db cts_target_max_transition_time 0.40
set_db cts_target_skew 0.15
set_db cts_buffer_cells   {CLKBUFX2 CLKBUFX4 CLKBUFX8}
set_db cts_inverter_cells {CLKINVX1 CLKINVX2 CLKINVX4 CLKINVX8}

ccopt_design

set_db timing_analysis_type ocv
set_db timing_analysis_cppr both
set_db timing_analysis_async_checks async
opt_design  -post_cts
opt_design  -post_cts -hold
report_clock_trees > reports/04_cts_trees.rpt
report_skew_groups > reports/04_cts_skew.rpt
time_design -post_cts       -report_dir reports/04_postcts_setup
time_design -post_cts -hold -report_dir reports/04_postcts_hold
write_db dbs/postCTSopt

# 6. Step 12: NanoRoute Detailed Routing, Post-Route Opt (Setup + Hold + Async Removal ECO)
set_db route_design_with_timing_driven true
set_db route_design_with_si_driven true
set_db route_design_detail_fix_antenna true
set_db route_design_detail_end_iteration 20
set_db route_design_top_routing_layer 5
set_db route_design_bottom_routing_layer 1
route_design -global_detail

set_db timing_analysis_type ocv
set_db timing_analysis_cppr both
set_db timing_analysis_async_checks async
set_db extract_rc_engine post_route
set_db extract_rc_effort_level medium
set_db extract_rc_coupled true
extract_rc

opt_design -post_route

# Async Reset Removal ECO at root of presetn_sync (rst_sync_reg[1]/Q)
set_db [get_db base_cells DLY*] .dont_use false
set rst_net [get_db [get_db pins rst_sync_reg[1]/Q] .net.name]
if {$rst_net ne ""} {
    eco_add_repeater -net $rst_net -cells BUFX2 -name eco_rst_removal_buf1
    set rst_net2 [get_db [get_db pins rst_sync_reg[1]/Q] .net.name]
    eco_add_repeater -net $rst_net2 -cells BUFX2 -name eco_rst_removal_buf2
    place_eco
    route_eco
}

set_db opt_hold_target_slack 0.050
opt_design -post_route -hold

# Insert Fillers & Final DRC-Clean ECO Route
add_fillers -base_cells {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} \
    -prefix FILLER -mark_fixed
route_eco -fix_drc

reset_parasitics
extract_rc

# Signoff reports inside Innovus
time_design -post_route       -report_dir reports/05_postroute_setup
time_design -post_route -hold -report_dir reports/05_postroute_hold
report_timing -max_paths 20 -late  > reports/05_timing_setup.rpt
report_timing -max_paths 20 -early > reports/05_timing_hold.rpt
report_area                        > reports/05_area.rpt
report_summary -no_html -out_file reports/05_summary.rpt

check_drc             -out_file reports/05_drc.rpt
check_connectivity    -out_file reports/05_connectivity.rpt
check_process_antenna -out_file reports/05_antenna.rpt

# Save Final DB & Export all deliverables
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

# Auto-export exact 4-corner Core Ring voltage source tap files on met4 for Voltus 23.14
proc write_ring_pp {net_name out_file} {
    set sw [get_db [get_db nets $net_name] .special_wires]
    set wires [get_db $sw -if {.layer.name == met4 && .shape == ring}]
    if {[llength $wires] == 0} {
        set wires [get_db $sw -if {.layer.name == met4}]
    }
    set min_x 1e9; set max_x -1e9; set min_y 1e9; set max_y -1e9
    set x_left 0.0; set x_right 0.0
    foreach w $wires {
        set llx [get_db $w .rect.ll.x]
        set lly [get_db $w .rect.ll.y]
        set urx [get_db $w .rect.ur.x]
        set ury [get_db $w .rect.ur.y]
        set cx [expr {0.5 * ($llx + $urx)}]
        if {$cx < $min_x} { set min_x $cx; set x_left $cx }
        if {$cx > $max_x} { set max_x $cx; set x_right $cx }
        if {$lly < $min_y} { set min_y $lly }
        if {$ury > $max_y} { set max_y $ury }
    }
    set y_bot [expr {$min_y + 1.0}]
    set y_top [expr {$max_y - 1.0}]
    set fp [open $out_file "w"]
    puts $fp "*vsrc_name   x       y       layer_name"
    puts $fp [format "%s_BL  %.3f  %.3f  met4" $net_name $x_left  $y_bot]
    puts $fp [format "%s_TL  %.3f  %.3f  met4" $net_name $x_left  $y_top]
    puts $fp [format "%s_BR  %.3f  %.3f  met4" $net_name $x_right $y_bot]
    puts $fp [format "%s_TR  %.3f  %.3f  met4" $net_name $x_right $y_top]
    close $fp
    puts "INFO: Wrote $out_file (met4 ring x=($x_left,$x_right), y=($y_bot,$y_top))"
}
write_ring_pp VDD "outputs/VDD.pp"
write_ring_pp VSS "outputs/VSS.pp"

puts "=== INNOVUS PNR (STEPS 8-12, ZERO MISSING/SHIFTED GDS CELLS) COMPLETED ==="
exit
