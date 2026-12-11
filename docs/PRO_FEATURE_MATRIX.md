> **LƯU Ý — TÀI LIỆU LỊCH SỬ, KHÔNG CÒN LÀ CHÍNH SÁCH HIỆN HÀNH (2026-12-11):** Các mô tả PRO, paywall TTS, gói trả phí hoặc feature entitlement bên dưới đã bị thay thế. Chính sách hiện tại: mọi chức năng đều miễn phí trong thời gian dùng thử 14 ngày; khi hết hạn, toàn bộ ứng dụng bị khóa cho đến khi giấy phép hợp lệ được kích hoạt. Không triển khai các đề xuất PRO trong tài liệu này. Giữ nội dung để tra cứu lịch sử và đối chiếu mã APK.

# ConTra — Ma trận FREE / PRO

Cập nhật: 2026-12-11

## 1. Bốn chức năng chính

| Chức năng | Quyền |
|---|---|
| Trình biên tập video | FREE |
| Dịch màn hình | FREE |
| Tải video | FREE |
| Text To Speech | PRO |

Không được biến các feature key nội bộ thành chức năng chính riêng trên giao diện.

## 2. Ba quyền kỹ thuật thuộc Text To Speech

Chỉ ba key sau được cấp bởi các gói PRO:

- `tts_vieneu` — sử dụng tính năng tạo giọng nói VieNeu.
- `voice_cloning` — tải thành phần cần thiết và thực hiện nhân bản giọng nói.
- `voice_model_download` — tải hoặc nhập mô hình giọng nói.

Tất cả quyền còn lại là FREE, bao gồm OCR, dịch màn hình, xử lý phụ đề và các engine dịch.

## 3. Các gói PRO

| Gói | Giá | Quyền |
|---|---:|---|
| PRO 7 ngày | 15.000đ | Cùng bộ quyền PRO |
| PRO 30 ngày | 50.000đ | Cùng bộ quyền PRO |
| PRO 90 ngày | 130.000đ | Cùng bộ quyền PRO |
| PRO vĩnh viễn | Admin cấp | Cùng bộ quyền PRO |

Khác biệt giữa các gói chỉ là thời hạn, không phải số lượng tính năng.

## 4. Điểm cần khóa trong Android

- Kiểm tra `tts_vieneu` trước khi mở luồng tổng hợp giọng nói.
- Kiểm tra `voice_model_download` trước khi tải hoặc nhập mô hình VieNeu.
- Kiểm tra `voice_cloning` trước khi tải mô hình cloning hoặc chạy clone từ audio.
- Khi thiếu quyền, hiển thị thông báo yêu cầu PRO; không làm crash app và không chặn các chức năng FREE.
- Không chỉ ẩn nút giao diện: phải kiểm tra quyền tại cả điểm thực thi hành động.

## 5. Kiểm thử bắt buộc

1. Tài khoản FREE: biên tập video, dịch màn hình, tải video vẫn dùng được.
2. Tài khoản FREE: TTS, tải mô hình TTS và clone giọng đều bị chặn đúng thông báo.
3. Tài khoản PRO còn hạn: cả ba quyền TTS hoạt động.
4. PRO hết hạn: ba quyền TTS bị khóa lại; các quyền FREE không đổi.
5. PRO vĩnh viễn do admin cấp: ba quyền TTS luôn hoạt động.
6. Không có entitlement hoặc backend lỗi: không tự nâng thành PRO.
7. Đổi tài khoản/đăng xuất: không giữ cache quyền PRO của tài khoản trước.

## 6. Trạng thái triển khai

- Backend `contra_plan_features`: đã cấu hình FREE và ba gói PRO theo ma trận trên.
- Edge Function `contra-admin-promo`: allowlist chỉ chấp nhận ba key TTS.
- Android APK phục hồi hiện tại: build Smali thành công, nhưng chưa được xác nhận đã tích hợp kiểm tra entitlement mới. Không coi APK phục hồi baseline là bản PRO/FREE hoàn chỉnh.
