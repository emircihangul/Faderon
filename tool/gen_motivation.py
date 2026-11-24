# Günlük motivasyon içeriğini üretir:
#   python tool/gen_motivation.py assets/motivation
# Veri: tool/motivation/quotes.py, challenges.py, facts.py, templates.py (TR + EN yan yana).
# Çıktı: assets/motivation/<dil>/{quotes,challenges,facts,templates}.json — her dil ayrı dosya,
# ID'ler dilden bağımsız (tekrar önleme ID'ye bakar). İçerik değişince CONTENT_VERSION'ı artır.
import json, os, re, sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "motivation"))
from quotes import Q
from challenges import C
from facts import F
from templates import T

CONTENT_VERSION = 1  # v1: 150 söz, 60 meydan okuma, 63 bilgi kartı, 23 şablon
LANGS = ["tr", "en"]

TONES = {"push", "neutral", "gentle"}
QUOTE_TOPICS = {"training", "movement", "nutrition", "water", "sleep", "rest", "habits", "body", "mindset"}
AREAS = {"workout", "movement", "nutrition", "water", "sleep", "habits", "body", "mind"}
EFFORTS = {"easy", "medium"}
FACT_TOPICS = {"movement", "workout", "recovery", "nutrition", "water", "sleep", "habits", "mind", "health", "body"}
KINDS = {"data", "lookback", "celebration"}
PLACEHOLDERS = {"n", "habit", "exercise", "then", "now", "value", "volume", "hours", "days"}

LIMITS = {"quote": 140, "ch_title": 32, "ch_detail": 170, "fact_title": 48, "fact_text": 260, "template": 120}

errors = []
def check(cond, msg):
    if not cond: errors.append(msg)

def text_ok(s, where, limit):
    check(isinstance(s, str) and s.strip() == s and s, f"{where}: boş ya da kenarında boşluk var")
    check(len(s) <= limit, f"{where}: {len(s)} karakter (sınır {limit})")
    check("  " not in s, f"{where}: çift boşluk")
    check(s[-1:] in ".!?\"”" or where.endswith("title"), f"{where}: noktalama ile bitmiyor")

def unique(rows, where):
    ids = [r[0] for r in rows]
    check(len(ids) == len(set(ids)), f"{where}: tekrarlanan ID")
    return ids

def placeholders(s): return set(re.findall(r"\{(\w+)\}", s))

def build():
    out = {l: {} for l in LANGS}

    # --- sözler ---
    unique(Q, "quotes")
    for l in LANGS: out[l]["quotes"] = []
    for i, tone, topic, tr, en in Q:
        check(re.fullmatch(r"q\d{3}", i), f"{i}: ID biçimi")
        check(tone in TONES, f"{i}: ton {tone}"); check(topic in QUOTE_TOPICS, f"{i}: konu {topic}")
        for l, s in (("tr", tr), ("en", en)):
            text_ok(s, f"{i}.{l}", LIMITS["quote"])
            out[l]["quotes"].append({"id": i, "tone": tone, "topic": topic, "text": s})

    # --- meydan okumalar ---
    unique(C, "challenges")
    for l in LANGS: out[l]["challenges"] = []
    for i, area, effort, gentle, trt, trd, ent, end in C:
        check(re.fullmatch(r"c\d{3}", i), f"{i}: ID biçimi")
        check(area in AREAS, f"{i}: alan {area}"); check(effort in EFFORTS, f"{i}: zorluk {effort}")
        check(isinstance(gentle, bool), f"{i}: gentle bool değil")
        for l, t, d in (("tr", trt, trd), ("en", ent, end)):
            text_ok(t, f"{i}.{l}.title", LIMITS["ch_title"]); text_ok(d, f"{i}.{l}.detail", LIMITS["ch_detail"])
            out[l]["challenges"].append({"id": i, "area": area, "effort": effort, "hard_day_ok": gentle, "title": t, "detail": d})

    # --- bilgi kartları ---
    unique(F, "facts")
    for l in LANGS: out[l]["facts"] = []
    for i, topic, source, year, trt, trx, ent, enx in F:
        check(re.fullmatch(r"f\d{3}", i), f"{i}: ID biçimi")
        check(topic in FACT_TOPICS, f"{i}: konu {topic}")
        check(source and len(source) <= 90, f"{i}: kaynak")
        check(year is None or 1950 <= year <= 2026, f"{i}: yıl")
        for l, t, x in (("tr", trt, trx), ("en", ent, enx)):
            text_ok(t, f"{i}.{l}.title", LIMITS["fact_title"]); text_ok(x, f"{i}.{l}.text", LIMITS["fact_text"])
            item = {"id": i, "topic": topic, "title": t, "text": x, "source": source}
            if year: item["year"] = year
            out[l]["facts"].append(item)

    # --- şablonlar ---
    unique(T, "templates")
    for l in LANGS: out[l]["templates"] = []
    for i, kind, cond, tr, en in T:
        check(kind in KINDS, f"{i}: tür {kind}")
        check(set(cond) <= {"min", "at"}, f"{i}: koşul anahtarı")
        ph = placeholders(tr)
        check(ph == placeholders(en), f"{i}: TR/EN yer tutucuları farklı")
        check(ph <= PLACEHOLDERS, f"{i}: bilinmeyen yer tutucu {ph - PLACEHOLDERS}")
        check(set(cond.get("min", {})) <= ph, f"{i}: min koşulu metinde olmayan yer tutucuya bakıyor")
        check("at" not in cond or "n" in ph, f"{i}: 'at' koşulu {{n}} istiyor")
        check(not re.search(r"\}['’]?[a-zçğıöşü]", tr), f"{i}: TR'de yer tutucudan sonra ek var")
        for l, s in (("tr", tr), ("en", en)):
            text_ok(s, f"{i}.{l}", LIMITS["template"])
            item = {"id": i, "kind": kind, "text": s}
            if cond.get("min"): item["min"] = cond["min"]
            if cond.get("at"): item["at"] = cond["at"]
            out[l]["templates"].append(item)

    # aynı dilde aynı metin iki kez olmasın
    for l in LANGS:
        for name, key in (("quotes", "text"), ("challenges", "title"), ("facts", "title")):
            texts = [x[key].lower() for x in out[l][name]]
            dup = {t for t in texts if texts.count(t) > 1}
            check(not dup, f"{l}/{name}: tekrar eden metin {dup}")
    return out

def main(out_dir):
    out = build()
    if errors:
        print("\n".join(errors)); sys.exit(1)
    for l in LANGS:
        os.makedirs(os.path.join(out_dir, l), exist_ok=True)
        for name, items in out[l].items():
            path = os.path.join(out_dir, l, f"{name}.json")
            with open(path, "w", encoding="utf-8") as f:
                json.dump({"version": CONTENT_VERSION, "lang": l, "items": items}, f, ensure_ascii=False, indent=1)
                f.write("\n")
        gk = os.path.join(out_dir, l, ".gitkeep")
        if os.path.exists(gk): os.remove(gk)
    q = out["tr"]["quotes"]; c = out["tr"]["challenges"]
    print(f"sözler {len(q)} (push {sum(x['tone']=='push' for x in q)}, neutral {sum(x['tone']=='neutral' for x in q)}, gentle {sum(x['tone']=='gentle' for x in q)})")
    print(f"meydan okumalar {len(c)} (zor güne uygun {sum(x['hard_day_ok'] for x in c)})")
    print(f"bilgi kartları {len(out['tr']['facts'])}, şablonlar {len(out['tr']['templates'])}")

if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "assets/motivation")
