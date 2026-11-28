#!/usr/bin/env bash
# Comprueba la sintaxis de UN archivo traducido para ARMv7 (PS Vita) con Clang. No enlaza.
# El código traducido usa extensiones de Clang (ext_vector_type), por eso Clang y no GCC.
# Uso: check_one.sh <archivo.cpp>
# Sale con 0 si compila, 1 si falla. Guarda el log en $LOG_DIR/<nombre>.log.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
f="$1"
LOG_DIR="${LOG_DIR:-$ROOT/build/vita-syntax}"
mkdir -p "$LOG_DIR"
log="$LOG_DIR/$(echo "$f" | sed 's|[/]|_|g').log"

# Sysroot de VitaSDK: el mismo prefijo que arm-vita-eabi-g++ (por ejemplo /usr/local/vitasdk/arm-vita-eabi).
VSYS="$(dirname "$(dirname "$(command -v arm-vita-eabi-g++)")")/arm-vita-eabi"
CXXVER="$(ls "$VSYS/include/c++" | head -n 1)"

clang++ \
  --target=armv7a-none-eabihf -mcpu=cortex-a9 -mfpu=neon -mfloat-abi=hard -mthumb \
  -std=gnu++17 -fsyntax-only -femulated-tls -fno-pic -munaligned-access -fomit-frame-pointer \
  -D__vita__ -D__USES_INITFINI__ -U_GNU_SOURCE -nostdlibinc -DNP_TARGET_VITA=1 \
  -Wno-c++11-narrowing -Wno-enum-constexpr-conversion \
  -isystem "$VSYS/include/c++/$CXXVER" -isystem "$VSYS/include/c++/$CXXVER/arm-vita-eabi" \
  -isystem "$VSYS/include/c++/$CXXVER/backward" -isystem "$VSYS/include" \
  -I"$ROOT/runtime/include" \
  "$f" > "$log" 2>&1
