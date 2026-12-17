# Bước 3: Fix triệt để VoLTE Viettel (Nhúng vĩnh viễn vào `/vendor`)

## 1. Tại sao KEY2 LE lên LineageOS 22.2 bị mất VoLTE Viettel?

- Khi nhà mạng Việt Nam tắt dần sóng 2G/3G, mọi cuộc gọi thoại bắt buộc phải chạy qua **VoLTE (gọi trên nền 4G LTE / IMS)**.
- Modem Qualcomm Snapdragon 660 trên BlackBerry KEY2 LE có tính năng tự chọn cấu hình nhà mạng (MCFG). Vì trong kho modem gốc không có profile riêng tên "Viettel", modem tự rơi về cấu hình mặc định **`ROW` (Rest of World)** vốn **tắt tính năng IMS/VoLTE** (`IMS_REGISTRATION_STATE {0, 1}`). Hậu quả là dù cột sóng 4G vẫn đầy nhưng không gọi đi hoặc nhận cuộc gọi được.
- Qua dò tìm thực tế trực tiếp các profile MCFG sẵn có trong modem của KEY2 LE bằng công cụ `qmi_pdc_query` + `qmi_pdc_desc`:
  - Profile **`CMCC_HK`** (ID SHA-1: `f2 4e 65 4d 65 e9 6c b3 ae 0c 5f 1e a9 b1 ca 9e 1e 9f da c9`) hỗ trợ **đầy đủ IMS/VoLTE cho SIM Viettel (`45204`)**, gọi nghe cực nhanh và hoạt động **ngay cả khi bạn TẮT Dữ liệu di động (4G data)**.

---

## 2. Giải pháp trong repo hoạt động thế nào?

Dự án viết riêng một chương trình nhỏ bằng **C thuần không phụ thuộc thư viện (`viettel_volte_pdc_v2.c`, chỉ 6.4 KB)** chạy trực tiếp ở bước khởi động của hệ thống Android:

1. Tự động kết nối vào nhân kernel Linux thông qua socket **QRTR (`AF_QIPCRTR`)** để tìm dịch vụ **QMI PDC (`service 36`)** trên modem.
2. Nếu kiểm tra thấy IMS đã lên sẵn (`service 18`) thì dừng êm; nếu chưa, tự gửi lệnh QMI chọn và kích hoạt profile **`CMCC_HK`** cho SIM 1 (`subscription_id = 0`).
3. Thông qua file cấu hình [`viettel_volte.rc`](../tools/volte-pdc/vendor/viettel_volte.rc) gắn sẵn trong `/vendor/etc/init/`, ngay khi lệnh kích hoạt chạy xong, hệ thống sẽ tự khởi động lại các dịch vụ modem (`vendor.imsqmidaemon`, `vendor.imsdatadaemon`, `vendor.qcrild`, `vendor.qcrild2`) để đăng ký VoLTE Viettel tức thì.
4. Nhờ sử dụng nhãn SELinux có sẵn trong ROM (`u:object_r:qrtr_exec:s0`), giải pháp **không cần sửa file SELinux của hệ thống**, không lo treo logo và **không bị mất khi khởi động lại hay Reset cài đặt mạng**.

---

## 3. Cách cài đặt (1 chạm cho người mới)

### Chuẩn bị trên điện thoại
1. Khuyến nghị lắp **SIM Viettel vào khe SIM 1** (khe mặc định `slot 0`).
2. Vào **Cài đặt -> Mạng và Internet -> SIM -> Viettel**:
   - Gạt bật **VoLTE (Gọi 4G)**.
   - Kiểm tra mục **Tên điểm truy cập (APN)** có sẵn dòng **`ims`** (loại APN: `ims`). *(ROM LineageOS 22.2 đã có sẵn APN này cho Viettel, bạn chỉ cần mở kiểm tra nếu từng chỉnh sửa APN).*
3. Đảm bảo đã bật **Gỡ lỗi USB** và cấp quyền Root cho **Shell** trong app APatch (ở Bước 2).

### Thực hiện trên máy tính
- **Cách dễ nhất (Menu 1 chạm):**
  - Trên **macOS**: Mở `CHAY_MAC_OS.command` -> chọn số **`[4] Cai Fix VoLTE Viettel vao /vendor`** -> xong chọn số **`[6]`** để khởi động lại máy.
  - Trên **Windows**: Mở `CHAY_WINDOWS.bat` -> chọn số **`3`** -> xong chọn số **`5`** để khởi động lại máy.
- **Cách chạy trực tiếp qua Terminal (macOS / Linux):**
  ```bash
  ./tools/volte-pdc/install_volte_vendor.sh
  adb reboot
  ```

*(Ghi chú kỹ thuật: Đã có sẵn file chạy ARM64 biên dịch chuẩn tại `tools/volte-pdc/bin/viettel_volte_pdc`. Nếu bạn muốn tự kiểm tra mã nguồn và biên dịch lại từ đầu, chỉ cần cài `clang` + `python3` rồi chạy `./tools/volte-pdc/build_all.sh` — hoàn toàn không cần tải Android NDK).*

---

## 4. Cách kiểm tra VoLTE Viettel đã lên thành công

Sau khi điện thoại khởi động lại xong, chờ khoảng **50–60 giây** để modem hoàn tất dò sóng LTE và đăng ký IMS:

1. Trên Menu chọn **`[7]` (macOS)** hoặc **`6` (Windows)** (tương đương `./scripts/99_verify_health.sh`).
2. Nếu thấy 2 dòng dưới đây là **THÀNH CÔNG 100%**:
   - `IMS_REGISTRATION_STATE {1, 1} [PHONE0]`
   - `isVolteEnabled=true`
3. **Thử thực tế:** Tắt Wi-Fi, tắt cả Dữ liệu di động, lấy điện thoại bấm gọi thử **`900`** hoặc gọi sang số khác — thấy máy bắt đầu đổ chuông nhanh và cột sóng vẫn giữ chữ **LTE** (không tụt về 3G hay mất sóng) là xong!
