#!/usr/bin/env bash
set -euo pipefail

# Cài đặt dịch vụ tự nạp VoLTE Viettel (MCFG CMCC_HK) vào phân vùng /vendor trên KEY2 LE

DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$DIR/../.." && pwd)"
source "$REPO_ROOT/scripts/_adb_env.sh"

BIN_PATH="$DIR/bin/viettel_volte_pdc"
RC_PATH="$DIR/vendor/viettel_volte.rc"

if [ ! -f "$BIN_PATH" ]; then
  echo "Chua thay binary tai $BIN_PATH, dang tu dong bien dich..."
  bash "$DIR/build_all.sh"
fi

check_adb_ready

echo "=== Kiem tra quyen root (su) ==="
"${ADB_CMD[@]}" shell "su -c 'id'" | grep -q "uid=0" || {
  echo "LOI: Thiet bi chua co quyen root (su). Hay cai APatch va cap quyen root cho Shell truoc."
  exit 1
}

echo "=== Day binary & init script len /data/local/tmp ==="
"${ADB_CMD[@]}" push "$BIN_PATH" /data/local/tmp/viettel_volte_pdc
"${ADB_CMD[@]}" push "$RC_PATH" /data/local/tmp/viettel_volte.rc

echo "=== Nhung vao /vendor voi chuan quyen & nhan SELinux u:object_r:qrtr_exec:s0 ==="
"${ADB_CMD[@]}" shell "su -c '
set -e
mount -o rw,remount /vendor

cp /data/local/tmp/viettel_volte_pdc /vendor/bin/viettel_volte_pdc
chown root:shell /vendor/bin/viettel_volte_pdc
chmod 0755 /vendor/bin/viettel_volte_pdc
chcon u:object_r:qrtr_exec:s0 /vendor/bin/viettel_volte_pdc

cp /data/local/tmp/viettel_volte.rc /vendor/etc/init/viettel_volte.rc
chown root:root /vendor/etc/init/viettel_volte.rc
chmod 0644 /vendor/etc/init/viettel_volte.rc
chcon u:object_r:vendor_configs_file:s0 /vendor/etc/init/viettel_volte.rc

if ! grep -q \"viettel_volte_pdc\" /vendor/etc/selinux/vendor_file_contexts; then
  printf \"\n/(vendor|system/vendor)/bin/viettel_volte_pdc\t\tu:object_r:qrtr_exec:s0\n\" >> /vendor/etc/selinux/vendor_file_contexts
fi
chcon u:object_r:vendor_configs_file:s0 /vendor/etc/selinux/vendor_file_contexts

rm -f /data/local/tmp/viettel_volte_pdc /data/local/tmp/viettel_volte.rc
sync
mount -o ro,remount /vendor

ls -laZ /vendor/bin/viettel_volte_pdc /vendor/etc/init/viettel_volte.rc
'"

echo ""
echo "Cai dat VoLTE Viettel vao /vendor thanh cong!"
echo "Hay khoi dong lai may (adb reboot) va cho khoang 60 giay de nhan song VoLTE."
