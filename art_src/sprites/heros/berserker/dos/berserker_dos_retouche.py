"""Etape 4 du Berserker de dos, sur une copie de 564579 a 0.6 : la peinture de guerre rouge sang sur le dos nu,
puis le manche de la grande hache qui passe sur la nuque, devant les cheveux, au lieu de disparaitre sous eux.
Trois traits de doigts de chaque cote, de l'omoplate vers l'echine ; la peinture ne se pose que sur la peau,
et garde son modele (le rouge suit la lumiere de la peau)."""
import math
import random
from PIL import Image, ImageDraw, ImageFilter

SRC = '.work/comfy/berserker_dos_t3_d060_s564579_d0.6.png'
random.seed(7)

im = Image.open(SRC).convert('RGB')
px = im.load()


def skin(c):
    return c[0] > c[2] + 35 and c[0] > 95 and c[1] > 40


def trait(d, x0, y0, x1, y1, w0, w1):
    """Un trait de doigt : large au depart, effile a l'arrivee, le bord un peu irregulier."""
    n = 40
    for i in range(n + 1):
        t = i / n
        x = x0 + (x1 - x0) * t + random.uniform(-1.5, 1.5)
        y = y0 + (y1 - y0) * t + 3 * math.sin(t * 5)
        r = (w0 + (w1 - w0) * t ** 1.4) / 2 + random.uniform(-1, 1)
        d.ellipse([x - r, y - r, x + r, y + r], fill=255)


mask = Image.new('L', im.size, 0)
d = ImageDraw.Draw(mask)
# a gauche de l'echine (x 540), de l'omoplate gauche vers le bas du dos
for k in range(3):
    trait(d, 424 + 28 * k, 436 + 5 * k, 470 + 22 * k, 618 + 3 * k, 20, 5)
# a droite, sous la fourrure de l'epaule, en miroir
for k in range(3):
    trait(d, 640 - 28 * k, 492 + 5 * k, 598 - 22 * k, 646 + 3 * k, 20, 5)
mask = mask.filter(ImageFilter.MaxFilter(3))
m = mask.load()

for y in range(im.height):
    for x in range(im.width):
        if m[x, y] < 128:
            continue
        c = px[x, y]
        if not skin(c):
            continue
        lum = (0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]) / 255
        paint = (40 + 150 * lum, 4 + 14 * lum, 14 + 30 * lum)
        px[x, y] = tuple(round(paint[i]) for i in range(3))

# le manche : une tranche du manche visible a gauche (x 280 a 390, y 338 a 368), recopiee colonne par
# colonne de x 390 a x 672, glissee en biais de son centre a gauche (y 352) a celui de droite (y 344)
src = im.copy()
sp = src.load()
tranche = [[sp[x, y] for y in range(338, 369)] for x in range(280, 390)]
for x in range(390, 673):
    t = (x - 390) / (672 - 390)
    dy = round(-8 * t)
    col = tranche[(x - 390) % len(tranche)]
    for i, c in enumerate(col):
        y = 338 + i + dy
        if 341 <= 338 + i <= 364:
            px[x, y] = c
    # son ombre portee, deux pixels sous lui, sur la peau et les cheveux
    for y in (365 + dy, 366 + dy, 367 + dy):
        c = sp[x, y]
        if not (abs(c[0] - c[2]) < 12 and c[0] > 95):
            px[x, y] = tuple(round(v * 0.62) for v in c)

im.save('.work/berserker_dos_peint.png')
print('.work/berserker_dos_peint.png')
