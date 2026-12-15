read_db outputs/design.db
write_do_lec -golden_design rtl -revised_design ../physical_design/outputs/top_spi2apb_uart_layout.v -logfile ../equivalence_checking/lec_layout.log -no_exit > ../equivalence_checking/lec_layout_genus.do
exit
