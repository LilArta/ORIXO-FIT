mod auth;
mod config;
mod error;
mod models;
mod routes;

use std::{net::SocketAddr, sync::Arc, time::Duration};

use axum::{
    Router,
    http::{HeaderValue, Method},
    routing::{get, patch, post},
};
use sqlx::{PgPool, postgres::PgPoolOptions};
use tower_http::{
    compression::CompressionLayer,
    cors::{AllowOrigin, CorsLayer},
    timeout::TimeoutLayer,
    trace::TraceLayer,
};
use tracing_subscriber::{layer::SubscriberExt, util::SubscriberInitExt};

use crate::{
    auth::{MockSmsProvider, OtpRateLimiter, SmsProvider},
    config::AppConfig,
    models::CatalogExercise,
};

#[derive(Clone)]
pub struct AppState {
    pub pool: PgPool,
    pub config: AppConfig,
    pub catalog: Arc<Vec<CatalogExercise>>,
    pub sms_provider: Arc<dyn SmsProvider>,
    pub otp_limiter: Arc<OtpRateLimiter>,
}

const EMBEDDED_CATALOG_JSON: &str = include_str!("../data/catalog.json");

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    tracing_subscriber::registry()
        .with(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| "orixo_backend=info,tower_http=info".into()),
        )
        .with(tracing_subscriber::fmt::layer())
        .init();

    let config = AppConfig::from_env().map_err(|msg| {
        tracing::error!("{msg}");
        std::io::Error::new(std::io::ErrorKind::InvalidInput, msg)
    })?;

    let catalog: Vec<CatalogExercise> = serde_json::from_str(EMBEDDED_CATALOG_JSON)?;
    tracing::info!(count = catalog.len(), "Loaded TalktoFit MIT 3D exercise catalog");

    let pool = PgPoolOptions::new()
        .max_connections(20)
        .acquire_timeout(Duration::from_secs(5))
        .connect(&config.database_url)
        .await?;

    sqlx::migrate!("./migrations").run(&pool).await?;
    tracing::info!("PostgreSQL migrations applied successfully");

    let state = AppState {
        pool,
        config: config.clone(),
        catalog: Arc::new(catalog),
        sms_provider: Arc::new(MockSmsProvider),
        otp_limiter: Arc::new(OtpRateLimiter::new()),
    };

    let allowed_origins: Vec<HeaderValue> = config
        .allowed_origins
        .iter()
        .filter_map(|o| HeaderValue::from_str(o).ok())
        .collect();

    let cors = CorsLayer::new()
        .allow_origin(AllowOrigin::list(allowed_origins))
        .allow_methods([Method::GET, Method::POST, Method::PATCH, Method::DELETE, Method::OPTIONS])
        .allow_headers([
            axum::http::header::CONTENT_TYPE,
            axum::http::header::AUTHORIZATION,
        ]);

    let app = Router::new()
        .route("/api/v1/health", get(routes::health::health_check))
        // Bilingual Auth routes
        .route("/api/v1/auth/otp/request", post(routes::auth::request_otp))
        .route("/api/v1/auth/otp/verify", post(routes::auth::verify_otp))
        .route("/api/v1/auth/register", post(routes::auth::register_email))
        .route("/api/v1/auth/login", post(routes::auth::login_email))
        .route("/api/v1/auth/refresh", post(routes::auth::refresh_session))
        .route("/api/v1/auth/logout", post(routes::auth::logout))
        // Authenticated Profile & Onboarding routes
        .route(
            "/api/v1/me",
            get(routes::profile::get_me).delete(routes::profile::delete_me),
        )
        .route("/api/v1/me/onboarding", patch(routes::profile::update_onboarding))
        .route("/api/v1/me/language", patch(routes::profile::update_language))
        // 3D Exercise Catalog & Gender-Filtered Pre-Cache Manifest
        .route("/api/v1/exercises", get(routes::exercises::list_exercises))
        .route(
            "/api/v1/exercises/manifest/{gender}",
            get(routes::exercises::get_gender_manifest),
        )
        // Owner Admin Panel RBAC routes (fail-closed AdminUser extractor)
        .route("/api/v1/admin/overview", get(routes::admin::get_overview))
        .route(
            "/api/v1/admin/users",
            get(routes::admin::list_users).post(routes::admin::create_user),
        )
        .route(
            "/api/v1/admin/users/{id}/role",
            patch(routes::admin::update_user_role),
        )
        .route(
            "/api/v1/admin/users/{id}",
            axum::routing::delete(routes::admin::delete_user),
        )
        .layer(CompressionLayer::new())
        .layer(TimeoutLayer::with_status_code(
            axum::http::StatusCode::REQUEST_TIMEOUT,
            Duration::from_secs(15),
        ))
        .layer(TraceLayer::new_for_http())
        .layer(cors)
        .with_state(state);

    let addr: SocketAddr = config.bind_addr.parse()?;
    tracing::info!(%addr, "ORIXO-FIT Rust Axum server listening");

    let listener = tokio::net::TcpListener::bind(addr).await?;
    axum::serve(
        listener,
        app.into_make_service_with_connect_info::<SocketAddr>(),
    )
    .with_graceful_shutdown(shutdown_signal())
    .await?;

    Ok(())
}

async fn shutdown_signal() {
    let _ = tokio::signal::ctrl_c().await;
    tracing::info!("Graceful shutdown signal received");
}
