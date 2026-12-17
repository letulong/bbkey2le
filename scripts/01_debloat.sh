#!/usr/bin/env bash
set -euo pipefail

# Tắt các ứng dụng hệ thống thừa và dịch vụ thu thập dữ liệu (Telemetry) trên LineageOS 22.2 KEY2 LE.
# Chỉ dùng `pm disable-user --user 0` (không xóa APK), có thể bật lại bất kỳ lúc nào bằng `pm enable`.
# Lưu ý: giữ nguyên `com.android.nfc` bật (chỉ tắt công tắc NFC trong Cài đặt) để tránh tiến trình persistent khởi động lại liên tục.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/_adb_env.sh"

check_adb_ready

echo "=== [1/2] Dang tat cac ung dung thua & dich vu quang cao/thu thap du lieu ==="
PACKAGES=(
  "com.google.android.apps.wellbeing"
  "com.google.android.feedback"
  "com.google.android.marvin.talkback"
  "com.google.android.partnersetup"
  "com.google.android.projection.gearhead"
  "com.android.adservices.api"
  "com.android.ondevicepersonalization.services"
  "com.android.federatedcompute.services"
  "com.android.dreams.basic"
  "com.android.dreams.phototable"
  "com.android.egg"
  "com.android.bookmarkprovider"
  "com.android.DeviceAsWebcam"
  "com.android.apps.tag"
  "com.android.fmradio"
  "com.caf.fmradio"
  "org.lineageos.jelly"
  "org.lineageos.audiofx"
  "org.lineageos.backgrounds"
  "com.stevesoltys.seedvault"
  "org.calyxos.backup.contacts"
)

"${ADB_CMD[@]}" shell "
for pkg in ${PACKAGES[*]}; do
  if pm list packages | grep -qx \"package:\${pkg}\"; then
    pm disable-user --user 0 \"\$pkg\" >/dev/null 2>&1 && echo \"Da tat: \$pkg\" || echo \"Bo qua: \$pkg\"
  fi
done
"

echo ""
echo "=== [2/2] Tuy chon: Tat ban phim ao AOSP & Google Voice Typing neu ban chi dung BlackBerry Keyboard ==="
printf "Chi giu lai BlackBerry Keyboard va tat 2 ban phim ao kia? (y/N): "
read -r ans || true
if [[ "${ans:-}" =~ ^[Yy]$ ]]; then
  "${ADB_CMD[@]}" shell "
    pm disable-user --user 0 com.android.inputmethod.latin 2>/dev/null || true
    pm disable-user --user 0 com.google.android.tts 2>/dev/null || true
    echo 'Ban phim con hoat dong:'
    ime list -a | grep 'mId='
  "
fi

echo "Hoan tat debloat an toan!"
