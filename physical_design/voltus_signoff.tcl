# =============================================================================
# File: physical_design/voltus_signoff.tcl
# Tool: Standalone Cadence Voltus 23.14 (/Cadence/SSV231/bin/voltus -stylus)
# Step 14b: VCD Power + Static IR-Drop & RLRP + Dynamic IR-Drop & Power EM
# =============================================================================

set DESIGN "top_spi2apb_uart"
set_multi_cpu_usage -local_cpu 8

# -----------------------------------------------------------------------------
# PART 1: Static Power, Static IR-Drop, RLRP & Power EM (SS 1.62 V, 125 C)
# -----------------------------------------------------------------------------
read_lib ../pdk/lib/sky130_ss_1.62_125_nldm.lib
read_physical -lef {../pdk/lef/sky130_scl_9T.tlef ../pdk/lef/sky130_scl_9T.lef}
read_netlist outputs/${DESIGN}_layout_pg.v -top ${DESIGN}
init_design
read_def  outputs/${DESIGN}_layout.def
read_sdc  outputs/${DESIGN}_layout.sdc
read_spef outputs/${DESIGN}_rcworst.spef.gz

set_pg_nets -net VDD -voltage 1.62 -threshold 1.539
set_pg_nets -net VSS -voltage 0.00 -threshold 0.081

read_activity_file -format vcd -scope tb_gls/dut ../gate_level_simulation/mapped.vcd
propagate_activity

file mkdir ./voltus_static
set_db power_method static
set_db power_corner max
set_db power_write_db true
set_db power_write_static_currents true
set_db power_output_dir ./voltus_static
report_power -rail_analysis_format VS -out_file ./voltus_static/power_static_ss.rpt

set_rail_analysis_config \
    -method static \
    -accuracy xd \
    -extraction_tech_file ../pdk/qrc/qrcTechFile \
    -power_grid_libraries {../pdk/pgv/tech_pgv/techonly.cl ../pdk/pgv/stdcell_pgv/stdcells.cl} \
    -enable_rlrp_analysis true \
    -voltage_source_search_distance 50 \
    -ignore_shorts false

set_power_data -reset
set_power_data -format current -scale 1 ./voltus_static/static_VDD.ptiavg
set_power_pads -reset
set_power_pads -net VDD -format xy -file outputs/VDD.pp
report_rail -type net -results_directory ./voltus_static VDD

set_power_data -reset
set_power_data -format current -scale 1 ./voltus_static/static_VSS.ptiavg
set_power_pads -reset
set_power_pads -net VSS -format xy -file outputs/VSS.pp
report_rail -type net -results_directory ./voltus_static VSS

# -----------------------------------------------------------------------------
# PART 2: Dynamic IR-Drop (Vectorless @ 25 MHz with VCD-derived toggle rates)
# -----------------------------------------------------------------------------
file mkdir ./voltus_dynamic
set_db power_method dynamic_vectorless
set_db power_corner max
set_db power_write_db true
set_db power_write_dynamic_currents true
set_db power_output_dir ./voltus_dynamic
set_dynamic_power_simulation -reset
set_dynamic_power_simulation -resolution 200ps -period 40ns
report_power -rail_analysis_format VS -out_file ./voltus_dynamic/power_dynamic_ss.rpt

set_rail_analysis_config \
    -method dynamic \
    -accuracy xd \
    -extraction_tech_file ../pdk/qrc/qrcTechFile \
    -power_grid_libraries {../pdk/pgv/tech_pgv/techonly.cl ../pdk/pgv/stdcell_pgv/stdcells.cl} \
    -voltage_source_search_distance 50 \
    -ignore_shorts false

set_pg_nets -net VDD -voltage 1.62 -threshold 1.458
set_pg_nets -net VSS -voltage 0.00 -threshold 0.162

set dyn_vdd [lindex [glob -nocomplain ./voltus_dynamic/dynamic_VDD*.ptiavg] 0]
if {$dyn_vdd ne ""} {
    set_power_data -reset
    set_power_data -format current -scale 1 $dyn_vdd
    set_power_pads -reset
    set_power_pads -net VDD -format xy -file outputs/VDD.pp
    report_rail -type net -results_directory ./voltus_dynamic VDD
}

set dyn_vss [lindex [glob -nocomplain ./voltus_dynamic/dynamic_VSS*.ptiavg] 0]
if {$dyn_vss ne ""} {
    set_power_data -reset
    set_power_data -format current -scale 1 $dyn_vss
    set_power_pads -reset
    set_power_pads -net VSS -format xy -file outputs/VSS.pp
    report_rail -type net -results_directory ./voltus_dynamic VSS
}

puts "=== VOLTUS 23.14 STATIC & DYNAMIC IR-DROP / RLRP COMPLETED ==="
exit
