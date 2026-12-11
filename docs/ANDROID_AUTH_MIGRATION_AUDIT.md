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
