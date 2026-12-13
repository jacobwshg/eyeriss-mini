
set RTL_DIR "../../rtl/"
set LIB_DIR "/vol/ece303/genus_tutorial/"
set DESIGN  "pe_array"

set_db library     $LIB_DIR/NangateOpenCellLibrary_typical.lib
set_db lef_library $LIB_DIR/NangateOpenCellLibrary.lef

## Clkgating
set_db / .lp_insert_clock_gating true
# not recognized?
#set_db  .lp_clock_gating_min_flops 3

read_hdl -sv [ list \
	$RTL_DIR/ram.sv $RTL_DIR/skidbuf.sv \
	$RTL_DIR/pe/spad.sv $RTL_DIR/pe/pe_core.sv $RTL_DIR/pe/pe_ctrl.sv \
	$RTL_DIR/pe/pe.sv \
	$RTL_DIR/pe_array_row.sv \
	$RTL_DIR/pe_array.sv \
]

elab $DESIGN

current_design $DESIGN

read_sdc ./pe_array.sdc

## Retiming 
set_db [ get_db designs $DESIGN ] .retime true

write_db -all_root_attributes ./db/post_pre_syn.db

