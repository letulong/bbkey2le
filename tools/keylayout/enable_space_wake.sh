#!/usr/bin/env bash
set -euo pipefail

# Gắn cờ WAKE cho phím Space vật lý (key 57) trong /vendor/usr/keylayout/stmpe*.kl
# Giúp nhấn phím Space bằng bất kỳ ngón tay nào cũng tự bật sáng màn hình.

DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$DIR/../.." && pwd)"
source "$REPO_ROOT/scripts/_adb_env.sh"

check_adb_ready

"${ADB_CMD[@]}" shell "su -c '
set -e
mount -o rw,remount /vendor
for f in /vendor/usr/keylayout/stmpe.kl /vendor/usr/keylayout/stmpe_azerty.kl /vendor/usr/keylayout/stmpe_qwertz.kl; do
  if [ -f \"\$f\" ]; then
    sed -i -E \"s/^key 57[[:space:]]+SPACE.*$/key 57    SPACE             WAKE/\" \"\$f\"
    chmod 644 \"\$f\"
    chown root:root \"\$f\"
    restorecon \"\$f\" 2>/dev/null || chcon u:object_r:vendor_keylayout_file:s0 \"\$f\"
  fi
done
grep -n \"key 57\" /vendor/usr/keylayout/stmpe*.kl
ls -laZ /vendor/usr/keylayout/stmpe*.kl
sync
mount -o ro,remount /vendor
'"

echo ""
echo "Da cap nhat phim Space sang man hinh! Hay khoi dong lai may (adb reboot) de ap dung."
