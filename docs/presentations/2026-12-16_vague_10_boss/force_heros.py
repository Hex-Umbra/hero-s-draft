"""La force d'un heros par acte, lue dans les journaux de vraies parties (run_journal/, hors de git).

    python force_heros.py <dossier run_journal> [autre dossier...]

Par heros et par acte : PV max, degats bruts par tour (tours qui ne finissent pas le combat), Armure en fin de tour.
Puis chaque combat de boss : tours, PV max du boss, PV perdus, plus gros tour ennemi.
"""
import glob
import json
import os
import statistics as st
import sys
from collections import defaultdict

turns, bosses = defaultdict(list), []
for path in sorted(p for folder in sys.argv[1:] for p in glob.glob(os.path.join(folder, "run_*.jsonl"))):
    kind, hero, version, start, peak, foe, n = None, "?", "?", None, 0, None, 0
    for line in open(path, encoding="utf-8"):
        try:
            e = json.loads(line)
        except ValueError:
            continue
        if e["type"] == "run_start":
            hero, version = e["hero"], e["version"]
        elif e["type"] == "encounter":
            kind, peak, start, n, foe = e["nodeType"], 0, None, 0, e["enemies"]
        elif e["type"] == "turn_end":
            me = next((a for a in e["actors"] if a["actor"] == "hero"), None)
            if me is None:
                continue
            start = start or me
            if e["side"] == "hero":
                n += 1
                alive = any(a["hp"] > 0 for a in e["actors"] if a["actor"] != "hero")
                turns[hero, version, e["act"]].append((me["maxHp"], me["raw"] if alive else None, me["armor"]))
            else:
                peak = max(peak, me["taken"] + me["absorbed"])
        elif e["type"] == "combat_end" and kind == "boss":
            bosses.append((hero, version, e["act"], [(f["id"], f["hp"], f["damage"]) for f in foe], n, peak, start and start["maxHp"],
                           {k: e.get(k) for k in ("victory", "outcome", "hpStart", "hpEnd")}))

for key in sorted(turns, key=str):
    rows = turns[key]
    raw = [r for _, r, _ in rows if r is not None]
    print(*key, "| tours", len(rows), "| PV max", max(r[0] for r in rows), "| degats/tour median",
          round(st.median(raw)) if raw else "-", "max", max(raw, default=0), "| armure mediane", round(st.median(r[2] for r in rows)),
          "max", max(r[2] for r in rows))
print()
for b in bosses:
    print(*b)
