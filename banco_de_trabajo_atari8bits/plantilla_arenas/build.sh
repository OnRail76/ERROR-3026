#!/bin/sh
# ERROR 3026: genera datos, ensambla, enlaza y empaqueta XEX + ATR + CAR.  DEFS="-D CHEAT=1" OUT=nombre para pruebas
set -e
cd "$(dirname "$0")"
CC65=${CC65:-/home/claude/tools/cc65/bin}; OUT=${OUT:-error3026}
mkdir -p build
[ -n "$NOGEN" ] || python3 tools/gen.py
$CC65/ca65 -g $DEFS -I src -o build/game.o -l build/game.lst src/main.s
$CC65/ld65 -C src/error3026.cfg -m build/game.map -Ln build/$OUT.lbl -o build/dummy build/game.o
$CC65/ca65 -I src -o build/cart.o src/cart.s
$CC65/ld65 -C src/cart.cfg -o build/cart0.bin build/cart.o
python3 tools/pack.py $OUT
