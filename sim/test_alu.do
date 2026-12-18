onerror {quit -code 1}
onbreak {quit -code 1}
if {![file exists work/_info]} {vlib work}
vcom -2008 ../rtl/pkg_cpu.vhd ../rtl/alu1.vhd tb_alu1.vhd
vsim -onfinish exit work.tb_alu1
set BreakOnAssertion 2
run -all
quit -code 0
