
set_time_unit -nanoseconds 1
set_load_unit -picofarads 1

create_clock -name clk -period 5.0 -waveform { 0.0 2.5 } [ get_ports clk ]

set_clock_uncertainty -setup 0.01 [ get_clocks clk ]
set_clock_uncertainty -hold  0.01 [ get_clocks clk ]

set_input_delay  -max  0.1 -clock clk [ all_inputs ]
set_input_delay  -min -0.1 -clock clk [ all_inputs ]
set_output_delay -max  0.1 -clock clk [ all_outputs ]
set_output_delay -min -0.1 -clock clk [ all_outputs ]

set_max_capacitance 10 [ all_inputs ]
set_load 0.050 [ all_outputs ]

set_max_transition 1.0 [ current_design ]

