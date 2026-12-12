# ConTra — Admin account-link claim endpoint

Updated: 2026-12-12

## Deployment

- Supabase Function: `contra-admin-create-account-claim`
- Status: ACTIVE
- Version: 2
- `verify_jwt=true`
- Project: `sfibzrpvfbvscbghbnjv`

## Authorization

The caller must send a valid Supabase Auth access token:

`Authorization: Bearer <admin access token>`

The function verifies the token with Supabase Auth and requires the server-controlled `app_metadata.role` value to equal `admin`. It does not trust `user_metadata`, a client-supplied role, or an account ID as proof of admin access.

The function uses the service-role key only in the Edge Function environment. It is never returned to the client or included in the APK.

## Request

POST:

`https://sfibzrpvfbvscbghbnjv.supabase.co/functions/v1/contra-admin-create-account-claim`

JSON body:

```json
{
  "account_id": "LEGACY_ACCOUNT_ID",
  "ttl_minutes": 30
}
```

- `account_id`: 3–128 characters, letters, digits, underscore, or hyphen.
- `ttl_minutes`: optional; defaults to 30; accepted range 10–1440.

## Response

Success returns a one-time `claim_token`, `account_id`, and `expires_at`. The token is returned only to an authenticated Admin and must be delivered privately to the verified owner of the legacy account. Do not write the raw token to logs.

The underlying database function stores only a SHA-256 hash. The claim can be redeemed once, expires automatically, and cannot link an account already linked to another Supabase user.

## Required operator procedure

1. Verify the person owns the legacy ConTra account using a trusted legacy verification process.
2. Only then call this endpoint as an Admin for that exact account ID.
3. Deliver the one-time token privately to the verified owner.
4. The owner signs in to Supabase Auth and redeems the token through `claim_contra_account(token)`.
5. The app then calls `contra-my-entitlements` to retrieve server-computed feature keys.

**Important:** This endpoint issues a claim token for the account ID supplied by an Admin. It does not itself verify legacy ownership. Never issue a token based only on a public message, typed member code, or screenshot.

## Current app status

The Admin web panel now has a one-time account-link action in the account result card. It calls `contra-admin-create-account-claim` with a 30-minute TTL, displays the returned token and expiry, and provides a copy action. The UI requires a second confirmation warning that the operator must already have verified legacy ownership. The endpoint itself remains protected by Supabase Admin role. The Admin web deployment is triggered by the latest commit and must be checked in GitHub Actions before considering the live page updated.

The Admin login panel is still available in the web UI, but an Admin account with server-controlled `app_metadata.role=admin` is required. The recovered ConTra APK also does not yet contain Supabase Auth or TTS entitlement enforcement.

The product rule remains four main functions: video editor, screen translation, and video downloader are FREE; Text To Speech is PRO. The only PRO keys are `tts_vieneu`, `voice_cloning`, and `voice_model_download`.
