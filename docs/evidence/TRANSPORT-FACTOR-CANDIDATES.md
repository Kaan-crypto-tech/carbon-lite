# Transport emission factor candidates (P1-03)

**Status:** DRAFT values, 2026-12-28. The owner accepted the sources and methods (section 6). No factor here is approved, and none may enter an active factor set (REQ-SCI-006, METHODOLOGY.md section 3.1). Values were read from the published files by script; they have not been independently verified yet.

**Scope:** the transport modes of onboarding survey v1 (car by fuel, motorcycle, taxi, bus, shared minibus, metro and tram, train, ferry, walking, cycling) and flights. Applies MET-001, MET-002, MET-004 and MET-011 to MET-015; REQ-TRANS-001 to 007, REQ-SCI-002 to 005 and REQ-SCI-008.

## 1. Summary

| Need | Proposed source | Fit |
|---|---|---|
| Electricity for electric cars | ETKB, Türkiye consumption-point factor for 2024 | Türkiye, official; combustion only |
| Petrol, diesel and LPG per litre | DESNZ 2026 (UK), combustion re-characterised to AR6, plus well-to-tank | Proxy; well-to-tank reflects EU crude and refining |
| Bus, coach, taxi, motorcycle, ferry | DESNZ 2026 per passenger-km or vehicle-km | Weak proxy: UK vehicles and occupancy |
| Metro, tram, electric train | No usable factor found | UK values rest on the UK grid, so they do not transfer |
| Flights | DESNZ 2026 per passenger-km, by haul and class, without the non-CO₂ multiplier | Proxy; needs airport distances |
| Walking, cycling | No operational emissions within MET-011 | Method, not a factor |

No Türkiye-specific per-passenger-km factor was found for any public transport mode. No source was found for the shared minibus (dolmuş).

## 2. Electricity: ETKB consumption-point factor

Source: T.C. Enerji ve Tabii Kaynaklar Bakanlığı, *Türkiye Elektrik Üretimi ve Elektrik Tüketim Noktası Emisyon Faktörleri Bilgi Formu*, calculation period 2024, published 10.12.2026, document ETKB-EVÇED-FRM-042 Rev.01.

| Factor (2024) | t CO₂/MWh | t CO₂e/MWh |
|---|---:|---:|
| National gross generation | 0.423 | 0.427 |
| Consumption point, transmission grid | 0.429 | 0.433 |
| Consumption point, distribution grid | 0.459 | **0.462** |

- **Fit:** a household or public charger is connected to the distribution grid, so 0.462 kg CO₂e/kWh is the candidate.
- **Method:** IEA *Emission Factors 2021* database documentation, applied to TEİAŞ generation, consumption and loss statistics and to the electricity-generation emissions of Türkiye's inventory. Imports use EEA country intensities.
- **GWP basis:** not stated. Gases other than CO₂ are 0.003 of 0.462, so moving them from AR5 to AR6 could change the factor by at most about 0.0002. This is a stated limitation, not a conversion we can perform.
- **Boundary:** combustion at power plants plus grid losses. Upstream fuel supply (mining, gas production and transport) is **not** included, so this is not a full well-to-wheel factor as MET-015 asks.
- **Do not use the "şebeke emisyon faktörü"** (combined margin 0.6422, operating margin 0.7499 t CO₂/MWh for 2024). It follows the UNFCCC CDM tool for emission reduction projects, not footprint accounting.
- **Licence:** no reuse licence is stated; the page offers the factor for carbon footprint calculations and disclaims liability. This is an official public figure, but the terms should be confirmed.

## 3. Car fuels per litre: DESNZ 2026

Source: UK Department for Energy Security and Net Zero, *Greenhouse gas reporting: conversion factors 2026*, full set, published 11 June 2026 (the flat file was corrected on 31 July 2026; the full set was not). Open Government Licence v3.0.

DESNZ gives combustion emissions by gas on the AR5 basis (methane 28, nitrous oxide 265). The table below re-characterises them with AR6 GWP100 (fossil methane 29.8, nitrous oxide 273), as MET-001 allows when gas-level data exist. Well-to-tank is published only as one CO₂e value per litre and cannot be re-characterised; its GWP basis has to be read from the methodology paper's table 1, which did not survive text extraction.

| kg CO₂e per unit | AR5 as published | Combustion, AR6 | Well-to-tank | **Candidate, well-to-wheel** |
|---|---:|---:|---:|---:|
| Petrol (100% mineral), per L | 2.35372 | 2.35443 | 0.60664 | **2.96107** |
| Diesel (100% mineral), per L | 2.66155 | 2.66257 | 0.62409 | **3.28666** |
| LPG, per L | 1.55713 | 1.55724 | 0.18551 | **1.74275** |

- **Why 100% mineral:** the UK "average biofuel blend" reflects UK blending shares (8.6% bioethanol and 2.6% biodiesel by volume). Türkiye's blend is different; the mineral value is the conservative choice until a Turkish blend share is sourced.
- **Densities behind the per-litre values:** petrol 746, diesel 831 and LPG 530 kg/m³ (DESNZ fuel properties). Turkish fuel densities may differ slightly.
- **Well-to-tank:** from the Exergia 2015 study for petrol and diesel (35 crude oils used in EU refining in 2012) and from JEC WTW v5 for LPG. Türkiye's crude supply and refineries differ, so this is a proxy.
- **Hybrid without a plug:** the survey asks for litres per 100 km, so the petrol factor applies to the fuel used. No separate hybrid factor is needed.
- **Türkiye's inventory (NID 2026)** uses a country-specific carbon content for diesel and IPCC 2006 defaults for petrol and LPG, but the text does not give the values, and it reports no per-litre factor or upstream emissions. It is useful later to check the diesel CO₂ value.

## 4. Public transport, taxi and motorcycle: DESNZ 2026

Same source and licence. Combustion re-characterised to AR6 as above.

| kg CO₂e per unit | Combustion, AR6 | Well-to-tank | Candidate | Remark |
|---|---:|---:|---:|---|
| Average local bus, per passenger-km | 0.10153 | 0.02649 | 0.12802 | UK occupancy; outside London 0.15729 |
| Coach, per passenger-km | 0.03950 | 0.00656 | 0.04606 | For intercity buses |
| Regular taxi, per passenger-km | 0.14865 | 0.03697 | 0.18562 | Assumes 1.4 passengers |
| Motorcycle average, per vehicle-km | 0.11380 | 0.02956 | 0.14336 | Per vehicle, not per rider |
| Ferry, foot passenger, per passenger-km | 0.01872 | 0.00424 | 0.02296 | UK ferry fleet |

- **Main weakness:** occupancy. A crowded Istanbul bus and a nearly empty UK rural bus differ several times per passenger-km. A UK value can be badly wrong for Turkish cities, in either direction.
- **Rail and tram are excluded:** the DESNZ national rail (0.03990) and light rail (0.02871) values rest on the UK grid factor of 0.13096 kg CO₂e/kWh, about a third of Türkiye's. They would understate Turkish electric rail. A defensible Turkish value needs energy per passenger-km for a Turkish operator, multiplied by the ETKB factor.
- **No source for the dolmuş** (shared minibus) was found. Neither a bus nor a taxi factor describes its occupancy.

## 5. Flights: DESNZ 2026

| kg CO₂e per passenger-km, economy | Combustion, AR6 | Well-to-tank | Candidate |
|---|---:|---:|---:|
| Short-haul (to/from UK) | 0.07438 | 0.02249 | 0.09687 |
| Long-haul (to/from UK) | 0.06929 | 0.02461 | 0.09390 |
| International, not to/from UK | 0.06452 | 0.01656 | 0.08108 |
| Domestic UK | 0.13556 | 0.03350 | 0.16906 |

- **Distances:** the factors already include DESNZ's 8% uplift over the great-circle distance. Distances should be great-circle between airports, without adding the 8% again.
- **Non-CO₂ effects:** DESNZ publishes a second table with a 1.7 multiplier on CO₂. Under MET-014 that may only be a separate, labelled indicator, never part of the footprint total. The candidates above leave it out.
- **Which row fits Turkish flights:** the haul classes are defined for UK flights, and UK domestic flights use small aircraft. Turkish domestic flights are closer to the short-haul value; that choice needs agreement. Business and first class values also exist.
- **Airports:** OurAirports publishes airport coordinates in the public domain. It has not yet been reviewed.
- **The survey** asks only for the number of short and long flights a year, without distances. Turning counts into emissions needs a sourced typical distance, or the result stays uncomputable.

### 5.1 Other cabin classes (added 2026-12-30)

Same DESNZ sheets, "Without RF" columns.

| kg CO₂e per passenger-km | Combustion, AR6 | Well-to-tank | Candidate | Used for |
|---|---:|---:|---:|---|
| Short-haul (to/from UK), business | 0.11156 | 0.03373 | 0.14529 | domestic, business |
| International, not to/from UK, premium economy | 0.10321 | 0.02649 | 0.12970 | international, premium economy |
| International, not to/from UK, business | 0.18707 | 0.04802 | 0.23509 | international, business |
| International, not to/from UK, first | 0.25802 | 0.06623 | 0.32425 | international, first |

DESNZ gives no premium economy or first class for short-haul flights, so the app offers neither on domestic flights.

### 5.2 Airport list (reviewed 2026-12-30)

OurAirports `airports.csv` and `regions.csv`, commit `3479c7afda9067aa0ffa82a490c6a79d376801e7` of [ourairports-data](https://github.com/davidmegginson/ourairports-data), public domain (Unlicense). 4,011 airports with scheduled service and an IATA code in 233 countries and territories, 51 of them in Türkiye; heliports and seaplane bases are left out. The list is maintained by volunteers, so errors are possible: one invented entry, "North Pole Santa Airport" (XXX), was found and removed. The great-circle distance uses a sphere of radius 6,371.0088 km; against an ellipsoid its error stays below about 0.6%, far smaller than the uncertainty of the factors.

## 6. Owner decisions (2026-12-28)

1. Electric cars use the ETKB 2024 distribution-grid factor (0.462), labelled "combustion only, no upstream".
2. Electric car entries stay uncomputable until a sourced charging efficiency turns the display's battery-side energy into grid energy.
3. DESNZ 2026 fuel factors, re-characterised to AR6, are accepted as proxies for petrol, diesel and LPG.
4. Bus, coach, taxi, motorcycle and ferry use the UK proxies, each shown with a limitation note on UK occupancy.
5. Metro, tram, electric train and dolmuş stay uncomputable until Turkish data exist.
6. Turkish domestic flights use the short-haul row, and distances come from an airport list (OurAirports, to be reviewed).
7. (2026-12-30) International flights use the row "International, to/from non-UK", also for flights to and from the UK. Domestic flights of every country use the short-haul row.
8. (2026-12-30) A walk or bicycle trip can be compared with a car, motorcycle, taxi or city bus. The car is the one described in the survey, with one person in it.

These decisions choose the sources and methods. They do not approve the individual values, which still need section 7.

## 7. Before activation

- A second person checks every value against the DESNZ full set and the ETKB form (MET-005, REQ-SCI-009). The review form is built by `scripts/build_factor_review.py`; it hides the candidates from the reviewer and marks each entry as matching or different.
- Read the GWP basis of DESNZ well-to-tank factors from methodology table 1.
- Ask ETKB which GWP values the 2024 form uses, and whether the factor may be reused with attribution.
- Check the diesel carbon content of Türkiye's NID against DESNZ, and look for a Turkish biofuel blend share.
- Source a charging efficiency if decision 2 requires it.

## 8. Sources and files

All accessed 2026-12-28.

- [ETKB: Türkiye Elektrik Üretimi ve Elektrik Tüketim Noktası Emisyon Faktörleri](https://enerji.gov.tr/evced-cevre-ve-iklim-elektrik-uretim-tuketim-emisyon-faktorleri), 2024 information form
- [ETKB: Türkiye Ulusal Elektrik Şebekesi Emisyon Faktörü](https://enerji.gov.tr/evced-cevre-ve-iklim-turkiye-ulusal-elektrik-sebekesi-emisyon-faktoru) (combined margin; not used)
- [DESNZ: Greenhouse gas reporting: conversion factors 2026](https://www.gov.uk/government/publications/greenhouse-gas-reporting-conversion-factors-2026): full set and methodology paper
- [Greenhouse Gas Inventory of Türkiye 1990-2024, National Inventory Document](https://unfccc.int/sites/default/files/resource/TUR_NID_2026.pdf), section 3.2.6.2
- [Decomposing Türkiye's Official Grid Emission Factor](https://www.mdpi.com/2673-4826/7/4/123) (MDPI, 2026, CC BY), for the publication lag and the difference between the official factors

The downloaded files are not in the repository. gov.uk and unfccc.int could not be reached from the school network directly; their files were fetched through the web reader.
