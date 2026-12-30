# ORIXO-FIT (اوریکسوفیت)

Persian-first RTL fitness ecosystem combining **684 offline-cached 3D exercises** (`cihataykas/talktofit-3d-exercises`, MIT), **Solo Leveling Home Quests with zero-cost on-device Camera AI**, and a **Coach Panel with Iranian Nutrition Plans & Monthly Leaderboards**.

- **Live Web PWA**: https://lilarta.github.io/ORIXO-FIT/
- **Engineering Guide & 16 Skills**: [`AGENTS.md`](AGENTS.md) & [`.agents/skills/`](.agents/skills/)
- **Roadmap & Local Handoff**: [`docs/ROADMAP.md`](docs/ROADMAP.md) & [`docs/HANDOFF_STATE.md`](docs/HANDOFF_STATE.md)

## Stack
- **Client (`apps/orixo_app`)**: Flutter (Web PWA, Android APK/AAB, iOS IPA), GoRouter, Persian RTL (`ModamPro` Standard + contextual numerals), **Theme 4: Tactile Carbon 3D** + `CalorieRaysBackground`, LTR-locked icons (`OrixoIcon`) & bold directional arrows (`OrixoArrowIcon`).
- **Backend (`backend/`)**: Rust (`Axum 0.8`, `SQLx`, `PostgreSQL 16`, `Redis 7`, `Argon2id`, JWT + rotating Refresh Tokens).

## Phase 0 Included Features
- Direct Persian RTL launch into a **3-Slide Intro Carousel** (`تمرین هوشمند` → `تغذیه هوشمند ایرانی` → `ارتقای سطح و مأموریت‌ها`).
- **Focused Persian Phone OTP Login**: Empty mobile field, clean `شماره موبایل` label, distraction-free keyboard focus mode, and top simulated SMS OTP banner for manual 6-digit verification.
- **Athlete Profile Setup**: Gender selection, Height/Weight + live BMI, capability toggles (e.g. Burpees / standard push-ups — no forced bans!), and joint sensitivities for 1-tap safe exercise swapping.
- **System Awakening** gender-filtered 3D cache screen + **Dashboard Shell** with live 1-tap Joint-Aware Swap.

## Local Development & Automatic GitHub Pages Deploy
```bash
# 1. Run Flutter Web locally
cd apps/orixo_app
flutter pub get
flutter run -d chrome

# 2. (Optional) Start local PostgreSQL + Redis + Rust API
docker compose up -d
```

Every `git push origin main` that updates `apps/orixo_app/` automatically triggers [`.github/workflows/deploy-pages.yml`](.github/workflows/deploy-pages.yml) to build Flutter Web and publish directly to `gh-pages` (`https://lilarta.github.io/ORIXO-FIT/`).

## Third-Party Licenses
- 3D exercise catalog & motion framework: `cihataykas/talktofit-3d-exercises` (MIT License) — see `backend/data/TALKTOFIT_MIT_LICENSE.txt` and `backend/data/GYM3D_MIT_LICENSE.txt`.
