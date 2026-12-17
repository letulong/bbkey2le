# Giấy phép & Bản quyền Thành phần Bên thứ ba (Third-Party Notices)

Kho lưu trữ `bbkey2le` phát hành phần mã nguồn C tự viết (`tools/volte-pdc/`), các script tự động hóa (`scripts/`, `CHAY_MAC_OS.command`, `CHAY_WINDOWS.bat`, `tools/firmware/flash_mac.sh`, `tools/keylayout/`) và tài liệu hướng dẫn (`README.md`, `docs/`) theo giấy phép **MIT License** (xem [LICENSE](LICENSE)).

Các công cụ, file chạy nhị phân, APK và module của bên thứ ba được đính kèm để tiện cho người dùng phổ thông **vẫn giữ nguyên bản quyền và giấy phép gốc của tác giả**:

| Thành phần trong Repo | Tác giả / Nguồn gốc | Giấy phép | Ghi chú tuân thủ |
|---|---|---|---|
| `tools/unlock/kibo-src/`, `kibo`, `kibo-mac` | BotchedRPR (`kibo` — BlackBerry SDM660/636 bootloader tools) | **GPL-2.0-only** | Toàn bộ mã nguồn C gốc và file [GPL-2.0 LICENSE](tools/unlock/kibo-src/LICENSE) được giữ nguyên đầy đủ theo điều khoản GPLv2. |
| `tools/platform-tools/mac/adb`, `fastboot` | Google LLC (Android SDK Platform-Tools) | **Apache License 2.0** | Phân phối lại nguyên bản không chỉnh sửa để hỗ trợ macOS (Universal `x86_64` + `arm64`). Nguồn gốc: https://developer.android.com/tools/releases/platform-tools |
| `playintegrity/APatch_11307.apk` | bmax121 & cộng tác viên (APatch) | **GPL-3.0** | Ứng dụng quản lý root tầng Kernel mã nguồn mở: https://github.com/bmax121/APatch |
| `playintegrity/NeoZygisk-v2.4-289-release.zip` | JingMatrix / cộng đồng Zygisk | Mã nguồn mở (theo repo gốc tác giả) | Module Zygisk runtime nguyên bản cho APatch/Magisk. |
| `playintegrity/TEESimulator-RS-v6.0.1-282-Release.zip` | Cộng đồng Android / Play Integrity | Mã nguồn mở (theo repo gốc tác giả) | Module giả lập chứng thực thiết bị (TEE attestation). |
| `playintegrity/v53-Integrity-Box-14-12-2026.zip` | Cộng đồng Play Integrity | Theo phát hành gốc tác giả | Bộ module cấu hình Play Integrity. |
| `apps/com.blackberry.keyboard.apk` | BlackBerry Limited | Phần mềm độc quyền (Proprietary) | File APK nguyên bản không chỉnh sửa, đi kèm để phục hồi bàn phím vật lý trên KEY2 LE. Bản quyền thuộc về BlackBerry Limited. |
| `tools/unlock/ldr/act575.exe`, `acq160.exe`, `tools/firmware/flashall.bat`, `flashallnowipe.bat` | BlackBerry Limited / TCL Communication | Phần mềm độc quyền / Stock Firmware utilities | Bộ nạp Firmware gốc đi kèm nguyên trạng để phục vụ khôi phục máy nền `ACT575`. |
| ROM LineageOS 22.2 (`luna`) *(tải ngoài)* | LineageOS & nhà phát triển `ZKrab` (`Lineage-BBKey2LE`) | Apache 2.0 / GPL-2.0 (hệ thống & nhân Linux) | Không lưu trực tiếp trong repo; tải tại https://github.com/Lineage-BBKey2LE/distribution/releases/latest |

Nếu bạn là chủ sở hữu bản quyền của bất kỳ thành phần nào nêu trên và muốn điều chỉnh thông tin ghi công hoặc yêu cầu gỡ bỏ file đính kèm, vui lòng mở Issue trên GitHub để được xử lý ngay.
