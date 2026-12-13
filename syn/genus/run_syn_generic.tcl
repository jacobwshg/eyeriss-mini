
read_db ./db/post_pre_syn.db

syn_generic

write_db -all_root_attributes ./db/post_syn_generic.db

report_timing > ./rpt/timing_post_syn_generic.rpt
report_area   > ./rpt/area_post_syn_generic.rpt
report_power  > ./rpt/power_post_syn_generic.rpt

