use std::net::SocketAddr;

use axum::{
    Json,
    extract::{ConnectInfo, State},
    http::HeaderMap,
};
use chrono::{Duration, Utc};
use serde_json::{Value, json};
use uuid::Uuid;

use crate::{
    AppState,
    auth::{
        ACCESS_TOKEN_TTL_SECS, OTP_CODE_LEN, OTP_MAX_ATTEMPTS, OTP_MAX_PER_HOUR_PER_PHONE,
        OTP_RESEND_COOLDOWN_SECS, OTP_TTL_SECS, REFRESH_TOKEN_TTL_DAYS, constant_time_eq_hex,
        generate_otp_code, generate_refresh_token, hash_password, issue_access_token,
        normalize_ir_phone, sha256_hex, verify_password,
    },
    error::AppError,
    models::{
        AuthTokenResponse, LoginEmailPayload, OtpRequestPayload, OtpRequestResponse,
        OtpVerifyPayload, RefreshPayload, RegisterEmailPayload, UserProfile,
    },
};

const USER_SELECT_COLUMNS: &str = r#"
    id, role, preferred_language, auth_mode, phone_e164,
    username::text AS username, email::text AS email, display_name,
    gender, height_cm, weight_kg::float8 AS weight_kg, bmi::float8 AS bmi,
    fitness_level, can_do_jumping, can_do_standard_pushups,
    joint_sensitivities, onboarding_completed, hunter_rank, xp, created_at
"#;

fn extract_client_ip(headers: &HeaderMap, peer: SocketAddr) -> String {
    if let Some(real_ip) = headers
        .get("x-real-ip")
        .and_then(|v| v.to_str().ok())
        .map(str::trim)
        .filter(|s| !s.is_empty())
    {
        return real_ip.to_string();
    }
    if let Some(xff) = headers
        .get("x-forwarded-for")
        .and_then(|v| v.to_str().ok())
        .and_then(|s| s.split(',').next())
        .map(str::trim)
        .filter(|s| !s.is_empty())
    {
        return xff.to_string();
    }
    peer.ip().to_string()
}

pub async fn request_otp(
    State(state): State<AppState>,
    ConnectInfo(peer): ConnectInfo<SocketAddr>,
    headers: HeaderMap,
    Json(payload): Json<OtpRequestPayload>,
) -> Result<Json<OtpRequestResponse>, AppError> {
    let phone_e164 = normalize_ir_phone(&payload.phone)?;
    let _lang = validate_language(&payload.language)?;
    let client_ip = extract_client_ip(&headers, peer);

    // Enforce anti-spam rate limits strictly in production (bypassed only in dev mock mode)
    if !state.config.mock_otp_enabled {
        // 1. Atomic in-memory anti-spam guard (blocks concurrent bursts & IP rotation)
        state.otp_limiter.check_and_record(&phone_e164, &client_ip)?;

        // 2. Persistent DB-level 120-second cooldown check (survives restarts & multi-node)
        let recent_remaining: Option<i64> = sqlx::query_scalar(
            r#"
            SELECT GREATEST(
                1,
                CEIL(EXTRACT(EPOCH FROM (created_at + make_interval(secs => $2) - NOW())))::bigint
            )
            FROM otp_codes
            WHERE phone_e164 = $1
              AND created_at > NOW() - make_interval(secs => $2)
            ORDER BY created_at DESC
            LIMIT 1
            "#,
        )
        .bind(&phone_e164)
        .bind(OTP_RESEND_COOLDOWN_SECS as f64)
        .fetch_optional(&state.pool)
        .await?;

        if let Some(remaining) = recent_remaining {
            return Err(AppError::RateLimited {
                message: format!(
                    "برای دریافت مجدد کد تایید لطفاً {remaining} ثانیه صبر کنید."
                ),
                retry_after_seconds: remaining,
            });
        }

        // 3. Persistent DB-level hourly ceiling per phone number (prevents SMS panel drain)
        let hourly_count: i64 = sqlx::query_scalar(
            r#"
            SELECT COUNT(*)
            FROM otp_codes
            WHERE phone_e164 = $1
              AND created_at > NOW() - INTERVAL '1 hour'
            "#,
        )
        .bind(&phone_e164)
        .fetch_one(&state.pool)
        .await?;

        if hourly_count >= OTP_MAX_PER_HOUR_PER_PHONE as i64 {
            return Err(AppError::RateLimited {
                message:
                    "سقف ارسال کد برای این شماره در ساعت گذشته پر شده است. لطفاً بعداً تلاش کنید."
                        .to_string(),
                retry_after_seconds: OTP_RESEND_COOLDOWN_SECS,
            });
        }
    }

    let code = generate_otp_code();
    let code_hash = sha256_hex(&format!("{phone_e164}:{code}"));
    let expires_at = Utc::now() + Duration::seconds(OTP_TTL_SECS);

    sqlx::query(
        "INSERT INTO otp_codes (phone_e164, code_hash, expires_at) VALUES ($1, $2, $3)",
    )
    .bind(&phone_e164)
    .bind(&code_hash)
    .bind(expires_at)
    .execute(&state.pool)
    .await?;

    state.sms_provider.send_otp(&phone_e164, &code);

    let dev_otp_preview = if state.config.mock_otp_enabled {
        Some(code)
    } else {
        None
    };

    Ok(Json(OtpRequestResponse {
        phone_e164,
        expires_in_seconds: OTP_TTL_SECS,
        retry_after_seconds: OTP_RESEND_COOLDOWN_SECS,
        dev_otp_preview,
    }))
}

pub async fn verify_otp(
    State(state): State<AppState>,
    Json(payload): Json<OtpVerifyPayload>,
) -> Result<Json<AuthTokenResponse>, AppError> {
    let phone_e164 = normalize_ir_phone(&payload.phone)?;
    let clean_code: String = payload
        .code
        .chars()
        .map(|c| match c {
            '۰'..='۹' => char::from_u32(('0' as u32) + (c as u32 - '۰' as u32)).unwrap_or(c),
            '٠'..='٩' => char::from_u32(('0' as u32) + (c as u32 - '٠' as u32)).unwrap_or(c),
            other => other,
        })
        .filter(|c| c.is_ascii_digit())
        .collect();

    if clean_code.len() != OTP_CODE_LEN {
        return Err(AppError::Validation(format!(
            "OTP code must be {OTP_CODE_LEN} digits"
        )));
    }

    let row: Option<(Uuid, String, i16, chrono::DateTime<Utc>)> = sqlx::query_as(
        r#"
        SELECT id, code_hash, attempts, expires_at
        FROM otp_codes
        WHERE phone_e164 = $1 AND consumed_at IS NULL
        ORDER BY created_at DESC
        LIMIT 1
        "#,
    )
    .bind(&phone_e164)
    .fetch_optional(&state.pool)
    .await?;

    let Some((otp_id, stored_hash, attempts, expires_at)) = row else {
        return Err(AppError::Unauthorized("No active OTP found".to_string()));
    };

    if attempts >= OTP_MAX_ATTEMPTS {
        return Err(AppError::TooManyRequests(
            "Maximum OTP verification attempts exceeded".to_string(),
        ));
    }

    if Utc::now() > expires_at {
        return Err(AppError::Unauthorized("OTP code expired".to_string()));
    }

    let candidate_hash = sha256_hex(&format!("{phone_e164}:{clean_code}"));
    if !constant_time_eq_hex(&stored_hash, &candidate_hash) {
        sqlx::query("UPDATE otp_codes SET attempts = attempts + 1 WHERE id = $1")
            .bind(otp_id)
            .execute(&state.pool)
            .await?;
        return Err(AppError::Unauthorized("Invalid OTP code".to_string()));
    }

    // Mark OTP consumed atomically
    sqlx::query("UPDATE otp_codes SET consumed_at = NOW() WHERE id = $1")
        .bind(otp_id)
        .execute(&state.pool)
        .await?;

    // Upsert user for this Iranian phone number
    let query = format!(
        r#"
        INSERT INTO users (preferred_language, auth_mode, phone_e164)
        VALUES ('fa', 'phone_otp', $1)
        ON CONFLICT (phone_e164) WHERE phone_e164 IS NOT NULL
        DO UPDATE SET updated_at = NOW()
        RETURNING {USER_SELECT_COLUMNS}
        "#
    );

    let user: UserProfile = sqlx::query_as(&query)
        .bind(&phone_e164)
        .fetch_one(&state.pool)
        .await?;

    issue_session_response(&state, user).await.map(Json)
}

pub async fn register_email(
    State(state): State<AppState>,
    Json(payload): Json<RegisterEmailPayload>,
) -> Result<Json<AuthTokenResponse>, AppError> {
    let username = payload.username.trim();
    let email = payload.email.trim().to_lowercase();
    let lang = validate_language(&payload.language)?;

    if !is_valid_username(username) {
        return Err(AppError::Validation(
            "Username must be 3-24 characters (letters, digits, underscore)".to_string(),
        ));
    }
    if !email.contains('@') || !email.contains('.') || email.len() > 254 {
        return Err(AppError::Validation("Invalid email address".to_string()));
    }
    if payload.password.len() < 8 || payload.password.len() > 128 {
        return Err(AppError::Validation(
            "Password must be between 8 and 128 characters".to_string(),
        ));
    }

    let password_hash = hash_password(&payload.password)?;

    let query = format!(
        r#"
        INSERT INTO users (preferred_language, auth_mode, username, email, password_hash, display_name)
        VALUES ($1, 'email_password', $2, $3, $4, $2)
        RETURNING {USER_SELECT_COLUMNS}
        "#
    );

    let user: UserProfile = sqlx::query_as(&query)
        .bind(&lang)
        .bind(username)
        .bind(&email)
        .bind(&password_hash)
        .fetch_one(&state.pool)
        .await?;

    issue_session_response(&state, user).await.map(Json)
}

pub async fn login_email(
    State(state): State<AppState>,
    Json(payload): Json<LoginEmailPayload>,
) -> Result<Json<AuthTokenResponse>, AppError> {
    let identifier = payload.identifier.trim();
    if identifier.is_empty() || payload.password.is_empty() {
        return Err(AppError::Validation(
            "Identifier and password are required".to_string(),
        ));
    }

    let row: Option<(Uuid, Option<String>)> = sqlx::query_as(
        r#"
        SELECT id, password_hash
        FROM users
        WHERE (email = $1 OR username = $1) AND auth_mode = 'email_password'
        LIMIT 1
        "#,
    )
    .bind(identifier)
    .fetch_optional(&state.pool)
    .await?;

    let Some((user_id, Some(stored_hash))) = row else {
        return Err(AppError::Unauthorized("Invalid credentials".to_string()));
    };

    if !verify_password(&payload.password, &stored_hash) {
        return Err(AppError::Unauthorized("Invalid credentials".to_string()));
    }

    let query = format!("SELECT {USER_SELECT_COLUMNS} FROM users WHERE id = $1");
    let user: UserProfile = sqlx::query_as(&query)
        .bind(user_id)
        .fetch_one(&state.pool)
        .await?;

    issue_session_response(&state, user).await.map(Json)
}

pub async fn refresh_session(
    State(state): State<AppState>,
    Json(payload): Json<RefreshPayload>,
) -> Result<Json<AuthTokenResponse>, AppError> {
    let token_hash = sha256_hex(payload.refresh_token.trim());

    let row: Option<(Uuid, Uuid, chrono::DateTime<Utc>)> = sqlx::query_as(
        r#"
        SELECT id, user_id, expires_at
        FROM refresh_tokens
        WHERE token_hash = $1 AND revoked_at IS NULL
        LIMIT 1
        "#,
    )
    .bind(&token_hash)
    .fetch_optional(&state.pool)
    .await?;

    let Some((token_id, user_id, expires_at)) = row else {
        return Err(AppError::Unauthorized("Invalid refresh token".to_string()));
    };

    if Utc::now() > expires_at {
        return Err(AppError::Unauthorized("Refresh token expired".to_string()));
    }

    // Rotate refresh token
    sqlx::query("UPDATE refresh_tokens SET revoked_at = NOW() WHERE id = $1")
        .bind(token_id)
        .execute(&state.pool)
        .await?;

    let query = format!("SELECT {USER_SELECT_COLUMNS} FROM users WHERE id = $1");
    let user: UserProfile = sqlx::query_as(&query)
        .bind(user_id)
        .fetch_one(&state.pool)
        .await?;

    issue_session_response(&state, user).await.map(Json)
}

pub async fn logout(
    State(state): State<AppState>,
    Json(payload): Json<RefreshPayload>,
) -> Result<Json<Value>, AppError> {
    let token_hash = sha256_hex(payload.refresh_token.trim());
    sqlx::query("UPDATE refresh_tokens SET revoked_at = NOW() WHERE token_hash = $1")
        .bind(&token_hash)
        .execute(&state.pool)
        .await?;
    Ok(Json(json!({ "ok": true })))
}

async fn issue_session_response(
    state: &AppState,
    user: UserProfile,
) -> Result<AuthTokenResponse, AppError> {
    let access_token = issue_access_token(user.id, &user.role, &state.config.jwt_secret)?;
    let raw_refresh = generate_refresh_token();
    let refresh_hash = sha256_hex(&raw_refresh);
    let expires_at = Utc::now() + Duration::days(REFRESH_TOKEN_TTL_DAYS);

    sqlx::query(
        "INSERT INTO refresh_tokens (user_id, token_hash, expires_at) VALUES ($1, $2, $3)",
    )
    .bind(user.id)
    .bind(&refresh_hash)
    .bind(expires_at)
    .execute(&state.pool)
    .await?;

    Ok(AuthTokenResponse {
        access_token,
        refresh_token: raw_refresh,
        token_type: "Bearer",
        expires_in_seconds: ACCESS_TOKEN_TTL_SECS,
        user,
    })
}

fn validate_language(lang: &str) -> Result<String, AppError> {
    match lang.trim().to_lowercase().as_str() {
        "fa" => Ok("fa".to_string()),
        "en" => Ok("en".to_string()),
        _ => Err(AppError::Validation("Language must be 'fa' or 'en'".to_string())),
    }
}

fn is_valid_username(username: &str) -> bool {
    let len = username.len();
    (3..=24).contains(&len)
        && username
            .chars()
            .all(|c| c.is_ascii_alphanumeric() || c == '_')
}
