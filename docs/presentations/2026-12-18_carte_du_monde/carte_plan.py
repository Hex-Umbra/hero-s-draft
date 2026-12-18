"""La carte d'un acte, tirée avec les règles du jeu, puis son plan vu d'en haut pour ComfyUI.

    python carte_plan.py [--graine N]

1. Tire la carte de l'acte 1 comme `MapGeneratorService` : dix étages de 2 à 5 nœuds, le combat
   à l'étage 0, une seule élite à l'étage 5, les repos à l'étage 8, les trois boss de la forêt en
   haut ; les liaisons de `MapConnectionBuilder` (1 ou 2 vers l'étage suivant, décalage -1, 0 ou +1,
   et chaque nœud atteint). La graine est retenue si les quotas de `MapValidator` tiennent.
2. Écrit `carte.json` : les nœuds, leur place sur la carte (1280 de large), leurs liaisons et le tracé
   de chaque sentier.
3. Dessine `img/carte_plan.png`, le plan en aplats que Z-Image repeint : la forêt vue d'en haut,
   une clairière à chaque nœud, un sentier de terre par liaison, l'antre des boss en haut.
   Z-Image le repeint à un débruitage de 0.6 : à 0.8, il redessine la forêt et perd les sentiers.
"""
import argparse
import json
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ICI = Path(__file__).resolve().parent
IMG = ICI / "img"
L, H = 1280, 1904           # la carte, en pixels d'écran ; ComfyUI la peint à cette taille
ETAGES, LARGEUR_MAX, MILIEU = 10, 5, 5
Y0, PAS = 1640, 142         # l'étage 0, puis un étage tous les 142 pixels vers le haut
Y_ENTREE = 1790             # la lisière, d'où part le héros
BOSS = ["mere_araignees", "roi_slimes", "seigneur_cornu"]  # les boss de la forêt
RECOMPENSE = ["cartes", "xp", "relique"]                   # selon la place, de gauche à droite


def type_au_hasard(etage, r):
    if etage == 0:
        return "combat"
    x = r.random()
    return "combat" if x < .6 else "event" if x < .75 else "shop" if x < .85 else "rest" if x < .95 else "elite"


def tirer(graine):
    r = random.Random(graine)
    etages = []
    for y in range(ETAGES):
        n = 1 if y == MILIEU else 3 if y == ETAGES - 1 else 2 + r.randrange(LARGEUR_MAX - 1)
        rang = []
        for x in range(n):
            t = type_au_hasard(y, r)
            if y == MILIEU:
                t = "elite"
            elif y == ETAGES - 2:
                t = "rest"
            elif y == ETAGES - 1:
                t = "boss"
            rang.append(dict(id=f"node_{y}_{x}", etage=y, x=x, type=t, liens=[]))
        etages.append(rang)
    # les liaisons, comme MapConnectionBuilder
    for y in range(ETAGES - 1):
        cour, suiv = etages[y], etages[y + 1]
        for i, nd in enumerate(cour):
            base = i * len(suiv) // len(cour)
            for _ in range(1 + r.randrange(2)):
                cible = suiv[min(max(base + r.randrange(3) - 1, 0), len(suiv) - 1)]["id"]
                if cible not in nd["liens"]:
                    nd["liens"].append(cible)
        for j, cible in enumerate(suiv):
            if not any(cible["id"] in nd["liens"] for nd in cour):
                src = cour[min(len(cour) - 1, j * len(cour) // len(suiv))]
                src["liens"].append(cible["id"])
    return etages


def quotas_ok(etages):
    tous = [n for rang in etages for n in rang]
    c = {t: sum(n["type"] == t for n in tous) for t in ("combat", "elite", "rest", "shop", "event")}
    # les quotas de MapValidator, sans compter les repos imposés de l'étage 8 dans le plafond
    return (12 <= c["combat"] <= 22 and 1 <= c["elite"] <= 6 and c["shop"] >= 2 and 4 <= c["event"] <= 9
            and sum(n["type"] == "rest" for n in tous if n["etage"] < 8) >= 1)


def placer(etages, r):
    for rang in etages:
        n = len(rang)
        marge = 300 if rang[0]["etage"] == ETAGES - 1 else 170
        for nd in rang:
            x = marge + (nd["x"] + .5) * (L - 2 * marge) / n
            jit = 0 if nd["type"] == "boss" else 1
            nd["px"] = round(x + jit * r.uniform(-34, 34))
            nd["py"] = round(Y0 - nd["etage"] * PAS + jit * r.uniform(-16, 16)) - (40 if nd["type"] == "boss" else 0)
    for i, nd in enumerate(etages[-1]):
        nd["boss"], nd["recompense"] = BOSS[i], RECOMPENSE[i]


# --- le plan ---------------------------------------------------------------------------------
SOL = (38, 50, 44)            # le sous-bois entre les cimes
CIME = [(52, 72, 60), (60, 84, 66), (46, 64, 58), (70, 88, 62)]   # les cimes, pins et feuillus
CIME_HAUT = (92, 110, 78)     # la lumière sur le haut des cimes
OMBRE = (26, 34, 32)
MOUSSE = (98, 116, 76)        # le bord des clairières
TERRE = (124, 96, 66)         # le cœur des clairières et les sentiers
TERRE_SOMBRE = (96, 72, 54)
ROCHE = (104, 104, 98)


def courbe(a, b, r, n=24):
    """Un sentier qui ondule un peu entre deux clairières."""
    (x0, y0), (x1, y1) = a, b
    dx, dy = x1 - x0, y1 - y0
    long_ = math.hypot(dx, dy) or 1
    nx, ny = -dy / long_, dx / long_
    amp = r.uniform(-22, 22)
    return [(x0 + dx * t + nx * amp * math.sin(math.pi * t), y0 + dy * t + ny * amp * math.sin(math.pi * t))
            for t in (i / n for i in range(n + 1))]


def plan(etages, graine):
    r = random.Random(graine * 7 + 1)
    im = Image.new("RGB", (L, H), SOL)
    d = ImageDraw.Draw(im)
    tous = [n for rang in etages for n in rang]
    par_id = {n["id"]: n for n in tous}
    entree = (L // 2, Y_ENTREE)
    par_lien = {f"entree>{n['id']}": courbe(entree, (n["px"], n["py"]), r) for n in etages[0]}
    for n in tous:
        par_lien.update({f"{n['id']}>{c}": courbe((n["px"], n["py"]), (par_id[c]["px"], par_id[c]["py"]), r) for c in n["liens"]})
    sentiers = list(par_lien.values())
    clairieres = [(n["px"], n["py"], 82 if n["type"] == "boss" else 50) for n in tous] + [(entree[0], entree[1] + 40, 70)]

    # le masque de ce qui reste libre : les clairières et les sentiers, avec leur marge
    libre = Image.new("L", (L, H), 0)
    dl = ImageDraw.Draw(libre)
    for x, y, rr in clairieres:
        dl.ellipse((x - rr - 18, y - rr * .8 - 18, x + rr + 18, y + rr * .8 + 18), fill=255)
    for s in sentiers:
        dl.line(s, fill=255, width=40)

    # les cimes, semées partout ailleurs, de haut en bas pour que les plus basses recouvrent
    points = []
    for _ in range(5200):
        x, y = r.uniform(-30, L + 30), r.uniform(-30, H + 30)
        rr = r.uniform(26, 50)
        if 0 <= x < L and 0 <= y < H and libre.getpixel((int(x), int(y))):
            continue
        if any((x - px) ** 2 + (y - py) ** 2 < (rr * .9 + pr * .5) ** 2 for px, py, pr in points[-260:]):
            continue
        points.append((x, y, rr))
    points.sort(key=lambda p: p[1])
    for x, y, rr in points:
        d.ellipse((x - rr + 10, y - rr + 14, x + rr + 10, y + rr + 14), fill=OMBRE)
    for x, y, rr in points:
        c = r.choice(CIME)
        d.ellipse((x - rr, y - rr, x + rr, y + rr), fill=c)
        d.ellipse((x - rr * .78, y - rr * .82, x + rr * .35, y + rr * .3), fill=tuple(min(255, v + 14) for v in c))

    # les clairières, puis les sentiers par-dessus
    for x, y, rr in clairieres:
        d.ellipse((x - rr, y - rr * .78, x + rr, y + rr * .78), fill=MOUSSE)
        d.ellipse((x - rr * .62, y - rr * .46, x + rr * .62, y + rr * .46), fill=TERRE)
    for s in sentiers:
        d.line(s, fill=TERRE_SOMBRE, width=17, joint="curve")
        d.line(s, fill=TERRE, width=11, joint="curve")
    # l'antre des boss : des rochers autour des trois clairières du haut
    for n in etages[-1]:
        for k in range(9):
            a = k / 9 * math.tau + r.uniform(-.2, .2)
            rx, ry = n["px"] + math.cos(a) * 96, n["py"] + math.sin(a) * 74
            s = r.uniform(12, 20)
            d.ellipse((rx - s, ry - s * .8, rx + s, ry + s * .8), fill=ROCHE)
    return im.filter(ImageFilter.GaussianBlur(1.2)), {k: [[round(x), round(y)] for x, y in v] for k, v in par_lien.items()}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--graine", type=int, default=None)
    a = ap.parse_args()
    graine = a.graine
    if graine is None:
        graine = next(g for g in range(1, 10_000) if quotas_ok(tirer(g)))
    etages = tirer(graine)
    assert quotas_ok(etages), "les quotas de la carte ne tiennent pas pour cette graine"
    placer(etages, random.Random(graine))
    noeuds = [{k: v for k, v in n.items() if k != "x"} for rang in etages for n in rang]
    IMG.mkdir(exist_ok=True)
    image, sentiers = plan(etages, graine)
    image.save(IMG / "carte_plan.png")
    (ICI / "carte.json").write_text(json.dumps(dict(graine=graine, largeur=L, hauteur=H, entree=[L // 2, Y_ENTREE],
                                                    noeuds=noeuds, sentiers=sentiers), ensure_ascii=False), encoding="utf-8")
    compte = {t: sum(n["type"] == t for n in noeuds) for t in ("combat", "elite", "shop", "rest", "event", "boss")}
    print("graine", graine, [len(r_) for r_ in etages], compte)


if __name__ == "__main__":
    main()
