> **LƯU Ý — TÀI LIỆU LỊCH SỬ, KHÔNG CÒN LÀ CHÍNH SÁCH HIỆN HÀNH (2026-12-11):** Các mô tả PRO, paywall TTS, gói trả phí hoặc feature entitlement bên dưới đã bị thay thế. Chính sách hiện tại: mọi chức năng đều miễn phí trong thời gian dùng thử 14 ngày; khi hết hạn, toàn bộ ứng dụng bị khóa cho đến khi giấy phép hợp lệ được kích hoạt. Không triển khai các đề xuất PRO trong tài liệu này. Giữ nội dung để tra cứu lịch sử và đối chiếu mã APK.

# ConTra — tích hợp quyền tính năng, PRO và mã khuyến mãi

## Trạng thái triển khai

Backend Supabase: project `sfibzrpvfbvscbghbnjv` (`contra-pro-admin`).

Đã triển khai schema và hàm xử lý dữ liệu cơ bản:

- Giữ nguyên `contra_entitlements.pro_forever` để không làm mất PRO vĩnh viễn hiện có.
- Có `contra_entitlements.expires_at` cho gói PRO có thời hạn.
- Có `contra_payment_orders` để lưu đơn thanh toán, số tiền, nội dung chuyển khoản, thời hạn đơn 5 phút và mã giao dịch SePay.
- Có `contra_giftcodes` và `contra_giftcode_redemptions`.
- Có RPC `apply_contra_payment` và `apply_contra_giftcode`; chỉ role `service_role` được thực thi.
- RLS bật; không cấp quyền đọc/ghi trực tiếp cho anon/authenticated trên bảng đơn hàng và giftcode.
- Quyền đọc công khai của `contra_entitlements` chỉ giới hạn ở hai cột cũ `account_id, pro_forever`; `expires_at` phải đọc qua backend.

## Gói bán

| Gói | Thời hạn | Giá |
|---|---:|---:|
| 7 ngày | 7 ngày | 15.000đ |
| 30 ngày | 30 ngày | 50.000đ |
| 90 ngày | 90 ngày | 130.000đ |

Trong app, khi người dùng chọn một gói, phần mô tả ngay bên dưới phải đổi theo gói đang chọn: giá, thời hạn, danh sách quyền lợi và các tính năng được mở. Không dùng chung một mô tả cho cả ba gói.

## Mô hình quyền theo từng tính năng

Không chỉ dùng một cờ FREE/PRO toàn cục. Cần có danh mục tính năng ổn định (feature key) và chính sách quyền theo gói:

- FREE: mở chức năng cơ bản/ít quan trọng; khóa chức năng PRO quan trọng.
- PRO_7D: mở danh sách tính năng của gói 7 ngày.
- PRO_30D: mở danh sách tính năng của gói 30 ngày.
- PRO_90D: mở danh sách tính năng của gói 90 ngày.
- PRO_FOREVER: giữ toàn bộ quyền PRO vĩnh viễn.
- PROMO: mã khuyến mãi có thể cấp một hoặc nhiều feature key cụ thể, cấp một gói/thời hạn, hoặc mở gói FREE nâng cao (ví dụ quyền lợi tương đương một gói miễn phí 7 ngày). Quyền khuyến mãi phải được lưu riêng và có ngày hết hạn/giới hạn sử dụng.

Mọi tính năng được bảo vệ phải hỏi bộ kiểm tra quyền trung tâm (feature entitlement checker). Không rải điều kiện `isPro` tùy tiện trong UI. Khi hết hạn, chỉ quyền đến từ gói hết hạn/mã hết hạn bị thu hồi; quyền FREE mặc định và quyền vĩnh viễn khác vẫn giữ nguyên.

**Chưa tự gán tên tính năng cụ thể vào các gói** vì cần lập danh sách chức năng thật từ mã nguồn ConTra để không khóa nhầm tính năng. Danh sách feature key cần được thống nhất trước khi bật chính sách production.

## Mã khuyến mãi — yêu cầu Admin

Admin cần có nút **Tạo mã khuyến mãi** và biểu mẫu:

- Mã do admin tự nhập hoặc tạo ngẫu nhiên; chuẩn hóa chữ hoa và loại bỏ khoảng trắng.
- Chọn loại quyền: mở một/nhiều tính năng cụ thể; cấp quyền lợi theo gói; hoặc cấp gói FREE nâng cao.
- Chọn thời hạn quyền (số ngày hoặc ngày hết hạn), số lượt đổi tối đa, số lượt trên mỗi tài khoản và trạng thái bật/tắt.
- Có phần xem trước quyền lợi trước khi bấm **Lưu**.
- Sau khi lưu, hiển thị mã và nút sao chép; danh sách mã có thể xem số lượt đã dùng, hạn dùng và bật/tắt.
- Không lưu mã khuyến mãi dạng quyền cấp do client tự quyết định. Server phải lưu cấu hình quyền của mã.

## Đổi mã trong app

- Người dùng nhập mã trong màn hình PRO.
- App gửi mã + account ID hiện có tới backend.
- Backend kiểm tra mã tồn tại, đang bật, còn hạn, còn lượt, chưa được tài khoản này đổi (nếu giới hạn một lần), sau đó cấp đúng feature keys/gói được cấu hình.
- Backend trả về quyền hiệu lực; app cập nhật trạng thái giao diện.
- Mã sai/hết hạn/hết lượt/đã đổi phải có thông báo dễ hiểu.
- Việc kiểm tra và cấp quyền phải nguyên tử ở server; không cho app tự ghi quyền hoặc tự chọn feature key.

## Quy tắc quyền và gia hạn

1. Nếu `pro_forever = true`, luôn giữ PRO vĩnh viễn; `expires_at` không được dùng để hạ quyền.
2. Nếu `pro_forever = false` và `expires_at > now()`, tài khoản có quyền gói PRO đến thời điểm đó.
3. Khi hết hạn hoặc chưa có entitlement, tài khoản quay về quyền FREE cộng với các quyền khuyến mãi còn hiệu lực.
4. Khi gia hạn, ngày mới được cộng nối từ `greatest(expires_at, now())`.
5. Giao dịch thanh toán phải khớp đơn chờ, số tiền, nội dung chuyển khoản và mã giao dịch duy nhất trước khi cộng ngày.
6. Webhook lặp lại không được cộng ngày lần hai.
7. Mã khuyến mãi phải có giới hạn và chống đổi lặp; việc cấp quyền và ghi nhận lượt đổi phải thực hiện trong cùng transaction.
8. Quyền tính năng được hợp nhất từ FREE + gói đang hiệu lực + PRO vĩnh viễn (nếu có) + các quyền khuyến mãi đang hiệu lực.

## Thanh toán thử nghiệm trong app

Trước khi tích hợp SePay, app có thể có màn hình thử nội bộ để kiểm tra chọn gói, nội dung quyền lợi, bộ đếm 5 phút, ô mã khuyến mãi và trạng thái đơn. Nút mô phỏng thanh toán chỉ được bật trong build debug/test, không được cấp entitlement thật trên production.

## SePay

SePay hỗ trợ webhook HMAC-SHA256. Endpoint production phải xác minh chữ ký trên raw request body, timestamp và secret trước khi xử lý. Giao dịch vào phải được đối soát với đơn chờ; webhook lặp lại không được cộng ngày lần hai.

Tài liệu: https://developer.sepay.vn/vi/sepay-webhooks/xac-thuc

## Phát hiện từ APK đã khôi phục

- Package: `com.tieuhongtuyen.vtranslate`.
- Activity khởi chạy: `MainActivity`.
- Giao diện dùng Kotlin/Jetpack Compose.
- ViewModel: lớp obfuscate `w8/m`, nhận `LicenseManager` (`d9/k`).
- LicenseManager tạo/lưu member code hiện tại; định dạng quan sát được: `VT-XXXX-XXXX`.
- Dùng thử mặc định: 7 ngày (`trial_days_limit`).
- Luồng bản quyền cũ dùng Firebase Realtime Database, gồm node licenses và active devices.
- MainActivity đang kiểm tra SHA-256 chữ ký APK trước khi hiển thị giao diện.

**Không tạo ID mới, không thay đổi đăng nhập, không xóa cơ chế chữ ký APK và không sửa các chức năng OCR/dịch/phụ đề/TTS ngoài phần kiểm tra quyền của tính năng.**

## Việc còn lại trước khi phát hành

- Chưa triển khai Edge Functions tạo đơn QR, kiểm tra trạng thái đơn, đổi mã khuyến mãi và nhận webhook SePay.
- Chưa cấu hình ngân hàng nhận tiền và secret HMAC của SePay.
- Chưa tích hợp entitlement checker vào Compose UI/LicenseManager.
- Chưa triển khai giao diện Admin tạo/quản lý mã khuyến mãi trong repo admin.
- Repository ConTra chưa có Android Gradle project hoàn chỉnh; hiện có mã JADX/Smali khôi phục, chưa thể xác nhận build APK từ trạng thái này.
- Chưa có APK mới hoặc kiểm thử thanh toán thật.

Thông tin cần cấu hình ở Supabase Secrets (không commit vào GitHub): mã ngân hàng, số tài khoản nhận tiền, tên chủ tài khoản, và secret webhook SePay. Không đưa service-role key vào APK.


## Đối chiếu sâu LicenseManager từ Smali

Đã đọc trực tiếp `recovered/vTranslate/resources/smali/d9/k.smali` và `.../MainActivity.smali`:

- `d9/k` đúng là LicenseManager; nó nhận `DataStoreManager`, `SecureLicenseStore`, `memberCodeOverrideManager`, `deviceTrackerManager`, `deviceFingerprintHelper` và `licenseDeviceResolver`.
- Member code lấy từ khóa SharedPreferences `adc_enc`; nếu chưa có thì lấy mã mặc định từ bộ tạo ID. Mã override có thể được ưu tiên nếu tồn tại. Vì vậy phải giữ nguyên cơ chế tạo/đọc mã VT cũ để không làm mất tài khoản đã có.
- Cache thời điểm cấp phép được bảo vệ bằng HMAC trong SecureLicenseStore (khóa `ce_enc` và `ce_hmac`). Không được xóa hoặc ghi đè các khóa này khi bổ sung entitlement mới.
- LicenseManager khởi tạo Firebase Realtime Database và Firebase Remote Config. Remote Config có mặc định `is_app_enabled=true` và `trial_days_limit=7`.
- LicenseManager đồng bộ mã thành viên với node licenses và gắn listener thiết bị; luồng cũ có cả kiểm tra thời gian máy chủ/anti-clock rollback.
- MainActivity có metadata trạng thái `isActivated`, `isAppKilled`, `trialDaysLeft`, `memberCode`; ngoài ra có kiểm tra SHA-256 chữ ký APK trước khi render nội dung app.

### Hướng tích hợp an toàn đã xác định

Không thay LicenseManager cũ bằng một lớp mới và không xóa Firebase cũ trong giai đoạn đầu. Giữ nguyên member code, secure cache/HMAC, device tracking, anti-clock rollback và signature validation. Tích hợp entitlement mới theo kiểu bổ sung: đọc quyền từ backend mới, hợp nhất với quyền FREE/PRO/mã khuyến mãi, rồi cung cấp kết quả cho từng feature gate. Chỉ chuyển hẳn backend cũ sau khi có bản build và dữ liệu migration được kiểm thử.

### Những gì vẫn chưa thể kết luận từ lần đọc này

Smali cho thấy trạng thái license và trial, nhưng chưa chỉ ra đầy đủ mỗi nút UI tương ứng với feature key nào. Do đó chưa được tự gán OCR, dịch, phụ đề, TTS hay clone giọng vào FREE/PRO. Cần lần theo từng màn hình Compose và các điểm gọi tính năng trước khi chốt bảng quyền.


## Kiểm kê chức năng bổ sung từ mã nguồn đã giải mã

Đã đọc lớp điều phối OCR/overlay `p113ha/C3589o0.java`, enum engine `p153k9/EnumC4187a.java`, và các lớp model/voice:

- Luồng dịch màn hình nổi: chụp vùng màn hình → OCR → lọc nhiễu/ổn định nội dung → gửi văn bản qua engine dịch → hiển thị kết quả nổi. Có chế độ chỉ OCR (`ONLY_OCR`).
- Các engine được liệt kê trong mã: Gemini API, Gemini Web, DeepSeek Web, Gemma 4B Offline, Groq API, Google ML Kit, OCR-only và Marian MT. Đây là lựa chọn engine, không tự động đồng nghĩa với quyền PRO.
- Phụ đề có service nền riêng `SubtitleForegroundService`; trong service có pipeline OCR và các bước hậu xử lý/lọc nội dung bằng mô hình cục bộ.
- VieNeu có quản lý tải/import/xóa model, model TTS tiêu chuẩn và model cloning riêng; `VieNeuVoiceCloner.cloneVoiceFromUri` xử lý tạo giọng từ file URI.
- Các mục trên là năng lực được xác nhận trong code, chưa đủ bằng chứng để khẳng định cách chúng được trình bày thành tab/nút trong giao diện hoặc chính sách gói hiện tại.

### Danh sách feature key dự kiến để tiếp tục đối chiếu UI

Các key dưới đây chỉ là định danh kỹ thuật dự kiến, chưa phải quyết định mở/khóa:

- `screen_ocr`: nhận dạng chữ từ màn hình.
- `screen_translate`: dịch màn hình nổi.
- `translation_engines`: lựa chọn engine dịch; cần tách theo engine nếu muốn cấp quyền từng engine.
- `subtitle_processing`: xử lý/phụ đề qua service nền.
- `tts_vieneu`: đọc văn bản bằng VieNeu.
- `voice_model_download`: tải/import model giọng.
- `voice_cloning`: tạo giọng từ mẫu âm thanh.

Không bật bất kỳ feature gate nào chỉ dựa trên danh sách dự kiến này. Cần xác nhận điểm vào giao diện và các thao tác người dùng tương ứng trước khi áp dụng chính sách.


## Cập nhật 2026-12-11 — API Admin mã khuyến mãi

Đã triển khai Edge Function `contra-admin-promo` trên Supabase project `sfibzrpvfbvscbghbnjv` (version 1, trạng thái ACTIVE).

Endpoint hỗ trợ:
- `action=create` (mặc định): tạo mã thủ công hoặc tự sinh; xác minh feature key/gói đang hoạt động; lưu thời hạn, lượt đổi tối đa, lượt tối đa mỗi tài khoản và ngày hết hạn mã.
- `action=list`: trả danh sách tối đa 200 mã mới nhất để Admin hiển thị.
- `action=set_active`: bật/tắt một mã đã tạo.

Bảo vệ endpoint (version 2):
- `verify_jwt=true`: yêu cầu JWT Supabase hợp lệ.
- Edge Function gọi `auth.getUser(token)` và chỉ chấp nhận tài khoản có `app_metadata.role = admin`.
- Tạo, liệt kê và bật/tắt mã đều đi qua Edge Function; Admin web gọi `supabase.functions.invoke("contra-admin-promo")`, không ghi trực tiếp vào bảng.
- Service-role key chỉ nằm trong môi trường Edge Function, không đưa vào APK hoặc trình duyệt.
- Không nhúng mã quản trị tĩnh vào frontend.

Payload tạo mã dạng quyền tính năng:
```json
{
  "action": "create",
  "code": "CTWELCOME",
  "entitlement_type": "features",
  "feature_keys": ["screen_ocr"],
  "duration_days": 7,
  "max_redemptions": 100,
  "max_per_account": 1,
  "valid_until": null
}
```

Payload tạo mã cấp gói:
```json
{
  "action": "create",
  "code": "CT7DAY",
  "entitlement_type": "plan",
  "plan_code": "PRO_7D",
  "duration_days": 7,
  "max_redemptions": 50,
  "max_per_account": 1
}
```

Lưu ý trạng thái: API đã deploy và đã đọc lại xác nhận version 1 ACTIVE. Chưa kiểm thử tạo mã thực tế vì thao tác này cần secret quản trị đang được giữ kín; chưa tích hợp nút giao diện Admin. Chưa triển khai endpoint đổi mã cho APK vì cần ràng buộc account ID với danh tính đã xác thực của ứng dụng, tránh người dùng giả mạo ID tài khoản khác.

## Cập nhật 2026-12-11 — tách quyền engine dịch

Đã bổ sung 8 feature key riêng vào `contra_feature_catalog`, đối chiếu với enum engine trong mã đã khôi phục:
- `translation_engine_gemini_api`
- `translation_engine_gemini_web`
- `translation_engine_deepseek_web`
- `translation_engine_gemma_offline`
- `translation_engine_groq_api`
- `translation_engine_google_mlkit`
- `translation_engine_marian_mt`
- `translation_engine_ocr_only`

Các key được bật trong danh mục để Admin có thể chọn cấp quyền riêng từng engine. **Chưa gán chúng vào FREE/PRO_7D/PRO_30D/PRO_90D và chưa áp dụng khóa trong APK**, nhằm tránh thay đổi quyền người dùng trước khi hoàn tất đối chiếu điểm chọn engine trong UI. Key cũ `translation_engines` vẫn được giữ để tương thích.


### Cập nhật 2026-12-11 — bảo vệ API Admin bằng JWT

Đã nâng Edge Function `contra-admin-promo` lên version 2, trạng thái ACTIVE, bật `verify_jwt=true`. Hàm xác thực lại người dùng và kiểm tra `app_metadata.role = admin` trước khi dùng service-role để thao tác dữ liệu. Repository `admin-` đã được cập nhật để tạo/list/tắt mã qua Function thay vì gọi trực tiếp bảng `contra_promo_codes`.

### Trạng thái GitHub Pages

Workflow vẫn chưa deploy được: log xác nhận repository chưa bật/cấu hình GitHub Pages (`Get Pages site failed: Not Found`). Cần bật Pages trong Settings → Pages và chọn Build and deployment: GitHub Actions. Đây là cài đặt repository, không thể khắc phục chỉ bằng thay đổi file workflow.

### Cập nhật 2026-12-11 — lịch sử đổi mã trong Admin

- Edge Function `contra-admin-promo` version 3 bổ sung action `list_redemptions`, yêu cầu JWT hợp lệ và role Admin như các action khác.
- Trang `admin-` bổ sung khu vực “Lịch sử đổi mã”, hiển thị mã, account ID, quyền được cấp, thời điểm đổi và thời điểm hết quyền.
- Lịch sử đọc tối đa 300 lượt gần nhất. Không cho frontend đọc trực tiếp bảng redemption.
- Đã commit giao diện: `d4906dce047084941fb179bf06e2c42ec6f1c87b`; logic: `73c9105b6b94d0d7ceae9ee3c23d6913e321b680`.

### Đối chiếu chức năng từ mã khôi phục

Enum engine dịch trong APK xác nhận đúng 8 lựa chọn: Gemini API, Gemini Web, DeepSeek Web, Gemma 4B Offline, Groq API, Google ML Kit, Chỉ bóc tách OCR và Marian MT. Mã nguồn cũng xác nhận có OCR Paddle, dịch màn hình nổi, dịch phụ đề qua `SubtitleForegroundService`, tải/quản lý model VieNeu và tạo giọng từ mẫu qua `VieNeuVoiceCloner`.

Chưa đủ bằng chứng để xác định giới hạn tính năng theo từng gói chỉ từ tên lớp đã giải mã; cần tiếp tục truy vết các điểm gọi UI và logic license trước khi gán quyền cho FREE/PRO_7D/PRO_30D/PRO_90D.


## Chốt yêu cầu và cập nhật 2026-12-11 — ba gói có cùng toàn bộ quyền PRO

Quyết định cuối cùng của người dùng: **PRO_7D, PRO_30D và PRO_90D mở cùng một bộ tính năng PRO; chỉ khác thời hạn.** Không phân tầng quyền theo giá.

Cấu hình đã kiểm tra trực tiếp trên Supabase project `sfibzrpvfbvscbghbnjv`:

| plan_code | Giá | Thời hạn | Nhãn |
|---|---:|---:|---|
| PRO_7D | 15.000đ | 7 ngày | — |
| PRO_30D | 50.000đ | 30 ngày | Phổ biến |
| PRO_90D | 130.000đ | 90 ngày | Tiết kiệm |

Đã cập nhật `contra_plan_features`: cả ba gói hiện có cùng 15 feature key đang bật trong `contra_feature_catalog`, bao gồm OCR màn hình, dịch màn hình nổi, xử lý phụ đề, VieNeu TTS, tạo giọng, quản lý model giọng và toàn bộ 8 engine dịch. Đã truy vấn xác minh sau cập nhật: mỗi gói có 15 quyền và danh sách key giống nhau.

**Trạng thái tích hợp thực tế:**
- Đã có dữ liệu ba gói và giá trong `contra_plans`.
- Đã đồng bộ bộ quyền 15 feature key cho cả ba gói trong Supabase.
- Đã giữ nguyên `pro_forever` cho quyền PRO vĩnh viễn cũ.
- Bảng `contra_payment_orders` đã tồn tại, có thời hạn đơn và trạng thái pending/paid/expired.
- Chưa có Edge Function tạo đơn QR, tra cứu trạng thái đơn cho app hoặc webhook SePay trong project hiện tại.
- Chưa có giao diện BottomSheet/màn QR trong APK. Repository hiện chỉ có mã JADX/Smali đã khôi phục và workflow dựng Smali; chưa có dự án Gradle Android hoàn chỉnh.
- Chưa gán feature key cho các ô Biên tập Video/Tải Video/Trợ lý AI/Cộng đồng chỉ dựa trên ảnh; phải truy ra đúng điểm gọi tính năng trong mã trước khi khóa/mở.

**Quy tắc khi viết payment backend:** mọi bản ghi mua gói phải ghi rõ `pro_forever=false`; không dựa vào default hiện tại của cột này. Khi thanh toán thành công, cộng nối thời hạn từ `greatest(expires_at, now())`; không được ghi đè hoặc hạ quyền PRO vĩnh viễn cũ. Webhook phải xác minh chữ ký SePay và chống xử lý trùng mã giao dịch.


## Cập nhật chính sách quyền — 2026-12-11 (quyết định mới nhất)

Người dùng đã thay đổi chính sách: **chỉ Text To Speech thuộc PRO; mọi chức năng còn lại đều FREE.** Chính sách này thay thế các đoạn mô tả cũ về việc khóa một số tính năng OCR/dịch/phụ đề theo mức độ quan trọng.

- FREE: trình biên tập video, dịch màn hình (bao gồm OCR và các engine dịch), tải video và mọi chức năng khác ngoài nhóm Text To Speech.
- PRO: chỉ nhóm Text To Speech, bao gồm các quyền kỹ thuật VieNeu TTS (tts_vieneu), tạo giọng từ mẫu (voice_cloning) và tải/quản lý model giọng (voice_model_download).
- PRO_7D / PRO_30D / PRO_90D mở cùng bộ quyền TTS; chỉ khác thời hạn và giá.
- PRO_FOREVER tiếp tục được giữ nguyên và mở nhóm TTS vĩnh viễn.
- Không coi 15 feature keys là 15 chức năng chính. Đây là các quyền kỹ thuật nằm trong các nhóm chức năng của app.

### Trạng thái Supabase sau cập nhật

Đã cập nhật bảng contra_plan_features trong project sfibzrpvfbvscbghbnjv và truy vấn xác minh:

| Gói | Số quyền | Quyền |
|---|---:|---|
| FREE | 12 | Tất cả key đang hoạt động ngoại trừ 3 key TTS |
| PRO_7D | 3 | tts_vieneu, voice_cloning, voice_model_download |
| PRO_30D | 3 | Cùng bộ 3 quyền TTS |
| PRO_90D | 3 | Cùng bộ 3 quyền TTS |

Cấu hình database đã được cập nhật thành công. Việc này **chưa tự cập nhật APK**: entitlement checker, UI Compose/Smali, mô tả quyền lợi trong màn hình chọn gói và giao diện Admin vẫn cần được đồng bộ. Không tuyên bố APK đã sửa hoặc build cho đến khi có source/build pipeline khả dụng và kiểm thử thực tế.


### Bổ sung kiểm tra quyền hiệu lực

RPC get_contra_effective_features(text) đã được chỉnh để không cấp tất cả feature_catalog cho PRO vĩnh viễn. Bộ quyền hiệu lực là hợp của mapping FREE + mapping gói đang hoạt động + account_feature_grants còn hạn. Do đó PRO có 12 quyền FREE và chỉ thêm 3 quyền TTS. Gift entitlement (plan_code=GIFT) cũng được ánh xạ về bộ quyền PRO_7D; check constraint plan_code đã cho phép GIFT để tương thích với RPC redeem_contra_giftcode. RPC vẫn chỉ cho service_role thực thi; anon/authenticated không có EXECUTE.


## Cập nhật chính sách quyền mới nhất — 2026-12-11

Quyết định mới nhất của người dùng thay thế mọi chính sách phân tầng trước đó:

- FREE: trình biên tập video, dịch màn hình/OCR/phụ đề và engine dịch, tải video, cùng mọi chức năng không thuộc Text To Speech.
- PRO duy nhất: Text To Speech, gồm `tts_vieneu`, `voice_cloning`, `voice_model_download`.
- PRO 7 ngày (15.000đ), 30 ngày (50.000đ), 90 ngày (130.000đ) và PRO vĩnh viễn có cùng quyền lợi TTS; chỉ thời hạn khác nhau.
- Supabase `contra_plan_features` đã được cập nhật và truy vấn xác minh: FREE có 12 key không phải TTS; mỗi gói PRO có đúng 3 key TTS.
- RPC `get_contra_effective_features` hợp nhất 12 quyền FREE với 3 quyền TTS khi PRO còn hiệu lực; PRO vĩnh viễn không được tự mở toàn bộ feature catalog.
- Edge Function `contra-admin-promo` đã nâng lên version 4, vẫn yêu cầu JWT Admin, và kiểm tra allowlist phía máy chủ để mã cấp quyền feature chỉ được chứa 3 key TTS. Giao diện Admin web chỉ hiển thị 3 key TTS trong danh sách cấp PRO.

**Giới hạn triển khai còn lại:** mã phục hồi Android trong repo ConTra chưa có Android Gradle project hoàn chỉnh; chưa có entitlement checker được nối vào các điểm gọi tính năng trong APK, chưa có UI mua gói/đổi mã trong APK, và chưa build/kiểm thử APK mới. Vì vậy không được coi việc cập nhật database/Admin là đã hoàn tất cập nhật app. Giữ nguyên LicenseManager/Firebase cũ, mã thành viên, secure cache/HMAC, device tracking và signature check trong khi tích hợp app; không khóa nhầm ba nhóm chức năng FREE.
