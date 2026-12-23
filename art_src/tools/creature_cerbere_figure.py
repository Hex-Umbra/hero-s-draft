"""Les retouches de la figure du Cerbere, avant la grille.

    python creature_cerbere_figure.py greffe <brute.png> <poitrail.png> <greffe.png>
    python creature_cerbere_figure.py fondre <greffe.png> <repeinte.png> <figure.png>

« greffe » pose sur la figure retenue le poitrail d'une autre image du meme tour, ou les trois gorges
descendent l'une dans l'autre, et durcit l'oeil de la Mordeuse d'une paupiere en biais.
« fondre » reprend de la repeinte legere de cette greffe la seule zone touchee : le reste de la figure
revient a l'identique. Les zones sont en pixels de la figure (1408 x 1216).
"""
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

POITRAIL = [(452, 505), (505, 500), (560, 470), (625, 462), (650, 478), (770, 478), (800, 462), (850, 492),
            (960, 497), (972, 560), (990, 625), (1000, 700), (990, 762), (915, 790), (918, 872),
            (480, 872), (500, 835), (560, 800), (548, 710), (520, 650), (452, 590)]
OEIL = (1080, 574, 1136, 626)
PAUPIERE, OMBRE, CERNE = (62, 58, 96), (38, 33, 60), (14, 12, 26)


def zone(taille, points, flou=0):
    m = Image.new("L", taille, 0)
    ImageDraw.Draw(m).polygon(points, fill=255)
    return m.filter(ImageFilter.GaussianBlur(flou)) if flou else m


def oeil(im):
    """La paupiere descend vers la truffe : l'oeil rond devient une fente en colere."""
    d = ImageDraw.Draw(im)
    d.polygon([(1076, 574), (1090, 566), (1124, 568), (1142, 582), (1142, 604), (1134, 601), (1076, 580)], fill=PAUPIERE)
    d.polygon([(1076, 576), (1140, 601), (1142, 606), (1076, 583)], fill=OMBRE)
    d.line([(1076, 582), (1142, 607)], fill=CERNE, width=5)


def greffe(brute, poitrail, sortie):
    im, p = Image.open(brute).convert("RGB"), Image.open(poitrail).convert("RGB")
    im.paste(p, (0, 0), zone(im.size, POITRAIL, 1.5))
    oeil(im)
    im.save(sortie)


def joints(im):
    """La repeinte glisse des joints orange entre les plaques : ils reprennent le cyan des fissures."""
    px, dedans = im.load(), zone(im.size, POITRAIL).filter(ImageFilter.MaxFilter(31)).load()
    for y in range(465, 660):
        for x in range(430, 1020):
            r, v, b = px[x, y]
            if dedans[x, y] and r > b + 4 and 60 < r < 200:
                k = min(1.0, max(0.0, (r - 60) / 110))
                px[x, y] = tuple(round(a + (z - a) * k) for a, z in zip((30, 40, 70), (84, 196, 206)))


def reflets(im):
    """Les reflets presque blancs du poitrail prendraient l'ivoire des crocs a la mise sur la grille : ils restent lavande."""
    px, dedans = im.load(), zone(im.size, POITRAIL).load()
    for y in range(480, 880):
        for x in range(430, 1020):
            if dedans[x, y] and min(px[x, y]) > 168:
                k = min(1.0, (min(px[x, y]) - 168) / 60)
                px[x, y] = (round(186 + 8 * k), round(174 + 8 * k), round(194 + 10 * k))


def fondre(avant, repeinte, sortie):
    im, r = Image.open(avant).convert("RGB"), Image.open(repeinte).convert("RGB")
    m = zone(im.size, POITRAIL).filter(ImageFilter.MaxFilter(31))
    e = Image.new("L", im.size, 0)
    ImageDraw.Draw(e).rectangle((OEIL[0] - 12, OEIL[1] - 12, OEIL[2] + 12, OEIL[3] + 12), fill=255)
    m = ImageChops.lighter(m, e).filter(ImageFilter.GaussianBlur(4))
    im.paste(r, (0, 0), m)
    joints(im)
    reflets(im)
    im.save(sortie)


if __name__ == "__main__":
    if len(sys.argv) != 5 or sys.argv[1] not in ("greffe", "fondre"):
        sys.exit(__doc__)
    {"greffe": greffe, "fondre": fondre}[sys.argv[1]](*sys.argv[2:])
