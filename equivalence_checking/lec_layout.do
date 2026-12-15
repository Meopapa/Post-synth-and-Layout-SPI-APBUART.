set log file lec_layout.log -replace
read library ../pdk/verilog/sky130_scl_9T.v -verilog -both
read design  ../rtl/baud_rate_gen.v ../rtl/uart_tx.v ../rtl/uart_rx.v \
             ../rtl/apb_uart.v ../rtl/spi2apb.v ../rtl/top_spi2apb_uart.v \
             -verilog -golden -root top_spi2apb_uart
read design  ../physical_design/outputs/top_spi2apb_uart_layout.v \
             -verilog -revised -root top_spi2apb_uart
set system mode lec
add compared points -all
compare
report verification
exit -force
