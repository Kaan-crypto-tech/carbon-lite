# CarbonLite Scientific Research Protocol

**Status:** Planning draft — not approved for participant recruitment or data collection

**Document language:** English

**Protocol version:** 0.2

**Last updated:** 2026-12-14

**Related requirements:** `REQ-RES-001` through `REQ-RES-015`, `REQ-DATA-*`, `REQ-CALC-*`, `REQ-SCI-*`, `REQ-REC-*`, `REQ-PRIV-*`, `REQ-ML-*`

## 0. Document authority and implementation rules

This is a planning protocol, not authorization to recruit or collect participant data. `REQUIREMENTS.md` governs approved product requirements; this document governs study-specific scientific design. `ARCHITECTURE.md` and the approved roadmap govern implementation. Resolve conflicts with the project owner; do not silently override either document.

- **Approved for planning:** decisions explicitly recorded as approved in the decision register.
- **Proposed:** methodological candidates requiring owner and appropriate scientific review; not implementation mandates.
- **Open:** unresolved decisions. Do not invent values, default to an unapproved option, or silently convert proposals into decisions.
- **Release gate:** no real research enrollment, randomization or research data collection until all applicable approvals and validation checks pass. Use synthetic fixtures for development.
- Reference requirement and research-decision IDs in research-related implementation plans, tests and progress reports. Implement only the current approved roadmap phase.
- Keep research results separate from product analytics and ML training. Do not claim scientific validation, novelty or effectiveness without supporting evidence.

## 1. Purpose

This document defines the planning baseline for a TÜBİTAK 2204-D research pilot investigating whether CarbonLite's scientifically valid, personalized environmental recommendations affect estimated personal carbon footprints differently from general environmental recommendations in participants aged 15-18.

The protocol is separate from ordinary application use, optional telemetry, and voluntary shared-model training consent. No participant data may be collected before institutional, ethical, parental, and participant permissions required for the selected jurisdiction and study setting are approved.

This document does not claim that a result has been observed. It defines a preregisterable study framework and explicitly identifies unresolved decisions.

### 1.1 Scientific background and rationale

CarbonLite combines activity-based carbon-footprint estimation with environmental recommendations. The study is intended to test the incremental value of personalization rather than the effectiveness of the entire application against no intervention. A plausible mechanism is that recommendations tailored to participant circumstances may be more relevant and feasible, which may increase implementation and ultimately alter reported consumption. This is a hypothesis, not an established finding.

### 1.2 Literature review and research gap (pending verification)

Before protocol approval, conduct a documented literature search covering personal carbon calculators, personalized environmental feedback, adolescent pro-environmental behavior, digital behavior-change interventions, controlled trials, and self-report measurement validity. Record databases, search dates, queries, eligibility criteria, screening decisions, and an evidence table describing population, intervention, comparator, outcomes, duration, limitations and findings. Include contradictory and null findings. Verify all bibliographic details against original sources.

The candidate research gap is whether scientifically grounded personalized recommendations offer incremental benefit over equivalent general recommendations among high-school students using a matched-scope footprint application. This gap is unverified and must not be presented as a first-of-its-kind claim.

### 1.3 Candidate scientific contribution

The intended contribution is an experimentally controlled comparison with explicit measurement provenance, matched activity scope, and comparable interfaces, rather than merely building a calculator or using ML. The final novelty statement must be supported by the literature review.

### 1.4 Theoretical framework (proposed)

Evaluate relevance, perceived feasibility, opportunity, motivation and feedback as potential mechanisms. Proposed pathway: assignment to recommendation strategy → recommendation exposure → perceived relevance and feasibility → reported implementation → reported consumption → estimated footprint. Exposure and adoption are post-randomization variables and must not be used as ordinary baseline adjustment covariates in the primary causal comparison. Mediation analyses, if any, are exploratory unless separately prespecified and justified.

## 2. Scope and non-goals

### 2.1 In scope

- A two-arm randomized comparison of personalized and general recommendations.

- Baseline, interim, and endline carbon-footprint estimates.

- Recommendation impressions, preference feedback, and self-reported adoption.

- Category-level matched-scope consumption and footprint analysis.

- Missing-data, provenance, completeness, and uncertainty reporting.

- Privacy-preserving, pseudonymous research operations.

- Separate withdrawal and deletion procedures.

### 2.2 Out of scope

- Shared-model training as a condition of research participation.

- AI chat, bill OCR, automated screen-time collection, water-stress indicators, or on-device ML.

- ML as a prerequisite for the primary study.

- Making direct identifiers available to the researcher panel.

- Publishing or interpreting an intervention effect before the approved study has been conducted.

- Treating model estimates or self-reported recommendation adoption as direct measurements.

## 3. Research question

**Primary research question:**

Among 15-18-year-old participants using an Android carbon-footprint application for eight weeks, do personalized, scientifically valid daily recommendations produce a greater reduction in matched-scope estimated personal carbon footprints than equivalent general recommendations?

## 4. Primary and secondary hypotheses

### 4.1 Primary hypothesis

- **Null hypothesis (H₀):** There is no difference in baseline-adjusted mean matched-scope estimated personal carbon footprint between the personalized-recommendation arm and the general-recommendation arm over eight weeks.

- **Alternative hypothesis (H₁):** The baseline-adjusted change differs between the two arms over eight weeks.

The alternative hypothesis will be reported as two-sided unless an owner-approved, justified, and preregistered directional hypothesis is selected before enrollment.

### 4.2 Secondary hypotheses

The following are exploratory or confirmatory only after the primary analysis and multiplicity plan are approved:

1. The personalized arm has a higher self-reported implementation rate for delivered recommendations.

2. The personalized arm produces a larger category-level change in logged consumption where sufficient matched-scope data are available.

3. The personalized arm produces a higher combined preference-adoption score.

4. Data completeness and user-reported behavioral change differ between arms.

These hypotheses do not establish causality on their own. Self-reported adoption and missing consumption data remain separate outcomes.

## 5. Study design

### 5.1 Design type

The study will use a two-arm, prospective, randomized experimental design with a baseline period, an eight-week intervention period, and an endline period.

The approved planning decision is individual randomization. Participants will be assigned independently to the personalized or general-recommendation arm according to the protocol-defined randomization procedure.

Contamination is a recognized limitation because participants in the same class or school may communicate. The protocol must document recruitment settings and assess contamination as part of feasibility and protocol review.

### 5.2 Comparison groups

#### Personalized arm

Participants receive up to three daily recommendations selected from scientifically valid candidates and adjusted for approved participant circumstances, relevant living context, feasibility, cost, and prior feedback.

#### General-recommendation arm

Participants receive the same number of recommendations, with the same logging, analytics, reminder, and feedback interface, but without participant-specific personalization. The general recommendations must remain age-appropriate, evidence-based, feasible, and free of shaming or nutritionally harmful advice.

The two arms must differ only in the intervention component, unless a separate protocol amendment explicitly authorizes another difference.

### 5.3 Experimental control

A no-app or no-recommendation arm is not approved at this stage. Ordinary logging and generic recommendations can be compared through the two-arm design only if the protocol is able to account for reporting burden and attention effects.

If a separate control arm is selected later, it requires owner approval, ethics approval, and an updated sample-size calculation.

### 5.4 Randomization procedure (proposed; RD-13)

Candidate allocation is 1:1 using computer-generated permuted blocks with concealed, varying block sizes; consider class stratification only if the recruitment structure supports it. Assign after baseline completion and eligibility confirmation. Store assignment server-side, atomically and idempotently, with an auditable timestamp and algorithm version. Restrict allocation-list access; prevent prediction, manual reassignment and duplicate enrollment. Any exception requires documented protocol review. Participants may infer their group; do not claim participant blinding. Consider masked group labels for analysts until the analysis plan and data-cleaning rules are locked.

### 5.5 Bias and contamination controls (proposed; RD-14)

Use identical onboarding, reminders, measurement burden and feedback prompts. Record school calendar changes and relevant shared disruptions without collecting unnecessary identifiers. Use neutral instructions and standardized surveys. Assess cross-arm sharing of recommendations using a minimally intrusive approved question; do not exclude participants after randomization merely for suspected contamination. Report differential attrition, reporting bias, attention effects and possible baseline measurement reactivity. Avoid adjusting for post-randomization engagement in the primary model.

## 6. Participants

### 6.1 Population

- Age: 15-18 years.

- Initial platform: Android.

- Education setting: high-school participants.

- Language: Turkish and English, if both language versions are validated before recruitment.

### 6.2 Eligibility

Final inclusion and exclusion criteria will be approved after setting and permissions are defined. The minimum criteria must address:

- Participant age and grade level.

- Ability to give informed assent where required.

- Availability of parental or legal guardian permission.

- Institutional authorization.

- Ability to use a compatible Android device.

- Required exclusions for accessibility or safety reasons, if any.

### 6.3 Recruitment

Recruitment must use an approved institutional process and must not begin before the final protocol and permissions are active.

Participants may use ordinary application features independently of research. Invitation codes do not imply consent. An invitation code:

- controls study access;

- does not replace consent;

- must not permit access outside the intended participant population;

- must be validated on the server before research enrollment.

### 6.4 Planning feasibility estimate

The planning baseline currently assumes that one school may provide approximately two to three high-school classes, with approximately 15-20 eligible participants per class. This implies a planning range of approximately 30-60 enrolled participants before attrition and consent exclusions.

This is a feasibility range, not an approved sample size or a powered recruitment target. The final number remains contingent on minimum-effect assumptions, consent and eligibility, attrition, complete matched-scope data, and institutional approval.

## 7. 8-week study schedule

| Period | Planned duration | Activities |

|---|---|---|

| Screening and consent | Before baseline | Institutional verification, parental permission, participant assent or consent as applicable, eligibility check, invitation-code verification |

| Baseline | To be protocol-defined | Matched-scope consumption, footprint estimate, pre-test, and category completeness |

| Week 1 to 8 intervention | 8 weeks | Up to three suitable daily recommendations in the assigned arm, daily or routine logging, and separate preference/adoption feedback |

| Interim measurement | To be protocol-defined | Short survey, completeness check, and provisional matched-scope measurement |

| Endline | Final study period | Post-test and matched-scope final footprint estimate |

| Withdrawal/follow-up | Per approved retention plan | Stop research collection after withdrawal; preserve ordinary use and execute approved deletion or retention |

The exact baseline length, interim timing, and endline measurement window must be fixed in a protocol amendment or preregistration before enrollment.

### 7.1 Candidate measurement calendar (RD-05, RD-06)

Proposed, not approved: a seven-day baseline before randomization, an interim check at week four, and a seven-day endline during the final intervention week. Use comparable weekday/weekend coverage and the same measurement instruments. Keep intervention duration at eight weeks. Record exact study dates, school holidays, time zone, period boundaries, late-entry rules and allowed corrections before enrollment. Do not assume this calendar fits the competition deadline; verify the official timeline first.

## 8. Outcome definitions

### 8.1 Primary outcome

The primary outcome is the change in matched-scope estimated personal carbon footprint from baseline to endline:

**Primary change = endline kg CO₂e − baseline kg CO₂e**

The primary estimand and statistical model must be selected before enrollment. The proposed estimand is the between-arm difference in mean endline footprint adjusted for baseline footprint, expressed in a common time-normalized unit. A negative personalized-minus-general contrast indicates lower estimated emissions in the personalized arm. Raw change scores remain descriptive unless a change-score model is selected in advance.

Relative percentage change is a secondary or descriptive outcome. It may be reported only when the baseline and matched scope are valid and the baseline is non-zero.

The primary outcome is an estimate, not a direct physical measurement. The original and recalculated values must remain distinguishable under `REQ-CALC-007`.

### 8.2 Secondary outcomes

- Absolute and relative change by category.

- Change in matched-scope consumption quantities.

- Recommendation impressions.

- Preference feedback: like, dislike, or neutral response.

- Self-reported implementation status: applied or not applied.

- Follow-up consumption after a reported implementation.

- Number of delivered, viewed, dismissed, and completed recommendations.

- Data completeness and estimate provenance.

- Pre/post awareness or environmental-behavior survey scores, if validated and ethically approved.

Preference feedback and implementation status must remain separate variables. Missing feedback is not negative feedback.

### 8.3 Exclusions from primary claims

The primary analysis must not rely on:

- ML-produced emission factors.

- Missing values being interpreted as zero.

- Counterfactual savings being subtracted from actual emissions.

- Self-reported adoption being used as direct proof of behavior change.

- Post hoc changes to the primary outcome or hypothesis.

## 9. Measurement and provenance

The study will store, where authorized:

- participant-level pseudonymous research identifier;

- assigned experimental arm;

- study, protocol, methodology, and model versions;

- category-consumption records and units;

- matched-scope activity and calculation period;

- measured, approximate, scientific-default, and ML-estimated provenance;

- missingness and completeness status;

- estimated kg CO₂e and uncertainty metadata, when supported;

- recommendation impressions and feedback;

- self-reported adoption and subsequent consumption;

- protocol period and survey version.

Direct identifiers and identity mappings must remain outside the researcher-facing dataset.

`REQ-DATA-008` and `REQ-RES-008` require missing, measured, reported, and estimated data to remain distinguishable. A calculated result must never be presented as measured.

### 9.1 Measurement standardization (proposed; RD-15)

The primary outcome must use a common prespecified activity scope and time unit (candidate: kg CO₂e per participant per day averaged over equal-length windows). Nutrition and transport are candidate initial research categories, not an approved final research scope. Select categories based on validated measurement and intervention readiness. Define activity boundaries, units, factor sources, geographic applicability, allocation of shared activities, and double-counting rules in a versioned measurement specification.

For each category and window, record required observations, coverage, provenance and eligibility. Predefine a common category set for the primary comparison and minimum valid coverage; do not allow the primary outcome to silently change its category composition by participant, arm or period. Missing categories are missing, not zero. A participant-specific intersection may be evaluated as a sensitivity analysis with explicit reporting of scope differences. Fix aggregation, denominators, outlier rules, late entries and corrections before examining outcomes. Do not compare unequal exposure windows without prespecified normalization.

### 9.2 Measurement validation (proposed; RD-16)

Create reference calculation fixtures and independently verify arithmetic, units, factor applicability and questionnaire interpretation. Evaluate test-retest reliability or agreement with an appropriate independent reference where feasible and authorized. Quantify uncertainty and distinguish factor uncertainty from sampling uncertainty. Use standardized age-appropriate, non-judgmental prompts. No dietary restriction, calorie goals, weight tracking or pressure to alter eating is part of the study. Environmental recommendations must respect nutrition, autonomy, family constraints and accessibility.

## 10. Sample size and power

The final participant count is **not approved**.

The current planning feasibility range is approximately 30-60 enrolled participants in one school, subject to class availability, consent, eligibility, and institutional approval. This range is not a power calculation and must not be reported as a justified final sample size.

Before participant recruitment, a power or precision analysis must document:

- primary analysis model;

- randomization unit;

- minimum relevant effect size or target precision;

- expected within-participant variance;

- intracluster or repeated-measure correlation if class or school membership is included as an adjusted or sensitivity factor;

- number of participating institutions and expected recruitment size;

- expected attrition and loss to endline;

- expected proportion of usable matched-scope baseline and endline data;

- significance level and planned power;

- treatment of repeated measurements.

No participant count will be invented or justified solely by a target competition submission size.

The protocol must report the actual assumptions and should include sensitivity analyses. The study may proceed to an authorized pilot only after an appropriate feasibility and calibration plan is approved.

### 10.1 Feasibility versus confirmatory inference

The 30–60 participant planning range may be inadequate for modest effects. Do not assume a large effect merely to fit recruitment. Compute sample size from the approved estimand, meaningful effect, residual variance, baseline correlation, allocation, alpha, power and realistic missingness. If recruitment cannot support the target, consider a feasibility-focused pilot with precision intervals and explicitly limited claims, or revise recruitment subject to approval. A pilot is not proof of effectiveness and should not be relabeled as a powered confirmatory trial after observing results.

## 11. Statistical analysis plan

The detailed statistical plan is to be completed before final enrollment. The planning baseline is:

- report baseline comparability and missingness by arm;

- analyze according to the individual-randomization scheme;

- use baseline-adjusted outcome modeling for the primary comparison;

- account for repeated observations through a mixed-effects model or a justified alternative;

- report absolute effect estimate, confidence interval, and proportion or scale of missing data;

- use an intention-to-treat framework for the primary analysis if documented and feasible;

- predefine sensitivity analyses for missing data and scope exclusions;

- report all secondary outcomes with an appropriate multiplicity strategy;

- publish model assumptions, diagnostics, and protocol deviations;

- do not claim statistical significance as scientific or practical significance.

The planning power target is 90%. This is a provisional design target, not evidence that the study is adequately powered. The minimum practically relevant effect size has not been selected. The final power calculation must derive or justify an effect-size target before recruitment.

Final estimands, covariates, missing-data model, and robust-variance approach require approval and must be fixed before the first confirmatory analysis.

### 11.1 Missing data

Missing data must not be replaced by zero unless true zero is scientifically and empirically supported.

The analysis plan must:

- distinguish not logged, unknown, estimated, and true zero;

- report missingness by arm, category, and period;

- specify complete-case and multiple-imputation or justified inverse-probability approaches when assumptions support them;

- perform prespecified sensitivity analyses;

- disclose that estimates from missing logs are not direct measurements.

No result will be finalized from a method that silently imputes or deletes participation.

### 11.2 Candidate analysis specification (RD-07, RD-08, RD-17)

Proposed primary model: ANCOVA of endline footprint on assigned arm and baseline footprint, plus prespecified randomization strata if appropriate. Report the adjusted personalized-minus-general contrast in original units, a 95% confidence interval and a two-sided test at alpha = 0.05 (proposed). Evaluate residual assumptions, influential observations and the suitability of a prespecified robust alternative. A longitudinal mixed-effects model may be used for secondary weekly trajectories, with participant-level dependence and a justified time-by-arm specification. With very few classes, conventional cluster-robust inference may be unreliable; consult a statistician.

Define the intention-to-treat estimand and analysis population explicitly: analyze randomized participants according to assignment, regardless of adherence, subject to legally permissible data retention and prespecified missing-outcome handling. Report exclusions and withdrawal separately; complete-case analysis alone does not guarantee an ITT analysis. Do not condition primary inference on recommendation adoption. Prespecify missingness assumptions, imputation variables if applicable, sensitivity to departures from those assumptions, and multiplicity handling for secondary endpoints. Freeze the statistical analysis plan before enrollment and document amendments without inspecting treatment effects.

## 12. Intervention integrity

The general-recommendation arm must receive recommendations that are as usable and safety-checked as the personalized recommendations. Both arms must use:

- the same number of recommendation slots;

- the same visible saving unit and baseline conventions;

- the same feedback screens;

- the same logging burden when feasible;

- the same category, language, and accessibility controls;

- the same study period and reminder policy unless the protocol justifies a difference.

Personalization must not override scientific validity or age-appropriate constraints. ML ranking, if later activated, may rank eligible candidates only and must not invent emission factors or override suitability rules.

### 12.1 Intervention operationalization (proposed; RD-18)

Use a versioned recommendation catalog with eligibility rules, evidence references, category, language, feasibility constraints, safety flags and recommendation identifiers. Both arms use the same scientific and safety eligibility filters and available recommendation slots. The personalized ranking may additionally use approved context, activity patterns, feasibility, cost and prior feedback. The general ranking must not use participant-specific ranking signals beyond common safety and basic eligibility controls. Document the exact distinction so the comparison isolates personalization rather than recommendation quality or frequency.

Before approval, specify input variables, scoring or ranking logic, tie-breaking, repetition limits, feedback timing, fallback behavior and how the algorithm handles missing context. Never force three recommendations when no suitable candidates exist; log delivery shortfalls and evaluate exposure comparability. Do not introduce unsafe recommendations to equalize counts. Use synthetic matched profiles to verify that personalized ranking responds to approved inputs, general ranking does not, and both respect safety rules. Freeze catalog and algorithm versions during the study, except for documented safety-critical amendments.

## 13. Ethical, consent, and institutional requirements

The following requirements are mandatory gates before participant collection:

1. Institutional or school authorization.

2. Ethical or institutional review applicable to the selected setting.

3. Parental or legal guardian permission when required.

4. Participant assent or informed consent appropriate to age and legal status.

5. A clear explanation that research participation is separate from normal app use.

6. Independent withdrawal and retention/deletion options.

7. Protected identity mappings and pseudonymous research records.

8. Appropriate data-retention and deletion approval.

9. Data-protection and cybersecurity review.

10. Current TÜBİTAK 2204-D competition rules and institutional submission requirements.

No real participant data may be collected until all applicable gates are documented.

## 14. Privacy and data governance

Research participation, technical telemetry, and shared-model training are independent choices. Optional collection is off by default.

The research system must:

- use a separate research schema;

- use pseudonymous participant identifiers;

- separate direct identity mappings;

- restrict researcher-panel access;

- require least privilege and MFA for privileged research/admin access;

- export only consent-authorized pseudonymous variables;

- provide CSV, JSON, and data-dictionary exports;

- support withdrawal and approved retention/deletion workflows;

- preserve audit records required for protocol and security review;

- prevent direct identifiers from appearing in logs or exports.

These controls are intended to address `REQ-RES-001`, `REQ-RES-002`, `REQ-RES-003`, `REQ-RES-012`, `REQ-RES-014`, `REQ-PRIV-001`, `REQ-PRIV-004`, `REQ-PRIV-005`, and `REQ-PRIV-006`.

## 15. Data collection and export

The production research export will include only fields authorized by the final protocol and participant consent. A data dictionary must define:

- variable name;

- label;

- unit;

- permitted values;

- period;

- provenance category;

- missingness convention;

- calculation or questionnaire version;

- study-arm variable definition;

- derivation rules.

Exports must support participant withdrawal and approved deletion while preserving study-level auditability.

## 16. Method and model version control

The research protocol must prevent uncontrolled changes between study periods.

Before enrollment:

- freeze the emission-factor and methodology versions, or require an approved analysis-mapping plan;

- freeze the recommendation algorithm and safety-filter version;

- freeze the questionnaire and survey versions;

- document ML activation status;

- document whether shared model training is disabled, separately authorized, or unavailable;

- retain a change log for every approved protocol amendment.

A change in emission-factor methodology, model, or scoring rule must not be silently treated as participant behavior change.

## 17. Quality, safety, and validation

Before enrollment, the research deployment must pass:

- consent and invitation-code tests;

- parental/participant permission checks;

- randomization and assignment tests;

- unauthorized-panel-access tests;

- baseline/endline period-boundary tests;

- missing-versus-zero tests;

- unit-conversion and double-counting regression tests;

- factor-version and recalculation tests;

- withdrawal and deletion tests;

- CSV, JSON, and data-dictionary export tests;

- backup and restore tests;

- privileged MFA verification;

- logging and secret-exposure checks.

Synthetic and appropriately licensed data only may be used for development and testing.

### 17.1 Feasibility pilot and progression criteria (proposed; RD-19)

Before the main study, conduct synthetic end-to-end tests and, only with applicable approvals, a limited usability/feasibility pilot. Evaluate recruitment feasibility, consent comprehension, logging completeness, retention, recommendation delivery, contamination, participant burden, calculation reliability and export integrity. Set quantitative progression thresholds before the pilot starts; do not invent or retrospectively optimize thresholds. Define proceed, amend-and-retest and stop decisions. Keep pilot data separate from confirmatory data unless a prospective approved design explicitly permits inclusion.

## 18. Limitations and interpretation

The study has important limitations that must be disclosed:

- Carbon-footprint values are estimates based on activity data and versioned emission factors.

- Missing logs may require estimates or recontact and may introduce selection or reporting bias.

- Awareness, preference, and self-reported implementation are not direct measurements of consumption.

- Digital access, language, institution, and socioeconomic conditions may affect participation and outcomes.

- A randomized finding may support but cannot guarantee real-world effectiveness outside the study population.

- Cluster effects, contamination, compensatory behavior, and Hawthorne effects require assessment.

- A ML ranking result is relevant only if ML is validated and activated under separate requirements.

- Short follow-up may not establish durable behavior change.

The final report must disclose non-protocol changes, missing data, uncertainty, completeness, and limitations. It must not fabricate findings or alter hypotheses and outcomes after observing results.

### 18.1 Reporting and reproducibility

Report participant flow, recruitment dates, baseline characteristics, outcomes by arm, effect estimates with uncertainty, missing data, deviations and adverse or unintended consequences. Distinguish statistical evidence from practical relevance. Publish null or inconclusive findings without selective reporting. Where permitted, share the analysis code, data dictionary, synthetic example dataset, calculation and intervention version identifiers, and a reproducible environment specification. Do not publish identifiable or re-identifiable participant-level data. Register or timestamp the approved protocol and analysis plan before enrollment using an appropriate approved repository; public registration must not expose participant information.

## 19. Open decisions requiring approval

| ID | Decision | Options | Status |

|---|---|---|---|

| RD-01 | Randomization unit | Individual | Approved for planning |

| RD-02 | Participating institution and recruitment count | One suitable school; approximately 2-3 classes and 15-20 participants per class | Planning range; institutional verification required |

| RD-03 | Minimum relevant effect size | Owner and scientific review pending; no percentage or kg CO₂e target selected | Open |

| RD-04 | Final sample size and power | 90% planning power; require RD-01, RD-02, RD-03, attrition, variance, and data-completeness assumptions | Open |

| RD-05 | Baseline and endline window | Prespecify exact calendar/measurement boundaries | Open |

| RD-06 | Interim measurement timing | Prespecify short survey and interim footprint point | Open |

| RD-07 | Primary analysis model | ANCOVA candidate for primary endpoint; mixed-effects candidate for longitudinal analysis; approval pending | Open |

| RD-08 | Missing-data model | Complete-case, multiple imputation, or alternative sensitivity plan | Open |

| RD-09 | Permission and ethics authority | To be verified for the selected institution and jurisdiction | Open |

| RD-10 | Competition deadline and submission rules | Verify current official TÜBİTAK requirements | Open |

| RD-11 | Language readiness | Use only validated language interfaces in the study | Open |

| RD-12 | Model status | Generic/rule-based only unless ML validation and consent gates pass | Open |
| RD-13 | Allocation procedure | 1:1 concealed block randomization candidate; stratification to review | Proposed |
| RD-14 | Bias and contamination assessment | Neutral measurement and prespecified contamination assessment | Proposed |
| RD-15 | Measurement scope and valid coverage | Fixed categories, common unit, completeness thresholds | Open |
| RD-16 | Measurement validation | Reference fixtures, questionnaire validation, uncertainty | Open |
| RD-17 | Estimand and inference | Two-sided ANCOVA candidate; alpha, covariates and sensitivity plan | Proposed |
| RD-18 | Intervention specification | Catalog, ranking inputs, general comparator, fallback and validation | Open |
| RD-19 | Feasibility and progression | Pilot design, thresholds, separation from main study | Open |
| RD-20 | Literature and novelty | Verified evidence table, gap and theoretical framework | Open |
| RD-21 | Preregistration and reporting | Approved repository, analysis lock and disclosure plan | Open |

## 20. Requirement traceability

| Protocol area | Approved requirement IDs |

|---|---|

| Research participation and enrollment | `REQ-RES-001`, `REQ-RES-003`, `REQ-RES-014` |

| Separate research data and identities | `REQ-RES-002`, `REQ-PRIV-001`, `REQ-PRIV-005` |

| Groups, randomization, baseline, and periods | `REQ-RES-004`, `REQ-RES-005`, `REQ-RES-009`, `REQ-RES-010` |

| Outcomes and provenance | `REQ-RES-006`, `REQ-RES-007`, `REQ-RES-008`, `REQ-DATA-006`, `REQ-DATA-008`, `REQ-CALC-007` |

| Research panel and exports | `REQ-RES-011`, `REQ-RES-012` |

| Protocol and model version control | `REQ-RES-013`, `REQ-ML-015` |

| Reporting and limitations | `REQ-RES-015`, `REQ-SCI-007`, `REQ-SCI-010` |

| Scientific calculation integrity | `REQ-CALC-001` through `REQ-CALC-010`, `REQ-SCI-001` through `REQ-SCI-010` |

| Personalized and general recommendations | `REQ-REC-001` through `REQ-REC-006` |

| ML separation and validation gates | `REQ-ML-001` through `REQ-ML-015` |

| Security, privacy, and withdrawal | `REQ-PRIV-002` through `REQ-PRIV-006`, `REQ-RES-014` |

## 21. Protocol amendment and approval record

Changes to the research question, hypotheses, outcome, randomization, analysis, eligibility, duration, or privacy procedure require:

1. an owner decision;

2. an updated protocol version;

3. documented institutional/ethics review when required;

4. a change log;

5. corresponding requirement or test updates;

6. data-system validation before participant collection.

## 22. Scientific references and evidence register

No literature citations or current competition rules have been independently verified for this revision. Do not fabricate references or present the proposed research gap as established. Maintain a versioned evidence register with source identifier, complete citation, DOI or official URL, access date, claim supported, study design, population, limitations and relevance. Include verified emission-factor methodology, behavior-change literature, trial design and reporting guidance, statistical references, and current official TÜBİTAK and institutional rules. Record the scientific reviewer and approval date where applicable.

## 23. Protocol readiness checklist

- [ ] Literature review and novelty statement verified (RD-20).
- [ ] Final scope, measurement windows, completeness and validation approved (RD-05, RD-06, RD-15, RD-16).
- [ ] Intervention catalog and ranking specification approved (RD-18).
- [ ] Recruitment setting, sample size, randomization and analysis plan approved (RD-02–04, RD-07–08, RD-13–14, RD-17).
- [ ] Applicable permissions, privacy review and competition timeline verified (RD-09–10).
- [ ] Language and model readiness confirmed (RD-11–12).
- [ ] Feasibility plan and progression criteria approved (RD-19).
- [ ] Technical validation completed and protocol registered or timestamped (RD-21).
- [ ] Explicit authorization for participant recruitment and collection recorded.

## 24. Revision record

| Version | Date | Changes | Approval status |
|---|---|---|---|
| 0.1 | 2026-12-14 | Original planning baseline | Planning draft |
| 0.2 | 2026-12-14 | Clarified research question, added candidate methodological specifications, literature and novelty work, readiness checklist and implementation guardrails | Planning draft; new proposals not approved |
