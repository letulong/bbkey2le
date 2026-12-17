# Bước 0: Chuẩn bị cho người mới (Low-tech) trước khi làm

Nếu bạn chưa từng cài ROM hay dùng dòng lệnh bao giờ, hãy đọc kỹ trang này và chuẩn bị đủ đồ nghề trong 5 phút. Làm đúng khâu chuẩn bị giúp bạn tránh tới 99% lỗi vặt ở các bước sau.

> **Mục tiêu của Bước 0:** Cắm BlackBerry KEY2 LE vào máy tính, chạy Menu 1 chạm chọn số `[1]` và thấy màn hình báo chữ **`device`** (kết nối thành công).

---

## 1. Bạn cần chuẩn bị những gì trên bàn làm việc?

1. **Điện thoại BlackBerry KEY2 LE (`BBE100-4`):**
   - Sạc pin tối thiểu **60% trở lên** để tránh sập nguồn giữa chừng khi nạp ROM.
   - Đã **sao lưu hết ảnh, danh bạ, tin nhắn Zalo, dữ liệu ngân hàng** sang máy tính hoặc Google Drive (vì Bước 1 sẽ xóa sạch toàn bộ dữ liệu).
   - Nên lắp sẵn **SIM Viettel vào khe SIM 1** (khe 1 là mặc định `slot 0` cho phần Fix VoLTE ở Bước 3).
2. **Máy tính (macOS hoặc Windows) và Cáp kết nối tốt:**
   - **Rất quan trọng nếu dùng MacBook:** Với chế độ bật nguồn bình thường (`ADB`), dây Type-C sang Type-C cắm thẳng nhận tốt. Nhưng khi vào màn hình đen **Bootloader / Fastboot**, cổng USB-C của MacBook thường gây treo giao tiếp với chip Snapdragon 660. Hãy chuẩn bị sẵn **Hub USB-C sang USB-A (ưu tiên cổng USB 2.0)** và một sợi cáp **USB-A sang USB-C** truyền được dữ liệu (không dùng cáp chỉ sạc).
3. **Thư mục công cụ `bbkey2le` đã tải về máy tính:**
   - Trên trang GitHub, bấm nút xanh **Code -> Download ZIP** (hoặc `git clone`).
   - Giải nén ra vị trí dễ tìm, tốt nhất là đặt ngay ngoài **Desktop** (để có đường dẫn gọn như `Desktop/bbkey2le`, tránh đặt trong thư mục tên tiếng Việt có dấu hoặc quá sâu).
4. **2 file lớn cần tải riêng đặt chung vào thư mục tải về:**
   - File ROM: **`LOS22_Key2LE_ZKrab-v1.24a.zip`** (tải bản mới nhất tại https://github.com/Lineage-BBKey2LE/distribution/releases/latest). Sau khi giải nén file này ra, bạn sẽ có 3 file quan trọng: `boot.img`, `recovery.img`, và `lineage-22.2-...-luna.zip`.
   - File Google Apps: **`MindTheGapps-15.0.0-arm64-*.zip`** (tải bản Android 15 ARM64 tại https://wiki.lineageos.org/gapps/ — **không giải nén file này**, giữ nguyên `.zip`).
5. **Nếu bạn dùng Windows (bắt buộc làm thêm 2 việc này):**
   - Tải gói **Android SDK Platform-Tools for Windows** tại https://developer.android.com/tools/releases/platform-tools -> giải nén toàn bộ các file (`adb.exe`, `fastboot.exe`, `AdbWinApi.dll`...) chép vào đúng thư mục `bbkey2le\tools\platform-tools\windows\`.
   - Đảm bảo Windows đã có Driver Android/Qualcomm (khi vào Fastboot, mở **Device Manager**, nếu thấy thiết bị chấm than vàng tên `Android` hoặc `QUSB_BULK` thì chọn **Update Driver -> Let me pick from a list -> Android Bootloader Interface** hoặc cài Google USB Driver).

---

## 2. Cách mở Menu công cụ 1 chạm (Không cần thuộc câu lệnh)

### Trên macOS (MacBook / iMac)
1. Mở **Finder**, tìm vào thư mục `bbkey2le`.
2. Tìm file **`CHAY_MAC_OS.command`**.
3. **Đừng bấm đúp ngay lần đầu** nếu máy chặn bảo mật. Hãy nhấn **chuột phải** (hoặc giữ phím `Control` + bấm chuột trái) vào file -> chọn **Open (Mở)**.
   - Nếu macOS hiện hộp thoại báo *"cannot be opened because it is from an unidentified developer"* (nhà phát triển không xác định): bấm **OK/Cancel**, sau đó mở **System Settings (Cài đặt hệ thống) -> Privacy & Security (Quyền riêng tư & Bảo mật)** -> kéo xuống gần cuối tìm thông báo liên quan đến `CHAY_MAC_OS.command` -> bấm **Open Anyway** -> nhập mật khẩu máy Mac -> chọn **Open**.
   - *(Mẹo: Nếu bấm đúp vẫn báo không có quyền thực thi `Permission denied`, mở ứng dụng **Terminal**, gõ `chmod +x ` nhớ có dấu cách ở cuối, kéo file `CHAY_MAC_OS.command` thả vào rồi nhấn `Enter`).*
4. Cửa sổ Terminal màu đen/trắng hiện Menu đánh số từ `[1]` đến `[8]`. Mỗi khi cần chạy bước nào, bạn chỉ cần **gõ đúng một con số rồi nhấn phím Enter**.

### Trên Windows
1. Mở thư mục `bbkey2le`.
2. Bấm đúp chuột vào file **`CHAY_WINDOWS.bat`**.
3. Nếu màn hình xanh *Windows protected your PC* (SmartScreen) hiện lên -> bấm chữ **More info** -> bấm nút **Run anyway**.
4. Cửa sổ Menu số từ `1` đến `7` hiện ra. Gõ số muốn chạy rồi nhấn **Enter**.

---

## 3. Cách bật "Gỡ lỗi USB" (USB Debugging) trên BlackBerry KEY2 LE

Bạn sẽ cần thao tác này hai lần: lần 1 khi máy đang ở Android 8.1 gốc (nếu cần), và lần 2 sau khi cài xong Android 15 (để chạy cài Bàn phím, Fix VoLTE và Tối ưu).

1. Trên điện thoại, mở ứng dụng **Cài đặt (Settings)**.
2. Kéo xuống tận dưới cùng, chạm vào **Giới thiệu điện thoại (About phone)**.
3. Cuộn xuống tìm dòng **Số bản dựng (Build number)**.
4. Chạm liên tục **7 lần** thật nhanh vào chữ **Số bản dựng**.
   - Nếu máy có đặt mã PIN/mẫu hình mở khóa màn hình, máy sẽ yêu cầu bạn nhập lại -> nhập xong sẽ thấy dòng chữ nhỏ **"Bạn đã là nhà phát triển" (You are now a developer)**.
5. Bấm quay lại màn hình **Cài đặt** chính -> vào **Hệ thống (System)** -> chạm **Tùy chọn nhà phát triển (Developer options)** *(nếu ở Android 8.1 thì nằm ngay ngoài Cài đặt hoặc trong Hệ thống -> Nâng cao)*.
6. Cuộn xuống tìm mục **Gỡ lỗi USB (USB debugging)** -> gạt công tắc sang **Bật** -> bấm **OK** xác nhận.
7. Cắm dây cáp nối điện thoại vào máy tính:
   - Nhìn lên màn hình điện thoại (mở khóa màn hình nếu đang tắt), đợi 3–5 giây sẽ thấy cửa sổ bật lên hỏi **"Cho phép gỡ lỗi USB?" (Allow USB debugging?)**.
   - **Tích chọn vào ô "Luôn cho phép từ máy tính này" (Always allow from this computer)** -> bấm **Cho phép (Allow)**.
8. Kiểm tra kết nối:
   - Trên cửa sổ Menu ở máy tính, gõ số **`1`** rồi nhấn **`Enter`**.
   - Nếu dưới dòng `--- Thiet bi ADB ---` hiện ra một dòng có mã máy và chữ **`device`** (ví dụ: `ABC1234567 device product:luna ...`) -> **Thành công!**

---

## 4. Hướng dẫn dùng phím cứng trên KEY2 LE (Để tự cứu khi cần)

| Mục đích | Cách bấm phím cứng trên điện thoại | Ghi chú |
|---|---|---|
| **Vào màn hình Bootloader / Fastboot** | Tắt nguồn hoàn toàn -> giữ chặt đồng thời **Giảm âm lượng (`Vol-`) + nút Nguồn** cho tới khi hiện màn hình chữ nhỏ nền đen (`Bootloader`). | Dùng khi Unlock Bootloader, flash Recovery hoặc flash lại `boot.img`. |
| **Vào thẳng chế độ Recovery** | Tắt nguồn -> giữ chặt **Tăng âm lượng (`Vol+`) + nút Nguồn**, hoặc từ màn hình Bootloader bấm `Vol-` chọn dòng **Reboot into Recovery** rồi bấm **nút Nguồn**. | Dùng để Format Data và nạp file `.zip` ROM / GApps. |
| **Di chuyển & Chọn trong Bootloader / Recovery** | Bấm **Tăng/Giảm âm lượng (`Vol+` / `Vol-`)** để di chuyển vệt sáng; bấm **nút Nguồn** để chọn (OK). | Màn hình Bootloader không dùng cảm ứng, phải bấm phím cứng. |
| **Ép khởi động lại khi lỡ bị treo** | Giữ chặt **nút Nguồn liên tục khoảng 15 giây** đến khi màn hình tắt hẳn rồi rung nhẹ. | An toàn, không làm mất dữ liệu. |

---

## 5. Xử lý nhanh lỗi kết nối thường gặp ở Bước 0

- **Hiện `unauthorized` thay vì `device`:** Rút cáp ra cắm lại, nhìn màn hình điện thoại để bấm **Cho phép (Allow)** bảng hỏi Gỡ lỗi USB. Nếu vẫn không hiện bảng hỏi, vào *Tùy chọn nhà phát triển -> Thu hồi ủy quyền gỡ lỗi USB (Revoke USB debugging authorizations)* rồi tắt/bật lại *Gỡ lỗi USB*.
- **Danh sách `ADB` trống trơn không hiện gì:** Kiểm tra lại cáp xem có phải cáp chỉ sạc không, đổi cổng USB khác trên máy tính, hoặc kéo thanh thông báo trên điện thoại xuống xem có đang để chế độ *Không truyền dữ liệu* không (thử chuyển sang *Truyền tệp / File Transfer*).
- **Vào Fastboot nhưng `fastboot devices` trống trơn hoặc đứng chữ `< waiting for any device >`:** Trên Mac hãy chuyển sang cắm qua **Hub USB-C sang USB-A (cổng USB 2.0)**; trên Windows kiểm tra lại *Device Manager* xem đã nhận Driver `Android Bootloader Interface` chưa.

---

**Bước tiếp theo ->** [Bước 1: Unlock Bootloader & Cài Android 15 (LineageOS 22.2)](01-cai-rom-android-15.md)
