# Dựng APK ConTra từ Smali (bản thử nghiệm)

Workflow: `.github/workflows/rebuild-smali-apk.yml`.

Workflow chạy thủ công bằng `workflow_dispatch` và tự chạy khi có commit lên nhánh `audit-fixes-14-day-trial`.

## Quy trình hiện tại

1. Cài Java 17 và Android build tools trên GitHub Actions.
2. Tải Apktool 3.0.3 và xác minh SHA-256.
3. Tạo keystore thử nghiệm tạm thời trong runner (không dùng GitHub secrets, không lưu keystore vào repo).
4. Tính SHA-256 chứng thư tạm và thay đúng một certificate pin trong bản workspace build. File Smali đã commit không bị sửa.
5. Dựng APK từ `recovered/vTranslate/resources` bằng Apktool.
6. Kiểm tra package gốc và version 75/8.0.
7. zipalign, ký APK, chạy `apksigner verify` và đối chiếu fingerprint.
8. Upload APK và báo cáo dưới dạng artifact có thời hạn 7 ngày.

## Giới hạn chữ ký

Khóa thử nghiệm được tạo mới ở mỗi lần chạy. APK từ lần chạy này **không thể cập nhật đè** APK từ lần chạy trước hoặc APK gốc vì chứng thư khác nhau. Muốn kiểm thử bản mới, cần gỡ bản test cũ trước; gỡ ứng dụng có thể xóa dữ liệu cục bộ. Không dùng khóa tạm để phát hành.

Việc `apksigner verify` thành công chỉ xác nhận chữ ký APK hợp lệ. Cần cài và mở app trên thiết bị để kiểm tra thêm certificate pin, Firebase/license, OCR, dịch, phụ đề, TTS và thư viện native.

## Không được bỏ qua

- Không xóa hoặc vô hiệu hóa certificate pin.
- Không ký bằng khóa thử nghiệm làm khóa phát hành.
- Không tuyên bố build thành công khi GitHub Actions chưa có run thành công và artifact đã được xác minh.
- Workflow này là build APK từ Smali/resources, không phải Android Gradle build.
