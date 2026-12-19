# Run from ModelSim after compiling the processor and its dependencies.
# Place extreme_stress_test.mem in the current working directory.
if {![file exists test/test.mem]} {error "Missing extreme_stress_test.mem"}
vsim -voptargs=+acc -gINIT_FILE=test/test.mem work.processor_top
set top sim:/processor_top
add wave -radix binary $top/clk $top/rst_n $top/intr_in
add wave -radix hexadecimal $top/in_port $top/out_port $top/if_pc
add wave -radix binary $top/ccr_reg_out
# Discover register file and stack pointer signals without assuming their names.
catch {add wave -radix hexadecimal $top/u_reg_file/*}
catch {add wave -radix hexadecimal $top/u_stage_mem/*sp*}
force -freeze $top/clk 0 0ns, 1 5ns -repeat 10ns
force -freeze $top/rst_n 0 0ns, 1 30ns
force -freeze $top/intr_in 0
force -freeze $top/in_port 16#00000000
run 2 ms
wave zoom full
set actual [examine -radix unsigned $top/out_port]
if {[string is integer -strict $actual] && $actual == 8720000} {
    echo "PASS: OUT = 00850E80"
} else {
    echo "FAIL: expected OUT = 00850E80; actual = [examine -radix hexadecimal $top/out_port]"
}
