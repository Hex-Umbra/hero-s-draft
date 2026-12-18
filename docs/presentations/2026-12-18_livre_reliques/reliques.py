"""Cinq reliques dessinées pixel par pixel, 16 × 16, pour la page des reliques du livre.

Les reliques du jeu n'ont pas encore de dessin : elles sont montrées par un emoji. La maquette en dessine
cinq, une par rareté : le Talisman de Fer (commune), le Croc Vampirique (peu commune), l'Anneau de
Régénération (rare), la Plume de Phénix (épique), la Couronne des Rois (légendaire). Les formes rondes
sont calculées, les autres se lisent comme une image : une lettre par pixel. Le contour sombre est
ajouté autour.

    python reliques.py      → img/relique_<id>.png, à l'échelle 1
"""
import math
from pathlib import Path

from PIL import Image

ICI = Path(__file__).resolve().parent
CONTOUR = (22, 18, 20, 255)
C = dict(
    H=(250, 246, 236), L=(214, 220, 226), S=(150, 160, 170), D=(86, 94, 106), d=(58, 62, 72),   # l'os clair, le fer
    G=(236, 188, 70), F=(255, 228, 130), g=(170, 116, 40), k=(112, 70, 26),                      # l'or
    B=(232, 222, 196), b=(170, 154, 124),                                                        # l'os
    R=(206, 52, 40), r=(132, 30, 26), O=(246, 140, 40), o=(200, 90, 30),                         # le rouge, le feu
    Y=(110, 214, 120), y=(40, 140, 76), M=(176, 96, 226), m=(110, 50, 160), A=(80, 150, 230),      # les gemmes
)


def grille(f):
    """Une grille de 16 × 16 lettres, remplie par une fonction (x, y) → lettre ou None."""
    return ["".join(f(x, y) or "." for x in range(16)) for y in range(16)]


def talisman(x, y):
    # un disque de fer suspendu à un anneau, une croix en relief
    if y <= 2:
        return "D" if (x, y) in ((7, 0), (8, 0), (6, 1), (9, 1), (7, 2), (8, 2)) else None
    cx, cy, r = 7.5, 9.0, 6.0
    dx, dy = x - cx, y - cy
    if dx * dx + dy * dy > r * r:
        return None
    if (abs(dx) < 1 and abs(dy) < 3.6) or (abs(dy) < 1 and abs(dx) < 3.6):
        return "d" if dx + dy > 0 else "H"
    t = (dx + dy) / (r * 1.4)
    return "L" if t < -0.35 else "S" if t < 0.35 else "D"


def anneau(x, y):
    # un anneau d'or vu de trois quarts, sa pierre verte en haut
    if 1 <= y <= 5 and abs(x - 7.5) + abs(y - 3) <= 2.6:
        return "H" if (x, y) in ((7, 2), (6, 3)) else "Y" if x - 7.5 + y - 3 < 0.5 else "y"
    dx, dy = (x - 7.5) / 6.4, (y - 10.0) / 4.6
    e, i = dx * dx + dy * dy, ((x - 7.5) / 3.9) ** 2 + ((y - 10.0) / 1.9) ** 2
    if e <= 1 and i > 1:
        return "F" if y < 8.5 and x < 7 else "G" if y < 11.5 else "g" if y < 13.5 else "k"
    return None


def plume(x, y):
    # une plume de feu en diagonale, son calame d'or en bas à gauche
    u = ((x - 2) + (13 - y)) / 2.0
    v = ((x - 2) - (13 - y)) / 2.0
    if u < 0 or u > 12.4:
        return None
    if u < 2.2:
        return "G" if abs(v) < 0.6 else None
    w = 2.8 * math.sin(math.pi * (u - 2.0) / 10.6) ** 0.7
    if abs(v) < 0.5:
        return "F"
    if abs(v) > w:
        return None
    # les barbes : une encoche sur le bord, tous les trois pixels
    if abs(v) > w - 0.9 and (x + y) % 3 == 0 and u > 3.5:
        return None
    if v < 0:
        return "F" if abs(v) > w - 0.8 and u > 6 else "O"
    return "r" if abs(v) > w - 0.8 else "R"


CROC = [
    "................",
    "....bBBBBBb.....",
    "...bBHHBBBBb....",
    "...BHHBBBBBb....",
    "...BHBBBBBBb....",
    "...BHBBBBBb.....",
    "....BBBBBBb.....",
    "....BBBBBb......",
    "....BBBBb.......",
    "....BBBb........",
    "...BBBb.........",
    "...BBb..........",
    "..BRr...........",
    "..Rr............",
    "..r.............",
    "...R............",
]
COURONNE = [
    "................",
    "................",
    "..F.....F.....F.",
    "..G.....G.....G.",
    "..GG...GFG...GG.",
    "..GGG.GGGGG.GGG.",
    "..GFGGGGGGGGGGG.",
    "..GGGGGGGGGGGGG.",
    "..GGRGGGMGGGAGG.",
    "..GGrGGGmGGGAGg.",
    "..GGGGGGGGGGGGg.",
    "..ggggggggggggg.",
    "..gFgFgFgFgFgFg.",
    "..kkkkkkkkkkkkk.",
    "................",
    "................",
]
RELIQUES = {"iron_talisman": grille(talisman), "vampiric_fang": CROC, "regen_ring": grille(anneau),
            "phoenix_feather": grille(plume), "crown_kings": COURONNE}


def dessiner(lignes):
    """Le dessin, avec un pixel de contour autour."""
    h, l = len(lignes), max(len(x) for x in lignes)
    im = Image.new("RGBA", (l + 2, h + 2), (0, 0, 0, 0))
    px = im.load()
    for y, ligne in enumerate(lignes):
        for x, ch in enumerate(ligne):
            if ch in C:
                px[x + 1, y + 1] = C[ch] + (255,)
    plein = {(x, y) for x in range(im.width) for y in range(im.height) if px[x, y][3]}
    for x, y in plein:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = (x + dx, y + dy)
            if 0 <= q[0] < im.width and 0 <= q[1] < im.height and q not in plein:
                px[q] = CONTOUR
    return im.crop(im.getbbox())


def main():
    (ICI / "img").mkdir(exist_ok=True)
    for k, lignes in RELIQUES.items():
        dessiner(lignes).save(ICI / "img" / f"relique_{k}.png")
    print(len(RELIQUES), "reliques")


if __name__ == "__main__":
    main()
