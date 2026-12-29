# ORIXO-FIT

Bilingual (**FA** RTL / **EN** LTR) fitness ecosystem combining **684 offline-cached 3D exercises** (`cihataykas/talktofit-3d-exercises`, MIT), **Solo Leveling Home Quests with zero-cost on-device Camera AI**, and a **Coach Panel with Nutrition Plans & Monthly Leaderboards**.

## Stack
- **Client (`apps/orixo_app`)**: Flutter (Web PWA, Android APK/AAB, iOS IPA), GoRouter, EN/FA `AppLocalizations`, **Theme 4: Tactile Carbon 3D** + Calorie smoked olive-lime caustic background, LTR-locked icons (`OrixoIcon`).
- **Backend (`backend/`)**: Rust (`Axum 0.8`, `SQLx`, `PostgreSQL 16`, `Redis 7`, `Argon2id`, JWT + rotating Refresh Tokens).
- **Engineering Skills (`.agents/skills/` & `AGENTS.md`)**: 16 official & domain skills governing UI/UX, Flutter architecture, PostgreSQL, Rust, Security, and 3D/Camera AI.

## Phase 0 Included Features
- First-launch bilingual **Language Picker (`FA` / `EN`)** changeable anytime.
- Full-bleed Volt-Lime **Pre-Login Story Carousel (`Next → Next → Login`)** with gender rig selection (`Male` / `Female`) and silent background pre-caching.
- **Dual-Mode Authentication**:
  - `FA`: Iranian mobile number + cryptographically random 6-digit Mock OTP with top auto-fill banner (swappable `SmsProvider` trait ready for Kavenegar/Melipayamak).
  - `EN`: `Username` + `Email` + `Password` (`Argon2id`).
- **Athlete Profile Setup**: Height, Weight + live BMI, capability toggles (e.g. Burpees / standard push-ups — no forced bans!), and joint sensitivities for 1-tap safe exercise swapping.
- **System Awakening** gender-filtered 3D cache screen + **Dashboard Shell** with live 1-tap Joint-Aware Swap.

## Deploy to `lozh-vps` (HTTPS + iPhone PWA)
Run from your local machine (where `ssh lozh-vps` and `~/Downloads` are available):

```bash
chmod +x deploy/deploy_to_lozh_vps.sh
ORIXO_DOMAIN=your-domain.com ./deploy/deploy_to_lozh_vps.sh
```

This script safely backs up your existing Lozhbox project into your local `~/Downloads/`, builds the Flutter Web PWA, and launches PostgreSQL + Redis + Rust Axum + Caddy (automatic HTTPS) on `lozh-vps`.

## Third-Party Licenses
- 3D exercise catalog & motion framework: `cihataykas/talktofit-3d-exercises` (MIT License) — see `backend/data/TALKTOFIT_MIT_LICENSE.txt` and `backend/data/GYM3D_MIT_LICENSE.txt`.
