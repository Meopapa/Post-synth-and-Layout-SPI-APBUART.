load cov_work_apb/scope/apb_uart_full
report -summary -metrics all -out reports/coverage_apb_uart_summary.rpt
report -detail -metrics block:branch:fsm:toggle -out reports/coverage_apb_uart_detail.rpt
exit
