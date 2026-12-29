"""La Mage oubliee cambree en l'air par les fils (M170) : l'esquisse, a repeindre.

    python creature_mage_oubliee_cambre.py        (.work/mage_oubliee_cambre_base.png, 1472 x 1680)

Les jambes, le corsage, les ceintures, le pan de jupe et les brassards viennent de la figure de la Mage debout, a la meme
echelle : 330 pixels de sprite pour elle comme pour son esquisse. La tete renversee, les cheveux, les mains ouvertes, la tunique
et la cape sont dessines, aux couleurs du sprite a genoux. Le chapeau et le baton, tombes, n'y sont pas : ce sont des sprites a part.
"""
import colorsys
import math
import os
import random

from PIL import Image, ImageDraw

DEBOUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sprites", "heros", "mage", "mage_figure.png")
L, H, CX, K = 1472, 1680, 736, 1.1                   # la toile, son milieu, l'echelle de la figure debout
FOND, ENCRE = (217, 200, 163), (12, 11, 16)
CAPE0, CAPE1, CAPE2, CAPE3 = (24, 20, 29), (52, 45, 61), (80, 70, 93), (112, 100, 128)
NOIR0, NOIR1, NOIR2 = (17, 17, 23), (33, 34, 43), (62, 64, 76)
PEAU0, PEAU1, PEAU2, PEAU3 = (84, 52, 52), (134, 92, 80), (182, 140, 116), (212, 178, 152)
POIL0, POIL1, POIL2 = (26, 17, 20), (52, 34, 32), (88, 60, 48)
ARGENT0, ARGENT1, ARGENT2 = (52, 53, 60), (120, 122, 130), (206, 208, 212)


def haut(*pts):
    """Des points releves sur l'agrandissement du buste, deux fois, depuis (300, 280)."""
    return [(300 + x / 2, 280 + y / 2) for x, y in pts]


def bas(*pts):
    """De meme pour les jambes, depuis (290, 760)."""
    return [(290 + x / 2, 760 + y / 2) for x, y in pts]


PIECES = dict(                                       # le contour dans la figure debout, et le pivot
    buste=(haut((300, 300), (225, 335), (188, 380), (186, 440), (215, 495), (238, 505), (240, 610), (180, 720), (125, 830), (140, 880), (150, 985), (220, 960), (320, 950), (530, 1040), (525, 905), (600, 855), (635, 840), (600, 730), (545, 700), (540, 640), (600, 520), (615, 440), (600, 400), (480, 320), (440, 310)), (490, 400)),
    jambe=(bas((495, 105), (610, 130), (660, 190), (700, 288), (742, 310), (755, 480), (770, 575), (795, 640), (830, 760), (848, 900), (850, 1000), (860, 1160), (880, 1185), (760, 1190), (700, 1030), (650, 920), (620, 820), (585, 680), (570, 570), (510, 430), (495, 310)), (600, 830)),
    pan=(bas((200, 30), (485, 60), (490, 600), (520, 900), (490, 1000), (490, 1150), (440, 1255), (370, 1000), (262, 905), (240, 550), (215, 250)), (460, 780)),
    manche=(haut((640, 450), (730, 490), (800, 560), (850, 600), (860, 665), (780, 690), (700, 790), (680, 690), (650, 570)), (712, 612)),
    brassard=(haut((700, 780), (720, 710), (800, 660), (868, 690), (872, 800), (876, 930), (884, 1050), (790, 1020), (765, 905), (735, 800)), (694, 622)),
)


def terne(p, teinte=.75, sature=.16):
    """Les violets vifs et les runes de la Mage, passes, ou d'une autre teinte : celle du sprite a genoux."""
    r, g, b = p
    h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
    if .62 < h < .9 and s > .12:
        s, l = (.05, min(l, .3)) if l > .33 and s > .4 else (sature, min(1, l * 1.25 + .02))
        return tuple(round(v * 255) for v in colorsys.hls_to_rgb(teinte, l, s))
    return p


class Esquisse:
    def __init__(self):
        self.src = Image.open(DEBOUT).convert("RGB")
        self.im = Image.new("RGBA", (L, H), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def piece(self, nom, vers, angle=0.0, kx=1.0, ky=1.0, miroir=False):
        """Pose la piece, son pivot en `vers`, tournee de `angle` degres (positif : le bas part vers la droite de l'ecran)."""
        contour, (px, py) = PIECES[nom]
        z = Image.new("L", self.src.size, 0)
        ImageDraw.Draw(z).polygon(contour, fill=255)
        s = self.src.copy().convert("RGBA")
        s.putalpha(z)
        a, m = math.radians(angle), -1 if miroir else 1
        ca, sa, kx, ky, (x, y) = math.cos(a), math.sin(a), kx * K, ky * K, vers
        t = (ca / kx * m, -sa / kx * m, px + (-x * ca + y * sa) / kx * m, sa / ky, ca / ky, py + (-x * sa - y * ca) / ky)
        p = s.transform((L, H), Image.AFFINE, t, Image.NEAREST)
        q = p.load()
        x0, y0, x1, y1 = p.getbbox()
        for v in range(y0, y1):
            for u in range(x0, x1):
                if q[u, v][3]:
                    cuir = nom == "buste" and v < vers[1] + 142 * ky
                    q[u, v] = terne(q[u, v][:3], *(.01, .24) if cuir else (.66, .07) if nom == "brassard" else ()) + (255,)
        self.im.alpha_composite(p)

    def forme(self, pts, ton, bord=6):
        self.d.polygon(pts, fill=ton)
        if bord:
            self.d.line(pts + pts[:2], fill=ENCRE, width=bord, joint="curve")

    def trait(self, pts, ton, l=5):
        self.d.line(pts, fill=ton, width=l, joint="curve")

    def fuseau(self, pts, l0, l1, ton, bord=0):
        """Un ruban le long de `pts`, large de l0 puis l1."""
        g, r, n = [], [], len(pts) - 1
        for k, (x, y) in enumerate(pts):
            (a, b), (c, e) = pts[max(0, k - 1)], pts[min(n, k + 1)]
            u = math.hypot(c - a, e - b) or 1
            l = (l0 + (l1 - l0) * k / n) / 2
            g.append((x - (e - b) / u * l, y + (c - a) / u * l))
            r.append((x + (e - b) / u * l, y - (c - a) / u * l))
        self.forme(g + r[::-1], ton, bord)


def courbe(*p, n=14):
    """Une courbe de Bezier par ses points de controle."""
    out = []
    for k in range(n + 1):
        q, t = list(p), k / n
        while len(q) > 1:
            q = [(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t) for a, b in zip(q, q[1:])]
        out.append(q[0])
    return out


def sym(pts, m):
    return [(CX + m * x, y) for x, y in pts]


def lambeaux(x0, y0, x1, y1, n, long, graine):
    """Un bord de cape dechire, d'un point a l'autre : des langues de longueurs et de largeurs inegales."""
    h, pts = random.Random(graine), [(x0, y0)]
    for k in range(n):
        a, b, m = k / n, (k + 1) / n, (k + h.uniform(.3, .7)) / n
        creux = h.uniform(-60, 12) if k < n - 1 else 0
        pts += [(x0 + (x1 - x0) * m + h.uniform(-16, 16), y0 + (y1 - y0) * m + long * h.uniform(.3, 1)), (x0 + (x1 - x0) * b, y0 + (y1 - y0) * b + creux)]
    return pts


def cape(f):
    droite = lambeaux(1385, 1090, 800, 1390, 9, 190, 5)
    gauche = lambeaux(672, 1400, 74, 1180, 9, 190, 11)
    bord = courbe((800, 300), (1010, 300), (1180, 470), (1330, 640), (1410, 860), (1385, 1090)) + droite + gauche + courbe((74, 1180), (60, 900), (150, 660), (290, 470), (470, 300), (672, 300))
    f.forme(bord, CAPE1, 7)
    for m in (-1, 1):
        for x, y, ton, l in ((590, 1130, CAPE2, 44), (520, 1200, CAPE0, 50), (440, 1230, CAPE2, 52), (370, 1270, CAPE0, 40), (300, 1290, CAPE2, 40), (230, 1320, CAPE0, 60), (555, 1160, CAPE3, 12), (415, 1240, CAPE3, 14), (285, 1290, CAPE3, 10)):
            axe = [(CX + m * a, b) for a, b in courbe((130 + x * .12, 380), (x * .62 + 60, 620), (x + 10, 860), (x, y))]
            f.fuseau(axe[:12], 6, l, ton)
            f.fuseau(axe[11:] + [(axe[-1][0], y + 50)], l, 3, ton)
    f.forme(sym([(-120, 440), (120, 440), (165, 760), (185, 1100), (120, 1330), (0, 1380), (-120, 1330), (-185, 1100), (-165, 760)], 1), CAPE0, 0)       # l'ombre derriere elle


def main(f, poignet, sens):
    """La main nue, la paume vers le joueur, les doigts ecartes."""
    def p(u, v):
        a = math.radians(26)
        return poignet[0] + sens * (u * math.cos(a) + v * math.sin(a)), poignet[1] + u * math.sin(a) - v * math.cos(a)
    for v0, ouvre, long in ((-25, -28, 50), (-10, -9, 66), (6, 5, 70), (21, 19, 62)):
        o = math.radians(ouvre)
        ux, uy = math.cos(o), math.sin(o)
        doigt = [(50 + ux * long * t, v0 + uy * long * t + 5 * math.sin(math.pi * t)) for t in (0, .35, .7, 1)]
        f.fuseau([p(*q) for q in doigt], 21, 12, PEAU2, 5)
        f.fuseau([p(q[0], q[1] + 3) for q in doigt], 7, 4, PEAU3)
    f.fuseau([p(14, 24), p(38, 48), p(66, 62)], 24, 13, PEAU2, 5)
    f.forme([p(-8, -20), p(24, -32), p(54, -33), p(62, 0), p(56, 30), p(24, 32), p(-8, 20)], PEAU2, 5)
    f.forme([p(8, -20), p(44, -24), p(48, 0), p(20, 4)], PEAU1, 0)
    f.forme([p(12, 8), p(46, 10), p(44, 24), p(18, 24)], PEAU3, 0)


def bras(f, m):
    """Le bras ecarte, un peu plus bas que l'epaule ; m : -1 a gauche de l'ecran, 1 a droite."""
    epaule, coude = (CX + m * 150, 352), (CX + m * 345, 468)
    f.fuseau([epaule, ((epaule[0] + coude[0]) / 2, 402), coude], 96, 72, NOIR1, 6)
    f.fuseau([(epaule[0], epaule[1] - 16), ((epaule[0] + coude[0]) / 2, 382), (coude[0], coude[1] - 14)], 26, 18, NOIR2)
    for t in (.45, .62, .8):
        x, y = epaule[0] + (coude[0] - epaule[0]) * t, epaule[1] + (coude[1] - epaule[1]) * t + 6
        f.trait([(x + m * 24, y - 42), (x + m * 6, y), (x - m * 16, y + 38)], ENCRE, 6)
    poignet = (CX + m * 520, 556)
    main(f, poignet, m)
    f.piece("brassard", coude, 52 * m, 1.06, 1.06, m < 0)
    f.piece("manche", (coude[0] - m * 4, coude[1] - 4), 22 * m, 1.0, 1.0, m < 0)


def botte(f, x, y, m):
    """Le pied qui pend, vu de dessus : la tige, le cou-de-pied et la pointe vers le bas."""
    f.forme([(x - 40, y - 24), (x + 40, y - 24), (x + 46, y + 60), (x + 42, y + 130), (x + 20 - m * 4, y + 196), (x - m * 8, y + 212), (x - 24 - m * 4, y + 192), (x - 44, y + 126), (x - 46, y + 60)], NOIR1)
    f.forme([(x - 28, y + 10), (x - 6, y + 10), (x - 8, y + 150), (x - 20, y + 170), (x - 32, y + 110)], NOIR2, 0)
    f.forme([(x + 20, y + 10), (x + 36, y + 10), (x + 38, y + 110), (x + 16, y + 180)], NOIR0, 0)
    for k, l in ((0, 42), (22, 44), (84, 45), (138, 38)):
        f.trait([(x - l, y + k - 6), (x, y + k + 10), (x + l, y + k - 6)], ARGENT0 if k == 22 else ENCRE, 7)
    f.trait([(x - 20, y + 60), (x - 18, y + 84)], ARGENT2, 6)


def jambes(f):
    f.forme(sym([(-104, 690), (104, 690), (122, 800), (112, 900), (-112, 900), (-122, 800)], 1), NOIR0)
    for m, x, y, angle in ((1, 60, 744, 11), (-1, 60, 812, 9)):
        botte(f, CX + m * (x + (32 if m > 0 else 16)), y + 580, m)
        f.piece("jambe", (CX + m * x, y), -angle * m, 1.0, 1.0, m < 0)
    f.piece("pan", (CX - 34, 712), 3)


def torse(f):
    f.forme(sym([(-150, 318), (-60, 285), (60, 285), (150, 318), (146, 390), (122, 460), (112, 540), (-112, 540), (-122, 460), (-146, 390)], 1), NOIR1)         # la tunique, sous le corsage
    f.piece("buste", (CX + 2, 372))
    f.forme(sym([(-100, 330), (100, 330), (92, 392), (40, 424), (2, 462), (-36, 424), (-88, 392)], 1), NOIR0, 0)                    # plus de decollete
    for x in range(-60, 61, 20):
        f.trait([(CX + x * .5, 330), (CX + x, 384 + (60 - abs(x)) * .9)], NOIR2, 4)


def mante(f):
    """Le haut de la cape, tendu d'une epaule a l'autre, et sa boucle."""
    for m in (-1, 1):
        f.forme(sym([(10, 318), (60, 278), (120, 280), (190, 316), (252, 384), (226, 420), (150, 398), (80, 366), (20, 350)], m), CAPE2)
        f.forme(sym([(40, 322), (110, 306), (180, 340), (226, 392), (150, 372), (70, 344)], m), CAPE3 if m < 0 else CAPE1, 0)
        f.trait(sym(courbe((22, 334), (100, 330), (170, 360), (232, 408)), m), CAPE0, 6)
        f.trait(sym(courbe((30, 322), (110, 296), (170, 320), (240, 384)), m), CAPE0, 5)


def col(f):
    """Le haut col de la cape, ouvert derriere la nuque."""
    for m in (-1, 1):
        f.forme(sym([(20, 320), (52, 262), (84, 214), (156, 196), (132, 250), (104, 300), (52, 330)], m), CAPE2)
        f.forme(sym([(30, 306), (60, 256), (88, 226), (128, 212), (104, 256), (76, 300)], m), CAPE0, 0)


def cheveux(f):
    """La chevelure pend derriere la tete renversee, et le souffle l'ecarte des deux cotes."""
    f.forme(sym([(-58, 74), (-36, 56), (0, 50), (36, 56), (58, 74), (74, 130), (66, 210), (-66, 210), (-74, 130)], 1), POIL0)
    for m, decale in ((-1, 0), (1, 14)):
        for y0, x1, y1, l in ((70, 196, 66, 26), (84, 262, 104, 36), (104, 224, 150, 38), (122, 300, 186, 42), (142, 236, 226, 40), (158, 270, 286, 36), (172, 176, 300, 34)):
            x1, y1 = x1 - decale * 2, y1 + decale
            c = courbe((CX + m * 40, y0), (CX + m * 92, y0 - 26), (CX + m * x1 * .6, y1 + 26), (CX + m * x1 * .84, y1 - 24), (CX + m * x1, y1 + 10))
            f.fuseau(c, l, 3, POIL1, 4)
            f.fuseau(c[1:-3], l * .28, 3, POIL2)
            f.trait([(x, y + l * .2) for x, y in c[2:-3]], POIL0, 4)


def tete(f):
    """La tete renversee, vue par-dessous : la gorge couverte, le dessous de la machoire, le visage en raccourci, les yeux blancs."""
    f.forme(sym([(-37, 200), (37, 200), (50, 322), (0, 340), (-50, 322)], 1), NOIR1)                         # le col noir, jusqu'a la machoire
    for k in range(5):
        y, l = 236 + k * 19, 38 + k * 2.4
        f.trait([(CX - l, y - 5), (CX, y + 9), (CX + l, y - 5)], NOIR0 if k % 2 else NOIR2, 5)
    f.forme(sym([(-54, 124), (54, 124), (53, 168), (40, 204), (18, 226), (-18, 226), (-40, 204), (-53, 168)], 1), PEAU1)       # le dessous de la machoire
    f.forme(sym([(-36, 190), (0, 178), (36, 190), (20, 222), (-20, 222)], 1), PEAU0, 0)
    f.forme(sym([(-54, 130), (-53, 92), (-42, 70), (-20, 60), (20, 60), (42, 70), (53, 92), (54, 130), (46, 154), (22, 170), (0, 174), (-22, 170), (-46, 154)], 1), PEAU2, 5)
    f.forme(sym([(20, 166), (42, 150), (50, 128), (49, 98), (40, 96), (34, 124), (26, 146)], 1), PEAU1, 0)
    f.forme(sym([(-20, 166), (0, 170), (18, 164), (14, 152), (-18, 152)], 1), PEAU3, 0)                      # le menton, leve
    f.forme(sym([(-46, 116), (-28, 110), (-26, 126), (-40, 138)], 1), PEAU3, 0)
    f.forme(sym([(-23, 140), (0, 130), (23, 140), (12, 149), (-12, 149)], 1), (92, 66, 100), 0)              # les levres, entrouvertes
    f.forme(sym([(-15, 140), (0, 136), (15, 140), (0, 145)], 1), (30, 18, 28), 0)
    f.forme(sym([(-14, 118), (-6, 98), (6, 98), (14, 118), (0, 125)], 1), PEAU3, 0)                          # le nez, par-dessous
    for m in (-1, 1):
        f.forme(sym([(3, 119), (11, 114), (10, 121)], m), PEAU0, 0)
        f.forme(sym([(9, 92), (22, 77), (42, 80), (47, 92), (28, 101)], m), PEAU0, 0)
        f.forme(sym([(12, 91), (24, 81), (43, 88), (28, 97)], m), (255, 255, 255), 0)
        f.trait(sym([(12, 76), (26, 69), (46, 76)], m), POIL0, 5)


def boucle(f):
    f.d.ellipse((CX - 34, 312, CX + 34, 380), fill=ARGENT0, outline=ENCRE, width=6)
    f.d.ellipse((CX - 26, 320, CX + 26, 372), outline=ARGENT2, width=7)
    f.trait([(CX, 330), (CX, 362)], ARGENT1, 5)
    f.trait([(CX - 12, 348), (CX + 12, 340)], ARGENT1, 5)


def cambree():
    f = Esquisse()
    for passe in (cape, jambes, col, torse, lambda f: bras(f, -1), lambda f: bras(f, 1), mante, cheveux, tete, boucle):
        passe(f)
    return f.im


if __name__ == "__main__":
    im = cambree()
    print(im.getbbox())
    g = Image.new("RGBA", (L, H), FOND + (255,))
    g.alpha_composite(im)
    g.convert("RGB").save(os.path.join(".work", "mage_oubliee_cambre_base.png"))
