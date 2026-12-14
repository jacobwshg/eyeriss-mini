
deleteFiller -prefix FILLER

optDesign -postRoute
optDesign -postRoute -hold

addFiller \
	-cell { FILLCELL_X1 FILLCELL_X2 FILLCELL_X4 FILLCELL_X8 } \
	-prefix FILLER \
	-markFixed

verify_drc

ecoRoute

verify_drc

