set -e
COMPILER="./src/vlcLittleCompiler"
TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT
WINE_BIN=$(command -v wine64 || command -v wine || true)

norm() { tr -s ' \r\n\t' ' ' | sed 's/^ //; s/ $//'; }

run_case() {
    PRG="${srcdir:-.}/$1"
    INPUT="$2"
    NAME=$(basename "$PRG" .prg)

    if [ -n "$INPUT" ]; then
        EXP=$(printf "%s\n" "$INPUT" | $COMPILER "$PRG" | norm)
    else
        EXP=$($COMPILER "$PRG" | norm)
    fi
    [ -n "$EXP" ]

    if command -v nasm >/dev/null 2>&1 && command -v gcc >/dev/null 2>&1; then
        cp "$PRG" "$TMPDIR/${NAME}_lin.prg"
        $COMPILER "$TMPDIR/${NAME}_lin.prg" asm -O3 >/dev/null
        nasm -f elf64 "$TMPDIR/${NAME}_lin.asm" -o "$TMPDIR/${NAME}_lin.o"
        gcc -no-pie "$TMPDIR/${NAME}_lin.o" -o "$TMPDIR/${NAME}_lin"
        if [ -n "$INPUT" ]; then
            GOT_LIN=$(printf "%s\n" "$INPUT" | "$TMPDIR/${NAME}_lin" | norm)
        else
            GOT_LIN=$("$TMPDIR/${NAME}_lin" | norm)
        fi
        [ "$EXP" = "$GOT_LIN" ]
    fi

    if command -v nasm >/dev/null 2>&1 && command -v x86_64-w64-mingw32-gcc >/dev/null 2>&1 && [ -n "$WINE_BIN" ]; then
        cp "$PRG" "$TMPDIR/${NAME}_win.prg"
        $COMPILER "$TMPDIR/${NAME}_win.prg" win64 -O3 >/dev/null
        nasm -f win64 "$TMPDIR/${NAME}_win.asm" -o "$TMPDIR/${NAME}_win.obj"
        x86_64-w64-mingw32-gcc "$TMPDIR/${NAME}_win.obj" -o "$TMPDIR/${NAME}_win.exe"
        if [ -n "$INPUT" ]; then
            GOT_WIN=$(printf "%s\n" "$INPUT" | WINEDEBUG=-all "$WINE_BIN" "$TMPDIR/${NAME}_win.exe" | norm)
        else
            GOT_WIN=$(WINEDEBUG=-all "$WINE_BIN" "$TMPDIR/${NAME}_win.exe" | norm)
        fi
        [ "$EXP" = "$GOT_WIN" ]
    fi
}
