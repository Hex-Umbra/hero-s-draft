"""La Defense du Paladin : les cinq lieux de la Frappe, vus de face et recomposes autour du bouclier.

    python serie.py

Le bouclier (../2026-12-17_bouclier_paladin/) tient le centre : les objets vont sur les cotes et dans les coins du bas.
Comme pour la Frappe, la lumiere de l'arme (les rayons et le halo) est reservee a la legendaire.
"""
import math
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
for d in ("2026-12-17_epee_paladin_decors", "2026-12-17_frappe_paladin_forges", "2026-12-17_bouclier_paladin"):
    sys.path.insert(0, os.path.join(HERE, "..", d))

import melange as X  # noqa: E402
import forges as F  # noqa: E402
import bouclier as B  # noqa: E402
from aseprite_io import build, work, write_manifest  # noqa: E402

D, M = X.X, X.M
Toile, dist, FEU = D.Toile, D.dist, F.FEU


def pre(n):
    t = Toile(n)
    return t.texte(["ccssssssss", "cccssssscc", "ssssssssss", "ssssssssss", "hsssssssss", "hhsssssshh", "ghhhhhhhhh", "gggggggggg"],
                   dict(s=(138, 200, 214), c=(222, 240, 238), h=(104, 168, 104), g=(74, 138, 88)))


def sous_bois(n):
    t = Toile(n)
    t.degrade([(112, 156, 104), (88, 134, 98), (66, 110, 88), (50, 88, 78)], lambda u, v: v / 0.85)
    for x, c in ((0, (28, 50, 50)), (3, (40, 72, 66)), (16, (40, 72, 66)), (19, (28, 50, 50))):  # les troncs, un par bord
        t.d.line([(x, 0), (x, 13)], fill=c)
    t.d.line([(0, 12), (19, 12)], fill=(38, 66, 56))
    t.d.rectangle([0, 13, 19, 15], fill=(26, 46, 42))
    for p in ((1, 11), (2, 12), (4, 13), (1, 14), (18, 11), (17, 12), (15, 13), (18, 14)):  # les fougeres
        t.d.point(p, fill=(96, 150, 82))
    return t.im


def forge(n):
    t = Toile(n, (46, 32, 46))
    F.briques(t, (34, 23, 36))
    F.lueur(t, 1.1, 0.5, 0.6, [((255, 140, 60), 0.42), ((236, 100, 50), 0.28), ((200, 70, 50), 0.15)])
    F.lueur(t, 0.08, 0.95, 0.42, [((255, 140, 60), 0.42), ((236, 100, 50), 0.24)])
    t.d.rectangle([0, 29, 39, 31], fill=(28, 19, 30))
    fer = {**FEU, "h": (150, 156, 184), "m": (84, 88, 116), "d": (52, 54, 78), "w": (112, 72, 50), "v": (82, 50, 40), "i": (62, 64, 88), "k": (26, 18, 30), "s": (98, 80, 92)}
    F.sprite(t, 29, 19, [
        "...bbj.....",
        "hhhhhhhhhhh",
        ".mmmmmmmmmd",
        "...mmmmmmdd",
        "....mmmmd..",
        "...mmmmmmd.",
        "..hhhhhhhhh",
        "..wwvwwvwwv",
        "..iiiiiiiii",
        "..wwvwwvwwv",
        "..wwvwwvwwv",
    ], fer)
    F.sprite(t, 0, 20, [  # le foyer, dans l'autre coin
        "kkkkkkkk...",
        "sssssssskk.",
        "kkkkkkksssk",
        "ooorrkkkssk",
        "jojoorrkksk",
        "bjbjjoorksk",
        "bbbbjjjokkk",
        "bbbbbbjjokk",
        "bbbbbbbjokk",
    ], fer)
    F.sprite(t, 1, 2, [".kkk.", "hhhhm", "hhhmm", "mkwkm", ".kwk.", ".kwk.", ".kwk.", ".kwk."], fer)  # le marteau pendu
    for x, y, c in ((31, 16, "b"), (34, 15, "j"), (37, 17, "b"), (36, 12, "j"), (33, 12, "o"), (38, 9, "o"), (35, 18, "b")):
        t.d.point((x, y), fill=FEU[c])
    return t.im




def chapelle(n):
    t = Toile(n, (40, 30, 66))
    for y in range(0, 64, 8):
        t.d.line([(0, y + 7), (79, y + 7)], fill=(32, 24, 54))
        for x in range((y // 8 % 2) * 8, 80, 16):
            t.d.line([(x, y), (x, y + 6)], fill=(32, 24, 54))
    t.aplat((56, 42, 86), lambda u, v: v > 0.1 and abs(u - 0.625) < 0.5 - (v - 0.1) * 0.35)  # le jour des deux vitraux
    px, cols = t.im.load(), [(50, 70, 134), (74, 54, 124), (58, 88, 150), (92, 58, 122)]

    def arc(cu, r):
        return lambda u, v: math.hypot(abs(u - cu) + 0.07, v - 0.2) < r + 0.07 if v < 0.2 else abs(u - cu) < r and v < 0.42 + r

    for cu in (0.1, 1.15):
        t.aplat((24, 18, 42), arc(cu, 0.115))
        dedans = arc(cu, 0.08)
        for y in range(n):
            for x in range(t.w):
                u, v = (x + 0.5) / n, (y + 0.5) / n
                if dedans(u, v):
                    plomb = (x - y) % 8 == 0 or (x + y) % 8 == 0
                    croix = abs(u - cu) < 0.016 and 0.14 < v < 0.42 or abs(v - 0.235) < 0.016 and abs(u - cu) < 0.056
                    px[x, y] = (226, 178, 84) if croix else (34, 28, 62) if plomb else cols[((x - y) // 8 + (x + y) // 8 * 3) % 4]
    for cu, s in ((0.17, 1), (1.08, -1)):
        halo = dist(cu, 0.72, 0.24)
        t.degrade([(112, 66, 92), (86, 52, 90), (62, 42, 82)], halo, lambda u, v: halo(u, v) < 1, trame=1.0)
        for du, h in ((-0.09, 0.24), (0.0, 0.18), (0.09, 0.12)):
            u = cu + s * du
            t.rect(u - 0.022, 0.93 - h, u + 0.022, 0.96, (226, 214, 204))
            t.rect(u + 0.005, 0.93 - h, u + 0.022, 0.96, (170, 150, 168))
            t.rect(u - 0.015, 0.865 - h, u + 0.017, 0.93 - h, (255, 206, 92))
        t.rect(cu - 0.15, 0.94, cu + 0.15, 0.97, (214, 154, 60))
    t.rect(0, 0.97, 1.25, 1, (24, 18, 42))
    return t.im


SERIE = [(8, "commune", pre, "le pré d'entraînement"), (16, "peu_commune", sous_bois, "le sous-bois"), (32, "rare", forge, "la forge et son enclume"),
         (64, "epique", chapelle, "la chapelle"), (96, "legendaire", lambda n: X.ciel(n, 2), "le ciel et la lumière de l'arme")]


def calques(n, lieu):
    """Le decor, puis chaque piece du bouclier, a la taille de la fenetre de la carte (5:4)."""
    out = [("Décor", lieu(n).convert("RGBA"))]
    for nom, piece in B.calques(n):
        c = Image.new("RGBA", (n * 5 // 4, n), (0, 0, 0, 0))
        c.paste(piece, ((c.width - n) // 2, 0))
        out.append((nom, c))
    return out


def a_plat(cs):
    im = cs[0][1].copy()
    for _, c in cs[1:]:
        im.alpha_composite(c)
    return im


def planche(images):
    im, d = M.planche(2500, 1180, "Les deux cartes de base du Paladin", "La Frappe validée, puis la Défense dans les mêmes lieux. À droite de chaque carte, sa taille réelle au repos, en 1080p.")
    for r, (cle, arts) in enumerate((("strike_paladin", None), ("defend_paladin", images))):
        for i, (_, nom, _, lieu) in enumerate(SERIE):
            art = arts[i] if arts else Image.open(os.path.join(HERE, "..", "2026-12-17_frappe_paladin_serie", f"frappe_paladin_{nom}.png"))
            c = M.carte(cle, i, image=art.convert("RGB"))
            for e, dx, dy in ((1.9, 0, 130), (0.95, 300, 325)):
                s = M.a_l_echelle(c, e)
                im.paste(s, (40 + i * 485 + dx, dy + r * 450), s)
            if r:
                M.leg(d, 188 + i * 485, 1040, M.NOMS[i], True)
                M.leg(d, 188 + i * 485, 1075, lieu, c=(200, 200, 212), taille=20)
    return im


if __name__ == "__main__":
    images, entrees = [], []
    for n, nom, lieu, _ in SERIE:
        cs = calques(n, lieu)
        images.append(a_plat(cs))
        images[-1].save(os.path.join(HERE, f"defense_paladin_{nom}.png"))
        e = dict(out=os.path.join(HERE, f"defense_paladin_{nom}.aseprite"), ref=work("defense", f"{n}_ref.png"), w=n * 5 // 4, h=n, layers=[])
        images[-1].save(e["ref"])
        teintes = set()
        for i, (calque, c) in enumerate(cs):
            png = work("defense", f"{n}_{i}.png")
            c.save(png)
            teintes |= {k[1][:3] for k in c.getcolors(99999) if k[1][3]}
            e["layers"].append(dict(name=calque, png=png))
        e["palette"] = [list(t) for t in sorted(teintes)][:256]
        entrees.append(e)
    planche(images).save(os.path.join(HERE, "planche.png"))
    build(write_manifest("defense", entrees))
