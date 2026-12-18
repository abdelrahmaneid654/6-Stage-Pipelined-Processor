onerror {quit -code 1}
onbreak {quit -code 1}
do run.do
vcom -2008 tb_hazard_unit.vhd
vsim -onfinish exit work.tb_hazard_unit
set BreakOnAssertion 2
run -all
quit -code 0
