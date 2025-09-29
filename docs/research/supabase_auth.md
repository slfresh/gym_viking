# Supabase Auth Guidance

*Scraped via Firecrawl on 2025-09-29*

## Key Architecture Notes

- Supabase Auth supplies client SDKs plus REST endpoints for user creation, sign-in, and session handling. Tokens are JWTs, so downstream services can verify identity without additional round trips.
- Authorization should leverage Postgres Row Level Security (RLS); Auth tokens automatically scope access when RLS policies reference `auth.uid()`.
- Auth data lives in a dedicated schema inside the project database—link custom tables via foreign keys/triggers for richer profiles.
- For magic link flows, configure the redirect URL in Supabase (e.g., `io.supabase.gymviking://login-callback/`) and expose it via `SUPABASE_REDIRECT_URL` so the app forwards to a valid scheme on all platforms. The Flutter app listens for these links using `uni_links` and calls `Supabase.instance.client.auth.getSessionFromUrl` to finalize the session.
- Android manifests (debug/profile/main) include an intent filter for `io.supabase.gymviking://login-callback/`; iOS `Info.plist` registers the same URL scheme via `CFBundleURLTypes`.

## Supported Provider Families

- Email/password, magic links, and OTP (email or SMS).
- Social logins for Apple, Google, GitHub, Slack, etc. (see full table in raw markdown).
- Phone authentication through MessageBird, Twilio, or Vonage.
- Enterprise SSO via providers like Azure AD, WorkOS, and Keycloak.

## Pricing Callouts

- Billing is based on Monthly Active Users (MAU) tiers: native MAU, third-party MAU, SSO MAU, plus optional advanced MFA add-ons.
- Track usage in the Supabase dashboard; reference the linked pricing docs when estimating costs for GymViking’s growth scenarios.

## Raw Markdown (excerpt)

```markdown
Auth

# Auth

## Use Supabase to authenticate and authorize your users.

Supabase Auth makes it easy to implement authentication and authorization in your app. We provide client SDKs and API endpoints to help you create and manage users.

Your users can use many popular Auth methods, including password, magic link, one-time password (OTP), social login, and single sign-on (SSO).

## About authentication and authorization

- **Authentication** means checking that a user is who they say they are.
- **Authorization** means checking what resources a user is allowed to access.

Supabase Auth uses JSON Web Tokens (JWTs) for authentication. Auth integrates with Supabase's database features, making it easy to use Row Level Security (RLS) for authorization.

## The Supabase ecosystem

Auth stores data in your project's Postgres database. Use triggers/foreign keys to join with feature tables and rely on generated REST APIs for scoped access via Auth tokens.

## Providers

Supabase Auth supports major social providers (Apple, Google, GitHub, Slack, etc.) plus phone providers (MessageBird, Twilio, Vonage). Refer to the live docs for the full, frequently updated list.

## Pricing

Charges apply to MAU, third-party MAU, SSO MAU, and advanced MFA add-ons. See Supabase pricing documentation for the latest breakdown.
```


> Source: <https://supabase.com/docs/guides/auth>

