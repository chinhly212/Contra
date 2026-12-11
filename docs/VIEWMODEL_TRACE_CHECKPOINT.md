# ConTra ViewModel Trace Checkpoint

Date: 2026-12-11

## Confirmed from recovered MainActivity.java

- MainActivity is `com.tieuhongtuyen.vtranslate.MainActivity`.
- The activity constructs a `C0361u0` ViewModel delegate for `p315w8.C8651m`.
- The delegate uses three `C8648j` factory/provider callbacks.
- MainActivity exposes Compose state for `isActivated`, `trialDaysLeft`, and `memberCode`.
- MainActivity retains the original signing-certificate SHA-256 pin check. Keep it enabled.

## Source-tree findings

- JADX output contains `sources/p315w8/C8639a.java`, `C8648j.java`, and related helper classes.
- JADX output does not contain `sources/p315w8/C8651m.java`.
- The committed recursive tree snapshot did not expose a `C8651m` Smali file either.
- GitHub code search returned no indexed matches for `C8651m`, `memberCode`, `isActivated`, or `LicenseManager`. This is not proof the classes are absent from the original APK; it describes the currently committed recovery snapshot.

## Safe next implementation step

1. Re-run or repair the APK decode from the original APK so all dex/smali class directories are present, especially the class descriptor `Lp315w8/C8651m;`.
2. Inspect `C8651m` and its factory/dependency classes before changing authentication or entitlement state.
3. Preserve the existing Firebase/member-code/license flow and signature pin.
4. Integrate Supabase Auth and the one-time account claim only after the legacy account ownership path is understood.
5. Add fail-closed checks only to the three PRO keys: `tts_vieneu`, `voice_cloning`, and `voice_model_download`. All other feature areas remain FREE.

## Current implementation status

No Android Supabase Auth integration, TTS execution guard, or PRO APK has been implemented by this trace. Do not treat the existing baseline test APK as PRO-gated.
