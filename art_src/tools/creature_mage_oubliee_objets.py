"""Le baton et le chapeau que la Mage oubliee lache, au sol : tires de la figure a genoux, sans generation.

    python creature_mage_oubliee_objets.py
    python creature_grille.py <baton_figure.png> <baton_masque.png> <baton.aseprite> --largeur <affichee> --palette <genou.aseprite> --ombre-pied
    python creature_mage_oubliee_objets.py ombre baton

Et de meme pour le chapeau. Lit `mage_oubliee_genou_figure.png`, son masque et sa teinte (vert : le chapeau). Le baton est decoupe,
la hampe que la main cache est reprise plus bas, puis il est couche : un baton est rond, il se tourne sans s'ecraser. Le chapeau se
pose sur son bord. Ecrit les figures et les masques, et affiche la largeur qui garde l'echelle du sprite a genoux. La derniere
commande remplace l'ombre de la grille, trop epaisse sous un objet bas, par un filet contre lui.
"""
import json
import os
import sys

from PIL import Image, ImageChops, ImageDraw

from aseprite_io import build, work

NOM = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sprites", "heros", "mage", "oublie", "mage_oubliee_")
FOND = (171, 146, 120)
ECHELLE = 300 / 1339                                 # la hauteur du sprite a genoux, sur celle de sa figure
HAMPE, MAIN, REPRISE = (190, 221), (522, 626), 800   # la hampe, ce que la main en cache, ou la reprendre
# le baton, de haut en bas, sans le chapeau, le brassard ni la cape qui le touchent
BATON = [(112, 50, 282, 372), (165, 372, 244, 522), (194, 522, 219, 626), (170, 626, 221, 1240), (221, 940, 246, 1042), (195, 1240, 222, 1312), (188, 1306, 228, 1378)]


def baton(im, masque):
    """Le baton debout, entier, sur un fond transparent."""
    im = im.copy()
    im.paste(im.crop((HAMPE[0], REPRISE, HAMPE[1], REPRISE + MAIN[1] - MAIN[0])), (HAMPE[0], MAIN[0]))
    zone = Image.new("L", im.size, 0)
    for x0, y0, x1, y1 in BATON:
        ImageDraw.Draw(zone).rectangle((x0, y0, x1 - 1, y1 - 1), fill=255)
    im.putalpha(ImageChops.multiply(zone, masque.point(lambda v: 255 * (v > 127))))
    return im


def poser(im, taille, angle):
    """L'objet mis a sa taille puis tourne, sens inverse des aiguilles ; sa figure et son masque."""
    im = im.crop(im.getbbox())
    im = im.resize((round(im.width * taille[0]), round(im.height * taille[1])), Image.LANCZOS).rotate(angle, Image.BICUBIC, expand=True)
    corps = im.getchannel("A").point(lambda v: 255 * (v > 127))
    im, corps = im.crop(corps.getbbox()), corps.crop(corps.getbbox())
    figure, masque = Image.new("RGB", (im.width + 60, im.height + 60), FOND), Image.new("L", (im.width + 60, im.height + 60), 0)
    figure.paste(im.convert("RGB"), (30, 30), corps)
    masque.paste(corps, (30, 30))
    return figure, masque


def ombre(objet):
    """Le calque Ombre du sprite : la silhouette decalee d'un pixel, dense, puis de deux, plus legere."""
    manifeste = work(f"mage_oubliee_{objet}_grille_manifest.json")
    with open(manifeste, encoding="utf-8") as f:
        e = json.load(f)[0]
    dessous, corps = (c["png"] for c in e["layers"])
    c = Image.open(corps).convert("RGBA")
    o = Image.new("RGBA", c.size, (0, 0, 0, 0))
    for pas, force in ((2, 80), (1, 155)):           # les deux tons d'ombre de la grille, deja dans la palette
        o.paste((7, 4, 8, force), (0, 0), ImageChops.offset(c.getchannel("A"), pas, pas).point(lambda v: 255 if v else 0))
    o.save(dessous)
    Image.alpha_composite(o, c).save(e["ref"])
    Image.alpha_composite(o, c).save(work(f"mage_oubliee_{objet}_grille.png"))
    build(manifeste)


if __name__ == "__main__":
    if sys.argv[1:2] == ["ombre"]:
        ombre(sys.argv[2])
        raise SystemExit
    genou = Image.open(NOM + "genou_figure.png").convert("RGBA")
    chapeau = genou.copy()
    chapeau.putalpha(Image.open(NOM + "genou_teinte.png").convert("RGB").getchannel("G").point(lambda v: 255 * (v > 127)))
    debout = baton(genou, Image.open(NOM + "genou_masque.png").convert("L"))
    for objet, im, taille, angle in (("baton", debout, (.85, .95), -101), ("chapeau", chapeau, (1, .94), -9)):
        figure, masque = poser(im, taille, angle)
        figure.save(NOM + objet + "_figure.png")
        masque.save(NOM + objet + "_masque.png")
        print(f"{objet} : --largeur {round((masque.width - 60) * ECHELLE)}")
