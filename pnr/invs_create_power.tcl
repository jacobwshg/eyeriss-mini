
addRing \
	-nets { VSS VDD } \
	-type core_rings \
	-follow io \
	-layer {top metal7 bottom metal7 left metal6 right metal6} \
	-width {top 1 bottom 1 left 1 right 1} \
	-spacing {top 1 bottom 1 left 1 right 1} \
	-offset {top 0 bottom 0 left 0 right 0} \
	-center 0 \
	-extend_corner {} \
	-threshold 0 \
	-jog_distance 0 \
	-snap_wire_center_to_grid None

#addRing -nets {VSS VDD} -type core_rings -follow io -layer {top metal7 bottom metal7 left metal6 right metal6} -width {top 1 bottom 1 left 1 right 1} -spacing {top 1 bottom 1 left 1 right 1} -offset {top 0 bottom 0 left 0 right 0} -center 0 -extend_corner {} -threshold 0 -jog_distance 0 -snap_wire_center_to_grid None


addStripe \
	-block_ring_top_layer_limit metal7 \
	-max_same_layer_jog_length 1.6 \
	-padcore_ring_bottom_layer_limit metal3 \
	-set_to_set_distance 5 \
	-stacked_via_top_layer metal10 \
	-padcore_ring_top_layer_limit metal7 \
	-spacing 1 \
	-xleft_offset 1 \
	-merge_stripes_value 0.095 \
	-layer metal6 \
	-block_ring_bottom_layer_limit metal3 \
	-width 1 \
	-nets {VSS VDD } \
	-stacked_via_bottom_layer metal1

#addStripe -block_ring_top_layer_limit metal7 -max_same_layer_jog_length 1.6 -padcore_ring_bottom_layer_limit metal3 -set_to_set_distance 5 -stacked_via_top_layer metal10 -padcore_ring_top_layer_limit metal7 -spacing 1 -xleft_offset 1 -merge_stripes_value 0.095 -layer metal6 -block_ring_bottom_layer_limit metal3 -width 1 -nets {VSS VDD} -stacked_via_bottom_layer metal1

sroute \
	-connect { blockPin padPin padRing corePin floatingStripe } \
	-layerChangeRange { 1 10 } \
	-blockPinTarget {nearestRingStripe nearestTarget } \
	-padPinPortConnect { allPort oneGeom } \
	-checkAlignedSecondaryPin 1 \
	-blockPin useLef \
	-allowJogging 1 \
	-crossoverViaBottomLayer 1 \
	-allowLayerChange 1 \
	-targetViaTopLayer 10 \
	-crossoverViaTopLayer 10 \
	-targetViaBottomLayer 1 \
	-nets { VDD VSS }

# sroute -connect { blockPin padPin padRing corePin floatingStripe } -layerChangeRange { 1 10 } -blockPinTarget { nearestRingStripe nearestTarget } -padPinPortConnect { allPort oneGeom } -checkAlignedSecondaryPin 1 -blockPin useLef -allowJogging 1 -crossoverViaBottomLayer 1 -allowLayerChange 1 -targetViaTopLayer 10 -crossoverViaTopLayer 10 -targetViaBottomLayer 1 -nets { VDD VSS }

