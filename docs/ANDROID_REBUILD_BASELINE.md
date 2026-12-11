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
- Repo hiện có khoảng 9,723 tệp Java do JADX tái dựng và 13,426 tệp Smali theo cây Git hiện tại.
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
5. Giữ toàn bộ chức năng miễn phí; không thêm PRO, paywall TTS hoặc feature entitlement.
6. Giữ nguyên LicenseManager cũ; chỉ đổi thời hạn dùng thử toàn app từ 7 lên 14 ngày, không sửa các nhánh xác thực/hết hạn khác.

## 5. Chính sách hiện hành

- Tất cả chức năng đều miễn phí trong 14 ngày dùng thử.
- Khi hết 14 ngày, toàn bộ ứng dụng bị khóa cho đến khi giấy phép hợp lệ được kích hoạt.
- Không triển khai PRO, paywall riêng cho TTS, gói 7/30/90 ngày hoặc entitlement theo tính năng.
- `trial_days_limit` mặc định trong `d9/k.smali` và nhánh dự phòng trong `t4.smali` đều là 14; Firebase Remote Config có thể ghi đè nên cấu hình từ xa cũng phải là số `14`.
- Không đưa service_role key, SePay secret hoặc admin secret vào APK.

## 6. Điều kiện trước khi tạo APK

- Có cấu hình Gradle đầy đủ và dependency đã đối chiếu.
- Có Firebase project config đúng với project gốc (không tự tạo file giả).
- Xác nhận applicationId và signing strategy.
- Build debug thành công trên CI.
- Có test cài đặt/nâng cấp và xác nhận dữ liệu license cũ không bị mất.

## 7. GitHub Actions kiểm thử APK từ Smali

Đã kiểm tra workflow hiện có: `.github/workflows/rebuild-smali-apk.yml`.

Workflow có trigger `workflow_dispatch` và tự chạy khi push lên nhánh `audit-fixes-14-day-trial`. Workflow thực hiện:
1. Checkout repo, cài Java 17 và Android build tools.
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
- Run `48815078436` trên nhánh `audit-fixes-14-day-trial` đã thành công; cả hai fallback 14 ngày, cú pháp script recovery, dựng Smali, package/version, zipalign và xác minh chữ ký đều pass.
- Artifact `ConTra-smali-test-apk` đã được tạo, dung lượng khoảng 100.6 MB, hết hạn 2026-12-18. Đây là APK test ký bằng khóa tạm, không phải bản phát hành và chưa được cài/kiểm thử runtime trên điện thoại.
