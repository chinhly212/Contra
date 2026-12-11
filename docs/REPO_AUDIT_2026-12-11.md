# Báo cáo rà soát repo ConTra — 2026-12-11

## Phạm vi và giới hạn

- Đã kiểm kê toàn bộ Git tree: 26.582 file; gồm 9.723 Java JADX, 13.426 Smali, cùng manifest/resources/assets và các tài liệu/scripts.
- Đã kiểm tra workflow build, README, toàn bộ script recovery, AndroidManifest, apktool.yml, MainActivity Smali/Java, ViewModel `Lw8/m;`, LicenseManager `Ld9/k;`, callback Remote Config, coroutine timeout và listener Firebase `t4`.
- Không thể khẳng định đã đọc thủ công từng dòng của cả 26.582 file. Mã Java là kết quả decompile, không phải source gốc. Việc dựng APK bằng Apktool đã kiểm tra cú pháp/đóng gói trên toàn bộ Smali/resources; Java decompile không được biên dịch như một Android Gradle project.

## Các thay đổi trên nhánh này

1. `d9/k.smali`: giá trị mặc định Remote Config `trial_days_limit` đổi từ 7 thành 14 (`0xe`). `t4.smali`: nhánh dự phòng khi Remote Config trả về giá trị không hợp lệ cũng đổi từ 7 thành 14. Giữ nguyên luồng Firebase, LicenseManager, HMAC/secure storage, kiểm tra thời gian, thiết bị và certificate pin.
2. Ba script recovery: mỗi marker `.stages/*.done` giờ lưu SHA-256 của APK nguồn. Script chỉ bỏ qua stage khi hash trùng; marker cũ rỗng sẽ chạy lại stage để xác minh; marker có hash khác sẽ dừng thay vì dùng nhầm output từ APK khác.
3. `recover-part1-jadx.sh` và `recover-part2-apktool.sh`: bỏ các prerequisite không được sử dụng; `termux-recover.sh` hướng dẫn OpenJDK 21 phù hợp với Termux hiện tại.
4. Workflow GitHub Actions: thêm kiểm tra mặc định 14 ngày và tự chạy khi push lên nhánh `audit-fixes-14-day-trial`.
5. README và tài liệu: đồng bộ chính sách hiện tại (mọi chức năng miễn phí, dùng thử toàn app 14 ngày, hết hạn khóa toàn app); đánh dấu các tài liệu PRO/TTS cũ là lịch sử; sửa hướng dẫn ký APK test cho đúng với khóa tạm được tạo mỗi lần chạy.

## Kết quả kiểm tra tự động

- GitHub Actions run: https://github.com/chinhly212/Contra/actions/runs/48815078436
- Kết quả: **success**.
- Các bước đã pass: xác minh certificate pin tạm trong workspace, xác minh cả hai fallback `trial_days_limit = 14`, kiểm tra cú pháp toàn bộ script shell recovery và Python, Apktool build, kiểm tra package/version, zipalign, apksigner verify và upload artifact.
- Artifact: `ConTra-smali-test-apk`, khoảng 100,6 MB; hạn lưu đến 2026-12-18.
- So sánh commit xác nhận sau lần build thành công, các commit tiếp theo chỉ sửa README/docs/recovery scripts; không thay đổi Smali/resources được dựng trong run đó.

## Các vấn đề chưa thể xác nhận hoặc cần làm tiếp

1. Firebase Remote Config có thể ghi đè fallback. Repo không chứa cấu hình Remote Config và không có quyền Firebase Console trong lượt rà soát này. Cần đặt `trial_days_limit` từ xa thành số `14`; nếu không, giá trị từ xa cũ `7` vẫn có thể thắng fallback.
2. Chưa cài APK lên điện thoại để kiểm tra khởi chạy, đăng nhập, listener Firebase, bộ đếm 14 ngày và màn hình khóa toàn app sau hết hạn.
3. Chưa có Gradle wrapper, `settings.gradle`, `build.gradle` hoặc `google-services.json`; repo chưa phải Android Gradle project hoàn chỉnh. CI hiện dựng APK test bằng Apktool từ Smali/resources.
4. APK test được ký bằng khóa tạm mỗi lần chạy, nên không cài đè lên APK gốc hoặc APK test từ lần chạy khác. Không được coi artifact này là bản phát hành.
5. Chưa biên dịch/kiểm tra runtime toàn bộ Java JADX; các lớp này là bản tái dựng, có thể chứa lỗi decompiler và không thay thế Smali làm nguồn build hiện tại.
6. Chưa xác nhận toàn bộ đường truyền Compose từ `isActivated`/`isAppKilled` đến màn hình khóa trên thiết bị. Không sửa phần UI/license đó khi chưa có bằng chứng để tránh khóa nhầm hoặc làm mất đăng nhập.

## Kết luận

Nhánh này đã có thay đổi 14 ngày, sửa lỗi tái sử dụng output recovery sai APK, cập nhật tài liệu và có một lần build APK Smali thành công trên GitHub Actions. Đây là bản sửa đã qua kiểm tra đóng gói Smali, **chưa phải bản phát hành đã kiểm thử trên điện thoại**. Không merge hoặc phát hành dựa trên artifact ký tạm cho đến khi xác minh Remote Config, luồng khóa toàn app và chiến lược ký tương thích.
