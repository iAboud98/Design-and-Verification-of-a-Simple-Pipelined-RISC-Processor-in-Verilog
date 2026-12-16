#!/usr/bin/env bash
# Co-simulation: run the same program on the Logisim design (Datapath.circ, through
# logisim.jar) and on the Verilog RTL, and compare the per-cycle traces.
#
# usage: cosim/run_cosim.sh [program.dat] [data.dat] [cycles]
#   defaults: "Verilog Code/data/Instructions.dat", "Verilog Code/data/DataFile.dat", 80
# needs: java + javac, iverilog/vvp, python3, and logisim.jar (2.7.1) in the project root.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VDIR="$ROOT/Verilog Code"
PROG="$(cd "$(dirname "${1:-$VDIR/data/Instructions.dat}")" && pwd)/$(basename "${1:-$VDIR/data/Instructions.dat}")"
DATA="$(cd "$(dirname "${2:-$VDIR/data/DataFile.dat}")" && pwd)/$(basename "${2:-$VDIR/data/DataFile.dat}")"
CYCLES="${3:-80}"
JAR="$ROOT/logisim.jar"
BUILD="$ROOT/cosim/build"
mkdir -p "$BUILD"

[ -f "$JAR" ] || { echo "logisim.jar not found in $ROOT"; exit 2; }

echo "== Logisim: $(basename "$PROG"), $CYCLES cycles"
python3 "$ROOT/cosim/prep_circ.py" "$ROOT/Datapath.circ" "$PROG" "$BUILD/sim.circ"
javac -nowarn -cp "$JAR" -d "$BUILD" "$ROOT/cosim/LogisimCosim.java"
java -Djava.awt.headless=true -cp "$JAR:$BUILD" LogisimCosim \
     "$BUILD/sim.circ" "$DATA" "$CYCLES" "$BUILD/logisim_trace.txt"

echo "== Verilog"
cd "$VDIR"
iverilog -g2012 -o "$BUILD/tb.out" testbench/tb_Processor.v
vvp -n "$BUILD/tb.out" +quiet +prog="$PROG" +data="$DATA" +cycles="$CYCLES" \
    +trace="$BUILD/verilog_trace.txt" > "$BUILD/verilog_run.log"

echo "== Compare"
if diff "$BUILD/logisim_trace.txt" "$BUILD/verilog_trace.txt" > "$BUILD/diff.txt"; then
    echo "MATCH: $(wc -l < "$BUILD/verilog_trace.txt" | tr -d ' ') cycles identical (PC, IF/ID, Stall/Kill/Delay/2ndCycle, R0-R14, memory writes)"
else
    echo "MISMATCH (first differences):"
    head -20 "$BUILD/diff.txt"
    exit 1
fi
