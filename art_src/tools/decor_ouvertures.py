"""Les ouvertures de fin de boucle (M122) : le decor du boss vaincu se dechire sur le lieu suivant, a gauche, et sur le Vide, a droite.

    python decor_ouvertures.py <dossier>        (ouverture_<lieu>.webp, cinq lieux et le Vide ; ouvertures.webp, le film dans les Abysses)

Le lieu vu au travers est a sa place exacte sur l'ecran : entrer, c'est voir le trou grandir. Chaque ouverture prend la
couleur de son lieu : le bord, la lumiere au sol et les eclats. Une fois ouverte elle vit en boucle : les eclats flottent,
la lumiere tremble au sol. Le decor du lieu n'est lu que dans assets/data/locations.
"""
import argparse
import math
import multiprocessing
import os
import random

from PIL import Image

import creature_arc as arc
import creature_premier_heros as ph
from decor_matiere import bruit, case

RACINE = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
W, H, HAUT, PIED = 640, 360, 26, 192                 # la grille d'un decor, le haut et le pied d'une ouverture
GAUCHE, DROITE = 205, 435
VIDE = os.path.join(RACINE, "art_src", "decors", "void", "arene", "void_arene_statues.png")
# le bord et la lumiere, la tranche a l'ombre
LIEUX = dict(forest=((214, 226, 132), (24, 58, 56)), graveyard=((150, 206, 214), (22, 40, 62)), dungeon=((246, 176, 84), (70, 36, 20)),
             hell=((255, 104, 78), (66, 14, 20)), abyss=((178, 142, 255), (34, 24, 66)), void=((255, 255, 255), (150, 160, 180)))
ECLATS_VIDE = [(251, 250, 246), (208, 213, 218), (141, 27, 39), (43, 111, 82), (61, 102, 153), (87, 70, 141), (184, 96, 36)]
BOUCLE, PAS = 24, 100


def decor(nom):
    if nom == "void":
        return Image.open(VIDE).convert("RGB")
    im = Image.open(os.path.join(RACINE, "assets", "data", "locations", nom, "combat.png")).convert("RGB")
    if nom == "abyss":                               # l'oeil est ferme : son boss est mort, ou pas encore reveille
        poses = Image.open(os.path.join(RACINE, "assets", "data", "locations", nom, "combat_anim.png")).convert("RGB")
        im.paste(poses.crop((8 * 238, 2 * 112, 9 * 238, 3 * 112)), (68, 6))
    return im


def bords(cx, y, g, large, haut):
    """Les bords casses, en pans droits. `large` et `haut`, de 0 a 1 : ce qui en est ouvert."""
    milieu = HAUT + (PIED - HAUT) * .55
    q = (milieu + (y - milieu) / max(.01, haut) - HAUT) / (PIED - HAUT)
    if not 0 <= q <= 1:
        return None
    e = 50 * min(1, (q / .34) ** .62) * min(1, ((1 - q) / .16) ** .5)

    def dent(s):
        k = y / 11
        i = math.floor(k)
        a, b = case(i, s) - .5, case(i + 1, s) - .5
        return 13 * (a + (b - a) * (k - i)) * min(1, q * 5, (1 - q) * 7)
    fente = dent(g + 51) * (1 - min(1, large))       # une fente en zigzag avant d'etre un trou
    return cx + fente + (dent(g) - e) * large - .6, cx + fente + (dent(g + 26) + e) * large + .6


def ouverture(nom, cx, temps, large=1.0, haut=1.0, jet=0.0):
    """Une image de l'ouverture, sur fond vide. `temps`, sa place dans la boucle ; `jet`, de 1 a 0, les eclats projetes."""
    clair, sombre = LIEUX[nom]
    vue, g = decor(nom), 7 if nom == "void" else 19
    im = Image.new("RGBA", (W, H))
    px, src = im.load(), vue.load()
    for y in range(PIED + 1, PIED + 62):             # sa lumiere au sol, en bandes nettes qui tremblent
        t = (y - PIED) / 62
        bouge = 3 * math.sin(math.tau * (temps + case(y // 3, g)))
        for x in range(cx - 110, cx + 111):
            if abs(x - cx - bouge) < (40 + 62 * t) * min(1, large) + 16 * (bruit(y / 2.2, g, 2) - .5):
                f = (1 - t) ** 1.4 * (.35 + .9 * bruit((x - bouge) / 26, y / 2.4 + g, 3)) * min(1, large) * (1 + .1 * math.sin(math.tau * temps))
                a = 150 if f > .62 else 95 if f > .40 else 48 if f > .2 else 0
                if a:
                    px[x, y] = clair + (a,)
    for y in range(HAUT, PIED + 1):
        b = bords(cx, y, g, large, haut)
        if not b:
            continue
        for x in range(max(0, round(b[0]) - 4), min(W, round(b[1]) + 5)):
            if b[0] <= x <= b[1]:
                px[x, y] = src[x, y] + (255,) if large > .12 else (255, 255, 255, 255)
                if x - b[0] < 2 and large > .3:
                    px[x, y] = sombre + (255,)       # la tranche, du cote de l'ombre
            elif min(abs(x - b[0]), abs(x - b[1])) < 2.2:
                px[x, y] = clair + (255,)
    r = random.Random(g)
    teintes = ECLATS_VIDE if nom == "void" else [vue.getpixel(p) for p in ((60, 40), (120, 60), (330, 260), (240, 220), (420, 90))] + [clair] * 3
    for _ in range(46):                              # les eclats du decor casse, qui flottent autour
        a, d = r.uniform(0, math.tau), r.uniform(1.12, 1.75)
        c, s, phase, ampl = r.choice(teintes), r.choice((1, 1, 2, 2, 3)), r.random(), r.uniform(1.5, 4)
        if large < .5:
            continue
        d *= min(1, large) * (1 - .55 * jet)
        x = cx + math.cos(a) * 52 * d + ampl * .5 * math.sin(math.tau * (temps + phase))
        y = (HAUT + PIED) / 2 + math.sin(a) * 82 * d + ampl * math.cos(math.tau * (temps + phase))
        for j in range(s):
            for i in range(s - j):
                X, Y = round(x) + i, round(y) + j
                if 0 <= X < W and 0 <= Y < PIED and px[X, Y][3] == 0:
                    px[X, Y] = c + (255,)
    return im


# l'ouverture d'un trou : largeur, hauteur, eclats projetes, secousse ; une image de 60 ms chacune
NAIT = [(.02, .25, 0, 0), (.02, .55, 0, 2), (.02, .8, 0, -2), (.02, 1, 0, 1), (.02, 1, 0, 0), (.02, 1, 0, 0), (.05, 1, 0, -1), (.03, 1, 0, 1),
        (.55, 1, 1, 6), (1.12, 1, .6, -5), (1.06, 1, .3, 3), (.96, 1, .1, -1), (1.01, 1, 0, 0)]
SUITE, ENTREE = 500, 1500                            # quand chacune commence


def vue(t):
    fond, sec = decor("abyss").convert("RGBA"), 0
    flash = False
    for nom, cx, debut in (("forest", GAUCHE, SUITE), ("void", DROITE, ENTREE)):
        k = (t - debut) // 60
        if k < 0:
            continue
        l, h, j, s = NAIT[k] if k < len(NAIT) else (1, 1, 0, 0)
        sec, flash = sec + s, flash or k == 8
        fond.alpha_composite(ouverture(nom, cx, t / (BOUCLE * PAS) % 1, l, h, j))
    if flash:
        fond.alpha_composite(Image.new("RGBA", fond.size, (255, 255, 255, 120)))
    c = fond.resize((1920, 1080), Image.NEAREST)
    arc.hero(c, ph.HEROS)
    r = c.copy()
    r.paste(c, (sec, abs(sec) // 2))
    return r.convert("RGB")


def boucle(plan):
    nom, k = plan
    return ouverture(nom, DROITE if nom == "void" else GAUCHE, k / BOUCLE)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier")
    a = ap.parse_args()
    temps = list(range(0, 2400, 60)) + list(range(2400, 7200, PAS))
    with multiprocessing.Pool(6) as salle:
        images = salle.map(boucle, [(n, k) for n in LIEUX for k in range(BOUCLE)], chunksize=4)
        film = salle.map(vue, temps, chunksize=2)
    for i, nom in enumerate(LIEUX):
        f = images[i * BOUCLE:(i + 1) * BOUCLE]
        f[0].save(os.path.join(a.dossier, f"ouverture_{nom}.webp"), save_all=True, append_images=f[1:], duration=PAS, loop=0, lossless=True, method=3)
    film[0].save(os.path.join(a.dossier, "ouvertures.webp"), save_all=True, append_images=film[1:],
                 duration=[60 if t < 2400 else PAS for t in temps], loop=0, lossless=True, method=1)
