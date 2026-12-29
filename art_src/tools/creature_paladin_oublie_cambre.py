"""Le Paladin oublie cambre en l'air par les fils (M170) : l'esquisse, a repeindre.

    python creature_paladin_oublie_cambre.py        (.work/paladin_oublie_cambre_base.png, 1472 x 1680)

La pose est celle du Premier Heros cambre (creature_premier_heros_souleve.py). Les epaulieres et les avant-bras viennent de
la figure a genoux validee ; le heaume vu par-dessous, les mains ouvertes, la cotte, les jambes et la cape sont dessines.
La taille est celle du Paladin debout, 330 pixels a l'echelle de la figure a genoux ; les couleurs sont celles de ce sprite.
L'epee, lachee, n'y est pas : c'est un sprite a part.
"""
import math
import os

from PIL import Image, ImageDraw

import creature_paladin_oublie_genou as genou
import creature_premier_heros_souleve as so

FOND = (217, 200, 163)
CX = 556
ENCRE, ACIER0, ACIER, ACIER2, ACIER3 = (9, 9, 13), (27, 30, 35), (73, 78, 81), (143, 144, 140), (239, 237, 221)
COTTE0, COTTE, COTTE2 = (98, 100, 99), (166, 166, 159), (198, 196, 183)
CAPE0, CAPE, CAPE2 = (14, 12, 17), (38, 42, 47), (64, 71, 76)
CROIX, CUIR = (74, 16, 34), (67, 34, 39)
# une piece de la figure a genoux : son contour, et son pivot
PIECES = dict(
    bras_d=([(285, 345), (330, 314), (385, 326), (432, 372), (452, 432), (420, 464), (388, 458), (390, 492), (376, 524), (272, 532), (260, 470), (273, 400)], (352, 350)),
    bras_g=([(660, 405), (673, 350), (715, 303), (770, 286), (826, 318), (856, 380), (859, 450), (850, 542), (762, 516), (728, 474), (690, 458), (664, 438)], (768, 335)),
    avant_d=([(238, 545), (300, 520), (345, 535), (440, 566), (480, 560), (484, 655), (440, 656), (340, 661), (290, 652), (248, 612)], (292, 590)),
    avant_g=([(610, 570), (650, 565), (720, 545), (790, 521), (862, 550), (864, 590), (842, 640), (780, 661), (720, 652), (624, 660)], (814, 590)),
)


class Figure(so.Figure):
    def __init__(self):
        self.src = Image.open(genou.NOM + ".png").convert("RGBA")
        self.im = Image.new("RGBA", (so.L, so.H), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def piece(self, nom, vers, angle=0.0, k=1.0):
        """Pose la piece, son pivot en `vers`, tournee de `angle` degres (positif vers la droite de l'ecran en bas)."""
        contour, (px, py) = PIECES[nom]
        z = Image.new("L", self.src.size, 0)
        ImageDraw.Draw(z).polygon(contour, fill=255)
        s = self.src.copy()
        s.putalpha(z)
        a = math.radians(angle)
        ca, sa = math.cos(a) / k, math.sin(a) / k
        x, y = vers[0] + so.OX, vers[1] + so.OY
        p = s.convert("RGBa").transform((so.L, so.H), Image.AFFINE, (ca, -sa, px - x * ca + y * sa, sa, ca, py - x * sa - y * ca), Image.BILINEAR).convert("RGBA")
        p.putalpha(p.getchannel("A").point(lambda v: 255 if v > 127 else 0))
        self.im.alpha_composite(p)

    def plaque(self, pts, bord=7):
        """Une plaque d'acier : sombre, eclairee a gauche de son milieu, un reflet."""
        self.forme(pts, ACIER, bord)
        z = Image.new("L", self.im.size, 0)
        ImageDraw.Draw(z).polygon([(a + so.OX, b + so.OY) for a, b in pts], fill=255)
        avant = self.im.copy()
        x = sum(p[0] for p in pts) / len(pts)
        y = sum(p[1] for p in pts) / len(pts)
        for cote, large, ton in ((.42, .62, ACIER0), (-.2, .5, ACIER2), (-.26, .16, ACIER3)):
            l = max(p[0] for p in pts) - min(p[0] for p in pts)
            self.forme([(x + cote * l * .8 + (a - x) * large * .6, y + (b - y) * .74) for a, b in pts], ton, 0)
        self.im.paste(Image.composite(self.im, avant, z))
        self.d.line([(a + so.OX, b + so.OY) for a, b in pts + pts[:1]], fill=ENCRE, width=bord, joint="curve")


def main_ouverte(f, poignet, sens):
    """La main vide, la paume vers le joueur, les doigts ecartes. sens : -1 a gauche de l'ecran, 1 a droite."""
    def p(u, v):                                     # u vers le bout des doigts, v en travers, le pouce en haut
        a = math.radians(32)
        u, v = u * 1.22, v * 1.22
        return poignet[0] + sens * (u * math.cos(a) + v * math.sin(a)), poignet[1] + u * math.sin(a) - v * math.cos(a)
    for v0, ouvre, long in ((-32, -26, 62), (-13, -9, 78), (8, 6, 82), (28, 20, 70)):
        o, (x, y) = math.radians(ouvre), (62, v0)
        ux, uy = math.cos(o), math.sin(o)
        for k in range(3):
            a, b, l = long * k / 3, long * (k + 1) / 3, 12 - k * 1.5
            f.forme([p(x + ux * a - uy * l, y + uy * a + ux * l), p(x + ux * b - uy * l, y + uy * b + ux * l), p(x + ux * b + uy * l, y + uy * b - ux * l), p(x + ux * a + uy * l, y + uy * a - ux * l)], (ACIER2, ACIER, ACIER2)[k], 5)
    f.forme([p(18, 30), p(44, 62), p(76, 84), p(88, 70), p(66, 44), p(50, 22)], ACIER2, 5)
    f.forme([p(-6, -30), p(30, -44), p(66, -44), p(76, 0), p(68, 40), p(30, 40), p(-6, 28)], ACIER0, 6)
    f.forme([p(18, -28), p(56, -30), p(60, 22), p(22, 24)], ACIER, 0)


def bras(f, cote, epaule, haut, bas):
    """Un bras : l'angle du haut et celui de l'avant-bras, depuis la verticale."""
    g = cote == "g"
    coude = so.bout(epaule, haut, 205)
    poignet = so.bout(coude, bas, 178)
    f.membre(so.bout(epaule, haut, 90), coude, 52, 46, ACIER0, ACIER)
    main_ouverte(f, poignet, 1 if g else -1)
    f.piece("avant_" + cote, coude, bas + (90 if g else -90))
    f.piece("bras_" + cote, epaule, haut + (-5 if g else 5), 1.04)


def jambe(f, hanche, genou, cheville, pied):
    """La cuisse, la jambiere, le soleret pointe vers le bas, puis la genouillere."""
    f.membre(hanche, genou, 80, 62, ACIER0, ACIER)
    (a, b), (c, d) = genou, cheville
    f.plaque([(a - 58, b + 20), (a + 58, b + 20), (a + 62, b + 90), (c + 38, d), (c - 38, d), (a - 62, b + 90)])
    f.traits([[((a + c) / 2 - 4, b + 60), (c - 2, d - 10)]], ENCRE, 4)
    for k in range(3):                               # le soleret, en ecailles, vu de dessus
        y, l = d - 6 + k * 34, 46 - k * 5
        f.plaque([(c - l, y), (c + l, y), (c + l * .86, y + 42), (c + pied, y + (58 if k == 2 else 52)), (c - l * .86, y + 42)], 6)
    f.plaque([(a + 70 * math.cos(math.tau * k / 16), b + 72 * math.sin(math.tau * k / 16)) for k in range(16)])
    f.traits([[(a - 62, b + 34), (a, b + 54), (a + 62, b + 34)], [(a - 58, b - 34), (a, b - 50), (a + 58, b - 34)]], ENCRE, 5)


def cape(f):
    """La cape, longue, soufflee vers l'exterieur et plus haut d'un cote que de l'autre."""
    droite = list(reversed(so.dechire(640, 1240, 1330, 7, 150, 3)))
    gauche = list(reversed(so.dechire(-125, 480, 1400, 7, 150, 6)))
    bord = [(430, 330), (690, 330), (900, 470), (1060, 640), (1170, 860), (1225, 1100)] + droite + [(560, 1180)] + gauche + [(-115, 1150), (-70, 880), (50, 640), (220, 470)]
    f.forme(bord, CAPE)
    for m in (-1, 1):
        for (x0, y0), (x1, y1), (x2, y2), l, ton in (((210, 480), (330, 860), (440, 1310), 40, CAPE2), ((200, 560), (250, 900), (290, 1310), 46, CAPE0),
                                                     ((250, 520), (430, 820), (590, 1290), 34, CAPE2), ((240, 520), (380, 860), (520, 1310), 22, CAPE0), ((130, 700), (160, 980), (180, 1290), 26, CAPE2)):
            f.forme([(CX + m * a, b) for a, b in ((x0, y0), (x1 + l * .6, y1), (x2 + l * .5, y2 - 90), (x2 + 8, y2 + 10), (x2 - l * .7, y2 - 100), (x1 - l * .4, y1))], ton, 0)


def cotte(f):
    """La cotte, longue jusqu'aux genoux : la poitrine poussee vers le joueur, le ventre tire et dans l'ombre, le bas qui flotte."""
    bas = [(446, 790), (666, 790), (742, 980), (792, 1190)] + list(reversed(so.dechire(312, 800, 1215, 9, 120, 12))) + [(318, 1190), (370, 980)]
    f.forme(bas, COTTE)
    for pts, ton in (([(476, 820), (522, 820), (484, 1020), (452, 1225), (372, 1215), (420, 1010)], COTTE2), ([(540, 820), (584, 820), (612, 1020), (620, 1240), (528, 1240), (536, 1020)], COTTE0),
                     ([(606, 820), (640, 820), (700, 1020), (736, 1215), (676, 1225), (650, 1020)], COTTE2), ([(450, 820), (466, 820), (400, 1010), (352, 1200), (326, 1190), (380, 980)], COTTE0),
                     ([(652, 820), (664, 820), (738, 985), (786, 1190), (756, 1205), (712, 1010)], COTTE0)):
        f.forme(pts, ton, 0)
    f.forme([(384, 408), (470, 384), (642, 384), (728, 408), (748, 510), (724, 620), (664, 806), (448, 806), (388, 620), (364, 510)], COTTE)
    f.forme([(412, 430), (500, 404), (612, 404), (700, 430), (716, 520), (690, 610), (610, 662), (502, 662), (422, 610), (396, 520)], COTTE2, 0)
    f.forme([(430, 672), (502, 700), (610, 700), (682, 672), (650, 806), (462, 806)], COTTE0, 0)             # le ventre, sous la poitrine
    f.forme([(520, 700), (592, 700), (584, 800), (528, 800)], COTTE, 0)
    for m in (-1, 1):                                # la toile tiree des hanches vers les aisselles
        f.forme([(CX + m * a, b) for a, b in ((186, 520), (164, 620), (106, 800), (84, 800), (124, 660), (160, 590))], COTTE0, 0)
        f.traits([[(CX + m * a, b) for a, b in p] for p in ([(166, 566), (112, 650), (74, 790)], [(150, 640), (100, 716), (54, 800)], [(150, 470), (128, 540)])], COTTE0, 7)
    x, y, r, c = CX, 572, 108, 24                    # la croix pattee, bombee par la poitrine
    for ux, uy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        f.forme([(x + ux * a - uy * b, y + uy * a + ux * b) for a, b in ((0, c), (.45 * r, c), (r, 54), (r, -54), (.45 * r, -c), (0, -c))], CROIX, 0)
    f.forme([(436, 784), (556, 798), (676, 784), (680, 828), (556, 844), (432, 828)], CUIR)
    f.plaque([(526, 782), (586, 782), (586, 856), (526, 856)], 6)


def heaume(f):
    """Le heaume renverse, vu par-dessous : la gorge offerte, le menton leve, la fente et sa lumiere blanche tout en haut."""
    f.forme([(452, 350), (660, 350), (708, 404), (640, 436), (556, 448), (472, 436), (404, 404)], CAPE)     # le col de la cape
    f.traits([[(430, 404), (500, 428), (556, 434), (612, 428), (682, 404)]], CAPE0, 8)
    f.forme([(476, 300), (502, 262), (610, 262), (636, 300), (622, 336), (556, 356), (490, 336)], ENCRE)      # le dessous du heaume, ouvert
    f.forme([(504, 300), (608, 300), (622, 410), (556, 430), (490, 410)], ACIER0)                              # la gorge, tendue
    for k in range(4):
        y, l = 326 + 26 * k, 50 + 4 * k
        f.traits([[(CX - l, y - 8), (CX, y + 10), (CX + l, y - 8)]], ACIER2 if k % 2 else ENCRE, 5)
    # la face, en raccourci : le menton est la pointe du milieu, plus haute que les joues
    f.forme([(470, 306), (466, 222), (484, 186), (520, 168), (592, 168), (628, 186), (646, 222), (642, 306), (604, 292), (556, 262), (508, 292)], ACIER)
    for m in (-1, 1):
        f.forme([(CX + m * a, b) for a, b in ((5, 214), (84, 240), (82, 298), (48, 284), (5, 256))], ACIER2 if m < 0 else ACIER0, 0)
        f.forme([(CX + m * a, b) for a, b in ((8, 176), (72, 196), (82, 226), (8, 200))], ENCRE, 0)
        f.forme([(CX + m * a, b) for a, b in ((14, 182), (68, 200), (74, 216), (14, 195))], so.tr.BLANC, 0)
        f.traits([[(CX + m * a, b) for a, b in q] for q in ([(0, 208), (86, 236)], [(4, 256), (48, 286), (82, 300)])], ACIER3, 7)
        f.traits([[(CX + m * (20 + 14 * k), 226 + 5 * k), (CX + m * (19 + 13 * k), 250 + 8 * k)] for k in range(4)], ENCRE, 5)
    f.traits([[(CX, 170), (CX, 262)]], ACIER3, 8)


def cambre():
    f = Figure()
    cape(f)
    jambe(f, (626, 960), (658, 1262), (626, 1500), -8)
    jambe(f, (486, 960), (454, 1312), (482, 1582), 8)
    cotte(f)
    bras(f, "d", (352, 430), -46, -62)
    bras(f, "g", (760, 430), 46, 62)
    heaume(f)
    return f.im


if __name__ == "__main__":
    g = Image.new("RGBA", (so.L, so.H), FOND + (255,))
    im = cambre()
    g.alpha_composite(im)
    print(im.getbbox())
    g.crop((0, 220, 1472, 220 + 1680)).convert("RGB").save(os.path.join(".work", "paladin_oublie_cambre_base.png"))
