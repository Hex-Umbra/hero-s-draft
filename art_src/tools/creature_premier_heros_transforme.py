"""Le Premier Heros transforme : la figure de la graine 906028, ses fissures en cinq couleurs, son epee en eclats.

    python creature_premier_heros_transforme.py <figure brute> <son masque> <figure retouchee> <masque retouche>

Les fissures se redessinent sur leur trace, plus larges : d'un trait de trois pixels, la reduction les effacait. Chacune
prend la couleur d'un lieu, et elles se rejoignent en un eclat blanc sur le coeur. L'epee etait sortie entiere : sa lame
laisse la place a cinq eclats qui flottent dans son axe, bordes chacun de la couleur d'un lieu. Le masque suit la lame.
"""
import argparse
import math
import random

from PIL import Image, ImageChops, ImageDraw, ImageFilter

VERT, BLEU, ORANGE, ROUGE, VIOLET = (44, 190, 104), (58, 128, 240), (255, 164, 28), (226, 24, 66), (152, 84, 246)
BLANC, NOIR, GRIS = (255, 255, 255), (12, 12, 18), (186, 194, 210)


def poitrine(*p):                                    # releve sur un agrandissement x3, coin en (380, 40)
    return [(380 + x / 3, 40 + y / 3) for x, y in p]


def jambe(*p):                                       # releve sur un agrandissement x2, coin en (360, 680)
    return [(360 + x / 2, 680 + y / 2) for x, y in p]


# couleur, largeur au depart, largeur au bout, trace
FISSURES = [
    (VERT, 13, 4, poitrine((395, 1100), (275, 1000), (175, 960), (60, 910))), (VERT, 8, 4, poitrine((300, 1020), (240, 930), (215, 850))),
    (VERT, 11, 4, poitrine((395, 1100), (280, 1115), (150, 1180))),
    (ORANGE, 13, 4, poitrine((395, 1100), (400, 1000), (485, 880), (525, 815))), (ORANGE, 8, 4, poitrine((485, 880), (615, 775))),
    (ORANGE, 10, 4, poitrine((398, 1010), (380, 890), (300, 800), (240, 735))),
    (ROUGE, 13, 4, poitrine((395, 1100), (490, 1040), (535, 1040), (635, 985), (680, 900), (780, 805))),
    (ROUGE, 9, 4, poitrine((535, 1040), (660, 1065), (720, 1050))), (ROUGE, 8, 4, poitrine((635, 985), (735, 1000))),
    (VIOLET, 13, 5, poitrine((395, 1100), (520, 1225), (675, 1355))),
    (VIOLET, 10, 4, poitrine((520, 1225), (535, 1370), (590, 1475), (560, 1620), (575, 1680))),
    (BLEU, 12, 4, poitrine((395, 1100), (220, 1285), (110, 1355))),
    (BLEU, 13, 5, poitrine((375, 1150), (315, 1280), (180, 1465), (210, 1590), (195, 1640))),
    (BLEU, 8, 4, poitrine((190, 1480), (155, 1580))),
    (VIOLET, 5, 8, jambe((465, 140), (480, 270), (500, 320))), (VIOLET, 8, 4, jambe((500, 320), (500, 480), (470, 545))),
]
COEUR = poitrine((395, 985), (412, 1050), (450, 1062), (432, 1095), (490, 1140), (428, 1140), (408, 1220), (396, 1345),
                 (380, 1220), (366, 1150), (305, 1125), (355, 1090), (335, 1050), (378, 1055))

GARDE, POINTE = (289, 906), (331, 1487)              # l'axe de la lame
DEMI, VIDE = 25, 15                                  # sa demi-largeur, et l'ecart entre deux eclats
# les cassures, de la garde a la pointe : place sur l'axe, puis leur dessin d'un bord a l'autre
CASSURES = [(0, (0, 0, 0, 0, 0)), (108, (-16, 6, -4, 16, 8)), (222, (18, 2, 12, -14, -20)), (344, (-20, -8, -14, 10, 20)),
            (456, (14, 20, -4, 2, -16)), (583, (0, 0, 0, 0, 0))]
ECLATS = [(VERT, 0, 0), (BLEU, 5, 2), (ORANGE, -6, -2.5), (ROUGE, 5, 2), (VIOLET, -2, -1)]     # contour, ecart, rotation
MIETTES = [(BLEU, 116, 38, 8), (ORANGE, 232, -40, 10), (ROUGE, 352, 40, 9), (VIOLET, 470, -36, 8)]


def eclat(i):
    """Le contour de l'eclat i, en (long, travers) sur l'axe de la lame."""
    (t0, a), (t1, b) = CASSURES[i], CASSURES[i + 1]
    if i == len(ECLATS) - 1:
        bas = [(t1 - 62, DEMI - 4), (t1, 0), (t1 - 62, 4 - DEMI)]
    else:
        bas = [(t1 - VIDE / 2 + b[k], DEMI * (k - 2) / 2) for k in (4, 3, 2, 1, 0)]
    return [(t0 + VIDE / 2 + a[k], DEMI * (k - 2) / 2) for k in range(5)] + bas


def pose(contour, e, a):
    """Un contour de l'axe de la lame, ecarte et tourne, dans l'image."""
    ux, uy = POINTE[0] - GARDE[0], POINTE[1] - GARDE[1]
    n = math.hypot(ux, uy)
    ux, uy = ux / n, uy / n
    cu = sum(u for u, _ in contour) / len(contour)
    ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
    s = []
    for u, v in contour:
        u -= cu
        u, v = cu + u * ca - v * sa, e + u * sa + v * ca
        s.append((GARDE[0] + ux * u - uy * v, GARDE[1] + uy * u + ux * v))
    return s


def fissure(d, p, l0, l1, c, plus, clair=0.0):
    """Une ligne brisee qui s'affine : chaque segment se coupe en morceaux un peu decales, toujours les memes."""
    hasard = random.Random(round(p[0][0] * 7 + p[-1][1]))
    q = [p[0]]
    for (x0, y0), (x1, y1) in zip(p, p[1:]):
        n = max(1, round(math.hypot(x1 - x0, y1 - y0) / 14))
        for k in range(1, n + 1):
            e = 0 if k == n else 3.2
            q.append((x0 + (x1 - x0) * k / n + hasard.uniform(-e, e), y0 + (y1 - y0) * k / n + hasard.uniform(-e, e)))
    for k, (a, b) in enumerate(zip(q, q[1:])):
        f = k / max(1, len(q) - 2)
        m = clair * max(0, 1 - f * 2.2)              # plus claire pres du coeur
        trait(d, [a, b], tuple(round(v + (255 - v) * m) for v in c), round(l0 + (l1 - l0) * f + plus))


def trait(d, p, c, l):
    d.line(p, fill=c, width=l, joint="curve")
    for x, y in p:
        d.ellipse([x - l / 2, y - l / 2, x + l / 2, y + l / 2], fill=c)


def fonce(c, k=0.35):
    return tuple(round(v * k) for v in c)


def retoucher(im, masque):
    im, masque = im.copy(), masque.copy()
    px = im.load()
    for x0, y0, x1, y1 in ((505, 176, 513, 206), (468, 180, 480, 188)):      # les points clairs du nez et de la joue
        for y in range(y0, y1):
            for x in range(x0, x1):
                if sum(px[x, y]) > 210:
                    px[x, y] = (44, 46, 50)
    for y in range(850, 1330):                       # les points orange des lambeaux
        for x in range(360, 700):
            r, v, b = px[x, y]
            if r > b + 28:
                px[x, y] = (14, 16, 20)
    im.paste(im.crop((210, 810, 362, 902)).convert("L").convert("RGB"), (210, 810))    # la garde, sans son bronze

    # l'arriere des cheveux avait pris le gris du fond : il s'eclaircit, le corps ne bouge pas
    boite = (0, 0, im.width, 760)
    haut = im.crop(boite)
    clair = haut.convert("L").point(lambda v: 255 if v > 88 else 0)
    large = clair.filter(ImageFilter.MinFilter(9)).filter(ImageFilter.MaxFilter(17))
    im.paste(haut.point([min(255, round(v * 0.62 + 97)) for v in range(256)] * 3), boite[:2], ImageChops.darker(clair, large))

    d = ImageDraw.Draw(im)
    for c, l0, l1, p in FISSURES:
        fissure(d, p, l0, l1, fonce(c), 6)
    for c, l0, l1, p in FISSURES:
        fissure(d, p, l0, l1, c, 0, 0.6 if l0 > 10 else 0)
    d.polygon(COEUR, fill=BLANC)
    trait(d, poitrine((380, 275), (380, 372)), BLANC, 6)

    # les meches trop fines sortaient en pointilles : elles quittent le masque
    boite = (0, 0, masque.width, 760)
    haut = masque.crop(boite)
    masque.paste(ImageChops.darker(haut, haut.filter(ImageFilter.MinFilter(9)).filter(ImageFilter.MaxFilter(13))), boite[:2])
    corps = masque.point(lambda v: 255 if v > 127 else 0)      # et les miettes qu'elles laissent
    ImageDraw.floodfill(corps, (512, 700), 128)
    masque.paste(0, (0, 0), corps.point(lambda v: 255 if v == 255 else 0))

    # la lame s'efface jusqu'au fond, puis les eclats prennent sa place
    dm = ImageDraw.Draw(masque)
    lame = [(262, 901), (314, 901), (352, 1440), (346, 1496), (316, 1496), (290, 1300)]
    d.polygon(lame, fill=im.getpixel((240, 1200)))
    dm.polygon(lame, fill=0)

    for i, (c, e, a) in enumerate(ECLATS):
        forme = Image.new("L", im.size, 0)
        ImageDraw.Draw(forme).polygon(pose(eclat(i), e, a), fill=255)
        masque.paste(255, (0, 0), forme)
        im.paste(fonce(c, 0.3), (0, 0), forme)
        im.paste(c, (0, 0), forme.filter(ImageFilter.MinFilter(7)))
        dedans = forme.filter(ImageFilter.MinFilter(17))
        im.paste(BLANC, (0, 0), dedans)
        t0, t1 = CASSURES[i][0], CASSURES[i + 1][0]   # la moitie a l'ombre, d'un cote de l'arete
        ombre = Image.new("L", im.size, 0)
        ImageDraw.Draw(ombre).polygon(pose([(t0 - 30, 0), (t0 - 30, DEMI), (t1 + 30, DEMI), (t1 + 30, 0)], e, a), fill=255)
        im.paste(GRIS, (0, 0), ImageChops.darker(ombre, dedans))
    d = ImageDraw.Draw(im)
    for c, t, e, r in MIETTES:
        m = pose([(t - r, 0), (t, r * 0.8), (t + r * 1.2, 0), (t, -r * 0.8)], e, 0)
        dm.polygon(m, fill=255)
        d.polygon(m, fill=c)
    return im, masque


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for q in ("figure", "masque", "sortie", "masque_sortie"):
        ap.add_argument(q)
    a = ap.parse_args()
    im, m = retoucher(Image.open(a.figure).convert("RGB"), Image.open(a.masque).convert("L"))
    im.save(a.sortie)
    m.save(a.masque_sortie)
