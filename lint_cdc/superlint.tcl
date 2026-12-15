check_superlint -init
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
check_superlint -extract
check_superlint -report -file reports/superlint_report.txt -force
exit
