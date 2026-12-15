# ####################################################################

#  Created by Genus(TM) Synthesis Solution 21.19-s055_1 on Tue Dec 15 14:18:38 +07 2026

# ####################################################################

set sdc_version 2.0

set_units -capacitance 1000fF
set_units -time 1000ps

# Set the current design
current_design top_spi2apb_uart

create_clock -name "clk" -period 3.8 -waveform {0.0 1.9} [get_ports clk]
set_clock_transition 0.2 [get_clocks clk]
set_load -pin_load 0.02 [get_ports {uo_out[7]}]
set_load -pin_load 0.02 [get_ports {uo_out[6]}]
set_load -pin_load 0.02 [get_ports {uo_out[5]}]
set_load -pin_load 0.02 [get_ports {uo_out[4]}]
set_load -pin_load 0.02 [get_ports {uo_out[3]}]
set_load -pin_load 0.02 [get_ports {uo_out[2]}]
set_load -pin_load 0.02 [get_ports {uo_out[1]}]
set_load -pin_load 0.02 [get_ports {uo_out[0]}]
set_load -pin_load 0.02 [get_ports {uio_out[7]}]
set_load -pin_load 0.02 [get_ports {uio_out[6]}]
set_load -pin_load 0.02 [get_ports {uio_out[5]}]
set_load -pin_load 0.02 [get_ports {uio_out[4]}]
set_load -pin_load 0.02 [get_ports {uio_out[3]}]
set_load -pin_load 0.02 [get_ports {uio_out[2]}]
set_load -pin_load 0.02 [get_ports {uio_out[1]}]
set_load -pin_load 0.02 [get_ports {uio_out[0]}]
set_load -pin_load 0.02 [get_ports {uio_oe[7]}]
set_load -pin_load 0.02 [get_ports {uio_oe[6]}]
set_load -pin_load 0.02 [get_ports {uio_oe[5]}]
set_load -pin_load 0.02 [get_ports {uio_oe[4]}]
set_load -pin_load 0.02 [get_ports {uio_oe[3]}]
set_load -pin_load 0.02 [get_ports {uio_oe[2]}]
set_load -pin_load 0.02 [get_ports {uio_oe[1]}]
set_load -pin_load 0.02 [get_ports {uio_oe[0]}]
set_false_path -from [get_ports rst_n]
group_path -weight 1.000000 -name cg_enable_group_clk -through [list \
  [get_pins u_apb_uart_u_baud_RC_CG_HIER_INST12/enable]  \
  [get_pins u_apb_uart_u_baud_RC_CG_HIER_INST13/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST14/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST15/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST16/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST17/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST18/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST19/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST20/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST21/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST22/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST23/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST24/enable]  \
  [get_pins RC_CG_HIER_INST1/enable]  \
  [get_pins RC_CG_HIER_INST2/enable]  \
  [get_pins RC_CG_HIER_INST3/enable]  \
  [get_pins RC_CG_HIER_INST5/enable]  \
  [get_pins RC_CG_HIER_INST6/enable]  \
  [get_pins RC_CG_HIER_INST8/enable]  \
  [get_pins RC_CG_HIER_INST9/enable]  \
  [get_pins RC_CG_HIER_INST10/enable]  \
  [get_pins RC_CG_HIER_INST11/enable]  \
  [get_pins RC_CG_HIER_INST1/enable]  \
  [get_pins RC_CG_HIER_INST2/enable]  \
  [get_pins RC_CG_HIER_INST3/enable]  \
  [get_pins RC_CG_HIER_INST5/enable]  \
  [get_pins RC_CG_HIER_INST6/enable]  \
  [get_pins RC_CG_HIER_INST8/enable]  \
  [get_pins RC_CG_HIER_INST9/enable]  \
  [get_pins RC_CG_HIER_INST10/enable]  \
  [get_pins RC_CG_HIER_INST11/enable]  \
  [get_pins u_apb_uart_u_baud_RC_CG_HIER_INST12/enable]  \
  [get_pins u_apb_uart_u_baud_RC_CG_HIER_INST13/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST14/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST15/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST16/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST17/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST18/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST19/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST20/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST21/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST22/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST23/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST24/enable]  \
  [get_pins RC_CG_HIER_INST1/enable]  \
  [get_pins RC_CG_HIER_INST2/enable]  \
  [get_pins RC_CG_HIER_INST3/enable]  \
  [get_pins RC_CG_HIER_INST5/enable]  \
  [get_pins RC_CG_HIER_INST6/enable]  \
  [get_pins RC_CG_HIER_INST8/enable]  \
  [get_pins RC_CG_HIER_INST9/enable]  \
  [get_pins RC_CG_HIER_INST10/enable]  \
  [get_pins RC_CG_HIER_INST11/enable]  \
  [get_pins u_apb_uart_u_baud_RC_CG_HIER_INST12/enable]  \
  [get_pins u_apb_uart_u_baud_RC_CG_HIER_INST13/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST14/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST15/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST16/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST17/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST18/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST19/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST20/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST21/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST22/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST23/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST24/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST/enable]  \
  [get_pins RC_CG_HIER_INST1/enable]  \
  [get_pins RC_CG_HIER_INST2/enable]  \
  [get_pins RC_CG_HIER_INST3/enable]  \
  [get_pins RC_CG_HIER_INST5/enable]  \
  [get_pins RC_CG_HIER_INST6/enable]  \
  [get_pins RC_CG_HIER_INST8/enable]  \
  [get_pins RC_CG_HIER_INST9/enable]  \
  [get_pins RC_CG_HIER_INST10/enable]  \
  [get_pins RC_CG_HIER_INST11/enable]  \
  [get_pins u_apb_uart_u_baud_RC_CG_HIER_INST12/enable]  \
  [get_pins u_apb_uart_u_baud_RC_CG_HIER_INST13/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST14/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST15/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST16/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST17/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST18/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST19/enable]  \
  [get_pins u_apb_uart_u_rx_RC_CG_HIER_INST20/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST21/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST22/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST23/enable]  \
  [get_pins u_apb_uart_u_tx_RC_CG_HIER_INST24/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST/enable] ]
set_clock_gating_check -setup 0.0 
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {ui_in[7]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {ui_in[6]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {ui_in[5]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {ui_in[4]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {ui_in[3]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {ui_in[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {ui_in[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {ui_in[0]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_in[7]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_in[6]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_in[5]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_in[4]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_in[3]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_in[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_in[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_in[0]}]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports ena]
set_input_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports rst_n]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {ui_in[7]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {ui_in[6]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {ui_in[5]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {ui_in[4]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {ui_in[3]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {ui_in[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {ui_in[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {ui_in[0]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_in[7]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_in[6]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_in[5]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_in[4]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_in[3]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_in[2]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_in[1]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_in[0]}]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports ena]
set_input_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports rst_n]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uo_out[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uo_out[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uo_out[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uo_out[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uo_out[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uo_out[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uo_out[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uo_out[0]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_out[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_out[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_out[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_out[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_out[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_out[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_out[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_out[0]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_oe[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_oe[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_oe[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_oe[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_oe[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_oe[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_oe[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -max 0.57 [get_ports {uio_oe[0]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uo_out[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uo_out[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uo_out[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uo_out[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uo_out[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uo_out[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uo_out[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uo_out[0]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_out[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_out[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_out[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_out[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_out[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_out[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_out[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_out[0]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_oe[7]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_oe[6]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_oe[5]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_oe[4]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_oe[3]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_oe[2]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_oe[1]}]
set_output_delay -clock [get_clocks clk] -add_delay -min 0.25 [get_ports {uio_oe[0]}]
set_max_fanout 16.000 [current_design]
set_max_transition 0.6 [current_design]
set_max_capacitance 0.2 [current_design]
set_input_transition 0.15 [get_ports {ui_in[7]}]
set_input_transition 0.15 [get_ports {ui_in[6]}]
set_input_transition 0.15 [get_ports {ui_in[5]}]
set_input_transition 0.15 [get_ports {ui_in[4]}]
set_input_transition 0.15 [get_ports {ui_in[3]}]
set_input_transition 0.15 [get_ports {ui_in[2]}]
set_input_transition 0.15 [get_ports {ui_in[1]}]
set_input_transition 0.15 [get_ports {ui_in[0]}]
set_input_transition 0.15 [get_ports {uio_in[7]}]
set_input_transition 0.15 [get_ports {uio_in[6]}]
set_input_transition 0.15 [get_ports {uio_in[5]}]
set_input_transition 0.15 [get_ports {uio_in[4]}]
set_input_transition 0.15 [get_ports {uio_in[3]}]
set_input_transition 0.15 [get_ports {uio_in[2]}]
set_input_transition 0.15 [get_ports {uio_in[1]}]
set_input_transition 0.15 [get_ports {uio_in[0]}]
set_input_transition 0.15 [get_ports ena]
set_input_transition 0.15 [get_ports rst_n]
set_wire_load_mode "enclosed"
set_dont_use true [get_lib_cells sky130_ss_1.62_125/DFFSX1]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/DLY1X1]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/DLY1X4]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/DLY2X4]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/DLY4X4]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/ICGX1]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/NOR4X2]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/SDFFRX1]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/SDFFRX4]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/SDFFSRX1]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/SDFFSRX4]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/SDFFSX1]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/SDFFSX4]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/SDFFX1]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/SDFFX4]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/TBUFX1]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/TBUFX4]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/TBUFX8]
set_dont_use true [get_lib_cells sky130_ss_1.62_125/XNOR2X1]
set_clock_uncertainty -setup 0.19 [get_clocks clk]
set_clock_uncertainty -hold 0.15 [get_clocks clk]
