#!/bin/sh
# Compiles PROGRAM.PAS with Turbo Pascal inside DOSBox and runs it, passing on its exit code.
set -eu
program=$1
shift

# DOS wants upper case 8.3 names and CRLF line endings, so every source gets both.
work=$(mktemp -d)
for f in /src/*; do
  name=$(basename "$f" | tr '[:lower:]' '[:upper:]')
  case "$name" in *.PAS|*.TXT) sed 's/\r*$/\r/' "$f" > "$work/$name" ;; esac
done

# IF ERRORLEVEL 1 really means "1 or higher", which is what we want anyway.
# Halt(n) in Pascal sets it, and so does TPC when it refuses to compile.
# EXIT at the end closes DOSBox, otherwise it would sit at the prompt forever.
cat > "$work/JOB.BAT" <<BAT
@ECHO OFF
D:\\TPC /M $program.PAS > BUILD.TXT
IF ERRORLEVEL 1 GOTO BROKEN
$program $* > OUT.TXT
IF ERRORLEVEL 1 GOTO FAILED
ECHO OK > STATUS.TXT
GOTO END
:BROKEN
ECHO BROKEN > STATUS.TXT
GOTO END
:FAILED
ECHO FAILED > STATUS.TXT
:END
EXIT
BAT
sed -i 's/$/\r/' "$work/JOB.BAT"

timeout 300 dosbox -conf /opt/dosbox.conf \
  -c "MOUNT C $work" -c "MOUNT D /opt/tp" -c "C:" -c "JOB.BAT" >/dev/null 2>&1 || true

# \032 is Ctrl-Z, the end-of-file marker DOS still likes to append.
dos2unix() { tr -d '\r\032' < "$1"; }
status=$( [ -f "$work/STATUS.TXT" ] && dos2unix "$work/STATUS.TXT" | tr -d ' ' || echo TIMEOUT )
case "$status" in
  OK) dos2unix "$work/OUT.TXT" ;;
  FAILED) dos2unix "$work/OUT.TXT"; exit 1 ;;
  BROKEN) tr '\r' '\n' < "$work/BUILD.TXT" | grep -Ev '^([A-Z0-9_]+\.PAS\([0-9]+\))*$' >&2 || true; exit 2 ;;
  *) echo "DOSBox never finished" >&2; exit 3 ;;
esac
