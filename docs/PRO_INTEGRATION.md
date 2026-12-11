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

## Chính sách phân cấp gói và mã khuyến mãi — đã thống nhất

Quyết định sản phẩm ngày 2026-12-11:

- Mỗi gói có một tập quyền tính năng riêng; không dùng một cờ PRO chung để mở mọi tính năng cho tất cả gói.
- Gói 15.000đ/7 ngày là gói vào cửa: mở các chức năng cơ bản và một phần tính năng nâng cao; giữ khóa một số tính năng PRO quan trọng.
- Gói 50.000đ/30 ngày mở rộng quyền lợi so với gói 15.000đ.
- Gói 130.000đ/90 ngày có quyền lợi cao nhất trong các gói có thời hạn.
- PRO vĩnh viễn cũ tiếp tục được bảo toàn và có toàn bộ quyền PRO.
- Phần mô tả trong app phải thay đổi theo gói đang chọn, gồm giá, thời hạn, quyền lợi được mở và các tính năng vẫn bị khóa.
- Gói dùng thử miễn phí 7 ngày là một cấp riêng; cho phép các chức năng cơ bản/ít quan trọng, không tự động mở những chức năng PRO quan trọng.
- Admin có thể tạo mã tùy ý hoặc sinh tự động; chọn một/nhiều feature key, một gói, hoặc một gói FREE nâng cao; cấu hình thời hạn, số lượt đổi, giới hạn mỗi tài khoản, bật/tắt; xem trước rồi Lưu và Sao chép.
- App chỉ nhập mã và yêu cầu backend đổi mã. Backend trả về quyền đã cấp; app không được tự quyết định quyền theo nội dung người dùng nhập.
- Các quyền từ FREE, gói trả phí, mã khuyến mãi và PRO vĩnh viễn được hợp nhất. Hết hạn chỉ thu hồi nguồn quyền đã hết hạn.

**Chưa chốt ánh xạ từng tính năng cụ thể vào từng gói.** Việc này phải hoàn tất bằng cách truy vết điểm vào UI và điểm gọi chức năng trong Smali/Java đã khôi phục. Không suy đoán feature gate từ tên thư viện hoặc engine; không khóa nhầm OCR/dịch/phụ đề/TTS.

## Kết quả truy vết mã nguồn — vòng 1 (2026-12-11)

Đã đối chiếu các file decompile trên nhánh `feature/flexible-entitlements-promocodes`:

| Nhóm chức năng | Bằng chứng trong mã khôi phục | Kết luận hiện tại |
|---|---|---|
| Engine dịch/OCR | `p153k9/EnumC4187a.java` | Có các lựa chọn Gemini API, Gemini Web, DeepSeek Web, Gemma 4B Offline, Groq API, Google ML Kit, OCR-only và Marian MT. Đây là danh sách engine, chưa chứng minh gói nào được dùng engine nào. |
| Luồng overlay OCR/dịch | `p113ha/C3589o0.java` | Có bộ điều phối dùng `OcrEngine`, overlay `BubbleService` và enum engine. Cần truy tiếp composable/nút thao tác để đặt gate đúng chỗ. |
| Phụ đề | `core/subtitle/SubtitleForegroundService.java` | Xác nhận service riêng; có OCR, lọc nhiễu và hậu xử lý AI/offline. Chưa tìm thấy bằng chứng về quota hoặc điều kiện PRO hiện tại. |
| VieNeu TTS | `core/tts/vieneu/VieNeuModelManager.java` | Có tải model TTS tiêu chuẩn, import ZIP, xóa model và trạng thái model đã tải. |
| Tải model cloning | `VieNeuModelManager.java` | Có URL và luồng tải model cloning riêng; tách biệt model TTS tiêu chuẩn. |
| Voice cloning | `core/tts/vieneu/clone/VieNeuVoiceCloner.java` | Xác nhận hàm `cloneVoiceFromUri` nhận file URI và thực hiện pipeline cloning. |

### Điểm cần bảo toàn khi tích hợp

- `MainActivity.java` kiểm tra SHA-256 chứng thư ký APK trước khi dựng giao diện Compose. Không bỏ qua kiểm tra này để làm feature gating.
- `MainActivity` gọi nội dung Compose qua lambda `C3564c`; cần truy đúng lambda và các composable con trước khi gắn gate vào UI.
- Không đặt khóa chỉ ở nút giao diện: các thao tác thực thi quan trọng (bắt đầu subtitle service, tải model cloning, gọi clone, gọi engine) cũng cần được kiểm tra quyền tại điểm thực thi.
- Không xóa luồng OCR/dịch/TTS hoặc thay đổi LicenseManager cũ trong bước kiểm kê.

### Chưa đủ căn cứ để gán quyền theo giá

Dữ liệu decompile đã xác nhận sự tồn tại của các năng lực trên, nhưng chưa chứng minh chức năng nào đang là FREE, PRO hay có giới hạn. Vì vậy chưa áp dụng mapping giả định. Vòng tiếp theo cần truy navigation/composable từ `C3564c`, tìm các màn hình chọn engine, phụ đề, model TTS/cloning và đối chiếu các điểm gọi thực tế. Sau đó mới lập ma trận FREE / PRO_7D / PRO_30D / PRO_90D / PROMO và triển khai gate.

