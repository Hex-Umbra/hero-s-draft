"""Trois facons de faire grandir un boss avec l'acte, contre la force reelle des heros (force_heros.py).

    python force_par_acte.py <dossier run_journal> [autre dossier...]

Degats par tour : la mediane des medianes des parties qui ont au moins 6 tours a cet acte. m(acte) vient du jeu
(valeurs_tier4.m_act, sur encounters.json). Les trois croissances sont rapportees a l'acte 1.
"""
import io
import math
import os
import re
import statistics as st
import subprocess
import sys
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-10_vague_8_prerequis"))
from valeurs_tier4 import m_act  # noqa: E402

out = subprocess.run([sys.executable, os.path.join(HERE, "force_heros.py"), *sys.argv[1:]], capture_output=True,
                     text=True, encoding="utf-8", env=dict(os.environ, PYTHONIOENCODING="utf-8")).stdout
rows = defaultdict(list)
for line in io.StringIO(out):
    hit = re.match(r"(\w+) \S+ (\d+) \| tours (\d+) \| PV max (\d+) \| degats/tour median (\d+)", line)
    if hit and int(hit[3]) >= 6:
        rows[int(hit[2])].append((hit[1], int(hit[4]), int(hit[5])))
base = st.median(d for _, _, d in rows[1])
xs, ys = [], []
for act in sorted(rows):
    m, dmg = m_act(act), st.median(d for _, _, d in rows[act])
    for _, _, d in rows[act]:
        if act > 1:
            xs.append(math.log(m))
            ys.append(math.log(d / base))
    print(f"acte {act} : {len(rows[act])} parties, degats/tour {dmg:.0f} (x{dmg / base:.1f}), PV max "
          f"{st.median(h for _, h, _ in rows[act]):.0f} | m x{m:.1f}, m2 x{m * m:.1f}, racine x{m ** 0.5:.2f}")
print("exposant ajuste : degats du heros = m ^", round(sum(x * y for x, y in zip(xs, ys)) / sum(x * x for x in xs), 2))
for act in (1, 3, 5, 8):
    d, hp, m = st.median(d for _, _, d in rows[act]), st.median(h for _, h, _ in rows[act]), m_act(act)
    print(f"acte {act} : boss de 150 PV et un gros coup de 30 a l'acte 1 ->",
          " | ".join(f"{n} {150 * a:.0f} PV ({150 * a / d:.1f} tours), coup {30 * b:.0f} ({30 * b / hp:.0%})"
                     for n, a, b in (("fixe", 1, 1), ("m", m, m), ("propre", m * m, m ** 0.5))))
print({a: (round(m_act(a), 1), round(m_act(a) ** 2), round(m_act(a) ** 0.5, 2)) for a in (10, 15, 20, 25)})
