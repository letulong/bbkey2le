# Đưa BlackBerry KEY2 LE lên Android 15 mượt như máy mới, gọi VoLTE Viettel ổn định & tối ưu chuẩn máy gốc

**Trọn bộ công cụ 1 chạm + mã nguồn C + hướng dẫn cầm tay chỉ việc bằng tiếng Việt cho người không rành kỹ thuật (`BBE100-4 / luna`). Giữ nguyên 100% giao diện gốc LineageOS 22.2 siêu nhẹ, không cài theme độ chế gây hao pin.**

> **Bắt đầu ngay:** Tải bộ công cụ này về máy tính (**Code -> Download ZIP**), mở `CHAY_MAC_OS.command` (Mac) hoặc `CHAY_WINDOWS.bat` (Windows), và làm đúng lần lượt từ [Bước 0: Chuẩn bị cho người mới](docs/00-bat-dau-cho-nguoi-moi.md).

---

## Vì sao nên nâng cấp KEY2 LE ngay lúc này?

BlackBerry KEY2 LE là một trong những chiếc máy bàn phím vật lý cuối cùng còn cầm vừa tay, nhưng phần mềm gốc **Android 8.1** đã dừng cập nhật từ nhiều năm trước. Nhiều ứng dụng hiện đại dần ngừng hỗ trợ Android 8.1 hoặc hoạt động nặng nề trên nền hệ thống cũ.

Trong khi đó, nhiều anh em thử tự lên ROM Android 15 lại bỏ cuộc giữa chừng vì gặp 4 rào cản lớn:
1. Tới bước Fastboot trên MacBook thì đứng im `< waiting for any device >` không biết sửa.
2. Lên được Android 15 rồi thì **SIM Viettel mất VoLTE**, cột sóng 4G vẫn hiện nhưng bấm gọi không được hoặc tút rồi ngắt (nhất là tại các khu vực nhà mạng đã tắt sóng 2G/3G).
3. Cần quyền hệ thống (Root) để cài các bản vá phần cứng và muốn có sẵn nền tảng **Play Integrity** nhằm tăng khả năng tương thích với các ứng dụng có kiểm tra thiết bị *(tuy nhiên tác giả chưa kiểm thử thực tế với các app ngân hàng hay VNeID)*.
4. Bấm phím **Space** trên bàn phím cứng không tự bật sáng màn hình khi không chạm đúng vân tay.

**Kho lưu trữ `bbkey2le` này gom toàn bộ giải pháp đã kiểm chứng thực tế vào một chỗ**, biến quy trình hàng chục câu lệnh phức tạp thành **Menu chọn số 1–8** để người dùng phổ thông cũng tự làm được an toàn tại nhà.

---

## Trước và Sau khi làm theo bộ hướng dẫn này

| Vấn đề thường gặp | Khi còn ở Android 8.1 gốc hoặc tự up ROM lẻ | Sau khi hoàn tất trọn bộ `bbkey2le` |
|---|---|---|
| **Hệ điều hành & App** | Android 8.1 cũ, nhiều ứng dụng đời mới sắp hoặc đã ngừng hỗ trợ. | **Android 15 (LineageOS 22.2)** giao diện gốc sạch sẽ, nhẹ RAM, tương thích nền tảng app mới. |
| **Gọi thoại SIM Viettel** | Lên ROM cook dễ rơi về profile modem `ROW`, không đăng ký được IMS/VoLTE. | **Tự kích hoạt VoLTE Viettel (profile `CMCC_HK`)** ngay khi khởi động, gọi bình thường kể cả khi tắt 4G Data. |
| **Root & Play Integrity (Tùy chọn)** | Cần quyền Root để sửa hệ thống nhưng dễ bị phát hiện nếu dùng cách cũ. | Root sạch mức Kernel bằng **APatch** kèm bộ 3 module **NeoZygisk + TEESimulator + Integrity Box** hỗ trợ Play Integrity *(chỉ mang tính khả năng hỗ trợ, chưa test app ngân hàng / VNeID)*. |
| **Bàn phím vật lý KEY2 LE** | Lên Android 15 mất phím tiếng Việt gốc của BB, bấm Space không sáng màn hình. | Có sẵn **BlackBerry Keyboard gốc**, bật **nhấn Space là sáng màn**, tắt rung phím, mở khóa bằng PIN cứng. |
| **Pin & Độ ổn định nền** | Dính app thừa, dịch vụ thu thập dữ liệu, hoặc bấm nhầm OTA làm mất bản vá. | Tắt an toàn hơn 20 gói thừa/telemetry, cấu hình **Doze cân bằng 10 phút**, **chặn OTA** bảo vệ bản vá `/vendor`. |

> **Cam kết nguyên bản:** Toàn bộ hướng dẫn và script trong repo chỉ tối ưu hệ thống nền và giữ nguyên giao diện chuẩn của LineageOS 22.2. Không chứa theme bên thứ ba, không thay đổi biểu tượng hay màn hình gọi điện lạ.

---

## 4 Trụ cột giải pháp đã đóng gói sẵn (Tính năng -> Lợi ích -> Kết quả)

### 1. Bộ Fix VoLTE Viettel viết riêng bằng C thuần, nhúng thẳng vào `/vendor`
- **Cơ chế:** Chương trình [`viettel_volte_pdc_v2.c`](tools/volte-pdc/src/viettel_volte_pdc_v2.c) (dung lượng file chạy chỉ vài KB, biên dịch sẵn ARM64 tại `tools/volte-pdc/bin/`) giao tiếp trực tiếp với modem Qualcomm Snapdragon 660 qua kernel socket `QRTR` (`QMI PDC service 36`) để kích hoạt profile `CMCC_HK` cho SIM 1 (`subscription_id = 0`), sau đó [`viettel_volte.rc`](tools/volte-pdc/vendor/viettel_volte.rc) khởi động lại daemon IMS/RIL bằng nhãn SELinux chuẩn có sẵn trong ROM.
- **Lợi ích:** Không phải chạy lại lệnh mỗi lần tắt mở máy, không cần sửa file SELinux hệ thống, và sau khi cài xong có thể thu hồi quyền Root của `Shell`.
- **Kết quả:** Máy tự nhận `IMS_REGISTRATION_STATE {1, 1}` và `isVolteEnabled=true` mỗi lần bật nguồn, giữ nguyên trạng thái dù khởi động lại hay đặt lại cài đặt mạng.

### 2. Menu 1 chạm cho người mới (Low-tech) trên cả macOS và Windows
- **Cơ chế:** Gộp toàn bộ thao tác ADB/Fastboot vào [`CHAY_MAC_OS.command`](CHAY_MAC_OS.command) (đã đóng gói kèm `adb`, `fastboot` chạy được trên cả Mac Intel và Apple Silicon M1/M2/M3/M4, cùng `kibo-mac` mở khóa Bootloader) và [`CHAY_WINDOWS.bat`](CHAY_WINDOWS.bat).
- **Lợi ích:** Không cần cài Homebrew, không cần học gõ lệnh thủ công, không lo chạy sai thứ tự.
- **Kết quả:** Chỉ cần bấm đúp file Menu, gõ số từ `1` đến `8` (trên Mac) hoặc `1` đến `7` (trên Windows) rồi nhấn `Enter`.

### 3. Bàn phím BlackBerry gốc + Sửa phím Space sáng màn + Tối ưu Pin thực dụng
- **Cơ chế:** Cài sẵn `com.blackberry.keyboard.apk` (với cờ bỏ qua cảnh báo `targetSdk` trên Android 15), thêm cờ `WAKE` cho `key 57 SPACE` trong `/vendor/usr/keylayout/stmpe.kl`, thiết lập Deep Doze cân bằng sau 10 phút (`inactive_to=600000`), giữ Điện thoại/Tin nhắn/Zalo/BlackBerry Keyboard trong danh sách ưu tiên, và tắt an toàn các gói thu thập dữ liệu (`adservices`, `ondevicepersonalization`, `federatedcompute`) cùng các app thừa ít dùng.
- **Lợi ích:** Bấm phím Space bằng bất kỳ ngón nào cũng bật sáng màn hình (vẫn giữ chống cấn túi quần qua cảm biến tiệm cận), tránh trễ chuông báo cuộc gọi đến do Doze quá gắt, và không tắt nhầm `com.android.nfc` (vốn dễ gây lỗi tiến trình `persistent` tự khởi động lại làm hao pin nền trên ROM này).
- **Kết quả:** Cảm giác bấm phím cứng quen thuộc như máy gốc, pin chờ qua đêm ổn định, thao tác mượt mà khi khóa hiệu ứng ở mức `0.25x` ngay cả sau khi ẩn Chế độ nhà phát triển.

### 4. Root APatch chuẩn Kernel & Bộ 3 Module hỗ trợ Play Integrity
- **Cơ chế:** Đóng gói sẵn `APatch_11307.apk` cùng `NeoZygisk-v2.4-289-release.zip`, `TEESimulator-RS-v6.0.1-282-Release.zip`, và `v53-Integrity-Box-14-12-2026.zip` trong thư mục `playintegrity/`.
- **Lợi ích:** Cung cấp quyền Root sạch để chạy các bước nhúng VoLTE Viettel / Space Wake và chép sẵn 3 file module hỗ trợ Play Integrity vào `Download/bbkey2le_modules/` trên điện thoại chỉ bằng 1 mục chọn trong Menu.
- **Kết quả & Miễn trừ trách nhiệm (Disclaimer):** Có **khả năng hỗ trợ** thiết bị vượt một số mức kiểm tra Play Integrity cơ bản để dùng app phổ thông. Tuy nhiên, **tác giả chưa kiểm thử thực tế trên các app ngân hàng hoặc VNeID** — khả năng hoạt động phụ thuộc hoàn toàn vào cơ chế kiểm tra riêng và cập nhật bảo mật của từng ứng dụng theo từng thời điểm, không có cam kết chắc chắn chạy được.

---

## Những gì có sẵn trong Repo & 2–3 file bạn cần tải thêm

Do GitHub giới hạn mỗi file tải lên tối đa 100 MB, repo đã chứa toàn bộ công cụ nhỏ gọn (tổng cộng ~94 MB, bao gồm `com.blackberry.keyboard.apk` 52.4 MB). Bạn chỉ cần tải thêm 2 file ROM/Google Apps (và 1 file nền nếu máy đang ở firmware cũ):

### Đã đóng gói sẵn trong repo
1. `tools/platform-tools/mac/` (`adb`, `fastboot` bản Universal cho macOS Intel + Apple Silicon).
2. `tools/unlock/` (`kibo-mac`, `kibo` cho Linux, mã nguồn `kibo-src/`, và `ldr/act575.exe`, `ldr/acq160.exe`).
3. `tools/firmware/` (`flash_mac.sh`, `flashall.bat`, `flashallnowipe.bat` để flash nền Stock `ACT575`).
4. `apps/com.blackberry.keyboard.apk` (Bàn phím BlackBerry nguyên bản).
5. `playintegrity/` (`APatch_11307.apk` và 3 file `.zip` module Play Integrity).
6. `tools/volte-pdc/` (Mã nguồn C, script tạo ELF không cần NDK, service `.rc` và 6 file chạy ARM64 biên dịch sẵn).
7. `tools/keylayout/` & `scripts/` (Toàn bộ script bật Space Wake, dọn rác hệ thống, tối ưu pin, chặn OTA, kiểm tra sức khỏe máy).

### Cần tải thêm từ nguồn chính thức bên ngoài
1. **ROM LineageOS 22.2 (Android 15) cho KEY2 LE (`luna`):**
   - Tải bản mới nhất (`LOS22_Key2LE_ZKrab-v1.24a.zip` hoặc mới hơn) tại:
     https://github.com/Lineage-BBKey2LE/distribution/releases/latest
2. **Gói Google Play & Dịch vụ Google (`MindTheGapps 15 ARM64`):**
   - Tải bản `MindTheGapps-15.0.0-arm64-*.zip` (chọn mục Android 15 / kiến trúc `arm64`) tại:
     https://wiki.lineageos.org/gapps/
3. **Firmware nền Stock `ACT575` (`KEY2LE_ACT575_all.7z`) — *Chỉ tải nếu cần*:**
   - Cần dùng nếu máy bạn đang ở bản Android 8.1 cũ hơn `ACT575` (như `ACQ160`) hoặc bị lỗi sóng/treo logo khi lên ROM.
4. **Dành riêng cho người dùng Windows:**
   - Tải `platform-tools-latest-windows.zip` từ Google tại https://developer.android.com/tools/releases/platform-tools rồi giải nén toàn bộ vào thư mục `tools\platform-tools\windows\`.

---

## Lộ trình thực hiện 6 bước (Làm đúng thứ tự, không nhảy cóc)

| Bước | Việc cần làm | Đầu ra cần đạt | Tài liệu hướng dẫn từng cú click |
|---|---|---|---|
| **Bước 0** | Chuẩn bị máy tính, bật Gỡ lỗi USB, chọn đúng cáp/Hub USB trên Mac | Chọn `[1]` trên Menu thấy hiện `device` | [Đọc Bước 0: Chuẩn bị cho người mới](docs/00-bat-dau-cho-nguoi-moi.md) |
| **Bước 1** | Về nền `ACT575` (nếu cần), Unlock Bootloader, up ROM Android 15 + GApps + cài BB Keyboard | Máy vào được Android 15, gõ được BlackBerry Keyboard | [Đọc Bước 1: Unlock & Up ROM Android 15](docs/01-cai-rom-android-15.md) |
| **Bước 2** | Vá `boot.img` bằng APatch, flash qua Fastboot, nạp 3 file Play Integrity & cấp quyền Root cho Shell | Mở APatch thấy Root hoạt động, 3 module đã nạp xong | [Đọc Bước 2: Root APatch & Play Integrity](docs/02-root-apatch-play-integrity.md) |
| **Bước 3** | Cài đặt `viettel_volte_pdc` vào `/vendor` bằng 1 chọn trên Menu | Chọn `[7]` (Mac) / `[6]` (Win) hiện `isVolteEnabled=true` | [Đọc Bước 3: Fix triệt để VoLTE Viettel](docs/03-fix-volte-viettel.md) |
| **Bước 4** | Bật phím Space sáng màn, dọn app thừa, tối ưu Doze 10 phút, chặn cập nhật OTA | Bấm Space là sáng màn, máy mượt, không báo cập nhật OTA | [Đọc Bước 4: Tối ưu Pin, Space & Hoàn tất](docs/04-toi-uu-pin-va-phim-space.md) |
| **Bước 5** | Kiểm tra lại toàn bộ thông số bằng Menu, sau đó ẩn Chế độ nhà phát triển + khóa tốc độ `0.25x` | Sẵn sàng rút cáp, thu hồi quyền Root của Shell để dùng hàng ngày | Xem cuối [Bước 4](docs/04-toi-uu-pin-va-phim-space.md#3-bước-hoàn-tất-cuối-cùng-trước-khi-rút-cáp-04_finalize_hide_dev_optionssh) |

---

## Câu hỏi thường gặp (FAQ)

**1. Quá trình này có làm mất dữ liệu cũ trên điện thoại không?**
**Có.** Việc Mở khóa Bootloader (Bước 1B) và Format Data trước khi nạp LineageOS 22.2 (Bước 1C) sẽ xóa sạch bộ nhớ trong. Hãy sao lưu ảnh, danh bạ, tin nhắn Zalo ra máy tính hoặc đám mây trước khi bắt đầu.

**2. Tại sao cắm MacBook vào Fastboot máy tính cứ đứng im `< waiting for any device >`?**
Cổng USB-C trên MacBook (nhất là chip Apple Silicon M1/M2/M3/M4) thường lỗi bắt tay USB 3.0 với chế độ Bootloader của chip Snapdragon 660 khi dùng trực tiếp dây C-to-C. Cách xử lý rất đơn giản: cắm qua **Hub USB-C sang USB-A (ưu tiên cổng USB 2.0)** rồi dùng dây **USB-A sang USB-C** nối vào điện thoại.

**3. Sau khi cài xong Android 15, có nên khóa lại Bootloader (`lock bootloader`) cho an toàn không?**
**TUYỆT ĐỐI KHÔNG.** Khóa lại Bootloader khi máy đang chạy LineageOS hoặc kernel đã vá APatch sẽ khiến điện thoại từ chối khởi động (brick). Bộ 3 module Play Integrity đi kèm ở Bước 2 chỉ dùng để hỗ trợ giảm nguy cơ bị các app thông thường từ chối vì trạng thái mở khóa *(không cam kết cho app ngân hàng / VNeID vì chưa kiểm thử thực tế)*.

**4. Khởi động lại máy, tháo SIM hoặc đặt lại cài đặt mạng có làm mất Fix VoLTE Viettel không?**
**Không.** Công cụ đã cài thẳng vào phân vùng `/vendor/bin/` kèm file khởi chạy `/vendor/etc/init/viettel_volte.rc`. Mỗi lần bật nguồn máy tự kiểm tra và kích hoạt lại nếu cần. Chỉ cần giữ đúng SIM Viettel ở khe SIM 1 và không nâng cấp đè OTA làm mất thư mục `/vendor`.

**5. Nếu đang dùng bị vướng hoặc muốn bật lại ứng dụng hệ thống đã tắt (ở Bước 4) thì làm thế nào?**
Script `01_debloat.sh` chỉ dùng lệnh vô hiệu hóa theo người dùng (`pm disable-user --user 0`), hoàn toàn không xóa file APK khỏi hệ thống. Bạn có thể bật lại bất kỳ gói nào bằng `adb shell pm enable <tên_gói>` (hoặc từ shell root).

**6. Tại sao phải chọn mục ẩn Chế độ nhà phát triển ở cuối cùng bằng Menu thay vì tự gạt công tắc trên điện thoại?**
Trên Android 15, nếu bạn gạt tắt trực tiếp công tắc "Tùy chọn nhà phát triển" trong Cài đặt, hệ thống sẽ tự động đặt lại toàn bộ tốc độ hoạt ảnh về chậm mặc định `1.0x`. Chọn mục `[8]` (Mac) / `[7]` (Windows) sẽ tắt Chế độ nhà phát triển trước rồi khóa lại tốc độ `0.25x` ngay sau đó để máy luôn giữ cảm giác phản hồi nhanh.

---

## Cấu trúc thư mục dự án

```text
bbkey2le/
├── CHAY_MAC_OS.command                        # Bam dup mo Menu 1 cham tren macOS
├── CHAY_WINDOWS.bat                           # Bam dup mo Menu 1 cham tren Windows
├── README.md
├── LICENSE
├── apps/
│   └── com.blackberry.keyboard.apk            # Ban phim BlackBerry Keyboard goc (52.4 MB)
├── playintegrity/
│   ├── APatch_11307.apk                       # Quan ly Root Kernel APatch
│   ├── NeoZygisk-v2.4-289-release.zip         # Module 1: Zygisk runtime
│   ├── TEESimulator-RS-v6.0.1-282-Release.zip # Module 2: Gia lap chung thuc TEE
│   └── v53-Integrity-Box-14-12-2026.zip       # Module 3: Cau hinh Play Integrity
├── docs/                                      # Tai lieu huong dan chi tiet tung cu click (tieng Viet)
│   ├── 00-bat-dau-cho-nguoi-moi.md
│   ├── 01-cai-rom-android-15.md
│   ├── 02-root-apatch-play-integrity.md
│   ├── 03-fix-volte-viettel.md
│   └── 04-toi-uu-pin-va-phim-space.md
├── scripts/                                   # Script tu dong qua ADB (nhan san adb di kem)
│   ├── _adb_env.sh
│   ├── 00_install_apps_and_modules.sh
│   ├── 01_debloat.sh
│   ├── 02_optimize_battery_and_speed.sh
│   ├── 03_block_ota.sh
│   ├── 04_finalize_hide_dev_options.sh
│   └── 99_verify_health.sh
└── tools/
    ├── platform-tools/mac/                    # adb + fastboot cho macOS (x86_64 & arm64)
    ├── unlock/                                # kibo-mac, kibo (Linux), kibo-src, ldr/*.exe
    ├── firmware/                              # flash_mac.sh, flashall.bat, flashallnowipe.bat
    ├── keylayout/                             # enable_space_wake.sh (Space bat sang man)
    └── volte-pdc/                             # Ma nguon C + ELF builder + bin ARM64 fix VoLTE
```

---

## 4 Quy tắc an toàn bắt buộc phải nhớ

1. **Sao lưu dữ liệu trước khi làm Bước 1:** Unlock Bootloader và Format Data sẽ xóa sạch toàn bộ dữ liệu trên máy.
2. **Không khóa lại Bootloader (`lock bootloader`)** khi đang chạy LineageOS hoặc APatch.
3. **Dùng Hub USB-A (USB 2.0) khi chạy Fastboot trên MacBook** để tránh lỗi treo cổng USB-C.
4. **Đặt SIM Viettel ở khe SIM 1** để dịch vụ `viettel_volte_pdc` tự nhận chuẩn `subscription_id = 0`.

---

## Giấy phép, Bản quyền & Bảo mật

- **Mã nguồn C, script & tài liệu tự viết:** Phát hành theo giấy phép **MIT** — xem chi tiết tại [LICENSE](LICENSE).
- **Thành phần bên thứ ba đi kèm** (`kibo` GPL-2.0, `adb/fastboot` Apache 2.0, `APatch` GPL-3.0, các module Play Integrity và công cụ gốc của BlackBerry): Giữ nguyên bản quyền của tác giả gốc — xem bảng ghi công đầy đủ tại [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md).
- **Kiểm tra an toàn & thu hồi Root sau cài đặt:** Đọc hướng dẫn tự biên dịch mã nguồn và nguyên tắc bảo mật tại [SECURITY.md](SECURITY.md).

