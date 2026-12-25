"""Le Passeur, boss des Abysses : son ombre et sa tete de carte.

    python creature_passeur.py ombre <grille.aseprite> <sprite.aseprite>
    python creature_passeur.py tete <sprite.aseprite> <tete.png>

ombre : inclinee comme la coque, de la proue a la poupe ; --ombre-corps la posait trop a gauche, sous la perche.
tete : le visage seul, et un lisere brun clair, sans quoi le linceul se perd sur le fond de la carte.
"""
import argparse
import math

from PIL import Image, ImageDraw, ImageFilter

from aseprite_io import read_layers
from creature_grille import CREATURE, SHADOW
from creature_layers import write

TETE = (180, 0, 280, 100)
LISERE = (138, 116, 88, 255)


def corps(chemin):
    return dict(read_layers(chemin, "passeur_lu"))[CREATURE]


def ellipse(cx, cy, rx, ry, pente):
    points = []
    for i in range(120):
        t = 2 * math.pi * i / 120
        x = rx * math.cos(t)
        points.append((round(cx + x), round(cy + ry * math.sin(t) + pente * x)))
    return points


def ombre(grille, sortie):
    im = corps(grille)
    x0, y0, x1, y1 = im.getbbox()
    l, h = x1 - x0, y1 - y0
    palette = sorted({c[:3] for _, c in im.getcolors(9999) if c[3]}, key=sum)
    dessous = Image.new("RGBA", im.size)
    for part, alpha in ((1, 80), (0.8, 155)):
        trace = ellipse(x0 + 0.51 * l, y1 - 0.075 * h, 0.485 * l * part, 0.05 * h * part, -0.09)
        ImageDraw.Draw(dessous).polygon(trace, fill=palette[0] + (alpha,))
    write("passeur_grille", [(SHADOW, dessous), (CREATURE, im)], sortie, (SHADOW, CREATURE), palette)


def tete(sprite, sortie):
    im = corps(sprite)
    bord = Image.new("RGBA", im.size)
    bord.paste(LISERE, (0, 0), im.getchannel("A").filter(ImageFilter.MaxFilter(3)))
    Image.alpha_composite(bord, im).crop(TETE).save(sortie)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("etape", choices=("ombre", "tete"))
    ap.add_argument("source")
    ap.add_argument("sortie")
    o = ap.parse_args()
    {"ombre": ombre, "tete": tete}[o.etape](o.source, o.sortie)
