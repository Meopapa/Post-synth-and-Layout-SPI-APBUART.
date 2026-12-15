set log file lec_synth.log -replace
set naming rule %s -instance
add renaming rule r1 / _ -golden -map
set flatten model -seq_constant
set flatten model -seq_constant_x_to 0
set flatten model -seq_redundant
set flatten model -nodff_to_dlat_zero
set flatten model -nodff_to_dlat_feedback
set flatten model -gated_clock
set analyze option -auto
read library ../pdk/verilog/sky130_scl_9T.v -verilog -both
read design  ../rtl/baud_rate_gen.v ../rtl/uart_tx.v ../rtl/uart_rx.v              ../rtl/apb_uart.v ../rtl/spi2apb.v ../rtl/top_spi2apb_uart.v              -verilog -golden -root top_spi2apb_uart
read design  ../synthesis/outputs/top_spi2apb_uart_syn.v              -verilog -revised -root top_spi2apb_uart
set system mode lec
add compared points -all
compare
report verification
report unmapped points -summary
report compare data -class noneq
exit -force
