use axum::{Json, extract::State};
use serde_json::{Value, json};

use crate::{
    AppState,
    auth::AuthUser,
    error::AppError,
    models::{LanguageUpdatePayload, OnboardingUpdatePayload, UserProfile},
};

const USER_SELECT_COLUMNS: &str = r#"
    id, role, preferred_language, auth_mode, phone_e164,
    username::text AS username, email::text AS email, display_name,
    gender, height_cm, weight_kg::float8 AS weight_kg, bmi::float8 AS bmi,
    fitness_level, can_do_jumping, can_do_standard_pushups,
    joint_sensitivities, onboarding_completed, hunter_rank, xp, created_at
"#;

pub async fn get_me(
    State(state): State<AppState>,
    auth: AuthUser,
) -> Result<Json<UserProfile>, AppError> {
    let query = format!("SELECT {USER_SELECT_COLUMNS} FROM users WHERE id = $1");
    let user: UserProfile = sqlx::query_as(&query)
        .bind(auth.user_id)
        .fetch_optional(&state.pool)
        .await?
        .ok_or_else(|| AppError::NotFound("User not found".to_string()))?;

    Ok(Json(user))
}

pub async fn update_onboarding(
    State(state): State<AppState>,
    auth: AuthUser,
    Json(payload): Json<OnboardingUpdatePayload>,
) -> Result<Json<UserProfile>, AppError> {
    if !matches!(payload.gender.as_str(), "male" | "female") {
        return Err(AppError::Validation(
            "gender must be 'male' or 'female'".to_string(),
        ));
    }
    if !(100..=250).contains(&payload.height_cm) {
        return Err(AppError::Validation(
            "height_cm must be between 100 and 250".to_string(),
        ));
    }
    if !(25.0..=300.0).contains(&payload.weight_kg) {
        return Err(AppError::Validation(
            "weight_kg must be between 25 and 300".to_string(),
        ));
    }
    if !matches!(
        payload.fitness_level.as_str(),
        "beginner" | "intermediate" | "advanced"
    ) {
        return Err(AppError::Validation(
            "fitness_level must be beginner, intermediate, or advanced".to_string(),
        ));
    }

    let allowed_joints = ["wrist", "elbow_arm", "shoulder", "knee", "ankle", "lower_back"];
    let clean_joints: Vec<String> = payload
        .joint_sensitivities
        .into_iter()
        .filter(|j| allowed_joints.contains(&j.as_str()))
        .collect();

    let mut tx = state.pool.begin().await?;

    let query = format!(
        r#"
        UPDATE users
        SET display_name = COALESCE($2, display_name),
            gender = $3,
            height_cm = $4,
            weight_kg = $5,
            fitness_level = $6,
            can_do_jumping = $7,
            can_do_standard_pushups = $8,
            joint_sensitivities = $9,
            onboarding_completed = TRUE,
            updated_at = NOW()
        WHERE id = $1
        RETURNING {USER_SELECT_COLUMNS}
        "#
    );

    let user: UserProfile = sqlx::query_as(&query)
        .bind(auth.user_id)
        .bind(payload.display_name.as_deref().map(str::trim).filter(|s| !s.is_empty()))
        .bind(&payload.gender)
        .bind(payload.height_cm)
        .bind(payload.weight_kg)
        .bind(&payload.fitness_level)
        .bind(payload.can_do_jumping)
        .bind(payload.can_do_standard_pushups)
        .bind(json!(clean_joints))
        .fetch_one(&mut *tx)
        .await?;

    sqlx::query("INSERT INTO body_metrics (user_id, weight_kg, height_cm) VALUES ($1, $2, $3)")
        .bind(auth.user_id)
        .bind(payload.weight_kg)
        .bind(payload.height_cm)
        .execute(&mut *tx)
        .await?;

    tx.commit().await?;

    Ok(Json(user))
}

pub async fn update_language(
    State(state): State<AppState>,
    auth: AuthUser,
    Json(payload): Json<LanguageUpdatePayload>,
) -> Result<Json<UserProfile>, AppError> {
    if !matches!(payload.language.as_str(), "fa" | "en") {
        return Err(AppError::Validation(
            "language must be 'fa' or 'en'".to_string(),
        ));
    }

    let query = format!(
        r#"
        UPDATE users
        SET preferred_language = $2, updated_at = NOW()
        WHERE id = $1
        RETURNING {USER_SELECT_COLUMNS}
        "#
    );

    let user: UserProfile = sqlx::query_as(&query)
        .bind(auth.user_id)
        .bind(&payload.language)
        .fetch_one(&state.pool)
        .await?;

    Ok(Json(user))
}

/// Permanently deletes the authenticated user's account and associated OTP/session records.
pub async fn delete_me(
    State(state): State<AppState>,
    auth: AuthUser,
) -> Result<Json<Value>, AppError> {
    let mut tx = state.pool.begin().await?;

    let phone_opt: Option<Option<String>> =
        sqlx::query_scalar("SELECT phone_e164 FROM users WHERE id = $1")
            .bind(auth.user_id)
            .fetch_optional(&mut *tx)
            .await?;

    let Some(phone_e164) = phone_opt else {
        return Err(AppError::NotFound("User not found".to_string()));
    };

    if let Some(phone) = phone_e164 {
        sqlx::query("DELETE FROM otp_codes WHERE phone_e164 = $1")
            .bind(phone)
            .execute(&mut *tx)
            .await?;
    }

    sqlx::query("DELETE FROM users WHERE id = $1")
        .bind(auth.user_id)
        .execute(&mut *tx)
        .await?;

    tx.commit().await?;

    Ok(Json(json!({ "deleted": true })))
}
