---
name: orixo-3d-offline-camera
description: Domain engineering skill for ORIXO-FIT covering TalktoFit 3D exercise integration (684 male/female exercises, MIT license), gender-filtered offline asset caching, zero-cost on-device Camera AI Pose Estimation (ML Kit / MediaPipe), full-ROM rep counting state machines, and BMI/weight-aware Solo Leveling exercise regression trees. Use whenever working on 3D exercises, offline caching, onboarding asset downloads, camera pose detection, or Solo Leveling quests.
---

# ORIXO-FIT: 3D Assets, Offline Caching, Camera AI & BMI-Aware Quests

## 1. TalktoFit 3D Exercise Integration (`cihataykas/talktofit-3d-exercises`)
- **License**: MIT License. Commercial use permitted. Always include `gym3d-LICENSE.txt` attribution in the app's Open Source Licenses screen and never use the TalktoFit name or logo.
- **Asset Structure & Per-Gender Filtering**:
  - `data/catalog.json` (~423 KB): metadata for 684 exercises (`id`, `name`, `muscles: [{name, share}]`, `mistakes: [{id, label, region}]`, `frames`, `fps`, `set`).
  - `data/skins/{male|female}.jpg` (~0.7 MB each).
  - `data/rigs/body-*-{male|female}.{bin,json}` (~7.0–7.4 MB per gender).
  - `data/clips/{exercise-id}-{male|female}.bin` (~160 KB per clip; ~104–108 MB for all 684 of one gender).
  - `data/equipment/*` (~65.5 MB total; only download equipment pieces referenced by a cached clip's header unless the user opts into the full offline pack).
- **Mandatory Gender-Filtered Offline Strategy**:
  1. **Never download both genders.** Ask for `gender` (`male` | `female`), `height_cm`, `weight_kg`, and `fitness_level` in Onboarding right after Auth, BEFORE the "System Awakening" asset loading bar.
  2. **Stage 1 (Onboarding Loading Bar — ~12–16 MB)**: Download `catalog.json` + selected gender's `skin` + selected gender's `rigs` + the user's starter Solo Leveling & core bodyweight clips (~25–30 clips).
  3. **Stage 2 (Auto-Cache on Plan Sync)**: Whenever a workout plan is created or synced from a coach, silently cache all clips + required equipment files for that plan into local storage so gym sessions work 100% offline.
  4. **Stage 3 (Optional Full Offline Pack)**: In Settings, offer a one-tap "Download All 684 Exercises (Selected Gender)" with progress bar, pause/resume, and clear cache option.
- **Unified Flutter Player Widget (`OrixoExercise3DPlayer`)**:
  - Must expose: `exerciseId`, `gender`, `speed`, `selectedMuscleIndex`, `activeMistakeId`, `showCorrectForm`, `isOfflineCached`.
  - Web uses the Three.js player; Android/iOS use either the bundled WebView/Three.js bridge (Phase 1) upgradable to the native OpenGL ES 3 AAR / RealityKit Swift Package via `PlatformView`.

## 2. Zero-Cost On-Device Camera AI Pose Estimation
- **Zero Server / Zero API Cost**: Never send camera frames to a backend API or train custom cloud models.
  - **Android & iOS**: `google_mlkit_pose_detection` (bundled on-device model, 33 landmarks, Apache-2.0 / free).
  - **Web**: `@mediapipe/tasks-vision` PoseLandmarker (WASM/WebGL in browser).
- **Full-ROM Rep Counting State Machine**:
  - Compute smoothed joint angles (exponential moving average / 3-frame median filter to remove jitter).
  - Require landmark visibility/confidence `>= 0.65` before evaluating a frame.
  - Every exercise implements a deterministic 3-state machine: `IDLE/START` → `ACTIVE_DEPTH` → `COMPLETED (+1 rep)`.
  - Enforce form checks alongside depth (e.g., Push-up requires elbow `< 90°` at bottom, `> 160°` at top, AND shoulder-hip-ankle angle `160°–195°`).
  - Provide bilingual TTS voice cues (Persian & English) so users do not need to look at the screen mid-rep.
  - Always offer a Manual Fallback mode, while tagging camera-verified sets as `verification_source = 'camera_ai'` for higher XP / trust weight.

## 3. Capability-Driven, Weight-Aware Progression & One-Tap Joint Swap
Never blindly lock out exercises solely based on body weight (e.g., a 130 kg user may comfortably perform burpees!). Instead, combine **user capability prompts** with **smart joint-aware swapping**:
- **Onboarding Capability Prompts (Editable Anytime in Settings)**:
  - Collect `height_cm`, `weight_kg` (BMI), and optional `joint_sensitivities` (`wrist`, `elbow_arm`, `shoulder`, `knee`, `ankle`, `lower_back`).
  - Ask explicit opt-in/opt-out capability toggles rather than hard bans:
    - *"Can you comfortably perform light jumping/explosive moves (e.g., Burpees, Jumping Jacks)?"* → Keep enabled if Yes; suggest low-impact alternatives if No.
    - *"Can you do 5+ standard floor push-ups?"* → Start at standard `push-up` if Yes; start at `incline-push-up` or `bodyweight-knee-push-ups` if No.
- **One-Tap Reason-Based Exercise Swap ("Can't Do This → Swap")**:
  - Every suggested exercise (in both Solo Leveling Home Quests and Solo Gym Mode) MUST display a **Swap** action.
  - Tapping Swap opens a fast 1-tap reason sheet:
    - `wrist_pain` (درد مچ دست)
    - `shoulder_arm_pain` (درد شانه / بازو / آرنج)
    - `knee_ankle_pain` (درد زانو / مچ پا)
    - `lower_back_pain` (درد کمر)
    - `too_hard` (خیلی سخته / سطح پایین‌تر بده)
    - `no_equipment` (وسیله/دستگاهش نیست)
  - Engine immediately selects an alternative from `catalog.json` targeting the **same primary muscle (`share == 1.0`)** while excluding exercises stressing the reported joint, and offers *"Remember this joint limit for future suggestions?"*.
- **Skill Tree Regressions & Progressions** (using verified `talktofit-3d-exercises` IDs):
  - **Push Track**: Tier 1 `incline-push-up` → Tier 2 `bodyweight-knee-push-ups` → Tier 3 `push-up` → Tier 4 `wide-push-up` / `decline-push-up` / `diamond-push-ups`.
  - **Legs Track**: Tier 1 `bodyweight-box-squat` & `wall-sit` → Tier 2 `bodyweight-squat` & `bodyweight-reverse-lunge` → Tier 3 `forward-lunge` & `bulgarian-split-squat` → Tier 4 `pistol-squat`.
  - **Core Track**: Tier 1 `hand-plank` & `crunches` → Tier 2 `front-plank-on-elbows` & `sit-up` → Tier 3 `rkc-plank` & `lying-straight-leg-raise` / `bicycle-crunches`.
  - **Conditioning / Full-Body Track**: Low-impact (`bodyweight-squat-to-stand`, `wall-sit`) ↔ Standard/Explosive (`burpee`, `jumping-jack`, `jump-squats`) based on user's capability toggle.
  - **Pull Track (if bar available)**: Tier 1 `scapular-pull-up` / `foot-assisted-pull-up` → Tier 2 `chin-ups` → Tier 3 `pull-ups` → Tier 4 `wide-grip-pull-up` / `l-sit-pull-up`.
- Unlock the next tier automatically once the user hits target verified reps/duration consistently across consecutive quest days.
