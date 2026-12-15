# CarbonLite — Software Requirements Specification (SRS)

| Field | Value |
| --- | --- |
| Version | 1.2 — reconciled planning baseline |
| Date | 2026-12-14 |
| Status | Product and specialist planning baseline reconciled; implementation, scientific evidence and verification pending |
| Platforms | Android (initial mobile release); restricted web panel (research only) |
| Languages | Turkish and English |
| Related documents | `README.md`, `CLAUDE.md`, `PROJECT_HANDOVER.md`, `ARCHITECTURE.md`, `DATABASE.md`, `API.md`, `METHODOLOGY.md`, `RESEARCH.md`, `ML-PLAN.md`, `DESIGN.md`, `ROADMAP.md` |

## 1. Purpose, scope and delivery rules

CarbonLite helps individuals estimate, understand, track and reduce their personal greenhouse gas emissions through scientifically traceable calculations, accessible analytics and daily personalized recommendations. The product prioritizes meaningful environmental insights with minimal data-entry effort. A separately authorized research pilot will support the TÜBİTAK 2204-D project.

### 1.1 Product boundaries

- **Users:** Individuals aged 13 and older, with additional age-appropriate safeguards and any necessary permissions for minors.
- **Initial public release:** Android, Turkish and English, all seven categories (food, transport, energy, water, waste, clothing and digital usage), hybrid footprint assessment, logging, analytics, goals, badges and recommendations.
- **Research:** Separate opt-in participation, controlled study access, authorized web researcher panel and pseudonymous research data. The research pilot may precede public release.
- **Validation-gated features:** The three ML models are planned, but scientific rules and statistical defaults must work independently of them. Unvalidated models must not be enabled.
- **Deferred:** AI chat assistant, bill OCR, automatic screen-time integration, regional water stress indicators and evaluation of on-device ML. iOS and consumer web applications are outside initial-release scope. A store, points and reward economy are excluded; achievement badges are not a currency.

### 1.2 Current implementation baseline

Start a fresh implementation by owner decision (ROAD-002), irrespective of whether the legacy Phase 0 source is recovered. Preserve or archive old code separately if present; do not delete or overwrite unrelated files. Historical Pardus 25.2 toolchain reports indicate Flutter/Dart and a sample debug Android APK build succeeded; no physical-device run was verified. The owner also uses a personal Windows computer. Inspect the actual workspace and OS, recheck the toolchain, Python, Git, Supabase access and credentials. No previous toolchain or legacy-code test counts as evidence for the new product.

The approved architectural direction is Flutter/Dart with Riverpod, a restricted Flutter Web research panel, Python/FastAPI modular monolith, Supabase Auth/PostgreSQL, PostgreSQL-backed durable jobs as needed and server-side ML inference with independently trained models (scikit-learn-compatible candidates). See ARCHITECTURE.md for authoritative details; dependency versions, hosting and concrete implementation remain unverified. Claude is the designated coding agent; ChatGPT supports planning/review; GitHub supports version control, CI and tracking, not AI coding.

### 1.3 Reading and maintaining this specification

- Each requirement has a stable ID. The original IDs are preserved for traceability. Priorities, target phases and acceptance checks are proposed implementation guidance derived from the decisions, not test results or separate product approvals.
- **P0:** critical infrastructure, safety, security or scientific correctness; **P1:** required product capability; **P2:** advanced approved initial-release capability; **P3:** explicitly deferred. **R** denotes a research dependency. P2 is not automatically out of public-release scope.
- **Phase labels** are delivery metadata, distinct from priority labels: **Phase 0** foundation; **Phase 1** food/transport prototype; **Phase 2** research-ready release and authorized pilot; **Study** approved research execution; **Phase 3** remaining categories; **Phase 4** refinement and completion of initial-release scope; **Phase 5** closed beta/public release; **Phase 6+** post-release work (deferred features need separate approval); **ML** parallel validation-gated track; **All** cross-phase. Multiple labels indicate incremental delivery, not a requirement to build all details at the earliest stage. ROADMAP.md controls dependency order and acceptance gates. The research release may be narrower than the public product.
- All product requirements start as **To Do / Unverified**. Track implementation status and linked tests separately rather than marking this specification as completed software.
- Read the relevant requirement IDs and their cross-cutting rules before implementing a feature. Do not infer new requirements from examples. Where a scientific factor, design choice or approval is missing, record the blocker and do not fabricate a value or silently make a scope decision.

### 1.4 User journeys and system behavior

**Standard user:** Register with email or Google → choose language and provide minimal profile information → complete conditional onboarding → receive an initial footprint estimate → log consumption and confirm routines → view updated analytics, three daily recommendations and optional goals → manage feedback, privacy and data exports.

**Research participant:** Use the normal application independently of research. If invited, complete the study-specific information and consent/permission process before enrollment. Baseline and intervention activities follow the approved protocol; withdrawal does not disable ordinary use.

**Data flow:** Activity data → validation and unit normalization → scope/period reconciliation and allocation → versioned scientific calculation engine → analytics → scientific recommendation candidate generation → validated ranking where available. Research transfer is a separate, permission-gated operation.

## 2. Product and user experience requirements

### 2.1 Core product scope

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-CORE-001` | P0 · Phase 1–4 | Provide a conditional onboarding survey designed to take 5–10 minutes. | Measure completion time with pilot users; skip irrelevant branches. |
| `REQ-CORE-002` | P0 · Phase 1–4 | Support daily logging and a weekly reminder by default; allow users to customize or disable reminders. | Logging is available daily; notification preferences are respected. |
| `REQ-CORE-003` | P0 · Phase 1 + 3–4 | All seven categories in the first public release: food, transport, energy, water, waste, digital usage and clothing. | All seven are accessible in logging and analytics. |
| `REQ-CORE-004` | P1 · Phase 2–4 | Refresh personalized recommendations daily. | Reevaluate eligible recommendations each day. |
| `REQ-CORE-005` | P1 · Phase 0–4 | Support Turkish and English. | Core flows work in both languages before public release. |
| `REQ-CORE-006` | P1 · Phase 0–5 | Android only for the initial mobile platform. | Installation and core flow tests pass on Android. |
| `REQ-CORE-007` | P0 · Phase 1 + 3 | Use a hybrid assessment: derive an initial estimate from onboarding and refine it with daily consumption records. | Matching daily records replace or reconcile the corresponding estimated activity rather than being added on top; distinguish estimated and reported data. |

### 2.2 Accounts and core behavior

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-ACCOUNT-001` | P0 · Phase 0 | Registration with email and Google accounts. | Test both authentication routes and secure logout. |
| `REQ-ACCOUNT-002` | P0 · Phase 1 + 3 | Use onboarding and historical consumption together when daily logs are missing. | Missing days are not treated as zero; estimates are labeled. |
| `REQ-ACCOUNT-003` | P1 · Phase 1 onward | Allow ordinary edits to consumption records from the last seven days only. | Enforce the edit window on the server; deletion rights and authorized correction processes remain separate. |
| `REQ-ACCOUNT-004` | P1 · Phase 4 | Suggest carbon reduction goals for user approval. | Goals do not activate without approval. |
| `REQ-ACCOUNT-005` | P1 · Phase 4 | Compare the user’s footprint with their own history and with Turkish and global averages. | Show only comparable periods, units, population and calculation boundaries; cite sources and omit unsupported comparisons. |
| `REQ-ACCOUNT-006` | P1/R · Phase 2 + Study | Introduce research participation after the research-ready core (at least food and transport) is available, in a separately authorized research-pilot stage; the seven-category public scope is not a prerequisite. | Ordinary app usage does not depend on enrollment or research consent. |
| `REQ-ACCOUNT-007` | P1 · Phase 1–4 | View historical records offline. | Secure cached history remains available offline with freshness indicated. |

### 2.3 Logging experience

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-LOG-001` | P0 · Phase 1–4 | Daily logging takes 1–3 minutes. | Verify using pilot timing measurements. |
| `REQ-LOG-002` | P1 · Phase 1 + 3 | Support exact and approximate quantity entries. | Store both entry types and provenance. |
| `REQ-LOG-003` | P1 · Phase 1–4 | Allow monthly onboarding survey updates. | Preserve prior values and record the new effective period. |
| `REQ-LOG-004` | P1 · Phase 3 | Support bill-based and habit-based estimates for electricity, water and natural gas. | Reconcile overlapping periods and sources; apply the category-specific rules for water bills and energy consumption. |
| `REQ-LOG-005` | P1 · Phase 1 + 3 | Suggest relevant categories for daily logging. | Do not require all seven categories every day. |
| `REQ-LOG-006` | P1 · Phase 1–4 | Support favorites and routines. | Users can create, edit and reuse routines. |

### 2.4 Recommendations

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-REC-001` | P1 · Phase 2–4 | Provide three recommendations per day. | Provide three when enough suitable candidates exist; do not fabricate recommendations. |
| `REQ-REC-002` | P1 · Phase 2–4 | Rank recommendations jointly by carbon savings, feasibility and cost. | Ranking considers all three; determine weights during architecture/model design. |
| `REQ-REC-003` | P1 · Phase 2–4 | Collect both preference feedback (like/dislike) and self-reported implementation status (applied/not applied). | Store the two feedback types separately; a missing response is not negative feedback. |
| `REQ-REC-004` | P1 · Phase 2–4 | Show estimated carbon savings in kg CO₂e and as a percentage. | Use the same explicit baseline and period for both; suppress percentages where the baseline is missing or zero. |
| `REQ-REC-005` | P1 · Phase 2–4 | Consider financial and living circumstances through optional questions. | Questions can be skipped; adapt recommendations to known circumstances. |
| `REQ-REC-006` | P1 · Phase 2 + ML | Support three ML use cases: recommendation personalization, missing consumption estimation and forecasting. | Implement the validation-gated ML requirements in Section 5; core features work without ML. |
| `REQ-REC-007` | P3 · Phase 6+ | Defer an AI chat assistant to later releases. | Initial release does not depend on a chat assistant. |

**Recommendation safeguards (proposed implementation clarification):** Do not recommend reducing overall food intake or skipping meals to reduce emissions. For young users, favor waste prevention, feasible transport options, and balanced food substitutions that preserve nutritional adequacy. Avoid shaming or competitive comparisons; badges should reward constructive actions and consistent engagement rather than unusually low consumption.

### 2.5 Interface and analytics

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-UX-001` | P1 · Phase 0–4 | Use a modern, minimalist, professional and approachable environmental design, with original playful elements and clear data presentation (DES-001–003). | Core screens use consistent components and readable data displays. |
| `REQ-UX-002` | P1 · Phase 0–4 | Support light, dark and system themes. | All three can be selected and the preference persists. |
| `REQ-UX-003` | P1 · Phase 0–4 | Bottom navigation: Home, Log, Analytics, Recommendations, Profile. | Core functions are reachable through these five sections. |
| `REQ-UX-004` | P2 · Phase 1–4 | Provide daily, weekly, monthly and annual analytics. | All four periods are selectable and totals are consistent. |
| `REQ-UX-005` | P2 · Phase 2–4 | Customizable notifications. | Users can change or disable notification preferences. |
| `REQ-UX-006` | P1 · Phase 1 onward | Expose scientific sources with brief explanations and optional details. | Users can access calculation source and method information. |
| `REQ-UX-007` | P1 · Phase 4 | Use personal goals, achievement badges and charts. | Progress indicators work; no store or points system is introduced. |

Additional approved design requirements (from DES-001–015; implementation details remain in DESIGN.md):

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-UX-008` | P1 · Phase 0–4 | Forest-green, off-white and dark-gray visual direction; original, friendly, Duolingo-inspired interaction without copying protected assets. | Verify shared design tokens and original/licensed assets; final colors and typography remain open. |
| `REQ-UX-009` | P1 · Phase 1–4 | Category-based conditional survey with progress, save/resume and backward navigation; use category-specific dynamic logging, quick entry, repeat and favorites. | Preserve drafts and conditional routing; verify progress and duplicate prevention. |
| `REQ-UX-010` | P1 · Phase 2–4 | Use an original mascot in onboarding, education, selected recommendations and positive feedback; show optional sourced, category-related fun facts approximately every 5–10 answered questions. | Skip/continue and reduced-motion support work; verify sources and consistent research exposure as approved; final character design requires owner approval. |
| `REQ-UX-011` | P1 · Phase 1–4 + ML | Clearly label estimated quantities with a truthful explanation and an easy confirmation/correction flow. | Preserve provenance; distinguish unavailable from zero and direct measurement. |
| `REQ-UX-012` | P1/R · Phase 2 | Provide a professional, mascot-free restricted researcher web interface with shared brand tokens, scoped data and authorized exports. | Test assigned-study access, privileged MFA, and approved views/exports; no consumer web scope expansion. |

### 2.6 Privacy and data rights

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-PRIV-001` | P0 · Phase 0 | Target users aged 13 and older with age-appropriate privacy and product safeguards. | Provide clear age-appropriate notices and required permission checks; verify applicable rules before admitting minors. |
| `REQ-PRIV-002` | P0 · Phase 0 | Manual country and city entry. | GPS or precise location is not required. |
| `REQ-PRIV-003` | P2 · Phase 4 | Personal data export in CSV, JSON and PDF report formats. | Users can export only their own data in all three formats. |
| `REQ-PRIV-004` | P0 · Phase 0 | In-app account deletion and selective data deletion. | Verify deletion flows and consistent updates of related records and analytics. |
| `REQ-PRIV-005` | P0 · Phase 0 + ML | Use authorized personal data for individual personalization. Train shared models only on appropriately de-identified data with separate voluntary permission. | Default shared training to off; exclude non-consenting users, verify de-identification and handle withdrawal under documented policy. |
| `REQ-PRIV-006` | P0 · Phase 0 | Optional non-personal error and performance telemetry. | No optional telemetry without consent; do not log sensitive data. |

**Consent boundaries:** Keep research, shared model training and optional telemetry choices independent and default optional collection to off. Do not require precise location or sensitive financial details. The exact age-verification, retention and permission mechanisms remain design and legal-review items.

## 3. Category-specific functional requirements

Each category must integrate with the shared data and calculation requirements in Section 4. A category may display linked consumption without duplicating its emissions in the overall total. Detailed formulas and factor values belong in the methodology document.

### 3.1 Food

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-FOOD-001` | P1 · Phase 1 onward | Detailed food groups including beef, lamb, chicken, fish, eggs and cheese. | Classify foods separately and associate appropriate factors. |
| `REQ-FOOD-002` | P1 · Phase 1 onward | Onboarding captures weekly food consumption frequency and average portion. | Store frequency and portion independently. |
| `REQ-FOOD-003` | P1 · Phase 1 onward | Support food logging by meal (breakfast, lunch, dinner and snacks) or by daily total. | Both flows work; prevent counting the same consumption twice. |
| `REQ-FOOD-004` | P1 · Phase 1 onward | Support prepared meals via a meal catalog or by individually entered ingredients. | Disclose recipe and portion assumptions; avoid duplicate entries. |
| `REQ-FOOD-005` | P1 · Phase 1 onward | Capture purchase location, origin, seasonality and packaging. | Allow optional details; calculate effects only with reliable factors. |
| `REQ-FOOD-006` | P1 · Phase 1 onward | Record estimated food waste quantities weekly. | Store weekly estimates and link the same underlying activity to waste disposal. |
| `REQ-FOOD-007` | P1 · Phase 1 onward | Exclude cooking-method-specific calculations from the initial release. | Do not add cooking-method emissions separately; household energy remains accounted for. |

### 3.2 Transport

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-TRANS-001` | P1 · Phase 1 onward | Onboarding captures transport modes, weekly frequency and average distance. | Store frequency and distance for each mode used. |
| `REQ-TRANS-002` | P1 · Phase 1 onward | Manual daily trip distance entry in kilometers. | Accept valid nonnegative distances. |
| `REQ-TRANS-003` | P1 · Phase 1 onward | Capture private vehicle fuel type and average fuel consumption. | Support appropriate energy carrier and units. |
| `REQ-TRANS-004` | P1 · Phase 1 onward | Allocate vehicle emissions among passengers. | Calculate per-person emissions using a positive occupancy count. |
| `REQ-TRANS-005` | P1 · Phase 1 onward | Calculate electric and hybrid vehicles separately. | Distinguish energy carriers using suitable methods; prevent double counting. |
| `REQ-TRANS-006` | P1 · Phase 1 onward | Support airports, flight distance and cabin class. | Support these fields and trace distance and factor sources. |
| `REQ-TRANS-007` | P1 · Phase 1 onward | Log walking and cycling and show estimated savings against an alternative mode. | Keep counterfactual savings separate from the footprint. |
| `REQ-TRANS-008` | P1 · Phase 1 onward | Support favorite routes and weekly routines. | Routes can be reused and edited. |

### 3.3 Energy

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-ENERGY-001` | P1 · Phase 3 | Onboarding captures electricity, heating, household information and energy-intensive appliance habits. | Conditional survey supports these fields. |
| `REQ-ENERGY-002` | P1 · Phase 3 | Prioritize electricity consumption in kWh, then use bill amount or habit-based estimates when necessary. | Store provenance; convert monetary amounts only using suitable tariff and billing information, otherwise report missing data. |
| `REQ-ENERGY-003` | P1 · Phase 3 | Support multiple heating sources including natural gas, coal, wood, electricity, LPG and district heating. | Allow multiple sources per household. |
| `REQ-ENERGY-004` | P2 · Phase 4 | Display household and individual consumption separately; split shared consumption equally. | Show total and individual share separately. |
| `REQ-ENERGY-005` | P1 · Phase 3 | Capture appliance type, usage duration and optional power in W. | Use documented defaults if power is unknown; do not add appliance estimates to an already inclusive bill. |
| `REQ-ENERGY-006` | P1 · Phase 3 | Monthly bills and optional daily/weekly appliance logs. | Reconcile periods and sources. |
| `REQ-ENERGY-007` | P2 · Phase 4 | Distinguish solar panels, renewable electricity and grid consumption. | Separate grid imports and on-site consumption; do not assume unsupported zero emissions. |
| `REQ-ENERGY-008` | P1 · Phase 3 | Estimate missing energy data from household size, housing, location and habits; show uncertainty. | Expose estimation source and reliability. |
| `REQ-ENERGY-009` | P1 · Phase 3 / Phase 6+ (deferred subfeature) | Manual bill entry; defer OCR. | Initial release works without OCR. |
| `REQ-ENERGY-010` | P2 · Phase 4 | Energy recommendations consider carbon savings, cost, feasibility, housing and user decision authority. | Do not require changes beyond the user's control. |

### 3.4 Water

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-WATER-001` | P1 · Phase 3 | Onboarding captures monthly water use, household size and usage habits. | Conditional survey captures core information. |
| `REQ-WATER-002` | P1 · Phase 3 | Support entry of monthly water bill amounts in TRY. | Estimate volume only when suitable local tariff, period, fixed charges and tiers are known; otherwise disclose incomplete results. |
| `REQ-WATER-003` | P1 · Phase 3 | Attribute personal water use directly; split shared consumption equally; if insufficient data, split household total equally. | Shares reconcile with household totals. |
| `REQ-WATER-004` | P1 · Phase 3 | Log showers, taps, washing machines and dishwashers by activity, with optional liter entry. | Support activity quantities and liters without double counting. |
| `REQ-WATER-005` | P2 · Phase 4 | Use standard averages by appliance type. | Store factor sources and units. |
| `REQ-WATER-006` | P1 · Phase 3 | Record hot water separately; account for heating in energy. | Count heating emissions once. |
| `REQ-WATER-007` | P1 · Phase 3 | Distinguish tap water and bottled water. | Record both sources separately without double-counting packaging effects. |
| `REQ-WATER-008` | P1 · Phase 3 / Phase 6+ (deferred subfeature) | Show liters and kg CO₂e separately; defer regional water stress. | Display both indicators with distinct units. |
| `REQ-WATER-009` | P1 · Phase 3 | Monthly bills with optional daily/weekly activity logs. | Reconcile bill and activity records of matching scope. |
| `REQ-WATER-010` | P2 · Phase 4 | Show water and carbon savings in liters and kg CO₂e. | Provide both when supported; monetary savings are not mandatory. |

### 3.5 Waste

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-WASTE-001` | P1 · Phase 3 | Classify organic waste, plastic, paper, cardboard, glass, metal, textiles, electronics, batteries and mixed waste. | Each type is selectable. |
| `REQ-WASTE-002` | P1 · Phase 3 | Onboarding captures weekly waste amounts, types, sorting and disposal habits. | Support the core survey fields. |
| `REQ-WASTE-003` | P1 · Phase 3 | Support kilograms, grams, bags and item counts where applicable. | Convert to kg using documented conversions; retain estimate labels. |
| `REQ-WASTE-004` | P1 · Phase 3 | Weekly primary waste logs with optional daily records. | Do not count daily and weekly totals twice. |
| `REQ-WASTE-005` | P1 · Phase 3 | Distinguish mixed waste and recycling. | Support both routes; flag unknown routes as estimated or missing. |
| `REQ-WASTE-006` | P1 · Phase 3 | Attribute personal waste directly; split shared waste equally; if data are insufficient split household total equally. | Individual shares do not exceed the household total. |
| `REQ-WASTE-007` | P1 · Phase 3 | Transfer food waste automatically from food; ask disposal method if needed. | Use a single source record. |
| `REQ-WASTE-008` | P2 · Phase 4 | Show recycled amount and estimated savings versus alternative disposal separately. | Do not deduct counterfactual savings from the footprint. |
| `REQ-WASTE-009` | P1 · Phase 3 | Ask users what recycling facilities they can access. | Recommendations account for declared facilities. |
| `REQ-WASTE-010` | P2 · Phase 4 | Show waste amount, footprint, proportion separated for recycling and reduction trend. | Display all four for appropriate periods; ratios with zero denominators are undefined. |

### 3.6 Digital usage

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-DIGITAL-001` | P1 · Phase 3 | Onboarding captures device types, durations, activities and connection types. | Support conditional survey fields. |
| `REQ-DIGITAL-002` | P1 · Phase 3 | Support phones, tablets, laptops, desktops, TVs, consoles and other devices. | Device types are selectable. |
| `REQ-DIGITAL-003` | P1 · Phase 3 | Classify video, music, social media, browsing, online gaming, video calls, cloud services and generative AI. | Classify separately without collecting content or browsing history. |
| `REQ-DIGITAL-004` | P1 · Phase 3 / Phase 6+ (deferred subfeature) | Manual device/activity duration logging; evaluate automatic screen-time integration later. | Manual logging works without integration. |
| `REQ-DIGITAL-005` | P2 · Phase 4 | Support video quality and optional actual data consumption in GB. | Store quality and measured GB separately and preserve measurement provenance. For the initial network calculation use the activity-specific sourced hourly factor (MET-032); evaluate a measured-GB alternative only after scientific validation and approved integration, without additive double counting. |
| `REQ-DIGITAL-006` | P2 · Phase 4 | Distinguish Wi-Fi, wired connections, 4G and 5G; use a general estimate when reliable specific factors are unavailable. | Distinguish connection types and disclose fallback sources. |
| `REQ-DIGITAL-007` | P2 · Phase 4 | Allocate device production emissions over estimated lifetime by device type. | Lifetime is positive; document temporal allocation. |
| `REQ-DIGITAL-008` | P1 · Phase 3 | Display device electricity in digital usage but count it only once in the total. | Reconcile energy and digital totals. |
| `REQ-DIGITAL-009` | P2 · Phase 4 | Show estimated emissions, reliability and scientifically supported uncertainty intervals. | Do not display false precision or unsupported ranges. |
| `REQ-DIGITAL-010` | P2 · Phase 4 | Show duration, estimated data consumption, carbon footprint and activity-level emission breakdown. | Display all four when supported by data. |

### 3.7 Clothing

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-CLOTH-001` | P1 · Phase 3 | Classify clothing as tops, bottoms, outerwear and footwear. | Support all four main groups. |
| `REQ-CLOTH-002` | P1 · Phase 3 | Onboarding captures purchase frequency, product types, new/secondhand preferences and average lifespan. | Conditional survey captures these fields. |
| `REQ-CLOTH-003` | P1 · Phase 3 | Log purchase type, quantity, new/secondhand status and optional material. | Quantity is a positive integer; material can be skipped. |
| `REQ-CLOTH-004` | P2 · Phase 4 | Support cotton, polyester, wool and other basic materials. | Use documented product averages when material is unknown. |
| `REQ-CLOTH-005` | P2 · Phase 4 | Show total purchase emissions and lifetime-allocated emissions separately; count only one in the footprint. | Views never inflate totals together; methodology defines which is counted. |
| `REQ-CLOTH-006` | P2 · Phase 4 | Record secondhand purchases separately using scientific allocation. | Do not assume zero emissions; document allocation method. |
| `REQ-CLOTH-007` | P2 · Phase 4 | Distinguish domestic/imported and in-store/online purchases. | Support fields and allow unknown information to be skipped. |
| `REQ-CLOTH-008` | P2 · Phase 4 | Show clothing care habits in clothing, but count emissions only once. | Verify links to water and electricity records. |
| `REQ-CLOTH-009` | P2 · Phase 4 | Record disposal, donation, resale, recycling and reuse; transfer relevant data to waste. | Count only actual waste flows as waste emissions; donation and resale are not automatically disposal. |
| `REQ-CLOTH-010` | P2 · Phase 4 | Show footprint, item count, secondhand proportion, average lifespan and consumption trend. | Provide all five when data support them. |

## 4. Data and scientific calculation requirements

### 4.1 Data collection and provenance

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-DATA-001` | P0 · Phase 1–4 | Use conditional onboarding questions. | Do not show irrelevant branches. |
| `REQ-DATA-002` | P0 · Phase 1–4 | Collect core data at onboarding; gather optional details during use. | Missing optional details do not block core flows. |
| `REQ-DATA-003` | P0 · Phase 1–4 | Suggest routine consumption for user confirmation or editing. | An unconfirmed suggested routine is not a measurement. |
| `REQ-DATA-004` | P0 · Phase 1–4 | Use scientific averages and personal estimates when sufficient data exist. | Label defaults and personal estimates separately. |
| `REQ-DATA-005` | P1 · Phase 1–4 | Ask short optional follow-up questions with the greatest accuracy benefit. | Questions can be skipped; document prioritization rationale. |
| `REQ-DATA-006` | P0 · Phase 1–4 | Distinguish measured, user-estimated, default and ML-estimated data. | Preserve provenance in records and exports. |
| `REQ-DATA-007` | P1 · Phase 1–4 | Show data completeness and calculation reliability by category. | Explain both indicators distinctly; avoid arbitrary accuracy percentages. |
| `REQ-DATA-008` | P1 · Phase 1–4 | Support daily, weekly, monthly and event-based logging. | Each record has period and event information as applicable. |
| `REQ-DATA-009` | P0 · Phase 1–4 + ML | Store ML outputs as estimates that users can confirm or correct. | Preserve original provenance after confirmation. |
| `REQ-DATA-010` | P0 · Phase 1–4 | Measure onboarding and logging time with pilot users; improve UX if targets are exceeded. | Document timing results and iteration cycles. |

### 4.2 Shared calculations

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-CALC-001` | P0 · Phase 1 onward | Use a shared carbon engine with category-specific modules for all seven categories. | Use common unit and result contracts. |
| `REQ-CALC-002` | P0 · Phase 1 onward | Represent multi-category activities with one canonical record and category links. | Maintain one source ID and unique emission components for the same activity. |
| `REQ-CALC-003` | P0 · Phase 1 onward | Prioritize verified measurements for matching period and scope; use other sources for estimation or allocation. | Overlapping record tests do not double totals. |
| `REQ-CALC-004` | P0 · Phase 1 onward | Estimate missing logs from onboarding, history and validated ML when available; label results as estimated. | Distinguish missing from zero and expose provenance. |
| `REQ-CALC-005` | P0 · Phase 1 onward | Distribute weekly/monthly consumption according to known patterns, or evenly across days if unavailable. | Daily allocations preserve the period total. |
| `REQ-CALC-006` | P0 · Phase 1 onward | Recalculate daily, weekly, monthly and yearly analytics after record edits. | All affected periods update. |
| `REQ-CALC-007` | P0 · Phase 1 onward | Preserve historical calculations with their factor versions; support separate recalculation under updated methodology. | Original and recalculated results are distinguishable. |
| `REQ-CALC-008` | P0 · Phase 1 onward | Do not subtract alternative-scenario savings from the footprint. | Savings occupy a separate result field. |
| `REQ-CALC-009` | P0 · Phase 1 + 3 | Use a shared household profile with category-specific exceptions. | Avoid repeated profile questions; exceptions affect only relevant scope. |
| `REQ-CALC-010` | P0 · Phase 1 onward | Explain uncomputable consumption and indicate incomplete totals. | Never display missing results as zero. |

### 4.3 Scientific methodology

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-SCI-001` | P0 · Phase 1 onward | Use IPCC, GHG Protocol, life-cycle assessment principles and relevant academic sources. | Document method/source mapping; do not claim certification. |
| `REQ-SCI-002` | P0 · Phase 1 onward | Account for CO₂, CH₄, N₂O and other relevant gases using consistent GWP100 in kg CO₂e. | Record GWP version; do not reconvert factors already expressed in CO₂e. |
| `REQ-SCI-003` | P0 · Phase 1 onward | Prefer reliable local, then national, regional and global data. | Trace factor selection to geography and applicability rationale. |
| `REQ-SCI-004` | P0 · Phase 1 onward | Define category-appropriate life-cycle boundaries covering production, transport, use and disposal. | Define each factor's scope and resolve overlaps. |
| `REQ-SCI-005` | P0 · Phase 1 onward | Store factor value, unit, source, year, geography, boundary, methodology, GWP version, uncertainty and license. | Validate required metadata; explicitly identify unknown fields. |
| `REQ-SCI-006` | P0 · Phase 1 onward | Review new sources regularly; validate and approve versioned factor updates. | Unapproved factors cannot enter production. |
| `REQ-SCI-007` | P0 · Phase 1 onward | Distinguish input reliability from factor uncertainty; calculate combined ranges when supported. | Document interval methods; never invent ranges. |
| `REQ-SCI-008` | P0 · Phase 1 onward | Use scientifically justified proxy factors or mark results uncomputable. | AI must not generate unsupported factors. |
| `REQ-SCI-009` | P0 · Phase 1 onward | Validate with academic examples, independent manual calculations, edge cases and regression tests. | Document expected results and tolerances; tests pass. |
| `REQ-SCI-010` | P0 · Phase 1 onward | Document category formulas, references, assumptions, limitations and examples. Expert review is optional, not a release requirement. | Cover all seven categories in methodology documentation; report independent manual and automated verification. |

## 5. Machine learning requirements

ML estimates activity quantities and ranks scientifically valid candidates; it does not invent emission factors or replace the scientific engine. Model activation is conditional on validated performance and lawful, authorized data.

### 5.1 Model and evaluation requirements

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-ML-001` | P1 · ML | Maintain separate ML models for consumption estimation, recommendation ranking and forecasting. | Evaluate and version each task independently; model deployment is conditional on validation. |
| `REQ-ML-002` | P1 · ML | Compare simple statistical models, Random Forest and gradient boosting candidates. | Report baseline and candidate performance; select a suitable model. |
| `REQ-ML-003` | P1 · Phase 2 + ML | Provide new users with survey- and science-rule-based recommendations; personalize over time. | Recommendation flow works without an ML model. |
| `REQ-ML-004` | P1 · Phase 2 + ML | Combine scientific rule-based candidate generation with ML ranking. | ML ranks eligible candidates without overriding scientific rules. |
| `REQ-ML-005` | P1 · ML | Use consumption logs, survey, routines, time, goals and feedback as model features. | Process only authorized and necessary features. |
| `REQ-ML-006` | P1 · ML | Use a shared model with personal historical features. | Shared training requires separate consent; prevent cross-user access. |
| `REQ-ML-007` | P1 · ML | Estimate category/activity consumption quantities; scientific engine computes emissions. | ML outputs appropriate activity units, not emission factors. |
| `REQ-ML-008` | P1 · ML | Forecast 7 and 30 days ahead. | Evaluate both horizons separately and label forecasts. |
| `REQ-ML-009` | P1 · ML | Enable models only after adequate data and validation performance. | Models remain disabled until predefined data/performance gates pass. |
| `REQ-ML-010` | P1 · ML / Phase 6+ (deferred subfeature) | Run inference on the server; evaluate on-device inference later. | Fallback works if server model fails. |
| `REQ-ML-011` | P1 · ML | Retrain when sufficient new data exist; publish only validated models. | Reject failed candidates; support rollback. |
| `REQ-ML-012` | P1 · ML | Evaluate prediction errors and recommendation adoption; compare candidates with simple baselines. | Report appropriate metrics (e.g., MAE/RMSE for quantity prediction), evaluation splits and baseline comparisons. |
| `REQ-ML-013` | P1 · ML | Explain the main factors behind predictions and recommendations understandably. | Provide explanations grounded in actual contributing factors where applicable. |
| `REQ-ML-014` | P1 · Phase 1–2 + ML | Fall back to scientific averages, historical routines and rule-based recommendations when models fail. | Core features work without models. |
| `REQ-ML-015` | P1 · ML | Store model versions, training dataset information, parameters, metrics and prediction history. | Link outputs to versions while respecting consent and deletion requirements. |

## 6. Research and study management requirements

Research consent is independent of ordinary app use, technical telemetry and shared model training consent. A final study protocol and applicable permissions are prerequisites for collecting research participant data.

### 6.1 Research infrastructure

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-RES-001` | P0/R · Phase 2 + Study | Provide in-app research participation, study-specific invitation codes and a separate authorized web researcher panel. | Verify code, separate consent and required permissions before collection; normal users remain outside the study. |
| `REQ-RES-002` | P0/R · Phase 2 + Study | Use a separate research schema, pseudonymous identifiers and restricted access. | Protect identity mappings separately; do not expose direct identifiers in the panel. |
| `REQ-RES-003` | P0/R · Phase 2 + Study | Obtain separate voluntary research consent and required parental and institutional permissions for minors. | Verify permission status on the server before enrollment. |
| `REQ-RES-004` | P1/R · Phase 2 + Study | Support multiple experimental groups, a protocol-defined control/comparison group and random assignment. The current two-arm study uses general recommendations as its active comparator; no separate no-app arm is required for this study. | Retain assignment records; allocate eligible participants according to protocol. |
| `REQ-RES-005` | P1/R · Phase 2 + Study | Support pre-intervention baseline measurements of consumption and footprint. | Separate baseline from intervention periods. |
| `REQ-RES-006` | P1/R · Phase 2 + Study | Collect category consumption, emissions, recommendation interactions, provenance and limited necessary usage statistics. | Transfer only protocol- and consent-authorized fields. |
| `REQ-RES-007` | P1/R · Phase 2 + Study | Measure impressions, feedback, self-reported adoption and subsequent consumption separately. | Store the four data types independently; adoption reports are not causal evidence. |
| `REQ-RES-008` | P1/R · Phase 2 + Study | Distinguish missing, measured, reported and estimated research data. | Preserve provenance in exports. |
| `REQ-RES-009` | P1/R · Phase 2 + Study | Support pre-tests, post-tests and short interim surveys when necessary. | Record questionnaire version and period. |
| `REQ-RES-010` | P1/R · Phase 2 + Study | Configure study start, end, baseline and intervention periods. | Validate chronology and period boundaries. |
| `REQ-RES-011` | P1/R · Phase 2 + Study | Provide a basic panel for authorized researchers. | Manage groups, periods, enrollment and exports with authorization checks. |
| `REQ-RES-012` | P1/R · Phase 2 + Study | Export CSV, JSON and a data dictionary. | Export only authorized pseudonymous fields and variable definitions. |
| `REQ-RES-013` | P1/R · Phase 2 + Study | Keep study methodology and model versions fixed where possible; document changes. | Track versions used in each study. |
| `REQ-RES-014` | P0/R · Phase 2 + Study | Allow independent withdrawal from research; manage retention/deletion according to consent. | Stop new research collection after withdrawal; normal use continues. |
| `REQ-RES-015` | P1/R · Phase 2 + Study | Report footprint changes, recommendation effectiveness, completeness, uncertainty and protocol-specific statistics. | Disclose missing data and limitations; never fabricate results. |

## 7. Non-functional requirements

Quantitative targets must be measured against a documented reference configuration.

### 7.1 Quality, security and operations

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-NFR-001` | P0 · All | Target a cold startup time below 3 seconds on a reference mid-range Android device. | Define device and measurement method, then measure against the target. |
| `REQ-NFR-002` | P0 · All | Target p95 below 500 ms for normal API operations; assess heavy operations separately. | Measure p95 under defined load; document network and heavy-operation scope. |
| `REQ-NFR-003` | P0 · All | Support 1,000 registered and 50 concurrent active users with expandable infrastructure. | Produce representative load tests and capacity report. |
| `REQ-NFR-004` | P0 · All | Use HTTPS, secure authentication, access policies, secure sessions and sensitive-data encryption. | Pass unauthorized-access, transport-security and session tests. |
| `REQ-NFR-005` | P0 · All | Apply least privilege to user, researcher and administrator roles; MFA mandatory for researchers/admins and optional for normal users. | Enforce roles and privileged MFA server-side; pass authorization bypass tests. |
| `REQ-NFR-006` | P0 · All | Daily automated backups, secure retention and periodic restore tests. | Document backups and successful restore exercises. |
| `REQ-NFR-007` | P0 · All | Provide understandable errors, safe retries, data-loss prevention and consented technical logging. | Repeated requests do not create duplicate records; sensitive content is not logged. |
| `REQ-NFR-008` | P0 · All | Use modular layered architecture with separated responsibilities and testability. | Test modules independently and document dependencies. |
| `REQ-NFR-009` | P0 · All | Use unit, integration, API, UI, security and end-to-end tests. | Run applicable test types through CI or documented device testing. |
| `REQ-NFR-010` | P0 · All | Target at least 80% backend coverage plus complete testing of identified critical calculation and security scenarios. | Produce coverage report and critical scenario matrix. |
| `REQ-NFR-011` | P0 · All | Use Git, feature branches, code reviews and automated CI. | Track changes; review and test before merging. |
| `REQ-NFR-012` | P0 · All | Separate development, test and production; use a separate research pilot environment when needed. | Separate credentials and data; no real user data in test environments. |
| `REQ-NFR-013` | P0 · All | Support contrast, scalable text, screen readers and color-independent chart indicators. | Run accessibility checks and device tests. |
| `REQ-NFR-014` | P0 · All | Use low-cost scalable infrastructure, usage limits and cost alerts. | Configure limits and alert channels; define budget. |
| `REQ-NFR-015` | P0 · All | Keep setup, architecture, API, database, calculation, ML, testing and deployment documentation current with code. | Update affected documentation in the same development cycle. |

## 8. Delivery and release requirements

### 8.1 Release and development management

| Requirement ID | Priority / Phase | Requirement | Acceptance check |
| --- | --- | --- | --- |
| `REQ-REL-001` | P1 · All | Use staged, modular and testable development. | Each phase has deliverables and acceptance criteria. |
| `REQ-REL-002` | P1 · All | First working prototype covers food and transport; add other categories progressively. | Validate both categories end to end before expansion. |
| `REQ-REL-003` | P1 · All | Build core MVP functions first; add approved details progressively before initial release. | Track deferrals and preserve initial-release scope except explicitly postponed features. |
| `REQ-REL-004` | P1 · All | Design ML infrastructure early; parallelize data collection and model development. | Define model integration contracts early; activation follows REQ-ML-009 and ML-011 in ML-PLAN.md. |
| `REQ-REL-005` | P1 · All | Prepare a separate research pilot release; public release may follow later. | Pilot meets research and security requirements without requiring public release. |
| `REQ-REL-006` | P1 · All | Build localization infrastructure from the start; prioritize Turkish and complete English before public release. | Keep strings in localization resources; test both languages at release gate. |
| `REQ-REL-007` | P1 · All | Pilot with the development team first, then a small user group, then authorized research participants. | Verify pilot transition gates and necessary permissions. |
| `REQ-REL-008` | P1 · All | Maintain P0–P3 priority and research-dependency labels for requirements. | Review proposed priorities and keep traceability when they change. |
| `REQ-REL-009` | P0 · All | Complete a phase only when acceptance criteria, passing tests and documentation are satisfied. | Untested features cannot be marked complete. |
| `REQ-REL-010` | P1 · All | Put new ideas in the backlog; assess impact and priority. | Do not introduce unapproved scope changes into an active phase. |
| `REQ-REL-011` | P1 · All | Track requirement ID, change rationale, date and version. | Preserve change history. |
| `REQ-REL-012` | P1 · All | Disable incomplete features through feature flags until ready. | Disabled features are inaccessible including server-side routes; enable only when ready. |
| `REQ-REL-013` | P1 · All | Release on Google Play after closed beta, fixes and verification; research release may be distributed earlier. | Verify current store rules and test gates; allow independent pilot distribution. |
| `REQ-REL-014` | P1 · All | Track each requirement as To Do, In Progress, Testing or Done. | Maintain status for each ID. |
| `REQ-REL-015` | P1 · All | Maintain an adaptable roadmap based on dependencies, TÜBİTAK timeline, workload and actual delivery speed. | Document assumptions, critical dependencies and updates. |

## 9. Cross-cutting implementation and verification rules

The following are proposed technical clarifications derived from the product decisions. They specify correctness constraints, not a final database or API design.

### Data contracts and calculation integrity

- Consumption records: unique ID, user/household scope, activity type, amount, unit, time interval, provenance type, category links, creation/update timestamps. Calculation outputs: record ID, factor and methodology versions, kg CO₂e, allocation information, completeness/uncertainty status. Finalize identifiers and data types in `DATABASE.md`.
- Distinguish measured, approximate self-reported, scientific-default and ML-estimated data. Confirming a routine does not erase estimate provenance. True zero and unknown are distinct.
- Validate unit compatibility. Basic formula: E = A × EF; add conversions, allocation and life-cycle components where appropriate to factor boundaries. Do not multiply existing kg CO₂e factors by GWP again. Reject negative quantities and invalid denominators.
- If an EV is charged at home, a bill and transport estimate must not create two emissions for the same energy. External charging has a separate scope. Illustrative regression test: a 200 kWh bill including 40 kWh of home charging, with a synthetic factor of 0.45 kg CO₂e/kWh, yields 90 kg CO₂e, not 108. This is a test fixture, not a verified Turkish grid factor.
- Account for hot-water heating in energy and water supply/treatment in water. Calculate laundry water/electricity components from a linked record. Food production belongs in food and disposal in waste; if a factor already includes disposal, resolve the overlap. Count household electricity used by digital devices only once; add network/data-center emissions only with reliable non-overlapping factors. Donations and resales are not actual disposal.
- Reconcile bill and activity data by period and scope. Estimate volume from water bills in TRY only if suitable tariff information exists. Direct monthly m³ entry is not an approved mandatory water feature; optional daily liter entry remains supported.
- Household, passenger and temporal allocations must conserve totals. Record edits refresh affected analytics; account and selective data deletion rights are not blocked by the seven-day editing restriction.
- Comparisons require consistent scope, period and units. Do not subtract counterfactual savings from actual footprints. Expose missing coverage, estimates and limitations.

### ML evaluation and research separation

- Prevent user and temporal leakage across training, validation and test datasets; validate forecasting chronologically. Document baseline comparisons and activation criteria in advance. Specific algorithms, numerical thresholds and training data volumes are not finalized here.
- Filter recommendation candidates using scientific rules and user circumstances. Learned ranking must not override scientific validity or suitability. Shared training consent is separate from research consent. Record model and methodology changes during studies.
- A research invitation code controls access, not consent. Pseudonymous data are not necessarily anonymous. Use separate schemas, access policies, data minimization and withdrawal/deletion workflows. Researcher panel authorization is separate from normal user access.
- Define the research protocol (hypothesis, sample, groups, measurement periods, analysis plan and permissions) before collecting research data. Do not treat ML estimates as measured observations. A change in calculated emissions alone cannot establish a causal intervention effect. Verify current TÜBİTAK and institutional requirements before starting research.

### Security, testing and delivery gates

- Never commit secrets to Git. Separate environments and enforce least privilege. Enforce researcher/administrator MFA on the server. Exclude personal and sensitive information from technical logs; optional telemetry requires consent.
- Link acceptance criteria to test IDs. Critical tests include unit conversions, factor versioning, double counting, missing versus zero, unauthorized access, consent/withdrawal, account deletion, retries, backup restoration and research exports.
- Startup time, p95 API response time, 1,000 registered/50 concurrent users and 80% backend coverage are targets to be measured. Define the reference device, load profile and heavy-operation classes beforehand. Both research and production releases must pass security and testing gates.
- Claude or any other coding tool must explicitly report tests it could not execute. Never claim success by deleting or disabling failing tests. Do not use real user data in development or testing.

## 10. Approved delivery direction

ROADMAP.md is the scheduling authority (ROAD-001–020). Use its task IDs and phase gates; these summary labels do not change requirement scope.

| Stage | Deliverable |
|---|---|
| Phase 0 | Fresh repository, verified toolchain, secure walking skeleton, auth/profile/consent, CI and test scaffolding |
| Phase 1 | Basic onboarding, food/transport logging, validated scientific calculations and home/history flows |
| Phase 2 | Research-specific recommendations, panel, consent, study-facing mascot/UI, security, approvals and authorized feasibility pilot |
| Study | Approved baseline/intervention/endline, analysis and reporting; frozen study release |
| Phase 3 | Energy, water, waste, clothing, digital usage in that order; earlier expansion only if approved for research |
| Phase 4 | Complete approved public-release detail, bilingual UX, reporting, accessibility and operational verification |
| Phase 5 | Progressive closed beta, release verification and approved Google Play publication |
| Phase 6+ | Post-release maintenance; deferred features only through new approved scope |
| ML | Parallel lawful data preparation, baseline comparison, validation and manual promotion; only protocol-required models gate research |

Study execution can overlap with isolated product expansion. No assumed dates; verify the official competition timeline, permissions and team capacity. Work in approved vertical slices, with Claude planning, implementing and testing each scoped task. GitHub Issues/Projects track requirement IDs, evidence and blockers.

## 11. Open implementation and evidence decisions

Specialist documents now exist and record the approved directions. They do not prove implementation, legal approval, data availability or scientific validity.

| Area | Remaining work |
|---|---|
| Architecture/database/API | Actual workspace and toolchain, dependency versions, concrete migrations/RLS, payloads, client generation, hosting/budget, backup and retention windows |
| Methodology | Approve actual source-backed factors, defaults, conversions, applicable scope and validation fixtures before category activation |
| UX | Final mascot, color values, typography, screen layouts, survey wording, sourced fact catalog and usability timings |
| ML | Verified datasets and usage permissions, feature schemas, leakage-safe splits, metrics and prospective numeric gates; no unvalidated activation |
| Research | Official deadline, advisor/institutional permissions, final protocol, justified sample, measurement windows, analysis/pilot criteria and release freeze |
| Roadmap | Real team capacity, task estimates, named reviewers and actual implementation evidence |

Resolve blockers before the affected task or release, not all at once. Retain approved scope and distinguish proposals from confirmed decisions.

## 12. Change control and traceability

- Source baseline: 195 numbered records (194 substantive requirements and one missing legacy placeholder). Original requirement IDs have been retained; the legacy question-number mapping for decisions 001–054 was reconstructed in the source and is not independently verified. Decisions 056–195 retain their original IDs.
- The explicitly confirmed hybrid assessment choice from the conversation is recorded as `REQ-CORE-007`. It plausibly explains the source count discrepancy, but there is no proof that it was originally decision 055. `REQ-GAP-001` remains reserved and is not an implementation task.
- Clarified the source’s outdated environment status using the reported successful APK and Flutter Doctor results. Clarified previously ambiguous early choices from the explicit question/answer history. Later research-panel requirements apply to the research pilot, not mandatory ordinary onboarding.
- The v1.1 baseline retained 194 substantive source requirements plus the separately confirmed hybrid requirement (195 active IDs). v1.2 preserves all those IDs and adds REQ-UX-008–012 to capture later approved design decisions (200 active IDs). Existing priorities are unchanged; delivery labels are reconciled with ROADMAP.md. REQ-GAP-001 remains reserved, not an active requirement. No approved product capability is removed.
- Track each ID as To Do → In Progress → Testing → Done. Mark Done only after applicable acceptance checks, tests and documentation are complete. Record changes with ID, old/new text, rationale, date, decision owner and target release. Never reuse IDs. Add new ideas to the backlog and obtain approval before changing the active scope.

### v1.2 reconciliation record (2026-12-14)

- REQ-ACCOUNT-006 and REQ-RES-004: clarify the research-ready minimum and active comparator consistent with ROAD-007 and the approved two-arm planning direction; final study protocol remains pending.
- REQ-DIGITAL-005: clarify initial hourly network accounting per MET-032 while retaining measured GB capture and a validation-gated refinement path.
- REQ-UX-001, REQ-UX-008–012: record the approved visual and interaction decisions. Annual analytics, badges, benchmarks, timing targets and all seven public-release categories remain required.
- Update delivery metadata, specialist references and baseline status; do not equate planning with implementation. Exact task scheduling is governed by ROADMAP.md.
.