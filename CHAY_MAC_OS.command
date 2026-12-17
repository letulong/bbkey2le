#!/usr/bin/env bash
set -euo pipefail

# File chay 1-cham cho nguoi dung macOS (chi can bam dup chuot trong Finder)

REPO="$(cd "$(dirname "$0")" && pwd)"
export PATH="$REPO/tools/platform-tools/mac:$PATH"
chmod +x "$REPO/tools/platform-tools/mac/"* "$REPO/tools/unlock/kibo-mac" "$REPO/scripts/"*.sh "$REPO/tools/volte-pdc/"*.sh "$REPO/tools/keylayout/"*.sh "$REPO/tools/firmware/"*.sh 2>/dev/null || true

pause_enter() {
  echo ""
  printf "Nhan phim Enter de quay lai menu..."
  read -r _
}

while true; do
  clear
  echo "================================================================"
  echo "  BLACKBERRY KEY2 LE (BBE100-4) - CONG CU CAI DAT & TOI UU"
  echo "  (Giao dien LineageOS 22.2 goc - Android 15)"
  echo "================================================================"
  echo "Chon thao tac bang cach go so tu 1 den 8 roi nhan Enter:"
  echo ""
  echo "  [1] Kiem tra may da ket noi ADB / Fastboot chua"
  echo "  [2] Mo khoa Bootloader bang kibo-mac (may dang o Fastboot)"
  echo "  [3] Cai BlackBerry Keyboard + APatch + chep 3 module Play Integrity"
  echo "  [4] Cai Fix VoLTE Viettel vao /vendor (chay 1 lan, nho cap Root)"
  echo "  [5] Bat Space sang man + Toi uu Pin + Debloat + Chan OTA (chay tat ca)"
  echo "  [6] Khoi dong lai may (adb reboot)"
  echo "  [7] Kiem tra trang thai VoLTE, Space Wake va Suc khoe may"
  echo "  [8] Tat Che do nha phat trien + khoa muot 0.25x + tat USB Debug"
  echo "  [0] Thoat"
  echo "================================================================"
  printf "Nhap lua chon cua ban [0-8]: "
  read -r choice

  case "$choice" in
    1)
      echo ""
      echo "--- Thiet bi ADB ---"
      adb devices -l || true
      echo "--- Thiet bi Fastboot ---"
      fastboot devices || true
      pause_enter
      ;;
    2)
      echo ""
      echo "CANH BAO: Mo khoa Bootloader se xoa du lieu neu may chua tung unlock."
      echo "Dam bao dien thoai dang o man hinh Fastboot va da cam cap USB."
      printf "Ban chac chan muon chay kibo-mac unlock? (y/N): "
      read -r yn
      if [[ "${yn:-}" =~ ^[Yy]$ ]]; then
        "$REPO/tools/unlock/kibo-mac" devinfo || true
        "$REPO/tools/unlock/kibo-mac" unlock || true
      fi
      pause_enter
      ;;
    3)
      echo ""
      bash "$REPO/scripts/00_install_apps_and_modules.sh" || true
      pause_enter
      ;;
    4)
      echo ""
      bash "$REPO/tools/volte-pdc/install_volte_vendor.sh" || true
      pause_enter
      ;;
    5)
      echo ""
      bash "$REPO/tools/keylayout/enable_space_wake.sh" || true
      bash "$REPO/scripts/01_debloat.sh" || true
      bash "$REPO/scripts/02_optimize_battery_and_speed.sh" || true
      bash "$REPO/scripts/03_block_ota.sh" || true
      echo ""
      echo "DA XONG! Hay chon muc [6] de khoi dong lai may."
      pause_enter
      ;;
    6)
      echo ""
      adb reboot || true
      echo "Da gui lenh khoi dong lai may. Hay cho may len song (~60 giay)."
      pause_enter
      ;;
    7)
      echo ""
      bash "$REPO/scripts/99_verify_health.sh" || true
      pause_enter
      ;;
    8)
      echo ""
      bash "$REPO/scripts/04_finalize_hide_dev_options.sh" || true
      pause_enter
      ;;
    0)
      exit 0
      ;;
    *)
      echo "Lua chon khong hop le."
      sleep 1
      ;;
  esac
done
