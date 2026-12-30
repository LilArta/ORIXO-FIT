# ORIXO-FIT — Local Continuity & Project Handoff

This file captures the complete state, locked user decisions, and next steps so a new **local coding session** can continue seamlessly without losing any context from Phase 0.

---

## 1. Current Status (End of Phase 0)
- **Repository**: `https://github.com/LilArta/ORIXO-FIT` (`main` branch)
- **Live Web PWA**: `https://lilarta.github.io/ORIXO-FIT/` (deployed from `gh-pages` branch, tested on iPhone Safari Add-to-Home-Screen)
- **Automated Checks Passing**:
  - Flutter (`apps/orixo_app`): `flutter analyze` → `No issues found!`, `flutter test` → `3/3` passing, `flutter build web --release --base-href="/ORIXO-FIT/"` → green.
  - Rust Backend (`backend`): `cargo test` → `4/4` passing, `cargo clippy --all-targets -- -D warnings` → `0` warnings.
- **16 Modular Skills Installed**: Located in `.agents/skills/` and mapped in `AGENTS.md`. Always consult the relevant skill before editing code.

---

## 2. Locked Product & Design Decisions (Do NOT Regress!)

1. **Language & Entry Flow**:
   - **Persian-only RTL (`fa`)** across the entire UI (English & Language Picker were intentionally removed by user request).
   - Launch flow: `/intro` (3 full-bleed / live-graphic slides with working `بعدی ←` / `→ قبلی` / `شروع کنیم ←` and dots below buttons) → `/auth` (Persian Phone OTP Login) → `/profile-setup` → `/awakening` → `/dashboard`.
2. **Phone Login UX (`/auth` — `apps/orixo_app/lib/ui/features/auth/auth_screen.dart`)**:
   - Starts with an **empty** phone input (never pre-fill `0912...`).
   - Clean static label `شماره موبایل` above the box (never put `(مثلاً ...)` on a floating border).
   - **Distraction-free focused typing mode**: When the phone field receives focus, hide back/header/CTA so ONLY the carbon phone box stays visible above the keyboard (using a single persistent `TextField` with `GlobalKey` so iOS Safari keyboard never flickers). Closing the keyboard returns to the full login view preserving even partial input.
   - **Simulated SMS OTP Banner**: Tapping `دریافت کد تایید` displays a floating SMS banner at the **top** of the screen with a 6-digit code; do **NOT** auto-fill the OTP field so the user types it manually.
3. **Locked Visual System (Theme 4 — Tactile Carbon 3D)**:
   - Background Obsidian: `#070906` + `CalorieRaysBackground` diagonal caustic olive-lime light rays.
   - Primary Accent (Acid Volt Lime): `#C2FF0A` (`#CCFF1A` highlight → `#99DB00` deep).
   - Secondary Accent (Cobalt PR/Rank): `#2563EB`.
   - Tactile Carbon 3D Cards: `#171B14` → `#0D100B` with subtle lime rim highlight.
   - Typography: **Modam Pro Standard** (bundled in `apps/orixo_app/assets/fonts/modam/` — NEVER `FaNum`). Use `OrixoNumerals.smartFormat` so digits stay Latin (`0-9`) in English/numeric tokens (`3D`, `RANK S`, `XP 2,450`, `+3 PR`, `95%`, `09123456789`) and Persian (`۰-۹`) in Persian word contexts (`۱۲ قاشق برنج`).
   - RTL Icon & Arrow Rule: Never mirror non-directional icons (`OrixoIcon` uses `TextDirection.ltr`). Directional arrows use chunky `OrixoArrowIcon` (`strokeWidth: 2.8–3.0`) matching reading flow (`←` forward, `→` back).
4. **Adaptive Fitness & Safety Rules**:
   - **Gender-Filtered Offline 3D Caching** (`cihataykas/talktofit-3d-exercises`, MIT, 684 exercises): Download ONLY the chosen gender (`male` or `female`) rigs/clips (~13–15 MB initial pack for skeleton + catalog + bodyweight quests; lazy-cache gym exercises + equipment on demand; optional full 104 MB single-gender offline pack in Settings).
   - **BMI/Weight-Aware Progression WITHOUT Forced Bans**: Ask capability questions (e.g., whether user can do light jumping movements like Burpees or 5 standard push-ups) so heavier users (e.g., 100–130 kg) aren't unfairly blocked from movements they CAN do, while still offering safe progressions (`Incline Push-Up` → `Knee Push-Up` → `Standard Push-Up` → `Diamond/Decline`).
   - **One-Tap Smart Joint Swap**: Every exercise has a quick swap sheet by reason (wrist, elbow/arm, shoulder, knee/ankle, lower back, too hard, no equipment) replacing with a joint-safe equivalent targeting the same muscle.
5. **Phase Ordering Preference**:
   - **Solo Leveling + On-Device Camera AI (Phase 2)** is intentionally placed **BEFORE Coach Panel (Phase 3)** per user request.
   - **Camera AI must be 100% zero-cost on-device** (Google ML Kit Pose Detection on mobile + MediaPipe Pose Landmarker on web + deterministic full-ROM geometric state machine).
   - **Nutrition (Phase 3)** must support Iranian everyday units (`قاشق برنج`، `کف دست نان`، `قورمه‌سبزی` و ...) alongside international gram/macro units.

---

## 3. Local Development & Automatic GitHub Pages Deployment
- **Live Web PWA Auto-Deploy**: Whenever Flutter changes under `apps/orixo_app/` are pushed to `main` (`git push origin main`), `.github/workflows/deploy-pages.yml` automatically runs `flutter build web --release --base-href="/ORIXO-FIT/"` and publishes `build/web` to the `gh-pages` branch so `https://lilarta.github.io/ORIXO-FIT/` updates automatically (~2 minutes).
- **Local Flutter Preview**: Run `cd apps/orixo_app && flutter pub get && flutter run -d chrome`.
- **Optional Local Backend (Docker)**: `docker-compose.yml` is configured for pure local development (Postgres `127.0.0.1:5432`, Redis `127.0.0.1:6379`, Rust API `127.0.0.1:8080`, no VPS/Caddy dependency). Run `docker compose up -d`.

---

## 4. Immediate Next Milestone: Phase 1 — Solo Gym Mode
1. **684 3D Exercise Library (`cihataykas/talktofit-3d-exercises`)**:
   - Searchable/filterable catalog (muscle group, equipment, Persian + English titles, difficulty/BMI tags) backed by `backend/data/catalog.json` + local SQLite (Drift) offline cache.
   - Interactive 3D exercise player (orbit/rotate, speed control, muscle highlight, **Correct vs. Common Mistake** comparison, gender-filtered offline asset caching).
2. **Full Workout Plan Builder + External Coach Plan Input**:
   - Build custom multi-day splits OR import/enter an outside coach's program.
   - Support all set types: Warm-up, Working, Superset, Drop-set, Failure, RPE/RIR, weight (kg), reps, rest timer per exercise/set.
3. **Offline-First Workout Runner**:
   - Check off sets, show previous best/history, **Plate Calculator** for barbell loading, **One-Tap Smart Joint Swap**.
   - **Smart Rest Timer** (30s/60s/custom) with **Next-Exercise Notification** displaying the upcoming exercise name and deep-linking directly to that exercise's 3D form guide.
4. **Workout History & Body Weight Log** with progress charts.
