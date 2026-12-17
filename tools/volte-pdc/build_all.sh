#!/usr/bin/env bash
set -euo pipefail

# Biên dịch toàn bộ công cụ QMI PDC (ARM64 Linux static freestanding ELF)
# Yêu cầu: clang + python3 (trên macOS chỉ cần cài Xcode Command Line Tools)

DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="$DIR/src"
BIN="$DIR/bin"
SCRIPTS="$DIR/scripts"

mkdir -p "$BIN"

if ! command -v clang >/dev/null 2>&1; then
  echo "Lỗi: Cần cài clang (macOS: xcode-select --install | Ubuntu/Debian: sudo apt install clang)"
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "Lỗi: Cần cài python3"
  exit 1
fi

echo "[1/2] Đang biên dịch viettel_volte_pdc (chế độ Pure-RX R+X chuẩn SELinux /vendor)..."
python3 "$SCRIPTS/build_elf_rx.py" "$SRC/viettel_volte_pdc_v2.c" "$BIN/viettel_volte_pdc"
rm -f "$BIN/viettel_volte_pdc.o"

echo "[2/2] Đang biên dịch các công cụ chẩn đoán QMI PDC (chạy thử trong /data/local/tmp)..."
for tool in qmi_pdc_query qmi_pdc_desc qmi_pdc_info qmi_pdc_set qmi_pdc_feat; do
  python3 "$SCRIPTS/build_elf.py" "$SRC/${tool}.c" "$BIN/${tool}"
  rm -f "$BIN/${tool}.o"
done

chmod +x "$BIN"/*
echo ""
echo "Hoàn tất! Các file thực thi ARM64 nằm tại: $BIN"
ls -lh "$BIN"
