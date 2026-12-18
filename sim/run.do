# ==============================================================================
# QuestaSim Compilation Script â€” Team 11
# Usage: In QuestaSim Transcript, cd to sim/ and run: do run.do
# ==============================================================================
if {![file exists work/_info]} {vlib work}
vmap work work

# 1. Shared Package
vcom -2008 ../rtl/pkg_cpu.vhd

# 2. Pipeline Registers
vcom -2008 ../rtl/reg_hold.vhd
vcom -2008 ../rtl/reg_id_ex1.vhd
vcom -2008 ../rtl/reg_ex1_ex2.vhd
vcom -2008 ../rtl/reg_ex2_mem.vhd
vcom -2008 ../rtl/reg_mem_wb.vhd

# 3. Building Blocks
vcom -2008 ../rtl/ram_m10k.vhd
vcom -2008 ../rtl/pc_unit.vhd
vcom -2008 ../rtl/sp_unit.vhd
vcom -2008 ../rtl/reg_file.vhd
vcom -2008 ../rtl/sign_extend.vhd
vcom -2008 ../rtl/alu1.vhd
vcom -2008 ../rtl/alu2.vhd
vcom -2008 ../rtl/flag_reg.vhd
vcom -2008 ../rtl/control_unit.vhd

# 4. Pipeline Stages
vcom -2008 ../rtl/stage_if.vhd
vcom -2008 ../rtl/stage_id.vhd
vcom -2008 ../rtl/stage_ex1.vhd
vcom -2008 ../rtl/stage_ex2.vhd
vcom -2008 ../rtl/stage_mem.vhd
vcom -2008 ../rtl/stage_wb.vhd

# 5. Cross-Stage Control, Top & Testbench
vcom -2008 ../rtl/forwarding_unit.vhd
vcom -2008 ../rtl/hazard_unit.vhd
vcom -2008 ../rtl/interrupt_unit.vhd
vcom -2008 ../rtl/processor_top.vhd
vcom -2008 tb_processor.vhd
