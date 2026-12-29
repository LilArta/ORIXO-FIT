use std::env;

#[derive(Clone, Debug)]
pub struct AppConfig {
    pub bind_addr: String,
    pub database_url: String,
    pub jwt_secret: String,
    pub allowed_origins: Vec<String>,
    pub mock_otp_enabled: bool,
    pub assets_cdn_base: String,
}

impl AppConfig {
    /// Fail-fast configuration loader (never uses insecure fallback secrets).
    pub fn from_env() -> Result<Self, String> {
        let _ = dotenvy::dotenv();

        let bind_addr = env::var("BIND_ADDR").unwrap_or_else(|_| "0.0.0.0:8080".to_string());

        let database_url = env::var("DATABASE_URL")
            .map_err(|_| "DATABASE_URL must be set in environment".to_string())?;

        let jwt_secret = env::var("JWT_SECRET")
            .map_err(|_| "JWT_SECRET must be set (minimum 32 bytes)".to_string())?;

        if jwt_secret.len() < 32 {
            return Err("JWT_SECRET must be at least 32 characters long".to_string());
        }

        let allowed_origins = env::var("ALLOWED_ORIGINS")
            .unwrap_or_else(|_| "http://localhost:3000,http://localhost:8080".to_string())
            .split(',')
            .map(|s| s.trim().to_string())
            .filter(|s| !s.is_empty())
            .collect();

        // Explicit opt-in only; defaults to false (fail-closed in production)
        let mock_otp_enabled = env::var("MOCK_OTP_ENABLED")
            .map(|v| matches!(v.to_lowercase().as_str(), "true" | "1"))
            .unwrap_or(false);

        let assets_cdn_base = env::var("ASSETS_CDN_BASE").unwrap_or_else(|_| {
            "https://raw.githubusercontent.com/cihataykas/talktofit-3d-exercises/main/data"
                .to_string()
        });

        Ok(Self {
            bind_addr,
            database_url,
            jwt_secret,
            allowed_origins,
            mock_otp_enabled,
            assets_cdn_base,
        })
    }
}
