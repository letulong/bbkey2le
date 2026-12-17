# Bước 4: Bật phím Space sáng màn hình, Tối ưu Pin & Hoàn tất máy

Ở bước này, bạn chỉ cần chạy thêm 1 lệnh (hoặc 1 số trong Menu) là toàn bộ tối ưu phần cứng, pin, bàn phím vật lý và chặn OTA sẽ tự động áp dụng hết vào máy.

---

## 1. Cách chạy nhanh cho người mới

- **Trên macOS:** Mở `CHAY_MAC_OS.command` -> chọn số **`[5]`** -> làm theo câu hỏi trên màn hình -> xong chọn **`[6]`** để khởi động lại máy.
- **Trên Windows:** Mở `CHAY_WINDOWS.bat` -> chọn số **`4`** -> xong chọn **`5`** để khởi động lại máy.

Nếu bạn chạy từng file lẻ trong Terminal (macOS / Linux):

```bash
./tools/keylayout/enable_space_wake.sh
./scripts/01_debloat.sh
./scripts/02_optimize_battery_and_speed.sh
./scripts/03_block_ota.sh
adb reboot
```

---

## 2. Chi tiết những gì đã được tối ưu trong gói này

### A. Sửa lỗi nhấn phím Space không sáng màn hình (`enable_space_wake.sh`)
- Trên KEY2 LE, phím Space là cảm biến vân tay (`gf3206`). File map phím gốc của LineageOS 22.2 thiếu cờ `WAKE` cho `key 57 SPACE`, nên nếu bấm nhanh bị trượt vân tay hoặc dùng ngón tay khác, màn hình sẽ không sáng.
- Script tự động thêm cờ **`WAKE`** vào `/vendor/usr/keylayout/stmpe.kl` (cả QWERTY/AZERTY/QWERTZ). Từ giờ **bấm Space bằng bất kỳ ngón nào cũng bật sáng màn hình**, vẫn giữ cảm biến tiệm cận `proximity_on_wake=1` để chống cấn khi bỏ túi quần.

### B. Dọn ứng dụng hệ thống thừa & Chặn Telemetry (`01_debloat.sh`)
- Tắt an toàn bằng `pm disable-user --user 0` (không xóa file gốc, muốn bật lại lúc nào cũng được):
  - Dịch vụ thu thập dữ liệu quảng cáo Android 15 (`adservices`, `ondevicepersonalization`, `federatedcompute`).
  - Các app thừa ít dùng (`Wellbeing`, `Feedback`, `TalkBack`, `Gearhead`, `FM Radio`, `Jelly`, `AudioFX`, `SeedVault`, `Dreams`, `Egg`...).
  - Hỏi thêm xem bạn có muốn tắt luôn 2 bàn phím ảo (`LatinIME`, `Google TTS`) để chỉ dùng mình **BlackBerry Keyboard** cho gọn hay không.
- **Chủ ý kỹ thuật quan trọng:** Không tắt gói `com.android.nfc` vì disable gói NFC hệ thống trên ROM này sẽ làm tiến trình `persistent` tự khởi động lại liên tục gây hao pin nền. Nếu không dùng NFC chỉ cần tắt nút NFC trong Cài đặt nhanh.

### C. Tối ưu Pin, Deep Doze cân bằng & Độ nhạy bàn phím (`02_optimize_battery_and_speed.sh`)
- **Deep Doze cân bằng (mốc 10 phút):** Chỉ đưa máy vào giấc ngủ sâu sau 10 phút không sử dụng (`inactive_to=600000`). Tránh việc đặt Doze quá gắt (3-5 phút) làm trễ cuộc gọi đến / tin nhắn hoặc hơi trễ khi mới cầm máy lên bấm nút.
- **Miễn trừ ngủ sâu (`deviceidle whitelist`):** Luôn giữ Điện thoại (`com.android.dialer`), Tin nhắn (`com.android.messaging`) và Zalo (`com.zing.zalo` nếu có cài) ở trạng thái sẵn sàng nhận cuộc gọi/tin nhắn tức thì.
- **Giữ `BlackBerry Keyboard` ở chế độ `active`:** Mở khóa xong gõ phím cứng ăn ngay không bị khựng nhịp đầu.
- **Tối ưu đèn nền phím & gõ PIN cứng:** Bật nhập PIN trực tiếp bằng bàn phím cứng ngay tại màn hình khóa (`keyboard_pin_input=1`), tự tắt đèn nền phím sau 2 giây và tắt khi trời sáng, tắt rung phím để tiết kiệm pin.
- Dọn cache & tối ưu bộ nhớ flash (`sm fstrim`).

### D. Chặn cập nhật OTA để giữ nguyên các bản vá (`03_block_ota.sh`)
- Vô hiệu hóa `Updater.apk`, đặt `lineage.updater.uri=http://127.0.0.1:1/` và tắt dịch vụ `SystemUpdate` của Google Play Services. Việc này giúp máy không tự động tải OTA ghi đè làm mất bản vá VoLTE Viettel và Space Wake trong `/vendor`.

---

## 3. Bước hoàn tất cuối cùng trước khi rút cáp (`04_finalize_hide_dev_options.sh`)

Sau khi đã kiểm tra lại ở mục **`[7]` (macOS)** / **`6` (Windows)** thấy mọi thứ ổn định:

1. Chọn mục **`[8]` (macOS)** / **`7` (Windows)** trong Menu (hoặc chạy `./scripts/04_finalize_hide_dev_options.sh`).
2. Script sẽ làm 3 việc đúng thứ tự chuẩn của Android 15:
   - Tắt **Chế độ nhà phát triển** (`development_settings_enabled=0`) để thanh Quick Panel sạch sẽ, không hiện dãy mã build ở dưới cùng.
   - Ghi lại tốc độ hiệu ứng **`0.25x`** ngay sau khi tắt Developer Options *(vì nếu bạn tắt bằng công tắc trên điện thoại, Android sẽ tự trả hiệu ứng về chậm `1.0x`)*.
   - Hỏi tắt luôn **Gỡ lỗi USB (`adb_enabled=0`)** để tăng bảo mật trước khi rút cáp sử dụng hàng ngày.

---

## 4. Mẹo nhỏ khi dùng hàng ngày với giao diện LineageOS gốc

- **Tắt màn hình nhanh không cần bấm nút Nguồn:** Chạm 2 lần vào **thanh trạng thái trên cùng** (chỗ đồng hồ / vạch sóng / pin). Có thể kiểm tra mục này trong *Cài đặt -> Hệ thống -> Cử chỉ*.
- **Mở khóa không cần chạm màn hình:** Bấm phím **Space** cho sáng màn -> bấm Space thêm nhịp hoặc vuốt nhẹ lên -> gõ trực tiếp 4 số PIN trên bàn phím cứng rồi bấm phím **Enter**.
