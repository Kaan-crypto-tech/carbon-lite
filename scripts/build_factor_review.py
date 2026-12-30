#!/usr/bin/env python3
"""Build the Turkish factor review workbook for an independent second check.

A reviewer reads each candidate value from its original source and types it
into the yellow cells. The workbook compares the entry with the candidate in a
hidden sheet and shows "Uyuşuyor" (matches) or "FARKLI" (differs), so the
reviewer does not see the expected value first (MET-005, REQ-SCI-009).

Food candidates are read from docs/evidence/FOOD-FACTOR-CANDIDATES.md and
checked against a saved copy of the ADEME stage table. Transport values are the
DESNZ 2026 figures recorded in docs/evidence/TRANSPORT-FACTOR-CANDIDATES.md,
by gas. The form itself is in Turkish because the reviewers are.

Usage (curl uses the system trust store, which the school network needs):
  curl -sSL -o /tmp/ademe-stages.json \
      "https://data.ademe.fr/data-fair/api/v1/datasets/agribalyse-31-detail-par-etape/lines?size=3000"
  uv run --no-project --with openpyxl python scripts/build_factor_review.py \
      --ademe /tmp/ademe-stages.json --output ~/Masaüstü/CarbonLite-faktor-kontrol-listesi.xlsx
"""

# The form text is long Turkish prose: long lines and Turkish letters are expected.
# ruff: noqa: E501, RUF001

import argparse
import json
import re
from pathlib import Path

from openpyxl import Workbook
from openpyxl.formatting.rule import FormulaRule
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter as L
from openpyxl.worksheet.datavalidation import DataValidation
from openpyxl.worksheet.worksheet import Worksheet

REPO = Path(__file__).resolve().parents[1]


def ademe_rows(saved: Path) -> dict[str, dict]:
    data = json.loads(saved.read_text(encoding="utf-8"))
    return {row["Code_AGB"]: row for row in data["results"]}


parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
parser.add_argument("--output", type=Path, required=True)
parser.add_argument("--ademe", type=Path, help="A saved copy of the ADEME stage table (JSON).")
parser.add_argument(
    "--cabins",
    action="store_true",
    help="Only the four cabin class values added after the first form was sent.",
)
arguments = parser.parse_args()
if arguments.ademe is None and not arguments.cabins:
    parser.error("--ademe is required, except with --cabins")
OUT = arguments.output

TUBER = "https://hsgm.saglik.gov.tr/depo/birimler/saglikli-beslenme-ve-hareketli-hayat-db/Dokumanlar/Kitaplar/Turkiye-Beslenme-Rehberi-ingilizce.pdf"
DESNZ = (
    "https://www.gov.uk/government/publications/greenhouse-gas-reporting-conversion-factors-2026"
)
ETKB = "https://enerji.gov.tr/evced-cevre-ve-iklim-elektrik-uretim-tuketim-emisyon-faktorleri"

k = "Changement_climatique"
P = ["Agriculture", "Transformation", "Emballage", "Transport", "Supermarché_et_distribution"]
rows = {} if arguments.cabins else ademe_rows(arguments.ademe)
doc = (REPO / "docs/evidence/FOOD-FACTOR-CANDIDATES.md").read_text(encoding="utf-8")
food = []
for line in doc.split("\n"):
    m = re.match(r"\| ([^|]+) \| (\S+) \| ([^|]+) \| ([0-9.]+) \|", line)
    if m and m.group(2) in rows:
        food.append((m.group(1).strip(), m.group(2), m.group(3).strip(), float(m.group(4))))
if len(food) != 54 and not arguments.cabins:
    raise SystemExit(f"Expected 54 food candidates in the evidence document, found {len(food)}")
# The candidates must still equal the source: the sum of the five stages.
for _, c, _, v in food:
    if abs(sum(float(rows[c].get(k + "_-_" + p) or 0) for p in P) - v) >= 0.0006:
        raise SystemExit(f"Candidate {c} no longer matches the ADEME table")

BOLD = Font(bold=True)
HEAD = PatternFill("solid", fgColor="D5E8DC")
INPUT = PatternFill("solid", fgColor="FFF6D5")
WRAP = Alignment(wrap_text=True, vertical="top")
WAIT = "Değer bekleniyor"
wb = Workbook()

ws = wb.active
ws.title = "Nasıl yapılır"
text = [
    ("CarbonLite emisyon faktörü kontrol listesi", "title"),
    ("Bu dosya bir kontrol formudur; içindeki hiçbir değer henüz onaylı değildir.", None),
    ("", None),
    ("Amaç", BOLD),
    (
        'Uygulamada kullanılacak her emisyon faktörünü ve porsiyon ölçüsünü, Claude dışında bir kişinin asıl kaynaktan okuyup doğrulaması (METHODOLOGY.md MET-005, REQ-SCI-009). Kontrolü yapan kişi değerleri kendisi bulur; dosya bulunan sayıyı gizli bir referansla karşılaştırıp "Uyuşuyor" ya da "FARKLI" yazar.',
        None,
    ),
    ("", None),
    ("Adımlar", BOLD),
    ("1. Bu sayfanın altına adını ve tarihi yaz.", None),
    (
        "2. Sarı hücreleri doldur. Sayıları kaynakta gördüğün gibi gir; ondalık ayırıcı programın diline göre virgül (35,7) ya da noktadır (35.7). Sarı sayı hücreleri doluyken Sonuç hâlâ beklemede kalıyorsa öbür ayırıcıyı dene. Kaynakta 0 yazıyorsa boş bırakma, 0 yaz.",
        None,
    ),
    (
        "Bağlantılar: Mavi yazılar kaynağı açar. LibreOffice'te Ctrl tuşunu basılı tutarak tıkla. Sayfa yüklenmezse yenile; ADEME sunucusunun ilk yanıtı gecikebilir. Gıdada açılan sayfadaki LCI_Name dosyadaki ürün adıyla aynı olmalı; değilse Not sütununa yaz.",
        None,
    ),
    (
        '3. "Sonuç" sütunu, satırdaki sarı hücreler dolana kadar "Değer bekleniyor" yazar; bu normaldir. Önce değeri kaynaktan bul, sonra yaz. Amaç bağımsız bir okuma; gizli "_ref" sayfasına bakma.',
        None,
    ),
    (
        '4. "FARKLI" çıkan satırda kaynağa bir kez daha bak. Hâlâ farklıysa "Not" sütununa ne gördüğünü yaz; hiçbir değeri uydurma ya da düzeltme.',
        None,
    ),
    ('5. "Genel sorular" sayfasındaki her soruya Evet / Hayır / Emin değilim cevabı ver.', None),
    (
        "6. Dosyayı kaydet ve proje sahibine geri ver. Sonuçlar depodaki belgeye işlenir; onay kararını proje sahibi verir.",
        None,
    ),
    ("", None),
    ("Kaynaklar ve nasıl bakılır", BOLD),
    (
        'Gıda: ADEME, AGRIBALYSE 3.2, "Détail par étape" tablosu: https://data.ademe.fr/datasets/agribalyse-31-detail-par-etape (adreste "31" yazar, açıklaması v3.2 der). Kolay yol: Gıda sayfasında her satırdaki "Aç" bağlantısı, ADEME sunucusundan yalnızca o ürünün satırını açar. Tarayıcıda "Changement_climatique_-_…" ile başlayan altı değer görünür. Agriculture, Transformation, Emballage, Transport ve Supermarché_et_distribution değerlerini aynı adlı sarı sütunlara yaz. "Consommation" (evde tüketim) değerini YAZMA. Bağlantı açılmazsa yukarıdaki sayfanın tablosunda "Code AGB" ile ara.',
        None,
    ),
    (
        "Gıda sütunları: ADEME tabloları Fransızcadır, bu yüzden sütun adları kaynakta göründüğü gibi bırakıldı. Agriculture = tarım (tarlada ve çiftlikte üretim); Transformation = işleme (fabrikada pişirme, peynir yapımı gibi); Emballage = ambalaj; Transport = taşıma; Supermarché et distribution = market ve dağıtım (depolama, soğutma); Consommation = tüketim (evde pişirme ve buzdolabı). Consommation bilerek toplama katılmaz, çünkü evde kullanılan enerji uygulamada enerji kategorisinde sayılacak (MET-006).",
        None,
    ),
    (
        "Porsiyon: Sağlık Bakanlığı, Turkey Dietary Guidelines 2015 (TÜBER), yayın no 1046, İngilizce baskı: https://hsgm.saglik.gov.tr/depo/birimler/saglikli-beslenme-ve-hareketli-hayat-db/Dokumanlar/Kitaplar/Turkiye-Beslenme-Rehberi-ingilizce.pdf . Sayfa numaraları PDF görüntüleyicinin gösterdiği sayfadır; kitabın üstüne basılı numara bir eksik olabilir.",
        None,
    ),
    (
        'Ulaşım: İngiltere DESNZ, "Greenhouse gas reporting: conversion factors 2026", "full set" Excel dosyası: https://www.gov.uk/government/publications/greenhouse-gas-reporting-conversion-factors-2026 . Okul ağında açılmayabilir; evden dene. Dosyada hangi sayfaya ve satıra bakılacağı tabloda yazıyor. Uçuşlarda "Without RF" başlıklı sütunları kullan.',
        None,
    ),
    (
        'Elektrik: Enerji ve Tabii Kaynaklar Bakanlığı, "Türkiye Elektrik Üretimi ve Elektrik Tüketim Noktası Emisyon Faktörleri", 2024 yılı bilgi formu: https://enerji.gov.tr/evced-cevre-ve-iklim-elektrik-uretim-tuketim-emisyon-faktorleri',
        None,
    ),
    ("", None),
    ("Ulaşım hesabı hakkında", BOLD),
    (
        "DESNZ, CH4 ve N2O değerlerini AR5 katsayılarıyla (28 ve 265) CO2e olarak verir. Proje IPCC AR6 kullandığı için dosya bunları kendisi 29,8/28 ve 273/265 ile çarpar. Senin işin yalnızca DESNZ tablosundaki dört sayıyı okumak.",
        None,
    ),
    ("", None),
    ("Kontrolü yapan", BOLD),
    ("Ad soyad:", None),
    ("Tarih:", None),
    ("Not:", None),
]
if arguments.cabins:
    text = [
        ("CarbonLite kontrol listesi: ek uçuş değerleri", "title"),
        (
            "Asıl listeye ek dört satır. Uygulamaya ekonomi dışındaki kabin sınıfları eklendi. İçindeki hiçbir değer henüz onaylı değildir.",
            None,
        ),
        ("", None),
        ("Adımlar", BOLD),
        (
            '1. İngiltere DESNZ sayfasını aç ve "full set" Excel dosyasını indir (asıl listedeki dosyanın aynısı): https://www.gov.uk/government/publications/greenhouse-gas-reporting-conversion-factors-2026 . Okul ağında açılmayabilir; evden dene.',
            None,
        ),
        (
            '2. "Ulaşım (DESNZ)" sayfasındaki her satır için ilk üç sayıyı "Business travel- air" sayfasından, WTT sayısını "WTT- business travel- air" sayfasından oku ve sarı hücrelere yaz. İlk sayfada "Without RF" başlıklı sütunları kullan.',
            None,
        ),
        (
            '3. "Sonuç" sütunu kendiliğinden dolar. "FARKLI" çıkarsa kaynağa bir kez daha bak; hâlâ farklıysa Not sütununa ne gördüğünü yaz.',
            None,
        ),
        ("4. Aşağıya adını ve tarihi yaz, dosyayı kaydet ve proje sahibine geri ver.", None),
        ("", None),
        ("Ad soyad:", None),
        ("Tarih:", None),
        ("Not:", None),
    ]
for i, (t, f) in enumerate(text, 1):
    c = ws.cell(i, 1, t)
    c.alignment = WRAP
    if f == "title":
        c.font = Font(bold=True, size=14)
    elif f:
        c.font = f
for r in range(len(text) - 2, len(text) + 1):
    ws.cell(r, 2).fill = INPUT
ws.column_dimensions["A"].width = 110
ws.column_dimensions["B"].width = 40

ref = wb.create_sheet("_ref")
refrow = [0]


def refcell(value: float) -> str:
    refrow[0] += 1
    ref.cell(refrow[0], 1, value)
    return f"_ref!$A${refrow[0]}"


def sheet(title: str, headers: list[str], widths: list[int]) -> Worksheet:
    s = wb.create_sheet(title)
    for j, (h, w) in enumerate(zip(headers, widths, strict=True), 1):
        c = s.cell(1, j, h)
        c.font = BOLD
        c.fill = HEAD
        c.alignment = WRAP
        s.column_dimensions[L(j)].width = w
    s.freeze_panes = "A2"
    s.row_dimensions[1].height = 60
    return s


def link_to(s: Worksheet, row: int, column: int, url: str) -> None:
    cell = s.cell(row, column)
    cell.hyperlink = url
    cell.font = Font(color="1F5E8A", underline="single")


def colour(s: Worksheet, col: str, last: int) -> None:
    if last < 2:  # no rows below the header
        return
    rng = f"{col}2:{col}{last}"
    s.conditional_formatting.add(
        rng,
        FormulaRule(formula=[f'{col}2="Uyuşuyor"'], fill=PatternFill("solid", fgColor="C6EFCE")),
    )
    s.conditional_formatting.add(
        rng, FormulaRule(formula=[f'{col}2="FARKLI"'], fill=PatternFill("solid", fgColor="FFC7CE"))
    )


SEL = (
    "Code_AGB,LCI_Name," + ",".join("Changement_climatique_-_" + p for p in [*P, "Consommation"])
).replace("é", "%C3%A9")
# ADEME's own column names, in French, so they can be matched in the source.
STAGES = [
    "Agriculture\n(tarım)",
    "Transformation\n(işleme)",
    "Emballage\n(ambalaj)",
    "Transport\n(taşıma)",
    "Supermarché et distribution\n(market ve dağıtım)",
]
s = sheet(
    "Gıda",
    [
        "Anket grubu",
        "Code AGB",
        "Ürün (LCI Name)",
        "Kaynak satırı",
        *STAGES,
        "Toplam (evde tüketim hariç)",
        "Sonuç",
        "Not",
    ],
    [16, 10, 40, 12, 13, 14, 13, 12, 17, 14, 18, 30],
)
for i, (g, c, n, v) in enumerate(food, 2):
    for j, x in enumerate([g, c, n], 1):
        s.cell(i, j, x)
    s.cell(i, 4, "Aç")
    link_to(
        s,
        i,
        4,
        f"https://data.ademe.fr/data-fair/api/v1/datasets/agribalyse-31-detail-par-etape/lines?qs=Code_AGB:%22{c}%22&select={SEL}",
    )
    for j in (5, 6, 7, 8, 9, 12):
        s.cell(i, j).fill = INPUT
    s.cell(i, 10, f'=IF(COUNT(E{i}:I{i})=5,SUM(E{i}:I{i}),"")').number_format = "0.000"
    r = refcell(v)
    s.cell(i, 11, f'=IF(COUNT(E{i}:I{i})<5,"{WAIT}",IF(ABS(J{i}-{r})<=0.001,"Uyuşuyor","FARKLI"))')
colour(s, "K", len(food) + 1)

por = [
    ("Kırmızı et, tavuk (pişmiş)", 80, "181, 208"),
    ("Balık (pişmiş)", 150, "181, 208"),
    ("Bir yumurta", 50, "138 (Tablo 9.5)"),
    ("Beyaz peynir", 60, "149, 208"),
    ("Kaşar", 40, "149, 208"),
    ("Yoğurt", 240, "139 (Tablo 9.7)"),
    ("Kuru baklagil (pişmiş)", 130, "149, 181"),
    ("Ekmek", 50, "183 (Ek 2.1.5)"),
    ("Pirinç pilavı (pişmiş)", 90, "183 (Ek 2.1.5)"),
    ("Makarna (haşlanmış)", 75, "183 (Ek 2.1.5)"),
    ("Bulgur pilavı (pişmiş)", 90, "183 (Ek 2.1.5)"),
    ("Sebze (yapraklı olmayan)", 150, "151"),
    ("Yapraklı sebze (çiğ)", 75, "151"),
    ("Patates", 90, "151"),
    ("Meyve", 150, "151, 208"),
]
s = sheet(
    "Porsiyon",
    [
        "Porsiyon",
        "Bakılacak PDF sayfası (bağlantı)",
        "Kaynaktaki gram",
        "Kaynakta çiğ mi, pişmiş mi yazıyor?",
        "Sonuç",
        "Not",
    ],
    [28, 18, 14, 26, 18, 30],
)
for i, (n, gm, p) in enumerate(por, 2):
    s.cell(i, 1, n)
    s.cell(i, 2, p)
    # Opens the PDF on the first page named in the cell.
    link_to(s, i, 2, f"{TUBER}#page={p[:3]}")
    for j in (3, 4, 6):
        s.cell(i, j).fill = INPUT
    r = refcell(gm)
    s.cell(i, 5, f'=IF(C{i}="","{WAIT}",IF(C{i}={r},"Uyuşuyor","FARKLI"))')
colour(s, "E", len(por) + 1)

LAND = "Business travel- land / WTT- pass vehs & travel- land"
AIR = "Business travel- air / WTT- business travel- air"
tr = [
    (
        "Benzin (100% mineral petrol), litre",
        "Fuels / WTT- fuels",
        "Liquid fuels → Petrol (100% mineral petrol) → litres",
        2.33955,
        0.0082,
        0.00597,
        0.60664,
    ),
    (
        "Dizel (100% mineral diesel), litre",
        "Fuels / WTT- fuels",
        "Liquid fuels → Diesel (100% mineral diesel) → litres",
        2.62818,
        0.00029,
        0.03308,
        0.62409,
    ),
    (
        "LPG, litre",
        "Fuels / WTT- fuels",
        "Gaseous fuels → LPG → litres",
        1.55491,
        0.00136,
        0.00086,
        0.18551,
    ),
    (
        "Motosiklet (Average), araç-km",
        LAND,
        "Motorbike → Average → km",
        0.11138,
        0.00177,
        0.00052,
        0.02956,
    ),
    (
        "Taksi (Regular taxi), yolcu-km",
        LAND,
        "Taxis → Regular taxi → passenger.km",
        0.14742,
        0.0,
        0.00119,
        0.03697,
    ),
    (
        "Şehir içi otobüs (Average local bus), yolcu-km",
        LAND,
        "Bus → Average local bus → passenger.km",
        0.10077,
        0.00001,
        0.00073,
        0.02649,
    ),
    (
        "Şehirlerarası otobüs (Coach), yolcu-km",
        LAND,
        "Bus → Coach → passenger.km",
        0.03899,
        0.00001,
        0.00048,
        0.00656,
    ),
    (
        "Vapur (Foot passenger), yolcu-km",
        "Business travel- sea / WTT- business travel- sea",
        "Ferry → Foot passenger → passenger.km",
        0.01848,
        0.00001,
        0.00022,
        0.00424,
    ),
    (
        "Uçuş kısa mesafe, ekonomi, yolcu-km",
        AIR,
        "Flights → Short-haul, to/from UK → Economy class → passenger.km (Without RF)",
        0.07344,
        0.00001,
        0.0009,
        0.02249,
    ),
    (
        "Uçuş uzun mesafe, ekonomi, yolcu-km",
        AIR,
        "Flights → Long-haul, to/from UK → Economy class → passenger.km (Without RF)",
        0.06826,
        0.00001,
        0.00099,
        0.02461,
    ),
    (
        "Uçuş, İngiltere dışı uluslararası, ekonomi, yolcu-km",
        AIR,
        "Flights → International, to/from non-UK → Economy class → passenger.km (Without RF)",
        0.06382,
        0.00001,
        0.00067,
        0.01656,
    ),
]
if arguments.cabins:
    SHORT, OTHER = "Short-haul, to/from UK", "International, to/from non-UK"
    tr = [
        (
            f"Uçuş, {turkish}, yolcu-km",
            AIR,
            f"Flights → {haul} → {cabin} → passenger.km (Without RF)",
            *values,
        )
        for turkish, haul, cabin, *values in [
            ("yurt içi, business", SHORT, "Business class", 0.11016, 0.00001, 0.00135, 0.03373),
            (
                "yurt dışı, premium ekonomi",
                OTHER,
                "Premium economy class",
                0.10211,
                0.00001,
                0.00106,
                0.02649,
            ),
            ("yurt dışı, business", OTHER, "Business class", 0.18507, 0.00002, 0.00192, 0.04802),
            ("yurt dışı, first", OTHER, "First class", 0.25527, 0.00002, 0.00265, 0.06623),
        ]
    ]
s = sheet(
    "Ulaşım (DESNZ)",
    [
        "Faktör",
        "DESNZ sayfaları (bağlantı)",
        "Satır",
        "kg CO2e of CO2 per unit",
        "kg CO2e of CH4 per unit",
        "kg CO2e of N2O per unit",
        "WTT kg CO2e",
        "Aday (AR6, kuyudan tekere)",
        "Sonuç",
        "Not",
    ],
    [34, 30, 46, 14, 14, 14, 12, 16, 18, 30],
)
for i, (n, sh, row, co2, ch4, n2o, wtt) in enumerate(tr, 2):
    s.cell(i, 1, n)
    s.cell(i, 2, sh)
    link_to(s, i, 2, DESNZ)
    s.cell(i, 3, row)
    for j in (4, 5, 6, 7, 10):
        s.cell(i, j).fill = INPUT
    s.cell(
        i, 8, f'=IF(COUNT(D{i}:G{i})=4,D{i}+E{i}*29.8/28+F{i}*273/265+G{i},"")'
    ).number_format = "0.00000"
    r = refcell(co2 + ch4 * 29.8 / 28 + n2o * 273 / 265 + wtt)
    s.cell(i, 9, f'=IF(COUNT(D{i}:G{i})<4,"{WAIT}",IF(ABS(H{i}-{r})<=0.00002,"Uyuşuyor","FARKLI"))')
colour(s, "I", len(tr) + 1)

s = sheet(
    "Elektrik (ETKB)",
    [
        "Değer, 2024 bilgi formu (bağlantı)",
        "Kaynaktaki t CO2-eşd./MWh",
        "Kaynaktaki t CO2/MWh",
        "Sonuç",
        "Not",
    ],
    [48, 18, 18, 18, 30],
)
for i, (n, v) in enumerate(
    [
        ("Dağıtım hattından bağlı tüketim noktası (uygulamada kullanılacak)", 0.462),
        ("İletim hattından bağlı tüketim noktası", 0.433),
        ("Türkiye geneli elektrik üretimi", 0.427),
    ],
    2,
):
    s.cell(i, 1, n)
    link_to(s, i, 1, ETKB)
    for j in (2, 3, 5):
        s.cell(i, j).fill = INPUT
    r = refcell(v)
    s.cell(i, 4, f'=IF(B{i}="","{WAIT}",IF(ABS(B{i}-{r})<=0.0005,"Uyuşuyor","FARKLI"))')
colour(s, "D", 4)

q = [
    ("Gıda", "Tablonun açıklaması AGRIBALYSE v3.2 diyor mu?"),
    ("Gıda", 'Lisans "Licence Ouverte / Etalab" mi?'),
    (
        "Gıda",
        "Kaynak, iklim değişikliği göstergesinin EF 3.1 yöntemiyle hesaplandığını söylüyor mu? (Bulduğun cümleyi Not sütununa yaz.)",
    ),
    ("Gıda", "Kaşar için Gouda (Code 12736) kullanılması makul mü?"),
    ("Porsiyon", "Kitapta porsiyonların yenebilir kısım olduğu yazıyor mu (s. 151)?"),
    ("Ulaşım", "DESNZ sayfası Open Government Licence v3.0 diyor mu?"),
    (
        "Ulaşım",
        'DESNZ metodoloji belgesinin 1.21 maddesindeki Tablo 1’de "WTT Fuel" ve "WTT Passenger Land Transport" hangi GWP sütununda işaretli: AR4 mü, AR5 mi? (Not sütununa yaz.)',
    ),
    ("Ulaşım", "Uçuş faktörlerine %8 mesafe payının zaten eklendiği yazıyor mu (madde 8.37–8.38)?"),
    ("Elektrik", "ETKB formu 2024 dönemi için mi ve yayın tarihi 10.12.2026 mı?"),
    ("Elektrik", "Formda kullanılan GWP değerleri (AR4/AR5) yazıyor mu?"),
    ("Hepsi", "Kaynakta bulduğun bir değer bu formdakinden farklı mıydı? Hangisi ve neden (Not)?"),
]
s = sheet("Genel sorular", ["Konu", "Soru", "Cevap", "Not"], [12, 80, 16, 40])
dv = DataValidation(type="list", formula1='"Evet,Hayır,Emin değilim"', allow_blank=True)
s.add_data_validation(dv)
for i, (a, b) in enumerate(q, 2):
    s.cell(i, 1, a)
    s.cell(i, 2, b).alignment = WRAP
    for j in (3, 4):
        s.cell(i, j).fill = INPUT
    dv.add(f"C{i}")

s = wb.create_sheet("Özet", 1)
for j, hh in enumerate(["Sayfa", "Satır", "Dolduruldu", "Uyuşuyor", "FARKLI"], 1):
    c = s.cell(1, j, hh)
    c.font = BOLD
    c.fill = HEAD
    s.column_dimensions[L(j)].width = 26 if j == 1 else 14
for i, (name, col, n) in enumerate(
    [
        ("Gıda", "K", 54),
        ("Porsiyon", "E", 15),
        ("Ulaşım (DESNZ)", "I", 11),
        ("Elektrik (ETKB)", "D", 3),
    ],
    2,
):
    rng = f"'{name}'!{col}2:{col}{n + 1}"
    s.cell(i, 1, name)
    s.cell(i, 2, n)
    s.cell(i, 3, f'=COUNTIF({rng},"Uyuşuyor")+COUNTIF({rng},"FARKLI")')
    s.cell(i, 4, f'=COUNTIF({rng},"Uyuşuyor")')
    s.cell(i, 5, f'=COUNTIF({rng},"FARKLI")')
s.cell(7, 1, "Toplam").font = BOLD
for j, col in ((2, "B"), (3, "C"), (4, "D"), (5, "E")):
    s.cell(7, j, f"=SUM({col}2:{col}5)").font = BOLD
s.cell(
    9, 1, "Bu sayfa kendiliğinden dolar. Başta hepsi 0 görünür; değerler girildikçe artar."
).alignment = WRAP
if arguments.cabins:
    for title in ("Özet", "Gıda", "Porsiyon", "Elektrik (ETKB)", "Genel sorular"):
        del wb[title]
ref.sheet_state = "veryHidden"
wb.save(OUT)
print(OUT)
