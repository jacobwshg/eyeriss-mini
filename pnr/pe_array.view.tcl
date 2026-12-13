# Version:1.0 MMMC View Definition File
# Do Not Remove Above Line

set LIB_DIR "/vol/ece303/genus_tutorial/"
set SDC_DIR "./"

create_rc_corner \
	-name "rc" \
	-preRoute_res		{ 1.0 } \
	-preRoute_cap		{ 1.0 } \
	-preRoute_clkres	{ 0.0 } \
	-preRoute_clkcap	{ 0.0 } \
	-postRoute_res		{ 1.0 } \
	-postRoute_cap 		{ 1.0 } \
	-postRoute_xcap 	{ 1.0 } \
	-postRoute_clkres 	{ 0.0 } \
	-postRoute_clkcap 	{ 0.0 }

create_op_cond \
	-name "opcond" \
	-library_file $LIB_DIR/NangateOpenCellLibrary_typical.lib \
	-P { 10.0 } \
	-V { 10.0 } \
	-T { 10.0 }

create_library_set \
	-name "lib" \
	-timing $LIB_DIR/NangateOpenCellLibrary_typical.lib

create_constraint_mode \
	-name "sdc" \
	-sdc_files "$SDC_DIR/pe_array_post_syn.sdc"

create_delay_corner \
	-name "delay_default" \
	-library_set	"lib" \
	-rc_corner		"rc" 

create_analysis_view \
	-name "view_default" \
	-constraint_mode	"sdc" \
	-delay_corner 		"delay_default"

set_analysis_view \
	-setup	[ list "view_default" ] \
	-hold	[ list "view_default" ]

