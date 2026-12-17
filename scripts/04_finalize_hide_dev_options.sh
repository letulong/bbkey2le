#!/usr/bin/env bash
set -euo pipefail

# Bước hoàn tất cuối cùng trước khi rút cáp:
# 1. Tắt Chế độ nhà phát triển (ẩn dòng mã Build ở Quick Panel)
# 2. Khóa tốc độ hoạt ảnh 0.25x SAU khi tắt Developer Options (tránh Android reset về 1.0x)
# 3. Tùy chọn tắt Gỡ lỗi USB

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/_adb_env.sh"

check_adb_ready

echo "=== Dang tat Tuy chon nha phat trien va khoa animation 0.25x ==="
"${ADB_CMD[@]}" shell "
settings put global development_settings_enabled 0
settings put global window_animation_scale 0.25
settings put global transition_animation_scale 0.25
settings put global animator_duration_scale 0.25
echo \"Che do nha phat trien: \$(settings get global development_settings_enabled)\"
echo \"Toc do hoat anh: \$(settings get global window_animation_scale) / \$(settings get global transition_animation_scale) / \$(settings get global animator_duration_scale)\"
"

echo ""
printf "Ban co muon tat luon Go loi USB (adb_enabled=0) de rut cap luon khong? (y/N): "
read -r ans || true
if [[ "${ans:-}" =~ ^[Yy]$ ]]; then
  "${ADB_CMD[@]}" shell "settings put global adb_enabled 0" || true
  echo "Da tat Go loi USB! Ban co the rut cap ra su dung binh thuong."
fi
