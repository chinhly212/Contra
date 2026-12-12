# ConTra — Android APK recovery

Repository này lưu bản APK Android đã giải nén/khôi phục để tiếp tục tái dựng ứng dụng ConTra.

## Trạng thái hiện tại (2026-12-11)

- [x] Kiểm kê APK gốc và metadata.
- [x] Khôi phục Java decompile bằng JADX.
- [x] Giải mã manifest, resources, assets và Smali bằng APKTool.
- [x] Đưa dữ liệu phục hồi lên GitHub.
- [x] Kiểm tra LicenseManager cũ và luồng Firebase `licenses/{memberCode}`.
- [x] Tạo nền tảng liên kết tài khoản Supabase Auth với account_id ConTra (backend schema/RPC).
- [ ] Khôi phục Android Gradle project có thể build.
- [ ] Tích hợp Supabase Auth vào ứng dụng Android.
- [ ] Tích hợp liên kết tài khoản, mua PRO và giftcode vào giao diện.
- [ ] Build, cài đặt và kiểm thử APK trên thiết bị.

**Lưu ý về build:** repo hiện chưa phải Android Gradle project hoàn chỉnh: không có `settings.gradle`, `build.gradle` hoặc Gradle wrapper. Tuy vậy, repo đã có workflow thử nghiệm `.github/workflows/rebuild-smali-apk.yml` dùng Apktool 3.0.3 để dựng APK trực tiếp từ Smali/resources, sau đó ký bằng khóa test tạm thời và kiểm tra package/chữ ký. Workflow này có thể tạo APK thử nghiệm; nó không thay thế việc khôi phục Gradle project và không phải bản PRO đã tích hợp Supabase. Cây Git có khoảng 9,723 tệp Java decompile và 11,173 tệp Smali.

## Thông tin APK gốc đã xác minh

- Package gốc: `com.tieuhongtuyen.vtranslate`
- Main Activity: `com.tieuhongtuyen.vtranslate.MainActivity`
- Application class: `com.tieuhongtuyen.vtranslate.vTranslateApp`
- Version gốc: 75 / 8.0
- minSdk 26, targetSdk 34, compile SDK 34
- Android Gradle Plugin ghi trong inventory: 8.13.2
- Build revision ghi trong APK metadata: `327d5eb1220f8de8102e647096df2e7ea5df9475`

Xem:
- [APK inventory](recovery/APK_INVENTORY.md)
- [Android rebuild baseline](docs/ANDROID_REBUILD_BASELINE.md)
- [PRO payment implementation status](docs/PRO_PAYMENT_IMPLEMENTATION_STATUS.md)

## Cấu trúc dữ liệu phục hồi

- `recovered/vTranslate/java/`: Java decompile do JADX tái dựng.
- `recovered/vTranslate/resources/`: manifest, resources, assets và Smali do APKTool giải mã.
- `recovery/`: script và tài liệu kiểm kê APK.

## Nguyên tắc an toàn khi tái dựng

- Giữ package gốc cho tới khi xác minh đầy đủ Firebase, provider authority và signing.
- Không xóa hoặc thay thế LicenseManager cũ trước khi có kiểm thử hồi quy.
- Không đưa Supabase service_role key, SePay secret hoặc admin secret vào APK.
- API thanh toán/giftcode phải lấy account_id từ danh tính đã xác minh ở backend, không tin dữ liệu app tự gửi.
- Không tạo file cấu hình Firebase giả hoặc tuyên bố APK build thành công khi CI chưa tạo được artifact.
