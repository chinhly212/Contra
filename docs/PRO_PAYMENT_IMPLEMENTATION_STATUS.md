> **LƯU Ý — TÀI LIỆU LỊCH SỬ, KHÔNG CÒN LÀ CHÍNH SÁCH HIỆN HÀNH (2026-12-11):** Các mô tả PRO, paywall TTS, gói trả phí hoặc feature entitlement bên dưới đã bị thay thế. Chính sách hiện tại: mọi chức năng đều miễn phí trong thời gian dùng thử 14 ngày; khi hết hạn, toàn bộ ứng dụng bị khóa cho đến khi giấy phép hợp lệ được kích hoạt. Không triển khai các đề xuất PRO trong tài liệu này. Giữ nội dung để tra cứu lịch sử và đối chiếu mã APK.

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

## Bổ sung backend đã thực hiện ngày 2026-12-11
- Đã khóa `get_contra_effective_features(text)`: anon/authenticated không còn EXECUTE; chỉ service_role được gọi. App phục hồi hiện vẫn đọc license từ Firebase RTDB theo mã thành viên lưu cục bộ.
- Đã tạo `apply_contra_paid_order(uuid,text,bigint,text)`: khóa dòng order, kiểm tra pending/chưa hết hạn, số tiền đúng theo gói 7/30/90 ngày, nội dung chuyển khoản trùng khớp và mã giao dịch duy nhất; cộng nối hạn, giữ nguyên PRO vĩnh viễn.
- Đã tạo `redeem_contra_giftcode(text,text)`: khóa dòng giftcode, kiểm tra mã hợp lệ/hạn dùng/số lượt/đổi trùng, ghi lịch sử đổi và cộng ngày trong cùng transaction.
- Hai RPC mới chỉ cho service_role thực thi; anon/authenticated bị chặn. Đây là lớp xử lý DB, chưa phải Edge Function và chưa tự xác minh danh tính người dùng hoặc webhook SePay.

## Việc tiếp theo
1. Xác định cơ chế xác minh chủ mã thành viên ConTra. App hiện đọc mã từ kho lưu cục bộ và tra Firebase RTDB; chưa thấy phiên Supabase Auth. Sau đó mới triển khai create-order, payment-status, redeem-giftcode và sepay-webhook an toàn.
2. Thêm cấu hình ngân hàng vào Supabase secrets/config sau khi xác nhận chính xác ngân hàng và thông tin nhận tiền.
3. Khôi phục cấu trúc Android Gradle và tích hợp màn hình chọn gói/thanh toán vào giao diện Compose hiện có.
4. Tích hợp một bộ entitlement checker duy nhất cho toàn bộ feature keys PRO.
5. Kiểm thử đơn hết hạn, webhook trùng, sai số tiền/nội dung, gia hạn, giftcode trùng và PRO vĩnh viễn trước phát hành.

## Kiểm tra danh tính Firebase — 2026-12-11

Đã kiểm tra trực tiếp các tệp phục hồi:

- `recovered/vTranslate/resources/smali/d9/k.smali`: LicenseManager lấy mã thành viên qua `d9/k.c()`, sau đó đăng ký listener tại node Firebase `licenses/{memberCode}`.
- Cùng tệp cho thấy mã thành viên được đọc từ SharedPreferences bằng khóa `adc_enc`; nếu không có giá trị thì lấy mã mặc định từ state nội bộ. Giá trị nằm trên thiết bị không phải bằng chứng xác thực quyền sở hữu tài khoản.
- `AndroidManifest.xml` có các registrar Firebase Realtime Database và Remote Config. Không thấy registrar Firebase Authentication trong danh sách component được khai báo ở manifest đã khôi phục.
- Repo không có `google-services.json`, Firebase Admin service credential, Gradle wrapper hoặc cấu hình Android Gradle đầy đủ ở root.
- Vì vậy hiện chưa có bằng chứng về Firebase ID token hoặc phiên đăng nhập phía máy chủ có thể xác minh ở Supabase Edge Function. Chỉ gửi `account_id`/member code từ app lên API sẽ tạo lỗ hổng giả mạo tài khoản và nhận PRO cho người khác.

### Quyết định an toàn

1. Chưa triển khai endpoint app-facing nhận `account_id` do client tự khai báo.
2. Không đưa service_role key, SePay secret hoặc khóa quản trị vào APK.
3. Trước khi mở API tạo đơn/tra cứu đơn/đổi giftcode, cần có một chứng thư danh tính phía máy chủ gắn member code với tài khoản đã xác minh. Hướng phù hợp là bổ sung Firebase Authentication cho app và xác minh Firebase ID token ở backend; hoặc dùng một dịch vụ xác thực máy chủ khác có thể phát hành token đã ký. App Check/Play Integrity có thể hỗ trợ xác minh ứng dụng, nhưng không thay thế xác minh chủ tài khoản.
4. Sau khi có luồng xác thực, API mới lấy account_id từ danh tính đã xác minh, không tin account_id trong body. Các RPC thanh toán và giftcode hiện vẫn chỉ dành cho service_role.

### Bằng chứng đã kiểm tra

- `d9/k.smali` quanh đoạn đọc SharedPreferences khóa `adc_enc` và đoạn gắn listener vào node licenses.
- `AndroidManifest.xml` trong thư mục resources và Java resources.
- `README.md` xác nhận repo vẫn là bản phục hồi, chưa phải Android project buildable.

## Cầu nối liên kết tài khoản — 2026-12-11

Đã tạo nền tảng liên kết tài khoản Supabase Auth với mã tài khoản ConTra cũ:

### Bảng riêng tư

- `contra_account_links`: ánh xạ một-một `auth.users.id` sang `account_id`; mỗi user và mỗi account chỉ liên kết một lần.
- `contra_account_link_claims`: lưu SHA-256 của mã liên kết dùng một lần, account_id, thời hạn và người đã nhận.
- Cả hai bảng bật RLS; không cấp quyền đọc/ghi cho `anon` hoặc `authenticated`. Chỉ backend `service_role` quản lý bảng.

### RPC

- `create_contra_account_claim(account_id, ttl_minutes)`: chỉ `service_role` gọi được; tạo token ngẫu nhiên 256-bit dạng HEX, chỉ lưu SHA-256, thời hạn 10–1440 phút. Backend quản trị sẽ dùng hàm này sau khi xác minh chủ tài khoản cũ.
- `claim_contra_account(token)`: chỉ `authenticated` gọi được; lấy user từ `auth.uid()`, kiểm tra token còn hạn/chưa dùng, khóa bản ghi, từ chối nếu user hoặc account đã liên kết, sau đó ghi liên kết và đánh dấu token đã dùng trong cùng transaction.
- Không có API công khai nào cho phép người dùng tự chọn account_id. Token chỉ được trả một lần từ hàm backend quản trị; cơ sở dữ liệu chỉ lưu hash.

### Kiểm tra quyền sau khi tạo

- Hai bảng đều có RLS bật.
- `anon` và `authenticated` không có quyền SELECT trên hai bảng.
- `claim_contra_account`: anon=false, authenticated=true, service_role=false.
- `create_contra_account_claim`: chỉ service_role được EXECUTE.

### Trạng thái còn thiếu

Đây mới là cầu nối dữ liệu, chưa phải tính năng dùng được trong APK. Cần:
1. Tạo luồng đăng ký/đăng nhập Supabase Auth trong Android app.
2. Xây endpoint quản trị xác minh chủ mã thành viên cũ rồi mới gọi `create_contra_account_claim`; tuyệt đối không tự phát claim token cho account_id do người lạ khai báo.
3. Xây UI nhập claim token và gọi `claim_contra_account` bằng phiên Supabase Auth.
4. Sau khi liên kết xong, các API thanh toán/giftcode phải lấy account_id từ `contra_account_links` theo `auth.uid()`, không nhận account_id từ client.

Không tạo claim token thật và không liên kết tài khoản nào trong lần triển khai này.


## Chính sách quyền mới nhất — 2026-12-11

Người dùng chốt lại: **chỉ Text To Speech là PRO; tất cả chức năng khác đều FREE.** Quyết định này thay thế chính sách feature split cũ.

- FREE: trình biên tập video, dịch màn hình/OCR/engine dịch, tải video và mọi chức năng không thuộc Text To Speech.
- PRO: tts_vieneu, voice_cloning, voice_model_download.
- PRO 7 ngày 15.000đ, PRO 30 ngày 50.000đ và PRO 90 ngày 130.000đ có cùng quyền lợi TTS, chỉ khác thời hạn.
- PRO vĩnh viễn cũ phải tiếp tục được giữ nguyên.

### Supabase đã cập nhật và xác minh

Bảng contra_plan_features đã được đồng bộ:
- FREE: 12 quyền (không có 3 key TTS).
- Mỗi gói PRO có đúng 3 key TTS giống nhau.
- Giá và thời hạn các gói không thay đổi.

### Phần chưa hoàn thành

- Chưa tích hợp bộ kiểm tra quyền mới vào app Android.
- Chưa sửa giao diện Compose/Smali và phần mô tả quyền lợi trong màn hình mua gói.
- Chưa đồng bộ giao diện Admin để chỉ cấp/quản lý đúng quyền PRO TTS theo chính sách mới.
- Chưa build hoặc phát hành APK mới. Repo vẫn là mã phục hồi, chưa có Android Gradle project hoàn chỉnh.
- Chưa thay đổi thanh toán, webhook, QR hoặc cấu hình tài khoản ngân hàng.


## Đồng bộ bộ quyền hiệu lực — 2026-12-11

Đã sửa RPC public.get_contra_effective_features(text) để hợp nhất quyền FREE với quyền của gói đang hiệu lực và các quyền cấp riêng còn hạn. Không còn nhánh đặc biệt tự mở toàn bộ feature_catalog khi pro_forever=true; PRO vĩnh viễn giờ nhận đúng mapping PRO hiện tại, tức 12 quyền FREE + 3 quyền Text To Speech. Đã chạy kiểm thử transaction tạm cho PRO_7D và PRO_FOREVER, xác nhận cả hai trả đúng 15 quyền (12 FREE + 3 TTS); dữ liệu test đã rollback, không tạo tài khoản thật.

Đã bổ sung giá trị GIFT vào check constraint contra_entitlements.plan_code_check vì RPC redeem_contra_giftcode hiện ghi plan_code='GIFT'. RPC effective features ánh xạ GIFT còn hạn về bộ quyền PRO_7D, vì vậy giftcode cấp thời hạn PRO cũng chỉ mở nhóm Text To Speech cộng với quyền FREE. Constraint đã được đọc lại xác nhận. Chưa chạy redeem giftcode end-to-end với mã thật.


## Cập nhật chính sách quyền mới nhất — 2026-12-11

Quyết định mới nhất của người dùng thay thế mọi chính sách phân tầng trước đó:

- FREE: trình biên tập video, dịch màn hình/OCR/phụ đề và engine dịch, tải video, cùng mọi chức năng không thuộc Text To Speech.
- PRO duy nhất: Text To Speech, gồm `tts_vieneu`, `voice_cloning`, `voice_model_download`.
- PRO 7 ngày (15.000đ), 30 ngày (50.000đ), 90 ngày (130.000đ) và PRO vĩnh viễn có cùng quyền lợi TTS; chỉ thời hạn khác nhau.
- Supabase `contra_plan_features` đã được cập nhật và truy vấn xác minh: FREE có 12 key không phải TTS; mỗi gói PRO có đúng 3 key TTS.
- RPC `get_contra_effective_features` hợp nhất 12 quyền FREE với 3 quyền TTS khi PRO còn hiệu lực; PRO vĩnh viễn không được tự mở toàn bộ feature catalog.
- Edge Function `contra-admin-promo` đã nâng lên version 4, vẫn yêu cầu JWT Admin, và kiểm tra allowlist phía máy chủ để mã cấp quyền feature chỉ được chứa 3 key TTS. Giao diện Admin web chỉ hiển thị 3 key TTS trong danh sách cấp PRO.

**Giới hạn triển khai còn lại:** mã phục hồi Android trong repo ConTra chưa có Android Gradle project hoàn chỉnh; chưa có entitlement checker được nối vào các điểm gọi tính năng trong APK, chưa có UI mua gói/đổi mã trong APK, và chưa build/kiểm thử APK mới. Vì vậy không được coi việc cập nhật database/Admin là đã hoàn tất cập nhật app. Giữ nguyên LicenseManager/Firebase cũ, mã thành viên, secure cache/HMAC, device tracking và signature check trong khi tích hợp app; không khóa nhầm ba nhóm chức năng FREE.
