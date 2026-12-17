# Bước 1: Unlock Bootloader & Cài Android 15 (LineageOS 22.2)

> **Cảnh báo trước khi làm:** Mở khóa Bootloader và cài ROM mới sẽ **xóa toàn bộ dữ liệu trên điện thoại** (ảnh, danh bạ, tin nhắn, app). Hãy sao lưu mọi thứ ra máy tính hoặc Google Drive trước khi bắt đầu.

---

## Phần A: Nâng hoặc Đưa máy về nền Firmware `ACT575` (Chỉ làm nếu cần)

LineageOS 22.2 chạy chuẩn nhất trên nền modem/bootloader của bản Firmware gốc **`ACT575`**.
- Nếu KEY2 LE của bạn trước đó đang chạy Android 8.1 bản mới nhất (`ACT575` / `BBE100-4`), có thể bỏ qua sang **Phần B**.
- Nếu máy đang ở bản cũ hơn (ví dụ `ACQ160`...) hoặc sau khi up ROM bị lỗi sóng / treo logo:
  1. Tải và giải nén `KEY2LE_ACT575_all.7z` lấy thư mục `img/`.
  2. Đưa điện thoại về chế độ **Fastboot (Bootloader)** (tắt nguồn, giữ **Giảm âm lượng + Nguồn**). Cắm cáp vào máy tính (trên Mac nhớ cắm qua Hub USB-A).
  3. Chạy lệnh nạp nền:
     - **Trên macOS:** Mở Terminal, kéo thả file `flash_mac.sh` vào rồi chạy:
       ```bash
       IMG_DIR="/duong/dan/toi/thu/muc/img" ./tools/firmware/flash_mac.sh wipe
       ```
     - **Trên Windows:** Chép `flashall.bat` vào cùng thư mục chứa `img/` rồi bấm đúp chạy `flashall.bat`.

---

## Phần B: Mở khóa Bootloader (Unlock) bằng công cụ `kibo`

Bootloader của BlackBerry mặc định bị khóa chặt, lệnh `fastboot flashing unlock` thông thường sẽ báo lỗi không cho mở. Cộng đồng dùng công cụ **`kibo`** (đã đóng gói sẵn trong `tools/unlock/`) để mở khóa:

1. Cắm KEY2 LE vào máy tính và đưa máy về chế độ **Fastboot (Bootloader)**.
2. **Trên macOS:**
   - Mở `CHAY_MAC_OS.command` -> chọn số **`[2]` (Mo khoa Bootloader bang kibo-mac)** -> gõ `y` và Enter.
   - *(Hoặc chạy trong Terminal: `./tools/unlock/kibo-mac unlock`)*.
3. **Trên Linux:**
   - Chạy `./tools/unlock/kibo unlock`.
4. **Trên điện thoại:** Khi máy hiện màn hình xác nhận Unlock, dùng phím âm lượng chọn **Yes** và bấm nút Nguồn. Máy sẽ tự xóa dữ liệu và khởi động lại.
5. **Kiểm tra:** Đưa máy lại Fastboot, chạy `fastboot getvar unlocked` thấy báo **`unlocked: yes`** là thành công.

> **CẢNH BÁO NGHIÊM CẤM:** Khi đã cài LineageOS hoặc root APatch, **TUYỆT ĐỐI KHÔNG BAO GIỜ LOCK LẠI BOOTLOADER**. Nếu khóa lại khi đang dùng ROM cook, máy sẽ không thể khởi động được (brick). Để dùng app ngân hàng / VNeID hãy làm theo Bước 2 (APatch + Play Integrity).

---

## Phần C: Cài Recovery và Nạp ROM LineageOS 22.2 + MindTheGapps 15

1. Giải nén file **`LOS22_Key2LE_ZKrab-v1.24a.zip`** bạn đã tải về. Bạn sẽ thấy các file:
   - `boot.img` (giữ file này lại để dùng cho Bước 2!)
   - `recovery.img`
   - `lineage-22.2-20261209-UNOFFICIAL-zkrab-v1.24a-luna.zip`
2. Đưa điện thoại về **Fastboot**, mở Terminal (hoặc Command Prompt trên Windows) chạy lệnh nạp Recovery:
   - Trên Mac dùng sẵn fastboot đi kèm:
     ```bash
     ./tools/platform-tools/mac/fastboot flash recovery "/duong/dan/toi/recovery.img"
     ```
   - *(Mẹo cho người mới trên Mac/Windows: Gõ `./tools/platform-tools/mac/fastboot flash recovery ` nhớ có dấu cách ở cuối, rồi **kéo thả** file `recovery.img` vào cửa sổ đen là nó tự điền đường dẫn, nhấn Enter!)*
3. Ngay tại màn hình Bootloader trên điện thoại, dùng phím `Vol+` / `Vol-` chọn dòng **Reboot into Recovery** (nếu máy boot thẳng lên Android thì tắt nguồn, giữ chặt `Vol+ + Nguồn` để vào Recovery).
4. Trong giao diện **Lineage Recovery**:
   - Dùng `Vol+`/`Vol-` di chuyển, bấm nút Nguồn để chọn:
     1. **Factory reset** -> **Format data/factory reset** -> xác nhận **Format data**.
     2. Quay lại menu chính chọn **Apply update** -> **Apply from ADB**.
5. Trên máy tính chạy lệnh đẩy file ROM vào điện thoại:
   ```bash
   ./tools/platform-tools/mac/adb sideload "/duong/dan/toi/lineage-22.2-20261209-UNOFFICIAL-zkrab-v1.24a-luna.zip"
   ```
   *(Chú ý: Khi điện thoại chạy được ~47% có thể màn hình đứng yên một chút rồi báo xác nhận chữ ký "Signature verification failed" -> bấm **Yes** để tiếp tục cài).*
6. **RẤT QUAN TRỌNG — Đừng bấm Reboot system ngay!**
   Sau khi nạp ROM xong:
   - Chọn **Advanced** -> **Reboot to recovery** (chờ máy tự vào lại màn hình Recovery).
7. Chọn tiếp **Apply update** -> **Apply from ADB** để nạp gói Google Play (**MindTheGapps 15**):
   ```bash
   ./tools/platform-tools/mac/adb sideload "/duong/dan/toi/MindTheGapps-15.0.0-arm64-20260915_032013.zip"
   ```
   *(Nếu hỏi "Signature verification failed", bấm **Yes**).*
8. Nạp xong -> chọn **Reboot system now**. Lần lên đầu tiên mất khoảng 1-2 phút.

---

## Phần D: Cài BlackBerry Keyboard + APatch + Chép sẵn file cho Bước 2

Sau khi vào màn hình chính Android 15 và thiết lập Wi-Fi / tài khoản Google sơ bộ:
1. Vào **Cài đặt** bật lại **Gỡ lỗi USB** (như hướng dẫn ở [Bước 0](00-bat-dau-cho-nguoi-moi.md#3-cách-bật-gỡ-lỗi-usb-usb-debugging-trên-blackberry-key2-le)).
2. Cắm cáp vào máy tính -> mở `CHAY_MAC_OS.command` (hoặc `CHAY_WINDOWS.bat`) -> chọn mục:
   - **Trên macOS:** Chọn **`[3] Cai BlackBerry Keyboard + APatch + chep 3 module Play Integrity`**
   - **Trên Windows:** Chọn **`2. Cai BlackBerry Keyboard + APatch + chep module Play Integrity`**
3. Công cụ sẽ tự động:
   - Cài **BlackBerry Keyboard** nguyên bản và đặt luôn làm bàn phím mặc định.
   - Cài sẵn app **APatch**.
   - Chép sẵn 3 file zip Play Integrity vào thư mục `Download/bbkey2le_modules/` trên điện thoại.
4. *(Mẹo chỉnh trên điện thoại)*: Mở **Cài đặt -> Hệ thống -> Bàn phím -> Bàn phím trên màn hình**: đảm bảo **BlackBerry Keyboard** đang bật; trong phần cài đặt ngôn ngữ của BlackBerry Keyboard thêm bộ gõ **Tiếng Việt Telex/VNI** tùy thói quen của bạn.
