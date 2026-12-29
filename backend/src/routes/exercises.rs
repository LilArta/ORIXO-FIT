use axum::{
    Json,
    extract::{Path, Query, State},
};
use serde::Deserialize;

use crate::{
    AppState,
    error::AppError,
    models::{CatalogExercise, ExerciseListItem, GenderAssetManifest},
};

#[derive(Debug, Deserialize)]
pub struct ExerciseQuery {
    pub q: Option<String>,
    pub muscle: Option<String>,
    pub bodyweight_only: Option<bool>,
    pub exclude_high_impact: Option<bool>,
    pub limit: Option<usize>,
}

const STARTER_BODYWEIGHT_IDS: &[&str] = &[
    "incline-push-up",
    "bodyweight-knee-push-ups",
    "push-up",
    "wide-push-up",
    "diamond-push-ups",
    "bodyweight-box-squat",
    "bodyweight-squat",
    "bodyweight-squat-to-stand",
    "wall-sit",
    "bodyweight-reverse-lunge",
    "forward-lunge",
    "hand-plank",
    "front-plank-on-elbows",
    "elbow-side-plank",
    "crunches",
    "sit-up",
    "bicycle-crunches",
    "lying-straight-leg-raise",
    "burpee",
    "jumping-jack",
    "pull-ups",
    "chin-ups",
    "parallel-bar-dips",
    "bench-dips",
];

const RIG_PREFIXES: &[&str] = &[
    "body-grip",
    "body-grip-rest",
    "body-overhead",
    "body-palm",
    "body-palm-bend",
    "body-palm-flat",
];

pub fn is_bodyweight_exercise(ex: &CatalogExercise) -> bool {
    let id = ex.id.to_lowercase();
    let gym_terms = [
        "barbell", "dumbbell", "kettlebell", "cable", "machine", "smith", "band", "plate",
        "ez-bar", "trap-bar", "sled", "trx", "suspension",
    ];
    !gym_terms.iter().any(|t| id.contains(t))
}

pub fn is_high_impact_exercise(ex: &CatalogExercise) -> bool {
    let id = ex.id.to_lowercase();
    ["burpee", "jump", "plyo", "hop", "sprint", "box-jump"]
        .iter()
        .any(|t| id.contains(t))
}

pub async fn list_exercises(
    State(state): State<AppState>,
    Query(params): Query<ExerciseQuery>,
) -> Json<Vec<ExerciseListItem>> {
    let q = params.q.as_deref().map(str::to_lowercase);
    let muscle = params.muscle.as_deref().map(str::to_lowercase);
    let bw_only = params.bodyweight_only.unwrap_or(false);
    let no_impact = params.exclude_high_impact.unwrap_or(false);
    let limit = params.limit.unwrap_or(60).min(700);

    let items = state
        .catalog
        .iter()
        .filter(|ex| {
            if let Some(ref query) = q
                && !ex.name.to_lowercase().contains(query)
                && !ex.id.to_lowercase().contains(query)
            {
                return false;
            }
            if let Some(ref m) = muscle
                && !ex
                    .muscles
                    .iter()
                    .any(|em| em.name.to_lowercase().contains(m))
            {
                return false;
            }
            if bw_only && !is_bodyweight_exercise(ex) {
                return false;
            }
            if no_impact && is_high_impact_exercise(ex) {
                return false;
            }
            true
        })
        .take(limit)
        .map(|ex| ExerciseListItem {
            id: ex.id.clone(),
            name_en: ex.name.clone(),
            primary_muscle: ex
                .muscles
                .first()
                .map(|m| m.name.clone())
                .unwrap_or_else(|| "Full Body".to_string()),
            muscles: ex.muscles.clone(),
            mistakes: ex.mistakes.clone(),
            is_bodyweight: is_bodyweight_exercise(ex),
            is_high_impact: is_high_impact_exercise(ex),
            frames: ex.frames,
            fps: ex.fps,
        })
        .collect();

    Json(items)
}

/// Returns the gender-filtered Stage-1 pre-cache manifest (~12-15 MB) so the client
/// NEVER downloads opposite-gender rigs, skins, or clips.
pub async fn get_gender_manifest(
    State(state): State<AppState>,
    Path(gender): Path<String>,
) -> Result<Json<GenderAssetManifest>, AppError> {
    let g = gender.to_lowercase();
    if g != "male" && g != "female" {
        return Err(AppError::Validation(
            "gender path parameter must be 'male' or 'female'".to_string(),
        ));
    }

    let base = state.config.assets_cdn_base.trim_end_matches('/');

    let mut rig_urls = Vec::with_capacity(RIG_PREFIXES.len() * 2);
    for prefix in RIG_PREFIXES {
        rig_urls.push(format!("{base}/rigs/{prefix}-{g}.bin"));
        rig_urls.push(format!("{base}/rigs/{prefix}-{g}.json"));
    }

    let starter_clip_urls: Vec<String> = STARTER_BODYWEIGHT_IDS
        .iter()
        .filter(|id| state.catalog.iter().any(|e| e.id == **id))
        .map(|id| format!("{base}/clips/{id}-{g}.bin"))
        .collect();

    Ok(Json(GenderAssetManifest {
        gender: g.clone(),
        cdn_base: base.to_string(),
        estimated_starter_mb: if g == "male" { 12.1 } else { 12.4 },
        total_exercises: state.catalog.len(),
        catalog_url: format!("{base}/catalog.json"),
        skin_url: format!("{base}/skins/{g}.jpg"),
        rig_urls,
        starter_clip_urls,
    }))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_catalog_loads_684_and_bodyweight_moves() {
        let raw = include_str!("../../data/catalog.json");
        let catalog: Vec<CatalogExercise> = serde_json::from_str(raw).unwrap();
        assert_eq!(catalog.len(), 684);

        let burpee = catalog.iter().find(|e| e.id == "burpee").unwrap();
        assert!(is_bodyweight_exercise(burpee));
        assert!(is_high_impact_exercise(burpee));

        let knee_pushup = catalog
            .iter()
            .find(|e| e.id == "bodyweight-knee-push-ups")
            .unwrap();
        assert!(is_bodyweight_exercise(knee_pushup));
        assert!(!is_high_impact_exercise(knee_pushup));
    }
}
