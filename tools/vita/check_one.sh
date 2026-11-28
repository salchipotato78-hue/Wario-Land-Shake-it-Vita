#!/usr/bin/env bash
# Comprueba la sintaxis de UN archivo traducido para ARMv7 (PS Vita). No enlaza.
# Uso: check_one.sh <archivo.cpp>
# Sale con 0 si compila, 1 si falla. Guarda el log en $LOG_DIR/<nombre>.log.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
f="$1"
LOG_DIR="${LOG_DIR:-$ROOT/build/vita-syntax}"
mkdir -p "$LOG_DIR"
log="$LOG_DIR/$(echo "$f" | sed 's|[/]|_|g').log"

arm-vita-eabi-g++ \
  -std=gnu++17 -fsyntax-only \
  -march=armv7-a -mtune=cortex-a9 -mfpu=neon -mfloat-abi=hard \
  -fno-exceptions -fno-rtti \
  -I"$ROOT/runtime/include" \
  "$f" > "$log" 2>&1
