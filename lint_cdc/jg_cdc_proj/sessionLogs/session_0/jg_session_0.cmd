# ----------------------------------------
# Jasper Version Info
# tool      : Jasper 2025.03
# platform  : Linux 3.10.0-1160.119.1.el7.x86_64
# version   : 2025.03p001 64 bits
# build date: 2025.04.22 13:40:17 UTC
# ----------------------------------------
# started   : 2026-12-14 23:41:26 +07
# hostname  : edabk.(none)
# pid       : 34327
# arguments : '-style' 'windows' '-label' 'session_0' '-console' '//127.0.0.1:43496' '-nowindow' '-exitonerror' '-data' 'AAAAvnicVYpdCkBAFIW/USTh0S5YgU1YgfwUSZG8s1Q7GRdD5tS55+8qIN+01txQx6PkChtXduym2C0F9508oU9KQyuEUHxNxSqpN9vlR/Gx+cq+JpB1ZmFikJTI7SjNV/lbIk7wthTO' '-proj' '/home/viethung_k67/Desktop/uart2/lint_cdc/jg_cdc_proj/sessionLogs/session_0' '-init' '-hidden' '/home/viethung_k67/Desktop/uart2/lint_cdc/jg_cdc_proj/.tmp/.initCmds.tcl' 'cdc.tcl' '-hidden' '/home/viethung_k67/Desktop/uart2/lint_cdc/jg_cdc_proj/.tmp/.postCmds.tcl'
check_cdc -init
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
