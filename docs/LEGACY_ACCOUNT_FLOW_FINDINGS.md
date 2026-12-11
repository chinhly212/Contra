# ConTra — legacy account flow findings

Updated: 2026-12-11

## Confirmed from recovered source

- `MainActivity` exposes Compose state for `isActivated`, `trialDaysLeft`, and `memberCode`.
- `MainActivity.onCreate` enforces the original signing-certificate SHA-256 pin before setting Compose content. Keep this integrity check enabled.
- `vTranslateApp.onCreate` initializes Firebase and Firebase Realtime Database and enables database persistence.
- The inspected `com/google/firebase/auth` Smali package contains only `FirebaseAuthException` and `GetTokenResult` at its top level. No `FirebaseAuth` implementation or sign-in call was found in the inspected application startup and source locations.

## Consequence

The recovered APK's visible member/license state is not enough to prove account ownership or mint a Supabase claim token. The app currently has no verified Supabase Auth session in the inspected startup path.

Do not auto-link an account based only on a typed member code, `isActivated`, trial state, or locally stored preference. That would let a user claim someone else's paid account.

## Next safe implementation

A trusted server-side migration step must verify the legacy account against the original backend before issuing a short-lived, one-use claim token. The user then signs in to Supabase Auth and redeems that token through `claim_contra_account(token)`. Once linked, the APK can call `contra-my-entitlements` and enforce the three TTS keys.

The four main app functions and access policy remain:
- Video editor: FREE
- Screen translation: FREE
- Video downloader: FREE
- Text To Speech: PRO only

No Android auth migration or TTS Smali enforcement is claimed as complete by this audit.
