# ConTra PRO — quyết định gói và cấu hình thanh toán

## Quyết định đã chốt
- PRO 7 ngày: 15.000 VND.
- PRO 30 ngày: 50.000 VND (nhãn "Phổ biến").
- PRO 90 ngày: 130.000 VND (nhãn "Tiết kiệm").
- Cả ba gói cấp cùng một bộ quyền PRO; chỉ khác thời hạn.
- Gia hạn khi còn hạn phải cộng nối từ greatest(expires_at, now()).
- PRO vĩnh viễn cũ (contra_entitlements.pro_forever = true) luôn được giữ.
- Khi hết hạn, tài khoản trở về FREE; không xóa dữ liệu tài khoản hoặc mã thành viên cũ.

## Cấu hình nhận tiền (placeholder, chưa phải tài khoản thật)
- Ngân hàng: BVID (đúng chuỗi người dùng cung cấp; mã ngân hàng chưa được xác minh nên chưa tạo QR thật).
- Số tài khoản: __SET_BANK_ACCOUNT__
- Chủ tài khoản: __SET_ACCOUNT_HOLDER__
- Nội dung chuyển khoản: VTRANS {ACCOUNT_ID}
- Thời hạn đơn QR: 5 phút.
- Poll trạng thái từ app: 3 giây/lần trong tối đa 5 phút; có thể thay bằng Supabase Realtime.
- Không tạo QR thật cho đến khi có số tài khoản và tên chủ tài khoản được xác nhận.

## Luồng thanh toán bắt buộc
1. App gọi backend tạo order với account_id + plan_code.
2. Backend tự lấy giá từ contra_plans; không tin amount do app gửi.
3. Backend tạo transfer_content duy nhất, order hết hạn sau 5 phút và trả QR payload/QR URL.
4. SePay webhook gửi giao dịch đến Edge Function. Function phải xác minh đúng cơ chế xác thực webhook được SePay công bố (không tự giả định HMAC nếu tài liệu/tài khoản SePay không dùng cơ chế đó), rồi kiểm tra tài khoản nhận, số tiền, nội dung, trạng thái pending, thời hạn và mã giao dịch duy nhất.
5. Trong một transaction, đánh dấu order paid và cộng thời hạn vào entitlement. Webhook lặp lại không cộng ngày lần hai.
6. App chỉ hiển thị thành công khi backend xác nhận order paid.
7. Giftcode cũng phải đổi qua backend trong transaction; app không được tự cộng ngày hay tự ghi redeemed_count.

## Bảo mật
- Không đưa Supabase service_role/secret key hoặc SePay webhook secret vào APK.
- Không cho anon/authenticated tự sửa contra_entitlements, contra_payment_orders hoặc giftcode tables.
- Ngày 2026-12-11 đã thu hồi toàn bộ quyền ghi của anon trên contra_entitlements; anon hiện không còn quyền đọc bảng này. SELECT/INSERT/UPDATE chỉ dành cho authenticated có app_metadata.role = admin theo RLS; quyền INSERT/UPDATE vẫn bị giới hạn bởi policy PRO vĩnh viễn.
- Giữ RLS và chỉ cấp quyền cần thiết cho endpoint/RPC đã xác thực.
- Không dùng account_id do client tự khai báo làm bằng chứng sở hữu; phải gắn account_id với phiên đăng nhập hoặc xác minh mã thành viên hiện hữu.

## Trạng thái kiểm tra ngày 2026-12-11
- Supabase project contra-pro-admin (sfibzrpvfbvscbghbnjv) đang ACTIVE_HEALTHY.
- Đã có các bảng contra_plans, contra_plan_features, contra_entitlements, contra_payment_orders, contra_giftcodes và contra_giftcode_redemptions.
- Đã xác nhận PRO_7D, PRO_30D, PRO_90D có cùng 15 feature keys.
- Giá và thời hạn trong contra_plans hiện đúng 15.000/7, 50.000/30, 130.000/90.
- Các Edge Functions hiện thấy: contra-admin-password-reset, contra-admin-grant-pro, contra-admin-promo. Chưa thấy function tạo order, redeem giftcode cho app, poll order hoặc SePay webhook.
- Repo Android hiện chưa có Gradle wrapper/build.gradle/settings.gradle ở root; README xác nhận còn là bản phục hồi, chưa phải dự án Android build được.
- Đã thay policy đọc công khai contra_entitlements bằng policy chỉ admin đọc; đã xác minh anon không còn SELECT/INSERT/UPDATE trên bảng này.
- Đã khóa RPC get_contra_effective_features(text): anon/authenticated không còn EXECUTE; chỉ service_role gọi được. App phục hồi hiện dùng mã thành viên/Firebase RTDB, chưa gọi RPC Supabase này.
- Security Advisor còn báo 5 bảng RLS chưa có policy (feature grants, giftcode redemptions, giftcodes, payment orders, promo redemptions); hiện chưa mở quyền client cho các bảng này.
- Chưa tích hợp UI Compose, chưa cấu hình tài khoản nhận tiền, chưa kết nối SePay, chưa có APK mới.

## Bổ sung backend đã thực hiện ngày 2026-12-11\n- Đã tạo RPC `public.settle_contra_payment_order(uuid, text, bigint)` để xử lý cộng hạn và đánh dấu đơn đã thanh toán trong cùng transaction PostgreSQL.\n- RPC khóa dòng order (`FOR UPDATE`), chỉ nhận order pending chưa hết hạn, đối chiếu số tiền cố định theo 7/30/90 ngày, và dùng `provider_transaction_id` để chống xử lý webhook lặp.\n- Khi entitlement đang PRO có hạn, cộng nối từ hạn hiện tại; nếu `pro_forever = true` thì giữ nguyên quyền vĩnh viễn.\n- Đã kiểm tra quyền thực thi: `anon=false`, `authenticated=false`, `service_role=true`. RPC này chỉ là tầng settlement nội bộ; chưa có webhook SePay xác thực nên chưa thể tự xác nhận giao dịch thật.\n\n## Việc tiếp theo
1. Xác định cơ chế xác minh chủ tài khoản ConTra (mã thành viên/Firebase RTDB) để Edge Functions không tin account_id do app tự gửi; sau đó triển khai create-order, payment-status, redeem-giftcode, sepay-webhook.
2. Thêm cấu hình ngân hàng vào Supabase secrets/config, không hardcode trong APK.
3. Khôi phục cấu trúc Android Gradle và tích hợp màn hình chọn gói/thanh toán vào giao diện Compose hiện có (không tự viết Java BottomSheet tách rời vì app gốc dùng Compose).
4. Tích hợp một bộ entitlement checker duy nhất cho toàn bộ feature keys PRO.
5. Kiểm thử đơn hết hạn, webhook trùng, sai số tiền, sai nội dung, gia hạn, giftcode trùng và PRO vĩnh viễn trước khi phát hành.
