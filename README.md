# ConTra — APK recovery and rebuild

Repository này lưu mã Java/Smali và tài nguyên được khôi phục từ APK gốc để kiểm tra, sửa lỗi và tái dựng ConTra.

## Chính sách ứng dụng hiện hành

- Toàn bộ chức năng trong ứng dụng đều miễn phí trong thời gian dùng thử.
- Dùng thử toàn ứng dụng: **14 ngày**.
- Hết 14 ngày: khóa toàn bộ ứng dụng cho đến khi giấy phép hợp lệ được kích hoạt.
- Không áp dụng gói PRO, paywall riêng cho TTS, gói 7/30/90 ngày hoặc feature entitlement.
- Không thay thế/bỏ qua LicenseManager cũ, kiểm tra thời gian, thiết bị, Firebase hoặc kiểm tra chứng thư APK.

**Lưu ý về thời hạn:** mã Smali đặt `trial_days_limit = 14` làm giá trị mặc định khi Remote Config không cung cấp giá trị khác. Firebase Remote Config có thể ghi đè giá trị mặc định; cấu hình production cũng phải đặt `trial_days_limit` thành số `14`. Repo không chứa file cấu hình Remote Config hoặc quyền truy cập Firebase Console, nên không thể xác nhận giá trị từ xa đã được đổi.

Các tài liệu PRO/TTS cũ trong thư mục `docs/` được giữ làm hồ sơ lịch sử, không phải yêu cầu hiện hành.

## Trạng thái repo

- [x] APK đã được giải mã bằng JADX và APKTool.
- [x] Package gốc: `com.tieuhongtuyen.vtranslate`.
- [x] LicenseManager cũ và listener Firebase đã được định vị.
- [x] Giá trị mặc định thời gian dùng thử đã đổi từ 7 thành 14 ngày.
- [x] Script recovery được cập nhật để ràng buộc dấu hoàn tất từng bước với SHA-256 của APK đầu vào.
- [ ] Chạy CI dựng APK từ Smali và xác nhận artifact.
- [ ] Kiểm thử cài đặt, khởi chạy, trial 14 ngày và trạng thái khóa trên thiết bị.
- [ ] Khôi phục Android Gradle project đầy đủ (nếu cần build từ source Kotlin/Java).

## Thông tin APK gốc

- Package: `com.tieuhongtuyen.vtranslate`
- Main Activity: `com.tieuhongtuyen.vtranslate.MainActivity`
- Application: `com.tieuhongtuyen.vtranslate.vTranslateApp`
- Version: `versionCode=75`, `versionName=8.0`
- minSdk 26, targetSdk 34, compile SDK 34.

## Cấu trúc

- `recovered/vTranslate/java/`: mã Java tái dựng bởi JADX; không phải source Kotlin/Java nguyên bản.
- `recovered/vTranslate/resources/`: manifest, resources, assets và Smali do APKTool giải mã.
- `recovery/`: script và tài liệu phục hồi.
- `.github/workflows/rebuild-smali-apk.yml`: workflow build APK thử nghiệm từ Smali.

## Build và chữ ký

Repo hiện **không phải Android Gradle project hoàn chỉnh**: không có Gradle wrapper, `settings.gradle`, `build.gradle` hoặc `google-services.json` ở root. Workflow hiện tại dùng APKTool để dựng lại từ Smali/resources; nó không thay thế Android Gradle build.

Workflow tạo khóa ký thử nghiệm tạm thời và thay đúng certificate pin trong workspace build để kiểm tra APK test. APK test không thể cài đè lên APK gốc đã ký bằng chứng thư khác. Không dùng khóa tạm làm khóa phát hành và không xóa/bỏ qua kiểm tra chữ ký.

## Nguyên tắc bảo toàn

- Giữ package gốc và các provider/component authorities.
- Không thay hoặc vô hiệu hóa LicenseManager, secure storage/HMAC, Firebase listeners, device tracking hay time-integrity checks.
- Không tạo Firebase config giả.
- Không đưa service-role key, admin secret hoặc webhook secret vào APK.
- Không tuyên bố APK build thành công cho đến khi CI có kết quả thành công và artifact được kiểm tra.
