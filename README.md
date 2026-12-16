# Design-and-Verification-of-a-Simple-Pipelined-RISC-Processor-in-Verilog

## Running

The Verilog in `Verilog Code/` is a one-to-one translation of the Logisim design in `Datapath.circ`.

```bash
cd "Verilog Code"
iverilog -g2012 -o sim.out testbench/tb_Processor.v && vvp sim.out   # whole processor, writes Processor.vcd
./run_tests.sh                                                        # all unit testbenches
```

`tb_Processor` options: `+prog=<file>`, `+data=<file>`, `+cycles=<n>`, `+trace=<file>`, `+quiet`.

### Co-simulation against Logisim

`cosim/run_cosim.sh [program.dat] [data.dat] [cycles]` runs the same program on `Datapath.circ` (headless, through `logisim.jar` 2.7.1 in the project root) and on the Verilog, then diffs PC, IF/ID, Stall/Kill/Delay/2ndCycle, R0–R14 and memory writes every cycle.

### Notes (behavior kept identical to the Logisim design)

- CLL writes the return address to the instruction's Rd field, so encode `CLL` with Rd = 14.
- R15 has no storage (reads float); it is not mapped to the PC.
- An LDW/SDW with an odd register becomes a NOP (no exception output).
- Register writes are suppressed while the fetch PC is 0.
- JR reads Rs straight from the register file (no forwarding).
