"""Le Noye, porte : la figure de la graine 694391, ramenee a quatre tentacules dont deux soulevent le corps.

    python creature_noye_decoupe.py <figure brute> <son masque> <figure portee> <masque porte>

Aucune image generee n'a donne la pose (tour 1, 0 sur 6). Deux tentacules en trop s'effacent, les deux porteurs
s'allongent sous la hanche, et les pieds quittent le sol (accord du proprietaire du 26/12/2026) ; le dessin du corps
ne change pas. Les restes de fond pris dans les meches s'effacent, et les yeux perdent leur pupille : deux trous blancs.
"""
import argparse

from PIL import Image, ImageChops, ImageDraw, ImageFilter

FOND = (145, 145, 140)
HAUTEUR, HANCHE, ALLONGE = 1560, 700, 1.22  # la toile de sortie, le debut de l'allonge, sa force
EN_TROP = [
    [(80, 140), (236, 140), (250, 183), (312, 190), (296, 400), (330, 470), (393, 486), (388, 574), (150, 574), (80, 300)],
    [(1060, 140), (838, 140), (812, 185), (800, 400), (790, 470), (716, 492), (724, 585), (1000, 585), (1060, 300)],
]
PORTEURS = [
    [(80, 700), (300, 700), (300, 890), (396, 890), (396, 1407), (80, 1407)],
    [(1060, 700), (795, 700), (795, 890), (728, 890), (728, 1407), (1060, 1407)],
]
RESTES = [(395, 300, 500, 425), (612, 300, 665, 405), (708, 465, 735, 505), (676, 690, 735, 760), (690, 790, 735, 1000), (385, 660, 425, 1000)]
TISSU = (420, 560, 690, 1120)  # les points blancs du pantalon et du ventre s'y effacent : le blanc est aux yeux seuls
YEUX = [[(549, 316), (560, 323), (557, 329), (549, 328)], [(583, 325), (590, 317), (603, 315), (602, 326), (592, 330)]]


def zone(taille, polygones):
    m = Image.new("L", taille, 0)
    d = ImageDraw.Draw(m)
    for p in polygones:
        d.polygon(p, fill=255)
    return m


def nettoyer(im, masque):
    """Les yeux au blanc, et le fond clair retire du masque, dans les seules zones ou il reste."""
    im = im.copy()
    tissu = im.crop(TISSU)
    points = tissu.convert("L").point(lambda v: 255 if v > 135 else 0).filter(ImageFilter.MaxFilter(5))
    im.paste(tissu.filter(ImageFilter.MedianFilter(13)), TISSU[:2], points)
    for oeil in YEUX:
        ImageDraw.Draw(im).polygon(oeil, fill=(255, 255, 255))
    clair = im.convert("L").point(lambda v: 255 if v > 82 else 0)
    gris = ImageChops.subtract(*im.split()[::2]).point(lambda v: 255 if v < 14 else 0)  # la peau, elle, tire sur le rose
    ou = Image.new("L", im.size, 0)
    for r in RESTES:
        ImageDraw.Draw(ou).rectangle(r, fill=255)
    return im, ImageChops.subtract(masque, ImageChops.multiply(ou, ImageChops.multiply(clair, gris)))


def porter(im, masque):
    im, masque = nettoyer(im, masque)
    l, h = im.size
    masque = ImageChops.subtract(masque, zone(im.size, EN_TROP))
    porteurs = ImageChops.multiply(masque, zone(im.size, PORTEURS))
    corps = ImageChops.subtract(masque, porteurs)
    figure, silhouette = Image.new("RGB", (l, HAUTEUR), FOND), Image.new("L", (l, HAUTEUR), 0)
    bas = (0, HANCHE, l, h)
    taille = (l, round((h - HANCHE) * ALLONGE))
    m = porteurs.crop(bas).resize(taille, Image.NEAREST)
    for pate, ou, par in ((im.crop(bas).resize(taille, Image.NEAREST), (0, HANCHE), m), (im, (0, 0), corps)):
        figure.paste(pate, ou, par)
        silhouette.paste(255, ou, par)
    return figure, silhouette


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for a in ("figure", "masque", "sortie", "sortie_masque"):
        ap.add_argument(a)
    a = ap.parse_args()
    im = Image.open(a.figure).convert("RGB")
    f, m = porter(im, Image.open(a.masque).convert("L").resize(im.size).point(lambda v: 255 if v > 128 else 0))
    f.save(a.sortie)
    m.save(a.sortie_masque)
