create_clock -name clk -period 4.5 -waveform {0.0 2.250} [get_ports clk]
set_clock_transition -rise 0.20 [get_clocks clk]
set_clock_transition -fall 0.20 [get_clocks clk]
set_clock_uncertainty -setup 0.225 [get_clocks clk]
set_clock_uncertainty -hold  0.15 [get_clocks clk]
set data_in [remove_from_collection [all_inputs] [get_ports clk]]
set_input_delay  -clock clk -max 0.675 $data_in
set_input_delay  -clock clk -min 0.25 $data_in
set_output_delay -clock clk -max 0.675 [all_outputs]
set_output_delay -clock clk -min 0.25 [all_outputs]
set_false_path -from [get_ports rst_n]
set_input_transition 0.15 $data_in
set_load 0.020 [all_outputs]
set_max_transition 0.60 [current_design]
set_max_fanout 16 [current_design]
set_max_capacitance 0.20 [current_design]
