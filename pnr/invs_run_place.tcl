
setEndCapMode -reset

setEndCapMode -boundary_tap false

setPlaceMode -reset

setPlaceMode \
	-congEffort 		auto \
	-timingDriven 		1 \
	-modulePlan 		1 \
	-clkGateAware 		1 \
	-powerDriven 		0 \
	-ignoreScan 		1 \
	-reorderScan 		1 \
	-ignoreSpare 		0 \
	-placeIOPins 		0 \
	-moduleAwareSpare 	0 \
	-preserveRouting 	0 \
	-rmAffectedRouting 	0 \
	-checkRoute 		0 \
	-swapEEQ 			0

setPlaceMode -fp false

placeDesign

