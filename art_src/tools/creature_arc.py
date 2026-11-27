"""Le controle en situation d'une creature sur la grille fine : posee dans l'arc, sur les decors de combat.

    python creature_arc.py <sortie> <place>=<sprite.aseprite> [<place>=<sprite.aseprite> ...] [--lieux forest,dungeon,graveyard] [--heros <heros.png>]

<place> : 0 a 4, de gauche a droite sur l'arc retenu le 27/11/2026 (0 et 4 aux bords, 2 au centre, le plus loin).
Chaque creature est a 1 pixel d'ecran par pixel d'art, en 1080p, ses pieds sur l'arc : son sol est a
creature_grille.MARGE pixels du bas de son canevas. --heros pose un heros detoure, de 268 pixels de haut, sous
l'arc, pour juger la taille.

Ecrit <sortie>_<lieu>.png, l'ecran entier sur chaque decor, et <sortie>_gros_plans.png, chaque creature agrandie
deux fois sur chaque decor. Affiche, pour chaque creature, la place qui reste entre le haut de sa tete et la
barre du haut (B93) : la barre de PV et sa ronce y prennent environ 36 pixels. C'est une maquette, pas le jeu.
"""
import argparse
import math
import os

from PIL import Image, ImageDraw, ImageFilter

import decor_controle as dc
from creature_grille import MARGE

ART = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
HERO_FEET = 800
ARC = dict(cx=960, cy=HERO_FEET - 110, rx=760, ry=300, angles=(-64, -32, 0, 32, 64))
TOP_BAR = 56  # le bas visible des icones de la barre du haut (B93)
BAR = 36  # la barre de PV et sa ronce, au-dessus de la tete


def feet(i):
    r = math.radians(ARC["angles"][i])
    return round(ARC["cx"] + ARC["rx"] * math.sin(r)), round(ARC["cy"] - ARC["ry"] * math.cos(r))


def hero(canvas, path):
    im = Image.open(path).convert("RGBA")
    h = 268
    im = im.resize((round(im.width * h / im.height), h), Image.LANCZOS)
    shadow = Image.new("RGBA", (im.width + 40, 30), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).ellipse([0, 4, shadow.width - 1, 26], fill=(0, 0, 0, 110))
    canvas.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(4)), (dc.SCREEN[0] // 2 - shadow.width // 2, HERO_FEET - 16))
    canvas.alpha_composite(im, (dc.SCREEN[0] // 2 - im.width // 2, HERO_FEET - h))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sortie")
    ap.add_argument("creatures", nargs="+", help="<place>=<sprite.aseprite>")
    ap.add_argument("--lieux", default="forest,dungeon,graveyard")
    ap.add_argument("--heros")
    a = ap.parse_args()
    sprites = {}
    for spec in a.creatures:
        place, path = spec.split("=", 1)
        sprites[int(place)] = dc.flat(path, f"arc_{place}")
    lieux = a.lieux.split(",")
    closeups = []
    for lieu in lieux:
        canvas = dc.backdrop(os.path.join(ART, "decors", lieu, "combat", f"{lieu}_combat_detail.aseprite"))
        if a.heros:
            hero(canvas, a.heros)
        row = []
        for i in sorted(sprites, key=lambda p: feet(p)[1]):  # du plus lointain au plus proche
            im = sprites[i]
            fx, fy = feet(i)
            left, top = fx - im.width // 2, fy - (im.height - MARGE - 1)
            canvas.alpha_composite(im, (left, top))
            head = top + im.getchannel("A").getbbox()[1]
            if lieu == lieux[0]:
                room = head - BAR - TOP_BAR
                print(f"place {i} : la tete a y = {head}, {room} pixels sous la barre du haut une fois la barre de PV posee"
                      + ("" if room >= 0 else "  <- la barre de PV passerait sous la barre du haut"))
            row.append(canvas.crop((left - 8, top - 8, left + im.width + 8, top + im.height + 8)))
        canvas.convert("RGB").save(f"{a.sortie}_{lieu}.png")
        closeups.append([c.resize((c.width * 2, c.height * 2), Image.NEAREST) for c in row])
    pad = 12
    widths = [max(row[j].width for row in closeups) for j in range(len(closeups[0]))]
    board = Image.new("RGB", (pad + sum(w + pad for w in widths), pad + sum(max(c.height for c in row) + pad for row in closeups)), (12, 11, 16))
    y = pad
    for row in closeups:
        x = pad
        for j, c in enumerate(row):
            board.paste(c.convert("RGB"), (x, y))
            x += widths[j] + pad
        y += max(c.height for c in row) + pad
    board.save(f"{a.sortie}_gros_plans.png")
    print(f"{a.sortie}_<lieu>.png ({', '.join(lieux)}) et {a.sortie}_gros_plans.png")


if __name__ == "__main__":
    main()
