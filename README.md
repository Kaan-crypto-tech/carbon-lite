# CarbonLite

CarbonLite is a scientifically grounded personal carbon footprint tracking and recommendation application. It helps users understand the greenhouse gas emissions associated with their everyday consumption, identify practical opportunities to reduce them, and track changes over time.

**Project status:** Documentation baseline prepared and reconciled in the supplied package; repository verification and fresh implementation pending. The features described below are planned, not verified working functionality. CarbonLite also includes a separately authorized scientific research component intended for TÜBİTAK 2204-D.

## Product scope

The initial public release targets Android, supports Turkish and English, and covers seven consumption categories:

- Food
- Transport
- Energy
- Water
- Waste
- Clothing
- Digital usage

Development begins with an end-to-end food and transport prototype. The remaining categories are added progressively. The research release may use a narrower, explicitly defined scope and may precede public launch. Partial category coverage must not be represented as a complete personal footprint.

### Planned user experience

- Email and Google authentication, a conditional onboarding survey, and optional personal environmental goals.
- Hybrid footprint assessment: an initial estimate from consumption habits, refined through daily records and historical information, with overlapping estimates reconciled rather than counted twice.
- Quick category-specific logging, favorites, reusable routines, configurable reminders, offline access to cached history, and supported queued activity writes.
- Daily, weekly, monthly and annual analytics, category breakdowns, comparable historical and external benchmarks where supported, and clearly labeled uncertainty and data completeness.
- Up to three suitable daily recommendations, with practical actions, explanations, scientifically supported potential savings and separate preference/adoption feedback.
- A modern, accessible interface with a forest-green, off-white and dark-gray visual direction, light/dark/system themes, an original mascot, and optional sourced educational interludes during onboarding.

The intended audience is aged 13 and older, subject to applicable age-appropriate safeguards and permissions. Recommendations must not encourage restrictive eating, unsafe behavior or guilt-based engagement. Achievement badges are within the approved requirements; a marketplace, points economy and reward currency are outside scope. AI chat, bill OCR, automatic screen-time integration, regional water-stress indicators and on-device ML evaluation are deferred. iOS and a consumer-facing web application are not part of the initial release.

## Scientific approach

CarbonLite estimates greenhouse gas emissions in kilograms of carbon dioxide equivalent (kg CO₂e) using traceable, versioned scientific factors and documented activity quantities, units, boundaries and allocation methods. IPCC AR6 GWP100 is the reference characterization standard. Prefer suitable Turkish evidence where available and document justified international fallbacks.

The scientific calculation engine is independent of the user interface and machine learning. It distinguishes measured, user-reported, estimated and missing information; avoids double counting; and keeps hypothetical avoided emissions separate from actual estimated footprints. Unsupported values are not invented. Numerical emission factors, defaults and calculation methods require appropriate validation before production use.

See [METHODOLOGY.md](docs/METHODOLOGY.md) for the approved accounting approach and evidence requirements.

## Machine learning

Three independently evaluated ML tasks are planned:

1. Estimating missing consumption quantities.
2. Ranking scientifically valid recommendation candidates using predicted adoption likelihood and approved contextual criteria, including carbon savings, feasibility and cost.
3. Forecasting consumption over 7-day and 30-day horizons.

The product must function using scientific defaults, historical information and rule-based recommendations before trained models are available. Compare simple baselines with suitable Random Forest and Gradient Boosting candidates. Training uses appropriately licensed external data and separately authorized user data; synthetic data supports development and testing, not evidence of real-world model performance. Deploy only models that pass predefined evaluation and approval gates. Maintain explanations, fallback behavior, versioning and rollback.

See [ML-PLAN.md](docs/ML-PLAN.md). Datasets, trained models and validated performance are not yet established.

## Research component

CarbonLite is intended to support a TÜBİTAK 2204-D scientific study. The current planning protocol proposes an individually randomized two-arm comparison of personalized versus general environmental recommendations among participants aged 15–18, with an eight-week intervention and matched baseline/endline measurements. This is a planning design, not an approved or completed experiment.

Research participation is voluntary and separate from ordinary application use, shared ML training and optional telemetry. The restricted researcher panel uses pseudonymous records and authorized exports. Applicable institutional, ethical, school, parental and participant permissions must be in place before relevant recruitment or real participant data collection. The final protocol, sample-size justification, scientific validation, pilot criteria and official competition calendar require verification. Keep study versions fixed and report limitations and results transparently.

See [RESEARCH.md](docs/RESEARCH.md) for the study design, approval gates and unresolved decisions.

## Target technology stack

| Component | Technology / approach |
|---|---|
| Mobile application | Flutter and Dart (Android first) |
| State management | Riverpod |
| Restricted researcher panel | Flutter Web |
| Backend | Python and FastAPI, modular monolith |
| Persistence and authentication | Supabase PostgreSQL and Supabase Auth |
| Calculation and recommendation logic | Independently testable Python domain modules |
| Machine learning | Python, scikit-learn-compatible candidates; server-side inference, separate training |
| Background work | PostgreSQL-backed durable jobs and a lightweight worker when needed |
| Deployment | Docker for backend deployment; managed hosting provider pending |
| Version control and CI | Git, GitHub and GitHub Actions |
| Testing | Pytest, Flutter Test, static analysis, integration and security tests |

The backend is authoritative for application data, authorization and scientific calculations. Use HTTPS, least privilege, appropriate PostgreSQL access policies, privileged MFA, separated environments and consent-aware research and training workflows. Avoid unnecessary infrastructure complexity. Exact dependency versions, hosting provider and environment setup commands must be verified during foundation work.

## Planned repository layout

```text
carbonlite/
  apps/
    mobile/
    research_panel/
  backend/
  supabase/
    migrations/
    tests/
  ml/
  data/
  docs/
  scripts/
  .github/
    workflows/
  README.md
  CLAUDE.md
  .env.example
  .gitignore
```

This is the target structure, not a claim that the directories already exist. Create components only when required by the approved phase. Never commit credentials, personal or participant data, restricted datasets or sensitive exports.

## Development roadmap

| Stage | Objective |
|---|---|
| Phase 0 | Fresh foundation: reconcile documentation, verify environment, establish repository, authentication, database and testing foundations. |
| Phase 1 | Working food and transport prototype, including onboarding, logging, scientific calculations and home screen. |
| Phase 2 | Research-ready release: approved study features, recommendations, researcher panel, original mascot, validation and authorized feasibility pilot. |
| Research execution | Approved baseline, intervention, endline, analysis and reporting; isolate the study release from ongoing product development. |
| Phase 3 | Expand categories in order: energy, water, waste, clothing, digital usage. |
| Phase 4 | Complete approved product functionality and refine UX, accessibility, security and performance. |
| Phase 5 | Closed beta, verification, defect resolution and approved Google Play release. |
| Phase 6 | Post-release maintenance and prioritized improvements. |
| Parallel ML track | Dataset preparation, experiments, evaluation and gated integration alongside product development. |

Research execution and further product development may overlap when the study release is isolated. Only models required by the approved research protocol may block that research release. Dates and estimates must reflect verified deadlines, team capacity and scientific/ethical prerequisites.

See [ROADMAP.md](docs/ROADMAP.md) for task dependencies and phase acceptance gates.

## Project documentation

Use the relevant document for each task; do not duplicate its detailed rules in this overview.

| Document | Responsibility |
|---|---|
| [CLAUDE.md](CLAUDE.md) | Coding-agent instructions, permissions and workflow |
| [REQUIREMENTS.md](docs/REQUIREMENTS.md) | Authoritative product requirements and stable requirement IDs |
| [PROJECT_HANDOVER.md](docs/PROJECT_HANDOVER.md) | Current project state, blockers and next approved work |
| [RESEARCH.md](docs/RESEARCH.md) | Research protocol, ethics and study constraints |
| [METHODOLOGY.md](docs/METHODOLOGY.md) | Scientific accounting methods and factor governance |
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | System boundaries, technology choices and infrastructure |
| [DATABASE.md](docs/DATABASE.md) | Persistence, data integrity, privacy and access policies |
| [API.md](docs/API.md) | API conventions, contracts and synchronization |
| [ML-PLAN.md](docs/ML-PLAN.md) | Model tasks, data, validation and activation |
| [DESIGN.md](docs/DESIGN.md) | Visual identity, interaction and accessibility |
| [ROADMAP.md](docs/ROADMAP.md) | Delivery sequence, dependencies and quality gates |

Where documents conflict, identify the discrepancy and obtain owner approval rather than silently changing requirements. The supplied baseline has undergone a documentation reconciliation; verify the committed copies, phase scope and requirement-level acceptance evidence before implementation. The mascot's final design and external dataset selection remain separate pending work.

## Development and collaboration

Claude is the designated coding agent. ChatGPT supports planning, research, architectural design and technical review. The project owner approves task scope, major decisions and phase transitions. GitHub provides repository hosting, version control, CI and Issues/Projects tracking; GitHub Copilot is not part of the development workflow.

Start from a fresh implementation aligned with the approved documentation. Preserve existing user-owned files and archive any legacy code separately; do not reuse historical test results as proof of the new implementation.

Work in bounded vertical slices covering the relevant database, backend, frontend and tests. For each task, inspect the repository, propose a plan with requirement IDs and acceptance criteria, obtain approval, implement, execute relevant checks and report actual results. Use task-specific branches, pull requests and review before merging. Follow CLAUDE.md for permission boundaries, and do not automatically deploy or advance phases.

## Getting started

Tool setup, local services and project checks are described in [SETUP.md](docs/SETUP.md). The repository currently contains the API foundation (accounts, preferences, consent records and account deletion) and an Android app shell with sign-up, sign-in, profile and settings. A shared calculation core with synthetic tests exists, but no emission factors are approved, so footprint features are not implemented yet; the Home, Log, Analytics and Tips tabs are placeholders without numbers. Historical Flutter/Android toolchain checks do not establish that CarbonLite itself builds or runs, and may not apply to the current machine.

Before implementation, confirm the current repository state and documentation revisions, inspect the actual operating system and available tools, resolve relevant contradictions and approve the first scoped foundation task. Use synthetic fixtures for development and testing. Do not collect real research data or create paid infrastructure without the required approvals.
