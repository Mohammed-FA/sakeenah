"""Builds mobile/assets/data/content.db from the verified sources in database/seed/sources.

Run from the repository root:  py -3 tools/build_content.py
The Quran text is copied byte for byte from Tanzil; nothing here edits it.
"""
import hashlib, io, json, re, sqlite3, zipfile, xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC, OUT = ROOT / "database/seed/sources", ROOT / "mobile/assets/data/content.db"
MARKS = re.compile("[\u0610-\u061a\u064b-\u065f\u0670\u06d6-\u06ed\u0640]")


def norm(s):  # keep identical to normalizeArabic() in quran_repository.dart
    s = MARKS.sub("", s)
    return re.sub("[أإآٱ]", "ا", s).replace("ى", "ي").replace("ة", "ه").replace("ؤ", "و").replace("ئ", "ي")


def tanzil(name):
    out = {}
    for line in (SRC / name).read_text(encoding="utf-8").splitlines():
        if line and not line.startswith("#"):
            s, a, t = line.split("|", 2)
            out[int(s), int(a)] = t
    return out


uth, clean, taf = tanzil("uth.txt"), tanzil("clean.txt"), tanzil("muyassar.txt")
meta = ET.parse(SRC / "quran-data.xml").getroot()
suras = [s.attrib for s in meta.find("suras")]
starts = lambda tag, item: [(int(x.get("sura")), int(x.get("aya"))) for x in meta.find(tag).iter(item)]
pages, juzs, quarters = starts("pages", "page"), starts("juzs", "juz"), starts("hizbs", "quarter")
sajdas = set(starts("sajdas", "sajda"))

assert len(suras) == 114 and len(pages) == 604 and len(juzs) == 30 and len(quarters) == 240
assert len(uth) == 6236 and uth.keys() == clean.keys() == taf.keys()
for s in suras:
    assert all((int(s["index"]), a) in uth for a in range(1, int(s["ayas"]) + 1)), s["name"]

OUT.unlink(missing_ok=True)
db = sqlite3.connect(OUT)
db.executescript("""
CREATE TABLE surah(id INTEGER PRIMARY KEY, name_ar TEXT, name_en TEXT, meaning_en TEXT, type TEXT, ayahs INT, page INT, norm TEXT);
CREATE TABLE ayah(id INTEGER PRIMARY KEY, surah INT, ayah INT, text TEXT, norm TEXT, tafsir TEXT, page INT, juz INT, quarter INT, sajda INT);
CREATE INDEX ayah_surah ON ayah(surah, ayah); CREATE INDEX ayah_page ON ayah(page);
CREATE TABLE adhkar_category(id INTEGER PRIMARY KEY, key TEXT, title TEXT);
CREATE TABLE dhikr(id INTEGER PRIMARY KEY, category INT, text TEXT, count INT, reference TEXT);
CREATE INDEX dhikr_cat ON dhikr(category);
CREATE TABLE city(id INTEGER PRIMARY KEY, name_en TEXT, name_ar TEXT, zone TEXT, lat REAL, lng REAL, population INT, norm TEXT);
CREATE TABLE name_of_allah(id INTEGER PRIMARY KEY, name TEXT, translit TEXT, meaning_en TEXT);
""")
at = lambda marks, k: sum(m <= k for m in marks)
for i, k in enumerate(sorted(uth), 1):
    db.execute("INSERT INTO ayah VALUES(?,?,?,?,?,?,?,?,?,?)",
               (i, *k, uth[k], norm(clean[k]), taf[k], at(pages, k), at(juzs, k), at(quarters, k), k in sajdas))
for s in suras:
    i = int(s["index"])
    db.execute("INSERT INTO surah VALUES(?,?,?,?,?,?,?,?)",
               (i, s["name"], s["tname"], s["ename"], s["type"], int(s["ayas"]), at(pages, (i, 1)), norm(s["name"])))
keys = {26: "morning", 27: "evening", 28: "sleep", 0: "wake", 24: "after_prayer"}
n = 0
for i, (title, c) in enumerate(json.loads((SRC / "hisn.json").read_text(encoding="utf-8")).items()):
    db.execute("INSERT INTO adhkar_category VALUES(?,?,?)", (i, keys.get(i, "dua"), MARKS.sub("", title)))
    for d in c["Adhkar"]:
        n += 1
        db.execute("INSERT INTO dhikr VALUES(?,?,?,?,?)", (n, i, d["Text"].strip(), max(1, int(d["Count"])), d["Reference"]))
names = json.loads((SRC / "asma.json").read_text(encoding="utf-8"))["data"]
assert len(names) == 99
for x in names:
    db.execute("INSERT INTO name_of_allah VALUES(?,?,?,?)", (x["number"], x["name"], x["transliteration"], x["en"]["meaning"]))
# Cities over 100,000 people everywhere, and over 15,000 in countries with an Arabic-speaking public.
ARAB = set("EG SA AE KW QA BH OM YE IQ SY JO LB PS SD LY TN DZ MA MR SO DJ KM".split())
ARABIC, FOREIGN = re.compile("^[\u0620-\u064a ]+$"), re.compile("[پچژگکیۃہےںھڈٹڑېۆەێڵۇۈ]")
raw = zipfile.ZipFile(SRC / "geonames-cities15000.zip").read("cities15000.txt").decode()
for r in (l.split("\t") for l in raw.splitlines()):
    if int(r[14]) < 100000 and r[8] not in ARAB:
        continue
    alts = [x.strip() for x in r[3].split(",") if ARABIC.match(x)]
    clean_ar = [x for x in alts if not FOREIGN.search(x)]
    best = (clean_ar or [r[1]])[0]
    search = "|".join(dict.fromkeys(norm(x).lower() for x in [r[1], r[2], *alts]))
    db.execute("INSERT INTO city VALUES(?,?,?,?,?,?,?,?)", (int(r[0]), r[2], r[2] if best == r[1] else best, r[17], float(r[4]), float(r[5]), int(r[14]), search))
# r[2] is the plain-letter name: the bundled fonts lack letters such as ş and ḩ.
# GeoNames lists spelling variants in no useful order; these well-known names are fixed by hand.
for en, zone, ar in [("Cairo", "Africa/Cairo", "القاهرة"), ("Mecca", "Asia/Riyadh", "مكة المكرمة"), ("Makkah", "Asia/Riyadh", "مكة المكرمة"),
                     ("Medina", "Asia/Riyadh", "المدينة المنورة"), ("Riyadh", "Asia/Riyadh", "الرياض"), ("Jeddah", "Asia/Riyadh", "جدة"),
                     ("Jerusalem", "Asia/Jerusalem", "القدس"), ("Gaza", "Asia/Gaza", "غزة"), ("Amman", "Asia/Amman", "عمّان"),
                     ("Damascus", "Asia/Damascus", "دمشق"), ("Casablanca", "Africa/Casablanca", "الدار البيضاء"), ("Istanbul", "Europe/Istanbul", "إسطنبول"),
                     ("London", "Europe/London", "لندن"), ("Alexandria", "Africa/Cairo", "الإسكندرية"), ("Giza", "Africa/Cairo", "الجيزة"),
                     ("New York City", "America/New_York", "نيويورك"), ("Kuala Lumpur", "Asia/Kuala_Lumpur", "كوالالمبور"), ("Sanaa", "Asia/Aden", "صنعاء")]:
    db.execute("UPDATE city SET name_ar=?, norm=norm||'|'||? WHERE name_en=? AND zone=?", (ar, norm(ar), en, zone))
db.commit(); db.execute("VACUUM")
# Read back: what ships must equal the source.
assert {(s, a): t for s, a, t in db.execute("SELECT surah,ayah,text FROM ayah")} == uth
digest = hashlib.sha256("\n".join(t for t, in db.execute("SELECT text FROM ayah ORDER BY id")).encode()).hexdigest()
print("cities", db.execute("SELECT COUNT(*), SUM(name_ar<>name_en) FROM city").fetchone())
print("ayahs", len(uth), "adhkar", n, "quran sha256", digest, "bytes", OUT.stat().st_size)
