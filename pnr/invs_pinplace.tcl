
editPin \
	-pin 			{clk rst i_*} \
	-side 			LEFT \
	-layer 			metal3 \
	-spreadType 	CENTER \
	-spacing 		0.5 \
	-use 			SIGNAL \
	-fixedPin 		1

editPin \
	-pin 			{o_*} \
	-side 			RIGHT \
	-layer 			metal3 \
	-spreadType 	CENTER \
	-spacing 		0.5 \
	-use 			SIGNAL \
	-fixedPin 		1

editPin \
	-pin 			VDD \
	-side 			TOP \
	-layer 			metal4 \
	-spreadType 	CENTER \
	-use 			POWER \
	-fixedPin 		1

editPin \
	-pin 			VSS \
	-side 			BOTTOM \
	-layer 			metal4 \
	-spreadType 	CENTER \
	-use 			GROUND \
	-fixedPin 

