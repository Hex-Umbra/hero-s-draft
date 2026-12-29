"""Les corrections de la figure de la Mage oubliee, a genoux (graine 457090).

    python creature_mage_oubliee_genou.py

Lit `mage_oubliee_genou_figure_brute.png` et `mage_oubliee_genou_teinte.png` (rouge : la cape, vert : le chapeau, bleu : le pan
de jupe, isoles par comfy_masque.py --mots), ecrit `mage_oubliee_genou_figure.png` : le col ferme, les fils sous le chapeau et la
boucle d'oreille retires, les runes eteintes, le violet passe rendu a la cape, au chapeau et a la jupe.
"""
import colorsys
import os

from PIL import Image, ImageDraw

DOSSIER = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sprites", "heros", "mage", "oublie")
NOM = os.path.join(DOSSIER, "mage_oubliee_genou")
ENCRE, TOILE, MAILLE = (12, 12, 18), (24, 24, 33), (38, 38, 50)
# la teinte et la saturation donnees a chaque piece : le violet passe tire vers le gris
TEINTES = ((.745, .15), (.735, .15), (.775, .22))


def col(im):
    """La peau du decollete devient une tunique noire, a plis, la suite du col qui monte au cou."""
    zone = Image.new("L", im.size, 0)
    ImageDraw.Draw(zone).polygon([(419, 662), (436, 650), (470, 646), (500, 666), (506, 676), (472, 696), (449, 720), (434, 706)], fill=255)
    z, px = zone.load(), im.load()
    for y in range(640, 724):
        for x in range(408, 516):
            r, g, b = px[x, y]
            if z[x, y] and r > 58 and r > b + 12:
                pli = abs((x - 462) * (1 + (y - 646) / 60) / 14 % 2 - 1)       # les plis partent de la boucle
                px[x, y] = ENCRE if y < 656 or pli < .25 else TOILE if pli < .7 else MAILLE


def fils(im, fond):
    """Les fils sous le bord du chapeau, sur le fond puis sur la joue, et la boucle d'oreille."""
    d, px = ImageDraw.Draw(im), im.load()
    for boite in ((280, 463, 291, 492), (305, 473, 322, 500), (668, 376, 678, 402)):
        for y in range(boite[1], boite[3]):
            for x in range(boite[0], boite[2]):
                px[x, y] = fond
    for y in range(424, 468):                        # les meches seches entre le chapeau et la cape
        for x in range(589, 616):
            if y > 424 + (616 - x) * .16 and y < 466:
                px[x, y] = fond
    for y in range(476, 528):                        # la joue
        for x in range(513, 520):
            if sum(px[511, y]) > 150:
                px[x, y] = px[511, y]
    for y in range(466, 545):                        # la boucle
        for x in range(546, 560):
            if min(px[x, y]) > 70:
                px[x, y] = (58, 38, 30) if x % 4 < 2 else (30, 20, 22)


def runes(im):
    """Le sarcelle des brassards et du col, en gris terne."""
    px = im.load()
    for y in range(500, 1160):
        for x in range(225, 700):
            r, g, b = px[x, y]
            if g > r + 8 and b > r + 6:
                v = int(.3 * r + .5 * g + .2 * b)
                px[x, y] = (v, v, min(255, v + 5))


def violet(im):
    """Chaque piece garde ses clartes et prend sa teinte."""
    masque = Image.open(NOM + "_teinte.png").convert("RGB").load()
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            for part, (h, s) in zip(masque[x, y], TEINTES):
                r, g, b = px[x, y]
                if part < 128 or (max(r, g, b) > 100 and max(r, g, b) - min(r, g, b) < 26 and part == masque[x, y][1]):
                    continue                          # l'argent du chapeau reste gris
                l = (.3 * r + .59 * g + .11 * b) / 255
                c = colorsys.hls_to_rgb(h, min(1, l * 1.06 + .01), s)
                px[x, y] = tuple(round(v * 255) for v in c)


if __name__ == "__main__":
    figure = Image.open(NOM + "_figure_brute.png").convert("RGB")
    fils(figure, figure.getpixel((640, 440)))
    for corrige in (col, runes, violet):
        corrige(figure)
    figure.save(NOM + "_figure.png")
