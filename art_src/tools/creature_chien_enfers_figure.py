"""Les retouches de la figure du Chien des enfers, avant le masque et la grille fine (etape 4 du workflow des creatures).

python creature_chien_enfers_figure.py <figure brute.png> <figure.png> [--sans-brulure]

Sur une copie de la generation : la gueule se ferme (la machoire du bas, ses dents et le menton remontent contre les
crocs du haut, une braise luit entre les dents), puis les oreilles, le museau, le bas des pattes et la queue
noircissent. Propre a cette figure : les reperes sont en pixels de l'image generee.
"""
import argparse
import random

from PIL import Image, ImageDraw

MONTEE = 32
NOIR = (17, 13, 24)
BRAISE = [(255, 176, 64), (240, 106, 28), (186, 48, 20)]
CASE = 4


def est_fond(p, fond):
    return max(abs(a - b) for a, b in zip(p, fond)) < 16


def ferme_la_gueule(im):
    src, px = im.copy().load(), im.load()
    fond = src[230, 620]
    # l'ancienne bouche et l'ancien menton s'effacent, sous les dents du haut
    for y in range(567, 642):
        for x in range(262, 354 if y < 593 else 350):
            px[x, y] = fond
    # le fond noir de la bouche, derriere les dents
    for y in range(556, 582):
        for x in range(278, 346):
            if y > 566:
                px[x, y] = NOIR
    # la machoire du bas remonte, sans ses deux crocs du devant, que ceux du haut recouvrent
    for y in range(600, 641):
        for x in range(268, 350):
            p = src[x, y]
            if est_fond(p, fond) or (y < 613 and p[0] > 100 and p[2] < 70) or (y < 612 and x < 281):
                continue
            px[x, y - MONTEE] = p
    # la joue descend jusqu'au menton
    for y in range(567, 592):
        for x in range(334, 353):
            p = src[x, y]
            if not est_fond(p, fond) and 336 + (y - 567) * .1 < x < 354 - max(0, y - 574) * .7:
                px[x, y] = p
    # les crocs du haut, par-dessus
    for y in range(553, 582):
        for x in list(range(261, 280)) + list(range(318, 332)):
            p = src[x, y]
            if p[0] > 170 and p[2] > 110:
                px[x, y] = p
    # la braise entre les dents
    for x0, x1, ton in ((280, 288, 2), (288, 300, 1), (300, 308, 0), (308, 316, 1)):
        for y in range(567, 570):
            for x in range(x0, x1):
                if sum(px[x, y]) < 200:
                    px[x, y] = BRAISE[ton]


def ombre_du_ventre(im):
    """Le creux entre le ventre et la cuisse du fond : un pli clair s'y lisait comme un objet."""
    zone = Image.new('L', im.size)
    ImageDraw.Draw(zone).polygon([(750, 592), (790, 552), (858, 552), (878, 582), (880, 642), (828, 642), (800, 612),
                                  (770, 598)], fill=255)
    px, z = im.load(), zone.load()
    for y in range(550, 644):
        for x in range(748, 882):
            if z[x, y] and 60 < sum(px[x, y]) < 420:
                px[x, y] = tuple(round(c * .3 + n * .6) for c, n in zip(px[x, y], (26, 20, 34)))


def brulure(x, y):
    """La part de brulure d'un point, de 0 a 1 : elle monte vers les extremites."""
    parts = [(215 - y) / 90 if x < 460 and y < 215 else 0,           # la pointe des oreilles
             (y - 455) / 110 if 235 < x < 352 and y < 645 else 0,    # le museau
             (y - 930) / 170 if x < 660 else 0,                     # les pattes de devant
             (y - 880) / 170 if x >= 660 and y > 880 and not (x > 1080 and y < 900) else 0,                     # les pattes de derriere
             (x - 1010) / 160 if y > 600 and y < 880 else 0]         # la queue
    return max(0, min(1, max(parts)))


def noircit(im, fond):
    px = im.load()
    hasard = random.Random(4)
    grain = {}
    for y in range(im.height):
        for x in range(im.width):
            p = px[x, y]
            b = brulure(x, y)
            if not b or est_fond(p, fond):
                continue
            r, g, bl = p
            if y < 645 and y > 400 and (r > 205 and bl > 150 and y > 510 or r - bl > 90):  # les dents et la braise
                continue
            g_ = grain.setdefault((x // CASE, y // CASE), hasard.uniform(-.14, .14))
            pas = round(max(0, min(1, b + g_)) * 4) / 4
            lum = .3 * r + .59 * g + .11 * bl
            cible = [lum * k * .34 + c for k, c in zip((1.02, .96, 1.06), (8, 5, 10))]
            force = pas * (.7 if 400 < y < 645 else 1)
            px[x, y] = tuple(round(a * (1 - force) + c * force) for a, c in zip(p, cible))


def main():
    p = argparse.ArgumentParser()
    p.add_argument('brute')
    p.add_argument('figure')
    p.add_argument('--sans-brulure', action='store_true')
    a = p.parse_args()
    im = Image.open(a.brute).convert('RGB')
    fond = im.getpixel((230, 620))
    ferme_la_gueule(im)
    ombre_du_ventre(im)
    if not a.sans_brulure:
        noircit(im, fond)
    im.save(a.figure)


if __name__ == '__main__':
    main()
