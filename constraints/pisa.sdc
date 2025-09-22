create_clock -name CLK_50MHZ -period 20.0 [get_ports {CLK}]

# Set input delay assumptions (board-level, adjust if needed)
set_input_delay 2.0 -clock CLK_50MHZ [all_inputs]
set_output_delay 2.0 -clock CLK_50MHZ [all_outputs]

# Asynchronous reset; ignore timing from it
set_false_path -from [get_ports {RST}]

