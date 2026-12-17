"""La Frappe du Berserker : cinq lieux du Nord derriere les haches croisees, de la neige au volcan.

    python serie.py

Les haches (../2026-12-17_haches_berserker/) laissent quatre vides : le V du haut, les deux cotes et le triangle du
bas. Le sujet de chaque lieu va dans le triangle. La lumiere de l'arme (les rayons et le halo) est reservee a la
legendaire, comme pour le Paladin.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
for d in ("2026-12-17_epee_paladin_decors", "2026-12-17_frappe_paladin_forges", "2026-12-17_haches_berserker"):
    sys.path.insert(0, os.path.join(HERE, "..", d))

import melange as X  # noqa: E402
import forges as F  # noqa: E402
import haches as H  # noqa: E402
from aseprite_io import build, work, write_manifest  # noqa: E402

D, M = X.X, X.M
Toile, dist = D.Toile, D.dist
MILIEU = 0.625


def neige(n):
    t = Toile(n)
    return t.texte(["ssssnnssss", "sssnnmmsss", "ssnnmmmmss", "hhmmmmmmhh", "wwwwwwwwww", "wwwwwwwwww", "vwwwwwwwwv", "vvvwwwwvvv"],
                   dict(s=(150, 190, 216), n=(240, 246, 250), m=(112, 144, 182), h=(128, 162, 196), w=(226, 236, 244), v=(184, 206, 228)))


def pinede(n):
    t = Toile(n)
    t.degrade([(118, 150, 168), (138, 168, 182), (162, 188, 196), (186, 208, 212)], lambda u, v: v / 0.85)
    for x, l, c in ((2, 1, (84, 112, 128)), (9, 2, (104, 134, 150)), (17, 1, (84, 112, 128)), (0, 1, (48, 70, 84)), (19, 1, (48, 70, 84))):  # les troncs
        t.d.rectangle([x, 0, x + l - 1, 12], fill=c)
    t.d.rectangle([0, 13, 19, 15], fill=(226, 236, 240))
    t.d.line([(0, 15), (19, 15)], fill=(186, 206, 218))
    F.sprite(t, 7, 9, ["..vv..", "..vv..", ".vvvv.", ".VvvV.", "VVVVVV"], dict(v=(58, 104, 98), V=(40, 78, 80)))  # un jeune sapin
    return t.im


def fjord(n):
    t = Toile(n)
    t.degrade([(70, 50, 104), (112, 62, 112), (166, 80, 104), (218, 112, 88), (246, 156, 88)], lambda u, v: v / 0.64)
    t.disque(MILIEU, 0.1875, 0.135, (255, 214, 130))
    t.poly([(0, 0.66), (0, 0.46), (0.1, 0.4), (0.2, 0.5), (0.3, 0.47), (0.46, 0.66)], (72, 48, 92))
    t.poly([(1.25, 0.66), (1.25, 0.42), (1.12, 0.36), (1.02, 0.49), (0.93, 0.46), (0.78, 0.66)], (72, 48, 92))
    t.poly([(0, 0.66), (0, 0.54), (0.12, 0.52), (0.3, 0.66)], (50, 36, 74))
    t.poly([(1.25, 0.66), (1.25, 0.52), (1.1, 0.5), (0.94, 0.66)], (50, 36, 74))
    t.rect(0, 0.655, 1.25, 1, (88, 78, 142))
    t.rect(0, 0.655, 1.25, 0.69, (206, 112, 104))
    for x0, x1, y, c in ((12, 27, 23, 1), (2, 6, 25, 0), (33, 37, 24, 0), (9, 13, 29, 0), (27, 31, 30, 0), (0, 4, 30, 0), (35, 39, 28, 0), (16, 23, 31, 1)):
        t.d.line([(x0, y), (x1, y)], fill=((122, 108, 170), (232, 146, 104))[c])
    F.sprite(t, 14, 21, [
        "....rwwr....",
        "....rwwr....",
        "...rwrrwr...",
        "...rwrrwr...",
        ".j.rwrrwr.j.",
        ".hh..mm..hh.",
        ".hhjrjrjrhh.",
        "..hhhhhhhh..",
        "...kkkkkk...",
    ], dict(m=(58, 36, 40), r=(186, 44, 48), w=(240, 222, 196), k=(38, 22, 34), j=(232, 172, 74), b=(88, 52, 44), h=(122, 74, 52)))
    return t.im


def mur(n, foyer):
    """Le mur de planches, la poutre, et la lueur en aplats trames autour du foyer (un champ de distance)."""
    t = Toile(n, (56, 36, 44))
    for x in range(0, t.w, 8):
        t.d.line([(x, 0), (x, n)], fill=(40, 25, 34))
        for y in range((x * 5) % 23, n, 23):
            t.d.line([(x + 1, y), (x + 7, y)], fill=(46, 29, 38))
    px = t.im.load()
    for y in range(n):
        for x in range(t.w):
            k = foyer((x + 0.5) / n, (y + 0.5) / n) + (D.BAYER[y % 4][x % 4] / 16 - 0.47) * 0.12
            a = 0.5 if k < 0.35 else 0.34 if k < 0.6 else 0.18 if k < 0.85 else 0
            px[x, y] = tuple(round(i + (j - i) * a) for i, j in zip(px[x, y], (226, 108, 48)))
    t.rect(0, 0, 1.25, 0.06, (30, 18, 28))
    t.rect(0, 0.06, 1.25, 0.075, (112, 70, 54))
    return t


def rondache(t, cu, cv):
    """Un bouclier rond pendu au mur."""
    px, n = t.im.load(), t.n
    for y in range(n):
        for x in range(t.w):
            u, v = (x + 0.5) / n - cu, (y + 0.5) / n - cv
            r = math.hypot(u, v)
            if r < 0.145:
                c = (24, 16, 26)
                if r < 0.128:
                    c = (128, 132, 148) if u + v < 0 else (82, 84, 104)
                if r < 0.105:
                    c = (164, 44, 46) if u * v > 0 else (220, 198, 166)
                    if u + v > 0.06:
                        c = (124, 30, 40) if u * v > 0 else (176, 150, 128)
                if r < 0.045:
                    c = (30, 20, 30)
                if r < 0.033:
                    c = (214, 154, 60) if u + v < 0 else (150, 96, 40)
                px[x, y] = c


def feu(t, flammes):
    """Des flammes (x, hauteur), posees sur la ligne 58 de la grille 80 x 64."""
    px = t.im.load()
    for c, k in (("r", 1.0), ("o", 0.76), ("j", 0.52), ("b", 0.28)):
        for i, (x, h) in enumerate(flammes):
            l, h = (2.9 if i % 2 else 3.4) * (0.55 + 0.45 * k), h * k
            for y in range(t.n):
                for xx in range(t.w):
                    m = (58 - y) / max(1, h)
                    if 0 <= m <= 1 and abs(xx - x - math.sin(m * 3 + i) * 0.8) <= l * (1 - m) ** 0.7:
                        px[xx, y] = F.FEU[c]


def pierres(t, xs):
    t.d.rectangle([0, 60, 79, 63], fill=(30, 18, 28))
    for i, x in enumerate(xs):
        t.d.rectangle([x, 56 + (i % 2), x + 5, 61], fill=(28, 20, 30))
        t.d.rectangle([x + 1, 57 + (i % 2), x + 4, 60], fill=(96, 82, 96))
        t.d.line([(x + 1, 57 + (i % 2)), (x + 4, 57 + (i % 2))], fill=(156, 116, 104))


def etincelles(t, pts):
    for x, y, c in pts:
        t.d.point((x, y), fill=F.FEU[c])


def salle(n):
    t = mur(n, dist(MILIEU, 0.95, 0.75))
    rondache(t, 0.135, 0.71)
    rondache(t, 1.115, 0.71)
    feu(t, [(27, 5), (30, 10), (34, 15), (37, 19), (40, 24), (43, 18), (46, 14), (50, 9), (53, 5)])
    pierres(t, range(22, 58, 6))
    etincelles(t, ((33, 36, "j"), (45, 38, "o"), (38, 31, "o"), (42, 34, "b"), (21, 42, "o"), (59, 44, "j"), (28, 47, "j"), (53, 49, "b"), (36, 12, "o"), (45, 17, "o")))
    return t.im


def orage(n, cv, rayon=0.47, pointes=8):
    """Le ciel d'orage, les rayons et le halo de la legendaire, centres a la hauteur cv."""
    t = Toile(n)  # un ciel d'orage violet : la braise des haches s'en detache
    t.degrade([(22, 16, 46), (32, 20, 60), (46, 26, 74), (66, 34, 86), (96, 46, 92)], lambda u, v: v / 0.95, trame=0.9)
    avant, X.CU, X.CV = (X.CU, X.CV), MILIEU, cv
    try:
        X.eclat(t, (226, 66, 84), 16, 2, ((rayon, 0.015, (255, 160, 78)), (rayon + 0.035, 0.011, (200, 52, 60))), 1.0, pointes)
    finally:
        X.CU, X.CV = avant
    return t


def cratere(t, cu, v0, jets=((-0.15, 0.09), (-0.085, 0.14), (0.0, 0.17), (0.085, 0.14), (0.15, 0.09)), coulees=((-0.012, -0.05, 40), (-0.045, -0.5, 30), (0.04, 0.42, 34))):
    """Un volcan en eruption, son cratere en (cu, v0) ; jets = (portee, hauteur), coulees = (depart, pente, frequence)."""
    e = lambda v: 0.075 + max(0, v - v0) * 0.62 + max(0, v - v0) ** 2 * 1.2  # la demi-largeur du cone, sous le cratere
    cone = lambda u, v: v > v0 and abs(u - cu) < e(v)
    t.aplat((20, 12, 28), lambda u, v: v > v0 - 0.012 and abs(u - cu) < e(v) + 0.013)
    t.aplat((132, 58, 70), cone)
    t.aplat((46, 26, 46), lambda u, v: cone(u, v) and u - cu > -e(v) + 0.022)
    t.aplat((30, 17, 36), lambda u, v: cone(u, v) and u - cu > e(v) * 0.25)
    for c, r in (((206, 52, 34), 0.021), ((255, 140, 48), 0.013), ((255, 232, 140), 0.006)):  # les gerbes retombent
        for dx, h in jets:
            for k in range(26):
                q = k / 25 * (0.5 if dx == 0 else 0.88)
                t.disque(cu + dx * q, v0 + 0.008 - h * 4 * q * (1 - q), r * (1 - 0.55 * q), c)
        t.aplat(c, lambda u, v: v0 - 0.004 - r * 0.3 < v < v0 + 0.002 + r and abs(u - cu) < 0.05 + r * 0.8)
        for du, pente, f in coulees:  # les coulees suivent les pentes
            t.aplat(c, lambda u, v: v > v0 + 0.005 and abs(u - cu - du - pente * (v - v0) - 0.008 * math.sin(v * f)) < r * 0.85)


def cendres(t):
    t.nuages(0.95, ((134, 66, 104), (98, 48, 88), (68, 34, 70)), 0.2, 0.09, 3)
    t.nuages(1.04, ((82, 44, 82), (56, 30, 62), (38, 22, 48)), 0.16, 0.09, 5)
    t.points(34, (255, 178, 84), (0.03, 0.05, 1.22, 0.85), 5)


def volcan(n):
    t = orage(n, 0.46)
    cratere(t, MILIEU, 0.72)
    cendres(t)
    return t.im


SERIE = [(8, "commune", neige, "la montagne enneigée"), (16, "peu_commune", pinede, "la pinède dans la brume"), (32, "rare", fjord, "le fjord et le drakkar"),
         (64, "epique", salle, "la grande salle et son foyer"), (96, "legendaire", volcan, "le volcan et la lumière de l'arme")]


def calques(n, lieu):
    return [("Décor", lieu(n).convert("RGBA"))] + H.calques(n)


def a_plat(cs):
    im = cs[0][1].copy()
    for _, c in cs[1:]:
        im.alpha_composite(c)
    return im


def planche(images, titre="La Frappe du Berserker", sous="Un lieu du Nord par matière.", carte="strike_berserker", serie=SERIE):
    im, d = M.planche(2500, 690, titre, sous + " À droite de chaque carte, sa taille réelle au repos, en 1080p.")
    for i, (_, _, _, lieu) in enumerate(serie):
        c = M.carte(carte, i, image=images[i].convert("RGB"))
        for e, dx, dy in ((1.9, 0, 130), (0.95, 300, 325)):
            s = M.a_l_echelle(c, e)
            im.paste(s, (40 + i * 485 + dx, dy), s)
        M.leg(d, 188 + i * 485, 600, M.NOMS[i], True)
        M.leg(d, 188 + i * 485, 635, lieu, c=(200, 200, 212), taille=20)
    return im


def fichiers(prefixe, dossier, series):
    """Le PNG et le .aseprite de chaque palier ; series = [(n, palier, calques)]. Rend les cinq images."""
    images, entrees = [], []
    for n, nom, cs in series:
        images.append(a_plat(cs))
        images[-1].save(os.path.join(dossier, f"{prefixe}_{nom}.png"))
        e = dict(out=os.path.join(dossier, f"{prefixe}_{nom}.aseprite"), ref=work(prefixe, f"{n}_ref.png"), w=n * 5 // 4, h=n, layers=[])
        images[-1].save(e["ref"])
        teintes = set()
        for i, (calque, c) in enumerate(cs):
            png = work(prefixe, f"{n}_{i}.png")
            c.save(png)
            teintes |= {k[1][:3] for k in c.getcolors(99999) if k[1][3]}
            e["layers"].append(dict(name=calque, png=png))
        e["palette"] = [list(t) for t in sorted(teintes)][:256]
        entrees.append(e)
    build(write_manifest(prefixe, entrees))
    return images


if __name__ == "__main__":
    planche(fichiers("frappe_berserker", HERE, [(n, nom, calques(n, lieu)) for n, nom, lieu, _ in SERIE])).save(os.path.join(HERE, "planche.png"))
