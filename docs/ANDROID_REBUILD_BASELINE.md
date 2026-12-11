# Android rebuild baseline — ConTra

Ngày kiểm tra: 2026-12-11

## 1. Nguồn phục hồi đã có trong repo

- APK gốc được kiểm kê: `vTranslate_sign.apk`.
- Package trong manifest: `com.tieuhongtuyen.vtranslate`.
- Main Activity: `com.tieuhongtuyen.vtranslate.MainActivity`.
- Application class: `com.tieuhongtuyen.vtranslate.vTranslateApp`.
- Version gốc: `versionCode=75`, `versionName=8.0`.
- Android: `minSdk=26`, `targetSdk=34`, compile SDK 34.
- Android Gradle Plugin được ghi trong APK inventory: `8.13.2`.
- APK metadata ghi build revision: `327d5eb1220f8de8102e647096df2e7ea5df9475`.
- Repo hiện có khoảng 9,723 tệp Java do JADX tái dựng và 11,173 tệp Smali theo cây Git hiện tại.
- Manifest xác nhận ứng dụng dùng Compose/Firebase component discovery; các tệp Java phục hồi là mã decompile, không phải source Kotlin nguyên bản.

## 2. Những gì chưa có

Kiểm tra toàn bộ cây repo hiện tại không tìm thấy:
- `settings.gradle` hoặc `settings.gradle.kts`
- `build.gradle` hoặc `build.gradle.kts`
- `gradlew` / Gradle wrapper
- `gradle-wrapper.properties`
- `google-services.json`

Do đó repo chưa phải Android Gradle project có thể build. Không được tạo một APK giả hoặc tuyên bố build thành công chỉ từ thư mục Java/Smali phục hồi.

## 3. Danh tính ứng dụng

Giữ nguyên package gốc `com.tieuhongtuyen.vtranslate` trong giai đoạn phục hồi để tránh làm sai manifest, component name, Firebase options và chữ ký tương thích. Tên hiển thị ConTra có thể đổi riêng trong resources sau khi kiểm tra toàn bộ luồng khởi chạy.

Không đổi applicationId/package hoặc signing key tùy tiện. Nếu thay package, cần cập nhật đồng bộ manifest, provider authorities, Firebase config, deep links và mọi tham chiếu trong code.

## 4. Kế hoạch dựng lại có kiểm soát

1. Khôi phục cấu hình Gradle và phiên bản Kotlin/Compose từ metadata APK hoặc source revision đã xác minh.
2. Phân nhóm 9,723 Java decompile: app-owned code, generated code, thư viện bên thứ ba. Không compile toàn bộ Java dump một cách mù quáng.
3. Dùng Smali/APK gốc làm bằng chứng đối chiếu khi JADX bị lỗi hoặc thiếu logic.
4. Build bản debug trước, cài trên thiết bị thử nghiệm, kiểm tra khởi động, đăng nhập cũ, OCR, overlay, dịch và TTS.
5. Chỉ sau khi các luồng cũ ổn định mới thêm Supabase Auth, liên kết tài khoản và giao diện PRO.
6. Giữ nguyên kiểm tra license cũ trong giai đoạn chuyển đổi; chỉ thay đường đọc entitlement sau khi có test hồi quy cho tài khoản cũ và quyền PRO vĩnh viễn.

## 5. Hợp đồng xác thực cho tích hợp PRO

- App đăng nhập Supabase Auth và gửi access token tới Edge Function.
- Backend xác minh token với Supabase Auth; không tin user/account_id do app tự khai báo.
- Backend tra `contra_account_links` bằng `auth.uid()` để lấy account_id đã liên kết.
- Claim token chỉ được tạo sau khi admin xác minh chủ mã tài khoản cũ qua kênh tin cậy.
- Không đưa service_role key, SePay secret, hoặc admin secret vào APK.
- App không được gọi RPC nội bộ chỉ dành cho service_role.

## 6. Điều kiện trước khi tạo APK

- Có cấu hình Gradle đầy đủ và dependency đã đối chiếu.
- Có Firebase project config đúng với project gốc (không tự tạo file giả).
- Xác nhận applicationId và signing strategy.
- Build debug thành công trên CI.
- Có test cài đặt/nâng cấp và xác nhận dữ liệu license cũ không bị mất.

## 7. GitHub Actions kiểm thử APK từ Smali

Đã kiểm tra workflow hiện có: `.github/workflows/rebuild-smali-apk.yml`.

Workflow có trigger `workflow_dispatch` và thực hiện:
1. Checkout repo, cài Java 17.
2. Tải Apktool 3.0.3 và kiểm tra SHA-256.
3. Tạo keystore test tạm thời (không phải khóa ký phát hành).
4. Thay đúng một certificate pin cũ trong bản build tạm để test APK được ký bằng keystore vừa tạo; không sửa file Smali đã commit.
5. Dựng APK từ `recovered/vTranslate/resources`.
6. Kiểm tra package `com.tieuhongtuyen.vtranslate`, version 75/8.0.
7. zipalign, ký, xác minh chứng thư và upload artifact trong 7 ngày.

Đã kiểm tra trước điều kiện workflow: tệp `MainActivity.smali` tồn tại và chứa đúng một lần certificate pin cũ mà workflow tìm kiếm.

Giới hạn:
- Workflow này chỉ là APK test tái dựng từ Smali/resources, không phải Android Gradle build.
- APK ký bằng khóa tạm không thể cài đè lên bản gốc đã ký bằng khóa khác; cần gỡ bản cũ hoặc cài song song với applicationId khác (nhưng đổi applicationId cần cấu hình lại).
- Không dùng khóa tạm để phát hành cho người dùng.
- Chưa có kết quả run nào được xác minh trong lần kiểm tra này; cần chạy thủ công tại GitHub Actions > “Rebuild ConTra from Smali (test)” > “Run workflow”.
