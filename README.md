# BlackBerry KEY2 LE (BBE100-4 / luna) - Lên Android 15, Fix VoLTE Viettel & Tối Ưu Chuẩn Máy Gốc

Bộ công cụ và hướng dẫn "cầm tay chỉ việc" (dành cho cả người mới, không rành kỹ thuật) để nâng cấp **BlackBerry KEY2 LE (`BBE100-4`)** từ Android 8.1 lên **Android 15 (LineageOS 22.2)** giữ **nguyên giao diện gốc siêu nhẹ**, sửa triệt để lỗi **không nghe gọi được VoLTE Viettel**, cài **APatch + Play Integrity** dùng app ngân hàng, sửa **nhấn phím Space bật sáng màn hình**, và tối ưu pin bền bỉ.

> Cam kết bản gốc: Toàn bộ gói này giữ nguyên giao diện chuẩn của LineageOS 22.2, không cài thêm theme hay chỉnh sửa giao diện bên thứ ba.

---

## Những gì đã được đóng gói sẵn trong thư mục này

Bạn không cần đi tìm lắt nhắt từng công cụ nhỏ trên mạng. Repo đã kèm đầy đủ:

1. **Công cụ kết nối & Mở khóa Bootloader (`tools/platform-tools/`, `tools/unlock/`):**
   - `adb` và `fastboot` bản mới chạy sẵn cho **macOS** (chip Intel và Apple Silicon M1/M2/M3/M4 đều chạy được ngay, không cần cài thêm gì).
   - `kibo-mac` (macOS), `kibo` (Linux), `kibo-src/` (mã nguồn gốc) và `ldr/` (`act575.exe`, `acq160.exe`) dùng để Unlock Bootloader KEY2 LE.
   - Bộ script flash Firmware Stock nền `ACT575`: `flash_mac.sh` (macOS), `flashall.bat` & `flashallnowipe.bat` (Windows).
2. **Bàn phím BlackBerry & Bộ Root + Play Integrity (`apps/`, `playintegrity/`):**
   - `apps/com.blackberry.keyboard.apk`: Bàn phím BlackBerry nguyên bản cài cho Android 15.
   - `playintegrity/APatch_11307.apk`: Công cụ root Kernel sạch.
   - 3 file module Play Integrity: `NeoZygisk-v2.4-289-release.zip`, `TEESimulator-RS-v6.0.1-282-Release.zip`, `v53-Integrity-Box-14-12-2026.zip`.
3. **Bộ Fix VoLTE Viettel tự viết bằng C thuần (`tools/volte-pdc/`):**
   - Mã nguồn C đầy đủ (`src/*.c`), trình biên dịch ARM64 ELF (`scripts/build_elf_rx.py`, `scripts/build_elf.py`), file cấu hình `vendor/viettel_volte.rc`, **kèm sẵn 6 file chạy ARM64 trong `bin/`**.
   - Nhúng thẳng vào phân vùng `/vendor` để tự kích hoạt VoLTE Viettel mỗi khi bật máy (bền vững qua khởi động lại, tắt mạng hay reset cài đặt mạng).
4. **Menu chạy 1 chạm cho người mới (`CHAY_MAC_OS.command` / `CHAY_WINDOWS.bat`):**
   - Trên Mac: Chỉ cần bấm đúp vào file `CHAY_MAC_OS.command` là hiện menu chọn từ số `1` đến `8`.
   - Trên Windows: Bấm đúp vào `CHAY_WINDOWS.bat` (chỉ cần chép thêm bộ Google Platform Tools Windows vào `tools/platform-tools/windows/`).

---

## Phần phải tải riêng (do GitHub giới hạn file dưới 100 MB)

Chỉ có 2-3 file dung lượng lớn (từ vài trăm MB đến 3 GB) bạn cần tải về máy tính trước:

1. **ROM Android 15 LineageOS 22.2 cho KEY2 LE (`luna`):**
   - Tải bản mới nhất (`LOS22_Key2LE_ZKrab-v1.24a.zip` hoặc mới hơn) tại:
     https://github.com/Lineage-BBKey2LE/distribution/releases/latest
2. **Gói Google Play & Dịch vụ Google (MindTheGapps 15 ARM64):**
   - Tải bản `MindTheGapps-15.0.0-arm64-*.zip` tại:
     https://wiki.lineageos.org/gapps/
3. **Firmware nền Stock `ACT575` (`KEY2LE_ACT575_all.7z`):**
   - Chỉ cần tải nếu máy bạn đang ở bản Android 8.1 cũ hơn `ACT575`, hoặc cần đưa máy về nền sạch trước khi lên ROM.

*(Nếu bạn dùng Windows, tải thêm Google Platform Tools chứa `adb.exe` và `fastboot.exe` tại https://developer.android.com/tools/releases/platform-tools rồi giải nén vào `tools/platform-tools/windows/`).*

---

## Quy trình 6 bước cho người mới (Low-tech)

Hãy đọc và làm lần lượt đúng theo thứ tự, **không nhảy cóc**:

| Bước | Nội dung cần làm | Hướng dẫn chi tiết từng cú click |
|---|---|---|
| **Bước 0** | Chuẩn bị máy, bật Gỡ lỗi USB, khắc phục lỗi cáp trên Mac | Đọc [`docs/00-bat-dau-cho-nguoi-moi.md`](docs/00-bat-dau-cho-nguoi-moi.md) |
| **Bước 1** | Unlock Bootloader (kibo), flash Recovery & Up ROM Android 15 + Bàn phím BB | Đọc [`docs/01-cai-rom-android-15.md`](docs/01-cai-rom-android-15.md) |
| **Bước 2** | Cài APatch Root & nạp 3 file zip Play Integrity (dùng app ngân hàng) | Đọc [`docs/02-root-apatch-play-integrity.md`](docs/02-root-apatch-play-integrity.md) |
| **Bước 3** | Chạy cài Fix VoLTE Viettel (gọi nghe bình thường khi tắt 2G/3G) | Đọc [`docs/03-fix-volte-viettel.md`](docs/03-fix-volte-viettel.md) |
| **Bước 4** | Bật phím Space sáng màn hình, tối ưu pin, dọn app thừa & chặn OTA | Đọc [`docs/04-toi-uu-pin-va-phim-space.md`](docs/04-toi-uu-pin-va-phim-space.md) |
| **Bước 5** | Kiểm tra lại sóng VoLTE, tắt Chế độ nhà phát triển và rút cáp dùng | Chọn mục `[7]` rồi mục `[8]` trong `CHAY_MAC_OS.command` / `CHAY_WINDOWS.bat` |

---

## Cấu trúc chi tiết dự án

```text
bbkey2le/
├── CHAY_MAC_OS.command                        # Bam dup de mo menu cai dat & toi uu tren macOS
├── CHAY_WINDOWS.bat                           # Bam dup de mo menu cai dat & toi uu tren Windows
├── README.md
├── LICENSE
├── apps/
│   └── com.blackberry.keyboard.apk            # Ban phim BlackBerry Keyboard goc cho Android 15
├── playintegrity/
│   ├── APatch_11307.apk                       # App quan ly Root Kernel
│   ├── NeoZygisk-v2.4-289-release.zip         # Module 1: Zygisk runtime
│   ├── TEESimulator-RS-v6.0.1-282-Release.zip # Module 2: Gia lap chung thuc TEE
│   └── v53-Integrity-Box-14-12-2026.zip       # Module 3: Cau hinh Play Integrity
├── docs/                                      # Tai lieu huong dan chi tiet tieng Viet (0 emoji)
├── scripts/                                   # Cac script tu dong qua ADB (tu nhan adb di kem)
└── tools/
    ├── platform-tools/mac/                    # adb + fastboot cho macOS (x86_64 & arm64)
    ├── unlock/                                # kibo-mac, kibo (Linux), kibo-src, ldr/*.exe
    ├── firmware/                              # flash_mac.sh, flashall.bat, flashallnowipe.bat
    ├── keylayout/                             # enable_space_wake.sh (Space bat sang man)
    └── volte-pdc/                             # Ma nguon C + ELF builder + bin ARM64 fix VoLTE
```

---

## Lưu ý an toàn bắt buộc phải nhớ

1. **Sao lưu hết dữ liệu quan trọng** (ảnh, danh bạ, tin nhắn Zalo...) trước khi làm Bước 1, vì quá trình Mở khóa Bootloader và Format Data sẽ **xóa trắng máy**.
2. **KHÔNG BAO GIỜ khóa lại Bootloader** (`lock bootloader`) khi máy đang chạy LineageOS hoặc APatch. Làm vậy sẽ khiến máy không khởi động được.
3. **Trên MacBook không dùng trực tiếp dây USB-C to USB-C ở bước Fastboot:** Rất dễ đứng máy hoặc không nhận thiết bị. Hãy cắm qua **Hub USB-C sang USB-A (USB 2.0)**.
4. Lắp **SIM Viettel vào khe SIM 1** để dịch vụ `viettel_volte_pdc` tự nhận chuẩn `subscription_id = 0`.
