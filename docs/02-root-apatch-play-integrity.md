# Bước 2: Root Kernel bằng APatch & Cài Play Integrity (dùng app Ngân hàng)

Ở Bước 1 bạn đã được công cụ tự động cài app **APatch** và chép sẵn 3 file module vào thư mục `Download/bbkey2le_modules/` trong điện thoại. Giờ chúng ta chỉ cần kích hoạt quyền Root sạch bằng `APatch` và nạp 3 module đó là xong.

---

## Phần A: Vá file `boot.img` bằng APatch

1. Chép file **`boot.img`** (lấy từ gói ROM LineageOS 22.2 bạn vừa giải nén ở Bước 1) vào thư mục `Download` trên điện thoại:
   ```bash
   ./tools/platform-tools/mac/adb push "/duong/dan/toi/boot.img" /sdcard/Download/boot.img
   ```
   *(Hoặc cắm cáp chế độ Truyền tệp / File Transfer và copy thẳng vào thư mục `Download` trên điện thoại như copy USB bình thường).*
2. Trên điện thoại, mở app **APatch** -> bấm biểu tượng hình **cờ-lê / Patch** ở góc trên bên phải -> chọn **Select a boot image to patch**.
3. Tìm chọn file **`boot.img`** trong thư mục `Download`.
4. Ô **SuperKey**: Nhập một mật khẩu ngắn dễ nhớ (ví dụ `Key2LE9981` — chỉ dùng chữ và số, đừng dùng ký tự đặc biệt để tránh gõ sai khi cần).
5. Bấm **Start** -> chờ vài giây hiện chữ **All done** -> file mới tên là `apatch_patched_xxxxx.img` đã nằm trong `Download/`.

---

## Phần B: Flash file `boot` đã vá qua Fastboot

1. Kéo file `apatch_patched_*.img` về máy tính (hoặc dùng `adb pull /sdcard/Download/apatch_patched_*.img ./apatch_boot.img`).
2. Đưa điện thoại vào chế độ **Bootloader (Fastboot)**:
   ```bash
   ./tools/platform-tools/mac/adb reboot bootloader
   ```
3. Nạp file vừa vá (trên Mac nhớ cắm qua Hub USB-A nếu dây C-to-C không nhận Fastboot):
   ```bash
   ./tools/platform-tools/mac/fastboot flash boot ./apatch_boot.img
   ./tools/platform-tools/mac/fastboot reboot
   ```
4. Chờ máy khởi động lên Android -> mở app **APatch** -> bấm biểu tượng chìa khóa ở góc trên, nhập **SuperKey** vừa đặt ở trên.
5. Vào tab **SuperUser** (biểu tượng cái khiên / người dùng ở thanh dưới):
   - Tìm mục **Shell** (`com.android.shell`) và gạt bật công tắc **Grant** (Cấp quyền root) để máy tính chạy được script Fix VoLTE Viettel và Tối ưu ở Bước 3 & Bước 4.

---

## Phần C: Nạp 3 file zip Play Integrity

Vẫn trong app **APatch**, chuyển sang tab **Module (APModule)** (biểu tượng mảnh ghép ở thanh dưới) -> bấm **Install** ở góc dưới -> lần lượt chọn 3 file nằm trong `Download/bbkey2le_modules/`:

1. **`NeoZygisk-v2.4-289-release.zip`**
2. **`TEESimulator-RS-v6.0.1-282-Release.zip`**
3. **`v53-Integrity-Box-14-12-2026.zip`**

Nạp xong **cả 3 file** -> bấm nút **Reboot (Khởi động lại)** ở góc dưới màn hình.

---

## Phần D: Bảo mật sau khi xong mọi bước

- Sau khi bạn đã làm xong hết Bước 3 (Fix VoLTE) và Bước 4 (Tối ưu), bạn có thể mở lại app **APatch -> SuperUser -> tắt quyền Root của Shell** để tăng an toàn tối đa. Dịch vụ Fix VoLTE đã nhúng thẳng vào hệ thống `/vendor`, **không phụ thuộc Root khi sử dụng hàng ngày**.
- **Nhắc lại:** Không khóa lại Bootloader.
