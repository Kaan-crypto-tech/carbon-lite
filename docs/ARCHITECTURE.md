# CarbonLite — System Architecture

| Field | Value |
|---|---|
| Version | 1.1 |
| Date | 2026-12-14 |
| Status | Owner-approved architectural decisions; implementation and verification pending |
| Scope | Android application, restricted research web panel, backend, data infrastructure and ML integration |
| Related documents | REQUIREMENTS.md, METHODOLOGY.md, RESEARCH.md, PROJECT_HANDOVER.md, DATABASE.md, API.md, ML-PLAN.md, DESIGN.md, ROADMAP.md |

## 1. Authority and implementation principles

This document defines the target technical architecture. Consult REQUIREMENTS.md for product requirements, METHODOLOGY.md for scientific calculation rules and RESEARCH.md for study-specific constraints. Database schemas, endpoint contracts, model validation thresholds and delivery schedules belong in their respective documents. Proposed implementation details in this document are not additional owner-approved product requirements.

Implement only the current approved phase. Favor simple, testable solutions and measured improvements over speculative infrastructure. Do not introduce microservices, Kubernetes, Redis or a separate ML serving platform without a demonstrated need and an approved architecture change. Never represent a proposed design as implemented or tested.

Inspect the actual repository, environment and existing migrations before creating or modifying code. The handover reports a verified Flutter toolchain but no verified end-to-end product implementation; the owner has approved a fresh implementation regardless of legacy source availability. Archive any recovered legacy code separately; preserve user-owned files and do not reuse legacy tests as evidence.

## 2. Technology stack

| Component | Selected technology / approach |
|---|---|
| Mobile | Flutter / Dart; Android first |
| State management | Riverpod |
| Researcher panel | Separate Flutter Web application |
| API and business logic | FastAPI / Python, modular monolith |
| Database | Supabase-managed PostgreSQL |
| Authentication | Supabase Auth |
| Scientific engine | Python domain modules within backend |
| ML | Python, scikit-learn-compatible candidates; in-process inference module, independent training |
| Durable jobs | PostgreSQL-backed queue and simple worker |
| Cache | Bounded application cache and database-backed results |
| Packaging | Docker for backend deployment; optional locally |
| Hosting | Managed cloud platform, provider pending |
| Version control and CI | Git, GitHub, GitHub Actions |
| Testing | Pytest, Flutter Test, integration and security tests |

Pin compatible dependency and runtime versions after verifying the actual environment. Commit lockfiles where supported. Do not infer compatible versions from old handover reports. No provider, paid plan, deployment region or exact resource size is approved by this document.

## 3. System overview (ARC-001–004, ARC-009, ARC-013–015)

```mermaid
flowchart TD
    M[Flutter Android] -->|HTTPS /v1| A[FastAPI modular monolith]
    W[Flutter Web research panel] -->|HTTPS /v1| A
    M -->|Authentication| S[Supabase Auth]
    W -->|Authentication and MFA| S
    A -->|Validate access token| S
    A -->|Authorized data access| D[(PostgreSQL)]
    A -->|Enqueue durable jobs| D
    J[Worker: same backend codebase] -->|Claim and complete jobs| D
    T[Independent ML training] -->|Validated versioned artifacts| A
```

The API and worker share the same repository and domain code, but may run as separate processes. They are not independently designed microservices. The worker does not expose a public API. Clients directly use Supabase Auth for authentication; application data access goes through FastAPI. The research panel has no privileged database credentials. Model training is not on the request path.

### Component responsibilities

| Component | Responsibilities |
|---|---|
| Mobile | Authentication UI, conditional onboarding, consumption logging, local pending queue, analytics, recommendations, consent UI |
| Research panel | Authorized study configuration, participant enrollment workflow, study status and approved pseudonymous exports |
| API | Authentication verification, authorization, validation, orchestration, API contracts, transactions |
| Carbon engine | Unit normalization, versioned factors, category calculations, allocation, provenance and uncertainty |
| Recommendation engine | Science- and safety-checked candidates, rule-based ranking and optional validated ML ranking |
| PostgreSQL | Persistent application and research records, factor versions, results, consent, jobs and audit data |
| Worker | Heavy recalculation, exports, scheduled recommendation work and retryable background processing |
| ML training | Authorized dataset preparation, training, evaluation, versioning and promotion review |

## 4. Repository organization (ARC-004)

Suggested layout; adapt to the existing repository without unnecessary moves. Create directories only when their phase requires them.

```text
carbonlite/
  apps/
    mobile/                 # Flutter Android
    research_panel/         # Flutter Web
  packages/
    carbonlite_api/         # Generated typed Dart client (API-010)
  backend/
    app/
      core/                 # Config, auth, database, error handling
      modules/              # Feature modules
      worker/               # Durable job execution
      main.py
    tests/
    Dockerfile
  supabase/
    migrations/
    tests/
  ml/                       # Independent training and evaluation
  data/                     # Approved factor sources and reference tables
  docs/                     # Authoritative planning documents
  scripts/                  # Reproducible setup and operational commands
  .github/
    workflows/
  README.md
  CLAUDE.md
  .env.example
  .gitignore
```

Never commit secrets, participant data, local caches or unlicensed datasets. Keep source metadata and approved redistributable reference data versioned; store large or restricted artifacts outside Git using an approved access-controlled location. Use platform-neutral setup instructions where possible.

## 5. Flutter architecture (ARC-005–007, ARC-009)

Use feature-first organization with lightweight presentation, application and data layers. Extract shared domain logic only where it genuinely reduces duplication. Example:

```text
lib/
  app/                     # Bootstrap, routing, theme, localization
  core/                    # API client, session, local storage, errors
  features/
    auth/
    onboarding/
    logging/
    analytics/
    recommendations/
    settings/
    research/
```

Within features, use presentation widgets, Riverpod providers/controllers and repositories as needed. Widgets render state and send user actions; repositories handle API and local storage. Do not place business or scientific calculation rules in widgets. Use typed request/response models and shared error handling. Keep loading, empty, incomplete, offline, error and stale-data states distinguishable.

Riverpod manages session-dependent state, asynchronous requests, pending writes and derived UI state. Invalidate user-scoped providers and local data on account changes. Keep temporary widget state local when no shared state is needed. Avoid creating a separate abstraction for every trivial operation.

Support Turkish and English through localization resources, accessible controls, scalable text and color-independent chart cues. The researcher panel is a separate application with its own routes and deployment; share only genuinely reusable non-privileged utilities. Client-side route guards improve UX but are not authorization controls.

### Limited offline support

Allow viewing the last successfully synchronized results and creating supported pending consumption records while offline. Clearly mark stale results and unsent records. The backend remains the authoritative calculation source; do not present offline estimates as verified results.

Suggested implementation: persistent per-account local queue, stable client-generated operation IDs and server idempotency keys. On reconnect or app resume, retry with bounded backoff; do not assume continuous background execution on Android. Preserve unacknowledged operations across app restarts. Clear a pending item only after durable server acknowledgment. For conflicting edits, use revision checks and an explicit resolution flow rather than silently overwriting data. Do not queue consent grants, privileged operations or research enrollment as if they were ordinary logs. Protect local data, minimize its retention and isolate accounts; sign-out and deletion must handle pending data safely. Detailed storage and conflict contracts belong in DATABASE.md/API.md.

## 6. Backend architecture (ARC-001–003, ARC-008, ARC-010)

Organize FastAPI by feature, with Router, Service, Repository and Domain responsibilities:

| Layer | Responsibility |
|---|---|
| Router | Parse and validate API payloads, resolve authenticated context, call service, serialize result |
| Service | Enforce business permissions and rules, coordinate transactions, call domain and repositories |
| Repository | Parameterized queries and persistence; no HTTP or presentation logic |
| Domain | Testable scientific calculations, eligibility, allocation and other business rules; independent of HTTP and storage where practical |

Use dependency injection for database access, authenticated context and replaceable services. Domain functions should be deterministic for fixed inputs and factor/methodology versions. Avoid circular dependencies and direct cross-module table manipulation; use explicit service or repository contracts. Shared transaction boundaries must be documented for cross-category activities.

Initial modules: accounts/profiles, consent, activity logging, factors, carbon calculation, analytics and recommendations. Add research, exports, jobs and ML as their phases require. The seven calculation categories share units, provenance, result contracts and reconciliation logic. Keep research collection separate from ordinary application logging and enforce consent and protocol gates server-side.

### Consumption write and calculation flow

1. Client sends authenticated request and stable operation identifier.
2. Router validates structure; service checks identity, authorization, units and business constraints.
3. Repository persists the canonical activity record and affected-period invalidation/job record atomically where needed.
4. Carbon engine resolves approved factor and methodology versions; computes emissions and provenance under METHODOLOGY.md.
5. Persist versioned results, completeness and uncertainty where available; reconcile cross-category components without double counting.
6. Return updated results if computation is lightweight; otherwise return a clear pending status and expose job/result state.
7. Client refreshes only affected state. Retrying the same operation must not duplicate consumption or jobs.

Recalculate only affected daily, weekly, monthly and yearly periods. Define dependencies for allocations crossing period boundaries. Historical calculations remain distinguishable from recalculated results under newer factors. Do not subtract hypothetical savings from actual totals. A failed computation must not replace valid results with zero.

## 7. Data access and research isolation (ARC-003, ARC-016)

PostgreSQL is the durable source of truth. Supabase Auth supplies identity; FastAPI verifies tokens, resolves user and role and enforces ownership and study-level authorization on each protected operation. Validate signature, issuer, audience, expiration and relevant authentication assurance; follow provider-supported key rotation. Do not trust role claims or user IDs supplied by clients without server-side verification.

Use database RLS and least privilege as additional protection. Prefer restricted database roles or user-context access for ordinary operations; privileged service credentials that bypass RLS must not be the default authorization mechanism. If a privileged worker or migration role is required, isolate it, document its scope and enforce explicit service-level checks. Never expose server secrets to Flutter clients or web bundles.

Maintain separate research schema, pseudonymous identifiers, protected identity mappings and limited exports. Require server-enforced researcher/admin MFA and assigned-study access. Research consent, shared-model training consent and optional telemetry are independent, default-off choices. An invitation code is not consent. No research enrollment or collection before all gates in RESEARCH.md are met. Recheck eligibility/consent on delayed jobs and exports; withdrawal must stop new collection. Exact tables, policies, retention and deletion semantics are deferred to DATABASE.md and approved privacy/protocol decisions.

## 8. API conventions (ARC-003, ARC-018, ARC-020)

Use HTTPS and versioned REST endpoints under `/v1`; health/readiness endpoints may be unversioned. Maintain OpenAPI documentation and typed schemas. Use consistent errors without secrets or internal traces. Use pagination and bounded payloads for potentially large collections. Require authorization for each resource and operation, not just for route groups.

Apply endpoint- and identity-appropriate rate limits, with additional unauthenticated/IP protections where needed. Return retry guidance for throttled requests. Enforce input constraints, idempotency for retried writes, and explicit concurrency controls for edits. Rate limiting must remain effective across deployed instances; choose a simple shared or managed mechanism when needed rather than relying on per-process counters alone.

Maintain backward-compatible additive changes where feasible. Coordinate schema migrations and API deployments using expand/migrate/contract for breaking changes. Document deprecation and compatibility windows before removing fields or behavior. Exact routes, errors and payloads belong in API.md.

## 9. Durable background jobs (ARC-010, ARC-013)

Start with a PostgreSQL-backed persistent queue and a simple worker using the backend image/code. Suggested job contract: ID, type, authorized scope, deduplication key, status, attempt count, next-run time, lease expiry and sanitized error code. Claim jobs atomically (e.g. transactional row locking with SKIP LOCKED); use bounded retry/backoff, leases and recovery of interrupted work. Handlers must be idempotent. Terminal failures require visibility and controlled retry, not infinite loops.

Enqueue required jobs in the same transaction as the associated state change when practical. Use scheduled enqueueing with deduplication for recurring work. Do not depend on FastAPI BackgroundTasks for work that must survive restarts. Avoid running heavy training, recalculation or export generation on request threads. Start one worker when needed; increase concurrency only after measuring throughput and database load. Research jobs must honor authorization and withdrawal at execution time.

## 10. Caching and performance (ARC-014)

Persist expensive calculation results in PostgreSQL with input revision and method/factor version metadata. Use bounded short-lived in-process cache for non-sensitive reference data where useful. Include user scope and versions in keys when caching personal results; avoid cross-user leakage. Invalidate or revalidate on mutations, factor changes and permission changes. Database remains authoritative; cache failure must not compromise correctness.

Do not add Redis initially. Consider it only if measured latency, shared rate limiting, cache coordination or queue load justifies it. Profile queries and indexes before adding infrastructure.

Performance targets inherited from REQUIREMENTS.md are unverified: cold start below 3 seconds on a defined mid-range Android device; normal API p95 below 500 ms under defined load; 1,000 registered users and 50 concurrent active users. Heavy operations are measured separately. Record reference hardware, data size, traffic mix and latency measurement boundaries before testing.

## 11. ML integration (ARC-015)

Keep inference in an isolated backend module and training in an independent process. Maintain separate model contracts for activity estimation, recommendation ranking and forecasting. The scientific engine computes emissions; ML does not invent emission factors. Rule-based recommendations and scientific defaults must work with ML disabled.

Use versioned artifacts with evaluation metadata, compatible feature schemas and explicit activation gates. Load only trusted approved artifacts, with integrity verification; never deserialize arbitrary user-provided models. Apply bounded inference time and fallback on model failure. Training uses only authorized data and separate consent for shared training; no real data in development/test. Model changes during the study require protocol review. Detailed metrics, algorithms, training data thresholds and promotion policy belong in ML-PLAN.md.

## 12. Deployment and environments (ARC-011–012, ARC-016)

Deploy the backend as a Docker image to a managed cloud platform. Use the same image with distinct API and worker entrypoints when the worker is needed. Local Python execution is permitted without Docker; use reproducible dependency setup. Host the Flutter Web static build over HTTPS; configure API CORS for approved origins, security headers and appropriate session handling. Build Android release artifacts separately with protected signing credentials.

Separate local development, test and production credentials, databases and storage. Use a separate research pilot environment when protocol, isolation or release stability requires it. Even when shared infrastructure is approved, research access and data remain logically isolated. Use synthetic test data. Keep environment configuration explicit and validate required settings on startup. Do not disable TLS verification to work around local certificates.

Select hosting provider/region based on cost, API latency, worker support, database connectivity, backups, availability, data protection requirements and budget controls. Prefer compatible regions for backend and database subject to applicable privacy review. No real participant data until deployment and research security checks pass. Define budget alerts and usage limits before public or research deployment. Daily automated backups and periodic tested restoration are required; exact retention, RPO and RTO remain open.

## 13. CI/CD and operational quality (ARC-017, ARC-019–020)

Use GitHub feature branches, pull requests and automated quality gates. Suggested checks: backend formatting/lint, Pytest and coverage, Flutter analysis and tests, migration/RLS tests, scientific regression tests and secret scanning. Run relevant end-to-end and device tests before release; explicitly document tests that could not execute. Target at least 80% backend coverage plus all identified critical scientific and security scenarios, as specified in REQUIREMENTS.md.

Production deployment requires manual approval after checks, migration review and environment validation. Protect deployment credentials and restrict privileged workflows. Build reproducible artifacts, record release versions, run smoke tests and retain a rollback strategy. Database migrations must be reviewed for reversibility or safe forward repair; do not assume destructive migrations can simply be rolled back.

Use structured technical logs, request correlation IDs, basic latency/error/job metrics and critical failure alerts. Exclude tokens, identities, research content and sensitive payloads from logs; minimize operational metadata. Optional user telemetry requires separate consent. Monitor API availability, database health, queue backlog, failed jobs, backup status and infrastructure cost. Define alert recipients and thresholds during deployment planning. Provide liveness/readiness checks without exposing internal details.

## 14. Phase boundaries and validation

| Phase | Architecture deliverable / gate |
|---|---|
| Phase 0 | Verify repo and toolchain, auth, API, database migrations, secure roles, CI and minimal device flow |
| Phase 1 | Food/transport onboarding, logging, factors, calculation engine, basic analytics, history and required reconciliation |
| Phase 2 | Rule-based recommendations and feedback; restricted panel, consent-gated study workflow, isolated data and approved exports; protocol/permission gates |
| Study | Frozen release, authorized research execution; separate product development |
| Phase 3 | Remaining categories in approved order, expanded survey and cross-category reconciliation |
| Phase 4–5 | Complete approved public scope, accessibility, performance, backup/restore and closed beta/release |
| ML (parallel) | Independently validated model increments and tested fallback; only protocol-required models gate Phase 2 |
| Phase 6+ | Maintenance and deferred capabilities only after approved planning |

ROADMAP.md controls scheduling; no phase is complete until actual acceptance checks pass. Test cross-account access, privileged MFA, missing versus zero, factor versioning, overlapping records, idempotent offline sync, queue restart/retry, consent withdrawal, research export isolation and database restoration. Link tests to applicable requirement and architecture IDs.

## 15. Approved architecture decision register

| ID | Owner-approved decision |
|---|---|
| ARC-001 | Modular monolith backend |
| ARC-002 | Centralized backend carbon calculations |
| ARC-003 | Application data through FastAPI; direct Supabase Auth |
| ARC-004 | Single repository (monorepo) |
| ARC-005 | Limited offline viewing and pending writes synchronized on reconnect |
| ARC-006 | Flutter feature-first layered architecture |
| ARC-007 | Riverpod state management |
| ARC-008 | Backend Router, Service, Repository and Domain layers |
| ARC-009 | Flutter Web researcher panel |
| ARC-010 | Recalculate affected periods only; heavy work in background |
| ARC-011 | Managed cloud hosting; choose provider by cost and performance |
| ARC-012 | Docker for backend; optional for local development |
| ARC-013 | Durable PostgreSQL job system and simple worker, expandable if needed |
| ARC-014 | Simple application cache and database; Redis only if needed |
| ARC-015 | Backend ML inference module; independent model training |
| ARC-016 | Separate local development, test and production; separate research environment if needed |
| ARC-017 | Automated testing and quality checks; manual production deployment approval |
| ARC-018 | User- and endpoint-specific rate limits and server-side authorization |
| ARC-019 | Structured logs, basic metrics and critical error alerts |
| ARC-020 | Versioned SQL migrations, /v1 API and backward compatibility where possible |

## 16. Requirement traceability and open implementation details

| Area | Relevant requirements (not exhaustive) |
|---|---|
| Scientific engine | REQ-CALC-001–010, REQ-SCI-001–010 |
| ML | REQ-ML-001–015 |
| Research | REQ-RES-001–015 |
| Privacy | REQ-PRIV-* |
| Performance and capacity | REQ-NFR-001–003 |
| Security, backups and reliable writes | REQ-NFR-004–007 |
| Modularity, tests and CI | REQ-NFR-008–011 |
| Environments, accessibility, costs and docs | REQ-NFR-012–015 |

Requirement families are mapped to the reconciled SRS; verify exact applicable IDs against the committed revision before implementation. The following are intentionally unresolved: hosting vendor and region, exact dependency versions, budget, concrete SQL migrations and RLS implementation, API DTOs and contract verification, local storage implementation, conflict details, rate-limit thresholds, backup retention and recovery objectives, model validation thresholds, and study deployment topology. Resolve these only when relevant to the next phase; seek owner approval for material design changes and scientific/legal review where applicable.

## 17. Change control

Update this document and the corresponding decision register when an approved architecture decision changes. Record rationale, alternatives, impact on requirements and tests, migration needs and approval. Do not silently replace approved decisions or convert proposed implementation examples into mandatory requirements. Keep architecture, database, API and roadmap documents synchronized with actual code.

**Revision 1.1 (2026-12-14):** aligned fresh-start policy, root agent instructions, phase schedule and specialist references; ARC-001–020 unchanged.

**Revision note (2026-12-15):** suggested layout now includes the generated Dart client location proposed in API.md section 12; ARC-001–020 unchanged.
