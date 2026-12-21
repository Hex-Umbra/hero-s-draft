"""Les retouches de la figure du Geolier, avant la grille fine (etape 4 du workflow des creatures).

python creature_geolier_figure.py <figure brute.png> <figure.png> [--trou-noir] [--sans-fer]

Sur une copie de la generation : le second panneton efface de l'anneau de la cle, le trou de serrure rempli de
braise, les points orange du heaume, et un fer ouvert au bout de la chaine, en blocs de 4 pixels. `--trou-noir`
garde le trou de la generation, `--sans-fer` la chaine sans son fer. Propre au Geolier : ses zones sont en
pixels de sa figure.
"""
import math
import sys

from PIL import Image, ImageFilter

P = 4  # le bloc des pieces posees par le code, en pixels de la figure
NOIR = (14, 8, 10)


def anneau(im):
    """L'interieur de l'anneau reprend le fond, et son bord sa ligne sombre."""
    px, fond = im.load(), im.getpixel((60, 60))
    cx, cy, rx, ry = 278, 209.5, 79, 77
    for y in range(130, 292):
        for x in range(195, 360):
            d = math.hypot((x - cx) / rx, (y - cy) / ry)
            r, g, b = px[x, y]
            if d < .95:
                px[x, y] = fond
            elif d < 1.0 and (x < cx + 18 and y < cy + 30):
                px[x, y] = NOIR
    return im


def braise(im):
    """Le noir du trou de serrure devient une braise, rouge au bord, jaune au coeur."""
    px = im.load()
    vus, pile = set(), [(534, 312)]
    while pile:
        x, y = pile.pop()
        if (x, y) in vus or not (505 <= x <= 562 and 285 <= y <= 372) or max(px[x, y]) > 46:
            continue
        vus.add((x, y))
        pile += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    for x, y in vus:
        bx, by = x // P * P + 2, y // P * P + 2
        bord = min((math.hypot(dx, dy) for dx in range(-16, 17, 4) for dy in range(-16, 17, 4)
                    if (bx + dx, by + dy) not in vus and by + dy < 364), default=17)
        bas = (by - 290) / 80
        if bord <= 4:
            c = (92, 16, 12)
        elif bord <= 8 - 2 * bas:
            c = (226, 82, 18)
        elif bord <= 13 - 5 * bas:
            c = (250, 146, 34)
        else:
            c = (255, 214, 92)
        px[x, y] = c
    return im


def points(im):
    """Les points orange semes a droite de la plaque, et les points clairs a sa gauche."""
    med, px = im.filter(ImageFilter.MedianFilter(13)).load(), im.load()
    for x0, y0, x1, y1 in ((571, 326, 602, 392), (464, 326, 496, 400)):
        for y in range(y0, y1):
            for x in range(x0, x1):
                if max(abs(a - b) for a, b in zip(px[x, y], med[x, y])) > 26:
                    px[x, y] = med[x, y]
    return im


def fer(im, cx=972, cy=1444):
    """Un fer ouvert, couche au sol au bout de la chaine, a la place de son dernier maillon."""
    px, fond = im.load(), im.getpixel((60, 60))
    for y in range(1400, 1475):
        for x in range(946, 1000):
            px[x, y] = fond

    def corps(x, y):
        u, v = (x - cx) / 40, (y - cy) / 30
        return .5 <= math.hypot(u, v) <= 1 and not 8 < math.degrees(math.atan2(-v, u)) < 66

    for by in range((cy - 44) // P * P, cy + 44, P):
        for bx in range((cx - 52) // P * P, 1020, P):
            x, y = bx + 2, by + 2
            if corps(x, y):
                d = math.hypot((x - cx) / 40, (y - cy) / 30)
                haut = y < cy
                c = ((128, 86, 60) if d > .75 else (74, 44, 36)) if haut else ((164, 122, 90) if d < .75 else (92, 56, 42))
            elif any(corps(x + i, y + j) for i in (-P, 0, P) for j in (-P, 0, P)):
                c = NOIR
            else:
                continue
            for j in range(P):
                for i in range(P):
                    px[bx + i, by + j] = c
    return im


def main():
    brute, sortie = sys.argv[1:3]
    im = points(anneau(Image.open(brute).convert('RGB')))
    if '--trou-noir' not in sys.argv:
        im = braise(im)
    if '--sans-fer' not in sys.argv:
        im = fer(im)
    im.save(sortie)


if __name__ == '__main__':
    main()
