# Universal Firebase to Supabase Migration Prompt (Works Everywhere)

Copy and paste the entire prompt below into **any AI coding assistant** (Antigravity, Cursor, Claude, ChatGPT, Gemini, Copilot) on **any codebase** (Flutter, React, Next.js, React Native, Vue, Android/iOS, Node.js, etc.).

---

```text
Act as a Principal Full-Stack & Cloud Architect. Inspect my entire codebase first, map every single Firebase dependency, service, data model, auth flow, security rule, and configuration file, and migrate the backend completely from Firebase to Supabase while keeping my existing UI/UX design, state management, and business features intact.

======================================================================
PHASE 1 — FULL CODEBASE AUDIT (DO THIS BEFORE WRITING CODE)
======================================================================
Scan the repository and list every place using:
1. Package dependencies (`firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `firebase_messaging`, `firebase/app`, `firebase-admin`, `@react-native-firebase/*`, `google-services.json`, `GoogleService-Info.plist`, `firebase.json`, `firestore.rules`, etc.).
2. Authentication flows:
   - Email/Password sign-up, login, password reset, email verification / 6-digit OTP
   - OAuth providers (Google, Apple, GitHub, etc.), deep links / redirect URLs
   - Phone OTP, anonymous auth, session persistence, sign-out routing
3. Database reads/writes/streams (Firestore collections, subcollections, RTDB paths, array-contains, server timestamps, compound queries, pagination).
4. File storage (Firebase Storage uploads, download URLs, delete paths).
5. Server-side logic (Cloud Functions, Firestore triggers, scheduled cron jobs).
6. Local environment / config (`lib/firebase_options.dart`, `.env`, `AndroidManifest.xml`, `Info.plist`).

======================================================================
PHASE 2 — TARGET SUPABASE ARCHITECTURE & RULES
======================================================================
Implement the replacement backend cleanly using official Supabase SDKs (`supabase_flutter` for Flutter, `@supabase/supabase-js` / `@supabase/ssr` for Web/JS, `supabase` for Python/etc.):

1. CONFIG & ENVIRONMENT
   - Replace Firebase config with `SUPABASE_URL` and `SUPABASE_ANON_KEY` (publishable key only in client code; NEVER put `service_role` key in client apps).
   - Remove unused Firebase SDK imports, plugins, Gradle plugins (`com.google.gms.google-services`), and JSON/plist init code once migrated (unless still intentionally kept for FCM push notifications, which you must ask/note explicitly).

2. AUTHENTICATION & STRICT EMAIL OTP RULES
   - Replace `FirebaseAuth` calls with `supabase.auth`:
     * Sign up: `signUp(...)`
     * Verify 6-digit Email OTP: `verifyOTP(type: OtpType.email, email: ..., token: ...)` (NEVER use verification links if OTP is required)
     * Resend OTP: `resend(type: OtpType.signup, email: ...)`
     * Login: `signInWithPassword(email: ..., password: ...)`
     * Password reset: `resetPasswordForEmail(...)`
     * OAuth (Google/Apple): `signInWithOAuth(...)` + configure custom URL scheme / redirect URI for mobile/web AND configure SHA-1/Client IDs cleanly
     * Auth state listener: `onAuthStateChange` -> emit clean domain user entity or `null`
   - Strictly block unverified email accounts from signing in (check `emailConfirmedAt != null` for email provider accounts).
   - Map Supabase `AuthException`, network/timeout errors, invalid OTP, expired OTP, rate limits (`over_email_send_rate_limit`), and duplicate user errors (`user_already_exists`) into user-friendly error messages.
   - Ensure logout clears session and routes explicitly to the Login/Auth screen cleanly.

3. POSTGRESQL DATABASE & ROW-LEVEL SECURITY (`supabase/schema.sql`)
   - Convert NoSQL Firestore collections/subcollections into clean normalized PostgreSQL tables inside a single idempotent `supabase/schema.sql` script (`CREATE TABLE IF NOT EXISTS`, constraints, foreign keys, defaults, indexes).
   - Preserve nested flexible objects using `jsonb` where appropriate (e.g., `address jsonb`, `items jsonb`).
   - Add explicit schema & table grants (`GRANT USAGE ON SCHEMA public TO anon, authenticated;` and per-table `SELECT / INSERT / UPDATE / DELETE` grants).
   - Enable Row-Level Security (`ALTER TABLE ... ENABLE ROW LEVEL SECURITY`) on EVERY table and write strict least-privilege RLS policies (`auth.uid() = user_id` / `auth.uid() = id`, and explicit public-read policies for catalog tables).
   - Enable Supabase Realtime (`ALTER PUBLICATION supabase_realtime ADD TABLE ...`) for any collection that previously used Firestore `.snapshots()` / live streams.
   - Provide idempotent SQL seed inserts (`WHERE NOT EXISTS` or `ON CONFLICT DO NOTHING`) if initial catalog/reference data is needed.

4. STORAGE & CLOUD FUNCTIONS
   - Migrate Firebase Storage to `supabase.storage.from('<bucket>')` (`upload`, `getPublicUrl` or `createSignedUrl`, `remove`), plus Storage bucket RLS SQL policies in `schema.sql`.
   - Migrate Cloud Functions to PostgreSQL Database Functions / Triggers / RPCs (`supabase.rpc(...)`) or Deno-based Supabase Edge Functions (`supabase/functions/...`).

5. OPTIONAL LIVE DATA MIGRATION
   - If existing production Firebase data/users must move over, generate a safe one-time migration script (`firebase-admin` -> Supabase Admin API / SQL) to migrate Auth users, preserve UIDs or map old UIDs, and bulk-insert Firestore documents into Postgres without breaking foreign keys.

======================================================================
PHASE 3 — REQUIRED OUTPUT & DELIVERABLES FROM YOU
======================================================================
After making the changes in code, provide ALL of the following clearly:
1. Modified & created files summary (showing old Firebase module -> new Supabase module).
2. Updated package/dependency list (`pubspec.yaml` / `package.json`) and native mobile/web redirect URI edits (`AndroidManifest.xml`, `Info.plist`, Next/Vite config).
3. Complete idempotent `supabase/schema.sql` (tables + grants + RLS policies + Realtime + storage buckets + seed data).
4. Exact Supabase Dashboard step-by-step setup guide:
   - Authentication -> Providers (Email + Google/Apple Client ID & Secret)
   - Authentication -> Email Templates (if using OTP: ONLY `{{ .Token }}`, NO `{{ .ConfirmationURL }}` / magic link)
   - Authentication -> SMTP Settings (custom SMTP host, port, username, password/API key if replacing Nodemailer/SendGrid/Resend/Gmail)
   - Authentication -> URL Configuration (Site URL + Redirect URLs e.g. `app://auth-callback`)
   - SQL Editor execution instructions for `supabase/schema.sql`
5. Automated verification:
   - Update existing unit, repository, state-management, and widget/UI tests for Supabase & verify all analyzer/linter checks and test suites pass with 0 errors.
6. Final manual QA checklist covering Sign Up, Email OTP (valid/wrong/expired/resend), Login (verified vs unverified), Google OAuth, Realtime reads, Profile/Address/Order writes, and Logout.
```
