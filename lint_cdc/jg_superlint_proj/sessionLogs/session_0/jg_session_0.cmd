# ----------------------------------------
# Jasper Version Info
# tool      : Jasper 2025.03
# platform  : Linux 3.10.0-1160.119.1.el7.x86_64
# version   : 2025.03p001 64 bits
# build date: 2025.04.22 13:40:17 UTC
# ----------------------------------------
# started   : 2026-12-14 23:38:21 +07
# hostname  : edabk.(none)
# pid       : 30804
# arguments : '-style' 'windows' '-label' 'session_0' '-console' '//127.0.0.1:35769' '-nowindow' '-exitonerror' '-data' 'AAAA4nicY2RgYLCp////PwMYMD6A0Aw2jAyoAMRnQhUJbEChGRhYYVJsQCzCoMtQzFDKUMCQylDEkMOQyZDHUAIU5wGKJzEkAtnJDBlAPgeQD2LnANlSWHTowWW5gCoLgDL5DFlAnhKQTGeIx6IjHkkVGwMAIHcdHw==' '-proj' '/home/viethung_k67/Desktop/uart2/lint_cdc/jg_superlint_proj/sessionLogs/session_0' '-init' '-hidden' '/home/viethung_k67/Desktop/uart2/lint_cdc/jg_superlint_proj/.tmp/.initCmds.tcl' 'superlint.tcl' '-hidden' '/home/viethung_k67/Desktop/uart2/lint_cdc/jg_superlint_proj/.tmp/.postCmds.tcl'
check_superlint -init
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
