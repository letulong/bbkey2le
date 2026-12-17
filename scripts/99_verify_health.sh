#!/usr/bin/env bash
set -euo pipefail

# Kiểm tra toàn diện trạng thái máy KEY2 LE sau khi cài đặt & tối ưu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/_adb_env.sh"

check_adb_ready

"${ADB_CMD[@]}" shell "su -c '
echo \"=== 1. THONG TIN ROM & RAM ===\"
getprop ro.lineage.version
getprop ro.build.fingerprint
grep -E \"MemTotal|MemAvailable\" /proc/meminfo

echo \"=== 2. DICH VU VIETTEL VOLTE (/vendor) ===\"
ls -laZ /vendor/bin/viettel_volte_pdc /vendor/etc/init/viettel_volte.rc 2>&1 || true
getprop | grep -E \"init\.svc\.vendor\.(viettel|ims|qcril)\"

echo \"=== 3. TRANG THAI DANG KY IMS / VOLTE ===\"
dumpsys telephony.registry | grep -iE \"IMS_REGISTRATION_STATE|isVolteEnabled|mOperatorAlphaLong\" | head -n 10
logcat -b radio -d | grep -iE \"IMS_REGISTRATION_STATE|isVolteEnabled\" | tail -n 5

echo \"=== 4. QRTR SERVICES (18=IMS, 33=IMSA, 36=PDC) ===\"
/vendor/bin/qrtr-lookup 2>/dev/null | grep -E \"^[[:space:]]*(18|33|36)[[:space:]]\" || true

echo \"=== 5. PHIM SPACE WAKE & BAN PHIM ===\"
grep -n \"key 57\" /vendor/usr/keylayout/stmpe.kl
dumpsys input | grep -A 5 \"stmpe_keypad\" | head -n 12
echo \"Ban phim mac dinh: \$(settings get secure default_input_method)\"

echo \"=== 6. ANIMATION, DOZE & OTA ===\"
echo \"Animation: \$(settings get global window_animation_scale) / \$(settings get global transition_animation_scale) / \$(settings get global animator_duration_scale)\"
echo \"Doze: \$(settings get global device_idle_constants)\"
dumpsys deviceidle whitelist | grep -v \"^system\"
ls -la /system/system_ext/priv-app/Updater/ 2>&1 || true
'"
