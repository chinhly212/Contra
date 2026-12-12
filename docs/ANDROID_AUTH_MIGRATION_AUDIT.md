# ConTra — Android authentication migration audit

Updated: 2026-12-11

## What is verified in the recovered APK

Source inspected:
- `recovered/vTranslate/resources/smali/com/tieuhongtuyen/vtranslate/vTranslateApp.smali`
- `recovered/vTranslate/resources/smali/com/tieuhongtuyen/vtranslate/core/tts/vieneu/VieNeuTtsEngine.smali`
- `recovered/vTranslate/resources/smali/com/tieuhongtuyen/vtranslate/core/tts/vieneu/VieNeuTtsEngine$initialize$2.smali`
- `recovered/vTranslate/resources/smali/com/tieuhongtuyen/vtranslate/core/tts/vieneu/clone/VieNeuVoiceCloner.smali`

The Application startup currently:
1. Calls `FirebaseApp.initializeApp(context)`.
2. Gets the Firebase Realtime Database instance.
3. Enables Realtime Database persistence.
4. Loads the app's local custom rules.

This startup code does not establish a Supabase Auth session. The inspected startup code also does not call Firebase Auth sign-in. That does not prove that no legacy authentication exists elsewhere in the APK; it means the authentication owner/session must be traced before changing it.

## Verified TTS execution structure

- `VieNeuTtsEngine.initialize(Context, Continuation)` launches `VieNeuTtsEngine$initialize$2`.
- `VieNeuTtsEngine.synthesizeToWav(..., Continuation)` launches `VieNeuTtsEngine$synthesizeToWav$2`.
- `VieNeuVoiceCloner.cloneVoiceFromUri(Uri, String, Continuation)` launches `VieNeuVoiceCloner$cloneVoiceFromUri$2`.

These are Kotlin coroutine entry points. A correct gate must preserve the coroutine continuation/suspension contract. A synchronous return-value patch or a UI-only lock is not sufficient.

## Safe migration sequence

1. Keep the legacy member/license flow intact while identifying exactly how it proves ownership of an existing account.
2. Add Supabase Auth as a separate session; do not treat a member ID or editable profile field as proof of ownership.
3. Have a trusted server/admin issue a short-lived, one-time claim token only after verifying the legacy account owner.
4. The signed-in Supabase user submits that token to the existing `claim_contra_account(token)` RPC.
5. The Android app calls `contra-my-entitlements` with the Supabase access token. The client never supplies an account ID.
6. Cache feature keys only for the current authenticated Supabase user. Clear them on logout/account switch.
7. Add coroutine-safe execution guards for `tts_vieneu`, `voice_model_download`, and `voice_cloning`; leave all non-TTS functions FREE.

## Not yet implemented

- No Supabase Auth UI/session persistence has been added to the APK.
- No trusted legacy-account claim-token issuance flow has been added to the Android app.
- No TTS Smali guard has been added.
- No new PRO-enforced APK has been built or tested.

Do not add a fake local PRO flag, accept a client-supplied account ID, or embed a service-role/admin secret in the APK.


## Additional implementation trace — 2026-12-12

The following supporting components are confirmed in the recovered tree:

- `AndroidManifest.xml` already declares `android.permission.INTERNET` and `ACCESS_NETWORK_STATE`. No new network permission is required for Supabase HTTPS requests.
- The APK already contains OkHttp (`okhttp3.OkHttpClient`) and the generated provider in `p315w8/C8643e.java` creates a shared client with 120-second connect/read/write timeouts. The client can be reused for Supabase Auth and entitlement requests.
- AndroidX Security Crypto is bundled, including `EncryptedSharedPreferences` and `MasterKey`. This provides an existing encrypted-storage implementation for refresh/access tokens; it is not yet wired to a Supabase session.
- `MainActivity` is the launcher activity and its recovered Smali includes the legacy `memberCode` flow and the original certificate pin. It must not be replaced or weakened as part of the new Supabase sign-in.
- The app's existing dependency graph constructs TTS components from `C8643e`/`C8644f`. A future entitlement bridge can be added as a separate dependency; it should not be injected by modifying `LicenseManager` or using the legacy member-code field as an identity assertion.

### Concrete Android-side integration order

1. Add an independent Supabase account screen (email/password sign-in and sign-up) while leaving the current member-code/license screen and Firebase state untouched.
2. Persist Supabase access/refresh tokens in `EncryptedSharedPreferences`; refresh expired access tokens using Supabase Auth, and clear the session on explicit Supabase logout.
3. Add a one-time claim-token input. Submit the token as the authenticated user's `Authorization: Bearer <access_token>` request to `POST /rest/v1/rpc/claim_contra_account`. Do not submit a member/account ID from the client.
4. After successful claim, call `POST /functions/v1/contra-my-entitlements` with the same access token. Parse only the three allowlisted feature keys.
5. Expose a small app-owned entitlement repository to TTS code. Fail closed for protected TTS operations, but never make app startup or FREE features depend on Supabase availability.
6. Only then patch coroutine entry points/workers and run the existing Apktool test-build workflow.

### Claim RPC security behavior verified in Supabase

The current `public.claim_contra_account(text)` implementation derives the account identity from `auth.uid()`, hashes the submitted one-time token with SHA-256, requires an unclaimed and unexpired token, locks the matching claim row, rejects users/accounts already linked, inserts the authenticated user-to-account mapping, and marks the token claimed. Therefore the Android client should call this RPC only with the Supabase user's JWT and the token; it must not send an account ID or user ID. A successful claim returns `{ok:true, account_id:...}`; expected failures return stable error codes such as `INVALID_OR_EXPIRED_CLAIM`, `USER_ALREADY_LINKED`, or `ACCOUNT_ALREADY_LINKED`.

### Important boundary

This trace confirms that the APK already has the network and encrypted-storage libraries needed for the bridge. It does **not** establish that the app has a Supabase project anon/publishable key configured for Android, nor does it provide an app-owned email/password UI, token refresh, claim flow, or entitlement repository. Those still require implementation and verification before TTS Smali changes.
### Supabase Android public client configuration — verified 2026-12-12

The Supabase project is ACTIVE_HEALTHY. Its API URL is:

`https://sfibzrpvfbvscbghbnjv.supabase.co`

The project has an enabled modern publishable key (prefix `sb_publishable_`). This is a client-side public key, not a service-role credential. Android may send it in the `apikey` header for Auth, REST RPC, and Edge Function requests. Never embed `SUPABASE_SERVICE_ROLE_KEY`, database passwords, or Admin credentials in the APK.

Verified endpoints for the Android bridge:

- Password sign-in: `POST /auth/v1/token?grant_type=password`
- Sign-up: `POST /auth/v1/signup`
- Refresh: `POST /auth/v1/token?grant_type=refresh_token`
- Claim old account: `POST /rest/v1/rpc/claim_contra_account` with `{"p_claim_token":"..."}`, authenticated user Bearer JWT, and no account/user ID.
- Read entitlement: `POST /functions/v1/contra-my-entitlements`, authenticated user Bearer JWT, no body required.

The public client key is intentionally not copied into this audit document; the app build should receive it through a repository variable or generated build configuration so it can be rotated without editing application logic.

The recovered app's app-owned Smali package contains the launcher, TTS engines, model manager, and app startup, but no obvious named account/settings screen. UI insertion must be traced through the obfuscated Compose navigation before adding any launch button. Do not display an auth dialog on app startup, because that would block existing FREE users.
