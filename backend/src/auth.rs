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
pub const OTP_MAX_ATTEMPTS: i16 = 5;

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
    let n: u32 = rng.gen_range(100_000..=999_999);
    format!("{n:06}")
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
