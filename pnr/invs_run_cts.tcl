
set_ccopt_property update_io_latency false

set_ccopt_property post_conditioning_enable_routing_eco 1

set_ccopt_property -cts_def_lock_clock_sinks_after_routing true

setOptMode -unfixClkInstForOpt false

create_ccopt_clock_tree_spec \
	-file clk_gen.ccopt

ccopt_design


