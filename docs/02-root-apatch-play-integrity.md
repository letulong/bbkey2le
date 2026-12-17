# Bước 2: Root Kernel bằng APatch & Hỗ trợ Play Integrity

Ở cuối Bước 1, công cụ đã cài sẵn app **APatch** trên điện thoại và chép sẵn 3 file module vào thư mục `Download/bbkey2le_modules/`. Ở Bước 2 này, chúng ta cài **APatch** (root tầng nhân Kernel) chủ yếu để **cấp quyền hệ thống cho Bước 3 (Fix VoLTE Viettel) và Bước 4 (Space Wake / Tối ưu)**, đồng thời nạp kèm 3 module hỗ trợ **Play Integrity**.

> **Miễn trừ trách nhiệm (Disclaimer):** Bộ 3 module Play Integrity đi kèm chỉ nhằm **hỗ trợ khả năng** vượt các bước kiểm tra môi trường/chứng thực cơ bản trên Android. **Tác giả chưa kiểm thử thực tế đối với các ứng dụng ngân hàng hay VNeID**, nên không cam kết chắc chắn các ứng dụng yêu cầu bảo mật khắt khe sẽ hoạt động. Nếu máy của bạn phục vụ giao dịch tài chính quan trọng, hãy cân nhắc sử dụng thiết bị khác nguyên bản.

> **Mục tiêu của Bước 2:** Vá và nạp xong `apatch_boot.img`, đặt xong mật khẩu SuperKey, cấp quyền Root cho `Shell`, và nạp thêm 3 module Play Integrity (tùy chọn).

---

## Phần A: Chép `boot.img` vào điện thoại và Vá bằng APatch

1. Lấy đúng file **`boot.img`** bạn đã giải nén từ gói ROM `LOS22_Key2LE_ZKrab-v1.24a.zip` ở Bước 1 (cùng phiên bản ROM đang chạy trên máy).
2. Chép `boot.img` vào thư mục `Download` trên điện thoại bằng một trong hai cách:
   - **Cách 1 (Kéo thả qua Terminal trên macOS / Windows):**
     ```bash
     # Trên macOS (thay đường dẫn hoặc kéo thả file boot.img vào):
     ./tools/platform-tools/mac/adb push "/duong/dan/toi/boot.img" /sdcard/Download/boot.img
     ```
     *(Windows thay bằng `.\tools\platform-tools\windows\adb.exe push "duong\dan\toi\boot.img" /sdcard/Download/boot.img`)*
   - **Cách 2 (Copy như USB):** Kéo thanh thông báo trên điện thoại xuống -> chạm vào thông báo sạc USB -> chuyển sang **Truyền tệp (File Transfer)** -> mở bộ nhớ máy trên máy tính và copy `boot.img` vào thư mục **Download**.
3. Trên điện thoại, mở ứng dụng **APatch** (biểu tượng con ong / APatch).
4. Nhìn lên góc trên bên phải bấm vào **biểu tượng chiếc cờ-lê (hoặc nút Patch)** -> chọn dòng **Select a boot image to patch**.
5. Trình chọn file hiện ra -> tìm vào thư mục **Download** -> chạm vào file **`boot.img`**.
6. Ô **SuperKey** hiện ra:
   - Hãy nhập một mật khẩu dễ nhớ dài khoảng 8–12 ký tự (ví dụ `Key2LE9981`).
   - **Mẹo:** Chỉ nên dùng **chữ cái thường/hoa và số**, tránh ký tự đặc biệt để lúc gõ không bị nhầm. Hãy ghi nhớ mật khẩu này!
7. Bấm nút **Start** -> chờ khoảng 5–10 giây đến khi màn hình hiện chữ **`All done`**.
8. Lúc này trong thư mục `Download/` của điện thoại đã tự sinh ra một file mới tên dạng **`apatch_patched_xxxxx.img`**.

---

## Phần B: Nạp file `boot` đã vá qua Fastboot

1. Kéo file `apatch_patched_*.img` từ điện thoại về máy tính (đặt thành `apatch_boot.img` ngay trong thư mục `bbkey2le` cho dễ nhớ):
   - **Trên macOS:**
     ```bash
     ./tools/platform-tools/mac/adb shell ls /sdcard/Download/apatch_patched_*.img
     ./tools/platform-tools/mac/adb pull /sdcard/Download/apatch_patched_XXXXX.img ./apatch_boot.img
     ```
     *(Thay `XXXXX` bằng đúng tên file vừa liệt kê ở dòng lệnh đầu; hoặc bạn cũng có thể copy file từ thư mục Download điện thoại ra máy tính qua USB như bình thường).*
   - **Trên Windows:** Copy file `apatch_patched_*.img` từ thư mục `Download` của điện thoại ra ngang hàng thư mục `bbkey2le` và đổi tên thành `apatch_boot.img`.
2. Đưa điện thoại vào chế độ **Bootloader (Fastboot)**:
   - Chạy lệnh sau trên máy tính (hoặc tắt nguồn, giữ `Vol- + Nguồn`):
     ```bash
     ./tools/platform-tools/mac/adb reboot bootloader
     ```
3. **Flash file vừa vá vào phân vùng `boot`:**
   *(Nhắc lại: trên MacBook nhớ cắm qua **Hub USB-A** ở màn hình Fastboot để không bị đứng máy).*
   - **Trên macOS:**
     ```bash
     ./tools/platform-tools/mac/fastboot flash boot ./apatch_boot.img
     ./tools/platform-tools/mac/fastboot reboot
     ```
   - **Trên Windows:**
     ```bat
     .\tools\platform-tools\windows\fastboot.exe flash boot apatch_boot.img
     .\tools\platform-tools\windows\fastboot.exe reboot
     ```
4. Chờ điện thoại khởi động lại vào Android 15 (khoảng 40–60 giây).
5. **Mở khóa Root & Cấp quyền cho `Shell`:**
   - Mở lại app **APatch** trên điện thoại -> bấm biểu tượng **chìa khóa** ở góc trên (hoặc nút nhập SuperKey) -> gõ đúng **SuperKey** bạn đặt ở Phần A -> bấm **OK**.
   - Nếu thấy trạng thái ở trang chủ APatch báo đã cài đặt / hoạt động (hiện số phiên bản KernelPatch) là Root thành công.
   - Chuyển sang tab **SuperUser** (biểu tượng hình người / cái khiên ở thanh menu dưới cùng):
     - Kéo tìm dòng **`Shell`** (`com.android.shell`) -> chạm vào hoặc **gạt công tắc Grant (Cấp quyền)** sang **Bật**.
     - *(Việc cấp quyền cho Shell là bắt buộc để máy tính chạy được script Fix VoLTE Viettel và Tối ưu ở Bước 3 và Bước 4).*

---

## Phần C: Nạp 3 file zip Play Integrity

Vẫn ở bên trong ứng dụng **APatch** trên điện thoại:

1. Chạm vào tab **APModule (Module)** (biểu tượng mảnh ghép ở thanh dưới cùng).
2. Bấm nút **Install (Cài đặt)** ở góc dưới bên phải.
3. Chọn vào thư mục **`Download -> bbkey2le_modules`** và lần lượt cài **từng file một** theo đúng thứ tự:
   1. **`NeoZygisk-v2.4-289-release.zip`** (Nạp xong bấm quay lại, **chưa cần reboot ngay**)
   2. **`TEESimulator-RS-v6.0.1-282-Release.zip`** (Nạp xong bấm quay lại, **chưa cần reboot ngay**)
   3. **`v53-Integrity-Box-14-12-2026.zip`**
4. Sau khi nạp xong **cả 3 file** (thấy cả 3 xuất hiện trong danh sách Module), bấm nút **Reboot (Khởi động lại)** ở góc dưới màn hình.

---

## Phần D: Bảo mật sau khi hoàn tất Bước 3 và Bước 4

- **Nên tắt quyền Root của `Shell` sau khi làm xong mọi bước:** Khi bạn đã chạy xong Bước 3 (Fix VoLTE Viettel) và Bước 4 (Tối ưu), hãy quay lại app **APatch -> tab SuperUser -> tắt công tắc của `Shell` (`com.android.shell`)**.
  - Dịch vụ Fix VoLTE đã nhúng vào `/vendor/bin/` và tự chạy bằng quyền hệ thống lúc khởi động, **không cần Root của Shell để hoạt động hàng ngày**.
  - Tắt quyền Root của Shell giúp máy an toàn tuyệt đối khi chẳng may cắm vào máy tính lạ.
- **Nhắc lại nguyên tắc vàng:** Không khóa lại Bootloader.

---

## Lỗi hay gặp ở Bước 2 & Cách xử lý

- **App APatch bấm mở ra vẫn báo "Not Installed" dù đã flash `apatch_boot.img`:** Kiểm tra xem bạn đã bấm biểu tượng **chìa khóa** ở góc trên và nhập lại đúng **SuperKey** chưa. Nếu quên SuperKey hoặc vá nhầm `boot.img` khác phiên bản ROM, hãy đưa máy về Fastboot và flash lại `boot.img` gốc rồi làm lại Phần A.
- **Cài xong 3 module rồi nhưng một số ứng dụng có kiểm tra bảo mật cao vẫn báo phát hiện Root / Bootloader:** Mở app APatch -> vào tab **SuperUser**, bật **"Exclude modifications" (Loại trừ sửa đổi / Ẩn root)** cho ứng dụng đó; đồng thời đảm bảo ở Bước 4 bạn đã tắt Gỡ lỗi USB và tắt Chế độ nhà phát triển. Tuy nhiên như đã lưu ý ở đầu bài, các module chỉ có tính chất hỗ trợ (chưa test thực tế trên app ngân hàng / VNeID), tùy ứng dụng và thời điểm cập nhật mà có thể qua được hoặc vẫn bị chặn.

---

**Bước tiếp theo ->** [Bước 3: Fix triệt để VoLTE Viettel (Nhúng vĩnh viễn vào `/vendor`)](03-fix-volte-viettel.md)
