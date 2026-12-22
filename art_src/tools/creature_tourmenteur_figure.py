"""La greffe du bras du Tourmenteur, avant le masque et la grille fine (etape 4 du workflow des creatures).

python creature_tourmenteur_figure.py greffe <figure brute.png> <donneuse.png> <masque de la donneuse.png> <greffe.png>
python creature_tourmenteur_figure.py assemble <figure brute.png> <greffe repeinte.png> <figure.png>
python creature_tourmenteur_figure.py sprite <figure.png> <masque.png> <sprite.aseprite> <taille en hauteur> <taille en largeur>

La figure retenue a une main levee ratee. Son bras, sous l'epaule, et le flanc qu'il cachait viennent d'une autre
image du meme tour, dont la main est juste : la peau de la donneuse prend les tons de la figure, clarte par clarte,
son cuir reste tel quel. La greffe se fait ensuite repeindre a 0.45 par comfy_gen.py, pour fondre l'epaule et le
flanc, et assemble n'en garde que le bras : le reste de la figure ne change pas.
sprite met la figure sur la grille fine, puis pose
l'ombre sous les pieds et sous les pointes du fouet, et elargit le canevas pour que le milieu tombe entre les pieds :
le jeu pose un sprite par le milieu de son canevas. Propre a ces deux images.
"""
import math
import subprocess
import sys

from PIL import Image, ImageDraw

from aseprite_io import read_layers
from creature_grille import CREATURE, SHADOW, write

DECALAGE = (45, 45)
ZONE = [(657, 392), (738, 392), (746, 335), (860, 335), (860, 625), (640, 625), (640, 560), (632, 530), (583, 522),
        (583, 476), (628, 466), (648, 440)]

BRAS = [(648, 378), (668, 374), (700, 384), (724, 400), (742, 385), (745, 335), (860, 335), (860, 640), (650, 640),
        (640, 575), (622, 566), (600, 545), (583, 530), (583, 472), (612, 452), (640, 420)]

PIEDS = (384, 692, 1452)   # le bord gauche, le bord droit et la ligne d'appui, dans la figure
POINTES = (77, 245, 1444)


def clarte(p):
    return .3 * p[0] + .59 * p[1] + .11 * p[2]


def est_peau(p):
    return clarte(p) > 58 and p[0] >= p[2] - 6


def rampe(im, boite, garde):
    """Les couleurs de peau d'une zone, de la plus sombre a la plus claire."""
    px = im.load()
    tons = [px[x, y] for x in range(boite[0], boite[2]) for y in range(boite[1], boite[3]) if garde(x, y, px[x, y])]
    return sorted(tons, key=clarte)


def assemble(brute, repeinte, sortie):
    a = Image.open(brute).convert('RGB')
    zone = Image.new('L', a.size)
    ImageDraw.Draw(zone).polygon(BRAS, fill=255)
    a.paste(Image.open(repeinte).convert('RGB'), (0, 0), zone)
    a.save(sortie)


def sprite(figure, masque, sortie, haut, large):
    subprocess.run([sys.executable, 'creature_grille.py', figure, masque, sortie, '--taille-h', haut, '--taille-l', large,
                    '--sans-ombre'], check=True)
    creature = dict(read_layers(sortie, 'tourmenteur_calques'))[CREATURE]
    boite = Image.open(masque).convert('L').point(lambda v: 255 if v > 127 else 0).getbbox()
    vue = creature.getbbox()
    k = (vue[3] - vue[1]) / (boite[3] - boite[1])

    def place(x):
        return (x - boite[0]) * k + vue[0]
    milieu = round(place((PIEDS[0] + PIEDS[1]) / 2))
    demi = max(milieu, creature.width - milieu)
    toile = Image.new('RGBA', (2 * demi, creature.height), (0, 0, 0, 0))
    dx = demi - milieu
    toile.alpha_composite(creature, (dx, 0))
    palette = sorted({c[:3] for _, c in creature.getcolors(1 << 20) if c[3]}, key=clarte)
    ombre = Image.new('RGBA', toile.size, (0, 0, 0, 0))
    px = ombre.load()
    for (g, d, bas), marge, ry in ((PIEDS, 10, 9), (POINTES, 2, 3.5)):
        cx, rx = place((g + d) / 2) + dx, (d - g) / 2 * k + marge
        cy = (bas - boite[1]) * k + vue[1]
        for y in range(ombre.height):
            for x in range(ombre.width):
                e = math.hypot((x + .5 - cx) / rx, (y + .5 - cy) / ry)
                if e < 1:
                    px[x, y] = palette[0] + (155 if e < .7 else 80,)
    nom = sortie.replace('\\', '/').split('/')[-1].removesuffix('.aseprite')
    write(nom + '_grille', [(SHADOW, ombre), (CREATURE, toile)], sortie, (SHADOW, CREATURE), palette)
    Image.alpha_composite(ombre, toile).save(f'.work/{nom}_grille.png')
    print(f'{sortie} : {toile.width} x {toile.height}, le milieu entre les pieds')


def greffe(brute, donneuse, masque, sortie):
    a, b = Image.open(brute).convert('RGB'), Image.open(donneuse).convert('RGB')
    m = Image.open(masque).convert('L').load()
    zone = Image.new('L', a.size)
    ImageDraw.Draw(zone).polygon(ZONE, fill=255)
    z, pa, pb = zone.load(), a.load(), b.load()
    fond = pa[900, 500]
    ra = rampe(a, (460, 390, 620, 460), lambda x, y, p: est_peau(p) and p[1] > p[0] - 14)
    rb = rampe(b, (430, 320, 600, 420), lambda x, y, p: est_peau(p))
    clairs = [clarte(p) for p in rb]
    lisse = [tuple(sum(c[k] for c in ra[max(0, i - 40):i + 41]) // len(ra[max(0, i - 40):i + 41]) for k in range(3))
             for i in range(0, len(ra), 25)]
    table = []
    j = 0
    for lum in range(256):
        while j < len(clairs) - 1 and clairs[j] < lum:
            j += 1
        table.append(lisse[min(len(lisse) - 1, j * len(lisse) // len(clairs))])
    plancher = clairs[0]
    for y in range(a.height):
        for x in range(a.width):
            if not z[x, y]:
                continue
            u, v = x - DECALAGE[0], y - DECALAGE[1]
            if m[u, v] < 128:
                pa[x, y] = fond
                continue
            p = pb[u, v]
            if est_peau(p):
                lum = clarte(p)
                t = table[round(lum)]
                pa[x, y] = tuple(round(c * min(1, lum / plancher)) for c in t)
            elif p[0] - p[2] > 8:  # les ombres de la peau, rouges sur la donneuse
                pa[x, y] = tuple(round(clarte(p) * k + 14) for k in (1.12, 1.0, .98))
            else:
                pa[x, y] = p
    a.save(sortie)


if __name__ == '__main__':
    {'greffe': greffe, 'assemble': assemble, 'sprite': sprite}[sys.argv[1]](*sys.argv[2:])
