
saveNetlist \
	-phys \
	-includePowerGround pe_array_phy.v \
	-excludeLeafCell

saveNetlist pe_array_nophy.v \
	-excludeLeafCell

write_sdf pe_array.sdf

