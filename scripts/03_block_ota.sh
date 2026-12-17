#!/usr/bin/env bash
set -euo pipefail

# Chặn cập nhật OTA trên LineageOS + Google Play Services để không mất bản vá VoLTE & bàn phím trong /vendor

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/_adb_env.sh"

check_adb_ready

"${ADB_CMD[@]}" shell "su -c '
set -e
mount -o rw,remount /

if [ -f /system/system_ext/priv-app/Updater/Updater.apk ]; then
  mv /system/system_ext/priv-app/Updater/Updater.apk /system/system_ext/priv-app/Updater/Updater.apk.disabled
  echo \"Da vo hieu hoa Updater.apk -> Updater.apk.disabled\"
fi

if ! grep -q \"^lineage.updater.uri=\" /system/build.prop; then
  printf \"\n# Chan kiem tra OTA LineageOS\nlineage.updater.uri=http://127.0.0.1:1/\n\" >> /system/build.prop
  echo \"Da them lineage.updater.uri vao /system/build.prop\"
fi
chmod 0600 /system/build.prop
chcon u:object_r:system_file:s0 /system/build.prop

sync
mount -o ro,remount /

pm disable com.google.android.gms/.update.SystemUpdateActivity >/dev/null 2>&1 || true
pm disable com.google.android.gms/.update.SystemUpdateService >/dev/null 2>&1 || true
pm disable com.google.android.gms/.update.SystemUpdateGcmTaskService >/dev/null 2>&1 || true
pm disable com.google.android.gms/.update.SystemUpdatePersistentListenerService >/dev/null 2>&1 || true
setprop persist.vendor.recovery_update false
'"

echo "Hoan tat chan cap nhat OTA!"
