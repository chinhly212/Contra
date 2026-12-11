# Dựng APK ConTra từ Smali (bản thử nghiệm)

Workflow: `.github/workflows/rebuild-smali-apk.yml`

Workflow dựng lại từ `recovered/vTranslate/resources`, giữ package/version gốc và kiểm tra chứng thư trước khi xuất artifact.

## 1. Tạo khóa ký thử nghiệm một lần

Trên Termux hoặc máy có JDK:

```sh
keytool -genkeypair -v \
  -keystore contra-test.jks \
  -alias contra-test \
  -keyalg RSA -keysize 2048 -validity 10000
```

Giữ file `contra-test.jks` và mật khẩu ở nơi an toàn. Không tạo khóa mới cho mỗi lần build, nếu không APK mới sẽ không cập nhật được trên bản thử nghiệm đã cài.

## 2. Thêm GitHub Actions Secrets

Mở Settings → Secrets and variables → Actions → New repository secret trong repository.

Tạo đủ 4 secrets:

- `CONTRA_TEST_KEYSTORE_BASE64`: nội dung Base64 của file keystore.
- `CONTRA_TEST_KEYSTORE_PASSWORD`: mật khẩu keystore.
- `CONTRA_TEST_KEY_ALIAS`: `contra-test` (hoặc alias đã chọn).
- `CONTRA_TEST_KEY_PASSWORD`: mật khẩu private key.

Lấy Base64 trên Termux:

```sh
base64 -i contra-test.jks | tr -d '\n'
```

Dán toàn bộ kết quả làm giá trị secret. Không commit keystore, Base64 hay mật khẩu vào repository và không gửi chúng trong chat.

## 3. Chạy build

Mở tab Actions → **Rebuild ConTra from Smali (test)** → Run workflow.

Khi chạy thành công, mở run vừa hoàn tất và tải artifact `ConTra-smali-test-apk`.

## 4. Các kiểm tra được tự động thực hiện

- Xác minh SHA-256 của Apktool 3.0.3.
- Tính SHA-256 chứng thư DER của khóa thử nghiệm.
- Thay đúng một giá trị pin trong bản workspace của `MainActivity.smali`; file gốc trên GitHub không bị sửa.
- Giữ nguyên logic kiểm tra chữ ký: chứng thư khác vẫn bị từ chối.
- Dựng APK từ Smali/resources, kiểm tra package `com.tieuhongtuyen.vtranslate`, versionCode 75 và versionName 8.0.
- Ký APK, chạy `apksigner verify` và đối chiếu fingerprint chứng thư với khóa đã cấu hình.

## 5. Kiểm thử trên điện thoại

Cài bản thử nghiệm trên thiết bị không có bản cài đặt cần giữ dữ liệu. APK ký bằng khóa mới không thể cài đè lên ứng dụng đang ký bằng chứng thư cũ; Android sẽ báo xung đột chữ ký. Gỡ bản cũ có thể làm mất dữ liệu cục bộ, vì vậy hãy sao lưu trước.

Việc `apksigner verify` thành công chỉ xác nhận chữ ký APK hợp lệ. Cần cài và mở app để xác nhận thêm kiểm tra pin trong ứng dụng, Firebase/license, OCR, dịch, phụ đề, TTS và các thư viện native.

**Không dùng khóa thử nghiệm làm khóa phát hành chính thức.** Chuyển sang phát hành cần lưu trữ khóa ký lâu dài và quy trình cập nhật/chuyển chứng thư riêng.
