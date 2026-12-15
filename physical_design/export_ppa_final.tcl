set DESIGN "top_spi2apb_uart"
set_multi_cpu_usage -local_cpu 8
read_db dbs/${DESIGN}_final

proc write_ring_pp {net_name out_file} {
    set sw [get_db [get_db nets $net_name] .special_wires]
    set wires [get_db $sw -if {.layer.name == met4 && .shape == ring}]
    if {[llength $wires] == 0} { set wires [get_db $sw -if {.layer.name == met4}] }
    set min_x 1e9; set max_x -1e9; set min_y 1e9; set max_y -1e9
    set x_left 0.0; set x_right 0.0
    foreach w $wires {
        set llx [get_db $w .rect.ll.x]; set lly [get_db $w .rect.ll.y]
        set urx [get_db $w .rect.ur.x]; set ury [get_db $w .rect.ur.y]
        set cx [expr {0.5 * ($llx + $urx)}]
        if {$cx < $min_x} { set min_x $cx; set x_left $cx }
        if {$cx > $max_x} { set max_x $cx; set x_right $cx }
        if {$lly < $min_y} { set min_y $lly }
        if {$ury > $max_y} { set max_y $ury }
    }
    set y_bot [expr {$min_y + 1.0}]; set y_top [expr {$max_y - 1.0}]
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

write_stream outputs/${DESIGN}.gds     -lib_name DesignLib     -map_file ../pdk/map/streamOut.map     -merge {../pdk/gds/sky130_scl_9T.gds}     -unit 1000     -mode all
puts "=== PPA-MAX FINAL GDSII STREAM-OUT COMPLETED ==="
exit
