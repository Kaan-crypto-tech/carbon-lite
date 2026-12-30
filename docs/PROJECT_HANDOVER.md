# CarbonLite — Project Handover

**Version:** 2.0 | **As of:** 2026-12-17 | **Audience:** Claude, project owner, contributors and reviewers

**Status:** Core planning documents prepared and reconciled in the supplied package. Repository contents and the installed tools on the current Linux machine were inspected on 2026-12-15 (section 5). Phase 0 is complete and Phase 1 has begun (section 6). Scientific evidence, models and research approval remain unverified. No product feature is claimed complete.

## 1. How to use this handover

This document records current project state and the next steps. It is not a second SRS, architecture or roadmap. Read root README.md and CLAUDE.md; use the authoritative SRS for requirements, ROADMAP.md for phase/task sequencing, and specialist documents for their domains. Read relevant sections, not every document on every task. Flag inconsistencies before implementing, reference actual IDs and preserve established decisions. The owner approves task plans and important decisions. Claude writes code and tests; ChatGPT supports planning/research/review. GitHub provides repository, CI and task tracking. No additional AI coding tool is required.

## 2. Confirmed planning baseline

| Document | Version / status in supplied package | Responsibility |
|---|---|---|
| README.md | Reconciled overview | Product orientation and links |
| CLAUDE.md | 2.0 | Agent workflow, permissions, quality and efficiency |
| REQUIREMENTS.md | 1.2 | 195 original active IDs preserved; 5 design IDs added; 200 active IDs total |
| PROJECT_HANDOVER.md | 2.0 | State and next steps |
| RESEARCH.md | Protocol 0.2 planning draft | Proposed two-arm research, methods, approvals |
| METHODOLOGY.md | 1.0 plus reconciliation note | 45 accounting decisions; actual factors pending |
| ARCHITECTURE.md | 1.1 | 20 architecture decisions, fresh-start and phase alignment |
| DATABASE.md | 1.1 | 15 database decisions; implementation schema proposed |
| API.md | 1.1 | 10 API decisions; proposed contracts and phase registry |
| ML-PLAN.md | 1.0 plus reconciliation note | 15 ML decisions; data/validation pending |
| DESIGN.md | 1.1 | 15 design decisions, aligned UX requirements |
| ROADMAP.md | 1.0 plus reconciliation note | 20 delivery decisions, task/phase gates |

The supplied v1.2 SRS is based on the accessible v1.1 baseline; the older v1.0 requirements and prior handovers are not active sources. Verify repository copies and versions before development. Archive stale documents outside active agent context; do not delete without explicit approval. Obsolete Copilot instructions must not govern the new project. MASCOT.md and DATASETS.md have not yet been created; do not infer their contents.

## 3. Product and technical decisions to preserve

- Android first, Turkish/English, 13+ with appropriate safeguards. All seven categories in the first public release: food, transport, energy, water, waste, clothing, digital usage. First prototype food/transport; research scope may be narrower than the public release.
- Hybrid assessment: conditional onboarding (5–10 minute target), daily logging (1–3 minute target), monthly survey updates, missing-data estimates, routines, favorites, weekly reminder default, limited offline support, reconciliation rather than double counting. Ordinary record edits within seven days; privacy deletion and approved corrections separate.
- Five tabs (Home, Log, Analytics, Recommendations, Profile), modern original friendly environmental style, forest green/off-white/dark gray, system/light/dark themes; annual as well as daily/weekly/monthly analytics, supported Türkiye/global benchmarks and personal history, approved goals and non-monetary badges. Original mascot and optional sourced fun facts every 5–10 answered questions; exact assets pending. No store, points or reward economy.
- Up to three eligible daily recommendations; carbon savings, feasibility and cost, with validated adoption ranking when available; separate preference and adoption feedback; never treat missing feedback as negative. Age-appropriate, no restrictive eating or shaming. Scientific sources and uncertainty shown truthfully.
- IPCC AR6 GWP100; traceable versioned factors, Turkey-first supported sources with justified fallback; preserve boundaries/units/provenance and avoid overlap; measured/reported/estimated/missing distinctions; separate counterfactual savings. MET-032 initial network accounting uses sourced hourly activity factors, with optional measured GB preserved for validated refinement.
- Three independent ML tasks, scientific/history/rule fallback, simple statistical vs Random Forest/Gradient Boosting candidates, licensed external and consented user data, leakage-safe splits, manual activation and rollback. No trained/validated model yet. Research participation is not shared training consent.
- Approved stack: Flutter/Dart/Riverpod, restricted Flutter Web research panel, Python/FastAPI modular monolith, Supabase Auth/PostgreSQL, durable PostgreSQL jobs as needed, server-side ML inference with independent training, versioned REST/OpenAPI typed Dart client and GitHub Actions. Managed cloud/Docker deployment direction; provider and exact versions unselected.
- Privacy/security: manual country/city, no required GPS; independent default-off optional research/training/telemetry, user CSV/JSON/PDF exports, selective/account deletion, HTTPS, server authorization, RLS, researcher/admin MFA, environment separation, daily backups and tested restore. Retention/legal details remain pending. No real participant data in development or test.
- Targets, not achieved metrics: <3 s cold start on defined reference Android device; normal API p95 <500 ms under defined load; 1,000 registered/50 concurrent; ≥80% backend coverage and all identified critical scenarios tested.
- Deferred: AI chat, bill OCR, automatic screen-time integration, regional water stress, evaluation of on-device ML; iOS and consumer web outside initial release.

## 4. Research state

RESEARCH.md v0.2 describes an individually randomized two-arm comparison (personalized vs general recommendations) among ages 15–18, intended eight-week intervention and matched baseline/endline. The general-recommendation arm is the active comparator; no separate no-app arm is required for the current planning design. The approximately 30–60 feasibility range is not an approved sample size or power result. Exact measurement windows, analysis plan, recruitment and pilot progression criteria remain pending. Study-facing UI, onboarding, reminders, educational content and feedback burden must be equivalent across arms except for the approved intervention. Only models explicitly required by the final study protocol must be validated for the research release.

No official competition deadline, institutional/ethical/school permission, required parental or participant consent/assent, final protocol approval, recruitment, real data collection, completed experiment or scientific result is verified. Verify the calendar early with the advisor; the intended eight-week intervention, baseline, pilot and submission preparation cannot be assumed to fit. Do not bypass safeguards or shorten the study after seeing outcomes. Freeze approved research versions and isolate product development. See RESEARCH.md for all precise gates.

## 5. Actual environment and implementation evidence

| Item | Evidence / action |
|---|---|
| Historical school computer | Pardus 25.2 (Debian 13), x86_64, VS Code, ~7.3 GB usable RAM and no swap reported; limited hardware. |
| Historical Flutter tooling | Flutter 3.50.3/Dart 3.14.3, Android Studio, SDK platforms 36/37, build tools 36.0.0, NDK 28.2, Android licenses and Chrome web tooling reported ready. These versions are historical, not prescribed pins. |
| Historical verification | `flutter doctor -v` reportedly had no issues; minimal debug APK reportedly built in 15.6 seconds with warm caches. No physical-device run verified. No current project build is evidenced. |
| Inspected machine (2026-12-15) | Pardus 25 x86_64, 12 threads, 7.3 GB RAM with no swap, about 174 GB free disk. |
| Inspected tools (2026-12-15) | Flutter 3.50.3/Dart 3.14.3 (`flutter doctor -v`: no issues); Android platforms 36/37, build tools 36.0.0, NDK 28.2; Python 3.13.5; Git 2.47.3; Node 26.15.0; Java 21. One emulator image is configured. |
| Tools added in P0-02 (2026-12-15) | Podman 5.4.2 with aardvark-dns, uv 0.13.15, Supabase CLI 3.6.0 and gitleaks 8.30.1. Commands are in SETUP.md. psql and gh are not installed; Ruff will be a pinned project dependency in P0-03. |
| Physical device (2026-12-15) | A blank debug app was built, opened and removed on an Android 16 arm64 phone. Unrestricted builds exhausted memory on this machine; use the limited build script in SETUP.md. The CarbonLite skeleton app was built and installed on the same phone, and the owner confirmed that it opens. |
| Local Supabase (2026-12-15) | A throwaway stack (PostgreSQL 17, Auth, gateway, test mail) started under rootless Podman; a synthetic sign-up succeeded and access tokens were signed with ES256. Podman exposes its ports on all interfaces, so the firewall rule and start script in SETUP.md are mandatory. With the rule loaded, the ports answered on loopback and refused connections on the network addresses. |
| Network (2026-12-15) | HTTPS to several required hosts (including Supabase, pub.dev, ghcr.io, Docker Hub and Google Maven) is re-signed by a network inspection CA. Use the system trust store; never disable certificate verification. |
| Personal machine | Owner also uses Windows; that machine has not been inspected. |
| Legacy source | Earlier Phase 0 code was reported unavailable, with historical backend-only test results. Owner explicitly chose a fresh implementation regardless of recovery. Archive any legacy code separately if found; do not use historical tests as current evidence. |
| Repository | Inspected 2026-12-15 at commit 7994d81: documentation only, with no legacy code in the tree or Git history. METHODOLOGY.md was missing and was added under P0-01. The GitHub repository is public and `main` had no branch protection when checked on 2026-12-15. |
| Backend/infrastructure | As of 2026-12-15: a FastAPI application with token verification, profile, preferences, consent and account deletion endpoints, the shared error format, sanitized logs and a container image; the first migration with row level security, tested with synthetic accounts on local PostgreSQL and Auth. As of 2026-12-16 (P0-06, unmerged): a Flutter app with a generated Dart client (`packages/carbonlite_api`, committed, checked for drift by `scripts/generate_api_client.sh --check`), Riverpod state, go_router navigation, Turkish and English strings, provisional light and dark themes with contrast tests, and Google sign-in, tried on one phone against the local stack. Privileged roles and MFA, API rate limiting and performance are not implemented or measured. No consent text is approved, so no consent can be granted outside tests. The application ID `com.carbonlite.app` is provisional and must be confirmed before publication. Hosted Supabase, hosting, release signing and end-to-end product flows are not verified. |

Prefer lightweight workflows, physical Android device when available, limited parallel builds and OS-specific verified instructions. Avoid copying old paths, Gradle settings or certificates blindly. Do not disable certificate verification. Use synthetic test fixtures only in dev/test.

## 6. Delivery order and status

ROADMAP.md is authoritative; every implementation phase is unverified/not completed. P0-01 workspace inspection and documentation reconciliation were performed on 2026-12-15 and were committed. P0-02 (environment setup) was verified on the Linux machine on 2026-12-15, including a guarded Supabase start with its ports refused on network addresses; setup on Windows was not checked. P0-03 (monorepo and CI) was merged through pull request 1 after its CI checks passed. P0-04 (FastAPI foundation) was merged through pull request 2 after its CI checks passed. P0-05 (database, authentication, profile and consent) was merged through pull request 3 after its CI checks passed. P0-06 (Flutter shell) was merged through pull request 4 after its CI checks passed: the typed API client, localization, theme, five-tab shell, sign-up with age gate and email code, sign-in, profile setup and settings, consents and account deletion are written and pass 52 Flutter tests, `flutter analyze` and formatting on 2026-12-16, and the debug APK builds. On the same day the account flow (sign-up with email code, profile setup, theme, sign-out, sign-in, account deletion) passed on the Android 16 phone against the local API, Auth and test mailbox with a synthetic account. The owner then signed in with Google on the same phone, and the local Auth server recorded the Google identity. P0-07 (scientific test scaffolding and smoke tests) was merged through pull request 5 after its CI checks passed: a shared calculation core in `backend/app/modules/carbon` with exact arithmetic and factor approval rules but no factor values, the 13 synthetic examples of METHODOLOGY.md section 13, and an end-to-end test through the real server process. The owner then approved the Phase 0 exit and the move to Phase 1 by asking for the P1-01 plan, and gave the team's capacity as 7–8 hours per week (ROAD-005).

P1-01 (onboarding survey; REQ-CORE-001, REQ-DATA-001/002/006, REQ-FOOD-002, REQ-TRANS-001, REQ-UX-009, REQ-LOG-003, REQ-CORE-005; DB-005, DES-006) is in progress on branch `feature/p1-01-onboarding-survey`, not committed to `main`. Written: survey v1 content (DESIGN.md section 5.1), the onboarding module and endpoints (API.md revision note P1-01), the migration (DATABASE.md implementation note P1-01), the regenerated Dart client, and the app's required survey with "I don't know", progress, Back, resume from an encrypted device draft and "Update your habits". Status on 2026-12-17: `scripts/check.sh backend mobile secrets database` pass (164 backend tests with the database, 97.8% coverage; 83 Flutter tests, `flutter analyze` and formatting; no leaks). The first database run found two defects that unit tests could not: the migration's answer check used a subquery, which PostgreSQL refuses, and an answer to a hidden question could open the questions that depend on it. Both were fixed, the second in the backend and the app with a shared test case. The phone run passed on 2026-12-28 (see P1-02 below). The survey stores answers only. It calculates no footprint, which waits for sourced food and transport factors (P1-02, P1-03). At 7–8 hours per week, finding and reviewing those sources is the likely bottleneck of Phase 1 and can start in parallel.

P1-02 source review started on 2026-12-21, while no phone was available for the P1-01 test. [FOOD-FACTOR-CANDIDATES.md](evidence/FOOD-FACTOR-CANDIDATES.md) proposes AGRIBALYSE 3.2 factors for the 11 survey food groups. The owner accepted the source and method, including named products inside each group; no factor value is approved yet. Owner decisions of the same day: the app will stay non-commercial, so non-commercial source licenses are acceptable; the first food logging version covers the basic groups by grams or portions, with prepared meals later; and P1-01 is merged only after its phone test.

P1-02 (food logging; REQ-FOOD-001/003, REQ-LOG-002, REQ-ACCOUNT-003, REQ-DATA-006, REQ-CALC-001/007/010, REQ-SCI-005/006/008, REQ-NFR-007; MET-006/007; DB-001/003/006) is written on branch `feature/p1-02-food-logging`, on top of the unmerged P1-01. It covers the catalog of 54 named and 3 unspecified foods, logging by grams or portions, correction, deletion and the Log tab. Status on 2026-12-28: `scripts/check.sh backend mobile secrets database` pass (209 backend tests with the database, 98.4% coverage; 100 Flutter tests, `flutter analyze` and formatting; no leaks). On a Huawei STK-L21 with Android 10 (API 29), `scripts/run_mobile_dev.sh --test` passed against the local API, Auth and test mailbox with a synthetic account: sign-up with the emailed code, profile setup, the required survey, theme, sign-out, sign-in, logging a food in grams with "cannot be calculated yet" shown, the whole-day double-counting refusal, opening and correcting the existing entry, and account deletion. This is also the P1-01 phone test. The earlier Android 16 phone is no longer available. Portions, the date picker and deletion of a single entry were tested in widget tests only. No emission factor or portion is approved, so every entry is shown as not yet calculated. REQ-FOOD-004 to 006 and REQ-LOG-006 remain open.

P1-03 source review started on 2026-12-28. [TRANSPORT-FACTOR-CANDIDATES.md](evidence/TRANSPORT-FACTOR-CANDIDATES.md) proposes the official ETKB electricity factor and UK DESNZ 2026 proxies for fuels, buses, taxis, motorcycles, ferries and flights, and finds no usable factor for metro, tram, electric train or dolmuş. The owner accepted the sources and methods the same day, with UK proxies for buses, taxis, motorcycles and ferries shown with a limitation note, and electric cars uncomputable until a charging efficiency is sourced. No factor value is approved yet.

P1-03 (trip logging; REQ-TRANS-002 to 005, REQ-TRANS-007 logging only, REQ-CALC-001/007/010, REQ-SCI-005/008, REQ-ACCOUNT-003, REQ-NFR-007; MET-011 to 013 and 015) is written on branch `feature/p1-03-transport-logging`, on top of the unmerged P1-01, P1-02 and the transport source review. Status on 2026-12-28: `scripts/check.sh backend mobile secrets database` pass (241 backend tests with the database, 98.6% coverage; 108 Flutter tests, `flutter analyze` and formatting; no leaks). On the Huawei STK-L21 with Android 10, `scripts/run_mobile_dev.sh --test` passed: the account flow with food logging as before, then a city bus trip (shown as not yet calculated) and a walking trip (shown as no fuel emissions). Car trips, motorcycles and trip corrections were tested in widget and database tests only. No transport factor is approved, so only walking and cycling show a result. Flights and savings against another mode are planned as P1-03b.

P1-04 (daily totals and Home; REQ-CALC-002/006/010, REQ-DATA-006/007, REQ-UX-006, REQ-CORE-005; DES-005, DES-008) is written on branch `feature/p1-04-home`, on top of P1-03. Owner decisions of 2026-12-29: totals are not stored yet (DATABASE.md note P1-04), and days without entries are not estimated from the survey, because its small, medium and large amounts have no sourced gram values. REQ-CALC-004 and REQ-CORE-007 therefore stay open. Status: on 2026-12-29, `scripts/check.sh database` passes (253 backend tests, 99% coverage), as do 117 Flutter tests, `flutter analyze`, lint, formatting and the API contract check. On the Huawei STK-L21 with Android 10, `scripts/run_mobile_dev.sh --test` passed, including a Home total of one walk, one apple and one bus trip shown as partial with two of three entries not calculated. A day with a complete total, shares and sources was seen in widget and database tests only, because no factor is approved.

P1-05 (history, corrections, deletion; REQ-ACCOUNT-003, REQ-PRIV-004 for single entries, REQ-CALC-006/007, REQ-NFR-007; API-003) is written on branch `feature/p1-05-history`, on top of P1-04. Owner decisions of 2026-12-29: offline history (REQ-ACCOUNT-007) moves to a separate task together with the offline queue and stays open, and entries are deleted one at a time. The tests cover recalculation, identical and competing requests at the same moment, paging while entries change, midnight, daylight saving changes and journeys between time zones. Status: on 2026-12-29, `scripts/check.sh database` passes (283 backend tests), as do 127 Flutter tests, `flutter analyze`, lint, formatting and the API contract check. On the Huawei STK-L21 with Android 10, `scripts/run_mobile_dev.sh --test` passed, including the history with its filter and the deletion of an entry there. Read-only entries older than seven days and loading further pages were tested in widget and database tests only, because the phone test cannot create old entries. Recalculating the same entry from two requests at once gave a server error before this task; the new test fails with 500 without the lock and passes with it.

P1-03b (flights and the comparison for walking and cycling; REQ-TRANS-006/007, REQ-CALC-008, REQ-SCI-005/008; MET-013/014) is written on branch `feature/p1-03b-flights`. P1-03 was merged through pull request 7, P1-04 and P1-05 through pull request 8. The cabin classes need four more factor values than the review form holds, so the reviewer gets a short supplement. Yearly flight counts from the survey stay uncomputable, because no distance is known. Status: on 2026-12-30, `scripts/check.sh database` passes (312 backend tests, 99% coverage), as do 135 Flutter tests, `flutter analyze`, lint, formatting and the API contract check. On the Huawei STK-L21 with Android 10, `scripts/run_mobile_dev.sh --test` passed, including a search for two airports and an economy flight from Istanbul to Ankara (381.3 km). The comparison for walking and cycling was tested in widget and database tests only. The tests also found an invented airport in the source list, which is now excluded.

P1-01 and P1-02 were merged through pull request 6 on 2026-12-28. The independent check of the factor values is under way with the form built by `scripts/build_factor_review.py` (branch `chore/factor-review-checklist`).

### Phase 0 exit gate evidence (2026-12-16)

| Exit criterion | Evidence | Not checked |
|---|---|---|
| A fresh checkout is configured and started with documented commands | A new clone passed `scripts/check.sh`, `database` and `image`, started the API with the SETUP.md command (`/ready` answered ok), and built the debug and release APKs. Each build stopped once at the memory limit and finished on the documented re-run. | Windows; a machine without the tools already installed |
| Migrations apply in a disposable environment | `scripts/check.sh database` resets an empty local database and applies every migration, in CI and locally | Hosted Supabase |
| Authentication and the authorized profile flow work on an Android device | Account flow test passed on an Android 16 phone with the code merged in pull request 4; Google sign-in tried by the owner on the same phone | Emulator; other Android versions |
| Unauthorized and cross-account requests fail | Row level security and isolation tests, and the smoke test: no token gives 401, a second account never sees the first, a deleted account's token gives 401 | — |
| CI passes | All five jobs green for pull requests 1–5 | — |
| Secrets stay out of source control | gitleaks finds no leaks; `.env` files are ignored, only the `.env.example` files are tracked | — |

Also verified: the unsigned release APK targets SDK 36 (minimum 24), excludes app data from backups and has no cleartext exception. Android's cleartext rule does not cover Dart's own HTTP client, so the app itself refuses non-HTTPS addresses in release builds; this is covered by unit tests, not by a run of the release build on a device. Team capacity, recorded at the Phase 0 exit for ROADMAP.md section 8 (ROAD-005): 7–8 hours per week. `main` still has no branch protection. The owner approved progression to Phase 1.

| Stage | Next milestone |
|---|---|
| Phase 0 | Confirm package and repository, environment verification, fresh skeleton, secure auth/profile/consent, migrations, CI and minimal device flow |
| Phase 1 | Food/transport onboarding, logging, source-backed scientific engine, home/history and correction flows |
| Phase 2 | Research-required recommendations, panel, mascot, security, permissions, approved pilot and release gate |
| Study | Authorized baseline/intervention/endline and prespecified analysis; frozen study deployment |
| Phase 3 | Energy → water → waste → clothing → digital; may run separately during study |
| Phase 4 | Complete approved product scope, bilingual accessibility, advanced UX, performance and operational readiness |
| Phase 5 | Progressive closed beta and Google Play release after all gates and owner approval |
| Phase 6+ | Evidence-driven maintenance; deferred features only after approval |
| ML | Parallel data inventory, lawful experiments, validation and gated integration; no mandatory activation of optional models |

No approved delivery dates, effort estimates, named task owners, or hosting budget have been established. Assign tasks by capacity and expertise (software, scientific methods, research/ethics, data/ML, design, QA). Track on GitHub Issues/Projects, with requirement IDs, review, tests, actual evidence and blockers. Phase completion requires applicable acceptance tests and approval.

## 7. Outstanding dependencies and when they matter

| Dependency | Resolve before |
|---|---|
| Remote-action permissions, repository visibility and branch protection | CI and pull-request work (P0-03 onward) |
| Official TÜBİTAK calendar and advisor feasibility review | Early planning; before committing to research dates |
| Actual factor sources, licenses, default conversions and independent validation | Activating each scientific calculation, especially food/transport |
| Final study scope, permissions, sample justification, analysis and progression criteria | Applicable recruitment/pilot/collection; no participant data prematurely |
| Exact mascot assets, educational facts, final palette and typography | Implementing approved study-facing UX; owner to approve design separately |
| Dataset inventory and usage licenses, feature/target definitions, split and numeric gates | Real-data training/evaluation/activation as applicable; no need for trained models to scaffold Phase 0 |
| Retention, deletion, age/permission policy and backup windows | Relevant real data processing/deployment |
| Hosting provider, budget, credentials, deployment and recovery testing | Deployment; avoid paid commitments without approval |
| Device reference, load profile, beta gates and store rules | Applicable acceptance checks and publication |

## 8. Immediate next action for Claude (planning only)

Steps 1 to 3 below were carried out on 2026-12-15, and Phase 0 is complete. Hand P1-01 and then P1-02 over for review. Have a second person check the food factors and portions before they are approved. Phase 1 needs approved, sourced food and transport factors before any calculation reaches users.

1. Inspect current Git status, workspace tree and actual document versions. Confirm the reconciled package is present under root README.md/CLAUDE.md and docs/. List stale/conflicting copies and propose safe archiving; do not delete or overwrite anything without approval.
2. Check the actual operating system, tool availability and historical assumptions without installing or changing the machine. Identify missing evidence and access needs. Report P0-01 findings, exact blockers and whether documentation placement is complete.
3. Propose a bounded P0-02 environment verification plan, with relevant requirement IDs, intended commands, acceptance checks and permissions. Stop for owner approval before restricted actions or implementation. Do not write the full app, apply database migrations, collect data, create paid resources, commit/push or deploy.

The owner may schedule the separate mascot and dataset planning tasks before coding. Neither requires reopening settled product decisions. Follow the owner-approved order. Keep future reports evidence-based, in Turkish for the owner and English for repository documentation. Update this handover after actual state changes rather than duplicating long specifications.
