# CarbonLite — Product Design and User Experience

**Version:** 1.1 | **Status:** Approved design direction; implementation details pending | **Date:** 2026-12-14

**Location:** `docs/DESIGN.md`

## 1. Purpose and scope

Define the visual identity, interaction patterns, screen responsibilities and accessibility baseline for CarbonLite's Flutter mobile application and Flutter Web research panel. This document records the fifteen approved design decisions. It is not a pixel-perfect design, a finished asset library or a substitute for `REQUIREMENTS.md`, `METHODOLOGY.md`, `RESEARCH.md`, `ARCHITECTURE.md`, `DATABASE.md`, `API.md` or `ML-PLAN.md`. Consult the relevant requirements before implementation and reference their actual IDs in implementation plans and tests. Follow the phase-specific roadmap rather than building every screen at once.

CarbonLite should make personal environmental information approachable, useful and scientifically credible. The product borrows interaction principles from Duolingo (friendly guidance, clear progress, brief educational breaks and expressive feedback), not its proprietary character, illustrations, brand or distinctive interface assets. CarbonLite must establish an original identity. No marketplace, points economy, reward currency, or competitive leaderboard is included in this design scope.

## 2. Visual identity (DES-001–003)

Use a modern, minimal, professional, environmentally oriented design with a friendly and playful presentation. Avoid both a sterile scientific dashboard and an overly childish game. Reserve visual emphasis for the user's next meaningful action, important information and feedback. Use generous spacing, rounded controls, clear typography, recognizable icons and restrained motion. Illustrations should support comprehension rather than obstruct information.

The approved palette direction is forest green, off-white and dark gray. Illustrative, non-final starting tokens: forest green `#205C40`, off-white `#F5F4EF`, charcoal `#252A28`. These values are not approved production colors; adjust them after contrast testing. Define semantic tokens for backgrounds, surfaces, primary actions, text, borders, success, warning, error and informational states, as well as distinct chart series. Never rely on color alone to encode a category, status or trend.

Support light and dark themes, follow the operating system by default, and provide a manual Light / Dark / System preference. Build theme tokens centrally rather than hard-coding colors in individual screens. Both themes must support all primary flows, chart labels, dialogs and focus states. Final fonts, icon set, spacing scale, corner radii, animation durations and brand assets remain open design decisions. Flutter Material components may be adapted as a practical starting point, not a requirement to reproduce another app.

## 3. Information architecture and navigation (DES-004)

The five primary bottom navigation destinations are:

| Destination | Responsibility |
|---|---|
| Home | Daily footprint summary, quick logging, category breakdown and personal recommendations |
| Log | Activity history, entry creation, editing, deletion, repeat entries and favorites |
| Analytics | Daily, weekly and monthly trends, category breakdown, goals and historical comparisons |
| Recommendations | Eligible actionable recommendations, explanations, potential savings and feedback |
| Profile | Preferences, onboarding answers, notification settings, language, theme, privacy and consent controls |

Authentication and onboarding precede the main shell as appropriate. A research enrollment or consent flow must not be confused with ordinary onboarding. Keep destinations stable; preserve meaningful state when switching tabs. Use back navigation consistent with the operating system. An interrupted draft must not silently disappear. Restrict research-panel access to its separately authorized role; it is not a sixth ordinary-user tab.

## 4. Home experience (DES-005)

Prioritize the daily estimated carbon footprint (kg CO₂e), a prominent quick-log action, category distribution and a small set of relevant personal recommendations. Indicate the selected date, recorded scope and data completeness. Where appropriate show a compact comparison or goal status without displacing the primary actions. Unimplemented categories must not imply zero impact or complete coverage. If no usable data exists, present a helpful empty state and a route to logging rather than a fabricated total.

Suggested hierarchy (not a fixed wireframe): greeting/date, footprint summary, quick log, category overview, recommendation preview. Keep the screen usable without requiring a long scroll for routine logging. Show refreshed or stale status when relevant. Do not treat the footprint as a score, a moral judgment or a measure of personal worth.

### 4.1 Home v1 (P1-04, 2026-12-29)

Home shows one day, shared with the Log tab: the total, the add buttons, food and transport, and an expandable explanation with the factor sources. An empty day is "unknown, not zero". If entries lack a result, the heading is "Partial total" and the card gives their number and reasons; shares of the total appear only when every entry has a result. A fixed line says that the other categories are not counted yet. A category opens the day's entries. Not yet built: recommendations, comparisons, goals, longer periods and estimates for days without entries.

## 5. Onboarding and survey (DES-006, DES-011–012)

Organize the initial questionnaire into category-based sections. REQ-CORE-001 targets 5–10 minutes for onboarding; measure actual completion in an authorized pilot, record interruptions separately, and refine rather than force users to rush. Support monthly survey updates under REQ-LOG-003. Show meaningful progress, support backward navigation and allow save-and-resume. Explain why information is requested at the point of collection where useful. Distinguish required fields, optional questions, unknown answers and separate consent choices. Do not make optional research, telemetry or shared-model training consent a condition of ordinary use. Do not imply that completing a survey grants those permissions.

Use concise questions, suitable input controls, clear units and examples that do not bias answers. Keep validation close to the input. Preserve answers when a user returns to a previous step. The progress calculation must account for conditional questions without misleading jumps. For draft persistence and synchronization, follow the architecture and database policies; protect drafts and avoid storing unnecessary sensitive data.

### 5.1 Onboarding survey v1 (P1-01, 2026-12-17)

The content source is `backend/app/modules/onboarding/definitions/onboarding_v1.json`; the database holds the same published copy. Wording is provisional until usability testing. Food questions may change when P1-02 fixes the food catalog; that would be a new version, and earlier answers keep their version.

| Section | Questions (asked when) |
|---|---|
| Food | Usual food groups (multi-choice: beef, lamb, chicken, fish/seafood, eggs, cheese, milk/yoghurt, pulses, grains, vegetables, fruit); for each chosen group, times per week (1–35) and usual amount (small/medium/large) |
| Transport | Modes used in a typical week (car, motorcycle, taxi, bus, shared minibus, metro/tram, train, ferry, walking, cycling); for each chosen mode, trips per week (1–70) and km per trip (0.1–1000). Car only: fuel (petrol, diesel, LPG, non-plug-in hybrid, electric); L/100 km (1–40) for fuels or kWh/100 km (5–60) for electric; usual occupants including the user (1–9). Everyone: short (<3 h) and long flights in the last 12 months (0–100 each) |

Behaviour decided by the owner on 2026-12-17: the first survey is required before the app opens, and every question offers "I don't know", so nobody is blocked and no answer is invented. Multi-choice questions also offer an explicit "None of these". One question per screen, with category and question progress computed over the questions currently asked, Back that keeps answers, and range or whole-number hints at the field. Unsent answers are kept encrypted on the device for the signed-in account, so the survey resumes after an interruption; they are removed on submit and sign-out. "Update your habits" on the Profile tab opens the survey prefilled with the latest submission (REQ-LOG-003). Not yet built: educational interludes and the mascot (their content and assets are separate tasks), and a measured completion time.

Approximately every 5–10 answered questions, present an optional, category-relevant educational interlude with the original mascot. Provide a visible Continue or Skip action; never block progress behind an animation or timer. Do not count an interlude as an answered survey question. A short fact should have a verified source, appropriate context and no unsupported numerical claims. Keep fact content versioned and localizable. The exact pacing and wording are subject to usability testing. A factual interlude must not reveal the expected answer or prime the next measurement question.

In the research experience, follow the approved protocol: common onboarding, measurement burden, reminders and feedback prompts across arms, with differences restricted to the authorized intervention. If educational content could affect the baseline, suppress it until the protocol permits it, or use identical neutral content in all arms as approved. Record relevant content versions and changes under the protocol. Do not independently introduce an experimental design difference through UX.

## 6. Consumption logging (DES-007)

Use category-specific dynamic forms, quick entry, repeat-from-history and favorites. Target 1–3 minutes for daily logging (REQ-LOG-001); measure actual completion time in a permitted usability pilot. Enforce the ordinary seven-day edit window through the backend, separately from deletion rights. Start with food and transport according to the approved phased scope; introduce other categories as their validated calculation and logging flows become available.

- Food: select a food or appropriate meal, provide a quantity or supported portion and relevant context. Use scientifically supported conversions and keep quantities editable. Do not turn environmental logging into calorie restriction, dietary scoring or pressure to eat less.
- Transport: select mode and relevant trip details such as distance or duration when supported; show the relevant units and only request additional details needed for the calculation.
- Other categories: use the methodology-approved quantities, units and activity boundaries. Avoid speculative input requirements before those modules are defined.

Suggested common flow: choose category → enter relevant activity details → review estimated or reported values → save → see confirmation and updated status. Quick logging should reduce repetitive data entry without silently inventing fields. Repeating a record or selecting a favorite creates a new draft with appropriate defaults; the user can edit date, quantity and other relevant details before saving. Do not clone IDs or accidentally duplicate saved records. Users must be able to inspect and correct prior entries.

Handle invalid input with a clear actionable message; unusual but plausible data may be confirmed under the methodology rules. Show explicit saving, saved, queued offline, sync failure and conflict states. Never present a queued record as confirmed server synchronization. Use server-supported idempotency and conflict handling rather than duplicating business logic in the client.

### 6.1 Food logging v1 (P1-02, 2026-12-21)

The Log tab shows one day, from today back to seven days ago, with "Add food" and that day's entries. The form asks for food (searchable, by survey group), date, meal or whole day, and grams or portions. Portions appear only for foods with a sourced size; the form says whether to weigh the food raw, cooked or as sold. Amounts in portions start as "estimate". Amounts above 1,500 g or 5 portions are confirmed first; these two limits are provisional. Without a result the app says why and never shows zero. After a connection failure the entry is kept on the phone (section 6.5). A change made elsewhere is loaded, not overwritten. If a whole-day total and a meal would count a food twice, the app offers to open the existing entry. Not yet built: purchase context and weekly food waste.

### 6.2 Trip logging v1 (P1-03, 2026-12-28)

"Add trip" sits next to "Add food" on the Log tab, and both kinds of entry share the day list. The form asks for the mode, the date and the distance in km. For a car it also asks for the fuel, the fuel or energy use per 100 km ("I don't know" is allowed and leaves the trip uncalculated) and the number of people including the user; a new car trip starts from the car described in the habits survey and says so. Motorcycles ask for the riders. Walking and cycling explain that their counted result is zero because they burn no fuel, without claiming a zero life cycle. Not yet built: flights, savings compared with another mode, favourite routes and routines (P1-03b and later).

### 6.2.1 Flights and comparison (P1-03b, 2026-12-30)

For a plane, the trip form asks for two airports and the cabin class instead of a distance. Airports are searched by city, name or code; the form says that a connection is logged as separate flights and that condensation trails and similar effects are not included. Walking and cycling offer an optional "How would you have travelled otherwise?". The answer is shown as "City bus instead: …" with the note that it is hypothetical and not subtracted from the footprint; Home does not show it. A car is offered only if the survey describes one.

### 6.3 History v1 (P1-05, 2026-12-29)

"History" on the Log tab lists every entry by day, newest first, with an All / Food / Transport filter; more entries load while scrolling. An entry older than seven days opens as plain text that explains why it can no longer change, with Delete as the only action. After a change the list keeps its place. Not yet built: showing earlier versions of a corrected entry and deleting many entries at once.

### 6.4 Favourites and routines v1 (2026-12-30)

An entry can be repeated or saved as a favourite; both open a filled form or a name dialog and log nothing by themselves. The star on the Log tab lists favourites; a tap opens the filled form, the pencil edits name, content and days. A favourite with weekdays is a routine: on those days the Log tab shows it under "Usual for this day" with Save and Edit, and says that it is not logged and not counted yet. An answered routine is not suggested again that day. Confirming keeps the "estimate" mark. After an error, forms scroll up to the message. Not yet built: reminders for routines, suggesting routines from past entries, and favourites with several foods.

### 6.5 Offline use v1 (2026-12-30)

Without a connection the app opens with the last answers of the server; Home, Log and History each say "No connection. Last updated: …". A day the phone knows nothing about is said to be unavailable, never shown as empty. A new entry or a confirmed routine is kept on the phone as "Waiting to be sent, not counted yet"; Home and Log show how many wait and lead to the list with "Send now". Waiting entries can be corrected and deleted. A refused entry stays with its reason until the user corrects or deletes it. From three days before the seven-day limit the app names the last day to connect. Signing out with waiting entries asks first. A connection is needed to change entries the server has, to edit favourites, to search airports and to see older history. Entries are sent only while the app is open.

## 7. Estimated inputs and result transparency (DES-008)

Clearly distinguish user-reported, measured, estimated and missing values. For an ML-estimated quantity, display an Estimate label, a short truthful explanation and an easy way to confirm or correct it. A confirmation of an estimate does not make it a direct measurement; preserve provenance as specified in the data model. If a model is unavailable or unreliable, use only the approved fallback and label its origin. If no justified value exists, display that an estimate is unavailable.

The calculation engine, not the presentation layer or ML model, determines emissions using the scientific methodology. Show the unit, period, relevant assumptions and supported uncertainty information in an expandable detail view. Do not manufacture a confidence percentage or precision. A calculated footprint is an estimate, not a direct measurement of emissions. Distinguish projected emissions and potential avoided emissions from actual recorded footprint. UI rounding must not change the precision stored by the backend.

## 8. Recommendations and feedback (DES-009)

Use approachable recommendation cards containing a title, actionable step, reason it is relevant, estimated carbon savings when scientifically supported, and feedback controls. Show up to three suitable daily recommendations (REQ-REC-001) and express supported savings in kg CO₂e and percentage against the same stated baseline/period; omit an invalid percentage. Account for cost and feasibility (REQ-REC-002). Keep primary action clear and offer details without forcing long reading. Do not imply that every recommendation is generated by ML; rules and approved scientific defaults may provide recommendations during cold start or fallback.

Only surface recommendations eligible under the scientific and feasibility rules. Estimated savings are conditional, not guaranteed. Where a savings estimate is unavailable, omit the number or explain its unavailability rather than inventing a value. Keep personalization explanations grounded in actual decision factors. Avoid shame, exaggerated impact claims, unsafe challenges, coercive nudges or environmental recommendations that compromise nutrition, safety or other basic needs.

Differentiate preference feedback, intention, self-reported implementation and subsequent logged consumption. An ignored card is not evidence of rejection or non-adoption. Do not mark a recommendation as implemented automatically when a user opens it or likes it. Feedback must be optional and easy to correct when permitted. Research-arm recommendation content, exposure and feedback follow `RESEARCH.md`; the mobile client must not infer or override assignments.

## 9. Notifications (DES-010)

Support user-configurable logging reminders (weekly default, REQ-CORE-002), weekly summaries and important application notifications. Ask for system notification permission in context; provide clear controls to adjust timing, frequency and opt out of optional notifications. Separate essential account/security information from optional engagement messages where technically appropriate. Use local time and avoid disturbing users during configured quiet periods. No guilt-based or streak-loss messaging, repeated pressure after dismissal, or unnecessary consumption details on a lock screen. Research reminders must follow the approved protocol and preserve comparable exposure across arms.

## 10. Original mascot and motion (DES-011–012)

The mascot is a recognizable CarbonLite character used in onboarding, educational interludes, selected recommendations and positive completion feedback. It should communicate encouragement and clarity, not supervise or judge the user. The character species, name, visual appearance, expressions and asset format remain undecided. Use original or properly licensed assets, and document ownership and attribution before release.

Use short animations and friendly transitions selectively. All essential information must remain available with motion disabled; animations must not delay saving or navigation. Mascot presence is optional on routine data-heavy screens and absent from the research panel. Provide accessible text equivalents for informative illustrations and mark purely decorative assets accordingly. Avoid manipulative attachment, emotional pressure or invented claims that the mascot is disappointed by user behavior.

## 11. Analytics experience (DES-013)

Provide daily, weekly, monthly and annual views (REQ-UX-004), category distribution, personal environmental goals and comparisons with the user's own history. Offer Turkish and global benchmarks only with comparable scope, period, population, units and cited sources (REQ-ACCOUNT-005); omit unsupported benchmarks. Suggest goals only for explicit user approval (REQ-ACCOUNT-004). Include non-monetary achievement badges (REQ-UX-007), rewarding constructive actions or engagement, never low food intake or competitive footprint reduction. Do not introduce a store, points, reward currency or coercive streak mechanics. Show units, time windows, coverage and missing-data states. Prefer simple trend lines and category bars or distributions with readable labels; provide textual summaries or accessible data alternatives. Do not compare unlike scopes, incomplete intervals or incompatible calculation versions without a clear caveat. If a baseline is zero or invalid, do not display a misleading percentage change.

Display forecasts separately from historical observations, with a label and supported uncertainty if available. Personal goals should be user-configurable and environmentally focused, not body, weight, calorie or food-restriction targets. Avoid ranking users by their footprint or interpreting individual estimates as evidence of research efficacy. Provide drill-down where the backend supports it; keep the primary view simple.

## 12. Localization and accessibility (DES-014)

Support Turkish and English, including application UI, validated educational content, recommendation explanations, error messages and meaningful accessibility labels. Use localization resources rather than concatenated or hard-coded strings. Apply locale-aware number, date and unit formatting; preserve canonical stored units and timestamps. Support text expansion without truncating essential labels. The user's language preference should persist and remain changeable.

Target WCAG 2.2 AA principles as an implementation design baseline where applicable to web and mobile; conformance must be tested, not claimed automatically. Provide sufficient contrast, readable text, platform-appropriate touch targets, screen reader labels and reading order, keyboard navigation and focus visibility for web, scalable text and reduced-motion behavior. Do not rely on color, animation or icons alone. Charts and mascot content must remain understandable with assistive technology. Validate common flows in both languages and themes, with large text and screen readers enabled.

## 13. Researcher web panel (DES-015)

Use the same visual brand and semantic tokens in a professional, mascot-free, data-oriented Flutter Web interface. Desktop-first responsive layout is a suggested implementation direction. The panel is a distinct authorized research experience, not an ordinary account profile. Enforce role and study scope on the server; hiding a button is not authorization. Follow researcher MFA, data isolation, pseudonymization, audit and export policies in the architecture and research documents.

Candidate views (only within approved permissions and protocol): study overview and enrollment status; baseline/intervention/endline period monitoring; data completeness and provenance; pseudonymous authorized records; approved filters and CSV/JSON exports with data dictionaries and version metadata. Do not expose unnecessary identifiers, unrestricted raw application data or assignment information to roles that should remain masked. Use aggregate displays when appropriate. Distinguish missing data from zero, and descriptive summaries from causal study results. No research collection, recruitment or intervention activation before the required approvals.

## 14. Shared component and state conventions

Suggested reusable components: app shell, primary/secondary buttons, category selector, form field with validation, progress indicator, footprint summary, estimate/provenance label, recommendation card, mascot interlude, chart with text alternative, loading/empty/error states and consent controls. Keep presentation separate from domain rules; use the approved Flutter feature-first architecture and state management. Consume typed API contracts and avoid reproducing scientific calculations in widgets.

Every data-dependent screen must account for loading, empty, partial, error, offline/stale and permission-denied states as applicable. Use plain-language localized messages and safe retry behavior. Destructive operations and consent withdrawal must explain their consequences without obstructing the user's choice; follow the approved retention and deletion process. Do not expose internal stack traces or sensitive data through UI messages.

## 15. Implementation and acceptance checks

The following checks are proposed implementation acceptance criteria, not completed test results. Link each implementation task to relevant existing requirement IDs after checking `REQUIREMENTS.md`.

| Area | Observable acceptance check |
|---|---|
| Navigation | Five destinations work; interrupted drafts are not silently lost. |
| Themes | System, light and dark settings work; critical controls remain legible. |
| Survey | Category progress, conditional routing, save/resume and skip-interlude actions work; measure 5–10 minute target. |
| Logging | Food and transport forms support authorized edits and repeated entries without duplicates; invalid/offline states are clear; measure 1–3 minute daily target. |
| Estimates | Provenance is visible, correction is possible, and unavailable values are not silently filled. |
| Recommendations | Reasons and conditional savings are accurate; feedback states remain distinct. |
| Notifications | Optional reminders can be configured and disabled. |
| Mascot | Original assets, sourced facts, skip support and reduced motion are verified. |
| Analytics | Daily/weekly/monthly/annual periods, supported benchmarks, scope, units, missing data and forecasts are clearly differentiated; approved goals and non-monetary badges work. |
| Accessibility | Core flows tested in Turkish and English, both themes, large text and assistive technology. |
| Research panel | Role isolation, scoped access, export rules and protocol consistency are tested. |

Use widget tests for interaction and state behavior, integration tests for critical flows, and human usability/accessibility checks for design quality. Establish phase-specific acceptance criteria in `ROADMAP.md`. Do not assert accessibility compliance or research readiness until the corresponding checks and approvals are complete.

## 16. Decision register

| ID | Approved decision |
|---|---|
| DES-001 | Modern, minimal, professional and environmental; refined with friendly Duolingo-inspired interaction principles. |
| DES-002 | Forest green, off-white and dark gray palette direction. |
| DES-003 | Light/dark themes, system-following and manual selection. |
| DES-004 | Five bottom tabs: Home, Log, Analytics, Recommendations, Profile. |
| DES-005 | Daily footprint, quick logging, category breakdown and personal recommendations on Home. |
| DES-006 | Category-based onboarding survey with progress and save/resume. |
| DES-007 | Category-specific dynamic forms, quick logging, repeat entries and favorites. |
| DES-008 | Estimate label, concise explanation and easy confirmation/correction. |
| DES-009 | Recommendation cards with action, rationale, estimated savings and feedback. |
| DES-010 | Configurable reminders, weekly summaries and important notifications. |
| DES-011 | Original mascot for surveys, education, recommendations and completion feedback. |
| DES-012 | Skippable, sourced, category-related mascot facts every 5–10 questions. |
| DES-013 | Daily/weekly/monthly charts, category breakdown, personal goals and historical comparisons. |
| DES-014 | Turkish and English, readability, contrast, screen reader support, text scaling and reduced motion. |
| DES-015 | Professional, data-oriented, mascot-free research web panel sharing the visual identity. |

## 17. Open design work and dependencies

Final color codes, typography, logo assets, mascot identity, illustration and motion specifications, exact screen layouts, survey microcopy, educational fact catalog and notification defaults are not yet approved. The examples and implementation suggestions in this document are provisional, not additional owner-approved decisions. Research-specific content exposure and timing require protocol review. Validate requirements traceability against the current authoritative requirements document before implementation. Dataset sourcing and model training are deferred to the appropriate development phase; the interface must support approved scientific and rule-based fallback behavior without waiting for trained models. No screen, asset, usability result or implementation is claimed to have been produced by this design document.

### Requirement traceability

DES-001–015 remain unchanged. Relevant SRS groups: REQ-CORE-001–007, REQ-ACCOUNT-003–005/007, REQ-LOG-001–006, REQ-REC-001–006, REQ-UX-001–012, REQ-PRIV-001–006, REQ-DATA-001–010, REQ-NFR-013, REQ-RES-001–015 and REQ-REL-006. Apply the relevant individual IDs per task; not all IDs apply to each screen.

**Revision 1.1 (2026-12-14):** restore explicit annual views, comparable benchmarks, badges, timing targets, goal approval, recommendation delivery/savings and weekly reminder default; retain the approved mascot direction and accessibility safeguards.

**Revision note (2026-12-15):** tab labels aligned with REQ-UX-003 (Log, Analytics); the five destinations and DES-004 intent are unchanged.
