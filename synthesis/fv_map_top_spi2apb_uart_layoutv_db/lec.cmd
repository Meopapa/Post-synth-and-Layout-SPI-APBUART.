REAd IMplementation Information fv/top_spi2apb_uart -golden fv_map -revised top_spi2apb_uart_layoutv
SET PARAllel Option -threads 1,4 -norelease_license
SET COmpare Options -threads 1,4
SET MUltiplier Implementation boothrca -both
SET UNDEfined Cell black_box -noascend -both
ADD SEarch Path ../pdk/lib ../pdk/lef -library -both
REAd LIbrary -liberty -both /home/viethung_k67/Desktop/uart2/synthesis/../pdk/lib/sky130_ss_1.62_125_nldm.lib\
   /home/viethung_k67/Desktop/uart2/synthesis/../pdk/lib/sky130_ss_1.62_125_nldm.lib
REAd DEsign -verilog95 -golden -lastmod -noelab fv/top_spi2apb_uart/fv_map.v.gz
ELAborate DEsign -golden -root top_spi2apb_uart
REAd DEsign -verilog95 -revised -lastmod -noelab ../physical_design/outputs/top_spi2apb_uart_layout.v
ELAborate DEsign -revised -root top_spi2apb_uart
REPort DEsign Data
REPort BLack Box
SET FLatten Model -seq_constant
SET FLatten Model -seq_constant_x_to 0
SET FLatten Model -nodff_to_dlat_zero
SET FLatten Model -nodff_to_dlat_feedback
SET FLatten Model -hier_seq_merge
CHEck VErification Information
SET ANalyze Option -auto -report_map
SET SYstem Mode lec
REPort UNmapped Points -summary
REPort UNmapped Points -notmapped
ADD COmpared Points -all
COMpare
REPort COmpare Data -class nonequivalent -class abort -class notcompared
REPort VErification -verbose
REPort STatistics
WRIte COmpared Points noneq.compared_points.top_spi2apb_uart.fv_map.top_spi2apb_uart_layoutv.tcl -class noneq\
   -tclmode -replace
ANAlyze NOnequivalent -source_diagnosis
REPort NOnequivalent Analysis
REPort TEst Vector -noneq
REPort VErification
WRIte VErification Information
REPort VErification Information
REPort IMplementation Information
RESET
SET MApping Method -sensitive
SET VErification Information rtl_fv_map_db
REAd IMplementation Information fv/top_spi2apb_uart -revised fv_map
SET PARAllel Option -threads 1,4 -norelease_license
SET COmpare Options -threads 1,4
SET MUltiplier Implementation boothrca -both
SET UNDEfined Cell black_box -noascend -both
ADD SEarch Path ../pdk/lib ../pdk/lef -library -both
REAd LIbrary -liberty -both /home/viethung_k67/Desktop/uart2/synthesis/../pdk/lib/sky130_ss_1.62_125_nldm.lib\
   /home/viethung_k67/Desktop/uart2/synthesis/../pdk/lib/sky130_ss_1.62_125_nldm.lib
SET UNDRiven Signal 0 -golden
SET NAming Style genus -golden
SET NAming Rule %s[%d] -instance_array -golden
SET NAming Rule %s_reg -register -golden
SET NAming Rule %L.%s %L[%d].%s %s -instance -golden
SET NAming Rule %L.%s %L[%d].%s %s -variable -golden
SET NAming Rule -ungroup_separator _ -golden
SET HDl Options -const_port_extend
SET HDl Options -unsigned_conversion_overflow on
SET HDl Options -v_to_vd on
SET HDl Options -VERILOG_INCLUDE_DIR sep:src
DELete SEarch Path -all -design -golden
ADD SEarch Path ../rtl -design -golden
REAd DEsign -define SYNTHESIS -merge bbox -golden -lastmod -noelab -verilog2k ../rtl/baud_rate_gen.v ../rtl/uart_tx.v\
   ../rtl/uart_rx.v ../rtl/apb_uart.v ../rtl/spi2apb.v ../rtl/top_spi2apb_uart.v
ELAborate DEsign -golden -root top_spi2apb_uart -rootonly
REAd DEsign -verilog95 -revised -lastmod -noelab fv/top_spi2apb_uart/fv_map.v.gz
ELAborate DEsign -revised -root top_spi2apb_uart
UNIQuify -all -nolib -golden
REPort DEsign Data
REPort BLack Box
SET FLatten Model -seq_constant
SET FLatten Model -seq_constant_x_to 0
SET FLatten Model -nodff_to_dlat_zero
SET FLatten Model -nodff_to_dlat_feedback
SET FLatten Model -hier_seq_merge
SET FLatten Model -balanced_modeling
CHEck VErification Information
SET ANalyze Option -auto -report_map
WRIte HIer_compare Dofile hier_tmp3.lec.do -verbose -noexact_pin_match -constraint -usage -replace -balanced_extraction\
   -input_output_pin_equivalence -prepend_string "report_design_data; report_unmapped_points -summary; report_unmapped_points -notmapped; analyze_datapath -module -verbose; eval analyze_datapath -flowgraph -verbose"
RUN HIer_compare hier_tmp3.lec.do -dynamic_hierarchy
REPort HIer_compare Result -dynamicflattened
REPort VErification -hier -verbose
SET SYstem Mode lec
WRIte COmpared Points noneq.compared_points.top_spi2apb_uart.rtl.fv_map.tcl -class noneq -tclmode -replace
ANAlyze NOnequivalent -source_diagnosis
REPort NOnequivalent Analysis
REPort TEst Vector -noneq
SET SYstem Mode setup
WRIte VErification Information
REPort VErification Information
REPort IMplementation Information
SET SYstem Mode lec
ANAlyze RESults -logfiles ../equivalence_checking/reports/lec_layout_genus.log
EXIt -f
