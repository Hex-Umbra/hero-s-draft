"""Les retouches de la figure du Fondeur, avant la grille fine (etape 4 du workflow des creatures).

python creature_fondeur_figure.py <figure brute.png> <masque.png> <figure.png> [--clair K] [--reflet F]

Sur une copie de la generation : les perles semees par le generateur s'effacent, la peau gris mauve passe au gris
cendre, plus ou moins clair (--clair), tachee de suie, puis le metal en fusion eclaire le bas du tablier, la cuisse,
la botte et le gant de son cote (--reflet, 0 pour aucun). Le masque et la louche ne changent pas. Propre a cette
figure : les reperes sont en pixels de l'image generee.
"""
import argparse
import random
import statistics

from PIL import Image, ImageDraw

PERLES = [(828, 417), (870, 497), (476, 522), (758, 829), (812, 956), (621, 214), (694, 445), (639, 481), (524, 657),
          (573, 662), (618, 694), (638, 688), (599, 886), (504, 919), (637, 911), (730, 928), (739, 922)]
PEAU = [[(570, 180), (740, 180), (745, 262), (570, 262)],                                   # le crane
        [(330, 400), (520, 300), (580, 300), (900, 420), (940, 620), (760, 600), (690, 500), (560, 500),
         (470, 620), (440, 540), (330, 530)],                                               # le torse et les bras
        [(420, 770), (495, 770), (495, 1000), (420, 1000)], [(765, 760), (880, 760), (880, 1000), (720, 1000)],
        [(420, 955), (880, 955), (880, 1000), (420, 1000)]]                                 # les cuisses
FER = [[(225, 90), (330, 90), (330, 190), (225, 190)], [(324, 164), (932, 855), (898, 885), (290, 194)],
       [(905, 845), (1170, 850), (1170, 1060), (900, 1060)],
       [(562, 256), (760, 256), (760, 360), (720, 432), (600, 432), (562, 360)]]            # la louche, le masque
SUIE = [(850, 560, 70, 34), (400, 480, 60, 26), (840, 380, 40, 20), (440, 880, 30, 60), (830, 930, 46, 40),
        (690, 205, 34, 20), (560, 440, 40, 24)]
CENDRE = (1.03, 1.0, .96)
FOYER = (1034, 935)
PORTEE = 430


def trace(taille, polygones):
    zone = Image.new('L', taille)
    for p in polygones:
        ImageDraw.Draw(zone).polygon(p, fill=255)
    return zone.load()


def efface_les_perles(im):
    px = im.load()
    for cx, cy in PERLES:
        tour = [px[cx + dx, cy + dy] for dx in range(-13, 14) for dy in range(-13, 14) if 120 < dx * dx + dy * dy < 170]
        ton = tuple(int(statistics.median(c[k] for c in tour)) for k in range(3))
        for dx in range(-10, 11):
            for dy in range(-10, 11):
                if dx * dx + dy * dy <= 100:
                    px[cx + dx, cy + dy] = ton


def main():
    p = argparse.ArgumentParser()
    p.add_argument('brute')
    p.add_argument('masque')
    p.add_argument('figure')
    p.add_argument('--clair', type=float, default=1.4)
    p.add_argument('--reflet', type=float, default=.3)
    a = p.parse_args()
    im = Image.open(a.brute).convert('RGB')
    corps = Image.open(a.masque).convert('L').load()
    efface_les_perles(im)
    px = im.load()
    peau, fer = trace(im.size, PEAU), trace(im.size, FER)
    hasard, grain = random.Random(3), {}
    for y in range(im.height):
        for x in range(im.width):
            if corps[x, y] < 128 or fer[x, y]:
                continue
            r, g, b = px[x, y]
            lum = .3 * r + .59 * g + .11 * b
            if peau[x, y] and lum > 48 and r - g < 15 and b >= g - 4:
                k = a.clair
                bruit = grain.setdefault((x // 5, y // 5), hasard.uniform(-.35, .35))
                if any(((x - sx) / rx) ** 2 + ((y - sy) / ry) ** 2 + bruit < 1 for sx, sy, rx, ry in SUIE):
                    k *= .74
                r, g, b = (min(225, lum * k * c) for c in CENDRE)
            d = ((x - FOYER[0]) ** 2 + (y - FOYER[1]) ** 2) ** .5 / PORTEE
            if d < 1 and x > 560:
                f = round((1 - d) * 5) / 5 * a.reflet
                lum = .3 * r + .59 * g + .11 * b
                r, g, b = r + f * lum * 1.1, g + f * lum * .1, b - f * lum * .7
            px[x, y] = tuple(max(0, min(255, round(c))) for c in (r, g, b))
    im.save(a.figure)


if __name__ == '__main__':
    main()
