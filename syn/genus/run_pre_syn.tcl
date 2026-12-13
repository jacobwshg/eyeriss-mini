
read_hdl -sv \
	../../rtl/ram.sv ../../rtl/skidbuf.sv \
	../../rtl/pe/spad.sv ../../rtl/pe/pe_core.sv ../../rtl/pe/pe_ctrl.sv \
	../../rtl/pe/pe.sv \
	../../rtl/pe_array_row.sv \
	../../rtl/pe_array.sv

set_db library     /vol/ece303/genus_tutorial/NangateOpenCellLibrary_typical.lib
set_db lef_library /vol/ece303/genus_tutorial/NangateOpenCellLibrary.lef

elab

current_design pe_array

read_sdc ./sdc/pe_array.sdc

write_db -all_root_attributes ./db/post_pre_syn.db

