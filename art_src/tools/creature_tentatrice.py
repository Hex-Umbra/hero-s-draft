"""La Tentatrice, boss des Abysses : son masque nettoye, son ombre, sa tete de carte.

    python creature_tentatrice.py masque <figure.png> <masque BiRefNet.png> <masque.png>
    python creature_tentatrice.py ombre <grille.aseprite> <sprite.aseprite>
    python creature_tentatrice.py tete <sprite.aseprite> <tete.png>

masque : sans les gouttes de cristal detachees, ni les meches d'un seul trait, qui se cassent sur la grille.
ombre : centree sous la robe, a mi-profondeur des tentacules ; --ombre-corps la posait trop bas et trop a droite.
tete : le visage eclairci, et un lisere lilas, sans quoi la couronne noire se perd sur le fond de la carte.
"""
import argparse

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from aseprite_io import read_layers
from creature_grille import CREATURE, SHADOW
from creature_layers import write
from creature_reflet import seul

# Autour des cheveux, sur la figure 977062 : sans la main, ni les tentacules.
CHEVEUX = [(330, 250), (430, 250), (440, 262), (585, 262), (600, 250), (830, 250), (830, 780), (740, 900), (640, 900),
           (640, 860), (240, 860), (240, 395), (330, 395)]
TETE = (102, 0, 202, 100)
LISERE = (118, 98, 160, 255)


def corps(chemin):
    return dict(read_layers(chemin, "tentatrice_lue"))[CREATURE]


def masque(figure, brut, sortie):
    m = Image.open(brut).convert("L")
    assert m.size == Image.open(figure).size, "le masque n'est pas celui de cette figure"
    plein = m.point(lambda v: 255 if v > 127 else 0)
    zone = Image.new("L", m.size)
    ImageDraw.Draw(zone).polygon(CHEVEUX, fill=255)
    ouvert = plein.filter(ImageFilter.MinFilter(7)).filter(ImageFilter.MaxFilter(7))
    meches = ImageChops.multiply(ImageChops.subtract(plein, ouvert), zone)
    garde = seul(ImageChops.subtract(plein, meches)).filter(ImageFilter.MaxFilter(3))
    ImageChops.subtract(ImageChops.multiply(m, garde), meches).save(sortie)


def ombre(grille, sortie):
    im = corps(grille)
    x0, y0, x1, y1 = im.getbbox()
    l, h = x1 - x0, y1 - y0
    palette = sorted({c[:3] for _, c in im.getcolors(9999) if c[3]}, key=sum)
    dessous = Image.new("RGBA", im.size)
    cx, cy = (x0 + x1) / 2, y1 - 0.075 * h
    for part, alpha in ((1, 80), (0.76, 155)):
        rx, ry = 0.47 * l * part, 0.06 * h * part
        ImageDraw.Draw(dessous).ellipse((round(cx - rx), round(cy - ry), round(cx + rx), round(cy + ry)), fill=palette[0] + (alpha,))
    write("tentatrice_grille", [(SHADOW, dessous), (CREATURE, im)], sortie, (SHADOW, CREATURE), palette)


def tete(sprite, sortie):
    r, v, b, a = corps(sprite).split()
    clair = Image.merge("RGBA", [c.point(lambda n: min(255, round(1.3 * n))) for c in (r, v, b)] + [a])
    bord = Image.new("RGBA", clair.size)
    bord.paste(LISERE, (0, 0), a.filter(ImageFilter.MaxFilter(3)))
    Image.alpha_composite(bord, clair).crop(TETE).save(sortie)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("etape", choices=("masque", "ombre", "tete"))
    ap.add_argument("fichiers", nargs="+")
    o = ap.parse_args()
    {"masque": masque, "ombre": ombre, "tete": tete}[o.etape](*o.fichiers)
