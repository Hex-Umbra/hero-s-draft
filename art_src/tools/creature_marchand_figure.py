"""Les retouches de la figure du Marchand d'ames, avant la grille.

    python creature_marchand_figure.py retouche <brute.png> <pose.png>
    python creature_marchand_figure.py fondre <pose.png> <repeinte.png> <figure.png>

« retouche » dresse la capuche en pointe derriere son galon et son masque, qui ne bougent pas, et prolonge la
robe jusqu'au sol par-dessus les chaussures. « fondre » reprend d'une repeinte legere ces deux zones seules.
Les zones sont en pixels de la figure (1024 x 1536).
"""
import sys

from PIL import Image, ImageDraw, ImageFilter

PAS = 4                                                      # un pixel d'art de la figure
GAUCHE = [(514, 18), (505, 50), (491, 85), (472, 125), (452, 165), (436, 205), (424, 240), (416, 280)]
DROITE = [(608, 280), (598, 240), (586, 205), (572, 165), (555, 125), (536, 85), (521, 50)]
GALON = [(512, 172), (486, 188), (464, 216), (452, 248), (447, 280), (581, 280), (577, 260), (568, 232), (551, 202), (528, 178)]
OURLET = (352, 672, 1408, 1484)                              # x0, x1, le haut repris, le sol
ENCRE, NUIT, OMBRE, ROBE, CLAIR, REFLET = (14, 6, 16), (42, 20, 44), (62, 30, 58), (84, 42, 74), (110, 58, 94), (140, 82, 118)
OR = [(150, 82, 30), (206, 130, 42), (240, 172, 62)]


def pas(v):
    return round(v / PAS)


def forme(taille, points):
    m = Image.new("L", (pas(taille[0]), pas(taille[1])), 0)
    ImageDraw.Draw(m).polygon([(pas(x), pas(y)) for x, y in points], fill=255)
    return m


def capuche(im):
    """Le cone de la capuche, en pixels d'art : (image, masque), le galon laisse a la figure."""
    cone, galon = forme(im.size, GAUCHE + DROITE), forme(im.size, GALON)
    bord = cone.filter(ImageFilter.MinFilter(3))
    d = Image.new("RGB", cone.size, ROBE)
    for y in range(cone.height):
        xs = [x for x in range(cone.width) if cone.getpixel((x, y))]
        for x in xs:
            u = (x - xs[0]) / max(1, xs[-1] - xs[0])
            pli = .30 + .10 * (y / 70)                       # deux plis tombent de la pointe
            c = OMBRE if u < .10 else CLAIR if u < pli else ROBE if u < .60 else OMBRE if u < .82 else NUIT
            if .16 < u < .24 and 14 < y < 52:
                c = REFLET
            if abs(u - .62) < .5 / max(4, len(xs)) and y > 16:
                c = NUIT
            d.putpixel((x, y), c if bord.getpixel((x, y)) or y > pas(270) and xs[0] < x < xs[-1] else ENCRE)
    m = Image.composite(Image.new("L", cone.size, 0), cone, galon)
    return d.resize(im.size, Image.NEAREST), m.resize(im.size, Image.NEAREST)


def ourlet(im):
    x0, x1, haut, sol = OURLET
    d = ImageDraw.Draw(im)
    for x in range(x0, x1, PAS):
        t = abs((x - x0) / (x1 - x0) - .5) * 2
        bas = sol - round(3 * t) * PAS // 2
        c = im.getpixel((x + 1, haut))
        if sum(c) < 90:
            c = NUIT
        o = OR[2 if t < .35 else 1 if t < .75 else 0]
        d.rectangle((x, haut, x + PAS - 1, bas - 13), fill=c)
        d.rectangle((x, bas - 12, x + PAS - 1, bas - 5), fill=o)
        d.rectangle((x, bas - 16, x + PAS - 1, bas - 13), fill=ENCRE)
        d.rectangle((x, bas - 4, x + PAS - 1, bas - 1), fill=ENCRE)
        d.rectangle((x, bas, x + PAS - 1, sol + 14), fill=im.getpixel((x, sol + 22)))


def retouche(brute, sortie):
    im = Image.open(brute).convert("RGB")
    ourlet(im)
    d, m = capuche(im)
    im.paste(d, (0, 0), m)
    im.save(sortie)


def fondre(avant, repeinte, sortie):
    im, r = Image.open(avant).convert("RGB"), Image.open(repeinte).convert("RGB")
    zone = capuche(im)[1].filter(ImageFilter.MaxFilter(17))
    zone.paste(0, (0, 0), forme(im.size, GALON).resize(im.size, Image.NEAREST))
    ImageDraw.Draw(zone).rectangle((OURLET[0] - 12, OURLET[2] - 8, OURLET[1] + 12, OURLET[3] + 16), fill=255)
    im.paste(r, (0, 0), zone.filter(ImageFilter.GaussianBlur(3)))
    im.save(sortie)


if __name__ == "__main__":
    n = {"retouche": 4, "fondre": 5}
    if len(sys.argv) < 2 or len(sys.argv) != n.get(sys.argv[1]):
        sys.exit(__doc__)
    {"retouche": retouche, "fondre": fondre}[sys.argv[1]](*sys.argv[2:])
