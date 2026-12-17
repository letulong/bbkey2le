#!/usr/bin/env bash
set -euo pipefail

# Tối ưu pin, Doze cân bằng và độ mượt phản hồi trên KEY2 LE (Android 15 - LineageOS 22.2)

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/_adb_env.sh"

check_adb_ready

echo "=== [1/4] Cau hinh Doze can bang & App Standby ==="
"${ADB_CMD[@]}" shell "su -c '
settings put global device_idle_constants \"light_after_inactive_to=180000,inactive_to=600000,sensing_to=0,locating_to=0,motion_inactive_to=60000,idle_after_inactive_to=600000,idle_to=3600000,idle_factor=2.0,max_idle_to=21600000\"

dumpsys deviceidle whitelist +com.android.dialer >/dev/null 2>&1 || true
dumpsys deviceidle whitelist +com.android.messaging >/dev/null 2>&1 || true
if pm list packages | grep -qx \"package:com.zing.zalo\"; then
  dumpsys deviceidle whitelist +com.zing.zalo >/dev/null 2>&1 || true
  am set-standby-bucket com.zing.zalo active || true
fi

if pm list packages | grep -qx \"package:com.blackberry.keyboard\"; then
  am set-standby-bucket com.blackberry.keyboard active || true
fi

if pm list packages | grep -qx \"package:com.google.android.apps.docs\"; then
  cmd appops set com.google.android.apps.docs RUN_ANY_IN_BACKGROUND ignore || true
  cmd appops set com.google.android.apps.docs RUN_IN_BACKGROUND ignore || true
  am set-standby-bucket com.google.android.apps.docs restricted || true
fi
'"

echo "=== [2/4] Cho phep ung dung Goi dien hien toan man hinh khi khoa may ==="
"${ADB_CMD[@]}" shell "su -c '
cmd appops set com.android.dialer USE_FULL_SCREEN_INTENT allow || true
'"

echo "=== [3/4] Toi uu cam bien & ban phim vat ly ==="
"${ADB_CMD[@]}" shell "su -c '
settings put secure wake_gesture_enabled 0
settings put secure double_tap_to_wake 0
settings put system keyboard_pin_input 1
settings put system keyboard_vibration_enabled 0
settings put system keyboard_backlight_timeout 2000
settings put system keyboard_adaptive_brightness 1
settings put system keyboard_backlight_high_brightness_off 1
settings put system keyboard_backlight_only_when_pressed 1
'"

echo "=== [4/4] Don bo nho dem & toi uu o cung (fstrim) ==="
"${ADB_CMD[@]}" shell "su -c '
sm fstrim || true
pm trim-caches 512M || true
'"

echo "Hoan tat toi uu pin va hieu nang!"
