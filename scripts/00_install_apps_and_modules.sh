#!/usr/bin/env bash
set -euo pipefail

# Cài đặt nhanh các ứng dụng & chép module cần thiết lên điện thoại cho người dùng phổ thông:
# 1. Cài BlackBerry Keyboard (bỏ qua cảnh báo targetSdk trên Android 15) & đặt làm bàn phím mặc định
# 2. Cài app quản lý root APatch
# 3. Chép sẵn 3 file zip Play Integrity vào thư mục Download/bbkey2le_modules trên điện thoại

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/_adb_env.sh"

check_adb_ready

KB_APK="$REPO_ROOT/apps/com.blackberry.keyboard.apk"
APATCH_APK="$REPO_ROOT/playintegrity/APatch_11307.apk"
MOD_DIR="$REPO_ROOT/playintegrity"

if [ -f "$KB_APK" ]; then
  echo "=== [1/3] Dang cai dat BlackBerry Keyboard ==="
  "${ADB_CMD[@]}" install -r --bypass-low-target-sdk-block "$KB_APK"
  "${ADB_CMD[@]}" shell "ime enable com.blackberry.keyboard/com.blackberry.inputmethod.core.BlackBerryIME >/dev/null 2>&1 || true"
  "${ADB_CMD[@]}" shell "ime set com.blackberry.keyboard/com.blackberry.inputmethod.core.BlackBerryIME"
  echo "Da kich hoat BlackBerry Keyboard lam ban phim mac dinh."
else
  echo "Bo qua: Khong thay $KB_APK"
fi

if [ -f "$APATCH_APK" ]; then
  echo "=== [2/3] Dang cai dat APatch Manager ==="
  "${ADB_CMD[@]}" install -r "$APATCH_APK"
  echo "Da cai APatch xong."
else
  echo "Bo qua: Khong thay $APATCH_APK"
fi

echo "=== [3/3] Dang chep 3 module Play Integrity vao /sdcard/Download/bbkey2le_modules ==="
"${ADB_CMD[@]}" shell "mkdir -p /sdcard/Download/bbkey2le_modules"
for z in NeoZygisk-v2.4-289-release.zip TEESimulator-RS-v6.0.1-282-Release.zip v53-Integrity-Box-14-12-2026.zip; do
  if [ -f "$MOD_DIR/$z" ]; then
    "${ADB_CMD[@]}" push "$MOD_DIR/$z" "/sdcard/Download/bbkey2le_modules/$z"
  fi
done

echo ""
echo "HOAN TAT! Tren dien thoai, ban mo APatch -> vao tab Module -> chon lan luot 3 file zip trong:"
echo "  Download/bbkey2le_modules/"
echo "Sau khi nap du ca 3 file thi Khoi dong lai may (Reboot)."
