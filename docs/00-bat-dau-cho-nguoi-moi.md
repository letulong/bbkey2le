# Bước 0: Chuẩn bị cho người mới (Low-tech) trước khi làm

Nếu bạn chưa từng vọc máy Android hay dùng dòng lệnh bao giờ, hãy làm chậm rãi đúng từng bước nhỏ bên dưới. Mất 5 phút chuẩn bị đúng sẽ tránh 99% lỗi vặt về sau.

---

## 1. Tải về bộ công cụ này lên máy tính

1. Nhấn nút **Code -> Download ZIP** trên trang GitHub này (hoặc `git clone`).
2. Giải nén ra một thư mục dễ thấy, ví dụ ngoài **Desktop** thành `bbkey2le`.
3. Kiểm tra lại bạn đã tải thêm 2 file lớn bên ngoài về máy tính chưa:
   - File ROM `LOS22_Key2LE_ZKrab-v1.24a.zip` (sau khi giải nén bên trong sẽ có `boot.img`, `recovery.img` và `lineage-22.2-...-luna.zip`).
   - File Google Apps `MindTheGapps-15.0.0-arm64-...zip`.

*(Nếu đang ở **Windows**: tải thêm `platform-tools-latest-windows.zip` từ Google, giải nén lấy toàn bộ file bên trong chép vào thư mục `bbkey2le\tools\platform-tools\windows\`)*.

---

## 2. Cách mở Menu công cụ 1 chạm (không cần gõ lệnh)

### Nếu bạn dùng macOS (MacBook / iMac)
1. Mở thư mục `bbkey2le` trong Finder.
2. **Bấm chuột phải** (hoặc giữ phím `Control` + bấm chuột trái) vào file **`CHAY_MAC_OS.command`** -> chọn **Open (Mở)**.
   *(Nếu macOS hiện cảnh báo "unidentified developer / nhà phát triển không xác định", vào **System Settings -> Privacy & Security**, cuộn xuống dưới cùng bấm **Open Anyway**).*
3. Một cửa sổ Terminal hiện ra Menu đánh số từ `[1]` đến `[8]`. Muốn làm bước nào chỉ cần **gõ đúng số đó rồi nhấn Enter**.

### Nếu bạn dùng Windows
1. Mở thư mục `bbkey2le`.
2. Bấm đúp vào file **`CHAY_WINDOWS.bat`**.
3. Menu số từ `1` đến `7` hiện ra, gõ số rồi nhấn **Enter**.

---

## 3. Cách bật "Gỡ lỗi USB" (USB Debugging) trên BlackBerry KEY2 LE

Mỗi khi máy tính cần kết nối với điện thoại (lúc còn ở Android 8.1 gốc, hoặc sau khi vừa cài xong Android 15), bạn bật chế độ này trên điện thoại như sau:

1. Trên điện thoại mở **Cài đặt (Settings)** -> kéo xuống cuối cùng chọn **Giới thiệu điện thoại (About phone)**.
2. Tìm dòng **Số bản dựng (Build number)** -> **bấm liên tục 7 lần** vào dòng đó.
3. Máy hỏi mã PIN mở khóa màn hình -> nhập PIN -> thấy chữ **"Bạn đã là nhà phát triển"** là xong phần 1.
4. Quay lại **Cài đặt** -> vào **Hệ thống (System)** -> **Tùy chọn nhà phát triển (Developer options)**.
5. Kéo xuống bật công tắc **Gỡ lỗi USB (USB debugging)** lên -> bấm **OK**.
6. Cắm cáp nối điện thoại với máy tính:
   - Trên màn hình điện thoại sẽ bật lên một bảng hỏi **"Cho phép gỡ lỗi USB?" (Allow USB debugging?)**.
   - **Tích vào ô "Luôn cho phép từ máy tính này"** -> bấm **Cho phép (Allow)**.
7. Thử kiểm tra: Trên Menu máy tính chọn số **`[1]` (Kiểm tra kết nối)**. Nếu thấy hiện một dãy số/chữ kèm chữ **`device`** (không phải `unauthorized`) là kết nối đã thành công!

---

## 4. Lưu ý tối quan trọng về Cáp USB (nhất là người dùng MacBook)

- Khi điện thoại chạy bình thường trong Android (`ADB`), dây C-to-C nối thẳng với MacBook nhận rất tốt.
- Nhưng khi đưa điện thoại vào màn hình đen chữ trắng **Bootloader / Fastboot**, cổng USB-C đời mới của MacBook hay làm chip Qualcomm Snapdragon 660 trên KEY2 LE bị kẹt giao tiếp USB 3.0 (máy tính đứng im chữ `< waiting for any device >` hoặc điện thoại tự hiện dòng báo lỗi kết nối).
- **Cách khắc phục chắc ăn 100%:** Cắm qua một cục **Hub USB-C sang USB-A (ưu tiên cổng USB 2.0)** rồi dùng dây **USB-A sang USB-C** nối vào KEY2 LE.

---

## 5. Cách tắt máy / vào Bootloader / vào Recovery bằng phím cứng (phòng khi cần)

- **Vào Bootloader (Fastboot):** Tắt nguồn hẳn -> giữ chặt đồng thời **Giảm âm lượng (`Vol-`) + nút Nguồn** cho tới khi hiện màn hình Bootloader có 4 dòng (hoặc màn hình thông số chữ nhỏ).
- **Chọn menu trong Bootloader / Recovery:** Dùng phím **Tăng/Giảm âm lượng (`Vol+`/`Vol-`)** để di chuyển vệt sáng, bấm **nút Nguồn** để chọn (OK).
- **Cách bấm khi lỡ treo máy:** Giữ chặt **nút Nguồn liên tục ~15 giây** để ép khởi động lại.
