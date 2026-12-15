set DESIGN "top_spi2apb_uart"
set_multi_cpu_usage -local_cpu 8
read_db dbs/${DESIGN}_final

# 1. Dummy Metal Fill (met1..met4) to satisfy SKY130 m1..m4.pd.1 oxide density (>=80%)
#    Tile 1.0x1.0 um (> min_area 0.24 um2), spacing 0.60 um (> min_spacing 0.30 um & <= 1.2 um)
foreach lyr {met1 met2 met3 met4} {
    set_metal_fill -layer $lyr         -min_width 0.80 -max_width 1.20         -min_length 0.80 -max_length 1.20         -active_spacing 0.60 -gap_spacing 0.60         -min_density 35 -preferred_density 50 -max_density 65         -window_size 40 40 -window_step 20 20
}
add_metal_fill -layers {met1 met2 met3 met4}

# 2. Verify Physical Signoff inside Innovus (DRC, Connectivity, Antenna, PG Via)
check_drc             -out_file reports/05_drc.rpt
check_connectivity    -out_file reports/05_connectivity.rpt
check_process_antenna -out_file reports/05_antenna.rpt
check_power_vias -report reports/07_pg_vias.rpt

# 3. Quantus 23.1 Signoff-Level Coupled RC Extraction (3D Field-Solver QRC)
reset_parasitics
set_db extract_rc_engine post_route
set_db extract_rc_effort_level high
set_db extract_rc_coupled true
extract_rc

# 4. Re-verify Timing after Metal Fill + Quantus Signoff Extraction
set_db timing_analysis_type ocv
set_db timing_analysis_cppr both
set_db timing_analysis_async_checks async
time_design -post_route       -report_dir reports/05_postroute_setup
time_design -post_route -hold -report_dir reports/05_postroute_hold
report_summary -no_html -out_file reports/05_summary.rpt

# 5. Export Updated DB, DEF, Signoff SPEFs (4 corners), SS/FF SDFs, LEF Abstract & Final GDSII
write_db dbs/${DESIGN}_final
write_def -routing outputs/${DESIGN}_layout.def
write_netlist outputs/${DESIGN}_layout.v
write_netlist -phys -exclude_leaf_cells outputs/${DESIGN}_layout_pg.v
write_sdc     outputs/${DESIGN}_layout.sdc

write_parasitics -spef_file outputs/${DESIGN}_rcworst.spef.gz -rc_corner rc_rcworst
write_parasitics -spef_file outputs/${DESIGN}_cworst.spef.gz  -rc_corner rc_cworst
write_parasitics -spef_file outputs/${DESIGN}_rcbest.spef.gz  -rc_corner rc_rcbest
write_parasitics -spef_file outputs/${DESIGN}_cbest.spef.gz   -rc_corner rc_cbest

write_sdf outputs/${DESIGN}_layout_ss.sdf     -view view_ss_rcworst -recompute_delaycal     -edges check_edge -map_setuphold split -map_recrem split     -target_application verilog

write_sdf outputs/${DESIGN}_layout_ff.sdf     -view view_ff_rcbest -recompute_delaycal     -edges check_edge -map_setuphold split -map_recrem split     -target_application verilog

# Hard IP Macro Physical Abstract (LEF)
write_lef_abstract outputs/${DESIGN}.lef -5.8 -stripe_pins

# Final Merged GDSII (with met1..4 dummy fill on datatype 99)
write_stream outputs/${DESIGN}.gds     -lib_name DesignLib     -map_file ../pdk/map/streamOut.map     -merge {../pdk/gds/sky130_scl_9T.gds}     -unit 1000     -mode all

puts "=== DUMMY METAL FILL + QUANTUS 23.1 SIGNOFF + LEF + GDSII COMPLETED ==="
exit
