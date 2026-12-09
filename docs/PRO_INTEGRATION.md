# ConTra — tích hợp quyền PRO và thanh toán theo thời hạn

## Trạng thái triển khai

Backend Supabase: project `sfibzrpvfbvscbghbnjv` (`contra-pro-admin`).

Đã triển khai phần schema và hàm xử lý dữ liệu:

- Giữ nguyên `contra_entitlements.pro_forever` để không làm mất PRO vĩnh viễn hiện có.
- Thêm `contra_entitlements.expires_at` cho gói PRO có thời hạn.
- Tạo `contra_payment_orders` để lưu đơn QR, số tiền, nội dung chuyển khoản, thời hạn đơn 5 phút và mã giao dịch SePay.
- Tạo `contra_giftcodes` và `contra_giftcode_redemptions`.
- Tạo RPC `apply_contra_payment` và `apply_contra_giftcode`; chỉ role `service_role` được thực thi.
- Bật RLS và không cấp quyền đọc/ghi trực tiếp cho anon/authenticated trên các bảng đơn hàng và giftcode.
- Giới hạn quyền đọc công khai của `contra_entitlements` ở hai cột cũ `account_id, pro_forever`; `expires_at` chỉ được đọc qua backend.

Các mức giá được ràng buộc ở database:

| Gói | Số ngày | Giá |
|---|---:|---:|
| 7 ngày | 7 | 15.000đ |
| 30 ngày | 30 | 50.000đ |
| 90 ngày | 90 | 130.000đ |

## Phát hiện từ APK đã khôi phục

- Package: `com.tieuhongtuyen.vtranslate`.
- Activity khởi chạy: `MainActivity`.
- Giao diện dùng Kotlin/Jetpack Compose.
- ViewModel: lớp obfuscate `w8/m`, nhận `LicenseManager` (`d9/k`).
- LicenseManager tạo/lưu member code hiện tại; định dạng quan sát được: `VT-XXXX-XXXX`.
- Dùng thử mặc định: 7 ngày (`trial_days_limit`).
- Luồng bản quyền cũ dùng Firebase Realtime Database, gồm node licenses và active devices.
- MainActivity đang kiểm tra SHA-256 chữ ký APK trước khi hiển thị giao diện.

**Không tạo ID mới, không thay đổi đăng nhập, không xóa cơ chế chữ ký APK và không sửa các chức năng OCR/dịch/phụ đề/TTS.**

## Quy tắc quyền

1. Nếu `pro_forever = true`, luôn giữ PRO vĩnh viễn; `expires_at` không được dùng để hạ quyền.
2. Nếu `pro_forever = false` và `expires_at > now()`, tài khoản có PRO đến thời điểm đó.
3. Nếu hết hạn hoặc chưa có entitlement, tài khoản là FREE.
4. Khi gia hạn, ngày mới được cộng nối từ `greatest(expires_at, now())`.
5. Giao dịch SePay phải khớp đơn đang chờ, số tiền, nội dung chuyển khoản và mã giao dịch duy nhất trước khi cộng ngày.
6. Giftcode chỉ được đổi một lần trên mỗi tài khoản; việc tăng ngày và đánh dấu lượt đổi được xử lý trong transaction phía server.

## SePay

SePay hỗ trợ webhook HMAC-SHA256. Endpoint production phải xác minh chữ ký trên **raw request body**, timestamp và secret trước khi xử lý. SePay gửi `X-SePay-Signature` và `X-SePay-Timestamp`. Giao dịch vào phải được đối soát với đơn chờ; webhook lặp lại không được cộng ngày lần hai.

Tài liệu: https://developer.sepay.vn/vi/sepay-webhooks/xac-thuc

## Việc còn lại trước khi phát hành

- Chưa triển khai Edge Functions tạo đơn QR, kiểm tra trạng thái đơn, đổi giftcode và nhận webhook SePay.
- Chưa cấu hình ngân hàng nhận tiền và secret HMAC của SePay.
- Chưa tích hợp truy vấn entitlement vào Compose UI/LicenseManager.
- Repository chưa có Android Gradle project hoàn chỉnh; chưa thể build APK từ các file JADX/Smali hiện tại.
- Chưa có APK mới hoặc kiểm thử thanh toán thật.

Thông tin cần cấu hình ở Supabase Secrets (không commit vào GitHub): mã ngân hàng, số tài khoản nhận tiền, tên chủ tài khoản, và secret webhook SePay. Không đưa service-role key vào APK.
