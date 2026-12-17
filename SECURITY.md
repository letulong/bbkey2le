# Chính sách Bảo mật & Nguyên tắc An toàn (`SECURITY.md`)

Tài liệu này giúp người dùng tự kiểm chứng độ sạch của công cụ trước khi chạy trên máy tính hoặc cấp quyền Root trên BlackBerry KEY2 LE, đồng thời nêu rõ các nguyên tắc bảo mật sau khi hoàn tất cài đặt.

---

## 1. Cam kết minh bạch & Không thu thập dữ liệu

- Toàn bộ script trong `CHAY_MAC_OS.command`, `CHAY_WINDOWS.bat`, `scripts/*.sh`, `tools/keylayout/*.sh` đều ở dạng văn bản thuần (plain text) để bạn đọc từng dòng trước khi chạy.
- Toàn bộ mã nguồn công cụ Fix VoLTE Viettel nằm công khai tại [`tools/volte-pdc/src/`](tools/volte-pdc/src/). Bạn có thể tự kiểm tra và tự biên dịch lại 6 file chạy ARM64 từ mã nguồn C bằng `./tools/volte-pdc/build_all.sh` (chỉ cần `clang` và `python3`, không cần tải Android NDK) nếu không muốn dùng file biên dịch sẵn trong `bin/`.
- Bộ mã nguồn công cụ mở khóa Bootloader `kibo` nằm công khai tại [`tools/unlock/kibo-src/`](tools/unlock/kibo-src/).
- Dự án **không** kết nối ra máy chủ bên ngoài để gửi log, thông số thiết bị, IMEI hay bất kỳ dữ liệu cá nhân nào. Phần chặn OTA chỉ ghi `127.0.0.1` cục bộ để vô hiệu hóa cập nhật tự động của LineageOS.

---

## 2. Nguyên tắc bảo mật bắt buộc cho người dùng cuối

1. **Thu hồi quyền Root của `Shell` sau khi cài xong:**
   - Ở Bước 2, bạn cấp quyền Root cho `Shell` (`com.android.shell`) trong app **APatch** để máy tính chạy được bước cài VoLTE Viettel và tối ưu hệ thống.
   - Ngay khi hoàn tất Bước 3 và Bước 4, **hãy mở lại APatch -> tab SuperUser -> tắt công tắc của `Shell`**. Dịch vụ VoLTE Viettel đã nhúng vào `/vendor` và tự chạy bằng quyền hệ thống lúc khởi động, không cần quyền Root của `Shell` hàng ngày.
2. **Tắt Chế độ nhà phát triển và Gỡ lỗi USB trước khi rút cáp:**
   - Chọn mục **`[8]`** (macOS) hoặc **`[7]`** (Windows) trong Menu để tắt `development_settings_enabled` và `adb_enabled`, tránh nguy cơ bị truy cập ADB khi cắm sạc nơi công cộng.
3. **Đặt `SuperKey` mạnh và riêng biệt trong APatch:**
   - Không dùng mật khẩu các tài khoản cá nhân quan trọng làm SuperKey.
4. **Không khóa lại Bootloader (`lock bootloader`):**
   - Khóa Bootloader trên bản ROM LineageOS 22.2 hoặc kernel đã vá APatch sẽ làm hỏng khả năng khởi động máy (soft-brick).

---

## 3. Miễn trừ trách nhiệm (Disclaimer)

Mọi công cụ và hướng dẫn trong kho lưu trữ này được chia sẻ cho cộng đồng theo nguyên trạng (**AS IS**, xem thêm điều khoản tại [LICENSE](LICENSE)). Người thực hiện tự chịu trách nhiệm sao lưu dữ liệu cá nhân trước khi mở khóa Bootloader hoặc nạp lại phân vùng hệ thống.

Các module Play Integrity đi kèm (`NeoZygisk`, `TEESimulator`, `Integrity Box`) chỉ mang tính hỗ trợ khả năng tương thích hệ thống; **dự án chưa kiểm thử thực tế và không cam kết khả năng hoạt động đối với các ứng dụng ngân hàng, ví điện tử hay VNeID**.

---

## 4. Báo cáo lỗi bảo mật hoặc vấn đề kỹ thuật

Nếu phát hiện lỗi trong mã nguồn C (`tools/volte-pdc/`), lỗi script cấu hình quyền/SELinux, hoặc thông tin nhạy cảm sót lại:
- Vui lòng mở **Issue** hoặc sử dụng tính năng **Security Advisory (Report a vulnerability)** trực tiếp trên trang GitHub của dự án.
- Không đính kèm số điện thoại cá nhân, IMEI, serial máy hoặc file `boot.img` đã nhúng `SuperKey` của riêng bạn khi báo lỗi công khai.
