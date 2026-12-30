use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use serde_json::Value;
use sqlx::FromRow;
use uuid::Uuid;

#[derive(Debug, Clone, Serialize, FromRow)]
pub struct UserProfile {
    pub id: Uuid,
    pub role: String,
    pub preferred_language: String,
    pub auth_mode: String,
    pub phone_e164: Option<String>,
    pub username: Option<String>,
    pub email: Option<String>,
    pub display_name: Option<String>,
    pub gender: Option<String>,
    pub height_cm: Option<i16>,
    pub weight_kg: Option<f64>,
    pub bmi: Option<f64>,
    pub fitness_level: String,
    pub can_do_jumping: bool,
    pub can_do_standard_pushups: bool,
    pub joint_sensitivities: Value,
    pub onboarding_completed: bool,
    pub hunter_rank: String,
    pub xp: i64,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Deserialize)]
pub struct OtpRequestPayload {
    pub phone: String,
    #[serde(default = "default_fa")]
    pub language: String,
}

fn default_fa() -> String {
    "fa".to_string()
}

#[derive(Debug, Serialize)]
pub struct OtpRequestResponse {
    pub phone_e164: String,
    pub expires_in_seconds: i64,
    pub retry_after_seconds: i64,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub dev_otp_preview: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct OtpVerifyPayload {
    pub phone: String,
    pub code: String,
}

#[derive(Debug, Deserialize)]
pub struct RegisterEmailPayload {
    pub username: String,
    pub email: String,
    pub password: String,
    #[serde(default = "default_en")]
    pub language: String,
}

fn default_en() -> String {
    "en".to_string()
}

#[derive(Debug, Deserialize)]
pub struct LoginEmailPayload {
    pub identifier: String, // username or email
    pub password: String,
}

#[derive(Debug, Deserialize)]
pub struct RefreshPayload {
    pub refresh_token: String,
}

#[derive(Debug, Serialize)]
pub struct AuthTokenResponse {
    pub access_token: String,
    pub refresh_token: String,
    pub token_type: &'static str,
    pub expires_in_seconds: i64,
    pub user: UserProfile,
}

#[derive(Debug, Deserialize)]
pub struct OnboardingUpdatePayload {
    pub display_name: Option<String>,
    pub gender: String,
    pub height_cm: i16,
    pub weight_kg: f64,
    pub fitness_level: String,
    pub can_do_jumping: bool,
    pub can_do_standard_pushups: bool,
    #[serde(default)]
    pub joint_sensitivities: Vec<String>,
}

#[derive(Debug, Deserialize)]
pub struct LanguageUpdatePayload {
    pub language: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CatalogMuscle {
    pub name: String,
    pub share: f64,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CatalogMistake {
    pub id: String,
    pub label: String,
    pub region: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CatalogExercise {
    pub id: String,
    pub name: String,
    pub muscles: Vec<CatalogMuscle>,
    pub mistakes: Vec<CatalogMistake>,
    pub frames: u32,
    pub fps: u16,
    pub set: String,
}

#[derive(Debug, Serialize)]
pub struct ExerciseListItem {
    pub id: String,
    pub name_en: String,
    pub primary_muscle: String,
    pub muscles: Vec<CatalogMuscle>,
    pub mistakes: Vec<CatalogMistake>,
    pub is_bodyweight: bool,
    pub is_high_impact: bool,
    pub frames: u32,
    pub fps: u16,
}

#[derive(Debug, Serialize)]
pub struct GenderAssetManifest {
    pub gender: String,
    pub cdn_base: String,
    pub estimated_starter_mb: f64,
    pub total_exercises: usize,
    pub catalog_url: String,
    pub skin_url: String,
    pub rig_urls: Vec<String>,
    pub starter_clip_urls: Vec<String>,
}
