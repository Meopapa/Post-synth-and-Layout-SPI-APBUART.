# =============================================================================
# File: physical_design/stream_out_gds.tcl
# Step 15a: Final GDSII Stream-Out (ONLY after LEC, Tempus STA & Post-Layout GLS pass)
# =============================================================================

set DESIGN "top_spi2apb_uart"
read_db dbs/${DESIGN}_final

write_stream outputs/${DESIGN}.gds \
    -lib_name DesignLib \
    -map_file ../pdk/map/streamOut.map \
    -merge {../pdk/gds/sky130_scl_9T.gds} \
    -unit 1000 \
    -mode all

puts "=== FINAL GDSII STREAM-OUT COMPLETED ==="
exit
