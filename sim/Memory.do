set mem_file Memory.mem
if {![file exists $mem_file]} {
    error "MEM file not found: $mem_file"
}

catch {quit -sim}
vsim -voptargs=+acc -gINIT_FILE=$mem_file work.processor_top
set top sim:/processor_top

view wave
catch {delete wave *}

foreach sig {clk rst_n intr_in in_port out_port pc instr ram_addr ram_q ram_d ram_we ram_re ccr halted id ex1 ex2 mem wb rf_we wb_result} {
    catch {add wave -radix hex $top/$sig}
}
catch {add wave -radix hex -r $top/registers/*}
catch {add wave -radix hex $top/memory_stage/*}
catch {add wave -radix hex $top/hazard/*}

force -freeze $top/clk 0 0ns, 1 5ns -repeat 10ns
force -freeze $top/rst_n 0
force -freeze $top/intr_in 0
force -freeze $top/in_port 16#0010FE19

run 20ns
force -freeze $top/rst_n 1

# Expected input instructions and values.
set inputs {
    {19000000 0010FE19 R2}
    {19800000 0021FFFF R3}
    {1A000000 00E5F320 R4}
    {18000000 00000600 R0}
}

set next_input 0
set done 0
set regs [lrepeat 8 00000000]
array set stores {}

for {set i 0} {$i < 1000} {incr i} {
    run 1ns
    set instr [string toupper [string trim [examine -radix hex $top/instr]]]
    set valid [string trim [examine -radix binary $top/decode/issue]]

    if {$valid eq "1" && $next_input < [llength $inputs]} {
        lassign [lindex $inputs $next_input] expected value reg
        if {$instr eq $expected} {
            force -freeze $top/in_port 16#$value
            puts "IN $reg = $value"
            incr next_input
        }
    }

    # Monitor register-file writes before the rising clock edge.
    if {[string trim [examine -radix binary $top/rf_we]] eq "1"} {
        set dst [string trim [examine -radix unsigned $top/registers/write_addr]]
        set data [string toupper [string trim [examine -radix hex $top/wb_result]]]
        if {[string is integer -strict $dst] && $dst >= 0 && $dst <= 7} {
            lset regs $dst $data
        }
    }

    # Monitor RAM writes before the rising clock edge.
    if {[string trim [examine -radix binary $top/ram_we]] eq "1"} {
        set addr [string trimleft [string toupper [string trim [examine -radix hex $top/ram_addr]]] 0]
        set data [string toupper [string trim [examine -radix hex $top/ram_d]]]
        set stores($addr) $data
        puts "RAM $addr = $data"
    }

    run 9ns

    # Keep monitoring for ten additional cycles after HLT.
    if {[string trim [examine -radix binary $top/halted]] eq "1"} {
        incr done
        if {$done >= 10} {break}
    }
}

set expected_regs {00000600 0010FE19 000007F5 0010FE19 000007F5 000007F5 00000000 00000000}
set pass [expr {$done >= 10 && $next_input == 4}]

puts "Final registers (from writeback trace, assuming reset to zero):"
for {set r 0} {$r < 8} {incr r} {
    set actual [lindex $regs $r]
    set expected [lindex $expected_regs $r]
    puts "R$r = $actual (expected $expected)"
    if {[string trimleft $actual 0] ne [string trimleft $expected 0]} {
        set pass 0
    }
}

foreach {addr expected} {FFF 000007F5 FFE 0010FE19 650 000007F5 651 0010FE19 7F5 000007F5} {
    if {![info exists stores($addr)]} {
        puts "RAM $addr: no write observed"
        set pass 0
    } else {
        puts "RAM $addr = $stores($addr) (expected $expected)"
        if {[string trimleft $stores($addr) 0] ne [string trimleft $expected 0]} {set pass 0}
    }
}

if {$pass} {
    puts "PASS: input, register-write and RAM-write traces match."
} else {
    puts "FAIL: check the waveforms."
}
wave zoom full
