# CarbonLite — API Design and Contracts

**Version:** 1.1  
**Date:** 2026-12-14  
**Status:** Owner-approved API decisions; proposed endpoint contracts, implementation and verification pending.  
**Scope:** Android application, restricted Flutter Web researcher panel, FastAPI backend.

## 1. Authority and delivery rules

Consult `REQUIREMENTS.md` for product scope, `ARCHITECTURE.md` for component boundaries, `DATABASE.md` for persistence and integrity, `METHODOLOGY.md` for scientific rules, and `RESEARCH.md` for study gates. This document defines the external application API, not the database schema or ML training pipeline. Endpoint names, payload fields and implementation choices below are proposed technical contracts derived from approved decisions. Inspect existing code before scaffolding. Implement only the current approved phase; no endpoint is considered working until tested. Resolve conflicting requirements explicitly rather than silently changing scope.

## 2. Protocol and conventions (API-001, API-006)

- REST over HTTPS, versioned under `/v1`, JSON request and response bodies except documented file downloads. Supabase Auth is used directly by clients for authentication; application data travels through FastAPI.
- Define request/response models using Pydantic and expose an OpenAPI contract. Separate input, output and internal persistence models; do not serialize ORM objects or private database fields indiscriminately. Reject unexpected write fields and invalid types/ranges; validate scientific units and cross-field rules in the service/domain layer.
- Use snake_case JSON fields, UUID identifiers, stable string codes, RFC 3339 UTC timestamps, ISO local dates and IANA timezone identifiers where applicable. Periods use inclusive start and exclusive end dates. Preserve local activity dates when timezone preferences change.
- Represent quantities and results as finite JSON numbers with documented units; use suitable decimal arithmetic internally. No NaN or infinity. Unknown numeric values are null, never fabricated zero. Round only for presentation. Distinguish omitted PATCH fields from explicit null.
- Standard responses: resource object for single reads/writes; collection envelope for lists; structured error envelope for failures. No universal success wrapper is necessary. Stable operation IDs in OpenAPI must not change casually.
- Use GET for reads, POST for creation/actions, PATCH for partial updates, DELETE for deletion. GET must not trigger mutation. Use 201 for created resources, 202 for accepted asynchronous work, 200 for successful reads/updates, 204 for completed no-body operations. Return Location for newly created resources or accepted jobs when appropriate.

## 3. Authentication, authorization and privacy

Clients obtain and refresh Supabase sessions using the supported SDK. Send `Authorization: Bearer <access_token>` to FastAPI. The backend verifies signature against trusted configuration/keys, issuer, audience, expiration and applicable token claims; reject invalid or expired tokens. Never accept user identity or roles from arbitrary request fields. Check account state and authorization for each operation and resource, including replay, download and job status. A token is not proof of study consent or eligibility.

| Actor | Permitted scope |
|---|---|
| Unauthenticated | Minimal health endpoint; authentication via Supabase Auth |
| Ordinary user | Own profile, activities, results, preferences, consents and exports |
| Research participant | Own approved study participation flows in addition to ordinary use |
| Researcher | MFA-verified, assigned-study pseudonymous operations only |
| Administrator | MFA-verified, narrowly authorized operational actions; no automatic unrestricted research access |
| Worker | Internal job-specific scope; no public worker endpoint |

Enforce privileged MFA and role/study membership server-side using trusted claims and current authorization state. RLS and restricted database roles provide defense in depth. Do not ship service-role credentials, signing secrets or database passwords to either Flutter client. Restrict CORS to approved web origins; CORS is not authorization. Use secure mobile session storage and a reviewed browser session strategy. On logout/account deletion, handle pending operations and clear protected account-scoped cache per policy. Never log tokens, raw personal payloads, browsing content or research identifiers unnecessarily. Technical telemetry remains independently consented; essential security logging has its own approved policy.

## 4. Endpoint registry

The following is a phase-scoped target registry, not an assertion of implemented routes. Phase labels follow ROADMAP.md. A range indicates incremental completion: begin with the minimum required contract, then add approved features. Research-only endpoints in Section 11 belong to Phase 2 and authorized Study execution. ML is a parallel track. Additional category fields appear only in relevant phases. Auth routes are provided by Supabase rather than duplicated in FastAPI.

| Method | Path | Purpose | Phase |
|---|---|---|---|
| GET | `/health` | Minimal liveness, no sensitive details | Phase 0 |
| GET | `/ready` | Readiness status, restricted operational details | Phase 0 |
| GET / PATCH | `/v1/me` | Own profile, including language | Phase 0 |
| GET / PATCH | `/v1/me/preferences` | Reminders and display settings | Phase 0–4 |
| GET / PUT | `/v1/me/household` | Own household profile and applicable overrides | Phase 1 + 3 |
| GET | `/v1/onboarding/definition` | Published versioned conditional survey | Phase 1 + 3–4 |
| POST | `/v1/onboarding/responses` | Submit validated survey version and answers | Phase 1 + 3–4 |
| GET | `/v1/onboarding/responses/current` | Own latest applicable response | Phase 1 + 3–4 |
| GET | `/v1/catalogs/{catalog_key}` | Approved food, transport, unit and other reference catalogs | Phase 1 + 3–4 |
| POST / GET | `/v1/consumption` | Create or list canonical activities | Phase 1 + 3 |
| GET / PATCH / DELETE | `/v1/consumption/{activity_id}` | Read, edit or delete an owned activity | Phase 1 + 3 |
| POST | `/v1/consumption/batch` | Bounded independent create/update/delete operations | Phase 1–4 (as needed) |
| GET | `/v1/footprints` | Daily or derived period totals and completeness | Phase 1 + 3 |
| GET | `/v1/footprints/activities/{activity_id}` | Calculation components and provenance | Phase 1 + 3 |
| POST | `/v1/footprints/recalculations` | Authorized, version-specific recalculation | Phase 4 |
| GET | `/v1/analytics` | Trends and supported comparison series | Phase 1–4 |
| GET / POST | `/v1/routines` | List or create reusable routines | Phase 1–4 |
| PATCH / DELETE | `/v1/routines/{routine_id}` | Modify or remove routine | Phase 1–4 |
| GET | `/v1/recommendations` | Daily approved recommendation deliveries | Phase 2–4 |
| PATCH | `/v1/recommendations/{delivery_id}/feedback` | Separate preference and adoption feedback | Phase 2–4 |
| GET / POST | `/v1/goals` | List or create goal proposals | Phase 4 |
| PATCH | `/v1/goals/{goal_id}` | Accept or update an authorized goal | Phase 4 |
| GET | `/v1/achievements` | Own badges, not a points economy | Phase 4 |
| GET | `/v1/consents` | Current independent consent states and document versions | Phase 0 + 2 + ML |
| POST | `/v1/consents/{purpose}/grant` | Record explicit versioned permission | Phase 0 + 2 + ML |
| POST | `/v1/consents/{purpose}/withdraw` | Withdraw one permission | Phase 0 + 2 + ML |
| POST | `/v1/deletion-requests` | Controlled selective or account deletion request | Phase 0 |
| GET | `/v1/deletion-requests/{request_id}` | Authorized status while access is permitted | Deferred until a deletion can outlast its request |
| POST | `/v1/exports` | Request own CSV/JSON/PDF export | Phase 4 |
| GET | `/v1/exports/{export_id}` | Own export metadata/status | Phase 4 |
| GET | `/v1/exports/{export_id}/download` | Authorized short-lived download | Phase 4 |
| GET | `/v1/sync` | Cursor-based incremental changes and deletions | Phase 1–4 (as needed) |
| GET | `/v1/sync/snapshot` | Consistent paginated full resynchronization | Phase 1–4 (as needed) |
| GET | `/v1/jobs/{job_id}` | Authorized status of accepted work | Phase 1–4 |

Ordinary activity editing enforces the approved seven-day server-side window; deletion rights and authorized correction workflows are separate. Routines do not become logged activities unless explicitly materialized through an approved flow. Profile and household changes must not silently rewrite historical assumptions. Catalog responses expose only approved reference data and applicable version metadata. No public ML training route, arbitrary SQL endpoint, consumer web API special case or AI chat endpoint is introduced. Forecasts, if validated, can be exposed through analytics with explicit forecast labeling and model version.

## 5. Canonical activity contracts

Use a typed discriminated union for supported category payloads. The shared envelope maps to `app.activities`; category details map to the appropriate detail tables. Server determines ownership, scope reconciliation and calculation status. The client must not set authoritative emission totals, factor approval, research assignment or model output.

Illustrative transport create request (`POST /v1/consumption`):

```json
{
  "id": "b7ee0a6c-fada-4f6f-b310-806cc55d7e82",
  "operation_id": "7667f9da-a6ab-474d-9f4d-3e123f3f57cc",
  "category": "transport",
  "activity_type": "bus_trip",
  "local_date": "2026-12-14",
  "period_start": "2026-12-14",
  "period_end": "2026-12-15",
  "timezone": "Europe/Istanbul",
  "quantity": 12,
  "unit_code": "km",
  "provenance": "reported",
  "quantity_status": "present",
  "details": {"mode": "bus", "distance_km": 12}
}
```

Illustrative 201 response (no invented scientific result):

```json
{
  "id": "b7ee0a6c-fada-4f6f-b310-806cc55d7e82",
  "category": "transport",
  "local_date": "2026-12-14",
  "revision": 1,
  "calculation_status": "pending",
  "updated_at": "2026-12-14T15:00:00Z"
}
```

The response above illustrates minimal write acknowledgement; resource reads return the authorized canonical fields and typed details. Exact field enums must be synchronized with database constraints and catalogs. Validate duplicated parent/detail quantities for consistency or derive one server-side; do not count both.

| Category | Typical detail inputs (only when applicable) |
|---|---|
| food | meal kind, food/recipe version, portion count and mass or ingredient lines, optional procurement details and waste link |
| transport | mode, distance, fuel/efficiency, occupants, electricity, flight fields |
| energy | carrier, measured consumption or estimate inputs, bill scope, household allocation, generation source |
| water | supply source, liters or activity inputs, hot-water flag, meter scope |
| waste | material, mass or supported conversion, collection/treatment route, scope |
| digital | device, activity duration, connection type, optional data/quality; approved hourly network model |
| clothing | product type/count, material, new/secondhand, origin/channel, lifetime |

Missing, unknown, estimated and true zero remain distinguishable; client-reported provenance is validated rather than upgraded to measured without evidence. Invalid input is rejected; plausible outliers require confirmation instead of silent clipping. Use approved conversion references for portions, recipes and units. Scientific calculation remains server-side. Edits include expected_revision and operation_id, increment revision atomically and invalidate both old and new affected periods. DELETE accepts expected revision and operation identity through documented query parameters or headers; no required DELETE body. Exact transport choice for these fields must be consistent in OpenAPI.

## 6. Footprints and recommendation contracts

A footprint query accepts start_date, end_date, optional category, aggregation (`day`, `week`, `month`, `year`) and an authorized calculation context. Use current authoritative results by default; historical/recalculated contexts must be explicitly selected and labeled. An illustrative pending result:

```json
{
  "period_start": "2026-12-14",
  "period_end": "2026-12-15",
  "status": "pending",
  "kg_co2e": null,
  "completeness": "incomplete",
  "reliability": null,
  "uncertainty": null,
  "method_version_id": null,
  "factor_set_id": null,
  "last_known_result": null
}
```

Complete or partial results include applicable version references, provenance, supported uncertainty bounds/method, and covered scope. If a previous result is available during recalculation, expose it as explicitly stale with its timestamp and version. Do not confuse missing values with zero or present incomplete totals as complete. Category linked-view totals must not be summed as independent emissions. Scenario savings and forecast estimates are separately labeled, never deducted from observed footprint. Follow METHODOLOGY.md for scientific boundaries.

Recommendation responses identify delivery, date, slot, recommendation version, ranking version/context, display text or localized template, eligibility-checked rationale and supported scenario savings when available. Preference and adoption are independently nullable. PATCH accepts only allowed feedback fields; absence of feedback is neither dislike nor non-adoption. View/dismissal events, where implemented, remain separate from adoption. Research context and assigned arm are server-derived; clients cannot switch intervention arms. No unvalidated ML activation or harmful advice.

## 7. Collections, filtering and rate limits (API-003)

Use bounded cursor pagination for long mutable collections, with deterministic ordering (e.g. local_date and UUID tie-breaker). List responses use `items` and nullable `next_cursor`. Cursors are opaque, validated and bound to owner/scope and filters; they confer no authorization. Filter by applicable date range/category, and validate date order and bounds. Use explicit limits for page size, batch size, payload bytes and expensive query windows; exact values remain pending load testing. Prevent arbitrary SQL ordering/filter expressions. Export rather than repeatedly querying unbounded history.

Use endpoint- and identity-specific rate limits plus appropriate unauthenticated protections. Return 429 and Retry-After when throttled. Bound job submissions, polling, export and sync costs. A shared or managed limiter must work across deployed instances where needed; avoid speculative Redis. Do not log full filter payloads containing personal data.

## 8. Errors and localization (API-005)

Use one stable error envelope, including sanitized validation details where safe. Translate FastAPI/Pydantic default validation errors into this format without echoing sensitive input.

```json
{
  "error": {
    "code": "REVISION_CONFLICT",
    "message": "The record has changed.",
    "request_id": "example-correlation-id",
    "details": {"current_revision": 3}
  }
}
```

| HTTP | Example code | Meaning |
|---|---|---|
| 400 | INVALID_REQUEST | Malformed request or cursor |
| 401 | AUTH_REQUIRED | Missing, invalid or expired session |
| 403 | FORBIDDEN / MFA_REQUIRED | Authenticated but not authorized |
| 404 | NOT_FOUND | Missing resource or concealed unauthorized resource |
| 405 | METHOD_NOT_ALLOWED | Method not supported by the path |
| 409 | REVISION_CONFLICT / IDEMPOTENCY_CONFLICT | Stale revision or reused operation with different payload |
| 409 | CONSENT_NOT_AVAILABLE / CONSENT_DOCUMENT_OUTDATED | Consent cannot be given yet, or its text has a newer version |
| 409 | SURVEY_DEFINITION_OUTDATED | Answers were given to a survey version that is no longer current |
| 409 | DUPLICATE_CONSUMPTION | A whole-day total and another entry would count the same food twice; `details.existing_activity_id` names the existing one |
| 409 | EDIT_WINDOW_CLOSED / SYNC_RESET_REQUIRED | Business conflict or expired sync checkpoint |
| 413 | PAYLOAD_TOO_LARGE | Request exceeds configured bounds |
| 422 | VALIDATION_ERROR | Invalid fields or scientific input constraints |
| 429 | RATE_LIMITED | Retry according to server guidance |
| 500 | INTERNAL_ERROR | Sanitized unexpected failure |
| 503 | SERVICE_UNAVAILABLE | Temporary service failure |

Client maps stable codes to Turkish/English UI messages; server message is a safe fallback, not a translation contract. Field errors identify field paths and stable reason codes. Unknown codes receive generic localized handling. No stack traces, secrets, SQL, private identifiers or raw exception bodies. Do not confuse a partial scientific result with an HTTP error; expose calculation status explicitly.

## 9. Idempotency, batching and offline synchronization (API-002, API-007, API-008)

Use durable client-generated activity UUIDs and distinct operation UUIDs for retryable writes. Store receipts scoped to authenticated owner and operation ID, with canonical request hash and minimal outcome. Same operation/payload returns existing authorized outcome; different payload returns conflict. Recheck ownership and permission on replay. Activity identity also protects against duplicate create after receipt expiry. Do not resurrect deleted data from stale offline queues.

Batch endpoint accepts an `operations` array of bounded independent operations, each with operation_id, action, activity_id, expected_revision for edits/deletes and typed payload where applicable. Return HTTP 200 for an accepted, processed batch with per-operation results (`accepted`, `replayed`, `conflict`, `rejected`, `retryable_error`) and status/error metadata. Reject invalid top-level envelopes or unauthorized requests as a whole. Each independent operation is atomic; related parent/details are never partly committed. Do not promise atomicity across independent operations. Preserve order for operations targeting the same activity or reject unsupported dependencies explicitly. Client removes only acknowledged operations from its queue and retries transient failures with unchanged operation IDs.

Incremental synchronization uses an opaque server checkpoint, not client-clock timestamps alone. Return ordered authorized upserts and minimal deletion markers, next_cursor and has_more. Design commit-consistent ordering so concurrent changes cannot be skipped; no assumption that allocating a sequence before transaction commit establishes commit order. Use a consistent snapshot plus checkpoint for full sync, then replay later changes. Expired checkpoints trigger explicit reset and full sync; do not discard unsent local edits. Keep tombstones/checkpoint lifetime and deduplication windows aligned with approved retention and offline policy.

On revision conflict, return current authorized state or a safe reference to fetch it. User selects a resolution when necessary; never silently apply last-write-wins. A resolved mutation uses the new expected revision and a new operation ID. Retry only temporary network/server failures with bounded exponential backoff and jitter; respect Retry-After. Refresh session once where appropriate; stop if authentication cannot be restored. Offline queue supports ordinary authorized activity writes only, not consent, enrollment or privileged operations. Pending local data is not a confirmed server calculation. Account change/logout isolates queues and caches; account deletion invalidates old operations.

## 10. Background work and exports (API-004)

Heavy recalculation and export creation return 202 with job_id, status and a status URL. Persist jobs in PostgreSQL per ARCHITECTURE.md; enqueue transactionally with dependent mutations. Job statuses: queued, running, succeeded, failed, cancelled; use bounded retry and durable worker recovery. Only publish results if input generation and authorization are still current. Job reads expose sanitized status, optional meaningful progress and authorized result reference, not raw worker payloads. Poll with bounded intervals/backoff and stop at terminal state; no WebSocket initially.

Exports use allowed formats and scope, private storage or equivalent protected delivery, expiration and authorization recheck before download. Never expose public permanent links. Deletion or withdrawal invalidates applicable export access. Personal exports and researcher exports use separate endpoints and field allowlists. Exact limits and download lifetime await policy and provider review.

## 11. Research API (API-009)

All research operations are disabled for real participants until RESEARCH.md approval gates pass. Use the same backend with separate routers and authorization dependencies. Proposed registry:

| Method | Path | Purpose |
|---|---|---|
| POST | `/v1/research/invitations/validate` | Validate intended study access without enrolling |
| POST | `/v1/research/enrollments` | Authorized enrollment after required permissions and eligibility |
| GET | `/v1/research/me` | Own approved participation status |
| POST | `/v1/research/me/withdraw` | Stop research collection independently of ordinary use |
| POST | `/v1/research/me/survey-responses` | Submit protocol-versioned study questionnaire |
| GET | `/v1/research/studies` | List studies assigned to MFA-verified researcher |
| GET / POST | `/v1/research/studies/{study_id}/participants` | List pseudonymous participants or initiate approved enrollment workflow |
| GET | `/v1/research/studies/{study_id}/observations` | Approved pseudonymous variables only |
| POST | `/v1/research/studies/{study_id}/assignments` | Execute approved allocation procedure server-side |
| POST | `/v1/research/studies/{study_id}/exports` | Request CSV/JSON and data dictionary |
| GET | `/v1/research/studies/{study_id}/exports/{export_id}` | Authorized export status/metadata |
| GET | `/v1/research/studies/{study_id}/exports/{export_id}/download` | Rechecked, short-lived authorized delivery |

Invitation is not consent. Do not expose identity mappings, ordinary account IDs or direct identifiers to researchers. Restrict operations by assigned study and approved protocol state. Assignment is server-controlled, not a free-form researcher selection of experimental arm. Exact allocation method, survey variables, collection windows and approval workflow remain protocol-gated. Separate preference, adoption and consumption observations. Only authorized fields transfer to research schema, with consent rechecked at collection, execution and publication; withdrawal prevents new collection. Independent shared-model training consent never follows automatically from study enrollment. Preserve version and audit evidence under approved retention. Use synthetic data for all development/testing.

## 12. Automatic typed Dart client (API-010)

FastAPI/Pydantic OpenAPI is the machine-readable wire contract; `API.md` documents design intent. Generate a shared Dart client package for Android and Flutter Web rather than maintaining duplicated hand-written transport models. OpenAPI Generator is a candidate open-source tool; verify Dart target, nullability, discriminated unions, decimal/date serialization and Flutter Web compatibility before locking the tool and version. No paid AI subscription or AI API key is a dependency of generation.

Proposed workflow:

1. Export a deterministic OpenAPI JSON document from the backend in CI without connecting to production or embedding secrets.
2. Validate and review schema changes, including stable operation IDs and error models.
3. Regenerate the Dart package using a pinned generator version and checked-in configuration/script. A proposed location is `packages/carbonlite_api/`; confirm existing repository layout first.
4. Compile/analyze the generated client and run contract/serialization tests for both clients. Detect drift in CI by regenerating and comparing the approved generated artifact strategy.
5. Put handwritten auth injection, session refresh, retry, localization and domain mapping in wrappers/adapters outside generated files. Never edit generated output manually; do not place tokens in generator configuration.

Code generation does not implement business logic, authorization, UI or offline conflict handling. Keep Riverpod and feature-layer code separate from generated DTOs. Use a compatibility smoke test early; if generator limitations block the approved approach, document and seek approval for a revised implementation instead of silently replacing it. Exact generator command, artifact commit policy and dependency versions are pending verification.

## 13. Compatibility, environments and testing

Prefer additive backward-compatible changes within `/v1`; avoid changing meanings, required fields or enum behavior without compatibility review. Old clients must tolerate unknown response fields and safe unknown enum values. Coordinate SQL migrations with API changes using expand/migrate/contract. Deprecation windows and minimum supported client versions require explicit release decisions. Maintain separate environment base URLs, credentials and data; no production secrets in source control. Restrict interactive API documentation in production as appropriate; this is not a security boundary.

Required tests include Pydantic validation, OpenAPI schema and client generation, authorization/ownership across all paths, privileged MFA and study isolation, consent and withdrawal races, batch partial success, duplicate retries, concurrent revision conflicts, sync cursor expiry/concurrent commits/deletion, stale worker publication, job access, export expiry, unit/provenance serialization, incomplete versus zero, versioned calculations, localized error mapping and rate-limit behavior. Test fresh and upgraded deployments with actual PostgreSQL-compatible integration infrastructure and synthetic data. Test representative Android and Flutter Web flows. Track requirement IDs, actual outcomes and unexecuted tests. Maintain inherited targets of backend coverage at least 80% plus complete identified critical scenarios, and normal API p95 below 500 ms under a defined load (1,000 registered/50 concurrent active target); none are claimed achieved.

## 14. Approved decision register

| ID | Owner-approved decision |
|---|---|
| API-001 | REST API |
| API-002 | Individual and bounded batch activity submissions |
| API-003 | Pagination, date range and category filters |
| API-004 | Job identity and status polling when needed |
| API-005 | Standard error codes, Turkish/English client-side explanations |
| API-006 | Pydantic models, explicit contracts, automatic OpenAPI documentation |
| API-007 | Accept valid independent batch operations and report invalid ones separately |
| API-008 | Incremental changed/deleted record synchronization, full sync when necessary |
| API-009 | Separate research endpoints in same backend with strict authorization |
| API-010 | Automatic type-safe Dart client generation from OpenAPI |

## 15. Traceability and open implementation details

| Area | Related decisions / requirements |
|---|---|
| REST, access and compatibility | ARC-003, ARC-018, ARC-020; REQ-NFR-004/005/007/015 |
| Activity and calculation contracts | DB-001/003/004/006/010; REQ-DATA, REQ-CALC, REQ-SCI families; MET-001–045 |
| Offline and concurrency | ARC-005/010, DB-007–010; REQ-NFR-007 |
| Research and consent | DB-011–015; REQ-RES-001–015, REQ-PRIV family |
| Durable work and caching | ARC-013/014/015; REQ-NFR-002/003/007 |
| CI and contract tests | ARC-017/020; REQ-NFR-008–012/015 |

This mapping identifies relevant requirement families, not a completed audit of every requirement. Confirm the actual SRS revision and exact IDs during implementation. Open items: repository inspection, exact endpoint DTOs and enum catalogs, generator compatibility/version, token/session provider configuration, rate/page/batch limits, timeout and retry settings, sync retention windows, export expiry, legal/retention policies, final research fields and approvals, hosting and performance tests. Do not invent scientific factors or finalize research decisions in the API layer. Record changes in this document and OpenAPI in the same development cycle.

**Revision 1.1 (2026-12-14):** phase registry synchronized to ROADMAP.md, with onboarding in Phase 1 and recommendation delivery/feedback in Phase 2; API-001–010 and endpoint contracts retained.

**Revision note (2026-12-15):** added the METHOD_NOT_ALLOWED code for HTTP 405. The generated contract is `backend/openapi.json`; CI fails if it differs from the code.

**Revision note (2026-12-30, offline use):** no endpoint changed. The app sends waiting entries one by one through `POST /v1/consumption` with their original IDs; the batch and incremental synchronization endpoints of section 9 are not built. A connection failure or 502/503/504 keeps the entry, and the next attempt follows after 30 seconds, growing to about 5 minutes with jitter. 401 and 429 also stop the round. `NOT_FOUND` for a waiting entry means that it arrived and was deleted since, so it is dropped. Every other refusal is shown with its reason and not repeated by itself.

**Revision note (2026-12-30, favourites and routines):** `/v1/routines` stores templates of entries: `name` (up to 60 characters), `weekdays` (ISO, 1 = Monday; empty for a favourite that is never suggested), `provenance` and `food` or `transport` as for logging, checked against the same rules. `GET` returns all of them by name, at most 50 per account (409 ROUTINE_LIMIT_REACHED). `POST`, `PATCH` and `DELETE` use operation IDs and revisions like entries. A routine is never an entry and never part of a footprint. `POST /v1/consumption` accepts `routine_id` to answer a routine's suggestion for that day; a second answer gives 409 ROUTINE_ALREADY_LOGGED with `details.existing_activity_id`. Entries return their `routine_id`; it is cleared when the entry moves to another day or the routine is deleted. The server does not decide which day to suggest a routine on; the app compares the weekdays with the day on screen.

**Revision note (2026-12-30, P1-03b):** mode `plane` takes `flight` (`origin` and `destination` as IATA codes, `cabin`) and no `distance_km`; the server calculates the great-circle distance, and it is calculated again when the route is corrected. For other modes `distance_km` stays required. Walking and cycling accept `instead_of` (`mode`, and for a car `fuel` and `consumption`). The answer then has a top-level `comparison` with `status`, `kg_co2e`, `reason` and `factor`, outside `result`; `GET /v1/footprints` never reads it (REQ-CALC-008). `GET /v1/catalogs/airports?query=` returns up to 20 airports by code, name, city or region, ignoring case and accents. The transport catalog adds `cabins`, with whether each class exists on domestic flights, and `comparable` modes. New 422 codes: `unknown_airport`, `same_airport`, `unknown_cabin`.

**Revision note (2026-12-29, P1-05):** `GET /v1/consumption/history` returns all entries of any age, newest day first, with `limit` (1 to 100, default 50), an optional `category`, `items` and a nullable `next_cursor`. A malformed cursor, or one issued for another `category`, gives 400 INVALID_REQUEST. The bounded `GET /v1/consumption` is unchanged. A correction that keeps `local_date` also keeps the stored `timezone`, so an entry logged before a journey stays correctable; moving an entry to another day takes the time zone of the request, and the day it leaves is judged by its own time zone.

**Revision note (2026-12-29, P1-04):** `GET /v1/footprints` takes `start_date` and an exclusive `end_date` at most 31 days later and returns one item per day, including days without entries. Each day and each category (`food`, `transport`) has a `status`: `empty`, `calculated` (every logged entry has a result), `partial` (the sum leaves out entries without a result) or `uncomputable`. `kg_co2e` is null for `empty` and `uncomputable`, never zero. A day also gives `entry_count`, `uncomputable_count`, `approximate_count`, `missing` (reasons with counts) and the distinct factor `sources`. No status claims that the user logged the whole day. Section 6's `aggregation`, `reliability`, `uncertainty` and calculation context wait for the features that need them, and there is no `pending` status because totals are added up on every read.

**Revision note (2026-12-28, P1-03):** trips use the same `/v1/consumption` endpoints with `category: "transport"` and a `transport` object (`mode`, `distance_km`, and for cars `fuel`, `consumption` per 100 km in the fuel's unit or null if unknown, and `occupants`; motorcycles take an optional `occupants`, default 1). Exactly one of `food` or `transport` is given and must match `category`; a correction cannot change the category (422 `category_mismatch`). Fields that do not fit the mode are refused with 422 `not_applicable`. In responses, `food` and `transport` are nullable, and results have a `method`: `emission_factor`, or `no_operational_emissions` for walking and cycling, whose `kg_co2e` is 0 with no factor. New `reason` values: `unsupported_mode`, `missing_fuel_consumption`, `missing_charging_efficiency`. `GET /v1/catalogs/transport` lists modes, their kind, occupant limits and car fuels. Making `food` nullable changed the generated client; no released app used it.

**Revision note (2026-12-21, P1-02):** food logging exists. `GET /v1/catalogs/food` lists the foods by group with Turkish and English names, the weighing basis (`raw`, `cooked`, `as_sold`), the grams of a sourced portion if there is one, and whether an approved factor is in use. `POST /v1/consumption` takes `id`, `operation_id`, `category: "food"`, `local_date`, `timezone`, `provenance` (`user_reported` or `approximate`) and `food` (`food_key`, `meal`, `amount`, `unit` as `g` or `portion`). `PATCH` replaces all editable fields and adds `expected_revision`. `DELETE` takes `operation_id` and `expected_revision` as query parameters and returns 204. `GET /v1/consumption` takes `start_date` and an exclusive `end_date` at most 31 days later; cursors follow with the history view (P1-05). Entries are added and changed only for today and the seven days before it, by the calendar of the entry's time zone (409 EDIT_WINDOW_CLOSED; a future date is 422); deletion has no limit. Results are calculated within the request, so there is no `pending` status yet: a result has emissions and its factor reference, or a `reason` (`missing_factor`, `unspecified_food`, `unapproved_portion`) and null emissions, never zero. Reading a period tries entries without a result again after another factor set comes into use; calculated results stay unchanged. The parent `quantity`, `period_start` and `period_end` of section 5 are left out until a category needs them.

**Revision note (2026-12-17, P1-01):** the three onboarding endpoints exist. `GET /v1/onboarding/definition` returns the current published survey with Turkish and English texts and its conditions (`show_if`, repeated `for_each` questions). `POST /v1/onboarding/responses` takes `definition_id` and the complete answer set and returns 201; each answer gives exactly one of `choice`, `choices`, `number` or `unknown: true`. `unknown` ("I don't know") is never stored as zero, and an empty `choices` list means "none of these". The server re-derives which questions were asked and refuses missing, hidden, duplicate, out-of-range or malformed answers with 422 VALIDATION_ERROR, whose field paths are `["body","answers",question_key,item]`; nothing is stored then. A submission for an older version gives 409 SURVEY_DEFINITION_OUTDATED with `details.current_definition_id`. A new submission supersedes the previous one, which is kept. `GET /v1/onboarding/responses/current` returns the latest submission or 404 before the first one.

**Revision note (2026-12-15, P0-05):** language belongs to the profile, as in DATABASE.md. Profile and preference updates send `expected_revision`, with 0 for the first save. Account deletion completes within `POST /v1/deletion-requests`, so the status endpoint is deferred. Research consent is locked on the server until the Phase 2 gates pass.
