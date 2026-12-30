use std::{
    collections::{HashMap, VecDeque},
    sync::Mutex,
    time::{Duration as StdDuration, Instant},
};

use argon2::{
    Argon2,
    password_hash::{PasswordHash, PasswordHasher, PasswordVerifier, SaltString, rand_core::OsRng},
};
use axum::{
    extract::FromRequestParts,
    http::{header::AUTHORIZATION, request::Parts},
};
use chrono::{Duration, Utc};
use jsonwebtoken::{DecodingKey, EncodingKey, Header, Validation, decode, encode};
use rand::Rng;
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use subtle::ConstantTimeEq;
use uuid::Uuid;

use crate::{AppState, error::AppError};

pub const ACCESS_TOKEN_TTL_SECS: i64 = 15 * 60;
pub const REFRESH_TOKEN_TTL_DAYS: i64 = 30;
pub const OTP_TTL_SECS: i64 = 180;
pub const OTP_RESEND_COOLDOWN_SECS: i64 = 120;
pub const OTP_MAX_PER_HOUR_PER_PHONE: usize = 5;
pub const OTP_MAX_PER_15M_PER_IP: usize = 10;
pub const OTP_MAX_ATTEMPTS: i16 = 5;
pub const OTP_CODE_LEN: usize = 5;

#[derive(Debug, Serialize, Deserialize)]
pub struct JwtClaims {
    pub sub: String,
    pub role: String,
    pub iat: i64,
    pub exp: i64,
}

#[derive(Debug, Clone)]
pub struct AuthUser {
    pub user_id: Uuid,
    #[allow(dead_code)]
    pub role: String,
}

/// Fail-closed Axum extractor for authenticated routes.
impl FromRequestParts<AppState> for AuthUser {
    type Rejection = AppError;

    async fn from_request_parts(
        parts: &mut Parts,
        state: &AppState,
    ) -> Result<Self, Self::Rejection> {
        let auth_header = parts
            .headers
            .get(AUTHORIZATION)
            .and_then(|v| v.to_str().ok())
            .ok_or_else(|| AppError::Unauthorized("Missing Authorization header".to_string()))?;

        let token = auth_header
            .strip_prefix("Bearer ")
            .ok_or_else(|| AppError::Unauthorized("Invalid Authorization format".to_string()))?;

        let claims = verify_access_token(token, &state.config.jwt_secret)?;
        let user_id = Uuid::parse_str(&claims.sub)
            .map_err(|_| AppError::Unauthorized("Malformed subject claim".to_string()))?;

        Ok(Self {
            user_id,
            role: claims.role,
        })
    }
}

/// Fail-closed Axum extractor that allows ONLY users with `role == "admin"`.
#[derive(Debug, Clone)]
pub struct AdminUser {
    #[allow(dead_code)]
    pub user_id: Uuid,
}

impl FromRequestParts<AppState> for AdminUser {
    type Rejection = AppError;

    async fn from_request_parts(
        parts: &mut Parts,
        state: &AppState,
    ) -> Result<Self, Self::Rejection> {
        let auth = AuthUser::from_request_parts(parts, state).await?;
        if auth.role != "admin" {
            return Err(AppError::Forbidden(
                "Admin privileges required".to_string(),
            ));
        }
        Ok(Self {
            user_id: auth.user_id,
        })
    }
}

pub fn hash_password(password: &str) -> Result<String, AppError> {
    let salt = SaltString::generate(&mut OsRng);
    Argon2::default()
        .hash_password(password.as_bytes(), &salt)
        .map(|h| h.to_string())
        .map_err(|e| AppError::Internal(Box::new(std::io::Error::other(e.to_string()))))
}

pub fn verify_password(password: &str, password_hash: &str) -> bool {
    let Ok(parsed) = PasswordHash::new(password_hash) else {
        return false;
    };
    Argon2::default()
        .verify_password(password.as_bytes(), &parsed)
        .is_ok()
}

pub fn sha256_hex(input: &str) -> String {
    let mut hasher = Sha256::new();
    hasher.update(input.as_bytes());
    hex::encode(hasher.finalize())
}

pub fn constant_time_eq_hex(a: &str, b: &str) -> bool {
    if a.len() != b.len() {
        return false;
    }
    bool::from(a.as_bytes().ct_eq(b.as_bytes()))
}

pub fn generate_otp_code() -> String {
    let mut rng = rand::rngs::OsRng;
    let n: u32 = rng.gen_range(10_000..=99_999);
    format!("{n:05}")
}

/// Fail-closed, lock-safe OTP anti-spam rate limiter protecting the SMS gateway:
/// 1) Strict 120-second cooldown per phone number
/// 2) Max 5 OTP dispatches per phone per hour
/// 3) Max 10 OTP dispatches per client IP per 15 minutes
pub struct OtpRateLimiter {
    inner: Mutex<RateLimitBuckets>,
}

#[derive(Default)]
struct RateLimitBuckets {
    phone_hits: HashMap<String, VecDeque<Instant>>,
    ip_hits: HashMap<String, VecDeque<Instant>>,
}

impl Default for OtpRateLimiter {
    fn default() -> Self {
        Self::new()
    }
}

impl OtpRateLimiter {
    pub fn new() -> Self {
        Self {
            inner: Mutex::new(RateLimitBuckets::default()),
        }
    }

    pub fn check_and_record(&self, phone_e164: &str, client_ip: &str) -> Result<(), AppError> {
        self.check_and_record_at(phone_e164, client_ip, Instant::now())
    }

    pub fn check_and_record_at(
        &self,
        phone_e164: &str,
        client_ip: &str,
        now: Instant,
    ) -> Result<(), AppError> {
        let cooldown = StdDuration::from_secs(OTP_RESEND_COOLDOWN_SECS as u64);
        let phone_window = StdDuration::from_secs(3600);
        let ip_window = StdDuration::from_secs(15 * 60);

        // Fail closed if mutex is poisoned
        let mut guard = self.inner.lock().map_err(|_| {
            AppError::RateLimited {
                message: "سرویس ارسال کد موقتاً محدود شده است. لطفاً کمی بعد تلاش کنید.".to_string(),
                retry_after_seconds: OTP_RESEND_COOLDOWN_SECS,
            }
        })?;

        // Bound memory under distributed probing
        if guard.ip_hits.len() > 10_000 {
            guard.ip_hits.retain(|_, q| {
                while q.front().is_some_and(|t| now.saturating_duration_since(*t) > ip_window) {
                    q.pop_front();
                }
                !q.is_empty()
            });
        }
        if guard.phone_hits.len() > 10_000 {
            guard.phone_hits.retain(|_, q| {
                while q.front().is_some_and(|t| now.saturating_duration_since(*t) > phone_window) {
                    q.pop_front();
                }
                !q.is_empty()
            });
        }

        // 1. Per-IP 15-minute ceiling (blocks phone-rotation SMS bombing)
        let ip_queue = guard.ip_hits.entry(client_ip.to_string()).or_default();
        while ip_queue
            .front()
            .is_some_and(|t| now.saturating_duration_since(*t) >= ip_window)
        {
            ip_queue.pop_front();
        }
        if ip_queue.len() >= OTP_MAX_PER_15M_PER_IP {
            let wait = ip_queue
                .front()
                .map(|oldest| {
                    ip_window
                        .saturating_sub(now.saturating_duration_since(*oldest))
                        .as_secs()
                        .max(1) as i64
                })
                .unwrap_or(OTP_RESEND_COOLDOWN_SECS);
            return Err(AppError::RateLimited {
                message: format!(
                    "تعداد درخواست‌های ارسال کد بیش از حد مجاز است. لطفاً {wait} ثانیه دیگر تلاش کنید."
                ),
                retry_after_seconds: wait,
            });
        }

        // 2. Per-phone 120s cooldown & 1-hour ceiling
        let phone_queue = guard.phone_hits.entry(phone_e164.to_string()).or_default();
        while phone_queue
            .front()
            .is_some_and(|t| now.saturating_duration_since(*t) >= phone_window)
        {
            phone_queue.pop_front();
        }
        if let Some(last) = phone_queue.back() {
            let elapsed = now.saturating_duration_since(*last);
            if elapsed < cooldown {
                let remaining = cooldown.saturating_sub(elapsed).as_secs().max(1) as i64;
                return Err(AppError::RateLimited {
                    message: format!(
                        "برای دریافت مجدد کد تایید لطفاً {remaining} ثانیه صبر کنید."
                    ),
                    retry_after_seconds: remaining,
                });
            }
        }
        if phone_queue.len() >= OTP_MAX_PER_HOUR_PER_PHONE {
            let wait = phone_queue
                .front()
                .map(|oldest| {
                    phone_window
                        .saturating_sub(now.saturating_duration_since(*oldest))
                        .as_secs()
                        .max(1) as i64
                })
                .unwrap_or(OTP_RESEND_COOLDOWN_SECS);
            return Err(AppError::RateLimited {
                message: "سقف ارسال کد برای این شماره در ساعت گذشته پر شده است. لطفاً بعداً تلاش کنید."
                    .to_string(),
                retry_after_seconds: wait,
            });
        }

        // Record accepted request in both buckets
        guard
            .phone_hits
            .entry(phone_e164.to_string())
            .or_default()
            .push_back(now);
        guard
            .ip_hits
            .entry(client_ip.to_string())
            .or_default()
            .push_back(now);

        Ok(())
    }
}

pub fn generate_refresh_token() -> String {
    let mut rng = rand::rngs::OsRng;
    let mut bytes = [0u8; 32];
    rng.fill(&mut bytes);
    hex::encode(bytes)
}

pub fn issue_access_token(user_id: Uuid, role: &str, secret: &str) -> Result<String, AppError> {
    let now = Utc::now();
    let claims = JwtClaims {
        sub: user_id.to_string(),
        role: role.to_string(),
        iat: now.timestamp(),
        exp: (now + Duration::seconds(ACCESS_TOKEN_TTL_SECS)).timestamp(),
    };
    encode(
        &Header::default(),
        &claims,
        &EncodingKey::from_secret(secret.as_bytes()),
    )
    .map_err(|e| AppError::Internal(Box::new(e)))
}

pub fn verify_access_token(token: &str, secret: &str) -> Result<JwtClaims, AppError> {
    let validation = Validation::default();
    decode::<JwtClaims>(
        token,
        &DecodingKey::from_secret(secret.as_bytes()),
        &validation,
    )
    .map(|data| data.claims)
    .map_err(|_| AppError::Unauthorized("Invalid or expired access token".to_string()))
}

/// Normalize Iranian phone numbers (0912..., 912..., +98912...) to strict E.164 (+989xxxxxxxxx).
pub fn normalize_ir_phone(raw: &str) -> Result<String, AppError> {
    let digits: String = raw
        .chars()
        .map(|c| match c {
            '۰'..='۹' => char::from_u32(('0' as u32) + (c as u32 - '۰' as u32)).unwrap_or(c),
            '٠'..='٩' => char::from_u32(('0' as u32) + (c as u32 - '٠' as u32)).unwrap_or(c),
            other => other,
        })
        .filter(|c| c.is_ascii_digit())
        .collect();

    let normalized = if digits.len() == 11 && digits.starts_with("09") {
        format!("+98{}", &digits[1..])
    } else if digits.len() == 10 && digits.starts_with('9') {
        format!("+98{digits}")
    } else if digits.len() == 12 && digits.starts_with("989") {
        format!("+{digits}")
    } else if digits.len() == 14 && digits.starts_with("00989") {
        format!("+{}", &digits[2..])
    } else {
        return Err(AppError::Validation(
            "Invalid Iranian mobile number format (expected 09xxxxxxxxx)".to_string(),
        ));
    };

    Ok(normalized)
}

/// Swappable SMS provider trait — swap MockSmsProvider for Kavenegar/Melipayamak later.
pub trait SmsProvider: Send + Sync {
    fn send_otp(&self, phone_e164: &str, code: &str);
}

pub struct MockSmsProvider;

impl SmsProvider for MockSmsProvider {
    fn send_otp(&self, phone_e164: &str, _code: &str) {
        tracing::info!(phone = %phone_e164, "MockSmsProvider dispatched dev OTP");
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_normalize_ir_phone() {
        assert_eq!(normalize_ir_phone("09123456789").unwrap(), "+989123456789");
        assert_eq!(normalize_ir_phone("+98 912-345-6789").unwrap(), "+989123456789");
        assert_eq!(normalize_ir_phone("۰۹۱۲۳۴۵۶۷۸۹").unwrap(), "+989123456789");
        assert!(normalize_ir_phone("12345").is_err());
    }

    #[test]
    fn test_password_hash_and_verify() {
        let hash = hash_password("OrixoStrong#2026").unwrap();
        assert!(verify_password("OrixoStrong#2026", &hash));
        assert!(!verify_password("WrongPassword", &hash));
    }

    #[test]
    fn test_generate_otp_is_5_digits() {
        for _ in 0..50 {
            let code = generate_otp_code();
            assert_eq!(code.len(), OTP_CODE_LEN);
            assert!(code.chars().all(|c| c.is_ascii_digit()));
        }
    }

    #[test]
    fn test_otp_rate_limiter_enforces_2_min_cooldown_and_ip_cap() {
        let limiter = OtpRateLimiter::new();
        let t0 = Instant::now();

        // First request succeeds
        assert!(limiter.check_and_record_at("+989121112233", "1.2.3.4", t0).is_ok());

        // Immediate retry within 120s must fail with RateLimited
        let err = limiter
            .check_and_record_at("+989121112233", "1.2.3.4", t0 + StdDuration::from_secs(30))
            .unwrap_err();
        match err {
            AppError::RateLimited {
                retry_after_seconds,
                ..
            } => assert!((89..=90).contains(&retry_after_seconds)),
            other => panic!("expected RateLimited, got {other:?}"),
        }

        // After 120 seconds, retry succeeds
        assert!(
            limiter
                .check_and_record_at("+989121112233", "1.2.3.4", t0 + StdDuration::from_secs(121))
                .is_ok()
        );

        // Phone rotation from same IP hits 15-min IP cap (10 total)
        for i in 0..8 {
            let phone = format!("+9891200000{i:02}");
            assert!(
                limiter
                    .check_and_record_at(&phone, "1.2.3.4", t0 + StdDuration::from_secs(130 + i))
                    .is_ok()
            );
        }
        assert!(matches!(
            limiter.check_and_record_at("+989129999999", "1.2.3.4", t0 + StdDuration::from_secs(150)),
            Err(AppError::RateLimited { .. })
        ));
    }

    #[test]
    fn test_jwt_roundtrip() {
        let secret = "super_secure_test_jwt_secret_at_least_32_bytes_long";
        let uid = Uuid::new_v4();
        let token = issue_access_token(uid, "athlete", secret).unwrap();
        let claims = verify_access_token(&token, secret).unwrap();
        assert_eq!(claims.sub, uid.to_string());
        assert_eq!(claims.role, "athlete");
        assert!(verify_access_token(&token, "wrong_secret_that_is_also_32_bytes_long").is_err());
    }
}
