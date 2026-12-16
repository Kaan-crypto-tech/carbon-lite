# CarbonLite — Scientific Calculation Methodology

**Version:** 1.0 — owner-approved methodological decisions; factor validation pending  
**Date:** 2026-12-14  
**Language:** English  
**Scope:** Personal consumption-based greenhouse gas footprint estimates across seven categories.  
**Related documents:** `REQUIREMENTS.md`, `RESEARCH.md`, `ARCHITECTURE.md`, `ROADMAP.md`.

## 1. Authority and implementation rules

This document specifies the scientific calculation approach, not a complete emission-factor database or a research protocol. Read it alongside relevant requirements before implementing any calculation. Cite methodology decision IDs (MET-001–MET-045) and requirement IDs in implementation plans and tests. Do not interpret the approval of a method as approval of a numerical factor, conversion table, dataset, or research outcome. Do not silently resolve conflicting requirements; record the conflict and obtain owner approval. `RESEARCH.md` governs study-specific scope, measurement windows, eligibility, missing-data analysis and methodological freezing.

Implement a deterministic shared calculation engine with small category-specific modules. Prefer straightforward formulas and verified data over unnecessary complexity. Food and transport are the first working prototype categories; add the remaining categories in accordance with the approved roadmap. Advanced features are staged, not all required in the first prototype. Never invent factors, use an LLM to generate scientific values, or present estimates as direct physical measurements.

## 2. Scientific standards and factor selection

- **MET-001:** Use IPCC AR6 GWP100 as the reference standard. For gas-specific masses, convert each gas to kg CO₂e using the applicable AR6 characterization factor. Do not multiply an already characterized CO₂e factor by GWP again. Document the GWP basis, including any relevant methane convention. Where a legacy factor cannot be converted because gas-level data are unavailable, flag the incompatibility; do not silently relabel it as AR6.
- **MET-002:** Prioritize Türkiye-relevant factors; use international sources when local data are insufficient. Select reliable local, national, regional, then global data when comparable in scope and quality. Geographic proximity alone does not establish suitability.
- **MET-003:** Evaluate freshness by category and monitor new sources. Grid, fuel and waste-system data may require different review schedules from product LCA data. Record reference year and review date; do not impose a universal expiry date.
- **MET-004:** Choose the scientifically best applicable factor when multiple sources exist. Assess boundaries, functional unit, geography, technology, period, GWP basis, transparency, uncertainty and licensing. Do not average incompatible factors or automatically choose the lowest value.
- **MET-005:** Validate with independent manual calculations, automated tests and suitable published reference examples. External scientific review is useful but not made a general software release prerequisite by this decision; research-specific approval requirements remain applicable.

Use relevant IPCC guidance, GHG Protocol principles, life-cycle assessment literature and appropriate official or peer-reviewed datasets. CarbonLite estimates a selected personal footprint; it is not a certified inventory, offset verification system, or exhaustive assessment of every environmental impact.

## 3. Common calculation contract

For each activity component with compatible quantities and factor:

```text
E_component [kg CO2e] = normalized_activity_quantity × emission_factor
E_total = sum(unique attributable emission components)
```

For uncharacterized gas-specific masses only:

```text
E_CO2e = sum(mass_gas_kg × GWP100_AR6_gas)
```

Normalize quantities to the factor denominator (kg, litre, kWh, passenger-km, item, hour, etc.). Reject dimensionally incompatible inputs. For a valid shared component, multiply by its individual allocation fraction; shares must reconcile with the underlying quantity. Preserve original inputs, normalized amounts, units, timestamps/periods, provenance, factor and method versions, and component identity. Record the boundary and completeness status of each result. Category display totals may overlap when explicitly linked; the overall footprint must not.

### 3.1 Factor and default-value registry

Maintain central versioned tables, not duplicated constants in category code. A factor record includes a stable ID, version, value, numerator/denominator units, activity classification, geography, reference year, source citation and locator, system boundary, GWP basis, methodology, uncertainty if known, license, applicability notes, review status and approval metadata. Conversion/default records also include value, unit, context, source and version. Unknown metadata must be explicit; critical missing metadata prevents production approval.

Workflow: identify source → check scope, units, scientific quality and licensing → independently verify → approve immutable version → regression test → activate. Archive superseded versions; support reproducible historical calculations and separately labeled recalculations. No unapproved factors in production. Synthetic factors are allowed only in clearly isolated tests.

### 3.2 Provenance, overlap and time

Distinguish measured, user-reported, approximate, scientific-default, validated ML-estimated, missing and true-zero information. Preserve the original estimate when a user confirms or corrects it. Use verified measurements first for matching periods and scope. A utility bill in monetary units is not a physical measurement; convert only with appropriate tariffs and billing details. Otherwise use a supported estimate or mark missing.

Use canonical activity/component IDs and explicit links between categories. Match scopes and periods before replacing or reconciling estimates. Allocate weekly/monthly totals using documented patterns or evenly where unavailable; allocations must conserve totals. Recalculate affected analytics after edits without silently changing historical methodology versions. Shared household allocations follow approved category-specific requirements and use equal shares when no better permitted basis exists.

## 4. Food (MET-006–MET-010)

**Boundary (MET-006):** Include supported production, processing, transport, packaging and retail stages. Exclude home cooking from the initial food calculation; account for its household electricity/fuel in energy. Exclude downstream waste treatment from food. Check supplied factors for embedded stages before adding anything.

**Portions (MET-007):** Support sourced food-specific standard portions, user-defined portions and direct gram entry as alternative inputs. Convert to mass internally. Record portion source, raw/cooked/edible basis and conversion version. Do not assume a raw-mass factor applies to cooked mass without a supported conversion. This is environmental accounting, not dietary targets or calorie restriction.

```text
food_mass_kg = portion_count × portion_mass_g / 1000
E_food = sum(food_mass_kg × compatible_food_factor)
```

**Prepared meals (MET-008):** Offer documented standard recipes, editable ingredient quantities, custom recipes and verified prepared-meal factors. For recipe-based estimates, normalize ingredient quantities to the consumed share of the recipe using a supported yield/serving basis; sum ingredient emissions. Alternatively use a compatible meal factor per serving or kg. Never add both complete estimates. Store recipe version and assumptions.

**Procurement (MET-009):** Origin, seasonality, packaging and purchase context may change a calculation only when reliable, compatible evidence supports a factor substitution or non-overlapping adjustment. Otherwise retain the applicable general factor and use these fields only in evidence-supported recommendations. Do not assign arbitrary local/imported or seasonal percentage bonuses.

**Food waste (MET-010):** Attribute upstream production emissions to food and treatment emissions to waste through the same canonical activity. Count consumed and discarded food upstream only once: add discarded mass if excluded from consumption records, but not if already represented by purchased mass. If overlap cannot be resolved, flag incompleteness rather than guess. Weekly waste estimates may be allocated across the period according to the common rules.

Support meal-based or daily-total logs without duplicate counting, and the existing food classification requirements. Never turn environmental recommendations into nutritionally harmful advice.

## 5. Transport (MET-011–MET-015)

**Boundary (MET-011):** Use well-to-wheel (WTW) operational energy supply and use emissions, excluding vehicle manufacturing and transport infrastructure initially. Select factors with compatible boundaries; do not add upstream factors to an already WTW factor.

**Private vehicles (MET-012):** Prefer actual matched fuel consumption, then vehicle-model data, then vehicle-class averages. Store fuel type, distance and occupancy. For a trip shared by occupants, allocate vehicle emissions by positive passenger count in accordance with requirements.

```text
fuel_L = distance_km × consumption_L_per_100km / 100
E_vehicle = fuel_L × EF_fuel_WTW
E_individual = E_vehicle / occupancy
```

Measured trip fuel overrides distance-derived fuel. Use compatible units for non-liquid fuels. For hybrids, sum separate measured or supported fuel and electricity components, not overlapping total vehicle factors.

**Public transport (MET-013):** Use mode-specific and preferably city-specific passenger-km factors. Otherwise choose a suitable national or international factor. A passenger-km factor already allocates occupancy; do not divide by passenger count again.

```text
E_transit = passenger_distance_km × EF_kgCO2e_per_passenger_km
```

**Aviation (MET-014):** Use supported flight distance and cabin-class factors. Report base greenhouse gas emissions in the primary footprint; report non-CO₂ climate effects as a separate, clearly labeled indicator only when a defensible method exists. Do not add this indicator to the GWP100 inventory total. Document distance conventions and any supported adjustments; do not apply a universal multiplier without evidence.

**Electric vehicles (MET-015):** Multiply electricity consumption by an appropriate period/location grid factor consistent with the WTW scope. Account for charging losses only if the input measures energy before losses rather than grid draw: battery-side energy divided by charging efficiency gives grid-side energy. Use a verified efficiency or mark uncertainty/missingness rather than inventing a value. Separate home-charging components from already-counted household energy.

Walking and cycling have no motor-fuel operational emissions within this boundary; this does not imply zero full life-cycle footprint. Alternative travel savings are a separate scenario, not a deduction from actual footprint.

## 6. Energy (MET-016–MET-020)

**Electricity (MET-016):** Select a national or reliable regional grid factor appropriate to the consumption period. Document whether the denominator is generated or delivered electricity, and whether upstream emissions and distribution losses are included. Add components only when scientifically supported and not already embedded.

```text
E_grid = grid_electricity_kWh × EF_grid_per_kWh
```

**Heating (MET-017):** Include supported fuel production, distribution and combustion. Support natural gas, coal, wood, LPG, electricity and district heating. Convert physical fuel quantities using compatible sourced calorific values only when necessary; distinguish higher/lower heating value conventions. Avoid assuming biomass emissions are universally zero; use a documented biogenic-carbon treatment. District heat uses a compatible delivered-heat factor; electric heating is already electricity consumption.

**Appliances (MET-018):** Prefer measured consumption, then model-specific data, then device-type averages. Use power × duration only when representative of the operating mode; consider sourced duty cycles where necessary.

```text
estimated_kWh = average_power_W × duration_h / 1000
```

**On-site solar (MET-019):** Account separately for imported grid electricity and self-consumed solar electricity. Use an appropriate life-cycle solar factor per kWh. Do not count exported electricity as household consumption or automatically subtract avoided grid emissions. Avoid treating self-generation as zero by default.

**Reconciliation (MET-020):** A reliable physical bill or meter total takes priority for its matching scope; appliance estimates explain distribution and support recommendations. Where no total is available, use non-overlapping estimates. If a bill includes charging, devices or water heating, link those components rather than adding them to the overall total. Distinguish import, self-consumption and export when generation exists. Do not fabricate disaggregation when device estimates exceed measured totals; flag inconsistency.

## 7. Water (MET-021–MET-025)

**Tap water boundary (MET-021):** Include supported abstraction/supply, treatment, distribution and applicable wastewater treatment. Use separate compatible quantities for supplied water and wastewater unless a combined factor already covers both. Do not assume all supplied water becomes wastewater without a supported basis. Hot-water heating remains in energy.

```text
E_water = supply_m3 × EF_supply + wastewater_m3 × EF_wastewater
m3 = litres / 1000
```

**Geography (MET-022):** Prefer municipality/water utility data, then national data, then suitable international data.

**Activity estimates (MET-023):** Prefer measured volume, then device/plumbing-specific data, then sourced scientific averages. Shower/tap volume can be estimated from representative flow × duration; appliances from litres per cycle × cycles. Preserve provenance and units.

**Bottled water (MET-024):** Include supported water processing, packaging production and distribution. Packaging treatment belongs to waste. Do not add packaging separately if already included in the bottled-water factor; link with food or other records if they refer to the same purchase.

**Reconciliation (MET-025):** Use matching measured billing volumes first; activity estimates support allocation and recommendations. Without a total, use non-overlapping activity estimates. Directly attribute personal use; divide shared use according to approved household rules. Display litres and kg CO₂e separately. Water scarcity/stress indicators are not part of this initial methodology.

## 8. Waste (MET-026–MET-030)

**Boundary (MET-026):** Include collection, transport, processing and disposal; exclude upstream product production already assigned to consumption categories.

**Treatment (MET-027):** Use material- and treatment-specific factors where supported, including landfill, incineration, recycling, composting and anaerobic digestion. Factor boundaries must be checked for transport, processing and avoided-product credits. Use treatment emissions without counterfactual credits in the primary footprint; do not silently use a net-credit factor as a gross factor.

```text
E_waste = sum(mass_kg_material_route × EF_material_route)
```

**Unknown treatment (MET-028):** Prefer local treatment distributions, then national distributions, then a scientifically justified proxy. For mixed routes with documented shares, compute a weighted factor using shares summing to one. Otherwise mark uncomputable. A household sorting choice does not prove final treatment.

**Recycling savings (MET-029):** Include actual treatment emissions in the footprint. Show supported savings against a named alternative scenario separately, with consistent boundaries; never deduct them from actual emissions.

**Mass conversion (MET-030):** Prefer measured weight, then product-specific weight, then documented material-specific conversions for bags, volumes or item counts. Do not use one arbitrary bag weight across materials. Keep weekly and daily records linked so totals are not duplicated. Preserve estimated status after conversion.

## 9. Digital usage (MET-031–MET-035)

**Boundary (MET-031):** Include device electricity, allocated device production, network operation and data-center emissions where supported. Keep the initial model simple; do not require automatic screen-time monitoring, detailed server telemetry or content collection.

```text
E_digital_view = E_device_electricity + E_allocated_production + E_network + E_data_center
```

**Network (MET-032):** The approved initial method is a fixed, sourced hourly network-emission factor per activity, not a mandatory GB-based calculation. Multiply activity duration by the applicable hourly factor. Use a connection-specific variant only where supported and practical; otherwise document the fallback. Optional measured GB and video-quality fields remain compatible with requirements; a measured-data refinement is a staged enhancement, not a competing additive calculation. REQ-DIGITAL-005 in the reconciled SRS preserves measured GB capture and adopts this initial hourly approach; any measured-GB calculation refinement requires validation and approval and must replace, not add to, the corresponding network component. A factor must exclude separately counted device and data-center components.

**Data centers (MET-033):** Use verified service-specific factors in the source's functional unit (e.g., hour or supported service operation). Use justified proxies only where compatible; otherwise mark uncomputable. Never invent a universal per-prompt AI emission factor. If only a combined network/data-center factor exists, represent it as one combined component rather than duplicating both. Document the included boundary.

**Device production (MET-034):** Allocate sourced manufacturing emissions evenly across the positive estimated device lifetime; apply a documented individual/shared ownership or use fraction. Count once per device and period, not once per activity. Do not count the full purchase footprint again.

```text
E_device_production_period = E_manufacturing × period_days / lifetime_days × individual_share
```

Limit the allocation to the applicable lifetime; do not silently continue beyond it. Use simple documented defaults when exact device data are unavailable.

**Simultaneous activities (MET-035):** Count device electricity once over overlapping periods on the same device. Network and server emissions may be attributed separately only for genuinely distinct supported activities; do not sum overlapping combined-service factors. Use the energy-category link to avoid duplicating household device electricity in the overall total. Display digital electricity as a linked component rather than another independent emission.

## 10. Clothing (MET-036–MET-040)

**Boundary (MET-036):** Include raw materials, production, packaging and distribution. Clothing care electricity and water are linked to energy/water; disposal to waste. Avoid adding stages already included in product factors.

**Factor selection (MET-037):** Prefer product- and material-specific factors; use documented product-type averages when material is unknown. Use compatible per-item or per-kg units, including documented garment weights where needed.

```text
E_purchase = sum(item_count × EF_per_item)
# or: sum(item_mass_kg × EF_per_kg) for compatible mass-based factors
```

**Timing (MET-038):** Count purchase emissions in the purchase period. Display lifetime-allocated emissions separately for comparison; do not add them to the footprint again. A positive documented lifetime supports the illustrative per-period allocation. This differs intentionally from the approved digital device lifetime accounting.

**Secondhand (MET-039):** Use a scientifically justified allocation method with transparent ownership/production boundaries and supported resale/transport components. Do not automatically assume zero or full new-product emissions. Exact allocation conventions and factors remain pending evidence validation; do not enable unsupported calculations. Donation and resale are not automatic negative emissions.

**Origin and shopping channel (MET-040):** Domestic/imported and online/in-store attributes influence calculations only where credible compatible data support an adjustment. Otherwise retain the suitable general factor. Account for packaging, delivery or travel only once across categories.

## 11. Cross-cutting uncertainty and validation (MET-041–MET-045)

**MET-041 — uncertainty:** Report a central estimate, data reliability, and a scientifically supported uncertainty interval when available. Input reliability and factor uncertainty are separate. Do not invent confidence intervals or treat arbitrary percentage bands as evidence. If only defensible component bounds exist, propagate them transparently with appropriate assumptions and describe the result as bounds, not automatically a statistical confidence interval. Use a simple documented method; advanced simulation is not required initially. If interval evidence is unavailable, say so.

**MET-042 — defaults:** Maintain central sourced, versioned defaults and conversions (portions, device power, vehicle efficiency, weights, etc.). Distinguish defaults from measured values; validate units and applicability. Use the registry approval workflow in Section 3.

**MET-043 — precision:** Preserve numerical precision internally and round only for display according to meaningful precision and uncertainty. Compute totals from unrounded components. Avoid implying exactness; round tiny non-zero values without misleadingly displaying them as true zero.

**MET-044 — data quality:** Reject invalid dimensions, non-finite values, negative consumption where inapplicable and invalid divisors. Ask for confirmation of plausible but unusual values; never silently replace them. Missing is not zero. Estimate only with supported inputs and explicit provenance; otherwise return an incomplete/uncomputable status. A confirmed unusual value remains in the record. Research analysis of missing data is governed by the approved protocol, not automatic application imputation.

**MET-045 — delivery:** Deliver basic verified calculations first, then add advanced methods when required and supported by data. Do not make ML, sophisticated uncertainty propagation, granular live grid data or exhaustive product catalogs prerequisites for the first prototype. Follow phase acceptance criteria and preserve extension points without premature complexity.

## 12. Double-counting checklist

| Activity | Primary accounting | Linked or excluded view |
|---|---|---|
| Food purchase and discarded food | Food upstream components once | Waste treatment separately |
| Home EV charging | Unique electricity component attributed to transport or reconciled energy total | Other category links only |
| Device electricity | Unique electricity component, included in household meter if applicable | Digital usage breakdown |
| Hot water | Water supply/treatment in water; heating in energy | No duplicate heating |
| Bottled-water packaging | Production in water (or canonical purchase record) | Waste treatment separately |
| Clothing care | Energy and water | Clothing linked view |
| Clothing disposal | Waste | Clothing linked event |
| Clothing purchase vs lifetime view | Purchase-period accounting | Lifetime comparison only |
| Digital device manufacture | Lifetime allocation | No full purchase addition |
| Alternative scenario savings | Separate indicator | Never subtract from footprint |

For any linked view, preserve component IDs and make non-additive display totals explicit. If two sources overlap but cannot be decomposed reliably, choose the compatible primary estimate or flag partial coverage instead of summing them.

## 13. Validation and acceptance tests

Each implemented module must have independent manual worked examples, automated unit and integration tests, and comparisons against suitable verified reference examples. Record formula, source, inputs, expected output, tolerance and version. Use small synthetic fixtures for deterministic arithmetic tests; the following are not production factors or real-world claims.

| Test | Synthetic input | Expected result |
|---|---|---|
| Food unit conversion | 250 g × 2 kg CO₂e/kg | 0.5 kg CO₂e |
| Recipe share | 4 kg CO₂e recipe, 4 equal servings | 1 kg CO₂e per serving |
| Vehicle allocation | 100 km, 6 L/100 km, factor 3 kg CO₂e/L, 2 occupants | 9 kg CO₂e per person |
| Public transport | 10 passenger-km × 0.1 kg CO₂e/passenger-km | 1 kg CO₂e |
| Electricity | 100 W × 5 h, factor 0.4 kg CO₂e/kWh | 0.2 kg CO₂e |
| Water | 500 L × 0.8 kg CO₂e/m³ | 0.4 kg CO₂e |
| Waste | 2 kg × 0.3 kg CO₂e/kg | 0.6 kg CO₂e |
| Digital production | 365 kg CO₂e over 730 days, 2 days | 1 kg CO₂e |
| Digital network | 2 h × 0.05 kg CO₂e/h | 0.1 kg CO₂e |
| Clothing purchase | 2 items × 4 kg CO₂e/item | 8 kg CO₂e in purchase period |
| Duplicate component | Same component ID in two views | Count once in overall total |
| Missing factor | Valid quantity, no compatible factor | Uncomputable, not zero |
| Versioning | Recalculate with a new approved factor | Original and new values distinguishable |

Also test invalid units, zero occupancy/lifetime, raw/cooked mass mismatches, overlapping time windows, bill reconciliation, shared allocations, missing vs zero, charging losses already included, net-credit factor exclusion, simultaneous activities, uncertainty labeling, and rounding. Research deployment requires additional gates in `RESEARCH.md`.

### 13.1 Conventions for factors and worked examples

The synthetic examples above run as automated tests from `backend/tests/science/fixtures/worked_examples.json`. The shared calculation core is `backend/app/modules/carbon`; it contains no factor values.

**Worked example.** Record each example before writing the formula it checks, worked out by hand or from a published source and never copied from program output:

| Field | Content |
|---|---|
| `id`, `methodology` | Stable name and the MET decision it checks |
| `working` | The calculation in one line, with units at every step |
| `quantity`, `conversion`, `share`, `factor` | Inputs as decimal strings with units; `share` is part and whole |
| `expected_kg_co2e`, `tolerance` | Result and allowed difference; `0` for exact arithmetic, otherwise justified |
| Source | For a published example: citation and page or table. Synthetic examples are marked as such. |

**Factor record.** A proposed factor lists every field below. Write "unknown" instead of leaving a field out or guessing.

| Field | Content |
|---|---|
| Key, version | Stable key; the version increases with every change, and approved versions are never edited |
| Value, denominator unit, activity | kg CO₂e per one unit, and exactly what it applies to (for example raw or cooked mass) |
| Geography, reference year | Where and when the value is valid |
| Source, locator, license | Full citation, then page, table or cell, then terms of use |
| Boundary, methodology | Included and excluded life-cycle stages, and the method used by the source |
| GWP basis | IPCC AR6 GWP100, or the stated other basis, which blocks approval |
| Uncertainty, limitations | Only what the source supports |
| Status, approver, date | `draft`, `approved` or `archived`; `synthetic` is for tests only |

The code refuses approval while any field except uncertainty is unknown, and refuses draft or synthetic factors in a normal factor set. These checks confirm that the record is complete, not that the value is correct; that remains a human review (Section 3.1).

## 14. Evidence register and unresolved implementation details

The 45 decisions are approved; the numerical datasets and scientific source mappings are not. No production factor values are approved by this document. The following are source-discovery targets, not independently verified citations or endorsements of a particular dataset version:

| Area | Candidate source families to verify |
|---|---|
| GWP and fuel accounting | IPCC AR6 and IPCC greenhouse gas inventory guidance |
| Method and boundaries | GHG Protocol guidance and relevant LCA literature |
| Türkiye electricity and fuel | Relevant official Turkish energy, emissions and statistical publications |
| Food and clothing | Peer-reviewed product LCAs and suitably licensed food/textile databases |
| Transport | Local operator data and documented national/international transport factors |
| Water and waste | Municipal utilities, local waste authorities, national statistics and relevant LCA studies |
| Digital | Transparent device LCAs and peer-reviewed network/service studies |

Before activating a method, verify exact edition, publication date, source URL/DOI, license, functional unit, boundaries, geography, GWP basis and evidence quality. Record the source-to-formula mapping. Pending details include exact factor values and version choices, portion and recipe tables, grid coverage, fuel conversion conventions, solar factors, wastewater estimates, waste-route distributions, digital service factors and secondhand allocation conventions. Keep unsupported components disabled or uncomputable. Do not interpret absent coverage as zero. Research-specific matched-scope and statistical decisions remain in `RESEARCH.md`.

## 15. Requirement traceability

The following links identify relevant requirement families and the calculation/scientific IDs established in the available requirements excerpts. Check the current repository's full requirement text before implementation; this is not a certified exhaustive crosswalk.

| Decisions | Relevant requirements |
|---|---|
| MET-001–005 | REQ-SCI-001–010 |
| MET-006–010 | REQ-FOOD-001–007; REQ-CALC-002–003 |
| MET-011–015 | REQ-TRANS-001–008; REQ-CALC-002–003, 008 |
| MET-016–020 | REQ-ENERGY-*; REQ-CALC-002–005, 009 |
| MET-021–025 | REQ-WATER-*; REQ-CALC-002–005, 009 |
| MET-026–030 | REQ-WASTE-*; REQ-CALC-002, 008 |
| MET-031–035 | REQ-DIGITAL-*; REQ-CALC-001–004 |
| MET-036–040 | REQ-CLOTH-*; REQ-CALC-002, 008 |
| MET-041–045 | REQ-SCI-005–010; REQ-CALC-004–007, 010; REQ-DATA-* |
| Research reproducibility | REQ-RES-*; RESEARCH.md |
| ML estimation separation | REQ-ML-*; REQ-DATA-009 |

## 16. Release and change control

For each phase, approve the relevant factor registry entries, implement only the planned modules, complete validation, document known limitations and report requirement/decision coverage. Keep the calculation API independent of optional ML. Research methodology versions must remain frozen or follow an approved amendment and analysis-mapping plan. Changes in factors, boundaries, allocation rules or calculation methods must be versioned, tested and documented; never misrepresent methodology changes as behavior changes.

**Revision record:** v1.0 — consolidates all 45 owner-approved methodology decisions, with implementation safeguards and explicitly pending numerical evidence. Methodological approval is not authorization to recruit research participants or a claim that any production calculator has been validated.

**Reconciliation note (2026-12-14):** MET-032 cross-reference synchronized with REQUIREMENTS.md v1.2. No accounting decision, factor or value changed.
