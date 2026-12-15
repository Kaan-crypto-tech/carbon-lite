# CarbonLite — Development Roadmap

**Version:** 1.0 | **Date:** 2026-12-14 | **Location:** `docs/ROADMAP.md`

**Status:** Owner-approved development direction and twenty decisions; task estimates, implementation and release gates remain to be verified. This is not a progress report or authorization to recruit research participants.

## 1. Purpose and document authority

Deliver a scientifically credible, usable personal carbon-footprint application through small, independently testable increments. Prioritize a valid TÜBİTAK 2204-D research release before completing the wider public product. A competition deadline must never override scientific validity, permissions, participant protection or security.

Read the relevant sections of `REQUIREMENTS.md` before planning any feature. Use `METHODOLOGY.md` for accounting, `RESEARCH.md` for study design and permissions, `ARCHITECTURE.md` for system boundaries, `DATABASE.md` and `API.md` for persistence and contracts, `ML-PLAN.md` for model development and `DESIGN.md` for user experience. Root `CLAUDE.md` governs the coding agent's workflow. `PROJECT_HANDOVER.md` records actual project state. This roadmap determines delivery order, not new scientific rules or product requirements. Reference actual requirement IDs and applicable decision IDs in plans, tests and progress reports. Raise contradictions before implementation; do not silently reinterpret the approved specifications.

## 2. Development strategy (ROAD-001–005)

- Start a fresh implementation from the current approved documentation. The previously generated Phase 0 code is not the implementation baseline. Archive it separately if available; do not delete it or overwrite existing repositories without explicit authorization. Inspect the workspace first and preserve documentation and user-owned files. No old implementation or test result counts as verification of the new project.
- Claude is the coding agent. ChatGPT supports planning, research, architecture and technical review; the owner approves scope and major decisions. GitHub is the repository, CI and task-tracking platform. GitHub Copilot has no assigned role and is not required. Remove obsolete Copilot-specific instructions and references in a separate documentation reconciliation task, after owner approval.
- Use vertical slices: implement the relevant schema, domain logic, API, Flutter interface and tests together for each user-facing feature. Shared foundation work precedes slices where necessary. Keep the modular monolith and approved technology stack; avoid speculative infrastructure.
- Prepare datasets and run ML experiments in parallel with core development where capacity and permissions allow. Never make optional ML a dependency of the basic calculation engine.
- Treat verified external deadlines as fixed constraints; use acceptance criteria and capacity-based estimates for other work. Estimates are planning aids, not promises. Do not begin every feature concurrently.

## 3. Delivery overview

| Phase | Main deliverable | Exit milestone |
|---|---|---|
| P0 | Fresh foundation | Secure, reproducible, tested development skeleton |
| P1 | Food and transport prototype | Working end-to-end logging and scientifically validated estimates |
| P2 | Research-ready release and authorized feasibility pilot | Protocol-specific features, permissions, validation and progression decision |
| R | Approved study execution | Frozen intervention, documented study and reproducible analysis |
| P3 | Remaining categories | Energy, water, waste, clothing, digital consumption |
| M | Parallel ML track | Independently validated models, manually promoted when appropriate |
| P4 | Full product refinement | Approved public scope, accessibility, reliability and deployment readiness |
| P5 | Closed beta and Google Play release | Approved beta exit and release checklist |
| P6 | Post-release maintenance | Controlled, evidence-driven updates |

P0 precedes P1; P1 precedes P2. The study R starts only after P2 gates and protocol approvals. P3 and product refinement may continue on a separate development line during R, but may not affect the study deployment. M may begin during P0/P1 and deliver model-specific increments at any later stage once validated. If the approved research protocol requires a particular model, that model becomes a P2 dependency. P4/P5 depend on the approved product scope, not on completing every conceivable feature or all optional models. Use P0–P6, R (Study) and M (parallel ML) for roadmap tasks; the specialist documents and SRS use their corresponding Phase 0–6, Study and ML labels. Priority P0–P3 in the SRS is distinct from roadmap task phase IDs.

## 4. Phase 0 — Fresh foundation

**Goal:** Establish a clean, secure development environment and a minimal walking skeleton. No real participant data.

Suggested task sequence:

| Task | Deliverable and verification |
|---|---|
| P0-01 | Audit and reconcile documentation, including Claude instructions, obsolete tool references and handover; verify repository state and archive legacy code separately if present. |
| P0-02 | Verify local Git, Python, Flutter/Dart, Android tooling and selected Supabase workflow; record actual versions, reproducible setup commands and outstanding blockers. |
| P0-03 | Initialize the approved monorepo layout, dependency management, environment templates, ignore rules, local/test separation and CI. Never commit credentials or raw datasets. |
| P0-04 | Build minimal FastAPI health/readiness endpoints, configuration, error handling and test scaffolding; define versioned API contracts. |
| P0-05 | Add initial PostgreSQL migrations, Supabase authentication integration, profile and independent consent foundations, least privilege and relevant RLS/access tests. |
| P0-06 | Build Flutter application shell, authentication, profile/settings and design tokens; connect a minimal authenticated flow through the backend. |
| P0-07 | Establish scientific factor and calculation test scaffolding, synthetic fixtures, documentation conventions and end-to-end smoke tests. |

**Exit gate:** a fresh checkout can be configured and started using documented commands; migrations apply in a disposable environment; authentication and authorized profile flow work on a supported Android device/emulator; unauthorized and cross-account requests fail; CI passes; secrets remain outside source control. Record any checks not executed. The owner approves P1 before proceeding. The former Phase 0 package's reported test count is historical and must not be reused as evidence.

## 5. Phase 1 — First working prototype (ROAD-006)

**Required scope:** user accounts, basic onboarding questionnaire, food and transport logging, scientific carbon calculation and home screen. Implement only the supporting features necessary to make this flow coherent. Advanced analytics, complete seven-category onboarding and fully developed ML are not prerequisites.

Build a shared deterministic calculation engine with versioned, approved emission factors, explicit units, provenance, reliability and supported uncertainty. Source validation and methodological review precede scientific activation. Use Turkey-relevant sources where appropriate and justified alternatives per `METHODOLOGY.md`. Unknown values are not zero; never invent factors or use an LLM to supply missing scientific data.

| Task | Vertical slice |
|---|---|
| P1-01 | Basic category-aware onboarding, progress/resume and profile validation. |
| P1-02 | Food catalog, quantities/units and logging; validate food-specific calculations, portion conversions and edits. |
| P1-03 | Transport modes, distance and consumption inputs; validate applicable well-to-wheel methods and assumptions. |
| P1-04 | Daily summaries and home dashboard; show category breakdown, coverage, provenance and incomplete estimates. |
| P1-05 | Logging history, corrections and deletion; test recalculation, duplicate prevention and timezone boundaries. |
| P1-06 | Basic integration, device usability, scientific regression and negative-path tests. |

Build the minimum shared calculation primitives before dependent slices, rather than implementing all seven categories at once. Provide scientific defaults and simple user-editable estimates where authorized; distinguish user-reported quantities from system estimates. Complete applicable offline queue/reconciliation capabilities according to the requirements and phase scope, before any deployment that depends on them.

**Exit gate:** a user can sign in, complete the basic questionnaire, record a food and a transport activity, see traceable estimates on the home screen, correct a record and obtain a consistent recalculated result. Validate against independent hand-calculated examples and actual factor sources. Test missing data, units, double counting, access isolation and common failure conditions. A working demo alone does not establish scientific correctness.

## 6. Phase 2 — Research-ready release (ROAD-007–010)

### 6.1 Scope and prerequisites

Food and transport are mandatory in the research release. Add other categories only if the final protocol, scientific readiness, development capacity and verified calendar support them. Freeze the matched measurement scope before enrollment. Do not present partial category coverage as a complete personal footprint.

`RESEARCH.md` currently describes a two-arm individually randomized comparison of personalized versus general recommendations, with an eight-week intervention, baseline and endline. It remains a planning draft. Exact measurement windows, sample-size justification, approvals, pilot progression thresholds, recruitment dates and competition deadline are unresolved. The primary research does not intrinsically require ML; only models explicitly required by the approved protocol are mandatory. Do not redesign the study to fit a model that happens to be available.

### 6.2 Implementation work

| Task | Deliverable |
|---|---|
| P2-01 | Resolve study scope, outcomes, analysis plan, inclusion criteria, recruitment feasibility, permission workflow and calendar with the research advisor. |
| P2-02 | Implement scientifically supported general and personalized rule-based recommendations, eligibility constraints and feedback states; distinguish estimated scenario savings from recorded footprint. |
| P2-03 | Implement approved study enrollment, independent consent records, baseline completion checks, server-side assignment, matched measurement periods and intervention delivery. |
| P2-04 | Implement pseudonymous research data pipeline, assigned-study access, researcher MFA, audit trails, withdrawal handling and authorized exports/data dictionary. |
| P2-05 | Build the restricted Flutter Web researcher panel with only the approved study information and export operations. |
| P2-06 | Complete study-facing UI, original mascot and basic animations; ensure identical onboarding, educational exposure, reminders and feedback burden across arms except for the approved intervention. |
| P2-07 | If required, integrate independently validated ML models under the approved model-version freeze. Verify generic-arm isolation and fallback behavior. |
| P2-08 | Validate calculations, consent, research data completeness, randomization, security, exports, recovery and end-to-end study flow with synthetic records. |
| P2-09 | Obtain applicable institutional, ethical, school, parental and participant permissions/assent as appropriate; conduct an authorized limited feasibility pilot using prespecified criteria. |
| P2-10 | Review pilot findings, correct issues, retest, approve the protocol and lock the release manifest before main-study enrollment. |

The sequence is dependency-based: permission planning starts early, and applicable approvals must be obtained before any real-person pilot or recruitment activity that requires them. No real participant data may be collected during synthetic testing. Research participation must be voluntary and independent of shared ML training or optional telemetry consent. Age-appropriate recommendations must avoid shaming, restrictive eating or nutritional harm.

### 6.3 Research release gate

- Approved protocol and statistical analysis plan; verified competition and school calendar; justified recruitment and sample size or explicitly scoped feasibility design.
- Applicable approvals, appropriate participant information, consent/assent, withdrawal and data retention processes in place before the relevant participant activity.
- Scientific calculations and intervention content independently reviewed; matched category scope and provenance tested.
- Access controls, researcher MFA, pseudonymization, study isolation, consent filtering, export integrity and backup/restore tested.
- Authorized pilot completed and prospectively defined progression criteria satisfied, or documented amendment and repeat pilot approved. Pilot data remain separate unless prospectively authorized otherwise.
- Release manifest records code revision, app/backend versions, schema, factor/methodology versions, questionnaire, recommendation rules/content, ML artifacts if applicable and analysis-plan version.
- Owner and appropriate research authorities approve the transition. No premature recruitment or collection to meet a deadline.

## 7. Research execution and product isolation (ROAD-016)

Pin the study release and its scientific and intervention configuration. Continue product work on a separate development line and use isolated environments/access policies so product deployments cannot alter participant experiences or study data. Protect the research branch/tag and maintain a reproducible release manifest. The exact environment topology is an architecture decision to resolve before deployment.

During the study, log operational issues and protocol deviations without exposing participant identities. Security, safety or critical correctness issues may require an urgent fix, pause or amendment; document the reason, affected versions/participants and impact on analysis, obtain required approvals and retest. Do not change recommendation algorithms in response to interim outcomes. Do not apply routine product updates to the study automatically.

Follow the approved baseline, intervention and endline windows. Preserve authorized data, perform the prespecified analysis, report missingness and limitations, and prepare a reproducible research submission. Report null or inconclusive findings without selective reporting. Do not claim effectiveness merely because an application works or a pilot was completed.

## 8. Research calendar and capacity planning (ROAD-005)

Work backwards from the verified official submission deadline, not an assumed competition calendar. Reserve time for analysis, report writing, review and submission; then the approved eight-week intervention, measurement windows, pilot, permissions, validation and implementation. Where endline falls within the intervention, do not count it twice. Account for school holidays, exam periods, recruitment and approval delays.

| Scheduling input | Status before scheduling |
|---|---|
| Official TÜBİTAK deadline and submission requirements | Verify current official source; not yet established here |
| School and advisor availability | Confirm |
| Required permissions and review lead times | Confirm with responsible authorities |
| Study baseline/intervention/endline | Eight-week intervention in planning draft; exact other windows pending |
| Pilot duration and progression criteria | Prespecify and approve |
| Analysis, writing and contingency time | Estimate and reserve |
| Weekly team capacity and development durations | Measure and estimate after task breakdown |

At P0 planning, the team records available hours per week and estimates each approved task as a range, with dependencies and confidence. Reassess at phase reviews using actual throughput. If the schedule cannot accommodate a valid study, reduce optional product scope, consider an approved feasibility-focused study, or revise the submission plan with the advisor. Do not shorten measurement periods, bypass permissions or alter outcomes retrospectively merely to meet the deadline.

## 9. Phase 3 — Remaining category expansion (ROAD-017)

Implement categories in the approved order: **Energy → Water → Waste → Clothing → Digital consumption.** Earlier research inclusion of an additional category is allowed only under ROAD-007 and the approved protocol; account for it in this backlog rather than duplicating work.

For each category, follow the same vertical-slice pattern: verify approved scope and factors; implement required data schema and API; add category-specific logging and validation; implement deterministic calculations with provenance; connect history, summaries, recommendations and analysis as required; add integration and regression tests; obtain owner approval before advancing. Preserve the established accounting boundaries, including food production versus waste disposal, device energy versus household electricity, and separate scenario savings. Refer to the relevant methodology decisions rather than inventing new accounting rules.

**Exit gate:** all categories required by the approved product scope have working, validated end-to-end flows with known limitations, reliable aggregation and tested cross-category double-counting safeguards. Optional detail features remain in the prioritized backlog until approved.

## 10. Parallel ML track (ROAD-004, ROAD-008)

Use `ML-PLAN.md` as authority. Keep consumption-quantity estimation, recommendation ranking and 7/30-day forecasting separately evaluated and versioned. The scientific calculation engine remains deterministic; ML does not generate emission factors.

| Milestone | Gate |
|---|---|
| M-01 Dataset inventory | Verified sources, permissions, target/feature fit, provenance, units, representativeness and privacy. Create `DATASETS.md` when this work is approved; raw data stay outside Git. |
| M-02 Data preparation | Reproducible transformations, authorized training sets, user/time-aware splits, no leakage; synthetic data only for development/testing. |
| M-03 Baselines and experiments | Compare simple statistical baselines, Random Forest and Gradient Boosting as appropriate; use the simplest adequate model. |
| M-04 Independent evaluation | Prespecified model-specific data sufficiency, quality, performance and reliability gates; use the approved metrics and relevant population checks. |
| M-05 Integration | Versioned artifacts, server-side inference, tested fallback, explanation, monitoring and rollback; manual promotion approval. |
| M-06 Maintenance | Retrain on sufficient new data or performance degradation; validate independently before promotion; never silently update the study model. |

External datasets are candidates, not approved training data. Confirm licensing and allowed model use before training or distribution. Where appropriate data are unavailable, continue with scientific defaults, history or rules. Do not use model estimates as observed training targets or assume a lack of feedback is rejection. Do not create artificial success metrics, minimum sample counts or claimed accuracy. ML tasks that the study does not require must not delay research delivery.

## 11. Phase 4 — Product refinement

Complete the approved product scope against the actual committed requirements. Expand onboarding, category-specific forms, repeat/favorite logging, analytics, recommendations, configurable notifications, offline reconciliation and other approved functionality as needed. Refine the original mascot, educational breaks, theme consistency, bilingual Turkish/English content, error/empty states and accessibility using `DESIGN.md`. Character artwork and final asset specifications are separate owner-approved design tasks; do not invent a final mascot during coding. No marketplace, points economy or reward currency is in the approved scope.

Review deployment cost, hosting region/provider, operational limits, backup retention, incident response and security. Run representative load and device tests, recovery exercises and accessibility checks. Resolve release blockers and verify store readiness against current official policy before beta/public submission.

**Exit gate:** approved public scope implemented and tested; scientific, privacy, security, performance and accessibility acceptance evidence recorded; deployable beta build and rollback plan available. Optional models may remain disabled where requirements permit.

## 12. Phase 5 — Closed beta and public release (ROAD-018–019)

Begin with a small authorized test group; expand progressively after reviewing stability, usability, scientific accuracy and feedback. Do not automatically enroll study participants into product beta or use their research data for product experiments. Define beta scope, participant information, support channel, metrics and exit thresholds before launch. Track issues by severity, reproducibility, affected version and resolution. Prioritize scientific errors, privacy/security failures and data loss above cosmetic defects.

Before Google Play publication:

- Confirm approved public scope and phase acceptance criteria; no unresolved critical/security/scientific blockers.
- Verify release build, signing and secure configuration; perform regression, device, accessibility, scientific, performance and backup/restore checks.
- Confirm privacy notices, data safety disclosures, age-appropriate protections, consent, deletion/withdrawal workflows and applicable store policies. Verify current Google Play account-specific testing and publication requirements; do not assume a fixed tester count or duration.
- Close beta exit criteria, document remaining nonblocking limitations and obtain explicit owner approval for release.
- Prepare store listing, support and incident procedures, monitoring, rollback/compatible migration strategy and release notes.

A separately distributed authorized research build may precede the public release. Public release is not conditional on every future feature or optional ML model being completed. If the approved product scope changes, document and approve the change rather than silently omitting requirements.

## 13. Phase 6 — Post-release development (ROAD-020)

Prioritize updates using user feedback, verified scientific changes, model performance, operational metrics, security issues and defect reports. Maintain versioned factor and model registries; disclose material scientific changes and preserve historical provenance. Do not silently rewrite prior results without the approved recalculation policy. Review privacy, accessibility and cost impacts of new features. Use the same branch, test, review and release process for updates. Keep study versions isolated while research remains active.

## 14. Team responsibilities and Claude workflow (ROAD-011–012)

The owner/project manager maintains priorities, approves task scope and phase transitions, coordinates the team and resolves material decisions. Assign responsibilities for software, scientific methodology, research/ethics, data/ML, design and quality assurance according to skills and availability; one person may hold multiple roles. Confirm named owners and reviewers in GitHub Issues. Appropriate adult/advisor/institutional oversight is required for research involving minors. Claude assists implementation and testing but cannot substitute for scientific review, ethics approval or human release authorization. ChatGPT supports planning and independent technical critique, not the designated coding role.

For each Claude task:

1. Read the relevant `CLAUDE.md`, roadmap phase, requirements and specialist documents; inspect the actual repository and existing tests.
2. Propose a bounded plan listing objective, requirement IDs, dependencies, expected files, migration/API impact, tests, risks and acceptance criteria. Flag unresolved conflicts and out-of-scope changes.
3. Obtain owner approval for the task plan before implementation. Ordinary technical choices inside approved scope do not require separate approval; material scope, architecture, privacy or scientific changes do.
4. Implement the approved vertical slice; run appropriate formatting, linting, tests and manual checks that are available. Do not fabricate test results, citations or data. Do not expose secrets or real participant data to coding tools.
5. Report actual changes, requirement coverage, executed commands/results, unexecuted checks, known issues and remaining tasks. Update relevant documentation when behavior changes with approval.
6. After explicit authorization for remote actions, open a pull request for review; proceed to the next approved task only after the current gate is satisfied. No automatic production deployment or research release.

## 15. GitHub and project tracking (ROAD-013, ROAD-015)

Use a private repository where appropriate, task-specific branches and pull requests into `main`. Suggested branch convention: `feature/<issue>-<short-name>` or `fix/<issue>-<short-name>`. Protect the main branch using available repository controls, require successful relevant CI and a human review before merge. If a small team cannot supply an independent reviewer for a particular change, document the limitation and seek appropriate review for critical changes rather than claim it occurred. Tag approved releases and preserve the research release manifest. Do not commit secrets, raw personal data, research exports or restricted external datasets; apply ignore rules and secret scanning.

Use GitHub Issues and Projects for tasks, priorities, dependencies, owners, estimates, blockers and status. Suggested states: Backlog, Ready, In Progress, Review, Verification, Done, Blocked. Each issue records phase/task ID, actual requirement IDs, scope, acceptance criteria, reviewer and evidence links. At phase end, update the handover with completed work, actual tests, limitations, decisions, blockers and next approved tasks. GitHub Copilot is not part of this workflow.

## 16. Definition of done and quality gates (ROAD-014)

A task is done only when its approved requirements are met, relevant tests pass, required manual validation is performed, critical defects are resolved, and evidence is reviewed. A phase is done only when all mandatory tasks and phase-specific gates are satisfied and the owner approves progression. Mark unavailable checks as pending, not passing. Nonblocking deferred work requires a documented rationale and owner agreement; a mandatory gate cannot be waived by relabeling it.

Use relevant unit, integration, migration/RLS, API contract, Flutter widget/device, scientific regression, end-to-end and security tests. Include cross-account access, privileged MFA, missing versus zero, factor versioning, overlapping records, idempotent sync, consent withdrawal, research isolation, export integrity, worker recovery and database restore when applicable. The architecture records inherited targets of at least 80% backend coverage, cold start below 3 seconds on defined reference Android hardware, normal API p95 below 500 ms under defined load, and capacity for 1,000 registered/50 concurrent active users. Verify these against the committed SRS; specify measurement conditions and report actual results. Coverage does not replace critical-path correctness. Daily automated backups and periodic tested restoration are required for applicable deployment environments; set retention and recovery objectives before deployment. Use structured logs and alerts without sensitive payloads.

Suggested phase review record: phase ID, approved scope, requirement/test evidence, scientific review status, privacy/security checks, manual verification, defects, deferred items, actual dates/effort, next-phase dependencies, owner decision and review date.

## 17. Risks and mitigation

| Risk | Response |
|---|---|
| Competition schedule cannot fit valid study | Verify early; work backwards; cut optional scope or seek approved revised study/submission plan. |
| External dataset unavailable or unsuitable | Use rule-based/scientific fallback; seek verified alternatives; do not invent training data. |
| Factor quality or scope mismatch | Block affected scientific result, document gap, obtain review and use only justified alternatives. |
| Participant recruitment/permission delays | Coordinate with advisor and institution early; do not collect prematurely. |
| Research contamination or app updates | Freeze study versions, isolate product work, document deviations and analyze as approved. |
| AI-generated code errors or scope drift | Small approved tasks, tests, code review, actual evidence, no autonomous release. |
| Limited team capacity | Prioritize critical path, limit concurrent work, estimate ranges from observed throughput. |
| Privacy/security/data loss | Least privilege, independent consents, isolation, tested recovery, incident procedure; pause affected activity when required. |
| Store approval or infrastructure cost | Verify current policy and costs before release, set budget alerts, maintain rollback and contingency. |

## 18. Approved roadmap decision register

| ID | Approved decision |
|---|---|
| ROAD-001 | Research-ready release first; comprehensive product follows. |
| ROAD-002 | Fresh implementation from current documentation. |
| ROAD-003 | Vertical slices across database, backend, frontend and tests. |
| ROAD-004 | Parallel data preparation/ML experiments; integrate validated models. |
| ROAD-005 | Fixed verified external deadlines; other phases governed by acceptance criteria and estimates. |
| ROAD-006 | First prototype: account, basic onboarding, food/transport logging, scientific calculation and home. |
| ROAD-007 | Research release requires food and transport; other categories conditional on protocol and time. |
| ROAD-008 | Only protocol-required ML models mandatory for research. |
| ROAD-009 | Design system from the start; mascot/basic animations before research release. |
| ROAD-010 | Recruitment after protocol, required permissions, scientific/security validation and authorized pilot progression. |
| ROAD-011 | Small tasks; Claude proposes plan, receives approval, implements and tests. |
| ROAD-012 | Allocate responsibility by skills and availability. |
| ROAD-013 | Task branches, pull requests, code review and passing automated checks before main merge. |
| ROAD-014 | Requirements, relevant tests, manual verification and critical defect resolution before phase completion. |
| ROAD-015 | GitHub Issues/Projects; document progress, tests and remaining work after phases. |
| ROAD-016 | Freeze research version; separate product development; document mandatory fixes. |
| ROAD-017 | Energy, water, waste, clothing, digital consumption in that order. |
| ROAD-018 | Start small closed beta and expand gradually; track feedback and defects. |
| ROAD-019 | Publish after approved scope, scientific, security, performance, privacy, accessibility and beta gates. |
| ROAD-020 | Prioritize post-release updates by feedback, science, model performance and defects. |

## 19. Open decisions and immediate next actions

This roadmap records the twenty approved decisions. Phase labels, task IDs, proposed sequencing within phases, issue states and review-record format are planning conventions introduced to make the decisions executable, not additional owner-approved requirements. Exact dates, durations, task owners, verified current toolchain, repository state, hosting, dataset permissions, numeric ML gates, final mascot assets, research approvals and calendar, pilot thresholds and beta criteria remain open. Do not interpret a planning artifact as an implemented feature.

Before P0 implementation: reconcile all core documentation with the fresh-start decision and Claude-only coding role; check the complete committed SRS and requirement traceability; verify reconciled phase labels against the actual repository; establish the final mascot design brief and dataset inventory as separately scoped planning tasks (they need not block foundation work unless the owner explicitly schedules them first); confirm development environment and create the first approved P0 issue. Verify the official research timeline with the advisor early because it controls feasibility. Do not start implementation until the owner approves the first task plan.

**Revision history:** 1.0 — 2026-12-14 — Initial roadmap incorporating ROAD-001–020 and clarified tool responsibilities.

**Revision note (2026-12-14):** synchronized phase terminology and remote Git permission rule; ROAD-001–020 unchanged.
