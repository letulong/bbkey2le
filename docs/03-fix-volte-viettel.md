# Bước 3: Fix triệt để VoLTE Viettel (Nhúng vĩnh viễn vào `/vendor`)

Đây là bước quan trọng nhất dành cho người dùng tại Việt Nam. Sau khi hoàn tất bước này, BlackBerry KEY2 LE chạy Android 15 sẽ gọi và nhận cuộc gọi qua SIM Viettel bình thường ngay cả tại khu vực đã tắt sóng 2G/3G, và **không bị mất khi tắt/bật máy hay đặt lại cài đặt mạng**.

> **Mục tiêu của Bước 3:** Nhúng dịch vụ `viettel_volte_pdc` vào phân vùng `/vendor` chỉ bằng 1 chọn trên Menu, khởi động lại máy và xác nhận thấy `IMS_REGISTRATION_STATE {1, 1}` cùng `isVolteEnabled=true`.

---

## 1. Hiểu đơn giản: Vì sao KEY2 LE lên Android 15 bị mất VoLTE Viettel?

- Khi nhà mạng Việt Nam tắt dần sóng 2G/3G, điện thoại bắt buộc phải gọi thoại trực tiếp trên nền 4G (**VoLTE / IMS**).
- Modem Qualcomm Snapdragon 660 trên BlackBerry KEY2 LE lưu sẵn nhiều cấu hình nhà mạng (MCFG). Vì trong kho modem của máy chưa có profile riêng mang tên "Viettel", khi lắp SIM Viettel (`45204`) modem tự rơi về cấu hình dự phòng **`ROW` (Rest of World)** — cấu hình này mặc định **tắt VoLTE** (`IMS_REGISTRATION_STATE {0, 1}`).
- Kết quả là bạn thấy cột sóng 4G vẫn đầy nhưng khi bấm số gọi đi lại im lặng, tút rồi ngắt, hoặc người khác gọi tới báo thuê bao.
- Bằng bộ công cụ dò trực tiếp kho modem (`qmi_pdc_query` và `qmi_pdc_desc` đi kèm trong `tools/volte-pdc/`), profile **`CMCC_HK`** (ID SHA-1: `f2 4e 65 4d 65 e9 6c b3 ae 0c 5f 1e a9 b1 ca 9e 1e 9f da c9`) được xác định là khớp hoàn toàn với chuẩn IMS/VoLTE của Viettel, đổ chuông nhanh và **vẫn gọi nghe được ngay cả khi bạn TẮT Dữ liệu di động (4G Data)**.

---

## 2. Giải pháp trong `bbkey2le` hoạt động như thế nào?

Dự án không dùng app chạy nền tốn pin mà viết riêng một chương trình nhỏ bằng **C thuần không phụ thuộc thư viện** ([`viettel_volte_pdc_v2.c`](../tools/volte-pdc/src/viettel_volte_pdc_v2.c), file chạy ARM64 chỉ khoảng 6.4 KB, đã biên dịch sẵn tại `tools/volte-pdc/bin/viettel_volte_pdc`):

1. Ngay khi điện thoại khởi động, [`viettel_volte.rc`](../tools/volte-pdc/vendor/viettel_volte.rc) trong `/vendor/etc/init/` tự chạy `viettel_volte_pdc`.
2. Chương trình mở socket **QRTR (`AF_QIPCRTR`)** nói chuyện trực tiếp với nhân kernel tới dịch vụ **QMI PDC (`service 36`)** trên modem.
3. Nếu modem đã lên IMS sẵn (`service 18`) thì dừng êm; nếu đang kẹt ở `ROW`, tự động nạp và kích hoạt profile **`CMCC_HK`** cho SIM 1 (`subscription_id = 0`).
4. Ngay sau đó, `.rc` tự khởi động lại 4 tiến trình modem (`vendor.imsqmidaemon`, `vendor.imsdatadaemon`, `vendor.qcrild`, `vendor.qcrild2`) để đăng ký tổng đài IMS ngay lập tức.
5. Dùng đúng nhãn SELinux có sẵn của ROM (`u:object_r:qrtr_exec:s0`), không sửa cấu trúc SELinux lõi, giữ nguyên tính ổn định của LineageOS.

---

## 3. Hướng dẫn cài đặt từng bước (1 chạm cho người mới)

### Chuẩn bị trên điện thoại
1. **Lắp SIM Viettel vào khe SIM 1** (khe mặc định `slot 0` mà dịch vụ lắng nghe).
2. Vào **Cài đặt -> Mạng và Internet -> SIM -> Viettel**:
   - Đảm bảo công tắc **VoLTE (hoặc Gọi 4G)** đang **Bật**.
   - Kéo xuống mục **Tên điểm truy cập (APN)**: kiểm tra xem đã có cấu hình APN tên **`ims`** (Loại APN: `ims`) chưa. *(ROM LineageOS 22.2 đã tạo sẵn mục này, bạn chỉ cần mở kiểm tra nếu từng tự xóa APN).*
3. Đảm bảo đã bật **Gỡ lỗi USB** (Bước 0) và đã gạt bật quyền Root cho **Shell** trong APatch (Bước 2).
4. Cắm cáp nối điện thoại vào máy tính.

### Chạy cài đặt trên máy tính
- **Cách 1 — Dùng Menu 1 chạm (Khuyên dùng cho người mới):**
  - **Trên macOS:** Mở `CHAY_MAC_OS.command` -> gõ số **`4`** -> nhấn `Enter` (`Cai Fix VoLTE Viettel vao /vendor`). Chờ báo hoàn tất -> gõ tiếp số **`6`** -> `Enter` để khởi động lại điện thoại.
  - **Trên Windows:** Mở `CHAY_WINDOWS.bat` -> gõ số **`3`** -> nhấn `Enter` (`Cai Fix VoLTE Viettel vao /vendor`). Chờ báo xong -> gõ số **`5`** -> `Enter` để khởi động lại điện thoại.
- **Cách 2 — Chạy trực tiếp bằng Terminal (macOS / Linux):**
  ```bash
  ./tools/volte-pdc/install_volte_vendor.sh
  adb reboot
  ```

*(Thông tin cho người thích kiểm tra mã nguồn: Toàn bộ mã nguồn C nằm trong `tools/volte-pdc/src/`. Nếu không muốn dùng file biên dịch sẵn trong `bin/`, bạn có thể tự biên dịch lại không cần Android NDK bằng `./tools/volte-pdc/build_all.sh` miễn máy có `clang` và `python3`).*

---

## 4. Cách kiểm tra chắc chắn VoLTE Viettel đã chạy

Sau khi điện thoại khởi động lại và lên màn hình chính, **chờ khoảng 50–60 giây** để modem hoàn tất dò sóng 4G và bắt tay tổng đài IMS:

1. Trên Menu máy tính:
   - Chọn số **`7`** (macOS) hoặc **`6`** (Windows).
2. Nhìn mục **`=== 3. TRANG THAI DANG KY IMS / VOLTE ===`** trên màn hình. Nếu thấy hiện đủ 2 dấu hiệu sau là **THÀNH CÔNG 100%**:
   - `IMS_REGISTRATION_STATE {1, 1} [PHONE0]`
   - `isVolteEnabled=true`
3. **Thử nghiệm gọi thực tế (bài test chuẩn nhất):**
   - Tắt Wi-Fi trên điện thoại.
   - **Tắt luôn cả Dữ liệu di động (4G Data)** để mô phỏng đúng trường hợp chỉ nghe gọi thuần túy.
   - Mở ứng dụng Điện thoại, bấm gọi **`900`** (hoặc gọi thử sang một số khác).
   - Quan sát: máy bắt đầu đổ chuông nhanh (1–2 giây) và chữ **LTE** (hoặc biểu tượng 4G) bên cạnh cột sóng **giữ nguyên, không bị tụt hay nhảy dấu chấm than mất sóng**.

---

## 5. Xử lý lỗi hay gặp ở Bước 3

- **Chạy script báo `su: not found` hoặc `Permission denied`:** Bạn chưa cấp quyền Root cho `Shell` (`com.android.shell`) trong app APatch ở Bước 2, hoặc chưa nhập SuperKey trong APatch sau khi khởi động lại.
- **Báo `mount: '/vendor' is busy` hoặc `Read-only file system`:** Hãy khởi động lại điện thoại một lần, đảm bảo APatch đã nhận Root, rồi chạy lại mục `[4]` (Mac) / `[3]` (Win).
- **Sau khi khởi động lại, kiểm tra vẫn hiện `IMS_REGISTRATION_STATE {0, 1}`:**
  1. Kiểm tra lại SIM Viettel có đang cắm ở **khe SIM 1** không.
  2. Chờ thêm đủ **60 giây** sau khi máy lên sóng rồi chạy lại mục kiểm tra `[7]`/`[6]`.
  3. Kiểm tra gói cước/SIM Viettel đã đăng ký dịch vụ VoLTE từ nhà mạng chưa (có thể thử lắp SIM Viettel đó vào một máy khác hoặc nhắn tin kiểm tra dịch vụ VoLTE của Viettel; thường các SIM 4G Viettel hiện nay mặc định đã mở sẵn).

---

**Bước tiếp theo ->** [Bước 4: Bật phím Space sáng màn hình, Tối ưu Pin & Hoàn tất máy](04-toi-uu-pin-va-phim-space.md)
