onerror {quit -code 1}
onbreak {quit -code 1}
do run.do
if {[catch {exec python ../assembler.py processor_test.asm --mem work/processor_test.mem} result]} {
    puts stderr $result
    quit -code 1
}
vsim -onfinish exit work.tb_processor
set BreakOnAssertion 2
run -all
quit -code 0
