# ORIXO-FIT — Project Engineering Guide & Skill Matrix

This repository uses modular Agent Skills stored in `.agents/skills/` so both cloud and local coding agents enforce consistent, production-grade standards across every phase of **ORIXO-FIT**.

## Architecture Stack & Permanent Visual Rules
- **Client (`apps/orixo_app`)**: Flutter (Web PWA, Android APK/AAB, iOS IPA), Riverpod/ChangeNotifier, GoRouter, Drift (SQLite offline-first), **Persian-only RTL (`fa`)** with Jalali calendar support. App launches directly into the 3-slide Intro Carousel (`/intro`) → Persian Phone OTP Login (`/auth`) with distraction-free focused typing mode & top simulated SMS banner (no language picker / no English UI toggles).
- **Locked Visual Theme (Theme 4 — Tactile Carbon 3D)**: Pitch obsidian `#070906` + Calorie smoked diagonal olive-lime caustic light-ray background, Acid Volt Lime `#C2FF0A` (`#CCFF1A` → `#99DB00`) primary accent, Cobalt secondary accent `#2563EB`, sculpted Tactile Carbon 3D cards (`#171B14` → `#0D100B` with soft directional elevation & subtle lime rim highlight).
- **Locked Typography & Contextual Numerals (`ModamPro` Standard)**: Use **Modam Pro Standard** (NEVER `FaNum`!), bundled in `apps/orixo_app/assets/fonts/modam/`. Always keep digits in **Latin (0-9)** when adjacent to English letters or in non-Persian tokens (e.g., `3D`, `RANK S`, `XP 2,450`, `+3 PR`, `95%`, `14`, `09123456789`, `12.1 MB`, `1RM`, `684 3D`), and render **Persian numerals (۰-۹)** only in Persian word contexts (e.g., `۱۲ قاشق برنج`, `۲ قاشق قورمه‌سبزی`, `۶۸۴ حرکت 3D`, `ست ۳ از ۴`) via `OrixoNumerals.smartFormat`.
- **STRICT RTL ICON & BOLD ARROW RULE**: In Persian (`fa`) RTL mode, **NEVER mirror/flip non-directional icons** (render via `OrixoIcon`, `TextDirection.ltr`, with `bold: true` when next to bold headings/CTAs). For **directional flow arrows** (`بعدی`, `شروع کنیم`, `ادامه`, `قبلی`), always use the chunky vector `OrixoArrowIcon` (`strokeWidth: 2.8–3.0`, matching `ModamPro` ExtraBold weight) which points along the Persian RTL reading flow (`←` forward, `→` back).
- **Backend (`backend/`)**: Rust (`Axum 0.8`, `Tokio`, `SQLx`, `PostgreSQL`, `Redis`), modular workspace.
- **3D Exercise Engine**: `cihataykas/talktofit-3d-exercises` (MIT License, 684 exercises on male & female rigs, gender-filtered offline caching).
- **Camera AI (Zero-Cost On-Device)**: Google ML Kit Pose Detection (Mobile) & MediaPipe Pose Landmarker (Web) + custom full-ROM geometric state machine.

## Mandatory Skill Activation Matrix (Read Before Editing!)

| Area / Phase | Skills to Load from `.agents/skills/` |
| :--- | :--- |
| **UI / UX, Themes, Design Tokens & Screens (All Phases)** | `ui-ux-pro-max`, `design-system`, `frontend-design` |
| **Flutter Architecture, State & Layout (All Phases)** | `flutter-apply-architecture-best-practices`, `flutter-build-responsive-layout`, `flutter-implement-json-serialization` |
| **Localization (FA RTL) & Deep-Link Routing** | `flutter-setup-localization`, `flutter-setup-declarative-routing` |
| **Flutter Tests** | `flutter-add-widget-test` |
| **Rust Backend (Axum / SQLx / Async)** | `rust-skills`, `rust-review` |
| **PostgreSQL Schema, Migrations & Indexes** | `supabase-postgres-best-practices` |
| **Auth (FA Phone OTP), RBAC & Anti-Cheat** | `orixo-security-anticheat`, `insecure-defaults`, `differential-review` |
| **3D Exercises, Gender Offline Cache, Camera AI & BMI Skill Tree** | `orixo-3d-offline-camera` |

## Current Progress & Handoff
> Read [`docs/HANDOFF_STATE.md`](docs/HANDOFF_STATE.md) and [`docs/ROADMAP.md`](docs/ROADMAP.md) before starting a new local chat for complete context, completed Phase 0 deliverables, locked user preferences, and the detailed Phase 1 → Phase 5 roadmap.

## Phase Execution Order
- **Phase 0 (COMPLETED)**: Foundation, 16 Skills, Monorepo (Flutter + Rust + Postgres/Redis), Persian-only 3-slide Intro Carousel (`/intro`), Focused Phone OTP Login with top mock SMS banner (`/auth`), Onboarding (`/profile-setup`: Gender + Height/Weight/BMI + Capability & Injuries), Gender-Filtered "System Awakening" Asset Pre-Cache Loading Bar (`/awakening`), Dashboard Shell (`/dashboard`), Live GitHub Pages PWA (`https://lilarta.github.io/ORIXO-FIT/`).
- **Phase 1 (NEXT)**: Solo Gym Mode (684 3D Exercises with Correct vs Mistake comparison, Full Plan Builder & External Coach Plan Input, All Set Types, Offline Workout Runner, Plate Calculator, Smart Rest Timer + Next-Exercise Deep-Link Notifications, Weight Log).
- **Phase 2**: Solo Leveling Home Quests + Zero-Cost On-Device Camera AI Rep Counter + BMI/Weight-Aware Progression Tree + Hunter Rank System (E → SSS).
- **Phase 3**: Coach Panel, Profile Codes/QR, Workout & Nutrition Plans (Iranian food units like قاشق/کف‌دست + International units), Weekly/Monthly Check-ins, Coach-Assigned Home Quests.
- **Phase 4**: Coach Scoring Engine, Monthly Coach Leaderboard, Athlete Rank Leaderboard & Anti-Cheat Auditing.
- **Phase 5**: Recovery Heatmap, 1RM/Volume Pro Analytics, Video Form-Check, Full Security Audit & Release Builds (Web + APK/AAB + IPA).
