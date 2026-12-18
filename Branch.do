# ============================================================
# Processor Project - QuestaSim DO File (Compile + Run)
# Program: INT0/INT1 + Jumps + Forwarding + CALL/RET + Load-Use
# ============================================================

quit -sim

set proj_dir "E:/CMP29/Year 2/Projects/Processor_Project"
set mem_file "test/my_test.mem"
set run_time "1us"
set int_pc   ""

cd $proj_dir

# ============================================================
# 1. Clean Work Library
# ============================================================

catch {vdel -lib work -all}

vlib work
vmap work work

# ============================================================
# 2. Compile Package FIRST
# ============================================================

vcom -work work -2008 -explicit rtl/pkg_cpu.vhd

# ============================================================
# 3. Compile Basic Components
# ============================================================

vcom -work work -2008 -explicit rtl/alu1.vhd
vcom -work work -2008 -explicit rtl/alu2.vhd
vcom -work work -2008 -explicit rtl/flag_reg.vhd
vcom -work work -2008 -explicit rtl/forwarding_unit.vhd
vcom -work work -2008 -explicit rtl/hazard_unit.vhd
vcom -work work -2008 -explicit rtl/pc_unit.vhd
vcom -work work -2008 -explicit rtl/ram_m10k.vhd
vcom -work work -2008 -explicit rtl/reg_file.vhd
vcom -work work -2008 -explicit rtl/sign_extend.vhd
vcom -work work -2008 -explicit rtl/sp_unit.vhd

# ============================================================
# 4. Compile Control Unit
# ============================================================

vcom -work work -2008 -explicit rtl/control_unit.vhd

# ============================================================
# 5. Compile Pipeline Registers
# ============================================================

vcom -work work -2008 -explicit rtl/reg_ex1_ex2.vhd
vcom -work work -2008 -explicit rtl/reg_ex2_mem.vhd
vcom -work work -2008 -explicit rtl/reg_hold.vhd
vcom -work work -2008 -explicit rtl/reg_id_ex1.vhd
vcom -work work -2008 -explicit rtl/reg_mem_wb.vhd

# ============================================================
# 6. Compile Pipeline Stages
# ============================================================

vcom -work work -2008 -explicit rtl/stage_ex1.vhd
vcom -work work -2008 -explicit rtl/stage_ex2.vhd
vcom -work work -2008 -explicit rtl/stage_id.vhd
vcom -work work -2008 -explicit rtl/stage_mem.vhd
vcom -work work -2008 -explicit rtl/stage_wb.vhd

# ============================================================
# 7. Compile TOP LAST
# ============================================================

vcom -work work -2008 -explicit rtl/processor_top.vhd

# ============================================================
# 8. Start Simulation
# ============================================================

vsim -voptargs=+acc -gINIT_FILE=$mem_file work.processor_top

view wave
catch {delete wave *}

# ============================================================
# 9. Wave Configuration
# ============================================================

add wave -divider "Clock & Control"
add wave sim:/processor_top/clk sim:/processor_top/rst_n sim:/processor_top/intr_in
add wave -radix hex sim:/processor_top/if_pc sim:/processor_top/in_port sim:/processor_top/out_port
add wave -radix hex sim:/processor_top/id_pc_src_int sim:/processor_top/u_stage_id/u_control_unit/state_reg sim:/processor_top/u_stage_mem/final_mem_addr_sel

add wave -divider "Registers (RegFile)"
add wave -radix hex sim:/processor_top/u_reg_file/regs
add wave -radix hex sim:/processor_top/rf_raddr1 sim:/processor_top/rf_raddr2 sim:/processor_top/rf_rdata1 sim:/processor_top/rf_rdata2
add wave -radix hex sim:/processor_top/wb_rf_we sim:/processor_top/wb_rf_waddr sim:/processor_top/wb_rf_wdata

add wave -divider "RAM (M10K Interface)"
add wave -radix hex sim:/processor_top/ram_we sim:/processor_top/ram_addr sim:/processor_top/ram_wdata sim:/processor_top/ram_data_out

add wave -divider "Stage 1: IF (pc_unit)"
add wave -radix hex sim:/processor_top/if_pc sim:/processor_top/if_pc_plus1
add wave -radix hex sim:/processor_top/u_pc_unit/*

add wave -divider "IF/ID Hold Register"
add wave -radix hex sim:/processor_top/u_reg_hold/*

add wave -divider "Stage 2: ID"
add wave -radix hex -r sim:/processor_top/u_stage_id/*

add wave -divider "ID/EX1 Pipeline Register"
add wave -radix hex sim:/processor_top/u_reg_id_ex1/*

add wave -divider "Stage 3: EX1"
add wave -radix hex -r sim:/processor_top/u_stage_ex1/*

add wave -divider "Flag Register (CCR: C-N-Z)"
add wave -radix binary sim:/processor_top/u_flag_reg/* sim:/processor_top/flag_clear_vec

add wave -divider "EX1/EX2 Pipeline Register"
add wave -radix hex sim:/processor_top/u_reg_ex1_ex2/*

add wave -divider "Stage 4: EX2"
add wave -radix hex -r sim:/processor_top/u_stage_ex2/*

add wave -divider "EX2/MEM Pipeline Register"
add wave -radix hex sim:/processor_top/u_reg_ex2_mem/*

add wave -divider "Stage 5: MEM"
add wave -radix hex -r sim:/processor_top/u_stage_mem/*

add wave -divider "MEM/WB Pipeline Register"
add wave -radix hex sim:/processor_top/u_reg_mem_wb/*

add wave -divider "Stage 6: WB"
add wave -radix hex -r sim:/processor_top/u_stage_wb/*

add wave -divider "Forwarding Unit"
add wave -radix hex sim:/processor_top/u_forwarding_unit/*

add wave -divider "Hazard Unit"
add wave -radix hex sim:/processor_top/u_hazard_unit/*

# ============================================================
# 10. Clock, Reset, IN Port Injection & OUT Port Monitor
#     - IN R1 @ 0x200 (512) -> 0x30   (مضبوطة قبل فك الـ reset)
#     - IN R2 @ 0x201 (513) -> 0x50   (عند if_pc = 514 / 0x202)
#     - IN R3 @ 0x202 (514) -> 0x100  (عند if_pc = 515 / 0x203)
#     - IN R4 @ 0x203 (515) -> 0x300  (عند if_pc = 516 / 0x204)
#     - IN R6 @ 0x204 (516) -> 0xFFFF (عند if_pc = 517 / 0x205)
#     - IN R7 @ 0x205 (517) -> 0xFFFF (موجودة أصلاً)
#     - IN R6 @ 0x054 (84)  -> 0x400  (عند if_pc = 85  / 0x055)
# ============================================================

force -freeze sim:/processor_top/clk 0 0ns, 1 5ns -repeat 10ns
force -freeze sim:/processor_top/rst_n 0
force -freeze sim:/processor_top/intr_in 0
force -freeze sim:/processor_top/in_port 16#00000030

run 20ns

force -freeze sim:/processor_top/rst_n 1

set sw_514 0
set sw_515 0
set sw_516 0
set sw_517 0
set sw_85  0
set last_out [string trim [examine -radix hex sim:/processor_top/out_port]]

puts "=== RESET, IN & OUT TRACE ==="
for {set c 0} {$c < 250} {incr c} {
    set cur_pc  [string trim [examine -radix unsigned sim:/processor_top/if_pc]]
    set cur_st  [string trim [examine sim:/processor_top/u_stage_id/u_control_unit/state_reg]]
    set cur_ps  [string trim [examine sim:/processor_top/id_pc_src_int]]
    set cur_out [string trim [examine -radix hex sim:/processor_top/out_port]]

    if {$c < 8} {
        puts "t=$::now | if_pc=$cur_pc | state=$cur_st | pc_src_int=$cur_ps"
    }

    if {[string is integer -strict $cur_pc]} {
        if {!$sw_514 && $cur_pc == 514} {
            force -freeze sim:/processor_top/in_port 16#00000050
            puts "=== IN_PORT -> 0x0050 (R2) at if_pc=$cur_pc (0x202, t=$::now) ==="
            set sw_514 1
        } elseif {!$sw_515 && $cur_pc == 515} {
            force -freeze sim:/processor_top/in_port 16#00000100
            puts "=== IN_PORT -> 0x0100 (R3) at if_pc=$cur_pc (0x203, t=$::now) ==="
            set sw_515 1
        } elseif {!$sw_516 && $cur_pc == 516} {
            force -freeze sim:/processor_top/in_port 16#00000300
            puts "=== IN_PORT -> 0x0300 (R4) at if_pc=$cur_pc (0x204, t=$::now) ==="
            set sw_516 1
        } elseif {!$sw_517 && $cur_pc == 517} {
            force -freeze sim:/processor_top/in_port 16#0000FFFF
            puts "=== IN_PORT -> 0xFFFF (R6/R7) at if_pc=$cur_pc (0x205, t=$::now) ==="
            set sw_517 1
        } elseif {!$sw_85 && $cur_pc == 85} {
            force -freeze sim:/processor_top/in_port 16#00000400
            puts "=== IN_PORT -> 0x0400 (R6) at if_pc=$cur_pc (0x055, t=$::now) ==="
            set sw_85 1
        }
    }

    if {$cur_out ne $last_out} {
        puts "=== OUT_PORT -> $cur_out at t=$::now (if_pc=$cur_pc) ==="
        set last_out $cur_out
    }

    run 10ns
}

if {!$sw_514 || !$sw_515 || !$sw_516 || !$sw_517 || !$sw_85} {
    puts "WARNING: Missing switch! 514=$sw_514 515=$sw_515 516=$sw_516 517=$sw_517 85=$sw_85"
}

# ============================================================
# 11. Hardware Interrupt (Optional - unused in this test)
# ============================================================

if {$int_pc ne ""} {
    set hit 0
    for {set c 0} {$c < 500} {incr c} {
        set cur_pc [string trim [examine -radix unsigned sim:/processor_top/if_pc]]
        if {[string is integer -strict $cur_pc] && $cur_pc == $int_pc} {
            puts "=== HW INTR PULSE at if_pc=$cur_pc (t=$::now) ==="
            force -freeze sim:/processor_top/intr_in 1
            run 10ns
            force -freeze sim:/processor_top/intr_in 0
            set hit 1
            break
        }
        run 10ns
    }
    if {!$hit} {
        puts "WARNING: if_pc never hit $int_pc within 500 cycles!"
    }
}

# ============================================================
# 12. Run Simulation
# ============================================================

run $run_time

wave zoom full

# ============================================================
# 13. Final Results
# ============================================================

puts "=== FINISHED: $mem_file (run $run_time) ==="
puts "regs (hex)      = [examine -radix hex      sim:/processor_top/u_reg_file/regs]"
puts "regs (signed)   = [examine -radix decimal  sim:/processor_top/u_reg_file/regs]"
puts "if_pc (dec)     = [examine -radix unsigned sim:/processor_top/if_pc]"
puts "if_pc (hex)     = [examine -radix hex      sim:/processor_top/if_pc]"
puts "out_port (hex)  = [examine -radix hex      sim:/processor_top/out_port]"
puts "ccr (C-N-Z)     = [examine -radix binary   sim:/processor_top/u_flag_reg/ccr]"
puts "sp_reg          = [examine -radix hex      sim:/processor_top/u_stage_mem/sp/sp_reg]"
puts "M\[FFF\]          = [examine -radix hex      {sim:/processor_top/u_ram/ram1(4095)}]"
puts "M\[FFE\]          = [examine -radix hex      {sim:/processor_top/u_ram/ram1(4094)}]"
puts "halted          = [examine sim:/processor_top/u_hazard_unit/halted]"
puts "state_reg       = [examine sim:/processor_top/u_stage_id/u_control_unit/state_reg]"
puts "hw_pending      = [examine sim:/processor_top/u_stage_id/u_control_unit/hw_pending]"