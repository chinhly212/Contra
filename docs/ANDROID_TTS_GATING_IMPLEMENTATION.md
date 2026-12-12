# ConTra Android TTS entitlement gate — implementation checkpoint

Updated: 2026-12-11

## Product policy (source of truth)

Only Text To Speech is PRO. The only PRO feature keys are:

- `tts_vieneu`
- `voice_cloning`
- `voice_model_download`

Video editor, screen translation, video downloader, OCR, translation engines, subtitles, and all other non-TTS functions remain FREE.

## Confirmed bytecode entry points

Recovered APK package: `com.tieuhongtuyen.vtranslate`.

### VieNeu synthesis

File:
`recovered/vTranslate/resources/smali/com/tieuhongtuyen/vtranslate/core/tts/vieneu/VieNeuTtsEngine.smali`

Methods:
- `initialize(Landroid/content/Context;Lwb/c;)Ljava/lang/Object;`
- `synthesizeToWav(Landroid/content/Context;Ljava/lang/String;FLjava/io/File;Ljava/lang/String;FLwb/c;)Ljava/lang/Object;`

Both methods dispatch coroutine workers:
- `VieNeuTtsEngine$initialize$2`
- `VieNeuTtsEngine$synthesizeToWav$2`

Required policy:
- Require `tts_vieneu` before initialization.
- Recheck `tts_vieneu` immediately before synthesis work begins in the worker, so a stale UI state or expired entitlement cannot authorize a new synthesis.

### Model import/download

File:
`recovered/vTranslate/resources/smali/com/tieuhongtuyen/vtranslate/core/tts/vieneu/VieNeuModelManager.smali`

Methods:
- `downloadModel-0E7RQCE(Ljava/lang/String;Lkotlin/jvm/functions/Function1;Lwb/c;)Ljava/lang/Object;`
- `importModelFromZip-0E7RQCE(Landroid/net/Uri;Lkotlin/jvm/functions/Function1;Lwb/c;)Ljava/lang/Object;`
- `downloadCloningModel-0E7RQCE(Ljava/lang/String;Lkotlin/jvm/functions/Function1;Lwb/c;)Ljava/lang/Object;`

Required policy:
- Gate model download/import with `voice_model_download`.
- Cloning-model retrieval must also require `voice_cloning`.
- Do not gate model deletion, cleanup, or unrelated app downloads.

### Voice cloning

File:
`recovered/vTranslate/resources/smali/com/tieuhongtuyen/vtranslate/core/tts/vieneu/clone/VieNeuVoiceCloner.smali`

Method:
- `cloneVoiceFromUri-0E7RQCE(Landroid/net/Uri;Ljava/lang/String;Lwb/c;)Ljava/lang/Object;`

Worker:
- `VieNeuVoiceCloner$cloneVoiceFromUri$1` (continuation state machine)

Required policy:
- Require `voice_cloning` at the public entry point and recheck immediately before the worker begins expensive clone/model work.

## Entitlement service already deployed

Function:
`POST https://sfibzrpvfbvscbghbnjv.supabase.co/functions/v1/contra-my-entitlements`

Requires a valid Supabase Auth access token in the Bearer header. The request must not accept a client-supplied account ID. The server resolves the signed-in user through `contra_account_links` and returns server-computed feature keys.

Expected protected-feature behavior:
- A successful response containing the exact key grants that feature.
- Missing key, expired plan, invalid session, account not linked, timeout, malformed response, or server error denies PRO-only operations (fail closed).
- FREE features must not depend on this endpoint and must continue to work when the entitlement service is offline.

## Confirmed Android ViewModel and legacy license boundary

The actual obfuscated ViewModel has been located; the earlier statement that it was missing was incorrect.

- ViewModel descriptor: `Lw8/m;`
- File: `recovered/vTranslate/resources/smali/w8/m.smali`
- MainActivity constructs the ViewModel using `Lw8/m.class`.
- Its constructor receives `Ld9/k;` (LicenseManager), `Lga/a;` (data repository), `Lv9/a;` (update checker), and `Lv9/b;` (update downloader).
- LicenseManager file: `recovered/vTranslate/resources/smali/d9/k.smali`
- ViewModel fields `h` through `l` expose existing StateFlow/StateFlow-like state from the legacy LicenseManager.

Preserve the legacy LicenseManager, secure license storage, Firebase listeners, device tracking, time-integrity checks, and original certificate pin. The legacy Firebase member-code/trial state is not proof of a human user's ownership of a Supabase account and must not be used alone to claim/link an account.

## Required Android integration contract

Before inserting guards into the recovered Smali, implement and test a small app-owned entitlement bridge with these properties:

1. It reads the current Supabase Auth session from secure app storage; it never embeds a service-role key or admin secret.
2. It calls `contra-my-entitlements` using the current user's access token.
3. It accepts only the exact allowlisted keys above; it never trusts a feature list supplied by the UI or caller.
4. It fails closed for PRO operations when the session or server check is unavailable.
5. It does not block FREE app startup, translation, editing, or downloading.
6. It clears cached keys on logout and account switch. Cache identity is the Supabase Auth user, and the protected execution boundary must revalidate before starting work.
7. UI can display a PRO lock, but UI state is never the authorization boundary.

## Remaining integration blocker — do not bypass

Although the actual ViewModel and LicenseManager have been found, the recovered Android APK still has no verified Supabase Auth session integration or app-owned authenticated entitlement client. The existing ViewModel is wired to the legacy LicenseManager and data repository; it does not, by itself, provide a verified Supabase user session.

The next implementation step is to trace the app's dependency-injection graph and repository/network layer to determine whether a safe authenticated HTTP client or Supabase Auth session already exists. If none exists, add a minimal app-owned Supabase Auth/session bridge without replacing the legacy LicenseManager. Only after the bridge is verified should the three TTS operation boundaries be patched.

The startup source retains the original signing-certificate SHA-256 pin. The test build workflow replaces that one pin with its own test certificate pin while keeping the integrity check enabled. Do not remove or weaken this check.

No speculative Smali guard has been inserted. Do not insert a local boolean, trust UI state, or embed an admin/service-role secret as a shortcut.

## Honest build status

- Supabase entitlement endpoint: deployed.
- Admin-only account claim endpoint: deployed.
- Actual Android ViewModel: located at `Lw8/m;`.
- Legacy LicenseManager: located at `Ld9/k;` and must be preserved.
- Supabase Auth in recovered Android APK: not yet integrated.
- TTS bytecode gates: not yet inserted.
- PRO-gated APK: not yet built.
- Existing successful APK artifact is a baseline test build, not a PRO-gated release.

## Dependency-injection and network trace — 2026-12-11 follow-up

The recovered Hilt/Dagger graph has now been traced far enough to identify the app's existing construction path:

- `vTranslateApp` implements the generated application component entry point and initializes the generated component through `C5979f`.
- `C5979f` lazily creates `C8644f`, the generated application component.
- `MainActivity` obtains its ViewModel through the Hilt ViewModel factory path (`C8651m.class` / generated component lookup), and its activity component is derived from the application component.
- `C8643e` is a generated provider factory used by `C8644f`. It already constructs the TTS dependencies (`VieNeuTtsEngine`, `VieNeuModelManager`, `VieNeuVoiceCatalog`, `VieNeuVoiceCloner`) and provides a shared `okhttp3.OkHttpClient`.
- The existing OkHttp provider uses 120-second connect, read, and write timeouts. The graph also injects this client into existing network-facing services.

This means a future small entitlement HTTP client can reuse the already bundled OkHttp dependency rather than introducing Retrofit or another networking library. However, no verified Supabase Auth session/token provider has been found in the inspected app-owned classes. The presence of Firebase SDKs, Firebase Realtime Database initialization, or an OkHttp client does not create a Supabase Auth session.

### Current conclusion

1. Reuse the existing OkHttp dependency/provider where appropriate; do not add a second HTTP stack.
2. First implement or locate a real Supabase Auth session owner and secure token persistence. No app-owned Supabase Auth integration is currently verified.
3. Add a small entitlement repository bound into the existing generated DI graph only after the session owner is defined.
4. Keep the existing Firebase/legacy license graph untouched.
5. Do not modify TTS coroutine workers until the authenticated entitlement repository can return verified, user-scoped feature keys and fail closed.

The following are confirmed by source inspection: generated DI graph, existing OkHttp provider, TTS dependency providers, and the legacy Firebase startup. A Supabase Auth client/session, Retrofit client, and existing entitlement repository have not been verified in the recovered APK. This is a source-audit result, not proof that no such code exists in any uninspected binary-only component.


## PRO_FOREVER database migration — 2026-12-12

- Added the `PRO_FOREVER` plan with no duration and the three existing TTS PRO feature keys.
- Updated the plan-code check constraints on `contra_plans`, `contra_plan_features`, and `contra_entitlements` to accept `PRO_FOREVER`.
- Disabled new selection of the legacy timed PRO plans (`PRO_7D`, `PRO_30D`, `PRO_90D`) while retaining their records and feature mappings for historical entitlements.
- Updated `get_contra_effective_features` so `pro_forever=true` resolves through `PRO_FOREVER`.
- Updated `contra-admin-grant-pro` to store `plan_code='PRO_FOREVER'`, `pro_forever=true`, and `expires_at=null` (Edge Function version 6).
- A transaction-scoped test account confirmed the RPC returns all FREE feature keys plus exactly the three TTS PRO keys; the test row was rolled back.
- Android Auth/session and Smali enforcement are still not implemented. This migration does not claim the APK is already PRO-enabled.
