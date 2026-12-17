# Bước 4: Bật phím Space sáng màn hình, Tối ưu Pin & Hoàn tất máy

Ở bước cuối cùng này, bạn chỉ cần chạy thêm đúng **1 chọn để tối ưu** và **1 chọn để hoàn tất sạch máy** trước khi rút cáp sử dụng hàng ngày.

> **Mục tiêu của Bước 4:** Bấm phím Space bật sáng được màn hình bằng bất kỳ ngón nào, pin chờ qua đêm ổn định mà không trễ cuộc gọi, chặn cập nhật OTA để giữ vĩnh viễn các bản vá, và ẩn Chế độ nhà phát triển trong khi vẫn giữ tốc độ hiệu ứng `0.25x`.

---

## 1. Cách chạy cho người mới (1 chạm qua Menu)

### Phần 1: Áp dụng tối ưu Space Wake + Pin + Dọn app thừa + Chặn OTA
1. Đảm bảo điện thoại đang bật nguồn, mở khóa màn hình và nối cáp với máy tính.
2. Trên Menu máy tính:
   - **macOS (`CHAY_MAC_OS.command`):** Gõ số **`5`** -> nhấn `Enter`.
   - **Windows (`CHAY_WINDOWS.bat`):** Gõ số **`4`** -> nhấn `Enter`.
3. **(Riêng trên macOS):** Trong lúc chạy phần dọn app thừa, màn hình Terminal sẽ hỏi thêm 1 câu:
   `Chi giu lai BlackBerry Keyboard va tat 2 ban phim ao kia? (y/N):`
   - Nếu bạn chỉ gõ bằng bàn phím cứng BlackBerry Keyboard và **không muốn thanh chọn bàn phím ảo AOSP/Google Voice Typing bật lên vướng mắt**, gõ **`y`** rồi nhấn **`Enter`**.
   - Nếu muốn giữ lại bàn phím ảo dự phòng, nhấn thẳng **`Enter`** (hoặc gõ `n`).
4. Đợi chạy xong (khoảng 10 giây) -> chọn số **`6`** (macOS) hoặc **`5`** (Windows) để **khởi động lại điện thoại**.

---

## 2. Giải thích rõ từng tối ưu đã áp dụng vào máy

Bạn hoàn toàn chủ động biết công cụ đã chỉnh gì trên KEY2 LE của mình:

### A. Sửa lỗi bấm phím Space không tự sáng màn hình (`tools/keylayout/enable_space_wake.sh`)
- **Vấn đề:** Trên KEY2 LE, phím Space kiêm cảm biến vân tay (`gf3206`). Bản map phím mặc định của LineageOS 22.2 thiếu cờ `WAKE` tại dòng `key 57 SPACE`. Do đó, nếu tay bạn hơi ướt, bấm lệch vân tay hoặc dùng ngón chưa lưu vân tay bấm Space, màn hình sẽ tối thui không sáng.
- **Cách sửa:** Script thêm cờ **`WAKE`** vào đúng dòng `key 57` trong các file `/vendor/usr/keylayout/stmpe.kl`, `stmpe_azerty.kl`, `stmpe_qwertz.kl` (với quyền `644` và ngữ cảnh SELinux `vendor_keylayout_file`).
- **Lưu ý bảo vệ túi quần:** Cảm biến tiệm cận vẫn được giữ nguyên cơ chế mặc định để tránh chạm nhầm sáng màn hình khi bỏ điện thoại trong túi quần.

### B. Dọn ứng dụng hệ thống thừa & Chặn Telemetry (`scripts/01_debloat.sh`)
- Chỉ dùng lệnh **`pm disable-user --user 0`** (vô hiệu hóa an toàn theo tài khoản người dùng, **không xóa file hệ thống** — có thể bật lại bất kỳ lúc nào nếu cần).
- **Những nhóm được tắt:**
  - Dịch vụ thu thập dữ liệu/quảng cáo mới trên Android 15: `com.android.adservices.api`, `com.android.ondevicepersonalization.services`, `com.android.federatedcompute.services`.
  - Các thành phần thừa ít dùng gây nặng nền: `Wellbeing`, `Feedback`, `TalkBack`, `Android Auto (Gearhead)`, `FM Radio`, trình duyệt `Jelly`, `AudioFX`, `SeedVault`, `Dreams`, `BookmarkProvider`, `DeviceAsWebcam`, `Egg`...
- **Quyết định kỹ thuật quan trọng (Giữ nguyên NFC):** Không vô hiệu hóa `com.android.nfc` bằng lệnh `pm disable` vì trên bản ROM này, việc disable gói NFC hệ thống sẽ khiến tiến trình `persistent` tự khởi động lại liên tục gây hao pin ngầm. Nếu không sử dụng NFC, bạn chỉ cần gạt tắt biểu tượng **NFC** trong thanh Cài đặt nhanh.

### C. Tối ưu Pin, Deep Doze cân bằng 10 phút & Bàn phím (`scripts/02_optimize_battery_and_speed.sh`)
- **Deep Doze cân bằng (mốc 10 phút):** Thiết lập `inactive_to=600000` (10 phút sau khi tắt màn hình mới chuyển sang ngủ sâu) thay vì ép Doze quá gắt 2–5 phút. Mốc 10 phút giúp máy tiết kiệm pin khi để qua đêm nhưng **không làm trễ chuông cuộc gọi đến, tin nhắn hay phản hồi nút bấm** khi bạn cầm máy lên dùng lại.
- **Giữ ưu tiên liên lạc (`deviceidle whitelist` & `active`):** Đưa sẵn **Điện thoại (`com.android.dialer`)**, **Tin nhắn (`com.android.messaging`)**, **Zalo (`com.zing.zalo` nếu có cài)** và **BlackBerry Keyboard** vào danh sách luôn sẵn sàng (không bị bóp nền), đồng thời cho phép ứng dụng Điện thoại hiển thị toàn màn hình khi khóa máy (`USE_FULL_SCREEN_INTENT`).
- **Tối ưu phím cứng & PIN:**
  - Bật nhập mã PIN trực tiếp bằng phím cứng ngay tại màn hình khóa (`keyboard_pin_input=1`).
  - Tự tắt đèn nền bàn phím sau 2 giây (`keyboard_backlight_timeout=2000`), tắt đèn nền khi trời đủ sáng (`keyboard_adaptive_brightness=1`, `keyboard_backlight_high_brightness_off=1`) và chỉ sáng khi bấm phím.
  - Tắt rung bàn phím cứng (`keyboard_vibration_enabled=0`) để tiết kiệm pin.
  - Chạy dọn cache và tối ưu bộ nhớ flash (`sm fstrim`).

### D. Chặn cập nhật OTA để không mất bản vá (`/vendor`) (`scripts/03_block_ota.sh`)
- Vô hiệu hóa `Updater.apk`, chuyển hướng `lineage.updater.uri=http://127.0.0.1:1/` và tắt dịch vụ `SystemUpdateActivity` của Google Play Services.
- **Lý do:** Nếu lỡ bấm cập nhật ROM tự động (OTA), phân vùng `/vendor` sẽ bị ghi đè lại nguyên trạng — làm mất cả Fix VoLTE Viettel lẫn Space Wake vừa cài.

---

## 3. Bước hoàn tất cuối cùng trước khi rút cáp (`04_finalize_hide_dev_options.sh`)

Sau khi điện thoại đã khởi động lại từ Phần 1 và bạn đã kiểm tra sức khỏe máy qua mục **`[7]` (macOS)** / **`[6]` (Windows)** thấy:
- `isVolteEnabled=true` và `IMS_REGISTRATION_STATE {1, 1}`
- `key 57 SPACE WAKE` đã có trong `stmpe.kl`

Hãy thực hiện 2 thao tác chốt hạ dưới đây:

1. **Trên máy tính — Chọn mục hoàn tất trong Menu:**
   - **macOS (`CHAY_MAC_OS.command`):** Gõ số **`8`** -> nhấn `Enter` (`Tat Che do nha phat trien + khoa muot 0.25x + tat USB Debug`).
   - **Windows (`CHAY_WINDOWS.bat`):** Gõ số **`7`** -> nhấn `Enter`.
   - Khi màn hình hỏi `Ban co muon tat luon Go loi USB (adb_enabled=0) de rut cap luon khong? (y/N):` -> gõ **`y`** rồi nhấn **`Enter`**.
   - *(Vì sao nên chạy mục này thay vì tự tắt trên điện thoại? Nếu tự gạt tắt Chế độ nhà phát triển trong Cài đặt, Android 15 sẽ ép tốc độ hiệu ứng về chậm `1.0x`. Script này tắt Chế độ nhà phát triển trước rồi khóa lại `0.25x` ngay sau đó để máy luôn mượt, đồng thời xóa dãy chữ mã Build dưới đáy bảng Cài đặt nhanh và tắt Gỡ lỗi USB để tăng an toàn khi sử dụng hàng ngày).*
2. **Trên điện thoại — Thu hồi quyền Root của `Shell` (tăng bảo mật):**
   - Mở app **APatch** -> tab **SuperUser** -> tìm **`Shell` (`com.android.shell`)** -> gạt công tắc sang **Tắt**.
   - Xong! Giờ bạn có thể rút cáp USB ra và sử dụng máy bình thường.

---

## 4. Mẹo nhỏ dùng KEY2 LE hàng ngày với giao diện LineageOS gốc

- **Khóa màn hình nhanh bằng 1 chạm (không cần với tay bấm nút Nguồn):** Chạm đúp 2 lần liên tiếp vào **thanh trạng thái trên cùng** (chỗ đồng hồ, sóng hoặc pin). Có thể bật/kiểm tra lại trong *Cài đặt -> Hệ thống -> Cử chỉ*.
- **Mở khóa nhanh hoàn toàn bằng bàn phím cứng:** Bấm phím **Space** cho sáng màn hình -> bấm **Space** thêm 1 lần (hoặc vuốt nhẹ lên) -> gõ thẳng 4 số PIN trên bàn phím cứng rồi bấm phím **Enter**.
- **Chụp ảnh màn hình nhanh:** Bấm đồng thời **Giảm âm lượng (`Vol-`) + nút Nguồn**, hoặc vuốt từ dưới lên vào màn hình Đa nhiệm và bấm nút *Chụp ảnh màn hình*.

---

**Quay về trang chủ:** [README.md](../README.md)
