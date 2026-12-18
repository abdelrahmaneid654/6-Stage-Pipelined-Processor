# Shared setup for run_case.do and run_all.do. Run from sim/.
set spec_cases {
    all_instructions alu_flags forwarding load_use structural two_word hold swap
    branches memory_stack call_ret hardware_irq software_irq rti_flags hlt_reset
}

proc spec_compile {} {
    source run.do
    vcom -2008 tb_spec.vhd
}

proc spec_wave {} {
    set top /tb_spec/dut
    log /tb_spec/done /tb_spec/passed
    add wave -divider Architecture
    add wave -radix binary ${top}/clk ${top}/rst_n ${top}/intr_in ${top}/ccr
    add wave -radix hexadecimal ${top}/pc ${top}/memory_stage/sp_value
    add wave -radix hexadecimal ${top}/in_port ${top}/out_port
    for {set i 0} {$i < 8} {incr i} {
        add wave -label R$i -radix hexadecimal [format {%s/registers/regs(%d)} $top $i]
    }
    add wave -divider RAM
    add wave -radix hexadecimal ${top}/ram_addr ${top}/ram_d ${top}/ram_q
    add wave ${top}/ram_re ${top}/ram_we ${top}/mem_busy
    add wave -divider Pipeline
    add wave ${top}/fetched_valid ${top}/hold_valid ${top}/hold_en ${top}/hold_flush
    add wave -radix hexadecimal ${top}/hold_pc ${top}/hold_instr
    add wave ${top}/fetch_instr ${top}/fetch_immediate ${top}/hazard/load_use
    add wave ${top}/hazard/id_valid ${top}/hazard/ex1_valid ${top}/hazard/ex2_valid ${top}/hazard/mem_valid ${top}/hazard/wb_valid
    add wave ${top}/branch_taken ${top}/return_wb ${top}/halted
    add wave -divider Interrupt
    add wave ${top}/interrupts/state ${top}/stop_fetch ${top}/int_save_pc
    add wave ${top}/intr_vector_read ${top}/intr_load_pc ${top}/rti_complete
}

proc spec_run_case {name} {
    set source "tests/$name.asm"
    if {$name eq "all_instructions"} {
        set source processor_test.asm
    }
    file mkdir work/spec
    set image "work/spec/$name.mem"
    if {[catch {exec python ../assembler.py $source --mem $image} output]} {
        return [list "NOT RUN" "assembly failed: $output"]
    }
    if {[catch {
        vsim -voptargs=+acc -wlf "work/spec/$name.wlf" -gTEST_NAME=$name -gINIT_FILE=$image work.tb_spec
        set ::BreakOnAssertion 4
        spec_wave
        run 4 us
        set done [examine -radix symbolic /tb_spec/done]
        set passed [examine -radix symbolic /tb_spec/passed]
    } problem]} {
        return [list "FAIL" $problem]
    }
    if {![string equal -nocase $done true]} {
        return [list "FAIL" "simulation timeout"]
    }
    if {![string equal -nocase $passed true]} {
        return [list "FAIL" "VHDL assertion failed"]
    }
    return [list "PASS" ""]
}
