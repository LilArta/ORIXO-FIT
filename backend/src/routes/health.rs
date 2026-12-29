use axum::{Json, extract::State};
use serde_json::{Value, json};

use crate::AppState;

pub async fn health_check(State(state): State<AppState>) -> Json<Value> {
    let db_ok = sqlx::query_scalar::<_, i32>("SELECT 1")
        .fetch_one(&state.pool)
        .await
        .is_ok();

    Json(json!({
        "service": "orixo-fit-backend",
        "version": env!("CARGO_PKG_VERSION"),
        "status": if db_ok { "ok" } else { "degraded" },
        "database": db_ok,
        "exercises_loaded": state.catalog.len(),
        "mock_otp_enabled": state.config.mock_otp_enabled
    }))
}
