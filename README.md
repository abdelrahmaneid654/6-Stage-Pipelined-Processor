# 6-Stage Pipelined Processor (Von-Neumann Architecture) — Team 11

**Course:** CMPS 301 — Computer Architecture (Fall 2026)  
**Department:** Computer Engineering Department, Faculty of Engineering, Cairo University  
**Team:** Team 11  

---

## What is Ready vs. To Be Implemented

- **Implemented (Shared Infrastructure — Standard `std_logic` / `std_logic_vector` only):**
  - `rtl/pkg_cpu.vhd` — Global constants, 6-bit opcodes, ALU opcodes, and memory address selectors.
  - `rtl/reg_hold.vhd` — `Hold_Reg` (`IF -> ID` parallel holding register, 45 bits).
  - `rtl/reg_id_ex1.vhd` — `ID/EX1` pipeline register (113 bits).
  - `rtl/reg_ex1_ex2.vhd` — `EX1/EX2` pipeline register (104 bits).
  - `rtl/reg_ex2_mem.vhd` — `EX2/MEM` pipeline register (91 bits).
  - `rtl/reg_mem_wb.vhd` — `MEM/WB` pipeline register (39 bits).
- **Empty Templates (To Be Implemented by Team Members):**
  - All building blocks, stage wrappers, forwarding/hazard units, `processor_top.vhd`, and `tb_processor.vhd` are provided as empty VHDL templates (`entity` + empty `architecture`).

---

## Repository Structure & Team Division (`[P1]` – `[P4]`)

```plaintext
Processor_Project/
├── rtl/
│   ├── pkg_cpu.vhd            # [Ready] Shared Constants, Opcodes & ALU Ops
│   │
│   ├── # --- Pipeline Registers [Ready] ---
│   ├── reg_hold.vhd           # [Ready] Hold_Reg (45-bit)
│   ├── reg_id_ex1.vhd         # [Ready] ID/EX1 (113-bit)
│   ├── reg_ex1_ex2.vhd        # [Ready] EX1/EX2 (104-bit)
│   ├── reg_ex2_mem.vhd        # [Ready] EX2/MEM (91-bit)
│   ├── reg_mem_wb.vhd         # [Ready] MEM/WB (39-bit)
│   │
│   ├── # --- Building Blocks [TODO] ---
│   ├── ram_m10k.vhd           # [P1] Unified 4096x32 Synchronous M10K RAM
│   ├── pc_unit.vhd            # [P1] PC + PC+1 + Saved_PC + PC_Src MUX
│   ├── sp_unit.vhd            # [P1] SP (init 4095) + SP +/- 1
│   ├── reg_file.vhd           # [P2] 8x32 Register File (2 Read, 1 Write + WB->ID bypass)
│   ├── sign_extend.vhd        # [P2] 16-bit to 32-bit Sign Extension
│   ├── alu1.vhd               # [P2] Primary ALU (11 operations + Z, N, C)
│   ├── alu2.vhd               # [P2] Address Adder (Rsrc + offset for LDD/STD)
│   ├── flag_reg.vhd           # [P2] CCR + Flag_Register_reserved
│   ├── control_unit.vhd       # [P3] Decoder + Multi-Cycle FSM (SWAP, 2-Word, INT, INTR)
│   │
│   ├── # --- Pipeline Stages [TODO] ---
│   ├── stage_if.vhd           # [P1] Instruction Fetch Stage
│   ├── stage_id.vhd           # [P3] Instruction Decode Stage
│   ├── stage_ex1.vhd          # [P2] Execute Stage 1
│   ├── stage_ex2.vhd          # [P2] Execute Stage 2
│   ├── stage_mem.vhd          # [P1] Memory Stage
│   ├── stage_wb.vhd           # [P4] Write-Back Stage
│   │
│   ├── # --- Cross-Stage Control & Top [TODO] ---
│   ├── forwarding_unit.vhd    # [P4] ForwardA, ForwardB, ForwardC + Swap_First lock
│   ├── hazard_unit.vhd        # [P4] Load-Use, Structural, Control Flush, Hold_En
│   └── processor_top.vhd      # [P4] Top-Level Integration (6 Stages + RAM + RegFile)
│
└── sim/
    ├── tb_processor.vhd       # [P4] Top-level Testbench template
    └── run.do                 # [P4] QuestaSim compilation script
```
