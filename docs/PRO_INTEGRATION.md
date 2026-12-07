# Tích hợp quyền PRO vĩnh viễn cho ConTra

Backend đã được tạo trong Supabase project `sfibzrpvfbvscbghbnjv`.

## API contract (read-only cho Android)

Ứng dụng chỉ cần đọc quyền theo mã định danh tài khoản đang có sẵn trong luồng đăng nhập hiện tại:

```http
GET https://sfibzrpvfbvscbghbnjv.supabase.co/rest/v1/contra_entitlements?select=pro_forever&account_id=eq.<URL_ENCODED_ACCOUNT_ID>
apikey: <SUPABASE_PUBLISHABLE_KEY>
```

- Nếu trả về một dòng có `pro_forever: true`: tài khoản có PRO vĩnh viễn.
- Nếu trả về mảng rỗng: tài khoản vẫn là FREE.
- Không có trường hết hạn; quyền không tự hết hạn.
- Chỉ cấp quyền từ Admin đã đăng nhập; APK không được ghi bảng.
- Publishable key được phép nhúng trong app; tuyệt đối không nhúng secret/service-role key.

## Việc chưa được tự động thay đổi trong APK

Repository hiện chứa APKTool/JADX output ở `recovered/vTranslate`, không có cấu trúc Android Gradle hoàn chỉnh. Manifest xác nhận package cũ là `com.tieuhongtuyen.vtranslate`; nhiều class UI/logic bị obfuscate. Chưa xác định được chính xác nơi app tạo/lưu account ID và nơi kiểm tra khóa/PRO.

Vì vậy chưa chèn truy vấn vào luồng app và chưa sửa bất kỳ tính năng nào. Trước khi tích hợp cần tái dựng Gradle project, xác định account ID thực tế từ code gốc, rồi thêm truy vấn chỉ đọc ở đúng điểm kiểm tra quyền. Không tạo ID mới, không đổi đăng nhập, không sửa OCR/dịch/phụ đề/giọng nói và phải build/test trước khi phát hành.
