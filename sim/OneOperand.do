# Run in ModelSim after compiling processor_top.
# Usage: do OneOperand.do
set mem_file OneOperand.mem
if {![file exists $mem_file]} {
    error "MEM file not found: $mem_file"
}

catch {quit -sim}
vsim -voptargs=+acc -gINIT_FILE=$mem_file work.processor_top
set top sim:/processor_top

view wave
catch {delete wave *}

foreach sig {clk rst_n intr_in in_port out_port pc instr ccr halted id ex1 ex2 mem wb rf_we wb_result} {
    catch {add wave -radix hex $top/$sig}
}
catch {add wave -radix hex -r $top/registers/*}
catch {add wave -radix hex $top/flags/*}

# Clock and reset.
force -freeze $top/clk 0 0ns, 1 5ns -repeat 10ns
force -freeze $top/rst_n 0
force -freeze $top/intr_in 0
force -freeze $top/in_port 16#0000000E
run 20ns
force -freeze $top/rst_n 1

set seen1 0
set seen2 0
set out1 0
set out2 0

for {set i 0} {$i < 500} {incr i} {
    run 1ns
    set instr [string toupper [string trim [examine -radix hex $top/instr]]]
    set valid [string trim [examine -radix binary $top/decode/issue]]

    if {$valid eq "1"} {
        if {$instr eq "18800000"} {
            # IN R1
            force -freeze $top/in_port 16#0000000E
            set seen1 1
        } elseif {$instr eq "19000000"} {
            # IN R2
            force -freeze $top/in_port 16#00000010
            set seen2 1
        }
    }

    run 9ns
    set actual [string toupper [string trim [examine -radix hex $top/out_port]]]

    if {!$out1 && [string trimleft $actual 0] eq "F"} {
        set out1 1
        puts "First OUT: $actual (expected 0000000F)"
    }
    if {$out1 && !$out2 && $actual eq "FFFFFFEA"} {
        set out2 1
        puts "Second OUT: $actual (expected FFFFFFEA)"
        break
    }
}

run 100ns
set actual [string toupper [string trim [examine -radix hex $top/out_port]]]
puts "Final OUT: $actual"
if {$seen1 && $seen2 && $out1 && $out2 && $actual eq "FFFFFFEA"} {
    puts "PASS"
} else {
    puts "FAIL: check IN, OUT and register waveforms."
}
wave zoom full
