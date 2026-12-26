"""Les deux ouvertures du portail, en maquette (O3) : des trous dans le decor du boss vaincu, sur le lieu suivant et sur
le Vide. Le lieu vu au travers est a sa place exacte sur l'ecran : entrer, c'est voir le trou grandir. Hors du jeu.

    python ouvertures.py <racine du depot> <dossier img>
"""
import math
import os
import random
import sys

from PIL import Image

R, OUT = sys.argv[1:3]
sys.path.insert(0, os.path.join(R, "art_src", "tools"))
from decor_matiere import bruit, case  # noqa: E402

W, H, HAUT, PIED = 640, 360, 26, 192
VOID = os.path.join(R, "art_src", "decors", "void", "arene", "void_arene_statues.png")


def lieu(nom):
    return Image.open(os.path.join(R, "assets", "data", "locations", nom, "combat.png")).convert("RGB")


def bords(cx, y, g):
    """Les bords casses de l'ouverture, en pans droits ; nuls au-dessus de HAUT et sous PIED."""
    q = (y - HAUT) / (PIED - HAUT)
    if not 0 <= q <= 1:
        return None
    e = 50 * min(1, (q / .34) ** .62) * min(1, ((1 - q) / .16) ** .5)

    def dent(s):
        k = y / 11
        i = math.floor(k)
        a, b = case(i, s) - .5, case(i + 1, s) - .5
        return 13 * (a + (b - a) * (k - i)) * min(1, q * 5, (1 - q) * 7)
    return cx - e + dent(g), cx + e + dent(g + 26)


def ouverture(vue, cx, g, clair, sombre, teintes):
    im = Image.new("RGBA", (W, H))
    px, src = im.load(), vue.load()
    for y in range(PIED + 1, PIED + 62):             # sa lumiere au sol, en bandes nettes
        t = (y - PIED) / 62
        for x in range(cx - 110, cx + 111):
            if 0 <= x < W and abs(x - cx) < 40 + 62 * t + 16 * (bruit(y / 2.2, g, 2) - .5):
                f = (1 - t) ** 1.4 * (.35 + .9 * bruit(x / 26, y / 2.4 + g, 3))
                a = 150 if f > .62 else 95 if f > .40 else 48 if f > .2 else 0
                if a:
                    px[x, y] = clair + (a,)
    for y in range(HAUT, PIED + 1):
        a, b = bords(cx, y, g)
        for x in range(round(a) - 4, round(b) + 5):
            if a <= x <= b:
                px[x, y] = src[x, y] + (255,)
                if x - a < 2:
                    px[x, y] = sombre + (255,)       # la tranche, du cote de l'ombre
            elif min(abs(x - a), abs(x - b)) < 2.2:
                px[x, y] = clair + (255,)
    r = random.Random(g)
    for _ in range(46):                              # les eclats du decor casse, autour
        a, d = r.uniform(0, 2 * math.pi), r.uniform(1.12, 1.75)
        x, y = cx + math.cos(a) * 52 * d, (HAUT + PIED) / 2 + math.sin(a) * 82 * d
        c, s = r.choice(teintes), r.choice((1, 1, 2, 2, 3))
        for j in range(s):
            for i in range(s - j):
                X, Y = round(x) + i, round(y) + j
                if 0 <= X < W and 0 <= Y < PIED and px[X, Y][3] == 0:
                    px[X, Y] = c + (255,)
    return im


vide = Image.open(VOID).convert("RGB")
vide.save(os.path.join(OUT, "vide.webp"), lossless=True)
ouverture(vide, 435, 7, (255, 255, 255), (150, 160, 180), [(251, 250, 246), (208, 213, 218), (141, 27, 39), (43, 111, 82), (61, 102, 153), (87, 70, 141), (184, 96, 36)]).save(os.path.join(OUT, "vers_vide.png"))
CL = {"forest": ((214, 226, 132), (24, 58, 56)), "graveyard": ((150, 206, 190), (22, 44, 56))}
for n, (clair, sombre) in CL.items():
    v = lieu(n)
    v.save(os.path.join(OUT, n + ".webp"), lossless=True)
    ouverture(v, 205, 19, clair, sombre, [v.getpixel(p) for p in ((60, 40), (120, 60), (330, 260), (240, 220), (420, 90))] + [clair]).save(os.path.join(OUT, f"vers_{n}.png"))
lieu("hell").save(os.path.join(OUT, "hell.webp"), lossless=True)
abysses = lieu("abyss")                              # l'oeil se ferme : le boss est mort (pose 26 de sa planche)
planche = Image.open(os.path.join(R, "assets", "data", "locations", "abyss", "combat_anim.png")).convert("RGB")
abysses.paste(planche.crop((8 * 238, 2 * 112, 9 * 238, 3 * 112)), (68, 6))
abysses.save(os.path.join(OUT, "abyss.webp"), lossless=True)
