"""Les corrections de la figure du Berserker oublie, a genoux (graine 337606).

    python creature_berserker_oublie_genou.py

Lit `berserker_oublie_genou_figure_brute.png` et `berserker_oublie_genou_teinte.png` (rouge : la barbe et les cheveux, vert : la peau,
bleu : le pantalon, isoles par comfy_masque.py --mots), ecrit `berserker_oublie_genou_figure.png` : la petite hache du sol retiree et
le poing refini, la corne cassee, les eclats retires, les couleurs ternies.
"""
import colorsys
import os

from PIL import Image, ImageDraw, ImageFilter

DOSSIER = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sprites", "heros", "berserker", "oublie")
NOM = os.path.join(DOSSIER, "berserker_oublie_genou")
FOND = (143, 143, 142)
ENCRE = (24, 16, 18)
# les eclats de metal et les points clairs poses sur la peau, a reboucher depuis leurs bords
ECLATS = [(208, 544, 252, 598), (262, 598, 290, 622), (168, 602, 188, 624), (400, 648, 428, 670), (252, 774, 274, 800), (654, 612, 676, 634), (302, 700, 314, 714)]
# les zones ou les points blancs isoles s'eteignent
POINTS = [(440, 175, 640, 365), (318, 985, 445, 1115), (700, 730, 900, 1035), (560, 600, 676, 706), (290, 350, 380, 430), (110, 1040, 300, 1215),
          (155, 600, 345, 810), (340, 480, 830, 740)]


def clarte(c):
    return .3 * c[0] + .59 * c[1] + .11 * c[2]


def boucher(im, trous):
    """Les pixels d'un trou prennent, de proche en proche, la moyenne de leurs voisins connus."""
    px, reste = im.load(), set(trous)
    while reste:
        bord = {}
        for x, y in reste:
            v = [px[x + i, y + j] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)) if (x + i, y + j) not in reste]
            if v:
                bord[x, y] = tuple(sum(c) // len(v) for c in zip(*v))
        for p, c in bord.items():
            px[p] = c
        reste -= set(bord)


def main_au_sol(im):
    """La hache fausse disparait ; la paume se ferme dans l'ombre et le pouce se finit."""
    d = ImageDraw.Draw(im)
    z = lambda pts: [(x / 3, 950 + y / 3) for x, y in pts]
    d.polygon(z([(60, 500), (270, 500), (326, 530), (322, 560), (345, 600), (356, 640), (372, 690), (430, 725), (480, 752), (560, 765),
                 (690, 775), (700, 690), (860, 690), (905, 700), (960, 722), (1060, 724), (1180, 792), (1220, 800), (1220, 930), (40, 930)]), fill=FOND)
    d.polygon(z([(693, 600), (712, 550), (745, 528), (785, 560), (800, 640), (850, 700), (800, 735), (690, 745)]), fill=(54, 44, 42))
    d.polygon(z([(688, 740), (800, 740), (860, 712), (862, 722), (805, 752), (688, 768)]), fill=ENCRE)
    d.polygon(z([(788, 560), (893, 560), (888, 640), (868, 700), (840, 716), (812, 700), (798, 650)]), fill=(134, 116, 106))
    d.polygon(z([(800, 560), (870, 560), (862, 630), (842, 668), (822, 640)]), fill=(172, 151, 138))
    d.line(z([(890, 560), (890, 640), (870, 702), (842, 720), (810, 704), (792, 650), (782, 560)]), fill=(62, 50, 46), width=3)


def corne(im):
    """La corne de droite, cassee a mi-hauteur, en esquille."""
    d = ImageDraw.Draw(im)
    casse = [(646, 176), (657, 163), (666, 168), (676, 154), (684, 160), (694, 132), (701, 150), (704, 166), (716, 180)]
    d.polygon([(600, 60), (720, 60)] + casse[::-1] + [(640, 176), (600, 176)], fill=FOND)
    d.polygon(casse[1:-1] + [(700, 176), (686, 178), (672, 178), (662, 176)], fill=(150, 132, 104))
    d.polygon([(680, 164), (686, 163), (694, 142), (698, 158), (694, 172), (682, 174)], fill=(204, 188, 150))
    d.line(casse[1:-1], fill=(52, 32, 28), width=5)


def jours(im):
    """Le fond assombri que le generateur a peint entre les bras et le corps."""
    px = im.load()
    for trace in ([(706, 606), (676, 690), (662, 726), (762, 726), (760, 690), (730, 650)], [(330, 690), (276, 770), (284, 830), (302, 872), (262, 960), (262, 1040), (300, 1110), (322, 900), (346, 760)]):
        zone = Image.new("L", im.size, 0)
        ImageDraw.Draw(zone).polygon(trace, fill=255)
        x0, y0, x1, y1 = zone.getbbox()
        for y in range(y0, y1):
            for x in range(x0, x1):
                c = px[x, y]
                if zone.getpixel((x, y)) and max(c) - min(c) < 9 and clarte(c) > 24:
                    px[x, y] = FOND


def eclats(im):
    px = im.load()
    trous = []
    for x0, y0, x1, y1 in ECLATS:
        cx, cy, rx, ry = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2
        trous += [(x, y) for y in range(y0, y1) for x in range(x0, x1) if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1]
    boucher(im, trous)
    for y in range(486, 628):                        # le cheveu raide qui pend devant la boucle
        a, b = px[460, y], px[473, y]
        for x in range(461, 473):
            r, g, bl = px[x, y]
            if r > g + 45 or clarte(px[x, y]) < 40:
                px[x, y] = a if x < 467 else b
    for y in range(414, 437):                        # la bouche, sans gris ni rouge vif
        for x in range(510, 572):
            r, g, b = px[x, y]
            if y < 431 and (b >= r - 60 or r > g + 100):
                px[x, y] = (44, 24, 26)
    for y in range(684, 724):                        # le trait blanc sous le bras
        for x in range(746, 757):
            px[x, y] = FOND
    flou = im.filter(ImageFilter.MedianFilter(13)).load()
    for x0, y0, x1, y1 in POINTS:
        for y in range(y0, y1):
            for x in range(x0, x1):
                if clarte(px[x, y]) > clarte(flou[x, y]) + 24 and min(px[x, y]) > 90:
                    px[x, y] = flou[x, y]


def ternir(im):
    """Le roux en rouille passee, la peau pale et grise, le pantalon en brun a peine rouge, les clartes gardees."""
    masque = Image.open(NOM + "_teinte.png").convert("RGB").filter(ImageFilter.MaxFilter(5)).load()
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            if px[x, y] == FOND:
                continue
            h, l, s = colorsys.rgb_to_hls(*(v / 255 for v in px[x, y]))
            m = masque[x, y]
            roux = h < .16 or h > .93
            eclat = any(x0 <= x < x1 and y0 <= y < y1 for x0, y0, x1, y1 in ECLATS)
            if roux and not eclat and h < .1 and s > .42 and (m[0] > 127 or (375 < x < 695 and 280 < y < 480)):
                c = colorsys.hls_to_rgb(.033, l * .9, s * .62)
            elif (m[1] > 127 or eclat) and roux:
                c = colorsys.hls_to_rgb(.055, min(1, l * 1.03), s * .55)
            elif m[2] > 127 and (h > .6 or h < .03) and s < .3:
                c = colorsys.hls_to_rgb(.01, l * .95, max(s, .16))
            else:
                continue
            px[x, y] = tuple(round(v * 255) for v in c)


if __name__ == "__main__":
    figure = Image.open(NOM + "_figure_brute.png").convert("RGB")
    for corrige in (corne, eclats, ternir, main_au_sol, jours):
        corrige(figure)
    figure.save(NOM + "_figure.png")
