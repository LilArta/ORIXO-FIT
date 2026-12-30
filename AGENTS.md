# ORIXO-FIT — Project Engineering Guide & Skill Matrix

This repository uses modular Agent Skills stored in `.agents/skills/` so both cloud and local coding agents enforce consistent, production-grade standards across every phase of **ORIXO-FIT**.

## Architecture Stack & Permanent Visual Rules
- **Client (`apps/orixo_app`)**: Flutter (Web PWA, Android APK/AAB, iOS IPA), Riverpod, GoRouter, Drift (SQLite offline-first), EN/FA Localization (RTL + Jalali calendar for `fa`, LTR + Gregorian for `en`).
- **Locked Visual Theme (Theme 4 — Tactile Carbon 3D)**: Pitch obsidian `#070906` + Calorie smoked diagonal olive-lime caustic light-ray background, Acid Volt Lime `#C2FF0A` primary accent, sculpted Tactile Carbon 3D cards (`#171B14` → `#0D100B` with soft directional elevation & subtle lime rim highlight).
- **Locked Typography & Contextual Numerals (`ModamPro` Standard)**: Use **Modam Pro Standard** (NEVER `FaNum`!), bundled in `apps/orixo_app/assets/fonts/modam/`. Always keep digits in **Latin (0-9)** when adjacent to English letters or in non-Persian tokens (e.g., `3D`, `360° 3D ENGINE`, `12.1 MB`, `+120 XP`, `1RM`, `684 3D`), and render **Persian numerals (۰-۹)** only in Persian word contexts (e.g., `۶۸۴ حرکت 3D`, `ست ۳ از ۴`, `۳ بعدی`) via `OrixoNumerals.smartFormat`.
- **STRICT RTL ICON & BOLD ARROW RULE**: In Persian (`fa`) RTL mode, **NEVER mirror/flip non-directional icons** (render via `OrixoIcon`, `TextDirection.ltr`, with `bold: true` when next to bold headings/CTAs). For **directional flow arrows** (`Continue/ادامه`, `Next/بعدی`, `Back/قبلی`), always use the chunky vector `OrixoArrowIcon` (`strokeWidth: 2.8–3.0`, matching `ModamPro` ExtraBold weight) which points along the reading flow (`←` forward in Persian RTL, `→` forward in English LTR).
- **Backend (`backend/`)**: Rust (`Axum 0.8`, `Tokio`, `SQLx`, `PostgreSQL`, `Redis`), modular workspace.
- **3D Exercise Engine**: `cihataykas/talktofit-3d-exercises` (MIT License, 684 exercises on male & female rigs, gender-filtered offline caching).
- **Camera AI (Zero-Cost On-Device)**: Google ML Kit Pose Detection (Mobile) & MediaPipe Pose Landmarker (Web) + custom full-ROM geometric state machine.

## Mandatory Skill Activation Matrix (Read Before Editing!)

| Area / Phase | Skills to Load from `.agents/skills/` |
| :--- | :--- |
| **UI / UX, Themes, Design Tokens & Screens (All Phases)** | `ui-ux-pro-max`, `design-system`, `frontend-design` |
| **Flutter Architecture, State & Layout (All Phases)** | `flutter-apply-architecture-best-practices`, `flutter-build-responsive-layout`, `flutter-implement-json-serialization` |
| **Bilingual Localization (FA/EN) & Deep-Link Routing** | `flutter-setup-localization`, `flutter-setup-declarative-routing` |
| **Flutter Tests** | `flutter-add-widget-test` |
| **Rust Backend (Axum / SQLx / Async)** | `rust-skills`, `rust-review` |
| **PostgreSQL Schema, Migrations & Indexes** | `supabase-postgres-best-practices` |
| **Auth (FA Mock-OTP / EN Email), RBAC & Anti-Cheat** | `orixo-security-anticheat`, `insecure-defaults`, `differential-review` |
| **3D Exercises, Gender Offline Cache, Camera AI & BMI Skill Tree** | `orixo-3d-offline-camera` |

## Phase Execution Order
- **Phase 0**: Foundation, Skills, Monorepo (Flutter + Rust + Postgres/Redis), Bilingual Language Picker, Dual Auth (FA Phone Mock-OTP / EN Username+Email+Password), Onboarding (Gender + Height/Weight/BMI + Injuries), Gender-Filtered "System Awakening" Asset Pre-Cache Loading Bar.
- **Phase 1**: Solo Gym Mode (684 3D Exercises with Correct vs Mistake comparison, Full Plan Builder & External Coach Plan Input, All Set Types, Offline Workout Runner, Plate Calculator, Smart Rest Timer + Next-Exercise Deep-Link Notifications, Weight Log).
- **Phase 2**: Solo Leveling Home Quests + Zero-Cost On-Device Camera AI Rep Counter + BMI/Weight-Aware Progression Tree + Hunter Rank System (E → S).
- **Phase 3**: Coach Panel, Profile Codes/QR, Workout & Nutrition Plans (Iranian + International food units), Weekly/Monthly Check-ins, Coach-Assigned Home Quests.
- **Phase 4**: Coach Scoring Engine, Monthly Coach Leaderboard, Athlete Rank Leaderboard & Anti-Cheat Auditing.
- **Phase 5**: Recovery Heatmap, 1RM/Volume Pro Analytics, Video Form-Check, Full Security Audit & Release Builds (Web + APK/AAB + IPA).
