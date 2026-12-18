# Six-stage pipelined processor

CMPS 301 · Cairo University · Team 11

The processor implements the supplied Architecture Project ISA with static not-taken
branch prediction. It has eight 32-bit general-purpose registers, a 32-bit PC and SP,
four CCR bits (bit 3 is reserved), and one 4096 × 32 synchronous RAM. The existing
active-low `rst_n` port drives reset. All RAM requests use the low 12 address bits.
Reset and interrupt vectors and stack return addresses retain the full 32-bit PC.

## Instruction encoding

The 6-bit opcodes are defined in [pkg_cpu.vhd](rtl/pkg_cpu.vhd) and shared with the
assembler. The first word is encoded as follows.

| Bits | Field |
| --- | --- |
| 31–26 | Opcode |
| 25–23 | Destination register |
| 22–20 | First source register |
| 19–17 | Second source register |
| 16 | INT vector index |
| 15–0 | Reserved in instruction words |

The Team 11 encoding places the operand for OUT and PUSH in the destination field.
NOT, INC, SHL and SHR read and write the destination field, which the assembler also
copies into the first source field as specified in the encoding table. MOV and SWAP
use the destination and first source. CMP subtracts the first and second source
values and writes flags only. LDD and STD use the second source as the base. STD
uses the first source as store data.

IADD, SHL, SHR, LDM, LDD, STD, JZ, JN, JC, JMP and CALL occupy two words.
The second word holds the 16-bit immediate in bits 15–0. IADD and memory offsets
sign-extend that field. LDM, shift counts and branch targets use it as unsigned.
CALL saves the address following its immediate. INT saves its own address plus one.
SUB and CMP expose the unsigned subtraction borrow in C, matching the original
ALU convention. SHL exposes the last bit shifted out and preserves C for a zero
count. SHR updates Z and N and preserves C.

## Datapath and implementation changes

```mermaid
flowchart LR
    PC["PC · 32 bits"] -->|low 12| MEM
    MEM["Shared synchronous RAM · 4096 × 32"] -->|instruction word| ID
    MEM -->|stalled instruction and fetch PC| HOLD["Hold Reg · 65 bits"]
    HOLD --> ID["ID · decoder and register addresses"]
    RF["Register file · 8 × 32"] -->|two 32-bit operands| ID
    ID --> P1["ID/EX1 · 133 bits"]
    P1 --> EX1["EX1 · ALU and operand forwarding"]
    MEM -->|immediate word| EX1
    EX1 --> P2["EX1/EX2 · 121 bits"]
    P2 --> EX2["EX2 · target, flags and effective address"]
    EX2 -->|target| PC
    EX2 --> P3["EX2/MEM · 91 bits"]
    P3 --> ARB["MEM · RAM address/data mux and SP"]
    ARB -->|12-bit address and 32-bit data| MEM
    P3 --> P4["MEM/WB · 39 bits"]
    P4 --> WB["WB · write-back and OUT"]
    MEM -->|load result or vector| WB
    MEM -->|vector or return address| PC
    WB -->|register write and bypass| RF
    WB -->|32-bit bypass| EX1
    P2 -->|32-bit bypass| EX1
    P3 -->|32-bit bypass| EX1
    IRQ["Interrupt FSM"] -->|stack push and vector ownership| ARB
```

The widths above count the named register components, including their valid bits.
The top level also registers the IF response PC and ownership, EX2 immediate and
ALU flags, and the HLT, INT index, and return metadata alongside those components.
ID/EX1 carries the operands, register identifiers, next PC and decoded controls.
EX1/EX2 carries the ALU result, forwarded base, next PC, destination and the controls
needed by EX2 and later stages. EX2/MEM adds the effective address. MEM/WB carries
the ALU result and write-back controls. A load's RAM result is available directly
to WB because the read and the MEM/WB capture use the same edge.

- **Data hazards.** The Hazard Unit compares Decode's used source registers against
  valid loads in EX1 and EX2. It holds Decode, inserts a bubble and lets older
  stages advance. The forwarding unit prefers EX2, then MEM, then WB, and excludes
  load addresses. Both operands can be forwarded before the immediate mux.
- **Shared RAM and multiword operations.** A valid MEM access owns the RAM before
  fetch. Decode can still issue an independent one-word instruction. An immediate
  is requested on the same edge that its opcode issues into EX1, so EX1 sees the
  RAM output directly for the entire cycle. Separate registered response tags
  distinguish opcodes and immediates. The Hold Register retains the opcode during
  either a dependency or a denied immediate request.
- **SWAP.** The decoder checks both source registers before issuing the first write.
  It keeps the original opcode in the Hold Register through the second issue.
  The second operation ignores the first operation's forwarded write. The sequence
  advances only on issue and clears when flushed.
- **Control hazards.** Fetch predicts sequential execution. A taken branch in EX2
  clears its tested flag when conditional and flushes younger instructions. RET and
  RTI flush in EX2 and redirect in WB, after the synchronous stack read. HLT flushes
  younger instructions, lets older writes finish and holds execution until reset.
- **Interrupts.** The dedicated FSM runs Idle → Drain → PushPC → ReadVector → LoadPC.
  Hardware stops new opcode fetch but lets admitted instructions finish. Software
  INT in EX2 flushes younger instructions and records its return address. The
  interrupt FSM then owns RAM and SP directly after the pipeline empties. PushPC
  saves CCR and writes the return address at SP before decrementing it. ReadVector
  requests M[1] or M[index + 2]. LoadPC consumes the registered response. RTI restores
  CCR and releases the interrupt handler state. A hardware edge that arrives during
  a handler is queued in a one-bit pending latch. An accepted HLT takes priority over
  entering an interrupt handler.

## Simulation and FPGA build

From the repository root, with Python 3 and ModelSim on PATH:

```powershell
cd sim
vsim -c -do run_all.do
```

The suite compiles the RTL, assembles each program with the repository's
`assembler.py`, and runs 15 self-checking cases. The complete instruction program is
[processor_test.asm](sim/processor_test.asm). The focused assembly programs are in
[sim/tests](sim/tests). The VHDL checks register and RAM values, PC, SP, CCR, OUT,
and cycle-level behavior during RAM arbitration, stalls, and interrupt entry.
Each test has a 3.5 µs VHDL watchdog and a 4 µs simulation limit.

Read `sim/work/spec/results.txt` for the PASS, FAIL, and NOT RUN report. Each test
also writes its `.mem` and `.wlf` there. The batch script exits nonzero if any test
fails or cannot run.

For a single waveform, open ModelSim, change to the repository's `sim` directory,
and run the following in the Transcript. Use any case name from the batch report.

```tcl
do run_case.do forwarding
```

The wave shows registers, PC, SP, CCR, I/O, RAM ownership, hold state, stage valid
bits, and interrupt sequencing. Run `vsim -c -do test.do` separately for the 200-timing
interrupt sweep, or `vsim -c -do test_hazard.do` for the isolated Hazard Unit tests.

For a different assembly file, use `python assembler.py my_program.asm --mem program.mem`
for simulation or `--mif program.mif` for Quartus. The assembler supports
`.org`, `.word`, decimal and hexadecimal integers, and `offset(Rn)` memory operands.
Use numeric word addresses for branch and CALL targets and for vector entries,
such as `JMP 0x070` and `.word 0x0A0`. Count each two-word instruction as two
addresses. Populate words 0–3 with the reset, hardware and two software vectors.
Run the assembler regression with `python -m unittest discover -s sim -p test_assembler.py`
from the repository root.

For Quartus Prime Lite **16.1.0.196** with Cyclone V device support and
`quartus_sh` on PATH, run `./fpga/build.ps1` from PowerShell. Supply `-Assembly`
to build with a different program. The project targets **5CSEMA5F31C6** and requests
M10K inference. The build creates the MIF before running the Quartus flow. The
programming file and compilation reports are written to `fpga/output_files`.
The assignment's Flow Summary screenshot must be captured from a completed build
with non-zero total block memory bits.
