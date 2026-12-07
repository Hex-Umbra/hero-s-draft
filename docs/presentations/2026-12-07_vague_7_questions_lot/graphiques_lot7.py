"""Les trois graphiques SVG de la page des questions de la vague 7 (Q1, Q5, Q6).

    python graphiques_lot7.py <dossier_de_sortie>

Q1 : la part de chaque tier dans le tirage d'un combat normal, actes 1 a 30, par la regle A7 du fichier de lot :
     poids = fondu x max(plancher, 0,9^max(0, age - 8)) ; fondu = (b/S - 0,8)/0,4 borne a [0, 1], le tier 1 sans
     fondu ; age = actes ecoules depuis l'acte du seuil ; budget normal A2 ; seuils 315, 590, 865, 1 140. Cinq tiers,
     comme la projection de B203 (les tiers 4 et 5 n'ont pas encore d'ennemi : leur part irait aujourd'hui aux
     tiers 1 a 3).
Q5 : l'or par acte, aujourd'hui / 0,26 / 0,40 or par point de budget, repris de la table du fichier de lot (Q5).
Q6 : le ratio tours pour mourir / tours pour tuer et les tours d'un combat normal, aux actes 1 et 2, des trois runs
     du rapport du 06/12 (§3), juges par les deux options.
"""
import os
import sys

OUT = sys.argv[1]
FONT = "Segoe UI, system-ui, sans-serif"
INK, MUTED, GRID, BG = "#1d1c24", "#5d5a66", "#ddd8cc", "#ffffff"
TIER_C = {1: "#5b9a3c", 2: "#2f72b8", 3: "#8457c8", 4: "#d9822b", 5: "#c23b22"}


def budget(a):
    return [28, 61, 122, 176, 278][a - 1] if a <= 5 else 40 + 55 * (a - 1)


SEUILS = {2: 315, 3: 590, 4: 865, 5: 1140}


def act_of(b):
    return (b - 40) / 55 + 1      # tous les seuils sont au-dela de l'acte 6, sur la formule


def shares(a, floor):
    b = budget(a)
    w = {}
    for tier in range(1, 6):
        if tier == 1:
            fade, a0 = 1.0, 1.0
        else:
            fade = max(0.0, min(1.0, (b / SEUILS[tier] - 0.8) / 0.4))
            a0 = act_of(SEUILS[tier])
        age = (act_of(b) if b >= 315 else a) - a0
        w[tier] = fade * max(floor, 0.9 ** max(0.0, age - 8)) if fade > 0 else 0.0
    tot = sum(w.values())
    return {k: v / tot for k, v in w.items()}


def text(x, y, s, size=13, fill=INK, anchor="start", weight="normal"):
    return (f'<text x="{x:.1f}" y="{y:.1f}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" '
            f'font-weight="{weight}">{s}</text>')


def svg(w, h, body, title):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" '
            f'font-family="{FONT}" role="img" aria-label="{title}"><rect width="{w}" height="{h}" fill="{BG}"/>'
            + "".join(body) + "</svg>")


# --- Q1 ------------------------------------------------------------------------------------------------------------

def q1_panel(x0, y0, w, h, floor, label):
    out = [text(x0, y0 - 14, label, 15, weight="bold")]
    acts = list(range(1, 31))
    sx = lambda a: x0 + (a - 1) / 29 * w  # noqa: E731
    sy = lambda p: y0 + h - p * h  # noqa: E731
    data = [shares(a, floor) for a in acts]
    for p in (0, 0.25, 0.5, 0.75, 1):
        out.append(f'<line x1="{x0}" x2="{x0 + w}" y1="{sy(p):.1f}" y2="{sy(p):.1f}" stroke="{GRID}"/>')
        out.append(text(x0 - 6, sy(p) + 4, f"{round(p * 100)} %", 11, MUTED, "end"))
    low = [0.0] * 30
    for tier in range(1, 6):
        high = [low[i] + data[i][tier] for i in range(30)]
        pts = [f"{sx(a):.1f},{sy(high[i]):.1f}" for i, a in enumerate(acts)]
        pts += [f"{sx(a):.1f},{sy(low[i]):.1f}" for i, a in reversed(list(enumerate(acts)))]
        op = "0.9" if tier <= 3 else "0.55"
        out.append(f'<polygon points="{" ".join(pts)}" fill="{TIER_C[tier]}" fill-opacity="{op}" stroke="#fff" '
                   f'stroke-width="0.8"/>')
        low = high
    for a in (1, 6, 11, 16, 21, 26, 30):
        out.append(text(sx(a), y0 + h + 16, str(a), 11, MUTED, "middle"))
    out.append(text(x0 + w / 2, y0 + h + 34, "acte (combat normal)", 12, MUTED, "middle"))
    # l'acte 21 (la projection) et la part du tier 1 a quelques actes
    for a in (21,):
        out.append(f'<line x1="{sx(a):.1f}" x2="{sx(a):.1f}" y1="{y0}" y2="{y0 + h}" stroke="{INK}" '
                   f'stroke-dasharray="4 3"/>')
    for a in (21, 30):
        p = data[a - 1][1]
        out.append(f'<circle cx="{sx(a):.1f}" cy="{sy(p):.1f}" r="3.5" fill="{INK}"/>')
        out.append(text(sx(a) + (-5 if a == 30 else 5), sy(p) - 9, f"{p * 100:.1f} %".replace(".", ","), 12, INK,
                        "end" if a == 30 else "start", "bold"))
    return out


def q1():
    body = []
    body += q1_panel(70, 50, 470, 260, 0.25, "Plancher 0,25 (recommandé)")
    body += q1_panel(660, 50, 470, 260, 0.10, "Plancher 0,10")
    lx = 70
    for tier in range(1, 6):
        body.append(f'<rect x="{lx}" y="372" width="14" height="14" fill="{TIER_C[tier]}" '
                    f'fill-opacity="{0.9 if tier <= 3 else 0.55}"/>')
        lab = f"tier {tier}" + (" (pas encore d'ennemi)" if tier >= 4 else "")
        body.append(text(lx + 20, 384, lab, 13))
        lx += 110 if tier < 4 else 210
    body.append(text(70, 410, "Pointillé : l'acte 21, la projection de B203 (9 / 16 / 26 / 33 / 16 %). Point noir : "
                              "la part du tier 1.", 12, MUTED))
    return svg(1180, 424, body, "Part de chaque tier par acte, deux planchers")


# --- Q5 ------------------------------------------------------------------------------------------------------------

GOLD = {1: (80, 63, 98), 3: (271, 276, 425), 5: (554, 630, 969), 6: (708, 714, 1098), 10: (1121, 1212, 1865),
        15: (1074, 1836, 2824), 21: (850, 2583, 3975)}


def q5():
    x0, y0, w, h = 80, 30, 700, 300
    sx = lambda a: x0 + (a - 1) / 20 * w  # noqa: E731
    sy = lambda v: y0 + h - v / 4000 * h  # noqa: E731
    body = []
    for v in range(0, 4001, 1000):
        body.append(f'<line x1="{x0}" x2="{x0 + w}" y1="{sy(v):.1f}" y2="{sy(v):.1f}" stroke="{GRID}"/>')
        body.append(text(x0 - 8, sy(v) + 4, f"{v:,}".replace(",", " "), 13, MUTED, "end"))
    for a in GOLD:
        body.append(text(sx(a), y0 + h + 18, str(a), 13, MUTED, "middle"))
    body.append(text(x0 + w / 2, y0 + h + 38, "acte", 14, MUTED, "middle"))
    series = [("aujourd'hui", "#7a7686", "6 4", 0), ("0,26 or par point (recommandé)", "#b07a00", "", 1),
              ("0,40 or par point", "#2f72b8", "", 2)]
    for name, col, dash, k in series:
        pts = " ".join(f"{sx(a):.1f},{sy(v[k]):.1f}" for a, v in GOLD.items())
        body.append(f'<polyline points="{pts}" fill="none" stroke="{col}" stroke-width="{3 if k == 1 else 2.2}" '
                    f'stroke-dasharray="{dash}"/>')
        for a, v in GOLD.items():
            body.append(f'<circle cx="{sx(a):.1f}" cy="{sy(v[k]):.1f}" r="3.5" fill="{col}"/>')
        last = GOLD[21][k]
        body.append(text(sx(21) + 10, sy(last) + 5, f"{last:,}".replace(",", " "), 14, col, "start", "bold"))
    ly = 40
    for name, col, dash, k in series:
        body.append(f'<line x1="{x0 + 20}" x2="{x0 + 50}" y1="{ly}" y2="{ly}" stroke="{col}" stroke-width="3" '
                    f'stroke-dasharray="{dash}"/>')
        body.append(text(x0 + 58, ly + 5, name, 15))
        ly += 26
    return svg(860, 380, body, "Or gagné par acte selon le taux")


# --- Q6 ------------------------------------------------------------------------------------------------------------

CELLS = [("Paladin", 1, 7.22, 1.4), ("Paladin", 2, 5.94, 2.5), ("Berserker", 1, 5.09, 1.0),
         ("Berserker", 2, 5.08, 1.4), ("Mage", 1, 4.95, 1.2), ("Mage", 2, 2.60, 2.0)]
OK_C, BAD_C = "#2e8b3e", "#c0392b"


def q6_panel(x0, y0, w, h, crit, lo, hi, vmax, title, band_lab):
    out = [text(x0, y0 - 12, title, 14, weight="bold")]
    sy = lambda v: y0 + h - v / vmax * h  # noqa: E731
    b_lo, b_hi = (lo if lo is not None else 0), (hi if hi is not None else vmax)
    out.append(f'<rect x="{x0}" y="{sy(b_hi):.1f}" width="{w}" height="{sy(b_lo) - sy(b_hi):.1f}" fill="{OK_C}" '
               f'fill-opacity="0.12"/>')
    for v in (lo, hi):
        if v is not None:
            out.append(f'<line x1="{x0}" x2="{x0 + w}" y1="{sy(v):.1f}" y2="{sy(v):.1f}" stroke="{OK_C}" '
                       f'stroke-width="1.6"/>')
    out.append(text(x0 + w - 4, sy(b_hi) + 14 if hi is not None else y0 + 14, band_lab, 11, OK_C, "end", "bold"))
    step = 1 if vmax <= 4 else 2
    v = 0
    while v <= vmax:
        out.append(text(x0 - 6, sy(v) + 4, str(v), 11, MUTED, "end"))
        v += step
    out.append(f'<line x1="{x0}" x2="{x0}" y1="{y0}" y2="{y0 + h}" stroke="{GRID}"/>')
    n_ok = 0
    for i, cell in enumerate(CELLS):
        val = cell[2] if crit == "ratio" else cell[3]
        ok = (lo is None or val >= lo) and (hi is None or val <= hi)
        n_ok += ok
        cx = x0 + 22 + i * (w - 44) / 5
        out.append(f'<circle cx="{cx:.1f}" cy="{sy(val):.1f}" r="6" fill="{OK_C if ok else BAD_C}"/>')
        out.append(text(cx, sy(val) - 10, f"{val}".replace(".", ","), 11, INK, "middle", "bold"))
        out.append(text(cx, y0 + h + 15, f"{cell[0][0]}{cell[1]}", 11, MUTED, "middle"))
    out.append(text(x0 + w / 2, y0 + h + 32, f"{n_ok} sur 6 dans la cible", 12, OK_C if n_ok == 6 else BAD_C,
                    "middle", "bold"))
    return out


def q6():
    body = []
    pw, ph = 250, 210
    body += q6_panel(60, 100, pw, ph, "ratio", 2, None, 8, "a · ratio : seul le bas juge", "≥ 2")
    body += q6_panel(370, 100, pw, ph, "tours", None, 4, 4, "a · tours : seul le haut juge", "≤ 4")
    body += q6_panel(680, 100, pw, ph, "ratio", 5, 7, 8, "b · ratio : 5 à 7", "5 à 7")
    body += q6_panel(990, 100, pw, ph, "tours", 1, 1.4, 4, "b · tours : 1 à 1,4", "1 à 1,4")
    body.append(text(60, 26, "Les six cellules des actes 1 et 2 du rapport du 06/12 (P Paladin, B Berserker, M Mage ; "
                             "chiffre = acte). Vert : dans la cible ; rouge : hors cible.", 13, MUTED))
    body.append(text(60, 44, "Aujourd'hui (ratio 2 à 4, tours 2 à 4), elles sont presque toutes rouges.", 13, MUTED))
    return svg(1270, 370, body, "Les actes 1 et 2 jugés par les deux options")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for name, fn in (("q1_tiers", q1), ("q5_or", q5), ("q6_actes", q6)):
        with open(os.path.join(OUT, name + ".svg"), "w", encoding="utf-8") as fh:
            fh.write(fn())
        print(name)
    for a in (21, 23, 25, 30):
        print(a, {k: round(v * 100, 1) for k, v in shares(a, 0.25).items()},
              {k: round(v * 100, 1) for k, v in shares(a, 0.10).items()})
