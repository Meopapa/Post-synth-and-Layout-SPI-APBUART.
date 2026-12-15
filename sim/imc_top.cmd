load cov_work_top/scope/top_spi2apb_uart
report -summary -metrics all -out reports/coverage_top_summary.rpt
report -detail -metrics block:branch:fsm:toggle -out reports/coverage_top_detail.rpt
exit
