# ConTra — authenticated entitlement endpoint

Updated: 2026-12-11

## Deployment

Supabase project: `sfibzrpvfbvscbghbnjv`

Edge Function:
- Name: `contra-my-entitlements`
- Version: 1
- Status: ACTIVE
- `verify_jwt=true`
- Entry point: `index.ts`

The function is deployed on Supabase. It is not yet called by the recovered Android APK.

## Request contract

- Method: `POST`
- URL: `https://sfibzrpvfbvscbghbnjv.supabase.co/functions/v1/contra-my-entitlements`
- Header: `Authorization: Bearer <Supabase Auth access token>`
- Header: `apikey: <Supabase publishable/anon key>` (the normal Supabase Functions client header)
- No request body is required. The client must not send an account ID.

## Server-side flow

1. Edge gateway requires a valid JWT.
2. Function calls Supabase Auth `getUser(access_token)` to verify the current session with Auth.
3. Function resolves `auth_user_id` to `account_id` using private `contra_account_links`.
4. Function calls the service-role-only `get_contra_effective_features(account_id)` RPC.
5. Function returns only the linked account ID, effective feature keys, and check timestamp.

The service-role key is read only from the Edge Function environment. It is never returned to or embedded in the Android app. The client cannot choose another account ID.

## Responses

- `200`: `{ account_id, feature_keys, checked_at }`
- `401 AUTH_REQUIRED` / `INVALID_SESSION`: missing or invalid login.
- `403 ACCOUNT_NOT_LINKED`: Supabase user has not completed the one-time old-account linking process.
- `500`: server configuration, link lookup, or entitlement lookup error. Android must fail closed for TTS and must keep FREE features usable.

## Android integration still required

The recovered APK currently uses the legacy Firebase/member-code license flow and does not have a verified Supabase Auth session. Therefore the endpoint cannot yet be called by the existing APK.

Before wiring the TTS guards:
1. Add Supabase Auth sign-in/session persistence without deleting the old Firebase LicenseManager or member code.
2. Complete account linking using the existing authenticated `claim_contra_account(token)` RPC after a trusted admin verifies ownership of the legacy account.
3. Call this endpoint on sign-in, app resume, and before protected TTS operations.
4. Cache entitlements only per authenticated user; clear on logout/account switch.
5. Gate `tts_vieneu`, `voice_cloning`, and `voice_model_download` at both UI and execution entry points.
6. Keep video editing, screen translation, and video downloading FREE.

Do not use a client-supplied member code, local PRO boolean, or embedded admin/service-role secret as proof of entitlement.

## Current limitation

This commit documents a deployed server endpoint. It does not claim that Supabase Auth has been added to the APK or that the APK already enforces PRO.


## PRO_FOREVER database state — 2026-12-12

The database now contains an active `PRO_FOREVER` plan with no duration and the feature keys `tts_vieneu`, `voice_cloning`, and `voice_model_download`. The old timed PRO plan records remain for historical compatibility but are inactive for new plan selection. The effective-features RPC maps `pro_forever=true` to `PRO_FOREVER`. The admin grant Edge Function is version 6 and writes `PRO_FOREVER` with no expiry.

A transaction-scoped validation confirmed that the RPC returns the FREE feature set plus the three TTS PRO keys for a forever-PRO test entitlement; the temporary test row was rolled back. The Android APK still needs a real Supabase Auth session and TTS execution guards before it can consume these rights.
