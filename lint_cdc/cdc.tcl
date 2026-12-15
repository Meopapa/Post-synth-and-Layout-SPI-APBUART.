check_cdc -init
analyze -v2k {
    ../rtl/baud_rate_gen.v
    ../rtl/uart_tx.v
    ../rtl/uart_rx.v
    ../rtl/apb_uart.v
    ../rtl/spi2apb.v
    ../rtl/top_spi2apb_uart.v
}
elaborate -top top_spi2apb_uart
clock clk
reset -expression {!rst_n}
check_cdc -clock_domain -find
check_cdc -pair -find
check_cdc -scheme -find
check_cdc -report -file reports/cdc_report.txt -force
exit
