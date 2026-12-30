# Food emission factor candidates (P1-02)

**Status:** DRAFT values, 2026-12-21. The owner accepted the source and method (section 6). No factor here is approved, and none may enter an active factor set (REQ-SCI-006, METHODOLOGY.md section 3.1). Values were read from the published files by script; they have not been independently verified yet.

**Scope:** the 11 food groups of onboarding survey v1. Prepared meals, origin, season and packaging variants are excluded. Applies MET-001, MET-002, MET-004, MET-006 and MET-007; REQ-FOOD-001, REQ-SCI-002–005 and REQ-SCI-008.

## 1. Proposal

Use **AGRIBALYSE 3.2** (ADEME, France) as the single source for the first food factor set, summing every published life-cycle stage except the home stage. Do not use version 4 yet (section 4).

| Check | Finding |
|---|---|
| License | Licence Ouverte / Etalab 2.0. Reuse and adaptation are allowed, including commercially, if the source (ADEME) and the last update date are named. The ecoinvent license applies to the full database in LCA software, not to these tables. |
| GWP basis (MET-001) | ADEME's field description names EF 3.1. The JRC report on EF 3.1 states that its climate change factors follow IPCC AR6 GWP100 (methane 29.8 fossil, 27 biogenic). This is an inference from two documents: no ADEME page we read names AR6 directly. Do not convert the values again. |
| Boundary (MET-006) | Published by stage: agriculture, processing, packaging, transport, supermarket and distribution, consumption. Leaving out "consumption" removes home cooking and refrigeration, as MET-006 requires. |
| Unit | kg CO₂e per kg of product as named (raw or cooked). |
| Geography | France, consumption mix. For Türkiye this is a **proxy**, and must be labelled as one. |
| Uncertainty | No numeric range is published. The data quality rating (DQR: 1 very good, 5 very poor) is not an uncertainty interval. ADEME relays the European Commission's advice to be cautious above 3. |

## 2. Candidate values

"Candidate" is the sum of the five stages before the home. "DQR" is from version 3.2. The last column compares the same sum in the online version 4 step table; section 4 explains the extreme differences.

| Survey group | Code | AGRIBALYSE product | **Candidate** kg CO₂e/kg | Published total, with home stage | DQR | v4 table vs v3.2 |
|---|---|---|---:|---:|---:|---:|
| Beef | 6200 | Beef, steak or beef steak, grilled | 36.521 | 36.6 | 2.86 | -5% |
| Beef | 6253 | Beef, minced steak, 10% fat, cooked | 45.183 | 45.2 | 2.90 | -5% |
| Lamb or mutton | 21503 | Lamb, leg, roasted/baked | 52.230 | 52.3 | 2.97 | -27% |
| Lamb or mutton | 21506 | Lamb, shoulder, roasted/baked | 41.744 | 41.8 | 2.97 | -27% |
| Chicken | 36005 | Chicken, meat and skin, roasted/baked | 6.037 | 6.13 | 2.31 | -10% |
| Chicken | 36018 | Chicken, breast, without skin, cooked | 7.384 | 7.48 | 2.31 | -3% |
| Fish and seafood | 26079 | Common anchovy, raw | 2.504 | 2.51 | 2.73 | +3% |
| Fish and seafood | 26113 | Horse mackerel, raw | 2.614 | 2.62 | 2.74 | +3% |
| Fish and seafood | 26019 | Mackerel, roasted/baked | 3.196 | 3.29 | 2.92 | +3% |
| Fish and seafood | 26101 | Bonito, raw | 9.377 | 9.38 | 3.04 | +1% |
| Fish and seafood | 26088 | Gilthead seabream, raw, farmed | 12.300 | 12.3 | 2.94 | +4% |
| Fish and seafood | 26230 | Salmon, farmed, roasted/baked | 6.779 | 6.87 | 2.59 | +1% |
| Fish and seafood | 10014 | Mussel, common, raw | 4.333 | 5.33 | 2.24 | +4% |
| Fish and seafood | 10021 | Shrimp or prawn, raw | 19.935 | 20.4 | 3.83 | -30% |
| Eggs | 22000 | Egg, raw | 1.797 | 1.88 | 2.44 | +13% |
| Eggs | 22010 | Egg, hard-boiled | 2.285 | 2.74 | 2.46 | +12% |
| Cheese | 12060 | Feta-type cheese from cow's milk | 5.497 | 5.56 | 2.14 | -17% |
| Cheese | 12061 | Feta cheese, from ewe's milk | 6.299 | 6.37 | 2.38 | -25% |
| Cheese | 12736 | Gouda cheese, from cow's milk | 6.294 | 6.37 | 2.21 | -17% |
| Cheese | 19590 | Mozzarella cheese, from cow's milk | 4.708 | 4.77 | 1.78 | -17% |
| Milk and yoghurt | 19023 | Milk, whole, UHT | 1.455 | 1.46 | 1.21 | -23% |
| Milk and yoghurt | 19041 | Milk, semi-skimmed, UHT | 1.274 | 1.27 | 1.24 | -23% |
| Milk and yoghurt | 19593 | Yogurt, fermented milk or dairy specialty, plain | 1.888 | 1.89 | 1.22 | -16% |
| Pulses (cooked) | 20589 | Lentil, pink or red, cooked | 0.325 | 0.466 | 3.01 | +61% |
| Pulses (cooked) | 20507 | Chick pea, cooked | 0.461 | 0.603 | 2.71 | +43% |
| Pulses (cooked) | 20502 | Haricot bean, cooked | 0.268 | 0.409 | 3.26 | +11% |
| Pulses (cooked) | 20503 | Red kidney bean, cooked | 0.444 | 0.585 | 3.13 | +81% |
| Bread, rice, pasta, bulgur | 7001 | Bread, French bread, baguette | 0.777 | 0.776 | 2.34 | +0% |
| Bread, rice, pasta, bulgur | 7110 | Bread, wholemeal or integral bread (made with flour type 150) | 0.779 | 0.779 | 2.34 | +0% |
| Bread, rice, pasta, bulgur | 7180 | Pita bread | 1.084 | 1.08 | 2.16 | +1% |
| Bread, rice, pasta, bulgur | 9104 | Rice, cooked, unsalted | 1.017 | 1.16 | 3.73 | -12% |
| Bread, rice, pasta, bulgur | 9811 | Dried pasta, cooked, unsalted | 0.877 | 1.02 | 3.12 | -12% |
| Bread, rice, pasta, bulgur | 9691 | Wheat bulgur, cooked, unsalted | 0.546 | 0.557 | 3.16 | -8% |
| Vegetables (raw basis) | 20047_1 | Tomato, raw | 0.669 | 0.75 | 2.77 | +227% |
| Vegetables (raw basis) | 20034 | Onion, raw | 0.388 | 0.421 | 2.39 | -7% |
| Vegetables (raw basis) | 20019 | Cucumber, pulp and peel, raw | 0.480 | 0.512 | 2.64 | +238% |
| Vegetables (raw basis) | 20041 | Sweet pepper, green, yellow or red, raw | 0.635 | 0.715 | 3.11 | +376% |
| Vegetables (raw basis) | 20009 | Carrot, raw | 0.364 | 0.396 | 2.24 | +3% |
| Vegetables (raw basis) | 20053 | Eggplant, raw | 0.466 | 0.472 | 2.72 | +5% |
| Vegetables (raw basis) | 20020 | Courgette or zucchini, pulp and peel, raw | 0.466 | 0.498 | 2.95 | +19% |
| Vegetables (raw basis) | 20031 | Lettuce, raw | 0.653 | 0.868 | 2.26 | +5% |
| Vegetables (raw basis) | 20059 | Spinach, raw | 0.413 | 0.423 | 2.58 | +3898% |
| Vegetables (raw basis) | 20069 | Green cabbage, raw | 0.633 | 0.848 | 3.20 | -20% |
| Vegetables (raw basis) | 4008 | Potato, peeled, raw | 0.779 | 0.788 | 2.26 | +3% |
| Fruit | 13039 | Apple, pulp and peel, raw | 0.376 | 0.408 | 2.01 | +32% |
| Fruit | 13034 | Orange, pulp, raw | 0.597 | 0.678 | 3.10 | -21% |
| Fruit | 13005 | Banana, pulp, raw | 0.771 | 0.909 | 2.61 | -15% |
| Fruit | 13112 | Grape, raw | 0.477 | 0.51 | 2.70 | -3% |
| Fruit | 13036 | Watermelon, pulp, raw | 0.600 | 0.68 | 2.87 | +18% |
| Fruit | 13043 | Peach, pulp and peel, raw | 0.510 | 0.591 | 2.36 | -3% |
| Fruit | 13000 | Apricot, pitted, raw | 1.371 | 1.45 | 2.18 | +3% |
| Fruit | 13014_1 | Strawberry, raw | 0.523 | 0.533 | 2.41 | +92% |
| Fruit | 13009 | Lemon, pulp, raw | 0.626 | 0.764 | 2.72 | -8% |
| Fruit | 13024_1 | Mandarin, pulp, raw | 0.388 | 0.468 | 2.74 | +65% |

Notes:

- **One factor per group is not defensible for fish.** Anchovy (2.5) and shrimp (19.9) differ about eightfold. The catalog should offer named products inside each group.
- Products with a DQR above 3 need an explicit limitation note: bonito, shrimp, lentils, haricot and kidney beans, rice, pasta, bulgur, sweet pepper, cabbage and orange.
- Kashar cheese has no entry of its own. Gouda is a possible proxy and needs owner agreement (REQ-SCI-008).
- Raw factors apply only to raw weight, cooked factors only to cooked weight. Anchovy, horse mackerel, bonito, sea bream, mussel and shrimp are listed raw only; a cooked portion needs a sourced yield before it can be calculated.
- Milk is per kg. Logging it in mL needs a sourced density.

## 3. Portions

Source: Ministry of Health of Türkiye, *Turkey Dietary Guidelines 2015 (TÜBER)*, publication 1046, Ankara 2016 (English edition), PDF pages 138, 139, 149–151, 181, 183 and 208.

| Food | Standard portion | Basis |
|---|---|---|
| Red meat, poultry | 80 g | Cooked |
| Fish / shrimp and other sea products | 150 g / 100 g | Cooked |
| Eggs | 50 g for one egg (100 g is the standard portion of two) | Not stated |
| White cheese / kashar | 60 g / 40 g | As eaten |
| Milk, yoghurt | 240 mL; Table 9.7 also gives yoghurt as 240 g | As eaten |
| Pulses | 130 g | Cooked (50 g raw) |
| Bread | 50 g | As eaten |
| Rice / pasta / bulgur | 90 g / 75 g / 90 g | Cooked (30 g / 30 g / 25 g raw) |
| Vegetables | 150 g (75 g for raw leafy, 90 g for potato) | Raw or cooked, edible part |
| Fruit | 150 g | Fresh |

These are dietary reference portions, not measurements of what people eat. The publication allows quotation with a reference but forbids reproducing it, so only single values are cited. The app offers no portion where the basis would not match the factor (raw fish, mussels, shrimp), where no size was found (mozzarella, lemon), for milk (volume), or for cabbage (not clearly leafy in the source). A 2022 edition exists; its portion table was not found and should be compared before approval. The survey's small, medium and large amounts have no gram values yet.

## 4. Why not AGRIBALYSE 4

Version 4.0 was announced in December 2026. The tables served under that name on ADEME's open data site contain values that cannot be right:

- Pasteurised semi-skimmed milk is 12.58 kg CO₂e/kg, against 0.98 for the UHT version. Of this, 11.52 comes from the supermarket stage.
- The average tomato (2.27) is higher than both the in-season (0.66) and off-season (1.52) tomato. The average strawberry has the same fault. An average cannot lie outside its parts.
- The DQR is 5 for all 2,455 products. In version 3.2 it is spread over the whole scale.
- For 75 products the stages do not add up to the published total, against 1 in version 3.2.
- The table's own description still says version 3.2, and it was last updated in June 2026, before the release.

It may be a pre-release upload. The official Dataverse file (doi:10.57745/8DDAKF) was offline for maintenance on 2026-12-21 and could not be compared. Version 3.2 passed the milk, tomato and strawberry checks. Recheck version 4 when the file is reachable: values that move a lot there, especially lamb (−27%), milk (−23%) and pulses, may be real revisions.

## 5. Other sources considered

| Source | Decision | Reason |
|---|---|---|
| The Big Climate Database 1.2 (CONCITO) | Cross-check only | Consequential method, includes indirect land use change and gives dairy a credit for displaced beef. It answers "what would change", not "what is my footprint". |
| SU-EATABLE LIFE (2021) | Not used | Its studies mix AR3, AR4 and AR5 values without harmonising them, which MET-001 does not allow. The data file is also blocked on the school network. |
| Poore & Nemecek (2018) via Our World in Data | Not used now | Neither the GWP version nor the data license is stated on the pages we could read. |
| Turkish chicken LCA (Yalcuk et al. 2025, doi:10.1111/jfpe.70170) | Cross-check only | 4.21 kg CO₂e/kg chicken meat. Boundary and GWP version are not in the abstract; the full text is closed. |
| Karaman livestock study (Argun & Çakmakcı 2024, doi:10.36306/konjes.1423761) | Not used | Covers farm livestock emissions of one province with older GWP values (methane 25), not a full product footprint. |

No suitable Türkiye-specific factor was found for beef, lamb, milk, cheese, eggs, bread, vegetables or fruit. That covers the sources searched, not all literature: two lamb studies (doi:10.1007/s43615-023-00249-2 and a University of Stuttgart thesis) could not be opened.

Cross-check, published totals in kg CO₂e/kg of raw or as-sold product:

| Food | AGRIBALYSE 3.2 | Comparison |
|---|---:|---|
| Chicken, meat and skin | 4.18 | 4.21 (Turkish LCA) |
| Lamb, leg | 41.3 | 35.6 (CONCITO, France) |
| Beef, minced | 35.7 | 43.0–47.8 (CONCITO, France) |
| Apple | 0.41 | 0.53 (CONCITO, France) |
| Onion | 0.42 | 0.38 (CONCITO, France) |
| Eggs | 1.88 | 1.24 (CONCITO, France) |
| Milk, semi-skimmed | 1.27 | 0.61 (CONCITO, France; includes the beef credit) |
| White cheese, feta type | 5.56 | 2.23 (CONCITO, France; includes the beef credit) |

Agreement is not proof: boundaries and methods differ.

## 6. Owner decisions (2026-12-21)

1. AGRIBALYSE 3.2 is accepted as the source, labelled as a proxy for Türkiye. Version 4 is rechecked later.
2. The catalog offers the named products of section 2 inside the 11 groups.
3. An entry known only as "vegetables", "fruit" or "fish" is uncomputable until a sourced Turkish consumption mix is found.
4. Gouda is accepted as the proxy for kashar, with a note.

These decisions choose the source and method. They do not approve the individual values, which still need section 7.

## 7. Before activation

- Portions are already in the database, marked unapproved. An entry in portions gives no result until its portion is approved.
- Second person checks each value, code and stage sum against ADEME's file (MET-005, REQ-SCI-009). The review form is built by `scripts/build_factor_review.py`; it hides the candidates from the reviewer and marks each entry as matching or different.
- Ask ADEME (agribalyse@ademe.fr) to confirm the AR6 GWP100 basis of version 3.2.
- Compare with the official version 4 file.
- Source the milk density, the cooked-fish yields, and the gram values for the survey's small, medium and large amounts.

## 8. Sources and files

All accessed 2026-12-21.

- [AGRIBALYSE 3.2 summary](https://data.ademe.fr/datasets/agribalyse-31-synthese) and [detail by stage](https://data.ademe.fr/datasets/agribalyse-31-detail-par-etape), read through the site's API. The dataset address says "31"; its description says v3.2.
- [AGRIBALYSE conditions of use](https://doc.agribalyse.fr/documentation/utiliser-agribalyse/precautions-et-conditions-dusage), [perimeter](https://doc.agribalyse.fr/documentation-en/data-use/agribalyse-data-perimeter), [version history](https://doc.agribalyse.fr/documentation-en/contact-us-and-contribute/database-evolution)
- [AGRIBALYSE 4 on data.gouv.fr](https://www.data.gouv.fr/datasets/agribalyse-4)
- [JRC130796: updated EF 3.1 characterisation factors](https://publications.jrc.ec.europa.eu/repository/bitstream/JRC130796/JRC130796_01.pdf)
- [The Big Climate Database](https://concito.dk/en/thebigclimatedatabase) and its [version 1.1 background report](https://concito.dk/files/media/document/The%20Big%20Climate%20Database%2C%20version%201.1.pdf)
- [Petersson et al. 2021, SU-EATABLE LIFE](https://pmc.ncbi.nlm.nih.gov/articles/PMC8105407/)
- [Our World in Data: environmental impacts of food](https://ourworldindata.org/environmental-impacts-of-food)
- [Turkey Dietary Guidelines 2015](https://hsgm.saglik.gov.tr/depo/birimler/saglikli-beslenme-ve-hareketli-hayat-db/Dokumanlar/Kitaplar/Turkiye-Beslenme-Rehberi-ingilizce.pdf)

The downloaded files are not in the repository.
