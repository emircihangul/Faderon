# Hazır besin listesini üretir:
#   python tool/gen_foods.py tool/data/usda_sr assets/seed/foods.json
# tool/data/usda_sr = USDA FoodData Central "SR Legacy (April 2018) CSV" klasörü (CC0, repoya girmez).
# Veri: tool/foods/base.py (temel besinler), portions.py (porsiyonlar), recipes.py (yemek tarifleri).
# ID = uuid5(isim alanı, key) -> key değişmedikçe ID sabit. Listeyi değiştirince SEED_VERSION'ı artır.
import csv, json, os, re, sys, uuid
from collections import Counter

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "foods"))
from base import B, APPROX
from portions import P, UNITS
from recipes import R, H

SEED_VERSION = 2  # v1: 308 temel + 191 yemek; v2: sporcu besinleri (+15 temel, +6 yemek)
# Eski proje adı bilerek duruyor: hazır içerik id'leri bu ad alanından üretilir, değişirse id'ler kayar.
NS = uuid.uuid5(uuid.NAMESPACE_URL, "gym_app/seed/foods")
NUTR = {"1008": "kcal", "1003": "protein", "1005": "carbs", "1004": "fat", "1079": "fiber", "2000": "sugar", "1093": "sodium_mg", "1018": "alcohol"}
KEYS = ["kcal", "protein", "carbs", "fat", "fiber", "sugar", "sodium_mg", "alcohol"]

def load_usda(d):
    ndb = {r["fdc_id"]: r["NDB_number"] for r in csv.DictReader(open(os.path.join(d, "sr_legacy_food.csv"), encoding="utf-8"))}
    desc = {ndb[r["fdc_id"]]: r["description"] for r in csv.DictReader(open(os.path.join(d, "food.csv"), encoding="utf-8")) if r["fdc_id"] in ndb}
    n = {}
    for r in csv.DictReader(open(os.path.join(d, "food_nutrient.csv"), encoding="utf-8")):
        k = NUTR.get(r["nutrient_id"]); f = ndb.get(r["fdc_id"])
        if k and f: n.setdefault(f, {})[k] = float(r["amount"])
    return desc, n

def per100(ref, usda):
    if ref.startswith("="):
        kcal, p, c, f = map(float, ref[1:].split(","))
        return {"kcal": kcal, "protein": p, "carbs": c, "fat": f}
    v = usda[ref[1:]]
    assert "kcal" in v, ref
    return dict(v)

def parse_portions(spec, key):
    out = []
    for part in [s.strip() for s in spec.split(",") if s.strip()]:
        m = re.fullmatch(r"L([\d.]+)", part)
        if m:  # sıvı: yoğunluktan hacim birimleri
            d = float(m.group(1)); has_default = any(o[2] for o in out) or "*" in spec
            for u in ["water_glass", "glass", "tea_glass", "cup", "tbsp"]:
                out.append([u, round(UNITS[u][2] * d, 1), u == "water_glass" and not has_default])
            continue
        u, g = part.split("=")
        dflt = g.endswith("*"); g = float(g.rstrip("*"))
        assert u in UNITS, (key, u)
        out.append([u, g, dflt])
    # aynı birim iki kez gelirse sonuncusu (açık yazılan) kalsın
    seen = {}
    for o in out: seen[o[0]] = o if (o[0] not in seen or not seen[o[0]][2] or o[2]) else seen[o[0]]
    out = list(seen.values())
    assert sum(o[2] for o in out) == 1, (key, spec)
    return [{"unit": u, "grams": g, "default": d} for u, g, d in out]

def r1(x): return round(x, 1)

def main(usda_dir, out_path):
    desc, usda = load_usda(usda_dir)
    foods, vals = [], {}
    for k, g, cu, ref, en, ena, tr, tra in B:
        v = per100(ref, usda); vals[k] = v
        foods.append(dict(key=k, kind="basic", group=g, cuisine=cu, source="usda" if ref.startswith("#") else "estimate",
                          usda_ndb=ref[1:] if ref.startswith("#") else None, approx=k in APPROX, v=v,
                          names=(en, ena, tr, tra), portions=parse_portions(P[k], k)))
    hidden = {h: per100(ref, usda) for h, ref in H.items()}
    rec = {r[0]: r for r in R}
    def dish_vals(k, stack=()):
        if k in vals: return vals[k]
        assert k not in stack, ("döngü", stack)
        _, _, _, _, _, _, ing, y, _ = rec[k]
        tot = {x: 0.0 for x in KEYS}; wt = 0.0
        for name, gr in ing:
            wt += gr
            if name == "water": continue
            src = vals.get(name) or hidden.get(name) or (dish_vals(name, stack + (k,)) if name in rec else None)
            assert src is not None, (k, name)
            for x in KEYS: tot[x] += src.get(x, 0.0) * gr / 100
        cooked = wt * y
        vals[k] = {x: tot[x] * 100 / cooked for x in KEYS}
        return vals[k]
    for k, cu, en, ena, tr, tra, ing, y, por in R:
        foods.append(dict(key=k, kind="dish", group="dish", cuisine=cu, source="recipe", usda_ndb=None, approx=False,
                          v=dish_vals(k), names=(en, ena, tr, tra), portions=parse_portions(por, k)))

    # --- kontroller
    warn = []
    keys = [f["key"] for f in foods]
    dup = [k for k, c in Counter(keys).items() if c > 1]; assert not dup, dup
    for i in (0, 2):
        nm = Counter(f["names"][i].lower() for f in foods); d = [n for n, c in nm.items() if c > 1]
        assert not d, ("aynı ad", d)
    for f in foods:
        v = f["v"]; k = f["key"]
        for x in ("kcal", "protein", "carbs", "fat"):
            assert 0 <= v.get(x, 0) <= (902 if x == "kcal" else 100.5), (k, x, v.get(x))
        assert v["protein"] + v["carbs"] + v["fat"] <= 101, k
        fib = min(v.get("fiber", 0), v["carbs"])
        calc = 4 * v["protein"] + 4 * (v["carbs"] - fib) + 2 * fib + 9 * v["fat"] + 7 * v.get("alcohol", 0)
        # sirke (asetik asit), kakao ve baharatlarda USDA kendi Atwater katsayılarını kullanır; fark beklenen
        if k not in {"vinegar", "balsamic", "red_pepper_flakes", "cocoa"} and abs(calc - v["kcal"]) > max(15, 0.15 * v["kcal"]): warn.append(f'{k}: kcal {v["kcal"]:.0f} vs makro {calc:.0f}')
        for p in f["portions"]:
            assert 0 < p["grams"] <= 2000, (k, p)
        if f["kind"] == "dish": assert v["kcal"] > 0, k

    def aliases(s): return s or None
    out = []
    for f in foods:
        en, ena, tr, tra = f["names"]
        tr_al = ", ".join(a for a in [tra, en] if a)  # İngilizce ad TR aramasında da bulunsun
        v = f["v"]
        o = {"id": str(uuid.uuid5(NS, f["key"])), "key": f["key"], "kind": f["kind"], "group": f["group"], "cuisine": f["cuisine"],
             "source": f["source"]}
        if f["usda_ndb"]: o["usda_ndb"] = f["usda_ndb"]
        if f["approx"]: o["approx"] = True
        o["per100g"] = {"kcal": round(v["kcal"]), "protein": r1(v["protein"]), "carbs": r1(v["carbs"]), "fat": r1(v["fat"])}
        for x in ("fiber", "sugar"):
            if x in v: o["per100g"][x] = r1(v[x])
        if "sodium_mg" in v: o["per100g"]["sodium_mg"] = round(v["sodium_mg"])
        o["names"] = {"en": {"name": en, "aliases": aliases(ena)}, "tr": {"name": tr, "aliases": aliases(tr_al)}}
        o["portions"] = f["portions"]
        out.append(o)
    units = {u: {"tr": t, "en": e, "ml": ml, "regions": rg} for u, (t, e, ml, rg) in UNITS.items()}
    used = {p["unit"] for f in foods for p in f["portions"]}
    assert used <= set(units), used - set(units)
    data = {"version": SEED_VERSION, "source": "USDA FoodData Central SR Legacy (CC0) + recipe calculations", "units": units, "foods": out}
    with open(out_path, "w", encoding="utf-8") as fh:
        json.dump(data, fh, ensure_ascii=False, separators=(",", ":"))
    print(len(out), "besin:", dict(Counter(f["kind"] for f in out)))
    print("mutfak:", dict(Counter(f["cuisine"] for f in out)))
    for w in warn: print("UYARI", w)

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
