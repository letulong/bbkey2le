# Tự động tìm công cụ adb và fastboot đi kèm trong thư mục dự án (không cần cài ngoài trên macOS)
_ENV_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$_ENV_DIR/.." && pwd)"

if [ "$(uname -s)" = "Darwin" ] && [ -x "$REPO_ROOT/tools/platform-tools/mac/adb" ]; then
  export PATH="$REPO_ROOT/tools/platform-tools/mac:$PATH"
fi

if ! command -v adb >/dev/null 2>&1; then
  echo "LOI: Khong tim thay lenh adb."
  echo " - Tren macOS: kiem tra thu muc tools/platform-tools/mac/"
  echo " - Tren Windows/Linux: cai Android Platform Tools va them vao PATH."
  exit 1
fi

ADB_SERIAL="${ADB_SERIAL:-}"
ADB_CMD=(adb)
[ -n "$ADB_SERIAL" ] && ADB_CMD=(adb -s "$ADB_SERIAL")

check_adb_ready() {
  echo "Dang kiem tra ket noi dien thoai qua ADB..."
  local dev_line
  dev_line="$("${ADB_CMD[@]}" devices | awk 'NR>1 && $1!="" {print $1" "$2; exit}')"
  if [ -z "$dev_line" ]; then
    echo "CHUA THAY DIEN THOAI!"
    echo "Hay kiem tra:"
    echo "  1. Da bat 'Go loi USB' (USB Debugging) trong Tuy chon nha phat trien chua?"
    echo "  2. Cam lai cap USB (neu dung Mac, thu doi cong hoac qua Hub USB)."
    return 1
  fi
  if echo "$dev_line" | grep -q "unauthorized"; then
    echo "DIEN THOAI DANG CHO XAC NHAN!"
    echo "Hay mo man hinh dien thoai -> Tich 'Luon cho phep tu may tinh nay' -> Bam CHO PHEP (Allow)."
    return 1
  fi
  echo "Da ket noi: $dev_line"
  return 0
}
