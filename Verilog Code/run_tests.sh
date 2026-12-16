#!/usr/bin/env bash
# Compiles and runs every unit testbench in testbench/ (except the system
# testbench tb_Processor.v) and reports PASS/FAIL. Run from anywhere.
set -u
cd "$(dirname "$0")"
mkdir -p build
fail=0
for tb in testbench/tb_*.v; do
    name=$(basename "$tb" .v)
    [ "$name" = "tb_Processor" ] && continue
    if ! iverilog -g2012 -o "build/$name.out" "$tb" 2> "build/$name.log"; then
        echo "$name: COMPILE ERROR"; cat "build/$name.log"; fail=1; continue
    fi
    result=$(vvp -n "build/$name.out" 2>&1 | grep -v -e '^WARNING' -e 'finish called')
    echo "$result" | grep -q ': PASS' || fail=1
    echo "$result"
done
[ $fail -eq 0 ] && echo "ALL UNIT TESTS PASSED" || { echo "SOME TESTS FAILED"; exit 1; }
