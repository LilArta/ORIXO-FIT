use axum::{
    Json,
    extract::{Path, State},
};
use serde::{Deserialize, Serialize};
use serde_json::{Value, json};
use uuid::Uuid;

use crate::{
    AppState,
    auth::{AdminUser, normalize_ir_phone},
    error::AppError,
    models::UserProfile,
};

const USER_SELECT_COLUMNS: &str = r#"
    id, role, preferred_language, auth_mode, phone_e164,
    username::text AS username, email::text AS email, display_name,
    gender, height_cm, weight_kg::float8 AS weight_kg, bmi::float8 AS bmi,
    fitness_level, can_do_jumping, can_do_standard_pushups,
    joint_sensitivities, onboarding_completed, hunter_rank, xp, created_at
"#;

#[derive(Debug, Serialize)]
pub struct AdminOverviewStats {
    pub total_users: i64,
    pub onboarded_users: i64,
    pub coaches_count: i64,
    pub admins_count: i64,
}

#[derive(Debug, Deserialize)]
pub struct AdminCreateUserPayload {
    pub phone: String,
    pub display_name: Option<String>,
    #[serde(default = "default_athlete")]
    pub role: String,
    pub gender: Option<String>,
}

fn default_athlete() -> String {
    "athlete".to_string()
}

#[derive(Debug, Deserialize)]
pub struct AdminRolePayload {
    pub role: String,
}

pub async fn get_overview(
    State(state): State<AppState>,
    _admin: AdminUser,
) -> Result<Json<AdminOverviewStats>, AppError> {
    let (total_users, onboarded_users, coaches_count, admins_count): (i64, i64, i64, i64) =
        sqlx::query_as(
            r#"
            SELECT
                COUNT(*),
                COUNT(*) FILTER (WHERE onboarding_completed = TRUE),
                COUNT(*) FILTER (WHERE role = 'coach'),
                COUNT(*) FILTER (WHERE role = 'admin')
            FROM users
            "#,
        )
        .fetch_one(&state.pool)
        .await?;

    Ok(Json(AdminOverviewStats {
        total_users,
        onboarded_users,
        coaches_count,
        admins_count,
    }))
}

pub async fn list_users(
    State(state): State<AppState>,
    _admin: AdminUser,
) -> Result<Json<Vec<UserProfile>>, AppError> {
    let query = format!(
        "SELECT {USER_SELECT_COLUMNS} FROM users ORDER BY created_at DESC LIMIT 200"
    );
    let users: Vec<UserProfile> = sqlx::query_as(&query).fetch_all(&state.pool).await?;
    Ok(Json(users))
}

pub async fn create_user(
    State(state): State<AppState>,
    _admin: AdminUser,
    Json(payload): Json<AdminCreateUserPayload>,
) -> Result<Json<UserProfile>, AppError> {
    let phone_e164 = normalize_ir_phone(&payload.phone)?;
    if !matches!(payload.role.as_str(), "athlete" | "coach" | "admin") {
        return Err(AppError::Validation(
            "role must be athlete, coach, or admin".to_string(),
        ));
    }
    if let Some(g) = payload.gender.as_deref()
        && !matches!(g, "male" | "female")
    {
        return Err(AppError::Validation(
            "gender must be male or female".to_string(),
        ));
    }

    let query = format!(
        r#"
        INSERT INTO users (role, preferred_language, auth_mode, phone_e164, display_name, gender)
        VALUES ($1, 'fa', 'phone_otp', $2, $3, $4)
        RETURNING {USER_SELECT_COLUMNS}
        "#
    );

    let user: UserProfile = sqlx::query_as(&query)
        .bind(&payload.role)
        .bind(&phone_e164)
        .bind(
            payload
                .display_name
                .as_deref()
                .map(str::trim)
                .filter(|s| !s.is_empty()),
        )
        .bind(payload.gender.as_deref())
        .fetch_one(&state.pool)
        .await?;

    Ok(Json(user))
}

pub async fn update_user_role(
    State(state): State<AppState>,
    _admin: AdminUser,
    Path(user_id): Path<Uuid>,
    Json(payload): Json<AdminRolePayload>,
) -> Result<Json<UserProfile>, AppError> {
    if !matches!(payload.role.as_str(), "athlete" | "coach" | "admin") {
        return Err(AppError::Validation(
            "role must be athlete, coach, or admin".to_string(),
        ));
    }

    let query = format!(
        r#"
        UPDATE users
        SET role = $2, updated_at = NOW()
        WHERE id = $1
        RETURNING {USER_SELECT_COLUMNS}
        "#
    );

    let user: UserProfile = sqlx::query_as(&query)
        .bind(user_id)
        .bind(&payload.role)
        .fetch_optional(&state.pool)
        .await?
        .ok_or_else(|| AppError::NotFound("User not found".to_string()))?;

    Ok(Json(user))
}

pub async fn delete_user(
    State(state): State<AppState>,
    _admin: AdminUser,
    Path(user_id): Path<Uuid>,
) -> Result<Json<Value>, AppError> {
    let mut tx = state.pool.begin().await?;

    let phone_opt: Option<Option<String>> =
        sqlx::query_scalar("SELECT phone_e164 FROM users WHERE id = $1")
            .bind(user_id)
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
        .bind(user_id)
        .execute(&mut *tx)
        .await?;

    tx.commit().await?;

    Ok(Json(json!({ "deleted": true, "id": user_id })))
}
