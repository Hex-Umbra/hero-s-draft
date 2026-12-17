"""La Defense du Mage : les cinq lieux de sa Frappe, recomposes autour du cercle arcanique.

    python serie.py

Le cercle (../2026-12-17_cercle_mage/) tient toute la hauteur : les sujets vont dans les quatre coins. La lumiere de
l'arme (les rayons et le halo) est reservee a la legendaire.
"""
import importlib.util
import math
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
FRAPPE = os.path.join(HERE, "..", "2026-12-17_frappe_mage_serie")
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_cercle_mage"))

import cercle as C  # noqa: E402


def charger(nom, chemin):
    spec = importlib.util.spec_from_file_location(nom, chemin)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


G = charger("frappe_mage", os.path.join(FRAPPE, "serie.py"))
DB = charger("defense_berserker", os.path.join(HERE, "..", "2026-12-17_defense_berserker_serie", "serie.py"))
F, Toile = G.F, G.Toile


def colline(n):
    t = Toile(n)
    return t.texte(["oaaaaaaaaa", "aaaaaaaaaa", "bbbbbbbbbb", "bbbbbbbbbb", "cccccccccc", "cccccccccy", "hhhhhhhhhy", "gghhhhhhhh"],
                   dict(a=(226, 140, 132), b=(244, 178, 138), c=(254, 212, 158), o=(255, 244, 220), y=(255, 246, 196), h=(162, 128, 172), g=(130, 102, 154)))


def marais(n):
    t = Toile(n)
    t.degrade([(44, 78, 84), (58, 98, 98), (78, 124, 114), (104, 150, 130)], lambda u, v: v / 0.8)
    for x, l in ((1, 2), (17, 2)):
        t.d.rectangle([x, 0, x + l - 1, 11], fill=(38, 66, 74))
    for x, y in ((0, 4), (3, 2), (4, 1), (16, 1), (19, 5)):
        t.d.line([(x, 0), (x, y)], fill=(46, 84, 78))
    t.d.rectangle([0, 12, 19, 15], fill=(48, 92, 96))
    for x0, x1, y in ((4, 6, 15), (13, 14, 15)):
        t.d.line([(x0, y), (x1, y)], fill=(86, 142, 132))
    F.sprite(t, 16, 9, [".cc.", "clcC", "cccC", ".pP.", ".pP.", ".pP."], G.CHAMPI)
    F.sprite(t, 0, 11, [".c.", "lcC", ".p.", ".p."], G.CHAMPI)
    return t.im


def bibliotheque(n):
    t = G.rayonnages(n, 36.5, 21)
    F.sprite(t, 29, 18, [
        ".......j..",
        "......jw..",
        "......jwj.",
        ".......o..",
        "......ccC.",
        "......ccC.",
        "......ccC.",
        "......ccC.",
        "kkkkkkkkkk",
        "rrrrrrrrRk",
        "rbbbbbbbbk",
        "kkkkkkkkkk",
    ], G.BOUGIE)
    F.sprite(t, 0, 20, [  # une fiole
        "..kbk...",
        "..kbk...",
        ".kkgkk..",
        ".kg.gk..",
        "kgl.ggk.",
        "kvlvvVk.",
        "kvlvvVk.",
        "kvvvvVk.",
        ".kvvVk..",
        "..kkk...",
    ], dict(k=(24, 18, 36), b=(168, 112, 72), g=(128, 160, 176), l=(230, 246, 240), v=(84, 200, 150), V=(46, 136, 118)))
    return t.im


def observatoire(n):
    t = Toile(n)
    t.degrade([(40, 56, 122), (54, 78, 148), (76, 106, 170), (112, 142, 190), (160, 178, 204)], lambda u, v: v / 0.86, trame=0.5)
    a = random.Random(5)
    for _ in range(60):
        t.d.point((a.randrange(80), a.randrange(44)), fill=a.choice(((176, 196, 232), (232, 240, 255), (124, 152, 204))))
    t.aplat((250, 240, 206), lambda u, v: math.hypot(u - 0.125, v - 0.145) < 0.1 < math.hypot(u - 0.17, v - 0.117) + 0.012)  # la lune
    t.poly([(0, 0.88), (0, 0.72), (0.1, 0.67), (0.25, 0.76), (1.0, 0.76), (1.14, 0.68), (1.25, 0.73), (1.25, 0.88)], (96, 112, 168))
    G.constellation(t, [(64, 4), (71, 10), (76, 5)], [(71, 10), (75, 19)])
    k = (24, 18, 44)
    t.rect(0, 0.59, 1.25, 0.61, k)  # la verriere
    for u in (0.0, 1.235):
        t.rect(u, 0, u + 0.02, 0.88, k)
    t.rect(0, 0.86, 1.25, 1, (70, 50, 74))
    t.rect(0, 0.86, 1.25, 0.88, (128, 92, 96))
    for i in range(9):
        t.d.line([(i * 10 + 2, 57), (40 + (i * 10 + 2 - 40) * 1.2, 63)], fill=(52, 36, 60))
    G.lunette(t, 70, 49, 0.7)
    globe(t, 9, 50, 7.6)
    return t.im


def globe(t, cx, cy, r):
    """Un globe celeste sur son pied de bronze."""
    k, px = (26, 16, 34), t.im.load()
    t.d.rectangle([cx - 1, cy + 7, cx + 1, cy + 10], fill=(122, 70, 56))
    t.d.rectangle([cx - 5, cy + 10, cx + 5, cy + 11], fill=(160, 98, 68))
    t.d.line([(cx - 5, cy + 12), (cx + 5, cy + 12)], fill=k)
    for y in range(t.n):
        for x in range(t.w):
            i, j = x - cx, y - cy
            d = math.hypot(i, j)
            if d < r + 1:
                l = -(i + j) / r
                c = k if d >= r else ((74, 136, 160), (50, 98, 136), (34, 64, 106))[0 if l > 0.35 else 1 if l > -0.6 else 2]
                if d < r and abs(i * 0.5 + j * 0.87 - 1) < 0.8:  # l'anneau
                    c = (228, 176, 126) if l > 0 else (160, 98, 68)
                elif d < r and (x * 5 + y * 3) % 17 == 0:
                    c = (222, 240, 240)
                px[x, y] = c


def cosmos(n):
    t = G.ciel_etoile(n, (0.625, 0.5), ((0.445, 0.016, G.HALO[0]), (0.535, 0.011, G.HALO[1])), 1.7)
    G.constellation(t, [(5, 30), (9, 17), (20, 11), (31, 5)], [(9, 17), (3, 8)])
    G.planete(t, 1.10, 0.83, 0.10)
    for q in range(60):  # la comete, en haut a droite
        u, v, e = 1.17 - q * 0.0035, 0.10 + q * 0.0012 - 0.07 * q / 60, 0.016 * (1 - q / 60)
        t.disque(u, v, e, (150, 170, 240) if q > 25 else (206, 220, 255))
    t.disque(1.17, 0.10, 0.02, (255, 255, 255))
    t.nuages(1.0, ((92, 84, 168), (64, 62, 138), (42, 44, 106)), 0.17, 0.08, 9)
    return t.im


SERIE = [(8, "commune", colline, "la colline au crépuscule"), (16, "peu_commune", marais, "le marais aux champignons"), (32, "rare", bibliotheque, "la bibliothèque"),
         (64, "epique", observatoire, "l'observatoire"), (96, "legendaire", cosmos, "le ciel étoilé et la lumière de l'arme")]

if __name__ == "__main__":
    images = G.S.fichiers("defense_mage", HERE, [(n, nom, [("Décor", lieu(n).convert("RGBA"))] + C.calques(n)) for n, nom, lieu, _ in SERIE])
    DB.planche(images, "mage", "Mage", SERIE, FRAPPE).save(os.path.join(HERE, "planche.png"))
