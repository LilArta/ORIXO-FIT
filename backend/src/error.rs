use axum::{
    Json,
    http::StatusCode,
    response::{IntoResponse, Response},
};
use serde_json::json;
use thiserror::Error;

#[derive(Debug, Error)]
pub enum AppError {
    #[error("validation error: {0}")]
    Validation(String),

    #[error("unauthorized: {0}")]
    Unauthorized(String),

    #[allow(dead_code)]
    #[error("forbidden: {0}")]
    Forbidden(String),

    #[error("not found: {0}")]
    NotFound(String),

    #[error("conflict: {0}")]
    Conflict(String),

    #[error("too many requests: {0}")]
    TooManyRequests(String),

    #[error("rate limited: {message}")]
    RateLimited {
        message: String,
        retry_after_seconds: i64,
    },

    #[error("internal server error")]
    Internal(#[source] anyhow_like::BoxError),
}

pub mod anyhow_like {
    pub type BoxError = Box<dyn std::error::Error + Send + Sync>;
}

impl From<sqlx::Error> for AppError {
    fn from(err: sqlx::Error) -> Self {
        if let sqlx::Error::Database(db_err) = &err
            && db_err.code().as_deref() == Some("23505")
        {
            return Self::Conflict("Resource already exists".to_string());
        }
        tracing::error!(error = ?err, "database operation failed");
        Self::Internal(Box::new(err))
    }
}

impl IntoResponse for AppError {
    fn into_response(self) -> Response {
        match self {
            Self::RateLimited {
                message,
                retry_after_seconds,
            } => {
                let mut resp = (
                    StatusCode::TOO_MANY_REQUESTS,
                    Json(json!({
                        "error": {
                            "code": "RATE_LIMITED",
                            "message": message,
                            "retry_after_seconds": retry_after_seconds
                        }
                    })),
                )
                    .into_response();
                if let Ok(val) = axum::http::HeaderValue::from_str(&retry_after_seconds.to_string()) {
                    resp.headers_mut().insert(axum::http::header::RETRY_AFTER, val);
                }
                resp
            }
            other => {
                let (status, code, message) = match other {
                    Self::Validation(msg) => (StatusCode::BAD_REQUEST, "VALIDATION_ERROR", msg),
                    Self::Unauthorized(msg) => (StatusCode::UNAUTHORIZED, "UNAUTHORIZED", msg),
                    Self::Forbidden(msg) => (StatusCode::FORBIDDEN, "FORBIDDEN", msg),
                    Self::NotFound(msg) => (StatusCode::NOT_FOUND, "NOT_FOUND", msg),
                    Self::Conflict(msg) => (StatusCode::CONFLICT, "CONFLICT", msg),
                    Self::TooManyRequests(msg) => {
                        (StatusCode::TOO_MANY_REQUESTS, "RATE_LIMITED", msg)
                    }
                    Self::Internal(_) => (
                        StatusCode::INTERNAL_SERVER_ERROR,
                        "INTERNAL_ERROR",
                        "An unexpected error occurred".to_string(),
                    ),
                    Self::RateLimited { .. } => unreachable!(),
                };

                (
                    status,
                    Json(json!({
                        "error": {
                            "code": code,
                            "message": message
                        }
                    })),
                )
                    .into_response()
            }
        }
    }
}
