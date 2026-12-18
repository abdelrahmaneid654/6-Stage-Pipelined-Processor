set mem_file my_test.mem

if {![file exists $mem_file]} {
    error "MEM file not found: $mem_file"
}

catch {quit -sim}

vsim -voptargs=+acc -gINIT_FILE=$mem_file work.processor_top

set top sim:/processor_top

# Waveform
view wave
catch {delete wave *}

foreach sig {
    clk
    rst_n
    intr_in
    in_port
    out_port
    pc
    fetched_pc
    ram_addr
    ram_q
    instr
    id_valid
    id
    ex1
    ex2
    mem
    wb
    rf_we
    wb_result
    ccr
    halted
} {
    catch {add wave -radix hex $top/$sig}
}

# Registers and flags
add wave -radix hex $top/registers/*
catch {add wave -radix hex $top/flags/*}

# Clock
force -freeze $top/clk 0 0ns, 1 5ns -repeat 10ns

# Reset
force -freeze $top/rst_n 0

# Disable hardware interrupt
force -freeze $top/intr_in 0

# First input
force -freeze $top/in_port 16#00000006

run 20ns

force -freeze $top/rst_n 1

# Handle IN instructions
set seen1 0
set seen2 0

for {set i 0} {$i < 500 && !$seen2} {incr i} {

    run 1ns

    set instruction [string toupper [string trim [examine -radix hex $top/instr]]]

    set valid [string trim [examine -radix binary $top/decode/issue]]

    if {$valid eq "1"} {

        # IN R1
        if {$instruction eq "18800000"} {

            force -freeze $top/in_port 16#00000006
            set seen1 1

        # IN R2
        } elseif {$instruction eq "19000000"} {

            force -freeze $top/in_port 16#00000020
            set seen2 1
        }
    }

    run 9ns
}

if {!$seen1 || !$seen2} {
    puts "WARNING: Both IN instructions were not observed."
}

# Complete program execution
run 5000ns

# Check output
set actual [string toupper [string trim [examine -radix hex $top/out_port]]]

puts "Expected OUT: 001E0000"
puts "Actual OUT:   $actual"

if {[string trimleft $actual 0] eq "1E0000" && $seen1 && $seen2} {
    puts "PASS"
} else {
    puts "FAIL: check the waveforms."
}

wave zoom full