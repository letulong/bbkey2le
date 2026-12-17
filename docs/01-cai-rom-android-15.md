# Bước 1: Unlock Bootloader & Cài Android 15 (LineageOS 22.2)

> **CẢNH BÁO TRƯỚC KHI LÀM:**
> 1. Quá trình Mở khóa Bootloader (Phần B) và Format Data (Phần C) sẽ **xóa sạch toàn bộ dữ liệu trên máy**. Hãy chắc chắn bạn đã sao lưu xong trước khi gõ lệnh.
> 2. **TUYỆT ĐỐI KHÔNG KHÓA LẠI BOOTLOADER (`lock bootloader`)** sau khi đã cài LineageOS hoặc root APatch. Làm vậy sẽ khiến máy không thể khởi động.

**Mục tiêu của Bước 1:** Đưa KEY2 LE lên nền Firmware chuẩn -> Mở khóa Bootloader -> Nạp Android 15 LineageOS 22.2 + Google Play -> Cài xong Bàn phím BlackBerry gốc và ứng dụng APatch.

---

## Phần A: Đưa máy về nền Firmware Stock `ACT575` (Chỉ làm nếu cần)

LineageOS 22.2 hoạt động ổn định nhất (đúng modem, phân vùng, bootloader) trên nền phần mềm gốc **`ACT575`**.

- **Khi nào được bỏ qua Phần A?** Nếu KEY2 LE của bạn đang chạy bản Android 8.1 mới nhất (`ACT575` - có thể kiểm tra trong *Cài đặt -> Giới thiệu điện thoại -> Số bản dựng*). Hãy chuyển thẳng xuống **Phần B**.
- **Khi nào bắt buộc phải làm Phần A?** Nếu máy đang ở bản cũ hơn (ví dụ `ACQ160`...) hoặc bạn từng thử up ROM nhưng bị treo logo / lỗi mất sóng / lỗi không vào được Recovery.

**Các thao tác thực hiện:**
1. Tải và giải nén gói Firmware `KEY2LE_ACT575_all.7z` để lấy thư mục `img/` (bên trong chứa các file `.img`, `.mbn`, `.bin` của bản gốc).
2. Tắt nguồn điện thoại hẳn, giữ chặt **Giảm âm lượng (`Vol-`) + nút Nguồn** để vào màn hình **Bootloader (Fastboot)**.
3. Cắm cáp vào máy tính (trên MacBook nhớ cắm qua **Hub USB-A**). Chọn số **`[1]`** trên Menu xem mục `--- Thiet bi Fastboot ---` có hiện mã máy chưa.
4. Chạy nạp nền `ACT575`:
   - **Trên macOS:** Mở Terminal tại thư mục `bbkey2le`, gõ lệnh sau (thay đúng đường dẫn tới thư mục `img` của bạn, có thể kéo thả thư mục `img` vào sau dấu `=`):
     ```bash
     IMG_DIR="/duong/dan/toi/thu/muc/img" ./tools/firmware/flash_mac.sh wipe
     ```
   - **Trên Windows:** Chép file `tools\firmware\flashall.bat` vào nằm **bên trong** thư mục `img\` (hoặc ngay ngang hàng theo cấu trúc gói `KEY2LE_ACT575_all` đi kèm), rồi bấm đúp chạy `flashall.bat`.
5. Chờ máy chạy xong (khoảng 3–5 phút) và tự khởi động lên Android 8.1 nền `ACT575`. Sau đó đưa máy lại về **Bootloader** để sang Phần B.

---

## Phần B: Mở khóa Bootloader (Unlock) bằng công cụ `kibo`

Bootloader của BlackBerry KEY2 LE mặc định bị hãng khóa bằng cơ chế riêng, lệnh chuẩn `fastboot flashing unlock` sẽ báo lỗi. Cộng đồng sử dụng công cụ **`kibo`** (đã có sẵn trong `tools/unlock/`).

> **Lưu ý về nền tảng máy tính khi chạy `kibo`:**
> - **macOS Apple Silicon (M1/M2/M3/M4):** Đã đóng gói sẵn `kibo-mac` và tích hợp ngay vào mục **`[2]`** trong `CHAY_MAC_OS.command`.
> - **Linux x86_64:** Dùng sẵn file chạy `./tools/unlock/kibo unlock`.
> - **Windows / Mac Intel:** Không chạy trực tiếp file `kibo-mac` (bản dựng ARM64). Bạn có thể tự biên dịch từ mã nguồn `tools/unlock/kibo-src/` (hỗ trợ `CMake` + `toolchain/mingw64.cmake`) hoặc mượn máy Mac chip M / máy Linux chạy riêng bước Unlock này trong 30 giây.

**Các bước thao tác (ví dụ trên macOS Menu 1 chạm):**
1. Tắt nguồn điện thoại -> giữ **Giảm âm lượng (`Vol-`) + nút Nguồn** để vào màn hình **Bootloader (Fastboot)**.
2. Cắm cáp vào máy tính (trên Mac cắm qua Hub USB-A).
3. Mở `CHAY_MAC_OS.command`:
   - Trước tiên gõ **`1`** + `Enter` kiểm tra xem mục `Fastboot` đã hiện mã máy chưa.
   - Khi đã thấy máy, gõ **`2`** + `Enter` (`Mo khoa Bootloader bang kibo-mac`).
   - Máy hỏi xác nhận `Ban chac chan muon chay kibo-mac unlock? (y/N):` -> gõ **`y`** rồi nhấn **`Enter`**.
4. Nhìn màn hình điện thoại: Khi hiện màn hình hỏi xác nhận Unlock Bootloader, bấm phím âm lượng di chuyển tới **Yes** -> bấm **nút Nguồn** để đồng ý.
5. Máy sẽ tự xóa sạch dữ liệu và khởi động lại.
6. **Kiểm tra chắc chắn đã mở khóa thành công:** Tắt máy hoặc dùng cáp đưa máy lại vào **Fastboot**, chạy lệnh:
   ```bash
   ./tools/platform-tools/mac/fastboot getvar unlocked
   ```
   Thấy báo **`unlocked: yes`** là đã mở khóa hoàn tất!

---

## Phần C: Nạp Recovery và Cài ROM LineageOS 22.2 + MindTheGapps 15

1. **Giải nén file ROM `LOS22_Key2LE_ZKrab-v1.24a.zip`** bạn đã tải ở Bước 0 ra một thư mục riêng. Bên trong có 3 file bạn cần dùng:
   - `recovery.img` (dùng ngay ở bước dưới)
   - `lineage-22.2-20261209-UNOFFICIAL-zkrab-v1.24a-luna.zip` (tên có thể khác ngày phát hành nếu bạn tải bản mới hơn)
   - `boot.img` (**giữ kỹ file này**, không xóa, sẽ dùng ở Bước 2 để vá Root APatch).
2. Đưa KEY2 LE vào **Bootloader (Fastboot)** và cắm cáp vào máy tính.
3. **Nạp Lineage Recovery:**
   - **Trên macOS:** Mở Terminal trong thư mục `bbkey2le`, gõ dòng lệnh dưới đây (gõ xong nhớ có **1 dấu cách ở cuối**, rồi **kéo thả file `recovery.img`** từ Finder vào cửa sổ Terminal để nó tự điền đường dẫn, sau đó bấm `Enter`):
     ```bash
     ./tools/platform-tools/mac/fastboot flash recovery "/duong/dan/toi/recovery.img"
     ```
   - **Trên Windows:** Mở Command Prompt / PowerShell tại thư mục `bbkey2le`, gõ tương tự bằng `.\tools\platform-tools\windows\fastboot.exe flash recovery "duong\dan\toi\recovery.img"`.
   - Thấy báo `OKAY` / `Finished` là xong.
4. **Chuyển sang màn hình Recovery:**
   - Ngay tại màn hình Bootloader trên điện thoại, bấm phím `Vol-` di chuyển vệt sáng tới dòng **Reboot into Recovery** -> bấm **nút Nguồn**.
   - *(Nếu máy lỡ tự khởi động vào màn hình khác: giữ nút Nguồn tắt hẳn, rồi giữ chặt **Tăng âm lượng `Vol+` + nút Nguồn** cho tới khi hiện logo Lineage Recovery).*
5. **Xóa sạch phân vùng cũ (Format Data) và bật chế độ nhận file qua cáp:**
   - Trong Lineage Recovery, dùng phím `Vol+` / `Vol-` để lên xuống, phím **Nguồn** để chọn:
     1. Chọn **Factory reset** -> **Format data/factory reset** -> chọn **Format data** để xác nhận. Chờ vài giây báo `Data wipe complete`.
     2. Bấm mũi tên quay lại màn hình chính của Recovery -> chọn **Apply update** -> chọn **Apply from ADB**.
   - Lúc này điện thoại sẽ hiện chữ `Now send the package you want to apply to the device with "adb sideload <filename>"...`.
6. **Nạp file ROM Android 15 (ADB Sideload):**
   - Trên máy tính, chạy lệnh (kéo thả file `lineage-22.2-...-luna.zip` vào sau chữ `adb sideload `):
     - macOS:
       ```bash
       ./tools/platform-tools/mac/adb sideload "/duong/dan/toi/lineage-22.2-20261209-UNOFFICIAL-zkrab-v1.24a-luna.zip"
       ```
     - Windows:
       ```bat
       .\tools\platform-tools\windows\adb.exe sideload "duong\dan\toi\lineage-22.2-20261209-UNOFFICIAL-zkrab-v1.24a-luna.zip"
       ```
   - **Lưu ý cực kỳ quan trọng khi chạy tới ~47%:** Thanh chạy trên máy tính dừng lại ở `47%` (đó là bình thường của ADB sideload trên Recovery!). Nhìn lên **màn hình điện thoại**, nếu thấy thông báo *"Signature verification failed"* (xác nhận chữ ký không khớp) và hỏi `Install anyway?` -> dùng phím âm lượng chọn **Yes** rồi bấm nút Nguồn để máy cài tiếp.
7. **KHÔNG ĐƯỢC BẤM `Reboot system now` NGAY LÚC NÀY!**
   - Sau khi nạp ROM xong và quay lại màn hình Recovery:
   - Chọn **Advanced** -> **Reboot to recovery** (máy khởi động lại và tự vào lại Lineage Recovery — thao tác này bắt buộc để chuyển sang slot phân vùng vừa nạp trước khi cài Google Apps).
8. **Nạp gói Google Play (`MindTheGapps 15`):**
   - Khi đã vào lại màn hình Recovery, chọn tiếp **Apply update** -> **Apply from ADB**.
   - Trên máy tính chạy lệnh (kéo thả file `MindTheGapps-15.0.0-arm64-*.zip`):
     ```bash
     ./tools/platform-tools/mac/adb sideload "/duong/dan/toi/MindTheGapps-15.0.0-arm64-20260915_032013.zip"
     ```
     *(Windows thay bằng `.\tools\platform-tools\windows\adb.exe sideload ...`)*.
   - Trên điện thoại nếu hỏi xác nhận chữ ký (`Signature verification failed`), tiếp tục chọn **Yes**.
9. Sau khi báo cài xong (`Install completed with status 0`), chọn **Reboot system now**.
   - Lần khởi động đầu tiên lên Android 15 sẽ mất khoảng **1–2 phút**. Chờ máy vào màn hình chào mừng *Welcome*.

---

## Phần D: Thiết lập sơ bộ & Cài BlackBerry Keyboard + APatch bằng Menu 1 chạm

1. Trên điện thoại, bấm qua các bước thiết lập ban đầu của Android 15 (kết nối Wi-Fi; có thể đăng nhập Google ngay hoặc bỏ qua đăng nhập sau).
2. Vào **Cài đặt -> Giới thiệu điện thoại -> bấm 7 lần Số bản dựng** -> bật lại **Gỡ lỗi USB (USB debugging)** giống y như [Bước 0](00-bat-dau-cho-nguoi-moi.md#3-cách-bật-gỡ-lỗi-usb-usb-debugging-trên-blackberry-key2-le).
3. Cắm cáp nối điện thoại với máy tính -> bấm **Cho phép (Allow)** bảng hỏi Gỡ lỗi USB trên điện thoại.
4. Mở Menu 1 chạm trên máy tính:
   - **Trên macOS (`CHAY_MAC_OS.command`):** Gõ số **`3`** -> nhấn `Enter` (`Cai BlackBerry Keyboard + APatch + chep 3 module Play Integrity`).
   - **Trên Windows (`CHAY_WINDOWS.bat`):** Gõ số **`2`** -> nhấn `Enter`.
5. Chờ khoảng 10 giây, công cụ sẽ tự động làm 3 việc cùng lúc:
   - Cài **BlackBerry Keyboard** nguyên bản (tự vượt qua cảnh báo targetSdk của Android 15) và đặt sẵn làm bàn phím mặc định.
   - Cài sẵn ứng dụng **APatch** để chuẩn bị cho Bước 2.
   - Chép sẵn 3 file module Play Integrity vào bộ nhớ điện thoại tại thư mục **`Download/bbkey2le_modules/`**.
6. **Chỉnh nhanh bộ gõ Tiếng Việt cho phím cứng (trên điện thoại):**
   - Mở **Cài đặt -> Hệ thống -> Bàn phím -> Bàn phím trên màn hình -> BlackBerry Keyboard** (hoặc vào mục Bàn phím vật lý -> Ngôn ngữ gõ) để thêm bộ gõ **Tiếng Việt (Telex / VNI)** theo thói quen của bạn.

---

## Lỗi hay gặp ở Bước 1 & Cách xử lý

- **Sideload đứng ở 47% mãi không nhúc nhích:** Trên máy tính 47% nghĩa là đã truyền xong gói sang bộ nhớ tạm của điện thoại. Hãy nhìn màn hình điện thoại xem máy có đang đợi bạn bấm **Yes** ở màn hình *Signature verification failed* không, hoặc chờ 1–2 phút để điện thoại giải nén cài đặt.
- **Vào Android 15 xong bị thiếu CH Play (Play Store):** Nguyên nhân do quên bước **Advanced -> Reboot to recovery** giữa lúc nạp ROM và nạp GApps. Hãy vào lại Recovery, **Format data**, sau đó nạp lại ROM -> **Reboot to recovery** -> nạp lại `MindTheGapps` -> **Reboot system now**.

---

**Bước tiếp theo ->** [Bước 2: Root Kernel bằng APatch & Cài Play Integrity (dùng App Ngân hàng)](02-root-apatch-play-integrity.md)
