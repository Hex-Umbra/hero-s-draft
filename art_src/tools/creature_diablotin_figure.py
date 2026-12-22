"""Les retouches de la figure du Diablotin, avant la grille fine (etape 4 du workflow des creatures).

python creature_diablotin_figure.py <figure brute.png> <masque.png> <figure.png> [--force F]

Sur une copie de la generation : la peau brune passe au gris cendre clair et chaud, plus ou moins selon la force
(0 la laisse telle quelle), et l'orange des yeux au jaune pale. Les cornes, les griffes, le pagne et les ombres
ne bougent pas. Propre au Diablotin : la zone des yeux est en pixels de sa figure.
"""
import argparse

from PIL import Image

YEUX = (370, 610, 520, 680)
CENDRE = (1.06, 1.0, .92)


def rampe(v, bas, haut):
    t = max(0, min(1, (v - bas) / (haut - bas)))
    return t * t * (3 - 2 * t)


def cendre(im, masque, force):
    px, mk = im.load(), masque.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b = px[x, y]
            lum = .3 * r + .59 * g + .11 * b
            dans_yeux = YEUX[0] <= x < YEUX[2] and YEUX[1] <= y < YEUX[3]
            if mk[x, y] < 60 or (dans_yeux and r > 170) or r - b < 7 or lum < 38:
                continue
            clair = min(215, lum * (1 + .62 * force * rampe(lum, 38, 100)))
            gris = .75 * min(1, force)
            ton = [c * clair / lum for c in (r, g, b)]
            px[x, y] = tuple(min(255, round(t * (1 - gris) + clair * k * gris)) for t, k in zip(ton, CENDRE))


def yeux(im):
    px = im.load()
    for y in range(YEUX[1], YEUX[3]):
        for x in range(YEUX[0], YEUX[2]):
            r, g, b = px[x, y]
            if r > 170 and r - b > 50:
                px[x, y] = (r, max(g, round(r * .92)), min(b, 150))


def main():
    p = argparse.ArgumentParser()
    p.add_argument('brute')
    p.add_argument('masque')
    p.add_argument('sortie')
    p.add_argument('--force', type=float, default=1)
    a = p.parse_args()
    im = Image.open(a.brute).convert('RGB')
    cendre(im, Image.open(a.masque).convert('L'), a.force)
    yeux(im)
    im.save(a.sortie)


if __name__ == '__main__':
    main()
