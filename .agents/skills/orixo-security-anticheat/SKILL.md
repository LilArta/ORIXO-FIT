---
name: orixo-security-anticheat
description: Domain engineering skill for ORIXO-FIT covering bilingual dual-mode authentication (FA Phone OTP with dev mock banner / EN Username+Email+Argon2id), unified user identity, RBAC, coach profile codes, and anti-cheat scoring for the monthly coach leaderboard and hunter ranks. Use when implementing auth, user profiles, coach linking, scoring, or leaderboards.
---

# ORIXO-FIT: Bilingual Auth, RBAC & Anti-Cheat Rules

## 1. Bilingual Dual-Mode Auth (Unified Identity)
- First launch prompts for Language (`fa` | `en`), changeable anytime in Settings without losing account data.
- **Unified `users` table**:
  - `id` (UUID v7), `role` (`athlete` | `coach` | `admin`), `preferred_language` (`fa` | `en`), `gender` (`male` | `female`), `height_cm`, `weight_kg`, `bmi`, `fitness_level`, `injuries` (JSONB).
  - `phone_e164` (nullable UNIQUE — used by `fa` OTP flow).
  - `username` (nullable UNIQUE CITEXT), `email` (nullable UNIQUE CITEXT), `password_hash` (nullable Argon2id — used by `en` flow).
  - Enforce DB CHECK constraint: `(phone_e164 IS NOT NULL) OR (email IS NOT NULL AND password_hash IS NOT NULL)`.
- **Persian (`fa`) Mock OTP Flow (SMS-Ready Architecture)**:
  - Implement a clean `SmsProvider` trait in Rust (`MockSmsProvider` for dev/staging, swappable to Kavenegar/Melipayamak later with zero route changes).
  - Generate cryptographically random 6-digit OTP using `OsRng`, store ONLY its SHA-256/Argon2 hash + 3-minute expiry + max 5 attempts in PostgreSQL/Redis.
  - When `MOCK_OTP_ENABLED=true`, return `dev_otp_preview` in the `/auth/otp/request` response so Flutter renders an auto-fill banner at the top of the screen. In production (`MOCK_OTP_ENABLED=false`), `dev_otp_preview` is NEVER serialized.
- **English (`en`) Email/Username + Password Flow**:
  - Validate username (`^[a-zA-Z0-9_]{3,24}$`), email format, and password length `>= 8`.
  - Hash passwords with `Argon2id` (default OWASP params). Never log passwords or tokens.
- **Tokens & Sessions**:
  - Short-lived Access JWT (15 min) + rotating Refresh Token (30 days, stored hashed in DB with revocation support).

## 2. Coach Profile Codes & RBAC
- Coach generates a high-entropy 8-character human-readable code (e.g., `ORX-7K4M-9P2Q` using Crockford Base32 alphabet without ambiguous `0/O/1/I`) + QR payload.
- Enforce expiration and single-use or explicit student-binding checks.
- Strict IDOR protection on every Rust Axum handler: verify `coach_student_links` active relationship before returning or mutating a student's workouts, diet plan, body metrics, or progress photos.

## 3. Leaderboard & Rank Anti-Cheat
- **Verified Active Client**: A student counts toward a coach's monthly score only after passing minimum activity thresholds (e.g., >= 4 logged sessions in 30 days on distinct dates).
- **Plausibility Bounds**:
  - Cap single-month strength (1RM) and body-weight delta contributions to prevent fake 500 kg bench press or -40 kg/week entries from gaming the monthly coach leaderboard.
  - Flag statistical outliers (`> 3σ` or impossible lifts) into an `anomaly_flags` audit table rather than awarding points.
- **Trust Weighting**: Camera-AI verified Solo Leveling reps carry full XP/trust weight; manual fallback logs carry reduced daily cap and do not qualify for top rank promotions beyond Tier C without camera verification.
- **Idempotency & Rate Limits**: Apply per-IP and per-user rate limits on OTP requests, login attempts, profile code redemption, and workout sync endpoints.
