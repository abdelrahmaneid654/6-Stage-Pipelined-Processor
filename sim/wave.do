# Run from sim/ in the ModelSim GUI. The first 2 us show the baseline program.
do run.do
exec python ../assembler.py processor_test.asm --mem work/processor_test.mem
vsim -voptargs=+acc work.tb_processor
set top /tb_processor/dut
add wave -radix binary ${top}/clk ${top}/rst_n ${top}/intr_in
add wave -radix hexadecimal ${top}/pc ${top}/memory_stage/sp_value
add wave -radix binary ${top}/ccr
for {set i 0} {$i < 8} {incr i} {
    add wave -label R$i -radix hexadecimal [format {%s/registers/regs(%d)} $top $i]
}
add wave -radix hexadecimal ${top}/in_port ${top}/out_port
run 2 us
wave zoom full
