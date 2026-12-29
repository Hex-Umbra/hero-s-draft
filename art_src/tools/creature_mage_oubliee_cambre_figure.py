"""Les corrections de la figure de la Mage oubliee, cambree (graine 79795, generation libre).

    python creature_mage_oubliee_cambre_figure.py

Lit `mage_oubliee_cambre_figure_brute.png` et `mage_oubliee_cambre_teinte.png` (rouge : la cape, vert : la jupe, bleu : les cheveux,
isoles par comfy_masque.py --mots), et `mage_oubliee_cambre_masque_brut.png` (BiRefNet), ecrit `mage_oubliee_cambre_figure.png` : la tunique et le pantalon refermes sur la peau, le trait
au coin de la bouche retire, le regard blanc detache des joues, et les couleurs du sprite a genoux. Ecrit aussi `mage_oubliee_cambre_masque.png`, sans les
cheveux trop fins pour la grille, qui s'y casseraient en points.
"""
import colorsys
import os

from PIL import Image, ImageDraw, ImageFilter

DOSSIER = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sprites", "heros", "mage", "oublie")
NOM = os.path.join(DOSSIER, "mage_oubliee_cambre")
ENCRE, TOILE, MAILLE, CUIR = (12, 12, 18), (24, 24, 33), (38, 38, 50), (62, 62, 72)
CAPE, JUPE, CHEVEUX, CORSAGE = (.745, .15, .92), (.775, .17, .85), (.04, .26, 1.12), (.03, .24, .95)


def clarte(c):
    return .3 * c[0] + .59 * c[1] + .11 * c[2]


def teinter(c, h, s, gain):
    return tuple(round(v * 255) for v in colorsys.hls_to_rgb(h, min(1, clarte(c) / 255 * gain + .01), s))


def zone(im, *polygones):
    z = Image.new("L", im.size, 0)
    for p in polygones:
        ImageDraw.Draw(z).polygon(p, fill=255)
    return z.load()


def peau(c):
    return c[0] > 58 and c[0] > c[2] + 14


def tunique(im):
    """Le decollete devient la tunique noire, a plis, la suite du col."""
    z, px = zone(im, [(655, 358), (808, 358), (804, 380), (776, 402), (742, 432), (722, 414), (690, 384)]), im.load()
    for y in range(355, 436):
        for x in range(650, 826):
            if z[x, y] and (clarte(px[x, y]) > 110 or px[x, y][0] > px[x, y][2] + 4):
                pli = abs((x - 738) * (1 + (y - 356) / 60) / 20 % 2 - 1)
                px[x, y] = ENCRE if y < 368 or pli < .25 else TOILE if pli < .7 else MAILLE


def pantalon(im):
    """Les deux cuisses nues, sous la jupe : le cuir noir, en plis."""
    px = im.load()
    for x0, y0, x1, y1, pente in ((600, 862, 716, 948, .12), (742, 795, 800, 862, -.5)):
        for y in range(y0, y1):
            for x in range(x0, x1):
                c = px[x, y]
                if peau(c):                           # la jupe, elle, a presque autant de bleu que de rouge
                    pli = (y + (x - x0) * pente) % 22
                    px[x, y] = ENCRE if pli < 5 else CUIR if pli > 17 and clarte(c) > 150 else MAILLE if clarte(c) > 110 else TOILE


def bouche(im):
    """Le trait noir qui tombe du coin de la bouche."""
    px = im.load()
    for y in range(160, 184):
        for x in range(754, 768):
            if clarte(px[x, y]) < 205:
                px[x, y] = px[768, y]


def regard(im):
    """Les lumieres du visage baissent, les orbites se creusent : le blanc des yeux est la seule chose blanche."""
    px = im.load()
    for y in range(78, 240):
        for x in range(676, 796):
            c = px[x, y]
            if c[0] > c[2] + 46 and clarte(c) > 120:
                k = 1 - (clarte(c) - 120) / 135 * .28
                px[x, y] = tuple(round(v * k) for v in c)
    d = ImageDraw.Draw(im)
    for m in (-1, 1):
        f = lambda pts: [(737 + m * a, b) for a, b in pts]
        d.polygon(f([(7, 116), (18, 108), (38, 108), (48, 116), (44, 128), (30, 135), (13, 131)]), fill=(66, 34, 44))
        d.polygon(f([(11, 124), (20, 115), (37, 114), (44, 120), (36, 128), (18, 130)]), fill=(255, 255, 255))


def alleger(masque):
    """Les cheveux de moins de 5 pixels s'effacent, puis ce qui ne tient plus a la figure. Les mains ne changent pas."""
    ouvert = masque.point(lambda v: 255 * (v > 127)).filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(5))
    net = masque.point(lambda v: 255 * (v > 127))
    net.paste(ouvert.crop((232, 0, 1248, 520)), (232, 0))
    ImageDraw.floodfill(net, (736, 600), 128)
    return net.point(lambda v: 255 * (v == 128))


def couleurs(im):
    """Chaque piece garde ses clartes et prend sa teinte ; les galons du col et les runes s'eteignent en gris."""
    masque, creature, px = Image.open(NOM + "_teinte.png").convert("RGB").load(), Image.open(NOM + "_masque_brut.png").convert("L").load(), im.load()
    for y in range(im.height):
        for x in range(im.width):
            c, (cape, jupe, cheveux) = px[x, y], masque[x, y]
            if creature[x, y] < 60:
                continue
            if cheveux > 127 and 640 < x < 830 and y > 185:
                cape = cape if x in range(690, 785) else 255                     # le revers du col, derriere les oreilles
            r, g, b = c
            galon = 185 < y < 365 and 555 < x < 925 and not (y < 250 and 662 < x < 808) and cheveux < 128
            if galon and r > b + (33 if cape > 127 else 4):
                v = round(clarte(c) * .8)
                px[x, y] = (v, v, min(255, v + 6))
            elif cape > 127:
                px[x, y] = teinter(c, *CAPE)
            elif jupe > 127 and b > g:
                px[x, y] = teinter(c, *JUPE)
            elif cheveux > 127 and clarte(c) < 130 and not (r > g + 25 and clarte(c) > 60):
                px[x, y] = teinter(c, *CHEVEUX)
            elif 355 < y < 490 and 605 < x < 870 and b > g + 8 and r > g + 4:
                px[x, y] = teinter(c, *CORSAGE)
            elif 255 < y < 370 and (275 < x < 410 or 1080 < x < 1205) and (max(c) - min(c) > 12):
                v = round(clarte(c) * .95)
                px[x, y] = (v, v, min(255, v + 6))


if __name__ == "__main__":
    figure = Image.open(NOM + "_figure_brute.png").convert("RGB")
    for corrige in (tunique, pantalon, bouche, regard, couleurs):
        corrige(figure)
    figure.save(NOM + "_figure.png")
    alleger(Image.open(NOM + "_masque_brut.png").convert("L")).save(NOM + "_masque.png")
