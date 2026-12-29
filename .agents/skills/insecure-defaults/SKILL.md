---
name: insecure-defaults
description: Detect fail-open security configurations, hardcoded fallback secrets, default credentials, weak cryptography, debug bypasses, and permissive access controls. Use when writing or auditing authentication, JWT, OTP, CORS, database configs, or production deployment settings.
---

# Insecure Defaults Security Audit (Adapted from Trail of Bits)

Always audit code and configuration against these 6 vulnerability classes before shipping any auth, API, database, or deployment change:

1. **Fallback Secrets** (`references/fallback-secrets.md`): Never use hardcoded fallback values for JWT secrets, encryption keys, or DB passwords (e.g., `env::var("JWT_SECRET").unwrap_or("dev-secret")` MUST fail fast at startup instead).
2. **Default Credentials** (`references/default-credentials.md`): Never ship active default admin/test passwords or predictable OTP codes in production builds. Mock OTP display is strictly gated behind an explicit `MOCK_OTP_ENABLED=true` dev/staging flag and never hardcoded to a single static bypass in prod.
3. **Fail-Open Security** (`references/fail-open-security.md`): Auth middleware, RBAC checks, rate limiters, and anti-cheat validators must always fail CLOSED (`401`/`403`/`429`), never pass through on error.
4. **Permissive Access** (`references/permissive-access.md`): Restrict CORS origins, enforce strict object ownership checks (IDOR prevention — coaches can only access their own linked students, athletes only their own workouts), and use least-privilege DB roles.
5. **Weak Crypto** (`references/weak-crypto.md`): Use `Argon2id` for password hashing, cryptographically secure RNG (`OsRng` / `rand::rngs::OsRng`) for OTPs, profile codes, and refresh tokens, constant-time comparison for secrets/tokens, and HS256/EdDSA with >=256-bit keys.
6. **Debug Features** (`references/debug-features.md`): Disable stack traces, verbose SQL errors, and dev shortcuts in release builds.

Read the corresponding file in `references/` whenever reviewing or implementing security-critical code.
