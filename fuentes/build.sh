#!/bin/sh
# ERROR 3026: genera datos, ensambla, enlaza y empaqueta XEX + ATR + CAR.
# CC65=/ruta/al/bin opcional. DEFS="-D CHEAT=1" OUT=nombre para pruebas.
set -eu
cd "$(dirname "$0")"

if [ -n "${CC65:-}" ]; then
    CA65="$CC65/ca65"
    LD65="$CC65/ld65"
else
    CA65=ca65
    LD65=ld65
fi
for tool in "$CA65" "$LD65" python3; do
    command -v "$tool" >/dev/null 2>&1 || {
        printf 'Falta %s. En Linux Mint: sudo apt install cc65 python3 python3-numpy python3-pil\n' "$tool" >&2
        exit 1
    }
done

OUT=${OUT:-error3026}
case "$OUT" in ''|*[!a-zA-Z0-9._-]*|.|..) echo "OUT no válido" >&2; exit 1;; esac
mkdir -p build
# NOGEN=1 recompila con src/data.s ya distribuido, sin tocarlo.
if [ -z "${NOGEN:-}" ]; then
    python3 -c 'import numpy, PIL' || {
        echo 'Faltan dependencias Python: sudo apt install python3-numpy python3-pil' >&2
        exit 1
    }
    python3 tools/gen.py
fi
# DEFS es deliberadamente una lista de opciones ca65 separadas por espacios.
# shellcheck disable=SC2086
"$CA65" -g ${DEFS:-} -I src -o build/game.o -l build/game.lst src/main.s
"$LD65" -C src/error3026.cfg -m build/game.map -Ln "build/$OUT.lbl" -o build/dummy build/game.o
"$CA65" -I src -o build/cart.o src/cart.s
"$LD65" -C src/cart.cfg -o build/cart0.bin build/cart.o
python3 tools/pack.py "$OUT"
printf 'Generado: build/%s.{xex,atr,car}\n' "$OUT"
