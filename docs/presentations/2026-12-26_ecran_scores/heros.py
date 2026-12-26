"""Les heros de face, libres et pris par le Recommencement (M112, M114), en maquette. Hors du jeu.

    python heros.py <racine du depot> <dossier img>
"""
import os
import sys

from PIL import Image

R, OUT = sys.argv[1:3]
# les yeux de chaque portrait, qui s'eteignent en blanc
YEUX = {"paladin": ((110, 33), (123, 33)), "mage": ((102, 47), (113, 47)), "berserker": ((110, 51), (125, 51))}


def pris(im, yeux):
    """Terni, tire vers l'encre, plus sombre vers le haut ou les fils le tiennent ; deux yeux blancs."""
    out = im.copy()
    p = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = p[x, y]
            if not a:
                continue
            l = .30 * r + .59 * g + .11 * b
            f = .60 + .18 * y / out.height
            p[x, y] = tuple(round(((c * .34 + l * .66) * f) * .92 + t * .08) for c, t in zip((r, g, b), (20, 22, 46))) + (a,)
    for ex, ey in yeux:
        for dy in range(-1, 2):
            for dx in range(-2, 3):
                if abs(dx) + abs(dy) < 3:
                    p[ex + dx, ey + dy] = (255, 255, 255, 255)
    return out


for c, yeux in YEUX.items():
    im = Image.open(os.path.join(R, "assets", "data", "classes", c, "portrait.png")).convert("RGBA")
    print(c, im.size, im.getbbox())
    im.save(os.path.join(OUT, c + ".png"))
    pris(im, yeux).save(os.path.join(OUT, c + "_pris.png"))
