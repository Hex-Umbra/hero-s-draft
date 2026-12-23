"""Les retouches de la figure du Juge des damnes, avant la grille.

    python creature_juge_figure.py maillet <brute.png> <pose.png>
    python creature_juge_figure.py fondre <pose.png> <repeinte.png> <figure.png>

« maillet » retire le petit maillet qui flottait sur l'accoudoir et en dessine un grand, dresse sur la marche
du bas, le manche appuye contre le pilier du trone. « fondre » reprend d'une repeinte legere la seule zone du
maillet : le reste de la figure revient a l'identique. Les zones sont en pixels de la figure (1216 x 1408).
"""
import math
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

PAS = 4                                                      # un pixel d'art de la figure
ANCIEN = [(226, 500), (330, 500), (328, 560), (336, 600), (336, 662), (226, 662)]
TETE = (210, 1112, 392, 1232)                                # le maillet : sa tete, puis l'axe du manche, du bas vers le haut
MANCHE = ((302, 1116), (330, 806), 9)
BOIS = [(16, 10, 20), (30, 18, 30), (46, 27, 40), (66, 39, 50), (92, 56, 62), (124, 82, 80)]
OR = [(58, 40, 22), (104, 74, 36), (150, 112, 56), (196, 158, 88), (232, 206, 140)]


def ton(rampe, v):
    return rampe[max(0, min(len(rampe) - 1, int(v * len(rampe))))]


def dessin(taille):
    """Le maillet en pixels d'art, puis agrandi : (image, masque)."""
    l, h = taille[0] // PAS, taille[1] // PAS
    im, m = Image.new("RGB", (l, h)), Image.new("L", (l, h), 0)

    def pose(x, y, c):
        if 0 <= x < l and 0 <= y < h:
            im.putpixel((x, y), c)
            m.putpixel((x, y), 255)
    (ax, ay), (bx, by), r = [(MANCHE[0][0] / PAS, MANCHE[0][1] / PAS), (MANCHE[1][0] / PAS, MANCHE[1][1] / PAS), MANCHE[2] / PAS]
    for y in range(int(by), int(ay) + 1):
        t = (ay - y) / (ay - by)
        c = ax + (bx - ax) * t
        q = r + (1.0 if t > .95 or .60 < t < .63 or t < .05 else 0)
        for x in range(int(c - q - 1), int(c + q + 2)):
            u = (x + .5 - c) / q
            if abs(u) <= 1.25:
                bord = abs(u) > .85
                rampe = OR if t > .95 or .60 < t < .63 or t < .05 else BOIS
                pose(x, y, BOIS[0] if bord else ton(rampe, .62 - .55 * u + .10 * math.sin(y * .9)))
    x0, y0, x1, y1 = (v / PAS for v in TETE)
    cy, ry = (y0 + y1) / 2, (y1 - y0) / 2
    for x in range(int(x0), int(x1)):
        s = (x + .5 - x0) / (x1 - x0)
        d = abs(s - .5) * 2
        bande = .22 < d < .36
        gorge = .60 < d < .66 or .84 < d < .88
        k = 1.0 if d > .88 else .90 if gorge else .97 if bande else .93 + .05 * (1 - d)
        if d > .97:
            k = .92
        for y in range(int(cy - ry), int(cy + ry) + 1):
            u = (y + .5 - cy) / (ry * k)
            if abs(u) <= 1:
                v = .78 - .30 * u - .42 * max(0, u) - .75 * max(0, -u - .72) + .05 * math.sin(x * 1.7 + y * .35)
                v *= .55 if gorge else 1
                pose(x, y, BOIS[0] if abs(u) > .94 or d > .985 else ton(OR if bande else BOIS, v * .92))
    return im.resize(taille, Image.NEAREST), m.resize(taille, Image.NEAREST)


def maillet(brute, sortie):
    im = Image.open(brute).convert("RGB")
    vide = Image.new("L", im.size, 0)
    ImageDraw.Draw(vide).polygon(ANCIEN, fill=255)
    fond = im.crop((140, 0, 141, im.height)).resize(im.size)
    im.paste(fond, (0, 0), vide)
    d, m = dessin(im.size)
    ombre = Image.new("L", im.size, 0)                       # son ombre, sur le pilier et sur la marche
    ImageDraw.Draw(ombre).ellipse((TETE[0] - 6, TETE[3] - 22, TETE[2] + 30, TETE[3] + 12), fill=150)
    ombre.paste(110, (14, 6), m.crop((0, 0, im.width - 14, im.height - 6)))
    im.paste(Image.new("RGB", im.size, (22, 18, 26)), (0, 0), ombre.resize((im.width // PAS, im.height // PAS), Image.NEAREST).resize(im.size, Image.NEAREST))
    im.paste(d, (0, 0), m)
    im.save(sortie)


def fondre(avant, repeinte, sortie):
    im, r = Image.open(avant).convert("RGB"), Image.open(repeinte).convert("RGB")
    m = dessin(im.size)[1].filter(ImageFilter.MaxFilter(25))
    v = Image.new("L", im.size, 0)
    ImageDraw.Draw(v).polygon(ANCIEN, fill=255)
    m = ImageChops.lighter(m, v.filter(ImageFilter.MaxFilter(9))).filter(ImageFilter.GaussianBlur(3))
    im.paste(r, (0, 0), m)
    im.save(sortie)


if __name__ == "__main__":
    n = {"maillet": 4, "fondre": 5}
    if len(sys.argv) < 2 or len(sys.argv) != n.get(sys.argv[1]):
        sys.exit(__doc__)
    {"maillet": maillet, "fondre": fondre}[sys.argv[1]](*sys.argv[2:])
