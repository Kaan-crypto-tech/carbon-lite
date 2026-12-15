# CarbonLite — Machine Learning Plan

| Field | Value |
|---|---|
| Version | 1.0 |
| Date | 2026-12-14 |
| Status | Owner-approved planning decisions; implementation and validation pending |
| Scope | Consumption estimation, recommendation ranking, consumption forecasting |
| Related documents | REQUIREMENTS.md, ARCHITECTURE.md, DATABASE.md, API.md, METHODOLOGY.md, RESEARCH.md, ROADMAP.md |

## 1. Authority and implementation principles

Consult this document before implementing ML features. REQUIREMENTS.md defines product scope; METHODOLOGY.md governs scientific accounting; RESEARCH.md governs study-specific intervention and data permissions. ARCHITECTURE.md, DATABASE.md and API.md define integration boundaries. Implement only the approved development phase. The technical examples below are proposed implementation guidance, not additional owner-approved requirements or demonstrated results.

ML supports activity estimation and recommendation selection; it never invents emission factors or replaces the scientific calculation engine. CarbonLite must operate without ML. Prefer the simplest model that passes task-specific validation, and avoid deep learning, GPU infrastructure, paid AI APIs and separate ML serving services unless a demonstrated need justifies an approved change. No training or inference success is assumed in this document.

## 2. Model objectives and boundaries

| Task | Inputs | Output | Non-ML fallback |
|---|---|---|---|
| Consumption estimation | Authorized survey, routines, historical activity and time context | Estimated activity quantity in a canonical unit, with provenance | Historical routines, survey estimates, sourced scientific defaults or unknown |
| Recommendation ranking | Eligible scientific candidates, context, prior feedback and approved personal features | Adoption probability or ranking score | Scientific rule-based ranking |
| Consumption forecasting | Historical activity, routines and calendar information available at forecast time | Future activity quantities for 7 and 30 days | Historical or seasonal naive forecast where justified; otherwise unavailable |

Maintain separate task contracts and model versions. Use category-specific consumption estimation models and shared training infrastructure; do not require a model for every individual food or activity. Forecast models may also be category-specific where justified. Shared models may use authorized personal historical features without disclosing other users' records. The scientific engine converts predicted quantities to kg CO2e under approved methodology and factor versions. Estimates, forecasts, measured data and reported data remain distinct.

## 3. Cold start and phased delivery (ML-003)

Start with onboarding responses, scientifically sourced defaults and rule-based personalization. Incorporate reliable personal history as it becomes available. The core application, including scientifically eligible recommendations, must not depend on model readiness.

In parallel, investigate suitable external datasets and collect separately authorized CarbonLite training data. External datasets must pass licensing, provenance, unit compatibility, representativeness and validation checks before use. If appropriate data cannot be found, continue with the non-ML system; do not substitute invented observations. An externally trained model is subject to the same deployment gates as an internally trained model. Research may proceed without ML where the approved protocol permits it.

## 4. Data sources and governance (ML-006, ML-007)

Training sources: verified external datasets and authorized CarbonLite user records. Synthetic data are for development and pipeline testing, not production training targets or evidence of real-world model performance. Ordinary development and test environments must not receive real participant data. Approved real-data model fitting and evaluation take place in a controlled, authorized environment, distinct from ordinary development/testing.

For each dataset record source, license/permission basis, collection dates, population/geography, units, measurement method, known biases, missingness, permitted purpose, retention policy, dataset version and checksum. External datasets from different populations must not be presumed representative of Turkish users. Avoid collecting precise location, browsing contents, messages, AI prompts or unnecessary sensitive attributes. Minimize features and use age-appropriate permissions and safeguards; participation in research is not consent to shared training.

Use verified measurements and quality-checked user reports as eligible quantity targets, with their provenance preserved. A user-confirmed estimate must not silently become a measured target. Exclude model-generated quantities, scientific defaults and unverified imputations from ground-truth labels. Missing records are not zero. Confirmed zero is a valid observation when scope is known. Correct unit errors without losing original provenance; quarantine invalid records rather than silently overwriting them.

Use `private.training_datasets` and `private.model_versions` as specified in DATABASE.md. Maintain versioned, minimized, de-identified datasets with separately protected lineage where required for withdrawal. Pseudonymous data are still potentially identifiable. Recheck authorization before dataset extraction and training. Withdrawal blocks future use and triggers the approved dataset removal/rebuild and model impact review. Exact retention and retraining/retirement obligations must be approved before collecting or training with personal data. Do not store personal datasets, secrets or identity mappings in Git.

## 5. Feature engineering and target definitions

Use a versioned feature contract per task, including field names, units, types, missing-value handling, valid ranges, availability time and authorization basis. Fit preprocessing only on training partitions. Reuse the same transformation code for training and inference. Keep input feature provenance and missing indicators when justified. Avoid unnecessary feature engineering until baseline evaluation shows a need.

| Feature family | Examples | Restrictions |
|---|---|---|
| Survey/profile | Declared routines, transport modes, household context | Only relevant authorized fields |
| Historical activity | Prior recorded quantities, rolling summaries, frequency | Use data available before prediction; distinguish estimates |
| Calendar | Day of week, known holidays, season | No future observations as predictors |
| Recommendation context | Candidate category, supported savings, feasibility, previous deliveries | Use only science-approved candidates and context available at ranking time |
| Feedback | Prior preference and self-reported adoption | Separate variables; missing feedback is not negative |

Consumption targets are activity quantities, not emission factors. Example targets: food mass in kg by food group, transport distance in km by mode, electricity in kWh, water in liters and waste mass in kg. Use appropriate canonical units for other categories. Do not treat heterogeneous quantities as interchangeable. Respect period and scope reconciliation defined in METHODOLOGY.md.

Forecast targets are future logged or measured activity totals for a defined scope and horizon, with completeness checks. Do not use forecasts as actual consumption records. Overlapping forecast windows require leakage-aware evaluation.

Ranking targets are observed self-reported adoption for delivered candidates with an eligible follow-up window. Record delivery, impression, preference, adoption and subsequent activity separately. An unanswered recommendation is not a negative training label. Adoption is not verified behavior change or realized carbon savings. Define relevance labels and evaluation eligibility before fitting.

## 6. Candidate algorithms and selection (ML-001, ML-002, ML-005)

Use Python and scikit-learn-compatible algorithms. Evaluate the following candidates on equivalent valid partitions; exact library versions and hyperparameters remain implementation decisions.

| Task | Baselines | Candidate ML approaches |
|---|---|---|
| Consumption estimation | Sourced averages, personal historical averages/medians, simple regression | Random Forest regression, gradient boosting regression |
| Recommendation ranking | Deterministic feasibility/savings rule, simple logistic model | Random Forest classification, gradient boosting classification; rank eligible candidates by validated scores |
| Forecasting | Last valid period, historical mean, seasonal naive forecast | Lag-feature regression, Random Forest, gradient boosting |

These are candidates, not predetermined winners. Prefer simpler models if improvements are negligible or maintenance cost is excessive. Use bounded hyperparameter search on validation data only. Keep random seeds, preprocessing, split definitions and software versions reproducible. Evaluate non-negative quantity constraints and avoid unphysical outputs. Any clipping or transformation must be documented and included in evaluation; invalid inference falls back safely.

## 7. Recommendation ranking and safety (ML-004)

1. Generate scientifically valid recommendation candidates from the approved catalog and methodology.
2. Apply age-appropriate safety, relevance, feasibility, cost and context filters before ranking. Do not promote restrictive eating, unsafe behavior, shame or advice outside participant control.
3. Estimate probability of self-reported adoption for eligible candidates when a validated model exists.
4. Combine adoption probability with supported carbon-saving potential, feasibility and cost using a documented, versioned ranking rule (REQ-REC-002). Cost may act through a justified eligibility constraint or scoring component; document how all three required criteria influence ordering.
5. Deliver up to the approved number of suitable daily recommendations, respecting research arm constraints. Do not fill empty slots with unsafe or unsupported suggestions.

A possible scoring design is adoption probability multiplied by comparable supported scenario savings, with documented feasibility and cost constraints or scoring adjustments, and a deterministic tie-breaker. This is illustrative, not an approved weighting formula. Normalize incompatible time horizons before comparing savings, and define treatment of candidates without a supported numerical estimate. Do not equate predicted or reported adoption with actual savings. Do not deduct counterfactual savings from the footprint. Keep preference and adoption separate; engagement alone is not the optimization objective. The generic research arm must not receive participant-specific ML ranking unless explicitly authorized by the final protocol.

Logged feedback is affected by which candidates were previously shown and at which positions. Offline metrics from exposed candidates do not establish performance for all unseen candidates. Do not label unseen items as irrelevant. Document exposure bias and label availability; use an authorized prospective evaluation if needed before claiming improved adoption. Do not introduce uncontrolled experimentation during the research study.

## 8. Evaluation design and leakage prevention (ML-008)

Define train, validation and untouched test partitions before training. Use user-grouped splits for generalization to new users, chronological splits for predicting future activity of existing users, and rolling-origin evaluation for forecasts as appropriate. Preserve time order within each user and prevent overlapping target windows from leaking across boundaries. Fit imputation, encoders, scalers and feature selection only on training data. Use validation data for tuning and selection; do not repeatedly tune against the final test set. Report cold-start and known-user performance separately when relevant.

For estimation, test on eligible observed quantities with realistic missingness scenarios; simulated masking does not prove performance under naturally missing data. For forecasting, evaluate 7-day and 30-day horizons independently, with clearly specified forecast origin, scope and completeness. For ranking, group candidate evaluation by user/delivery context and respect exposure and time ordering. If relevance labels for an adequate candidate set are unavailable, mark ranking metrics unavailable rather than invent negatives or scores.

## 9. Metrics and evidence (ML-009, ML-010)

| Task | Metrics | Interpretation |
|---|---|---|
| Consumption estimation | MAE and RMSE in the target unit | Lower is better; RMSE is more sensitive to large errors |
| Forecasting | MAE and RMSE per category and horizon | Compare against naive forecasts over identical valid windows |
| Recommendation ranking | Precision@3, NDCG@3, self-reported adoption rate | Evaluate only with defined relevance, eligible exposure and feedback coverage |

MAE = mean absolute difference between prediction and eligible observed target. RMSE = square root of mean squared prediction error. Do not pool incompatible physical units into one error metric. Precision@3 measures relevance among the first three ranked candidates; NDCG@3 measures discounted ranking quality relative to an ideal ranking. Define treatment of short candidate lists and unavailable/zero ideal gain before evaluation. Adoption rate uses a prespecified denominator of eligible delivered recommendations; disclose missing feedback separately and report response coverage. Never count missing reports automatically as non-adoption. Where ranking probabilities are used, inspect calibration with an appropriate metric or reliability analysis as supporting evidence.

Compare all candidates with appropriate simple baselines on the same split. Report number of users, observations, dates, category coverage, provenance mix, missingness, subgroup/context performance where sample size permits, and uncertainty in performance differences where supported. Do not fabricate a percentage accuracy for a regression task.

Determine minimum dataset size per task/category using learning curves, diversity, label quality, coverage and stable validation results. Before confirmatory evaluation, document the numerical acceptance thresholds, minimum coverage, acceptable errors, required improvement over baseline and any tolerances for subgroup degradation. No universal minimum record count or success percentage is approved. If evidence is insufficient, retain fallback and report the blocker.

## 10. Activation gates (ML-011, ML-013)

A candidate may be activated only after manual approval and all applicable checks:

- Dataset authorization, provenance, coverage and quality verified.
- Evaluation plan and thresholds set before final testing; independent evaluation completed.
- Required baseline improvement and reliability criteria satisfied.
- Physical validity, relevant safety constraints and failure modes tested.
- Feature compatibility, artifact integrity, inference latency and fallback tested.
- Model metadata, limitations and approval recorded; research restrictions checked.

Keep models disabled by default until approved. Enable independently by task/category; one successful model does not authorize the others. Reject candidates that fail any mandatory gate. If input coverage is insufficient, features are incompatible, values are outside supported conditions, inference times out or fails, or output violates domain rules, use the appropriate scientific default, historical baseline or rule-based recommendation. If no defensible fallback exists, return unknown/unavailable. Do not present unsupported numerical confidence intervals. User-visible reliability and provenance must describe actual evidence, not arbitrary model confidence.

## 11. Serving architecture and integration

Follow ARC-015: server-side inference in an isolated FastAPI backend module; independent training process in the monorepo `ml/` directory. No public training API or training on request threads. Use bounded inference and load only trusted, integrity-verified, approved artifacts. Treat unsafe deserialization formats as restricted to trusted internal artifacts; never load user-supplied model files. Cache only appropriately scoped results and invalidate on relevant data or version changes.

```mermaid
flowchart TD
    D[Authorized data] --> P[Versioned feature preparation]
    P --> T[Independent training and evaluation]
    T --> G{Manual approval and gates}
    G -->|Pass| V[Approved model registry]
    G -->|Fail| B[Keep baseline]
    V --> I[Backend inference module]
    I --> Q[Quantity or ranking output]
    Q --> S[Scientific engine or eligible recommendation ranking]
    I -->|Invalid or unavailable| B
    B --> S
```

Suggested minimal contract: model task/key, model version, feature schema version, prediction timestamp, target unit or ranking score, input scope, provenance, reliability/availability status, fallback reason and applicable methodology version. Internal prediction metadata must not expose another user's features or sensitive model inputs. API consumers receive typed outputs and explicit forecast/estimate labels through existing API groups; do not add standalone ML endpoints unnecessarily.

## 12. Monitoring, retraining and release (ML-012, ML-015)

Monitor inference failures, input missingness, unsupported contexts, latency, drift indicators and actual error when eligible observed outcomes become available. Track recommendation delivery and self-reported feedback separately. Use minimized operational metrics and approved logging only. Trigger retraining review when sufficient new authorized data accumulate or verified performance degrades; avoid per-record retraining. Exact trigger thresholds and monitoring cadence remain open until data and deployment context are known.

Train new versions independently, evaluate against current active model and baselines, and require manual promotion approval. Record training dataset version/checksum, code revision, feature schema, algorithm, parameters, seed, dependency versions, split definitions, metrics, limitations, approval and artifact checksum. Never overwrite a model version in place. Switch active versions atomically and support tested rollback to a compatible approved model or fallback. Research deployments pin their approved model/algorithm versions and cannot inherit general production updates automatically.

## 13. Explainability (ML-014)

Explain the actual contributing factors in accessible Turkish and English: for example, a forecast based on recorded weekday commute routines, or a recommendation selected because a declared feasible alternative has supported savings. Use faithful rule traces and appropriate model explanation methods where needed; global feature importance is not a causal explanation of an individual prediction. Do not fabricate reasons or reveal sensitive attributes. Show whether a value is reported, estimated or forecast, and whether a fallback was used. Complex explainability dashboards are not required initially.

## 14. Research constraints and reproducibility

RESEARCH.md is authoritative for experiment arms, eligibility, outcome definitions and study permissions. ML is not a prerequisite for the primary research. Freeze model, feature, recommendation, methodology and factor versions as required by the approved protocol. No cross-arm personalization leakage, unauthorized shared training, or changes to intervention algorithms based on interim outcomes. Any amendment requires documented approval. Research consent, shared training consent and telemetry remain independent. Do not use study outcomes to tune a model and then report the same observations as independent validation. Research estimates must preserve provenance and cannot silently replace observed quantities in primary outcome analysis.

## 15. Implementation sequence and tests

| Stage | Deliverable | Exit evidence |
|---|---|---|
| Phase 1–3 | Scientific calculation and rule-based personalization; provenance-aware logging | Core features work with ML disabled |
| ML preparation | Dataset inventory, authorization, feature contracts, baseline pipeline | Reproducible preparation and eligibility tests |
| ML estimation | Category-specific candidate estimation models | Approved evaluation and fallback tests per category |
| ML ranking | Candidate eligibility and adoption-aware ranking | Ranking/feedback evaluation and safety gates |
| ML forecasting | 7/30-day forecasting | Independent horizon evaluation and clear labels |
| ML operation | Registry, promotion, monitoring and rollback | Manual approval, integration and regression tests |

Research may run in parallel subject to its own gates. This is a dependency guide, not an approved schedule. Do not create every pipeline or model in the foundation phase.

Required tests: missing vs confirmed zero; unit and scope validation; exclusion of estimated targets; consent and withdrawal filtering; no user/time leakage; feature parity; deterministic baseline and reproducible split; candidate eligibility; absent feedback handling; ranking metric edge cases; 7/30-day horizon boundaries; artifact integrity; invalid predictions; unavailable model fallback; version pinning; promotion authorization; rollback; research arm isolation; and no personal data in logs or Git. Use synthetic fixtures for development tests. Record actual test results and unexecuted checks, not assumed success.

## 16. Owner-approved decision register

| ID | Decision |
|---|---|
| ML-001 | Category-specific consumption models with common training infrastructure |
| ML-002 | Compare simple statistical, Random Forest and gradient boosting candidates; select the simplest adequate model |
| ML-003 | Scientific and rule-based cold start; parallel training on suitable external and authorized user data |
| ML-004 | Predict adoption probability and rank with scientific savings and feasibility |
| ML-005 | Compare statistical and ML forecasts using history, routines and calendar context |
| ML-006 | Verified external and authorized user datasets; synthetic data for development/testing |
| ML-007 | Verified measurements and appropriate user records as targets; estimates are not ground truth |
| ML-008 | Task-appropriate user- and time-based splits |
| ML-009 | MAE/RMSE for consumption; Precision@3, NDCG@3 and adoption rate for ranking |
| ML-010 | Model-specific data sufficiency based on learning curves, quality, diversity and validation |
| ML-011 | Manual activation after predefined performance, data quality and reliability gates |
| ML-012 | Retrain when sufficient new data or performance degradation warrants it |
| ML-013 | Scientific defaults, history or rules as fallback; no estimate without suitable data |
| ML-014 | Plain-language explanations based on actual contributing factors |
| ML-015 | Validate, version and manually release; support rollback and freeze research versions |

## 17. Traceability and open decisions

| Area | SRS requirements |
|---|---|
| Tasks, algorithms and cold start | REQ-ML-001–004, REQ-ML-007–008, REQ-ML-014 |
| Features and authorized training | REQ-ML-005–006, REQ-PRIV-005 |
| Evaluation and activation | REQ-ML-009, REQ-ML-012 |
| Serving and lifecycle | REQ-ML-010–011, REQ-ML-015; ARC-015, DB-015 |
| Explanations | REQ-ML-013 |
| Research version control | REQ-RES-013; RESEARCH.md |

Open before real-data training or relevant activation: verified external datasets and licenses; permission/retention/withdrawal policy; exact features and target windows; ranking formula and relevance/feedback definitions; dataset sufficiency criteria and numeric performance gates; split ratios and tuning budgets; dependency versions and artifact format; monitoring thresholds and cadence; latency budgets; research model status. These are not implicitly approved by the decision register. Resolve with project-owner approval and appropriate scientific/privacy review before the affected activity. Verify traceability against the committed full SRS. This document is a plan, not a trained model, verified dataset, implemented pipeline or performance report.

**Reconciliation note (2026-12-14):** phase terminology and the explicit cost criterion aligned with ROADMAP.md and REQ-REC-002; ML-001–015 and validation decisions unchanged.
