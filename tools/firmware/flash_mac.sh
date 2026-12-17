#!/usr/bin/env zsh
set -u

# Script flash lại Firmware nền Stock ACT575 cho BlackBerry KEY2 LE (bbe100) trên macOS
# Tự động sử dụng fastboot đi kèm trong tools/platform-tools/mac/ nếu máy chưa cài sẵn.

DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$DIR/../.." && pwd)"
if [ -x "$REPO_ROOT/tools/platform-tools/mac/fastboot" ]; then
  export PATH="$REPO_ROOT/tools/platform-tools/mac:$PATH"
fi

IMG="${IMG_DIR:-$DIR/img}"
FASTBOOT="${FASTBOOT_BIN:-$(command -v fastboot || echo fastboot)}"
MODE="${1:-wipe}" # wipe hoac nowipe

if [ ! -d "$IMG" ] || [ ! -f "$IMG/abl.elf" ]; then
  echo "LOI: Khong tim thay thu muc anh firmware ACT575 tai: $IMG"
  echo "Hay tai va giai nen ACT575, sau do chay:"
  echo "  IMG_DIR=/duong/dan/toi/act575/img $0 wipe"
  exit 1
fi

echo "=== Kiem tra thiet bi o che do fastboot ==="
devname=$($FASTBOOT getvar device 2>&1 | awk -F: '/device:/{print $2}' | tr -d '[:space:]')
if [ "$devname" != "bbe100" ]; then
  echo "LOI: Can thiet bi bbe100, nhung phat hien '$devname'."
  echo "Luu y: Tren MacBook nen cam qua Hub USB-C sang USB-A (USB 2.0)."
  exit 1
fi

dev_variant=$($FASTBOOT getvar variant 2>&1 | awk -F: '/variant:/{print $2}' | tr -d '[:space:]')
dev_subvariant=$($FASTBOOT getvar subvariant 2>&1 | awk -F: '/subvariant:/{print $2}' | tr -d '[:space:]')
devname_sig="$dev_subvariant"
[ -z "$dev_subvariant" ] && dev_subvariant="common"

echo "Phat hien: device=$devname variant=$dev_variant subvariant=$dev_subvariant"

if [ "$MODE" = "wipe" ]; then
  echo "=== Dang chay oem securewipe (co the mat 5-15 phut, khong rut cap) ==="
  $FASTBOOT oem securewipe || exit 1
  sleep 5
fi

slots=$($FASTBOOT getvar bootchain-slots 2>&1 | awk -F: '/bootchain-slots:/{print $2}' | tr -d '[:space:]')
if [ -z "$slots" ]; then
  echo "LOI: Khong doc duoc bien bootchain-slots"
  exit 1
fi
slot="${slots:1:1}"
echo "bootchain-slots=$slots -> flash vao khe du phong slot=$slot"

$FASTBOOT flash "tz_${slot}"         "$IMG/tz.mbn" || exit 1
$FASTBOOT flash "devcfg_${slot}"     "$IMG/devcfg.mbn" || exit 1
$FASTBOOT flash "rpm_${slot}"        "$IMG/rpm.mbn" || exit 1
$FASTBOOT flash "xbl_${slot}"        "$IMG/xbl.elf" || exit 1
$FASTBOOT flash "hyp_${slot}"        "$IMG/hyp.signed.mbn" || exit 1
$FASTBOOT flash "pmic_${slot}"       "$IMG/pmic.elf" || exit 1
$FASTBOOT flash "abl_${slot}"        "$IMG/abl.elf" || exit 1
$FASTBOOT flash "cmnlib_${slot}"     "$IMG/cmnlib.signed.mbn" || exit 1
$FASTBOOT flash "cmnlib64_${slot}"   "$IMG/cmnlib64.signed.mbn" || exit 1
$FASTBOOT flash "keymaster_${slot}"  "$IMG/keymaster64.signed.mbn" || exit 1
$FASTBOOT flash "mdtpsecapp_${slot}" "$IMG/mdtpsecapp.signed.mbn" || exit 1

echo "=== Chuyen bootchain sang $slot va khoi dong lai bootloader ==="
$FASTBOOT oem "switch-bootchain:${slot}" || exit 1
$FASTBOOT reboot bootloader || exit 1

echo "Dang cho bootloader..."
sleep 10
for i in {1..20}; do
  if $FASTBOOT devices | grep -q fastboot; then
    break
  fi
  sleep 2
done

[ -f "$IMG/boot.img${devname_sig}.sig" ] && $FASTBOOT flash bootsig "$IMG/boot.img${devname_sig}.sig"
[ -f "$IMG/recovery.img${devname_sig}.sig" ] && $FASTBOOT flash recoverysig "$IMG/recovery.img${devname_sig}.sig"
$FASTBOOT flash boot "$IMG/boot.img" || exit 1
$FASTBOOT flash recovery "$IMG/recovery.img" || exit 1
$FASTBOOT flash cache "$IMG/cache.img" || exit 1
if [ "$MODE" = "wipe" ]; then
  $FASTBOOT flash userdata "$IMG/userdata.img" || exit 1
fi
$FASTBOOT flash modem "$IMG/NON-HLOS-${dev_variant}.bin" || exit 1
$FASTBOOT flash dsp "$IMG/dspso.bin" || exit 1
$FASTBOOT flash bluetooth "$IMG/BTFM.bin" || exit 1
$FASTBOOT flash vendor "$IMG/vendor.img" || exit 1
$FASTBOOT flash system "$IMG/system.img" || exit 1
if [ -f "$IMG/oem_${dev_subvariant}.img" ]; then
  $FASTBOOT flash oem "$IMG/oem_${dev_subvariant}.img" || exit 1
else
  echo "Bo qua oem_${dev_subvariant}.img khong ton tai (binh thuong voi subvariant=$dev_subvariant)"
fi

echo "=== Khoi dong lai bootloader cho buoc tiep theo ==="
$FASTBOOT reboot bootloader || exit 1
sleep 10
echo "HOAN TAT ($MODE)"
