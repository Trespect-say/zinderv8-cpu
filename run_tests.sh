#!/bin/bash
# Butun testleri calistirir. Gereken: Icarus Verilog (iverilog, vvp)
cd "$(dirname "$0")" || exit 1
mkdir -p build
basarisiz=0

for tb in tb/tb_*.v; do
    ad=$(basename "$tb" .v)
    echo "== $ad"
    if ! iverilog -Wall -Wno-timescale -s "$ad" -o "build/$ad.out" "$tb" rtl/*.v; then
        basarisiz=1
        continue
    fi
    (cd build && vvp "$ad.out") | grep -v "VCD info" > "build/$ad.txt"
    cat "build/$ad.txt"
    if grep -q "FAIL" "build/$ad.txt" || ! grep -q "PASS" "build/$ad.txt"; then
        basarisiz=1
    fi
    echo
done

if [ $basarisiz -eq 0 ]; then echo "BUTUN TESTLER GECTI"; else echo "HATA VAR"; fi
exit $basarisiz
