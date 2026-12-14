
verify_drc -report pe_array.drc.rpt -limit 1000

verifyConnectivity -type all -error 1000 -warning 50

verifyProcessAntenna -reportfile pe_array.antenna.rpt -error 1000

