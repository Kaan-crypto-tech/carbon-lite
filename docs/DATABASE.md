# CarbonLite — Database Design

**Version:** 1.1 | **Date:** 2026-12-14 | **Status:** Approved design decisions; proposed implementation schema, not deployed or tested.

## 1. Authority and scope

Use `REQUIREMENTS.md` for product scope, `ARCHITECTURE.md` for service boundaries, `METHODOLOGY.md` for accounting rules and `RESEARCH.md` for study-specific permissions and data definitions. This document defines PostgreSQL persistence and integrity. API payloads belong in `API.md`; ML validation belongs in `ML-PLAN.md`. Implement only tables required by the current approved phase. Do not create an exhaustive schema on day one. Inspect the actual repository and Supabase environment before creating migrations. The table names and column contracts below are proposed technical designs derived from approved decisions, not additional owner-approved requirements.

## 2. Schema organization and access boundaries

| Schema | Responsibility | Access |
|---|---|---|
| `auth` | Supabase-managed users and authentication | Provider-managed; never store passwords in app tables |
| `app` | Profiles, activity records, user-facing results and preferences | Owner-scoped backend access |
| `science` | Sourced factors, defaults, methods and catalogs | Read approved references; restricted curator writes |
| `research` | Study definitions and pseudonymous observations | Assigned-study, MFA-verified authorized operations |
| `private` | Identity mappings, consent records, jobs, deletion and audit metadata | Restricted service roles only |

Do not expose application schemas through the public Data API by default. Use FastAPI for application reads/writes and Supabase Auth directly for authentication (ARC-003). Explicitly restrict schema grants, table privileges, RPC execution and storage policies. Schema separation alone does not provide authorization. No database credentials or service-role secrets in clients. Use distinct database projects/credentials for development, testing and production; isolate research further when required. Synthetic data only in dev/test.

## 3. Shared column and integrity conventions

- `uuid` primary keys for owned records, client-generated UUIDs for offline activities/operations; stable text keys for controlled reference codes where appropriate. `user_id uuid` references `auth.users(id)` or an owner profile with the same ID. Never take ownership from an unverified client field.
- `timestamptz` for creation, update, consent and execution timestamps; UTC storage/serialization. Use `date` for local activity dates and `text` for IANA timezone when required. Date periods are half-open `[start_date, end_date)` with positive duration; preserve event time separately if known. Timezone changes do not silently rebucket historical activity.
- `numeric` for quantities, factors, allocation fractions and kg CO₂e; choose precision/range after testing realistic units, retain precision internally. Reject non-finite numbers and invalid negatives; do not apply a blanket positive constraint to every possible scientific output. `integer` for counts and revisions, `boolean` for flags, `text` with constraints or lookup keys for evolving statuses, `jsonb` for bounded, validated metadata only. Missing numeric values remain NULL, not zero.
- Owned mutable records include `created_at`, `updated_at`, `revision integer` (positive, incremented atomically). Add ownership-consistent composite foreign keys where necessary to prevent cross-user links. Use explicit foreign-key actions: restrict reference/version deletion; cascade disposable owned children only after lifecycle review. Consent and research retention must not depend on accidental account cascades.
- Apply unique constraints for natural identities and deduplication; checks for valid units, period bounds, enum values and fractions. Multi-row invariants require transactional validation, not just CHECK constraints. Keep timestamps, revision checks and write validation consistent across API and worker paths.

## 4. Core account, preferences and onboarding model (Phase 0–4)

Column lists show logical contracts; migration authors should add standard ownership/timestamps as relevant. Optional fields are nullable. Exact questionnaire content belongs in `DESIGN.md`.

| Table | Main columns (in addition to standard fields) | Purpose |
|---|---|---|
| `app.profiles` | `user_id uuid PK/FK`, `language text`, `country_code text`, `city text?`, `timezone text`, minimal age/eligibility fields as approved | Current user profile; no precise GPS or unnecessary birth-date collection |
| `app.household_profiles` | `id uuid PK`, `user_id uuid UNIQUE`, `member_count integer`, approved household attributes | One profile per account, no cross-account family linkage (DB-002) |
| `app.household_overrides` | `household_id uuid FK`, `category text`, `member_count integer?`, `allocation_basis text`, validated exception attributes; UNIQUE(household_id, category) | Category-specific exceptions |
| `app.preferences` | `user_id uuid PK`, reminder enabled/schedule, display settings | User-controlled preferences; not a substitute for legal consent |
| `app.survey_definitions` | `id uuid`, `survey_key text`, `version integer`, `definition jsonb`, `status text`, `published_at timestamptz`, UNIQUE(survey_key, version) | Immutable published question definitions and conditional rules |
| `app.survey_responses` | `id uuid`, `user_id uuid`, `definition_id uuid`, `submitted_at timestamptz`, `status text` | Version-linked onboarding submissions (DB-005); never edited, a newer one supersedes |
| `app.survey_answers` | `response_id uuid`, `user_id uuid`, FK(response_id, user_id), `question_key text`, `item text` ('' if none), `answer jsonb`, `provenance text`, PK(response_id, question_key, item) | Validated answers to versioned questions; unknown differs from zero |
| `app.routines` | `id uuid`, `user_id uuid`, `category text`, `schedule jsonb`, validated activity template, active period | Reusable habits and favorite routes; template is not itself a logged activity |

Keep only minimal eligibility data required by the approved age/permission process. Do not add sensitive profile fields for potential future ML features. Updating a profile does not rewrite past calculation assumptions. Submitted surveys may be superseded by a new response; retention/deletion still applies.

## 5. Canonical consumption model (Phase 1, 3–4)

### 5.1 Shared parent (DB-001, DB-003)

`app.activities`: `id uuid PK`, `user_id uuid FK`, `category text`, `activity_type text`, `local_date date`, `period_start date`, `period_end date`, `occurred_at timestamptz?`, `timezone text?`, `quantity numeric?`, `unit_code text?`, `provenance text`, `quantity_status text`, `scope_key text`, `source_kind text`, `revision integer`, timestamps. The scope describes the actual coverage (e.g. individual trip or household electricity bill), not an arbitrary label supplied by the client. Status distinguishes present, unknown, missing and explicitly confirmed zero; provenance distinguishes measured, reported, approximate, default and validated ML estimate. Reject impossible combinations (e.g. missing with measured positive quantity). A composite or multi-ingredient activity may have no single parent quantity; its details supply the quantities.

One parent record per canonical activity, with category-appropriate detail records. Use one-to-one detail tables keyed by `activity_id uuid PK/FK`; use child rows only for genuinely repeated elements (ingredients or trip legs). Add detail rows and parent in one transaction. Parent/category/detail compatibility enforced server-side and by appropriate database constraints. Do not store the same activity as independent records simply to display it in another category.

| Detail table | Representative additional columns |
|---|---|
| `app.food_details` | meal kind, food/recipe version reference, portion count, portion mass, original input unit, procurement origin/season/packaging when supplied, waste linkage |
| `app.food_ingredients` | `activity_id`, line ID, food reference, quantity, unit, source/default version; ingredient-based OR prepared-meal-factor calculation, not both |
| `app.transport_details` | mode, distance_km, vehicle/fuel type, fuel quantity/unit, efficiency, occupants, electricity_kwh, charging measurement boundary, flight cabin and distance source when relevant |
| `app.energy_details` | carrier, kWh or fuel quantity/unit, meter/bill scope, optional tariff reference, household allocation, generation source, device model or power/duration when relevant |
| `app.water_details` | supply source, liters, flow rate/duration or cycle count, meter scope, hot-water flag, treatment scope and household allocation |
| `app.waste_details` | material, mass/unit or conversion reference, collection/actual treatment route, household allocation, source activity link |
| `app.digital_details` | device reference, activity type, duration, connection type, optional data GB/video quality, session overlap information |
| `app.clothing_details` | item type, quantity, material, new/secondhand, purchase channel, origin, lifetime estimate and disposal/care linkage when relevant |

Use controlled reference codes and typed columns for frequently queried/validated values. Keep optional metadata small and schema-validated; no universal untyped JSON event store. Introduce details only for implemented features. `app.devices` may hold device type/model, acquisition and estimated lifetime dates, shared allocation, source/version of lifetime assumptions; link digital sessions to a device when known. No collection of browsing content, messages or AI prompt contents.

### 5.2 Relationships, revisions and reconciliation

- `app.activity_links(id, user_id, from_activity_id, to_activity_id, link_type)` links food waste, clothing disposal, hot water, device electricity, home EV charging or other canonical events. Enforce ownership, unique links and no accidental self-links. Links are not emissions themselves.
- `app.activity_allocations(id, activity_id, local_date, allocated_quantity, unit_code, allocation_method, assumption_version)` materializes period allocations only when needed; sum of allocated quantities must match the source quantity. Do not add source period totals and daily allocations together.
- `app.activity_revisions(id, activity_id, revision, changed_at, change_kind, necessary_change_data)` retains limited history justified by purpose (DB-003), not unlimited snapshots. Retention and deletion apply. Ordinary edits restricted to the last seven days per REQ-ACCOUNT-003; authorized corrections and privacy deletion are separate flows.
- Match estimated and measured records by owner, scope and period. Replace/reconcile covered estimates rather than append both into totals. Do not infer true zero from missing logs. Preserve original estimates when confirmed/corrected as permitted by retention rules. For overlapping utility bill and device records, use authoritative measured coverage and allocation links according to methodology.

## 6. Scientific registry (Phase 1 onward; DB-006)

| Table | Main fields and constraints |
|---|---|
| `science.sources` | ID, title, publisher/authors, URL/DOI, data/publication year, locator, license, retrieval/review metadata |
| `science.factor_versions` | ID, stable factor key, version, value numeric, numerator and denominator units, activity classification, geography, reference year, boundary, GWP basis, methodology, uncertainty metadata, source ID, applicability, status, approval metadata; UNIQUE(key, version) |
| `science.default_versions` | ID, key/version, value/unit, context, source ID, review and approval metadata; UNIQUE(key, version) |
| `science.method_versions` | ID, version key, method manifest/hash, approved status, effective date, change description |
| `science.factor_sets` / `science.factor_set_members` | immutable approved release manifest and factor-version membership, uniqueness per applicable factor key within release |
| `science.catalog_items` / versioned recipe ingredients | stable classification, localized labels, source-backed units and recipe quantities; published recipe version immutable |

No in-place edits to approved scientific values. Correct a factor by publishing another version, retaining the old one for reproducibility. Separate approval from activation; activation points to a specific approved set. Status changes must not mutate historical scientific content. Preserve GWP100 AR6 basis and original source basis; do not reconvert an already characterized CO₂e factor. Never activate incompatible or unverified factors. Unknown critical metadata prevents production approval. Real factor values and licensing remain evidence work, not part of this schema specification.

## 7. Calculation results and analytics (DB-004, DB-010)

| Table | Main fields |
|---|---|
| `app.calculation_runs` | ID, user_id, activity/scope reference, input revision or scope-generation token, method_version_id, factor_set_id, calculation purpose (`original`, `recalculated`, etc.), status, timestamps, engine version, error code if needed |
| `app.emission_components` | ID, run_id, canonical component key, owner, primary category, covered local date/period, input quantity/unit, normalized quantity/unit, factor_version_id, allocation fraction, kg_co2e nullable, provenance, completeness, reliability, uncertainty bounds/method nullable |
| `app.component_category_links` | component_id, category, unique pair; display-only alternative category attribution |
| `app.daily_footprints` | user_id, local_date, calculation context, generation/version, total kg_co2e nullable, completeness, reliability, supported uncertainty, status, calculated_at; unique current row per owner/date/context |
| `app.daily_category_totals` | daily_footprint_id, category, primary-accounting total, optional linked-view total, completeness; unique daily/category |
| `app.scenario_estimates` | owner, baseline/context, alternative scenario, method/factors, estimated difference, provenance; separate from actual footprint |

Enforce one current authoritative result per scope/context; historical calculations remain separately identifiable while retained. A canonical component key identifies an attributable emissions component within the calculation scope, independent of display category; enforce uniqueness in the published accounting set (including across overlapping runs), not merely inside each run. Historical and recalculated runs must never both enter the current total. Use daily allocated components for multi-day source periods, conserving totals. Derive weekly/monthly/yearly totals from eligible daily rows; do not create separate permanent summary tables unless measured needs justify them. Missing days and pending calculations must be visible in completeness; sum known values only as a labeled partial total, never as a complete result.

### Transactional calculation workflow

1. Validate the activity and ownership, revision, idempotency and scope.
2. In one transaction write the activity/detail changes, bump affected scope generation, mark impacted summaries pending and enqueue durable recalculation if needed. Include old and new dates/scopes for moves or deletions.
3. Compute using the pinned scientific set and snapshot of inputs; record dependencies and component identities. A worker publishes only if the generation is still current, otherwise discard/requeue stale work.
4. Commit current result pointers, unique components and summary updates atomically for affected scopes. Failed calculations retain a labeled last-known result or incomplete state, not zero.
5. Expose pending/failed/complete status; invalidate caches. Historical results remain distinguishable from recalculation under another methodology. Retention rights override personal-data history preservation.

## 8. Recommendations, goals and feedback (Phase 2–4)

| Table | Main fields |
|---|---|
| `science.recommendation_versions` | stable key/version, localized template, evidence reference, eligibility/safety rules, category, calculation assumptions, approval state |
| `app.recommendation_deliveries` | ID, user_id, local_date, slot, recommendation_version_id, ranking version, context, status, delivered_at; unique owner/date/slot within applicable context |
| `app.recommendation_feedback` | delivery_id, user_id, preference response, adoption status, response timestamps, optional linked later activity |
| `app.goals` | ID, user_id, category, baseline/context, target, period, status, accepted_at |
| `app.achievements` | owner, achievement key, awarded_at; unique owner/key where applicable |

Preference (like/dislike/neutral) and self-reported adoption are separate fields. Unanswered is NULL, not dislike or non-adoption. A delivered/viewed/dismissed recommendation is distinct from reported implementation. Goals require user acceptance. No store, currency or points economy. Recommendation rules and model scores cannot override science/safety eligibility.

## 9. Offline synchronization and durable jobs (DB-007–010)

`private.operations`: owner ID, operation UUID, request hash, operation type, minimal result reference/status, created/expiry time; UNIQUE(owner, operation UUID). Keep deduplication for at least the approved retry window; do not store unnecessary full payloads. On replay with same hash return the existing outcome; different hash is a conflict. The activity UUID itself also prevents duplicate creates after operation receipt expiry. Check authorization before returning replay results. Client edits include expected revision; update with ownership and revision predicate atomically, returning conflict with current authorized state when stale. User chooses resolution rather than silent last-write-wins. Deletion must not be undone by an old queued create/edit: enforce deletion/operation lifecycle, expired-session handling and a bounded minimal tombstone or equivalent anti-resurrection mechanism consistent with approved retention.

`private.jobs`: ID, job type, minimal authorized scope, deduplication key, status, attempts/max attempts, run_after, lease expiry/claim token, sanitized error code, timestamps. Use transactional claiming (e.g. SKIP LOCKED), bounded retries, expired-lease recovery and idempotent handlers; prevent old workers publishing after losing leases. Deduplicate active work by job type/scope/generation. Recheck permission and deletion/withdrawal state at execution and publication. No secrets, full private records or identity data in job payloads. Add a worker when durable asynchronous work is actually needed. No Redis or separate message broker initially.

Mobile local storage: protected per-account cache and durable pending-operation queue, cleared or appropriately handled on logout/deletion; no shared account cache. Queue ordinary authorized activity operations only, not consent, enrollment or privileged actions. See ARCHITECTURE.md and API.md for response and conflict contracts.

## 10. Consent and research isolation (DB-011, DB-013)

| Table | Main fields and constraints |
|---|---|
| `private.consent_documents` | purpose, version, locale, text/hash, effective date; immutable published version |
| `private.consent_events` | ID, user_id, purpose, document version, event type (grant/withdraw), occurred_at, minimal permission evidence reference, actor/context as authorized |
| `private.consent_states` | user_id, purpose, current state, last_event_id; unique owner/purpose; transactionally updated with events |
| `research.studies` | ID, study key, protocol version, approved status, permitted dates, frozen methodology/factor/recommendation/survey/model manifest |
| `research.study_periods` | study_id, period code, start/end, version; nonoverlap where protocol requires |
| `private.study_invitations` | study_id, token digest, expiry, redemption limits/status; no raw codes in logs |
| `research.participants` | random study-specific UUID, study_id, enrollment/withdrawal state, minimal approved eligibility variables |
| `private.research_identity_map` | study_id, participant_id, user_id, restricted permission reference; UNIQUE(study_id,user_id), UNIQUE(participant_id) |
| `research.assignments` | study_id, participant_id, assigned arm, randomization protocol version, assignment timestamp; unique assignment per participant/study |
| `research.observations` | participant_id, study/period, category, allowed consumption and unit, provenance, completeness, estimated footprint, method/factor/model versions, approved revision metadata |
| `research.survey_responses` | participant_id, period, approved questionnaire version, allowlisted answers, timestamps |
| `research.intervention_events` | participant_id, period, recommendation/version, impression, preference, adoption and authorized linked consumption references |
| `private.study_access` | authorized staff ID, study ID, role, active/revoked state; unique staff/study/role |
| `private.research_exports` | study ID, requester, approved export specification version, status, private artifact reference, expiry and audit metadata |

Research-facing tables must not contain ordinary account IDs, emails, names or other direct identifiers. Mapping is inaccessible to researcher panel roles and exports. Use independent randomly generated IDs per study (not hashes of account identifiers). Pseudonymization is not anonymization. Minimize indirect identifiers and assess reidentification risk for small cohorts. No automatic copying of complete app records. Transfer only protocol-approved fields after documented authorization, eligibility, consent/assent and parental/institutional permissions as applicable. Invitation code alone is insufficient.

Keep research, shared-model training and optional telemetry consent independent, default-off. Research jobs must check current permission and study state at collection and execution; serialize transfer/withdrawal sufficiently to prevent post-withdrawal data capture. Freeze study versions per RESEARCH.md; approved amendments only. Do not change assigned arms through normal application operations. Preserve protocol-authorized revisions, without bypassing deletion obligations. Exports are allowlisted CSV/JSON plus data dictionary, scoped to assigned study and MFA-verified requester; short-lived authorized delivery and minimal audit metadata. Exact variables, allocation method, retention and timing await final protocol approval. No recruitment or real research data until all gates pass.

## 11. ML datasets (DB-015; parallel ML track)

`private.training_datasets`: ID, version, approved purpose, feature-schema version, preparation-code version/hash, creation timestamp, source/permission policy version, protected artifact locator, checksum, status, retention expiry. `private.model_versions`: model task/key, version, dataset reference, artifact locator/checksum, evaluation metadata, feature contract, approval/activation state. Keep per-user inference authorization separate from shared training consent. Dataset creation selects only eligible consented rows, minimizes features and removes direct identifiers; assess indirect identifiers and document de-identification. If re-linkage is required for withdrawal, keep the minimal lineage separately restricted; such data remain pseudonymous, not anonymous. Do not put datasets or personal records in Git. Recheck permission before training; withdrawal blocks future use and triggers approved dataset deletion/rebuild and model impact review. Never promise automatic removal of influence from already trained models; document retraining/retirement policy before training. Training and promotion remain validation-gated by ML-PLAN.md.

## 12. RLS and privileges

| Actor | Permitted access |
|---|---|
| Anonymous | Authentication endpoints and explicitly approved nonpersonal public references only |
| Normal user | Own app records via API, approved scientific references, own consent controls |
| Researcher | Assigned study pseudonymous records and authorized exports, with server-verified MFA |
| Administrator | Explicitly assigned administrative operations; MFA; no blanket identity-map access by virtue of title |
| Worker | Narrow job-specific scope; no unnecessary cross-schema access |
| Migration/curator | Separate credentials for migrations or scientific approval; not runtime application roles |

Enable RLS on owned and protected tables as defense in depth. For normal operations use restricted role/user-context access and ownership predicates on reads (`USING`) and writes (`WITH CHECK`); include child-table checks via owner-scoped parent. Research policies also require study assignment and authorized role; server verifies authentication assurance and access on every request. Prevent role escalation through editable profile/user metadata. Use provider-supported verified auth context; a direct SQL connection does not automatically populate `auth.uid()`. Explicitly test how claims are set and reset with pooled connections; never trust client-supplied session variables. Avoid default service-role access that bypasses RLS. If special privileged procedures are needed, use narrowly scoped grants, fixed safe search_path and review SECURITY DEFINER functions. Revoke broad default privileges; test API, direct access, RPC and storage independently. No public bucket for private reports or datasets. Exact SQL policies belong to migrations and tests, not unverified example policy code.

## 13. Retention, deletion and audit (DB-012, DB-014)

| Class | Policy baseline (durations not yet approved) |
|---|---|
| Profile/activity/results | Retain for ordinary user service under approved purpose; selective and account deletion available |
| Activity revision and operation receipts | Limited operational need, bounded by approved correction/retry policy |
| Consent/permission evidence | Minimal necessary evidence under approved applicable requirements |
| Research data and mapping | Separate protocol-defined retention/withdrawal/deletion rules |
| ML datasets/artifacts | Purpose-specific approved expiry, withdrawal and model impact policy |
| Technical logs, audit, exports | Minimal data and distinct expiry; short-lived export artifacts |
| Backups | Documented encrypted restricted retention and expiry; restoration must respect deletions |

`private.deletion_requests`: request ID, authorized subject/scope, kind, status, requested_at, completed_at, minimal exception/hold reason and audit reference. Execute controlled idempotent workflow: verify requester, stop relevant collection/jobs, revoke affected access, remove or redact records and derived summaries/caches/exports as required, handle research and ML under approved policy, verify completion, retain only authorized minimal evidence. Avoid broad cascades that destroy required permission evidence or accidentally retain personal data. Record lawful exceptions transparently; no blanket indefinite soft deletion. Backup copies expire according to approved policy and are not used for ordinary access; maintain a protected deletion reconciliation mechanism and apply it before a restored system is reopened. Exact legal requirements, time limits, backup retention and data residency require review; no assumed compliance.

`private.audit_events`: event ID, timestamp, actor/scope reference only where necessary, action, outcome, correlation ID, sanitized metadata. Restrict modification/access and apply approved retention. Do not record access tokens, passwords, raw consent documents containing personal details, full activity payloads or direct identifiers in technical logs. Optional technical telemetry requires separate consent; essential security records have distinct purpose and policy.

## 14. Relationship overview

```mermaid
erDiagram
    AUTH_USERS ||--|| PROFILES : owns
    PROFILES ||--o| HOUSEHOLD_PROFILES : has
    HOUSEHOLD_PROFILES ||--o{ HOUSEHOLD_OVERRIDES : specifies
    PROFILES ||--o{ ACTIVITIES : logs
    ACTIVITIES ||--o| CATEGORY_DETAILS : describes
    ACTIVITIES ||--o{ ACTIVITY_ALLOCATIONS : distributes
    ACTIVITIES ||--o{ CALCULATION_RUNS : calculates
    CALCULATION_RUNS ||--o{ EMISSION_COMPONENTS : produces
    FACTOR_VERSIONS ||--o{ EMISSION_COMPONENTS : supports
    PROFILES ||--o{ DAILY_FOOTPRINTS : summarizes
    DAILY_FOOTPRINTS ||--o{ DAILY_CATEGORY_TOTALS : breaks_down
    PROFILES ||--o{ CONSENT_EVENTS : grants_or_withdraws
    STUDIES ||--o{ PARTICIPANTS : enrolls
    PARTICIPANTS ||--o| ASSIGNMENTS : receives
    PARTICIPANTS ||--o{ OBSERVATIONS : contributes
    PARTICIPANTS ||--o| RESTRICTED_IDENTITY_MAP : protected_link
    PROFILES ||--o{ RESTRICTED_IDENTITY_MAP : restricted_only
```

Conceptual diagram: CATEGORY_DETAILS represents seven separate detail types, not a physical universal table. Study data links to normal identity only through protected mapping; the panel cannot traverse this link. Scope-wide calculations may cover multiple activities rather than a single parent.

## 15. Indexes, migrations and recovery

Start with PK/unique indexes and indexes on FK/query paths: activities `(user_id, local_date)`, `(user_id, category, local_date)`, parent/detail FKs; daily summaries `(user_id, local_date, context)`; current consent `(user_id, purpose)`; research observations `(study_id, participant_id, period)`; jobs `(status, run_after)` (partial eligible index where appropriate); factor lookup by key/version/geography/status. Add overlap/range indexes only after actual query need. Avoid redundant indexes, speculative partitioning and materialized views. Inspect query plans and benchmark against SRS targets (not achieved yet).

Version SQL migrations under `supabase/migrations/`; use explicit transactions where supported, reviewed schema/grant/policy changes, reproducible synthetic seeds and CI applying migrations to clean and upgrade databases. Never edit already deployed migration history. Prefer additive expand/migrate/contract for API compatibility, test rollback or forward repair, and avoid destructive operations without backup and review. Keep scientific production imports separate from fake test seeds. Daily automated backups and periodic restore exercises required; verify provider capabilities and cost, include relevant storage/auth/config recovery as applicable. Define recovery point/time objectives before deployment; test data integrity, RLS, jobs, version references and deletion reconciliation after restore.

## 16. Incremental delivery and acceptance tests

| Phase | Schema work and gate |
|---|---|
| Phase 0 | Profile, minimal preferences/consent, auth integration, roles, migrations, RLS and deletion foundations; verify owner isolation |
| Phase 1 | Basic survey definitions/responses, canonical activities, food/transport details, scientific registry, calculation components and daily summaries; favourites and routines; required history, revisions, sync and recalculation |
| Phase 2 | Recommendation delivery/feedback and separate research schema, access/mapping/consent gates, assignments, protocol observations and exports; synthetic tests before real-person activities |
| Study | Frozen versions, authorized collection, withdrawal and approved export lifecycle |
| Phase 3 | Remaining categories, survey/household details, additional jobs and sync; reconcile overlap and provenance |
| Phase 4–5 | Approved advanced fields, reports, goals/achievements, operational verification and release readiness |
| ML (parallel) | Authorized training datasets, model metadata and lifecycle controls; no activation before validation |

Precise migration order follows ROADMAP.md and the actual vertical-slice dependencies. Research and ML may proceed in parallel subject to their own gates; create only the tables needed by the current task.

Required database tests: cross-user CRUD and child ownership; forged identity and privileged MFA bypass; research study isolation and mapping denial; missing versus true zero; unit/period/allocation conservation; unique canonical emissions including overlapping bills and digital/transport links; factor immutability and reproducible recalculation; simultaneous edits and offline duplicate replay; stale worker cannot overwrite newer generation; job retries/lease recovery; survey version stability; withdrawal race and export allowlist; deletion across derived data, cache and restored backup; training consent exclusion; fresh and upgrade migrations. Run integration tests against PostgreSQL/Supabase-compatible configuration, not SQLite as a substitute for RLS. Record actual outcomes, unexecuted tests and linked requirement IDs.

## 17. Approved decision register

| ID | Owner-approved decision |
|---|---|
| DB-001 | Shared activity table with category-specific detail tables |
| DB-002 | Per-user household profile and category-specific exceptions |
| DB-003 | Current record plus limited necessary change history; protocol-specific research versioning |
| DB-004 | Activity-level results and daily summaries; derive longer periods |
| DB-005 | Versioned onboarding survey responses and current profile |
| DB-006 | Immutable historical factor versions; new versions instead of overwrites |
| DB-007 | Unique record identity and server duplicate detection |
| DB-008 | Detect conflicting edits and ask user to resolve when required |
| DB-009 | UTC system times, local activity date and timezone where needed |
| DB-010 | Atomic mutations and pending status for affected calculation results |
| DB-011 | Transfer only authorized fields into separate pseudonymous research schema |
| DB-012 | Controlled deletion process for related data and backups under policy |
| DB-013 | Separate consent purpose, document version, grant and withdrawal timestamps |
| DB-014 | Purpose-, law- and protocol-specific retention policies |
| DB-015 | Authorized, de-identified, versioned ML training datasets |

## 18. Traceability and open items

| Area | Relevant requirements / decisions |
|---|---|
| Activities and calculation integrity | REQ-DATA-*, REQ-CALC-001–010, REQ-ACCOUNT-003, REQ-CORE-007; MET-006–045; ARC-002/010; DB-001–004/006–010 |
| Scientific references | REQ-SCI-001–010; MET-001–005/042; DB-006 |
| Onboarding and categories | REQ-CORE-001, REQ-FOOD-*, REQ-TRANS-*, REQ-ENERGY-*, REQ-WATER-*, REQ-WASTE-*, REQ-DIGITAL-*, REQ-CLOTH-*; DB-001/002/005 |
| Recommendations and models | REQ-REC-*, REQ-ML-*; ARC-015; DB-015 |
| Research and privacy | REQ-RES-001–015, REQ-PRIV-001–006; RESEARCH.md; DB-011–015 |
| Security and operations | REQ-NFR-004–012/015; ARC-003/005/013/016–020; DB-007–014 |

Use the reconciled SRS and verify exact applicable IDs against the committed revision before implementing. Open technical details: actual repository/migrations, concrete SQL types/precision and controlled vocabularies, exact RLS/JWT context strategy, local storage library, deduplication and edit-window boundaries, privacy/retention and backup recovery periods, approved age/permission and research variable definitions, factor evidence, secondhand allocation and other scientific gaps, training withdrawal policy, hosting and data residency. Do not turn these into owner-approved decisions by inference. Record material changes, review with project owner and relevant scientific/privacy reviewers, and update tests and affected documents. This is a design specification, not a claim that SQL, RLS, backups or research infrastructure already work.

**Implementation note (2026-12-30, favourites and routines):** `20261231100000_routines.sql` adds `app.routines` and `app.activities.routine_id`. The template is stored as the validated request (`entry`) with `weekdays` instead of the proposed `schedule` and active period, which wait for a need. A partial unique index allows one entry per routine and day. The delivery table placed routines in Phase 3, while REQ-LOG-006, REQ-TRANS-008 and API.md give Phase 1 onward; by owner decision of 2026-12-30 they are delivered in Phase 1 and the table is corrected.

**Implementation note (2026-12-30, P1-03b):** `20261230100000_flights_and_comparison.sql` adds `science.airports`, `science.cabin_classes`, the flight and comparison columns of `app.transport_details` and `app.scenario_estimates`, one optional row per calculation run. Comparisons are stored apart from `app.emission_components`, so no sum can include them. `20261230100100_airports.sql` holds the airports and is generated by `scripts/build_airports_migration.py`; names and coordinates are copied unchanged. The one search word added by hand is "Adana" for Çukurova Airport. No factor is added.

**Implementation note (2026-12-29, P1-05):** no migration. Reads that recalculate entries without a result now lock those entries first, in ID order, and check again. Two screens that load at the same time could otherwise both store a current result and one request would fail on `one_current_run`.

**Implementation note (2026-12-29, P1-04):** by owner decision, `app.daily_footprints` and `app.daily_category_totals` are not created yet. Daily totals are added up from the current results on every read, so they cannot be older than the entries (REQ-CALC-006). DB-004 stays approved: add the tables when longer periods make reading slow, measured against REQ-NFR-002.

**Implementation note (2026-12-28, P1-03):** migration `20261228100000_transport_logging.sql` adds `science.transport_modes` (11 modes; the kind selects the formula) and `science.car_fuels`, the `transport` category, the `km` unit and `app.transport_details`. Constraints keep a fuel on car trips only and consumption on cars only. `app.emission_components.method` distinguishes factor results from the zero that walking and cycling have by boundary; that zero carries no factor and no reason. No factor is added.

**Implementation note (2026-12-21, P1-02):** migration `20261221100000_food_logging.sql` creates the `science` schema (sources, factor versions, factor sets and their activations, portions, food groups and foods), the activity, food detail, revision and result tables, and `private.operations`. It contains no emission factor. Factors, sets and activations are immutable; the newest activation row names the set in use. The API refuses a factor whose status is not `approved`, so the `synthetic` ones of the tests cannot be used outside them. A portion can be approved once and is otherwise fixed. Deviations from section 5: `period_start`, `period_end`, `occurred_at`, `quantity_status`, `scope_key` and `source_kind` wait for a category that needs them, recipes are not modelled yet, and daily summaries arrive with P1-04. Deleting an entry removes its details, revisions and results. Operation receipts keep only a hash of the request; their retention period is still open, and account deletion removes them.

**Implementation note (2026-12-17, P1-01):** migration `20261217100000_onboarding_survey.sql` creates the three survey tables and publishes survey v1, whose JSON must equal `backend/app/modules/onboarding/definitions/onboarding_v1.json` (a test checks this). Definitions are immutable and readable when published; responses and answers are readable and insertable only by their owner, with no update or delete grant. `item` names the option a repeated question is about. A check allows exactly one of `choice`, `choices`, `number` or `unknown: true` per answer. Answers are stored with provenance `approximate`, since the survey asks for typical habits. Account deletion removes both tables' rows. A submission has no `revision`: it is never edited, so the column in the earlier logical design was not needed.

**Implementation note (2026-12-30, offline use):** no schema change. The phone keeps the last answers (profile, preferences, submitted survey, catalogs, favourites, recent days with their totals, first 50 history entries) and the waiting entries in the platform's encrypted storage, each bound to the user ID. Copies are used only when the server cannot be reached. Sign-out and account deletion remove both; a session that ends by itself keeps the waiting entries for the same account only. At most 100 entries can wait.

**Revision 1.1 (2026-12-14):** delivery labels and cross-document references reconciled; DB-001–015 and schema/data integrity decisions retained.

**Implementation note (2026-12-15, P0-05):** the first migration creates `app.profiles`, `app.preferences`, the three consent tables and `private.deletion_requests`. The API uses the role `carbonlite_api`, which owns nothing and cannot bypass RLS. It sets the verified user ID in `carbonlite.user_id` for one transaction, and policies read it through `app.current_user_id()`. Provisional, for synthetic data only: account deletion removes consent history immediately and keeps a receipt without identity; age is a self-declared band. Retention and the age and permission process need approval and review before real users.
