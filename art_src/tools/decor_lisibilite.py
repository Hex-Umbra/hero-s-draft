"""La lisibilite d'un decor de combat : les creatures s'en detachent-elles ?

    python decor_lisibilite.py <decor> [<decor> ...] [--creatures <place>=<sprite> ...]

<decor> est un .aseprite ou un PNG. Chaque creature est posee a sa place sur l'arc (0 a 4, 2 au centre), comme dans
creature_arc.py ; l'outil compare la clarte de son bord a celle du decor juste a cote, carreau par carreau, et affiche
l'ecart moyen, de 0 a 255, une colonne par creature. Plus il est grand, mieux on la voit. Carreau par carreau, parce
qu'une moyenne sur tout le corps trompe quand la creature se tient a moitie dans l'ombre.

Un sprite est un .aseprite, dont seul le calque Créature compte, ou un PNG sans ombre. Sans --creatures, les six
creatures du jeu qui ont servi a juger l'abbaye du Cimetiere. Voir ../docs/workflow_decor.md, etape 5.
"""
import argparse
import os

from PIL import Image, ImageChops, ImageFilter, ImageStat

from aseprite_io import HERE, read_layers
from creature_arc import feet, png
from creature_grille import MARGE
from decor_controle import flat

ENNEMIS = os.path.join(HERE, "..", "..", "assets", "data", "enemies")
TEMOINS = ((0, "corbeau_charognard"), (1, "voleur_cryptes"), (2, "squelette_faucheuse"), (3, "squelette"), (4, "zombie_enrage"), (0, "rat"))
CARREAU, MARGE_BORD = 40, 14      # le cote d'un carreau, et ce qu'on lit du decor autour de la creature, en pixels d'ecran


def sprite(chemin):
    if chemin.endswith(".aseprite"):
        return dict(read_layers(chemin, "lisibilite_" + os.path.basename(chemin)[:-9]))["Créature"]
    return png(chemin)


def poser(place, chemin):
    """Le cadre de la creature a l'ecran, sa clarte, la bande de son bord et la bande du decor autour."""
    s, m = sprite(chemin), MARGE_BORD
    fx, fy = feet(place)
    x, y = fx - s.width // 2 - m, fy - (s.height - MARGE) - m
    taille = (s.width + 2 * m, s.height + 2 * m)
    plein = s.getchannel("A").point(lambda v: 255 if v > 127 else 0)
    masque, clarte = Image.new("L", taille, 0), Image.new("L", taille, 0)
    masque.paste(plein, (m, m))
    clarte.paste(s.convert("L"), (m, m), plein)
    dedans = ImageChops.subtract(masque, masque.filter(ImageFilter.MinFilter(13)))
    dehors = ImageChops.subtract(masque.filter(ImageFilter.MaxFilter(25)), masque)
    return (x, y, x + taille[0], y + taille[1]), clarte, dedans, dehors


def ecart(ecran, creature):
    cadre, clarte, dedans, dehors = creature
    fond = ecran.crop(cadre)
    total = poids = 0
    for y in range(0, clarte.height, CARREAU):
        for x in range(0, clarte.width, CARREAU):
            b = (x, y, x + CARREAU, y + CARREAU)
            a = ImageStat.Stat(clarte.crop(b), dedans.crop(b))
            c = ImageStat.Stat(fond.crop(b), dehors.crop(b))
            if a.count[0] > 60 and c.count[0] > 60:
                total += abs(a.mean[0] - c.mean[0]) * a.count[0]
                poids += a.count[0]
    return round(total / poids)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("decors", nargs="+")
    ap.add_argument("--creatures", nargs="+", metavar="PLACE=SPRITE")
    a = ap.parse_args()
    if a.creatures:
        liste = [(int(c.split("=", 1)[0]), c.split("=", 1)[1]) for c in a.creatures]
    else:
        liste = [(p, os.path.join(ENNEMIS, i, "sprite.png")) for p, i in TEMOINS]
    noms = [os.path.basename(os.path.dirname(c)) if os.path.basename(c) == "sprite.png" else os.path.splitext(os.path.basename(c))[0]
            for _, c in liste]
    posees = [poser(p, c) for p, c in liste]
    print("places : " + ", ".join(f"{n} en {p}" for n, (p, _) in zip(noms, liste)))
    for d in a.decors:
        im = flat(d, "lisibilite_decor") if d.endswith(".aseprite") else Image.open(d)
        ecran = im.convert("L").resize((1920, 1080), Image.NEAREST)
        print(f"{os.path.basename(d)} : " + ", ".join(f"{n} {ecart(ecran, c)}" for n, c in zip(noms, posees)))
