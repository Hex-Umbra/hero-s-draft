"""La figure du Paladin oublie cambre : le corps de la graine 773301 a 0.8, la tete renversee de la 168948 a 0.65.

    python creature_paladin_oublie_cambre_figure.py

Les deux images partent de la meme esquisse : la tete tombe dans l'axe, a deux pixels pres. Lit
`paladin_oublie_cambre_figure_brute.png` et `paladin_oublie_cambre_figure_brute_tete.png`, ecrit `paladin_oublie_cambre_figure.png` : le heaume droit retire, la tete et le devant de son col poses,
les miettes au bas de la cape effacees.
"""
import os

from PIL import Image, ImageChops, ImageDraw, ImageFilter

DOSSIER = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sprites", "heros", "paladin", "oublie")
NOM = os.path.join(DOSSIER, "paladin_oublie_cambre_figure")
DECALAGE = (-2, 0)                                   # la tete, ramenee dans l'axe du corps
ENCRE, CAPUCHE = (12, 12, 16), (30, 31, 36)


def p(x, y):
    """Un point releve sur l'agrandissement des tetes, trois fois, depuis (580, 30)."""
    return 580 + x / 3, 30 + y / 3


def polygone(taille, pts):
    m = Image.new("L", taille, 0)
    ImageDraw.Draw(m).polygon([p(*q) for q in pts], fill=255)
    return m


def sans_heaume(im):
    """Le heaume droit retire : le fond au-dessus de la capuche, l'interieur de la capuche derriere le cou."""
    fond = im.crop((400, 30, 610, 240))
    im.paste(fond, (630, 30), polygone(im.size, [(150, 0), (740, 0), (740, 616), (150, 616)]).crop((630, 30, 840, 240)))
    d = ImageDraw.Draw(im)
    d.polygon([p(*q) for q in [(180, 612), (718, 612), (720, 700), (446, 940), (190, 700)]], fill=CAPUCHE)
    d.line([p(196, 620), p(700, 620)], fill=ENCRE, width=3)


def tete(im):
    """La tete renversee et le devant du col : le decoupage sans le fond, sans les points blancs, au gris du corps."""
    src = im.copy()
    px, ref = src.load(), im.load()
    for y in range(40, 362):
        for x in range(590, 880):
            bas = y > 230                            # sous le heaume, les rivets blancs prennent la couleur de leur tour
            if bas and min(ref[x, y]) > 80 or not bas and min(ref[x, y]) > 150:
                tour = [ref[x + dx, y + dy] for dx in range(-5, 6) for dy in range(-5, 6) if max(abs(dx), abs(dy)) == 5]
                if not any(min(c) > (80 if bas else 130) for c in tour):
                    px[x, y] = sorted(tour, key=sum)[len(tour) // 2]
            r, g, b = px[x, y]
            if min(r, g, b) > 215 and y < 140:       # les yeux, d'un blanc pur
                px[x, y] = (255, 255, 255)
            elif r > g + 8 and max(r, g, b) < 95:    # le fond violet de la gorge et le contour rouge, en noir
                px[x, y] = ENCRE
            elif y > 236 and max(r, g, b) < 110:     # le col, du gris neutre de la cape
                v = (r + g + b) // 3
                px[x, y] = (v + 1, v + 2, v + 6)
            else:                                    # l'acier, moins bleu
                px[x, y] = (min(255, int(r * 1.03)), g, int(b * .97))
    contour = ImageChops.lighter(polygone(im.size, [(160, 90), (750, 90), (750, 480), (690, 612), (206, 612), (160, 480)]),
                                 polygone(im.size, [(206, 612), (690, 612), (730, 660), (860, 690), (800, 800), (700, 900), (600, 962), (446, 986),
                                                    (300, 962), (200, 900), (100, 800), (40, 690), (180, 660)]))
    plein = im.copy()                                # le fond, atteint depuis les bords
    for depart in ((420, 60), (1050, 60)):
        ImageDraw.floodfill(plein, depart, (255, 0, 255), thresh=60)
    fond = Image.new("L", im.size)
    fond.putdata([255 if c == (255, 0, 255) else 0 for c in plein.get_flattened_data()])
    return src, ImageChops.subtract(contour, fond.filter(ImageFilter.MaxFilter(3)))


def miettes(im):
    """Le bas de la cape : tout ce qui est plus fin que l'etoffe, ou detache d'elle, redevient du fond."""
    px, fond = im.load(), im.getpixel((736, 1400))
    plein = Image.new("L", im.size)
    plein.putdata([255 if max(abs(a - b) for a, b in zip(c, fond)) > 45 else 0 for c in im.get_flattened_data()])
    etoffe = plein.filter(ImageFilter.MinFilter(9))
    ImageDraw.floodfill(etoffe, (150, 1000), 128)    # la seule etoffe d'un tenant avec la cape
    ImageDraw.floodfill(etoffe, (1300, 1000), 128)
    e = etoffe.point(lambda v: 255 if v == 128 else 0).filter(ImageFilter.MaxFilter(11)).load()
    for x0, y0, x1, y1 in ((30, 1290, 552, 1500), (915, 1246, 1440, 1450), (1010, 1190, 1440, 1246)):
        for y in range(y0, y1):
            for x in range(x0, x1):
                if not e[x, y]:
                    px[x, y] = fond


if __name__ == "__main__":
    figure = Image.open(NOM + "_brute.png").convert("RGB")
    sans_heaume(figure)
    image, masque = tete(Image.open(NOM + "_brute_tete.png").convert("RGB"))
    figure.paste(ImageChops.offset(image, *DECALAGE), (0, 0), ImageChops.offset(masque, *DECALAGE))
    miettes(figure)
    figure.save(NOM + ".png")
