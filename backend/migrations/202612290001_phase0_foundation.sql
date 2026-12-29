-- ORIXO-FIT Phase 0 Foundation Schema
-- Follows PostgreSQL best practices: lowercase identifiers, explicit FK indexes,
-- partial unique indexes for dual-mode auth, CHECK constraints, and JSONB GIN indexes.

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS citext;

-- 1. Unified users table (supports FA Phone OTP & EN Username+Email+Password)
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    role TEXT NOT NULL DEFAULT 'athlete'
        CHECK (role IN ('athlete', 'coach', 'admin')),
    preferred_language TEXT NOT NULL DEFAULT 'fa'
        CHECK (preferred_language IN ('fa', 'en')),
    auth_mode TEXT NOT NULL
        CHECK (auth_mode IN ('phone_otp', 'email_password')),

    -- FA phone auth
    phone_e164 TEXT,

    -- EN email/username auth
    username CITEXT,
    email CITEXT,
    password_hash TEXT,

    -- Onboarding & Capability profile
    display_name TEXT,
    gender TEXT CHECK (gender IS NULL OR gender IN ('male', 'female')),
    height_cm SMALLINT CHECK (height_cm IS NULL OR (height_cm BETWEEN 100 AND 250)),
    weight_kg NUMERIC(5, 2) CHECK (weight_kg IS NULL OR (weight_kg BETWEEN 25 AND 300)),
    bmi NUMERIC(4, 1) GENERATED ALWAYS AS (
        CASE
            WHEN height_cm IS NOT NULL AND weight_kg IS NOT NULL AND height_cm > 0
            THEN ROUND((weight_kg / POWER(height_cm::numeric / 100.0, 2))::numeric, 1)
            ELSE NULL
        END
    ) STORED,
    fitness_level TEXT DEFAULT 'beginner'
        CHECK (fitness_level IN ('beginner', 'intermediate', 'advanced')),
    can_do_jumping BOOLEAN NOT NULL DEFAULT TRUE,
    can_do_standard_pushups BOOLEAN NOT NULL DEFAULT FALSE,
    joint_sensitivities JSONB NOT NULL DEFAULT '[]'::jsonb,
    onboarding_completed BOOLEAN NOT NULL DEFAULT FALSE,

    -- Solo Leveling Rank baseline (used starting Phase 2)
    hunter_rank TEXT NOT NULL DEFAULT 'E'
        CHECK (hunter_rank IN ('E', 'D', 'C', 'B', 'A', 'S')),
    xp BIGINT NOT NULL DEFAULT 0 CHECK (xp >= 0),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT users_auth_identity_check CHECK (
        (phone_e164 IS NOT NULL)
        OR (email IS NOT NULL AND username IS NOT NULL AND password_hash IS NOT NULL)
    )
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_users_phone_unique
    ON users (phone_e164) WHERE phone_e164 IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS idx_users_email_unique
    ON users (email) WHERE email IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS idx_users_username_unique
    ON users (username) WHERE username IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_users_joint_sensitivities_gin
    ON users USING GIN (joint_sensitivities);

-- 2. Phone OTP codes (hashed, short TTL, max 5 verification attempts)
CREATE TABLE IF NOT EXISTS otp_codes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone_e164 TEXT NOT NULL,
    code_hash TEXT NOT NULL,
    attempts SMALLINT NOT NULL DEFAULT 0 CHECK (attempts >= 0 AND attempts <= 10),
    expires_at TIMESTAMPTZ NOT NULL,
    consumed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_otp_codes_phone_active
    ON otp_codes (phone_e164, created_at DESC)
    WHERE consumed_at IS NULL;

-- 3. Rotating refresh tokens (SHA-256 hashed, revocable)
CREATE TABLE IF NOT EXISTS refresh_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash TEXT NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ NOT NULL,
    revoked_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_refresh_tokens_user_id
    ON refresh_tokens (user_id);

-- 4. Body metrics history (used for weight logs & coach scoring later)
CREATE TABLE IF NOT EXISTS body_metrics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    weight_kg NUMERIC(5, 2) NOT NULL CHECK (weight_kg BETWEEN 25 AND 300),
    height_cm SMALLINT CHECK (height_cm IS NULL OR (height_cm BETWEEN 100 AND 250)),
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_body_metrics_user_recorded
    ON body_metrics (user_id, recorded_at DESC);

-- 5. Exercise catalog table (synced from 684 TalktoFit MIT exercises)
CREATE TABLE IF NOT EXISTS exercises (
    id TEXT PRIMARY KEY,
    name_en TEXT NOT NULL,
    name_fa TEXT,
    exercise_set TEXT NOT NULL,
    primary_muscle TEXT NOT NULL,
    muscles JSONB NOT NULL DEFAULT '[]'::jsonb,
    mistakes JSONB NOT NULL DEFAULT '[]'::jsonb,
    frames INTEGER NOT NULL DEFAULT 120,
    fps SMALLINT NOT NULL DEFAULT 30,
    is_bodyweight BOOLEAN NOT NULL DEFAULT FALSE,
    is_high_impact BOOLEAN NOT NULL DEFAULT FALSE,
    stress_joints JSONB NOT NULL DEFAULT '[]'::jsonb,
    skill_tier SMALLINT NOT NULL DEFAULT 2 CHECK (skill_tier BETWEEN 1 AND 4),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_exercises_primary_muscle ON exercises (primary_muscle);
CREATE INDEX IF NOT EXISTS idx_exercises_bodyweight ON exercises (is_bodyweight) WHERE is_bodyweight = TRUE;
CREATE INDEX IF NOT EXISTS idx_exercises_muscles_gin ON exercises USING GIN (muscles);
