read_db outputs/design.db
write_do_lec -golden_design rtl -revised_design outputs/top_spi2apb_uart_syn.v -logfile ../equivalence_checking/lec_synth.log -no_exit > ../equivalence_checking/lec_synth_genus.do
exit
