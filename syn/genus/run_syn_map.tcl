
read_db ./db/post_syn_generic.db

syn_map

write_db -all_root_attributes ./db/post_syn_map.db

report_timing > ./rpt/timing_post_syn_map.rpt
report_area   > ./rpt/area_post_syn_map.rpt
report_power  > ./rpt/power_post_syn_map.rpt

exit


