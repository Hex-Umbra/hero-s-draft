"""L'epee que le Paladin oublie lache, couchee au sol : tiree de la figure a genoux, sans generation.

    python creature_paladin_oublie_epee.py
    python creature_grille.py <epee_figure.png> <epee_masque.png> <epee.aseprite> --largeur 170 --palette <genou.aseprite> --ombre-pied
    python creature_paladin_oublie_epee.py ombre

Lit `paladin_oublie_genou_figure_brute.png`, qui garde la pointe et le pommeau. La lame, la garde et le pommeau en sont decoupes ;
la poignee, cachee par les mains, est dessinee. L'epee est ensuite couchee : tournee, puis ecrasee comme le sol. Ecrit
`paladin_oublie_epee_figure.png` et `paladin_oublie_epee_masque.png`, puis `.work/paladin_oublie_epee_droite.png`, pour controle.
La derniere commande remplace l'ombre de la grille, trop epaisse sous un objet plat, par un filet contre la lame.
"""
import json
import math
import os
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from aseprite_io import build, work

DOSSIER = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sprites", "heros", "paladin", "oublie")
NOM = os.path.join(DOSSIER, "paladin_oublie_")
FOND, ENCRE = (217, 200, 163), (9, 9, 13)
CUIR0, CUIR, CUIR2 = (31, 14, 20), (67, 34, 39), (107, 62, 65)
AXE = 536                                            # le milieu de l'epee dans la figure
ANGLE, SOL = 20, .42                                 # la pointe vers la droite et vers le joueur ; l'ecrasement du sol
CONTOUR = 5                                          # un pixel du sprite

LAME = [(505, 706), (566, 706), (562, 930), (557, 1160), (555, 1197), (546, 1237), (541, 1257), (536, 1272), (531, 1267), (522, 1232), (517, 1200), (512, 1160), (507, 930)]


def garde(x, y):
    return 425 + (x - 740) / 4, 650 + y / 4


GARDE = [garde(*q) for q in [(1180, 158), (1520, 166), (1535, 152), (1562, 155), (1566, 178), (1603, 225), (1590, 255), (1562, 292), (1545, 290), (1535, 262), (1490, 222),
                             (1420, 202), (1340, 202), (1262, 232), (1284, 292), (1184, 470), (1092, 292), (1110, 228), (1030, 202), (920, 208), (870, 242), (828, 290), (810, 294),
                             (775, 260), (764, 222), (795, 186), (796, 158), (830, 156), (850, 176), (930, 160)]]
POMMEAU = [(480 + x / 6, 410 + y / 6) for x, y in [(340, 172), (380, 200), (440, 245), (470, 310), (468, 390), (440, 450), (395, 488), (390, 530), (292, 530), (285, 488),
                                                  (240, 450), (205, 390), (205, 310), (240, 245), (300, 200)]]


def droite():
    """L'epee debout, entiere, sur un fond transparent."""
    src = Image.open(NOM + "genou_figure_brute.png").convert("RGBA")
    px = src.load()
    for y in range(676, 740):                        # l'or de la garde : de l'acier
        for x in range(425, 650):
            r, g, b, a = px[x, y]
            if r > b + 25:
                v = int(.3 * r + .59 * g + .11 * b)
                px[x, y] = (v, v, min(255, v + 4), a)
    im = Image.new("RGBA", src.size, (0, 0, 0, 0))

    def decoupe(pts):
        m = Image.new("L", src.size, 0)
        ImageDraw.Draw(m).polygon(pts, fill=255)
        im.paste(src, (0, 0), m)
    decoupe(LAME)
    d = ImageDraw.Draw(im)
    haut, bas = 494, 694
    d.polygon([(AXE - 11, haut), (AXE + 12, haut), (AXE + 16, bas), (AXE - 15, bas)], fill=CUIR)
    d.polygon([(AXE + 4, haut), (AXE + 12, haut), (AXE + 16, bas), (AXE + 6, bas)], fill=CUIR0)
    d.polygon([(AXE - 7, haut), (AXE - 3, haut), (AXE - 4, bas), (AXE - 10, bas)], fill=CUIR2)
    for y in range(haut + 14, bas, 22):              # les tours de cuir
        d.line([(AXE - 11, y + 5), (AXE + 11, y - 5)], fill=ENCRE, width=5)
    decoupe(GARDE)
    decoupe(POMMEAU)
    return im


def couchee(im):
    """A plat sur le sol : la rotation, puis l'ecrasement, puis le contour d'encre."""
    a = math.radians(90 - ANGLE)                     # la lame, debout, pointe vers le bas
    c, s = math.cos(a), math.sin(a)
    L, H = 1080, 420
    cx, cy = AXE, (435 + 1272) / 2                   # le milieu de l'epee, au milieu de la toile
    # de la toile vers la figure : on defait l'ecrasement, puis la rotation
    m = (c, -s / SOL, cx - c * L / 2 + s / SOL * H / 2, s, c / SOL, cy - s * L / 2 - c / SOL * H / 2)
    p = im.convert("RGBa").transform((L, H), Image.AFFINE, m, Image.BICUBIC).convert("RGBA")
    corps = p.getchannel("A").point(lambda v: 255 if v > 127 else 0)
    p.putalpha(255)
    masque = corps.filter(ImageFilter.MaxFilter(CONTOUR * 2 - 1))
    sortie = Image.new("RGB", (L, H), FOND)
    sortie.paste(ENCRE, (0, 0), masque)
    sortie.paste(p.convert("RGB"), (0, 0), corps)
    return sortie, masque


def ombre():
    """Le calque Ombre du sprite : la silhouette decalee d'un pixel, dense, puis de deux, plus legere."""
    manifeste = work("paladin_oublie_epee_grille_manifest.json")
    with open(manifeste, encoding="utf-8") as f:
        e = json.load(f)[0]
    dessous, corps = (c["png"] for c in e["layers"])
    c = Image.open(corps).convert("RGBA")
    o = Image.new("RGBA", c.size, (0, 0, 0, 0))
    for pas, force in ((2, 80), (1, 155)):           # les deux tons d'ombre de la grille, deja dans la palette
        o.paste((7, 4, 8, force), (0, 0), ImageChops.offset(c.getchannel("A"), pas, pas).point(lambda v: 255 if v else 0))
    o.save(dessous)
    Image.alpha_composite(o, c).save(e["ref"])
    Image.alpha_composite(o, c).save(work("paladin_oublie_epee_grille.png"))
    build(manifeste)


if __name__ == "__main__":
    if sys.argv[1:] == ["ombre"]:
        ombre()
        raise SystemExit
    epee = droite()
    g = Image.new("RGB", epee.size, FOND)
    g.paste(epee, (0, 0), epee)
    g.crop((400, 410, 670, 1290)).save(os.path.join(".work", "paladin_oublie_epee_droite.png"))
    figure, masque = couchee(epee)
    print("la figure :", masque.getbbox(), "sur", figure.size)
    figure.save(NOM + "epee_figure.png")
    masque.save(NOM + "epee_masque.png")
