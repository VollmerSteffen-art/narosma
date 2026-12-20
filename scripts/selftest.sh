#!/bin/bash
# Starts build/Narosma.app in test mode: fills in example answers, prints the plan to a PDF
# and quits. Uses a temporary folder, real data is never touched.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT="${1:-$(mktemp -d)}"
mkdir -p "$OUT"
NAROSMA_SELFTEST="$OUT" build/Narosma.app/Contents/MacOS/Narosma &
PID=$!
for i in $(seq 1 30); do kill -0 $PID 2>/dev/null || break; sleep 1; done
kill $PID 2>/dev/null || true
echo "Ergebnis in: $OUT"
ls -l "$OUT"
cat "$OUT/ergebnis.txt" 2>/dev/null; echo
