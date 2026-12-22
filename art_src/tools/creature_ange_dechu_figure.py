"""Les ailes et le halo de l'Ange dechu, avant la grille fine (etape 4 du workflow des creatures).

python creature_ange_dechu_figure.py <figure brute.png> <son masque.png> <donneuse.png> <son masque.png> <figure.png> <masque.png>

Le proprietaire a retenu le corps d'une image et les ailes d'une autre, du meme tour. Le corps et la lance se
decoupent par deux polygones ; les ailes de la donneuse passent dessous. La ou le corps et la lance de la donneuse
cachaient ses plumes, l'autre aile, retournee, les rend. Le halo, un soleil aux rayons casses, est dessine par le
code, sur des cases de quatre pixels, entre les ailes et la tete. Propre a ces deux images.
"""
import math
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

CORPS = [(634, 216), (664, 225), (686, 247), (699, 280), (709, 312), (721, 348), (727, 368), (750, 348), (760, 357),
         (792, 377), (817, 401), (831, 436), (844, 476), (834, 480), (837, 518), (820, 527), (817, 533), (822, 572),
         (827, 579), (834, 570), (847, 596), (864, 616), (858, 668), (855, 744), (864, 776), (861, 828), (842, 862),
         (826, 886), (814, 884), (811, 849), (797, 847), (784, 820), (789, 788), (801, 760), (806, 740), (779, 687),
         (777, 665), (753, 637), (753, 620), (763, 612), (749, 580), (738, 546), (731, 555), (723, 575), (709, 596),
         (706, 626), (721, 636), (745, 680), (769, 744), (782, 800), (778, 808), (805, 920), (890, 1110), (1020, 1280),
         (1020, 1345), (290, 1345), (290, 1270), (430, 1240), (478, 1000), (494, 816), (487, 815), (487, 800),
         (503, 744), (535, 660), (543, 634), (561, 626), (561, 596), (547, 577), (536, 552), (529, 569), (515, 590),
         (521, 610), (517, 623), (497, 637), (468, 647), (446, 635), (436, 633), (392, 635), (383, 619), (382, 580),
         (389, 559), (424, 559), (428, 543), (442, 545), (450, 553), (456, 543), (461, 521), (451, 515), (449, 496),
         (457, 476), (437, 476), (449, 440), (463, 403), (492, 377), (520, 359), (534, 348), (545, 356), (556, 374),
         (563, 344), (575, 308), (577, 276), (587, 243), (607, 223)]
LANCE = [(411, 60), (404, 130), (398, 220), (388, 303), (400, 304), (400, 334), (390, 339), (394, 356), (379, 375),
         (381, 387), (393, 410), (390, 424), (396, 434), (396, 462), (405, 494), (406, 900), (403, 1229), (398, 1240),
         (400, 1300), (420, 1330), (440, 1300), (442, 1240), (428, 1229), (425, 900), (425, 494), (427, 452), (437, 433),
         (436, 420), (432, 410), (445, 389), (446, 375), (429, 356), (434, 340), (423, 332), (424, 304), (438, 303),
         (427, 220), (420, 120)]
# le corps et la lance de la donneuse, un peu larges
CACHE = [[(500, 340), (504, 396), (468, 432), (456, 548), (394, 570), (394, 662), (496, 672), (496, 1400), (800, 1400),
          (800, 920), (880, 920), (884, 640), (858, 570), (842, 580), (842, 500), (830, 440),
          (776, 384), (780, 340)],
         [(490, 130), (800, 130), (800, 345), (740, 400), (540, 400), (490, 345)],
         [(424, 0), (404, 220), (384, 250), (384, 330), (412, 426), (418, 440), (418, 1400), (450, 1400), (450, 440), (456, 426),
          (478, 330), (478, 250), (462, 220), (442, 0)]]
# les plumes sombres de la figure, gardees sous les bras, ou la donneuse n'a rien
DESSOUS = [(436, 470), (850, 470), (892, 560), (892, 640), (868, 700), (420, 700), (420, 540)]
MONTE = 22     # les ailes de la donneuse remontent d'autant, pour naitre aux epaules
AXE = 1284     # l'abscisse d'une plume et celle de sa jumelle, ajoutees
CASE = 4
HALO = (642, 236)
RAYON, DEMI = 22, 1.6     # le rayon de l'anneau et la moitie de son epaisseur, en cases
# ses morceaux : le debut, la fin, le glissement vers le dehors, la rotation, en degres depuis le haut, sens horaire
MORCEAUX = [(62, 383, 0, 0), (391, 411, 9, 8)]
OR = [(34, 26, 24), (92, 70, 54), (140, 113, 82), (188, 162, 118), (236, 222, 184)]


def polygones(taille, *formes):
    m = Image.new('L', taille)
    for f in formes:
        ImageDraw.Draw(m).polygon(f, fill=255)
    return m


def net(p):
    return Image.open(p).convert('L').point(lambda v: 255 if v > 127 else 0)


def ailes(donneuse, masque):
    im, m = Image.open(donneuse).convert('RGB'), net(masque)
    cache = polygones(im.size, *CACHE)
    ImageDraw.Draw(m).rectangle((0, 1240, im.width, im.height), fill=0)     # l'ombre peinte au sol
    plumes = ImageChops.subtract(m, cache)
    px, mp = im.load(), plumes.load()
    # les eclats blancs, des defauts de l'image, reprennent le ton des plumes autour
    doux = im.filter(ImageFilter.MedianFilter(3)).resize((im.width // 8, im.height // 8), 0).filter(ImageFilter.MedianFilter(9)).resize(im.size, 0).load()
    for y in range(im.height):
        for x in range(im.width):
            if mp[x, y] and min(px[x, y]) > 105:
                for v in range(-3, 4):
                    for u in range(-3, 4):
                        if min(px[x + u, y + v]) > 78:
                            px[x + u, y + v] = doux[x + u, y + v]

    def jumelle(i):
        return ImageChops.offset(i.transpose(Image.FLIP_LEFT_RIGHT), AXE - (im.width - 1), 0)
    trou = ImageChops.multiply(cache, jumelle(plumes))
    im.paste(jumelle(im), (0, 0), trou)
    return ImageChops.offset(im, 0, -MONTE), ImageChops.offset(ImageChops.lighter(plumes, trou), 0, -MONTE)


def halo(taille):
    n = Image.new('RGBA', (taille[0] // CASE, taille[1] // CASE), (0, 0, 0, 0))
    pleins = {}
    for y in range(n.height):
        for x in range(n.width):
            for g, d, sort, tourne in MORCEAUX:
                mil = math.radians((g + d) / 2)
                dx = x + .5 - HALO[0] / CASE - sort * math.sin(mil) / CASE * 1.6
                dy = y + .5 - HALO[1] / CASE + sort * math.cos(mil) / CASE * 1.6
                a, rr = (math.degrees(math.atan2(dx, -dy)) - tourne) % 360, math.hypot(dx, dy)
                if d > 360 and a + 360 <= d + 3:
                    a += 360
                dent = (2.2 if d - g > 25 else .8) * math.sin(rr * 2.3)      # la cassure n'est pas droite
                if not g + dent <= a <= d + dent:
                    continue
                e = rr - RAYON
                if abs(e) <= DEMI:
                    lum = -.7 * dx / rr - .7 * dy / rr
                    c = 2 + (lum * (1 if e > 0 else -.6) > .25) + (lum * e > 1.1) - (lum * e < -1.1)
                    if min(a - g, d - a) < 7 and (x * 7 + y * 5) % 3:
                        c = 1                        # la suie, au bord de la cassure
                    pleins[x, y] = max(1, min(4, c))
                elif e > 0 and d - g > 20:
                    k = round(a / 15)
                    long = 15 if k % 2 == 0 else 8
                    if k in (7, 18, 21):
                        long = 4                     # un rayon casse
                    if e < DEMI + long and abs(a - 15 * k) * math.pi / 180 * rr < 1.9 * (1 - (e - DEMI) / (long + 1)) + .25:
                        pleins[x, y] = 4 if a < 15 * k and k % 2 == 0 else 3 if k % 2 == 0 else 2
    px = n.load()
    for (x, y), c in pleins.items():
        px[x, y] = OR[c] + (255,)
        for u, v in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (x + u, y + v) not in pleins:
                px[x + u, y + v] = OR[0] + (255,)
    return n.resize((n.width * CASE, n.height * CASE), 0)


def main(brute, masque, donneuse, masque_donneuse, sortie, masque_sortie):
    figure = Image.open(brute).convert('RGB')
    corps = ImageChops.multiply(polygones(figure.size, CORPS, LANCE), net(masque))
    plumes, m = ailes(donneuse, masque_donneuse)
    toile = Image.new('RGB', figure.size, figure.getpixel((8, 8)))
    dessous = ImageChops.multiply(polygones(figure.size, DESSOUS), net(masque))
    toile.paste(figure.convert('L').convert('RGB'), (0, 0), dessous)
    toile.paste(plumes, (0, 0), m)
    m = ImageChops.lighter(m, dessous)
    anneau = halo(figure.size)
    toile.paste(anneau, (0, 0), anneau)
    toile.paste(figure, (0, 0), corps)
    toile.save(sortie)
    ImageChops.lighter(ImageChops.lighter(m, anneau.getchannel('A')), corps).save(masque_sortie)


if __name__ == "__main__":
    main(*sys.argv[1:])
