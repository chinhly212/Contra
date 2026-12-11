> **LƯU Ý — TÀI LIỆU LỊCH SỬ, KHÔNG CÒN LÀ CHÍNH SÁCH HIỆN HÀNH (2026-12-11):** Các mô tả PRO, paywall TTS, gói trả phí hoặc feature entitlement bên dưới đã bị thay thế. Chính sách hiện tại: mọi chức năng đều miễn phí trong thời gian dùng thử 14 ngày; khi hết hạn, toàn bộ ứng dụng bị khóa cho đến khi giấy phép hợp lệ được kích hoạt. Không triển khai các đề xuất PRO trong tài liệu này. Giữ nội dung để tra cứu lịch sử và đối chiếu mã APK.

# ConTra — Android PRO entitlement integration map

Updated: 2026-12-11

This document records verified Smali entry points in the recovered APK. It is an implementation map, not a claim that Android entitlement enforcement is already installed.

## Verified TTS entry points

Package root:
`com/tieuhongtuyen/vtranslate/core/tts/vieneu/`

### VieNeu generation

File:
`VieNeuTtsEngine.smali`

Public operations:
- `initialize(Context, Continuation)`
- `synthesizeToWav(Context, String, float, File, String, float, Continuation)`

Entitlement:
- Require `tts_vieneu` before initializing the engine or synthesizing audio.
- Re-check before synthesis so an expired/revoked PRO session cannot keep generating from an already initialized engine.

### Model download and import

File:
`VieNeuModelManager.smali`

Public operations:
- `downloadModel(...)`
- `importModelFromZip(...)`
- `downloadCloningModel(...)`

Entitlement:
- `downloadModel` and model import require `voice_model_download`.
- `downloadCloningModel` requires `voice_cloning` (and the model-download entitlement if the same operation fetches model files).
- Existing model deletion and local file inspection should remain available; do not gate cleanup.

### Voice cloning

File:
`clone/VieNeuVoiceCloner.smali`

Public operation:
- `cloneVoiceFromUri(Uri, String, Continuation)`

Entitlement:
- Require `voice_cloning` immediately before processing the source audio.
- The UI must also display the PRO state, but UI visibility is not the security boundary.

## Required entitlement contract

The Android layer must consume the signed-in account's server-backed entitlement result. It must not infer PRO from a local boolean, a user-editable preference, a cached plan label, or a hard-coded test secret.

Expected behavior:
- FREE account: deny only the three TTS keys.
- Active PRO account: allow the three TTS keys.
- Expired/revoked PRO: deny the three TTS keys on the next entitlement refresh and at each protected operation.
- Backend unavailable / missing entitlement: fail closed for TTS; keep all FREE tools available.
- Account switch/logout: clear the previous account's entitlement cache before rendering protected actions.

## Why the Smali patch is not yet applied

The committed recovered tree contains the TTS Smali entry points above, but a matching Android-side implementation of the current Supabase entitlement client and its authenticated session wiring has not been identified in this recovered APK tree. The backend plan-feature rows and promo allowlist alone cannot safely authorize a mobile user.

Adding a local boolean or embedding an admin secret would create a bypassable gate and could expose privileged credentials. Therefore this commit deliberately does not pretend that the APK is PRO-enforced. The next code change must first connect these call sites to the app's authenticated entitlement source, then add guards and rebuild.

## Regression checks after integration

1. FREE can still edit video, translate screen content, and download videos.
2. FREE cannot synthesize VieNeu speech, download/import TTS models, or clone voices.
3. Active PRO can use all three protected TTS capabilities.
4. Expired/revoked PRO is blocked without reinstalling the app.
5. Logout/account switch does not reuse another account's PRO state.
6. Entitlement/network errors never crash the app or disable FREE functions.
