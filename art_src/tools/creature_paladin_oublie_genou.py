"""Les corrections de la figure du Paladin oublie, a genoux (graine 259774).

    python creature_paladin_oublie_genou.py

Lit `paladin_oublie_genou_figure_brute.png`, ecrit `paladin_oublie_genou_figure.png` : le pommeau retire de devant la croix,
la seconde epee et son cordon retires de la hanche, la fente du heaume noircie, la garde sans or, la lame enfoncee dans le sol,
l'ombre peinte effacee.
"""
import os

from PIL import Image, ImageDraw

DOSSIER = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sprites", "heros", "paladin", "oublie")
NOM = os.path.join(DOSSIER, "paladin_oublie_genou_figure")
AXE = 553                                            # le milieu de la croix
NOIR = (9, 9, 13)
COTTE, PLI = (38, 44, 50), (47, 55, 61)              # la cotte a l'ombre, sur la hanche
SOL = 1230                                           # la rangee ou la lame entre dans le sol


def hanche(x, y):
    """Un point releve sur l'agrandissement de la hanche, trois fois, depuis (560, 640)."""
    return 560 + x / 3, 640 + y / 3


def heaume(x, y):
    """Un point releve sur l'agrandissement du heaume, quatre fois, depuis (450, 120)."""
    return 450 + x / 4, 120 + y / 4


def croix(im):
    """Le pommeau et le haut de la poignee : la moitie droite de la croix et de la cotte, en miroir."""
    src, px = im.copy().load(), im.load()
    rouge = src[590, 535]
    for y in range(432, 547):
        for x in range(509, 564) if y < 494 else range(524, 549):
            if y < 494 and ((x - 536.5) / 27) ** 2 + ((y - 464) / 34) ** 2 > 1:
                continue
            if x < 544:
                px[x, y] = src[2 * AXE - x, y]
            elif y >= 476:
                px[x, y] = rouge
            else:
                px[x, y] = src[566, y]


def seconde_epee(im):
    """L'epee de la hanche : la cotte, le bout de ceinture et l'ombre de la cape reprennent sa place."""
    d = ImageDraw.Draw(im)
    poly = lambda pts, c: d.polygon([hanche(*p) for p in pts], fill=c)
    poly([(436, 40), (640, 60), (640, 230), (800, 200), (800, 480), (730, 740), (640, 700), (545, 600), (440, 385), (424, 200)], NOIR)
    poly([(310, 68), (436, 60), (424, 200), (440, 385), (520, 545), (470, 520), (395, 525), (388, 330), (310, 240)], COTTE)
    poly([(330, 75), (395, 65), (372, 215), (318, 225)], PLI)
    poly([(395, 345), (432, 390), (500, 520), (440, 500), (395, 420)], PLI)
    ceinture = im.getpixel((int(hanche(230, 0)[0]), int(hanche(0, 312)[1])))
    sombre = tuple(int(v * .62) for v in ceinture)
    poly([(335, 236), (426, 200), (436, 292), (335, 334)], NOIR)
    poly([(335, 246), (425, 212), (433, 280), (335, 322)], ceinture)
    poly([(335, 292), (430, 254), (433, 280), (335, 322)], sombre)
    poly([(392, 226), (425, 212), (433, 280), (396, 295)], sombre)
    src, px = im.copy().load(), im.load()
    trace = [(700, 720), (735, 790), (790, 890), (860, 985), (930, 1065), (1040, 1130), (1130, 1190), (1210, 1262)]
    for (x0, y0), (x1, y1) in zip(trace, trace[1:]):
        for k in range(x0, x1):
            x, y = hanche(k, y0 + (y1 - y0) * (k - x0) / (x1 - x0))
            for e in range(-14, 15):
                px[int(x), int(y) + e] = src[int(x), int(y) + e - 32]


def fente(im):
    """La fente du heaume : deux traits noirs sous la visiere."""
    d = ImageDraw.Draw(im)
    for pts in ([(160, 425), (270, 505), (386, 570), (386, 622), (260, 560), (172, 478)],
                [(434, 570), (550, 505), (660, 425), (648, 478), (560, 560), (434, 622)]):
        d.polygon([heaume(*p) for p in pts], fill=NOIR)


def acier(im):
    """La garde : l'or et l'orange deviennent de l'acier."""
    px = im.load()
    for y in range(680, 706):
        for x in range(494, 580):
            r, g, b = px[x, y]
            if r > b + 25 and r > 110:
                v = int(.3 * r + .59 * g + .11 * b)
                px[x, y] = (v, v, min(255, v + 4))


def lame(im):
    """La lame coupee au sol ; sa pointe et son ombre rendues au fond."""
    px, fond = im.load(), im.getpixel((540, 1300))
    for y in range(SOL, 1285):
        for x in range(505, 660):
            px[x, y] = fond


def ombre(im):
    """L'ombre peinte au sol, d'un gris chaud que rien d'autre ne porte si bas, rendue au fond."""
    px, fond = im.load(), im.getpixel((540, 1300))
    for y in range(1196, 1290):
        for x in range(im.width):
            r, _, b = px[x, y]
            if r >= b + 6 and 80 < r < 150 and r < b + 40:
                px[x, y] = fond


if __name__ == "__main__":
    figure = Image.open(NOM + "_brute.png").convert("RGB")
    for corrige in (croix, seconde_epee, fente, acier, lame, ombre):
        corrige(figure)
    figure.save(NOM + ".png")
