"""Le vieux Premier Heros, assis : la figure de la graine 202747, l'epee reparee.

    python creature_premier_heros_assis.py <figure brute> <figure retouchee>

L'epee etait sortie sans trace de sa reparation : une cassure traverse la lame, et une agrafe de fer rouille tient les
deux moities. L'ecorce, le tentacule et la corne se ravivent : a 24 couleurs, le vert et le violet se perdaient, et
avec eux deux des cinq lieux. Rien d'autre ne change, et le masque non plus. Tout se pose sur une grille de quatre pixels, celle du
trait de la figure. Essaye et ecarte : dechirer la cape au code, qui y laissait des coups de ciseaux.
"""
import argparse

from PIL import Image, ImageChops, ImageDraw

P, X, Y = 4, 520, 944                                # la case, et le coin de l'agrafe
NOIR, OMBRE, ROUILLE, CLAIR, ECLAT = (16, 11, 10), (46, 26, 20), (84, 44, 26), (122, 66, 34), (178, 124, 78)


# une zone, les teintes qu'on y ravive (sur 255), leur teinte finale, le gain de saturation et de clarte
RAVIVE = [((262, 305, 478, 495), (28, 110), 92, 2.3, 1.25),                                   # l'ecorce de la Foret
          ((300, 500, 455, 705), (195, 250), 200, 1.9, 1.35), ((670, 500, 830, 675), (195, 250), 200, 1.9, 1.35),   # les Abysses
          ((318, 150, 462, 385), (215, 255), 250, 1.7, 1.35), ((698, 150, 782, 285), (215, 255), 250, 1.7, 1.35)]   # les Enfers


def raviver(im):
    for boite, (bas, haut), teinte, gs, gv in RAVIVE:
        z = im.crop(boite)
        h, s, v = z.convert("HSV").split()
        ou = ImageChops.multiply(h.point(lambda k: 255 if bas <= k <= haut else 0), s.point(lambda k: 255 if k > 26 else 0))
        vif = Image.merge("HSV", (h.point(lambda k: teinte), s.point(lambda k: min(158, round(k * gs))),
                                  v.point(lambda k: min(255, round(k * gv))))).convert("RGB")
        im.paste(vif, boite[:2], ou)


def retoucher(im):
    im = im.copy()
    raviver(im)
    g = ImageDraw.Draw(im)

    def case(x0, y0, x1, y1, c):
        g.rectangle([X + x0 * P, Y + y0 * P, X + (x1 + 1) * P - 1, Y + (y1 + 1) * P - 1], fill=c)
    for k, y in enumerate((-4, -5, -3, -2, -3, -5, -6, -4, -3, -2, -3, -4)):    # la cassure, en dents
        case(1 + k, y, 1 + k, y + 1, NOIR)
        case(1 + k, y + 2, 1 + k, y + 2, (150, 152, 158))
    for y0 in (0, 7):                                # deux colliers, joints par deux tiges
        case(-1, y0, 15, y0 + 4, NOIR)
        case(0, y0 + 1, 14, y0 + 3, ROUILLE)
        case(1, y0 + 1, 9, y0 + 1, CLAIR)
        case(0, y0 + 3, 14, y0 + 3, OMBRE)
        case(3, y0 + 2, 3, y0 + 2, ECLAT)
        case(11, y0 + 2, 11, y0 + 2, ECLAT)
    for x in (3, 11):
        case(x - 1, 5, x + 1, 6, NOIR)
        case(x, 4, x, 7, CLAIR)
    return im


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("figure")
    ap.add_argument("sortie")
    a = ap.parse_args()
    retoucher(Image.open(a.figure).convert("RGB")).save(a.sortie)
