
read_db ./db/post_syn_map.db

syn_opt

write_db -all_root_attributes ./db/post_syn_opt.db

report_timing > ./rpt/timing_post_syn_opt.rpt
report_area   > ./rpt/area_post_syn_opt.rpt
report_power  > ./rpt/power_post_syn_opt.rpt

write_hdl > pe_array_syn.v
write_sdc > pe_array_post_syn.sdc

