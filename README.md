# Design and Verification of a Simple Pipelined RISC Processor in Verilog

A 32-bit, 5-stage pipelined RISC processor, designed in Logisim and implemented in Verilog. It includes hazard handling, data forwarding, and two-cycle double-word memory instructions.

Built for **ENCS4370 – Computer Architecture** at Birzeit University (Spring 2024/2025).

---

## Datapath

[![Logisim datapath of the pipelined RISC processor](docs/datapath.png)](docs/datapath.png)

*Figure 1. The complete datapath and control path, designed in Logisim (`Datapath.circ`). Click the image to open it at full resolution.*

---

## Features

- **5-stage pipeline**: Fetch → Decode → Execute → Memory → Write-back
- **32-bit** instructions and words, with **16 registers** (R0–R15)
- **Separate instruction and data memories**, both word-addressable (64K words each)
- **Full forwarding** from the EX, MEM and WB stages into decode
- **Load-use hazard detection**, which inserts a one-cycle bubble
- **Branch and jump resolution in decode**. A taken branch or jump flushes the fetched instruction (replaces it with a NOP).
- **LDW / SDW** (load/store double word): two consecutive words in two cycles, driven by a small sequencer in the control unit
- **Odd-register detection** for LDW/SDW. The faulty instruction is turned into a NOP.

---

## Instruction Set

### Format

All instructions share one 32-bit format:

| Opcode | Rd | Rs | Rt | Imm |
|:------:|:--:|:--:|:--:|:---:|
| 6 bits | 4 bits | 4 bits | 4 bits | 14 bits |

The immediate is zero-extended for logical instructions (ORI) and sign-extended for everything else. Branch and jump targets are `PC + sign-extended Imm`.

### Instructions

| Opcode | Instruction | Meaning |
|:-----:|-------------|---------|
| 0  | `OR   Rd, Rs, Rt`   | Rd = Rs \| Rt |
| 1  | `ADD  Rd, Rs, Rt`   | Rd = Rs + Rt |
| 2  | `SUB  Rd, Rs, Rt`   | Rd = Rs − Rt |
| 3  | `CMP  Rd, Rs, Rt`   | Rd = 0 if Rs = Rt, −1 if Rs < Rt, 1 if Rs > Rt |
| 4  | `ORI  Rd, Rs, Imm`  | Rd = Rs \| Imm |
| 5  | `ADDI Rd, Rs, Imm`  | Rd = Rs + Imm |
| 6  | `LW   Rd, Imm(Rs)`  | Rd = Mem[Rs + Imm] |
| 7  | `SW   Rd, Imm(Rs)`  | Mem[Rs + Imm] = Rd |
| 8  | `LDW  Rd, Imm(Rs)`  | Rd = Mem[Rs + Imm], then Rd+1 = Mem[Rs + Imm + 1] (Rd must be even) |
| 9  | `SDW  Rd, Imm(Rs)`  | Mem[Rs + Imm] = Rd, then Mem[Rs + Imm + 1] = Rd+1 (Rd must be even) |
| 10 | `BZ   Rs, Label`    | Branch if Rs = 0 |
| 11 | `BGZ  Rs, Label`    | Branch if Rs > 0 |
| 12 | `BLZ  Rs, Label`    | Branch if Rs < 0 |
| 13 | `JR   Rs`           | PC = Rs |
| 14 | `J    Label`        | Unconditional jump |
| 15 | `CLL  Label`        | Call: jump and save the return address (encode with Rd = 14) |

---

## Microarchitecture

| Stage | What happens | Main modules |
|-------|--------------|--------------|
| **IF**  | PC register, next-PC selection, instruction fetch. Inserts a NOP on a kill. | `Fetch_Stage`, `PC_Control`, `Instructions_Cache` |
| **ID**  | Decode, register read, immediate extension, forwarding muxes, branch compare, hazard detection | `Decode_Stage`, `Control_Unit`, `RegistersFile`, `ImmExtender`, `Forward`, `ALU_Comparator`, `Stall_Detection`, `Kill_Detection` |
| **EX**  | ALU operation (OR / ADD / SUB / CMP) | `Excution_Stage`, `ALU` |
| **MEM** | Data memory access and write-back data select (memory / ALU result / return address) | `Memory_Stage`, `Memory` |
| **WB**  | The selected result is written to the register file | `MEM_WB` → `RegistersFile` |

The pipeline registers are `IF_ID`, `ID_EX`, `EX_MEM` and `MEM_WB`.

### Hazard handling

- **Data hazards**: each source operand passes through a forwarding unit that selects the register file, the EX result, the MEM data or the WB data. The nearest stage wins.
- **Load-use hazards**: when the instruction in EX is a load and decode needs its result, `Stall_Detection` freezes PC and IF/ID for one cycle, and ID/EX receives a bubble.
- **Control hazards**: branches and jumps are resolved in decode. When one is taken, `Kill_Detection` replaces the instruction just fetched with a NOP (`0xFC000000`).
- **LDW / SDW**: in the first cycle the instruction stays in decode while fetch is held (`Delay`). In the second cycle, decode uses `Rd + 1` and `Imm + 1`.

---

## Repository Structure

```
.
├── Datapath.circ                       # Logisim design (reference)
├── docs/datapath.png                   # Datapath figure (rendered from Logisim)
├── Project-2-Spring-2024-2025.pdf      # Project specification
└── Verilog Code/
    ├── Pipelined_RISC_Processor.v      # Top-level processor
    ├── stages/                         # Fetch, Decode, Execution, Memory stages
    ├── src/                            # Building blocks and pipeline registers
    ├── testbench/                      # Processor testbench + unit testbenches
    ├── data/
    │   ├── Instructions.dat            # Program loaded into instruction memory
    │   ├── DataFile.dat                # Initial data memory contents
    │   └── control_rom.dat             # Control unit ROM (as in Logisim)
    └── run_tests.sh                    # Runs all unit testbenches
```

---

## Getting Started

### Requirements

- [Icarus Verilog](https://steveicarus.github.io/iverilog/) (`iverilog`, `vvp`)
- A waveform viewer such as [GTKWave](https://gtkwave.sourceforge.net/) (optional)
- [Logisim 2.7.1](http://www.cburch.com/logisim/) to open `Datapath.circ` (optional)

### Run the processor

```bash
cd "Verilog Code"
iverilog -g2012 -o sim.out testbench/tb_Processor.v
vvp sim.out
```

The testbench prints the PC, the instruction in decode, the hazard signals and the registers every cycle. At the end it dumps the register file and data memory, and it writes `Processor.vcd` for waveform viewing:

```bash
gtkwave Processor.vcd
```

Optional arguments:

| Argument | Description | Default |
|----------|-------------|---------|
| `+prog=<file>`   | Instruction memory image (hex, one word per line) | `data/Instructions.dat` |
| `+data=<file>`   | Data memory image | `data/DataFile.dat` |
| `+cycles=<n>`    | Number of clock cycles to run | `60` |
| `+trace=<file>`  | Write a per-cycle trace to a file | — |
| `+quiet`         | Don't print the per-cycle table | — |

Example:

```bash
vvp sim.out +prog=my_program.dat +cycles=100
```

### Run the unit tests

```bash
cd "Verilog Code"
./run_tests.sh
```

Each module has a self-checking testbench that prints `PASS` or `FAIL`.

### Writing a program

Instruction memory files are plain hex, one 32-bit word per line, starting at address 0. Encode each instruction as:

```
word = (opcode << 26) | (Rd << 22) | (Rs << 18) | (Rt << 14) | (Imm & 0x3FFF)
```

For example, `ADDI R1, R0, 5` → `0x14400005`.

---

## Authors

- Aboud Fialah
- Ibraheem Sleet
- Aws Hammad
