# =============================================================================
# File: physical_design/voltus_ir_em.tcl
# Tool: Cadence Innovus 21.19 -stylus + Voltus Rail/EM Engine
# Step 14b: 3-Corner VCD Power + Static & Dynamic IR-Drop + Power EM
# =============================================================================

set DESIGN "top_spi2apb_uart"
set_multi_cpu_usage -local_cpu 8

read_db dbs/${DESIGN}_final

# 1. Read real switching activity from Post-Layout GLS (mapped.vcd)
reset_power_activity
read_activity_file -format vcd -scope tb_gls/dut ../gate_level_simulation/mapped.vcd
propagate_activity

set_analysis_view \
    -setup {view_ss_rcworst view_tt} \
    -hold  {view_ff_rcbest} \
    -leakage view_ss_rcworst \
    -dynamic view_ss_rcworst

report_power -view view_ss_rcworst -out_file reports/06_power_vcd_ss.rpt
report_power -view view_tt         -out_file reports/06_power_vcd_tt.rpt
report_power -view view_ff_rcbest  -out_file reports/06_power_vcd_ff.rpt

# Auto-extract exact 4-corner Core Ring coordinates on met4 for VDD and VSS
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

write_ring_pp VDD "./VDD.pp"
write_ring_pp VSS "./VSS.pp"

# 2. Static IR-Drop & Power EM (Voltus ERA Static, SS 1.62 V worst corner)
file mkdir ./rail_run_static
set_analysis_view -setup {view_ss_rcworst} -hold {view_ff_rcbest} \
    -leakage view_ss_rcworst -dynamic view_ss_rcworst

set_power_output_dir -reset
set_power_output_dir ./rail_run_static
set_db power_method static
set_db power_corner max
set_db power_write_db true
set_db power_write_static_currents true
set_db power_generate_current_for_rail true
set_power -reset
report_power -rail_analysis_format VS -out_dir ./rail_run_static -out_file ./rail_run_static/power_static.rpt

puts "INFO: Static rail_run_static files: [glob -nocomplain ./rail_run_static/*]"

set_rail_analysis_config \
    -method era_static \
    -accuracy xd \
    -analysis_view view_ss_rcworst \
    -extraction_tech_file ../pdk/qrc/qrcTechFile \
    -power_grid_libraries {../pdk/pgv/tech_pgv/techonly.cl ../pdk/pgv/stdcell_pgv/stdcells.cl} \
    -enable_rlrp_analysis true \
    -voltage_source_search_distance 50 \
    -ignore_shorts false

set_pg_nets -net VDD -voltage 1.62 -threshold 1.539
set_pg_nets -net VSS -voltage 0.00 -threshold 0.081

set_power_data -reset
set_power_data -format current -scale 1 ./rail_run_static/static_default_power_rail.ptiavg
set_power_pads -reset
set_power_pads -net VDD -format xy -file ./VDD.pp
report_rail -type net -results_directory ./rail_run_static VDD

set_power_data -reset
set_power_data -format current -scale 1 ./rail_run_static/static_default_ground_rail.ptiavg
set_power_pads -reset
set_power_pads -net VSS -format xy -file ./VSS.pp
report_rail -type net -results_directory ./rail_run_static VSS

# 3. Dynamic IR-Drop (Voltus ERA Dynamic, FF 1.98 V highest dynamic power corner)
file mkdir ./rail_run_dynamic
set_analysis_view -setup {view_ss_rcworst} -hold {view_ff_rcbest} \
    -leakage view_ff_rcbest -dynamic view_ff_rcbest

reset_power_activity
read_activity_file -format vcd -scope tb_gls/dut ../gate_level_simulation/mapped.vcd
propagate_activity

set_power_output_dir -reset
set_power_output_dir ./rail_run_dynamic
set_db power_method dynamic_vectorless
set_db power_corner max
set_db power_write_db true
set_db power_write_dynamic_currents true
set_db power_generate_current_for_rail true
set_dynamic_power_simulation -reset
set_dynamic_power_simulation -resolution 500ps -period 40ns
report_power -rail_analysis_format VS -out_dir ./rail_run_dynamic -out_file ./rail_run_dynamic/power_dynamic.rpt

puts "INFO: Dynamic rail_run_dynamic files: [glob -nocomplain ./rail_run_dynamic/*]"

set_rail_analysis_config \
    -method era_dynamic \
    -accuracy xd \
    -analysis_view view_ff_rcbest \
    -extraction_tech_file ../pdk/qrc/qrcTechFile \
    -power_grid_libraries {../pdk/pgv/tech_pgv/techonly.cl ../pdk/pgv/stdcell_pgv/stdcells.cl} \
    -voltage_source_search_distance 50 \
    -ignore_shorts false

set_pg_nets -net VDD -voltage 1.98 -threshold 1.881
set_pg_nets -net VSS -voltage 0.00 -threshold 0.099

set dyn_vdd [lindex [glob -nocomplain ./rail_run_dynamic/dynamic_*power*.ptiavg ./rail_run_dynamic/dynamic_VDD*.ptiavg] 0]
if {$dyn_vdd ne ""} {
    set_power_data -reset
    set_power_data -format current -scale 1 $dyn_vdd
    set_power_pads -reset
    set_power_pads -net VDD -format xy -file ./VDD.pp
    report_rail -type net -results_directory ./rail_run_dynamic VDD
} else {
    puts "WARN: No dynamic VDD ptiavg found!"
}

puts "=== VOLTUS POWER / STATIC & DYNAMIC IR-DROP / EM COMPLETED ==="
exit
