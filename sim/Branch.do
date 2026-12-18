set mem_file Branch.mem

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
    instr
    ram_addr
    ram_q
    ccr
    halted
    branch_taken
    software_int
    software_flush
    intr_vector_read
    intr_load_pc
    int_save_pc
    rti_complete
    pipeline_empty
    id
    ex1
    ex2
    mem
    wb
    rf_we
    wb_result
} {
    catch {add wave -radix hex $top/$sig}
}

# Registers
catch {add wave -radix hex -r $top/registers/*}

# Flags
catch {add wave -radix hex $top/flags/*}

# Interrupt Unit
catch {add wave -radix hex $top/interrupts/*}

# Hazard Unit
catch {add wave -radix hex $top/hazard/*}

# Memory Stage
catch {add wave -radix hex $top/memory_stage/*}

# Clock
force -freeze $top/clk 0 0ns, 1 5ns -repeat 10ns

# Reset
force -freeze $top/rst_n 0

# Disable Hardware Interrupt
force -freeze $top/intr_in 0

# Initial Input
force -freeze $top/in_port 16#00000030

run 20ns

force -freeze $top/rst_n 1

# Expected IN instructions and values
set inputs {
    {18800000 00000030 R1}
    {19000000 00000050 R2}
    {19800000 00000100 R3}
    {1A000000 00000300 R4}
    {1B000000 0000FFFF R6}
    {1B800000 0000FFFF R7}
    {1B000000 00000400 R6}
}

set next_input 0
set outputs {}
set done 0

set last_output [string toupper [string trim \
    [examine -radix hex $top/out_port]]]

# Execute program
for {set i 0} {$i < 1000} {incr i} {

    run 1ns

    set instr [string toupper [string trim \
        [examine -radix hex $top/instr]]]

    set valid [string trim \
        [examine -radix binary $top/decode/issue]]

    # Handle IN instructions
    if {$valid eq "1" && $next_input < [llength $inputs]} {

        lassign [lindex $inputs $next_input] \
            expected_instr value reg

        if {$instr eq $expected_instr} {

            force -freeze $top/in_port 16#$value

            puts "IN $reg = $value"

            incr next_input
        }
    }

    run 9ns

    # Monitor output port
    set actual [string toupper [string trim \
        [examine -radix hex $top/out_port]]]

    if {$actual ne $last_output} {

        lappend outputs $actual

        puts "OUT = $actual"

        set last_output $actual
    }

    # Stop when HLT is reached
    if {[string trim \
        [examine -radix binary $top/halted]] eq "1"} {

        set done 1

        break
    }
}

# Allow pipeline to finish
run 100ns

set actual [string toupper [string trim \
    [examine -radix hex $top/out_port]]]

if {$actual ne $last_output} {
    lappend outputs $actual
    puts "OUT = $actual"
}

# Results
puts "===================================="
puts "Inputs observed: $next_input / 7"
puts "Expected OUT: 0000FFFF 00000080"
puts "Actual OUT:   $outputs"
puts "===================================="

puts "Expected Final Registers:"
puts "R0 = 00000000"
puts "R1 = 00000080"
puts "R2 = 00000050"
puts "R3 = 00000100"
puts "R4 = 00000300"
puts "R5 = 00000000"
puts "R6 = 00000401"
puts "R7 = 0000FFFF"

# Normalize output values
set normalized_outputs {}

foreach value $outputs {
    lappend normalized_outputs [string trimleft $value 0]
}

# Check test result
if {
    $done &&
    $next_input == 7 &&
    $normalized_outputs eq {FFFF 80}
} {
    puts "PASS"
} else {
    puts "FAIL"
}

if {!$done} {
    puts "WARNING: HLT not reached."
}

wave zoom full