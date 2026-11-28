#!/usr/bin/env bash
# Fase 1: comprueba que TODO el código traducido compila para ARMv7 (PS Vita), solo sintaxis.
# Uso: check_translated.sh <carpeta generated/>
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
GEN="${1:-$ROOT/generated}"
LOG_DIR="$ROOT/build/vita-syntax"
export LOG_DIR
mkdir -p "$LOG_DIR"

find "$GEN" -name '*.cpp' | sort > "$LOG_DIR/files.txt"
total=$(wc -l < "$LOG_DIR/files.txt")
echo "Archivos a comprobar: $total"

# Compila en paralelo. check_one.sh devuelve 1 si falla; xargs lo reporta con "FAIL".
cat "$LOG_DIR/files.txt" | xargs -P "$(nproc)" -I{} bash -c \
  '"$1/check_one.sh" "$2" || echo "FAIL $2"' _ "$ROOT/tools/vita" "{}" \
  | tee "$LOG_DIR/failures.txt"

fails=$(grep -c '^FAIL' "$LOG_DIR/failures.txt" || true)
echo "Fallidos: $fails de $total"

if [ "$fails" -gt 0 ]; then
  echo "Primeros errores:"
  for f in $(awk '{print $2}' "$LOG_DIR/failures.txt" | head -n 5); do
    echo "--- $f"
    log="$LOG_DIR/$(echo "$f" | sed 's|[/]|_|g').log"
    grep -m 5 'error' "$log" || head -n 5 "$log"
  done
  exit 1
fi
echo "Todo el código traducido compila para ARMv7 (solo sintaxis)."
