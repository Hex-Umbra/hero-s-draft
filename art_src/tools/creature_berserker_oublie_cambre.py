"""Le Berserker oublie cambre en l'air par les fils (M170) : l'esquisse, a repeindre.

    python creature_berserker_oublie_cambre.py        (.work/berserker_oublie_cambre_base.png, 1600 x 1680)

La fourrure, les brassards, la ceinture et le pan de cuir viennent de sa figure a genoux ; le pantalon et ses revers, de la figure du
Berserker debout ; tout est a l'echelle de 330 pixels de sprite, sa taille debout. La tete renversee sous le casque a la corne
cassee, le torse, les bras, les mains ouvertes et les bottes qui pendent sont dessines, aux couleurs du sprite a genoux.
"""
import math
import os

from PIL import Image, ImageDraw

SPRITES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sprites", "heros", "berserker")
L, H, CX = 1600, 1680, 800
FOND, ENCRE = (143, 143, 142), (22, 16, 18)
PEAU0, PEAU1, PEAU2, PEAU3 = (74, 60, 56), (116, 98, 90), (158, 138, 126), (188, 168, 154)
ROUX0, ROUX1, ROUX2 = (58, 24, 24), (104, 50, 40), (150, 78, 56)
FER0, FER1, FER2, FER3 = (30, 31, 34), (56, 58, 61), (96, 98, 100), (176, 178, 178)
CORNE0, CORNE1, CORNE2 = (70, 52, 42), (120, 106, 84), (188, 172, 134)
CUIR0, CUIR1, CUIR2 = (38, 26, 24), (76, 54, 42), (118, 88, 64)
NOIR0, NOIR1 = (28, 28, 32), (50, 51, 56)

PIECES = dict(                                       # la figure, le contour, le pivot, l'echelle
    fourrure=("genou", [(636, 292), (680, 284), (745, 318), (830, 390), (866, 480), (860, 520), (800, 480), (720, 520), (660, 500), (655, 430), (690, 380), (640, 330)], (650, 340), 1.0),
    brassard=("genou", [(92, 806), (300, 806), (306, 880), (270, 960), (266, 1050), (118, 1050), (112, 960), (92, 850)], (196, 822), 1.0),
    ceinture=("genou", [(334, 716), (480, 745), (560, 756), (550, 872), (500, 850), (490, 838), (338, 822)], (548, 815), .92),
    pan=("genou", [(424, 922), (470, 890), (506, 846), (550, 872), (600, 848), (648, 800), (652, 1110), (640, 1130), (610, 1160), (590, 1184), (552, 1150), (490, 1125), (462, 1100), (450, 1000)], (548, 850), 1.08),
    jambe=("debout", [(655, 860), (690, 850), (700, 910), (725, 1000), (760, 1050), (750, 1140), (735, 1190), (750, 1230), (725, 1262), (735, 1290), (550, 1290), (508, 1225), (530, 1190), (498, 1160), (495, 1120), (560, 1108), (650, 1045), (655, 1000)], (610, 860), 1.14),
)


def terne(p):
    """Les bruns pourpres du pantalon debout, passes a ceux du sprite a genoux."""
    g = (p[0] + p[1] + p[2]) / 3
    return tuple(round(g * .45 + v * .55 * t) for v, t in zip(p, (1.0, .98, .84)))


class Esquisse:
    def __init__(self):
        self.src = {"genou": Image.open(os.path.join(SPRITES, "oublie", "berserker_oublie_genou_figure.png")).convert("RGB"),
                    "debout": Image.open(os.path.join(SPRITES, "berserker_figure.png")).convert("RGB")}
        self.im = Image.new("RGBA", (L, H), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def piece(self, nom, vers, angle=0.0, miroir=False, ky=1.0):
        """Pose la piece, son pivot en `vers`, tournee de `angle` degres (positif : le bas part vers la droite de l'ecran)."""
        source, contour, (px, py), k = PIECES[nom]
        s = self.src[source]
        z = Image.new("L", s.size, 0)
        ImageDraw.Draw(z).polygon(contour, fill=255)
        s = s.convert("RGBA")
        s.putalpha(z)
        a, m = math.radians(angle), -1 if miroir else 1
        ca, sa, (x, y) = math.cos(a), math.sin(a), vers
        t = (ca / k * m, -sa / k * m, px + (-x * ca + y * sa) / k * m, sa / k / ky, ca / k / ky, py + (-x * sa - y * ca) / k / ky)
        p = s.transform((L, H), Image.AFFINE, t, Image.NEAREST)
        q = p.load()
        x0, y0, x1, y1 = p.getbbox()
        for v in range(y0, y1):
            for u in range(x0, x1):
                c = q[u, v]
                if not c[3]:
                    continue
                gris = max(c[:3]) - min(c[:3]) < 7
                if (source == "genou" and gris and 136 < c[0] < 150) or (source == "debout" and gris and 80 < c[0] < 98 and nom == "jambe"):
                    q[u, v] = (0, 0, 0, 0)            # le fond pris dans le contour
                elif source == "debout":
                    q[u, v] = terne(c[:3]) + (255,)
        self.im.alpha_composite(p)

    def forme(self, pts, ton, bord=6):
        self.d.polygon(pts, fill=ton)
        if bord:
            self.d.line(pts + pts[:2], fill=ENCRE, width=bord, joint="curve")

    def trait(self, pts, ton, l=5):
        self.d.line(pts, fill=ton, width=l, joint="curve")

    def fuseau(self, pts, largeurs, ton, bord=0):
        """Un ruban le long de `pts` ; ses largeurs se repartissent d'un bout a l'autre."""
        g, r, n = [], [], len(pts) - 1
        for k, (x, y) in enumerate(pts):
            (a, b), (c, e) = pts[max(0, k - 1)], pts[min(n, k + 1)]
            u = math.hypot(c - a, e - b) or 1
            t = k / n * (len(largeurs) - 1)
            i = min(int(t), len(largeurs) - 2)
            l = (largeurs[i] + (largeurs[i + 1] - largeurs[i]) * (t - i)) / 2
            g.append((x - (e - b) / u * l, y + (c - a) / u * l))
            r.append((x + (e - b) / u * l, y - (c - a) / u * l))
        self.forme(g + r[::-1], ton, bord)


def courbe(*p, n=16):
    """Une courbe de Bezier par ses points de controle."""
    out = []
    for k in range(n + 1):
        q, t = list(p), k / n
        while len(q) > 1:
            q = [(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t) for a, b in zip(q, q[1:])]
        out.append(q[0])
    return out


def sym(pts, m=1):
    return [(CX + m * x, y) for x, y in pts]


def botte(f, x, y, m):
    """Le pied qui pend, vu de dessus, la pointe vers le bas."""
    f.forme([(x - 62, y - 20), (x + 62, y - 20), (x + 60, y + 70), (x + 66, y + 150), (x + 40 - m * 6, y + 226), (x - m * 10, y + 246), (x - 40 - m * 6, y + 224), (x - 66, y + 150), (x - 60, y + 70)], CUIR1, 7)
    f.forme([(x - 46, y), (x - 8, y), (x - 10, y + 170), (x - 28, y + 214), (x - 52, y + 146)], CUIR2, 0)
    f.forme([(x + 30, y), (x + 54, y), (x + 56, y + 150), (x + 26, y + 220)], CUIR0, 0)
    for k, l in ((14, 60), (52, 60), (96, 62), (140, 64)):
        f.trait([(x - l, y + k + m * 8), (x, y + k + 16), (x + l, y + k - m * 8)], CUIR0, 15)
        f.trait([(x - l + 6, y + k - 4 + m * 8), (x, y + k + 11), (x + l - 20, y + k - 4 - m * 8)], (134, 92, 66), 5)
    f.d.rectangle((x - 18, y + 50, x + 14, y + 80), fill=FER1, outline=ENCRE, width=4)
    f.d.rectangle((x - 10, y + 58, x + 4, y + 70), fill=FER3)


def jambes(f):
    for m, bas in ((-1, 1200), (1, 1160)):            # l'interieur des cuisses, derriere le pan
        f.forme(sym([(0, 760), (150, 760), (170, 900), (190, 1040), (170, bas), (40, bas), (14, 1010), (0, 960)], m), (48, 33, 32), 0)
        f.forme(sym([(96, 800), (150, 800), (150, bas - 80), (110, bas - 60)], m), (70, 52, 49), 0)
    for m, y, angle in ((-1, 800, 2), (1, 764, 4)):
        botte(f, CX + m * 116 + m * angle * 6, y + 540, m)
        f.piece("jambe", (CX + m * 92, y), angle * m, m < 0, 1.12)


def torse(f):
    """La poitrine en avant, les cotes ouvertes, le ventre etire et dans l'ombre."""
    f.forme(sym([(-236, 372), (-120, 318), (120, 318), (236, 372), (222, 490), (184, 580), (164, 670), (168, 770), (-168, 770), (-164, 670), (-184, 580), (-222, 490)]), PEAU1, 7)
    f.forme(sym([(-96, 590), (0, 560), (96, 590), (104, 680), (96, 760), (-96, 760), (-104, 680)]), PEAU2, 0)
    for m in (-1, 1):
        f.forme(sym([(8, 372), (110, 344), (206, 384), (212, 452), (164, 512), (84, 526), (10, 494)], m), PEAU2, 0)
        f.forme(sym([(30, 384), (112, 362), (182, 396), (170, 446), (90, 470), (28, 446)], m), PEAU3, 0)
        f.trait(sym(courbe((210, 456), (170, 540), (70, 546), (8, 500)), m), PEAU0, 8)
        for k in range(4):                            # les cotes, creusees
            y = 556 + k * 32
            f.trait(sym(courbe((186 - k * 9, y), (140, y + 34), (100 - k * 4, y + 14 + k * 6)), m), PEAU0, 7)
            f.trait(sym(courbe((182 - k * 9, y + 12), (140, y + 44), (106 - k * 4, y + 26 + k * 6)), m), PEAU3 if m < 0 else PEAU2, 5)
        for k, y in enumerate((596, 644, 692)):       # le ventre
            f.forme(sym([(6, y), (62 - k * 4, y - 6), (66 - k * 4, y + 32), (8, y + 40)], m), PEAU3 if k == 0 and m < 0 else PEAU2, 0)
            f.trait(sym([(6, y + 41), (64 - k * 4, y + 35), (70 - k * 4, y + 10)], m), PEAU0, 5)
        f.d.ellipse((CX + m * 140 - 9, 462, CX + m * 140 + 9, 476), fill=PEAU0)
    f.trait(sym([(0, 380), (0, 760)]), PEAU0, 6)
    for a, b in (((-150, 400), (-96, 452)), ((66, 398), (120, 430)), ((40, 640), (92, 612))):        # les cicatrices refermees
        f.trait(sym([a, b]), PEAU0, 7)
        f.trait(sym([(a[0] + 3, a[1] - 4), (b[0] + 3, b[1] - 4)]), (206, 178, 166), 4)
    axe = sym([(-196, 352), (-60, 500), (70, 610), (170, 692)])
    f.fuseau(axe, (54, 50), NOIR0, 6)
    f.trait([(x - 12, y + 16) for x, y in axe], NOIR1, 6)
    x, y = CX - 92, 464
    f.forme([(x - 38, y + 6), (x + 6, y - 38), (x + 42, y - 4), (x - 4, y + 42)], FER2, 6)
    f.forme([(x - 18, y + 4), (x + 4, y - 18), (x + 22, y), (x, y + 22)], NOIR0, 4)


def main(f, poignet, sens):
    """La grosse main ouverte, la paume vers le joueur, les doigts ecartes."""
    def p(u, v):
        a = math.radians(30)
        return poignet[0] + sens * (u * math.cos(a) + v * math.sin(a)), poignet[1] + u * math.sin(a) - v * math.cos(a)
    for v0, ouvre, long in ((-36, -30, 62), (-14, -9, 80), (10, 7, 84), (32, 24, 72)):
        o = math.radians(ouvre)
        doigt = [(62 + math.cos(o) * long * t, v0 + math.sin(o) * long * t + 7 * math.sin(math.pi * t)) for t in (0, .35, .7, 1)]
        f.fuseau([p(*q) for q in doigt], (33, 21), PEAU2, 6)
        f.fuseau([p(q[0], q[1] + 5) for q in doigt], (11, 7), PEAU3)
    f.fuseau([p(12, 36), p(44, 68), p(82, 84)], (40, 22), PEAU2, 6)
    f.forme([p(-14, -34), p(28, -48), p(70, -48), p(80, 0), p(72, 44), p(28, 48), p(-14, 34)], PEAU2, 6)
    f.forme([p(8, -30), p(56, -36), p(62, 0), p(24, 8)], PEAU1, 0)
    f.forme([p(14, 14), p(60, 14), p(58, 36), p(22, 38)], PEAU3, 0)


def bras(f, m):
    """Le bras ecarte et tire en arriere, un peu plus bas que l'epaule ; m : -1 a gauche de l'ecran."""
    epaule, coude, poignet = (CX + m * 220, 410), (CX + m * 414, 494), (CX + m * 604, 604)
    axe = [epaule, ((epaule[0] + coude[0]) / 2, 456), coude, ((coude[0] + poignet[0]) / 2, 566), poignet]
    f.fuseau(axe, (150, 160, 118, 122, 84), PEAU1, 7)
    f.fuseau([(x, y - 22) for x, y in axe[:3]], (62, 78, 40), PEAU2)
    f.fuseau([(x + m * 4, y - 36) for x, y in axe[:3]], (24, 34, 14), PEAU3)
    f.trait([(x - m * 6, y + 26) for x, y in axe[:3]], PEAU0, 7)
    main(f, (poignet[0] + m * 22, poignet[1] + 14), m)
    f.piece("brassard", (coude[0] + m * 14, coude[1] + 6), 57 * m, m > 0)


def corne(f, m):
    """Les cornes partent derriere la tete ; celle de droite est cassee."""
    axe = sym(courbe((80, 128), (190, 168), (236, 84), (150, 62), (172, 14), n=20), m)
    if m > 0:
        axe = axe[:9]
    f.fuseau(axe, (66, 62, 44, 24, 5) if m < 0 else (66, 62, 50), CORNE1, 7)
    f.fuseau([(x - 6, y - 8) for x, y in axe[2:-3 if m < 0 else None]], (20, 22, 16, 5) if m < 0 else (20, 22, 18), CORNE2)
    f.fuseau([(x + 8, y + 16) for x, y in axe[2:7]], (14, 12, 8), CORNE0)
    if m > 0:
        x, y = axe[-1]
        f.forme([(x - 30, y + 12), (x - 18, y - 12), (x - 8, y - 2), (x + 4, y - 20), (x + 10, y - 4), (x + 26, y - 44), (x + 30, y + 4), (x + 4, y + 18)], CORNE2, 6)


def cheveux(f):
    """La chevelure tombe derriere la tete, et le souffle l'ecarte."""
    for m, d in ((-1, 0), (1, 12)):
        for y0, x1, y1, l in ((150, 262, 196, 34), (176, 214, 236, 36), (200, 306, 262, 40), (222, 236, 300, 36)):
            c = courbe((CX + m * 60, y0), (CX + m * 128, y0 - 22), (CX + m * x1 * .7, y1 + 30 - d), (CX + m * (x1 - d), y1 - 24 + d))
            f.fuseau(c, (l, l * .8, 4), ROUX0, 4)
            f.fuseau(c[2:-3], (l * .4, 4), ROUX1)


def tete(f):
    """La tete renversee, vue par-dessous : le bord du casque au loin, le visage en raccourci, la barbe dressee, la gorge ouverte."""
    f.forme(sym([(-78, 210), (78, 210), (104, 350), (0, 392), (-104, 350)]), PEAU1, 7)                         # la gorge
    for m in (-1, 1):
        f.forme(sym([(6, 300), (30, 262), (64, 330), (14, 384)], m), PEAU2, 0)
        f.trait(sym([(66, 230), (50, 310), (12, 382)], m), PEAU0, 8)
        corne(f, m)
    f.forme(sym([(-94, 160), (-96, 108), (-76, 72), (-34, 54), (34, 54), (76, 72), (96, 108), (94, 160)]), FER1, 7)           # le casque : son bord seul
    f.fuseau(sym(courbe((-84, 150), (-90, 78), (0, 60), (90, 78), (84, 150))), (14, 22, 14), FER2)
    f.trait(sym(courbe((-76, 150), (-80, 92), (0, 74), (80, 92), (76, 150))), FER3, 6)
    f.forme(sym([(-72, 180), (-74, 124), (-54, 94), (0, 84), (54, 94), (74, 124), (72, 180), (50, 200), (-50, 200)]), PEAU2, 5)
    f.forme(sym([(40, 100), (68, 126), (66, 180), (42, 190)]), PEAU1, 0)
    for m in (-1, 1):
        f.forme(sym([(8, 118), (24, 96), (54, 98), (66, 114), (42, 128)], m), PEAU0, 0)
        f.forme(sym([(13, 116), (30, 101), (58, 110), (38, 123)], m), (255, 255, 255), 0)
        f.trait(sym([(8, 88), (32, 90), (62, 104)], m), ROUX0, 7)
    f.forme(sym([(-26, 152), (-12, 116), (12, 116), (26, 152), (0, 162)]), PEAU3, 0)                          # le nez, par-dessous
    for m in (-1, 1):
        f.forme(sym([(4, 152), (18, 143), (19, 154), (8, 159)], m), (44, 26, 28), 0)
    f.forme(sym([(-84, 150), (-54, 168), (0, 160), (54, 168), (84, 150), (104, 214), (92, 262), (96, 306), (66, 290), (56, 334), (30, 306), (10, 356), (-8, 308), (-34, 340), (-54, 292), (-90, 312), (-92, 262), (-104, 214)]), ROUX1, 7)
    f.forme(sym([(-34, 180), (0, 170), (34, 180), (26, 208), (0, 214), (-26, 208)]), (40, 20, 22), 5)          # la bouche, ouverte vers le ciel
    f.forme(sym([(-22, 180), (0, 174), (22, 180), (18, 186), (-18, 186)]), (190, 180, 162), 0)
    f.forme(sym([(-62, 246), (0, 228), (62, 246), (40, 284), (-40, 284)]), ROUX0, 0)                           # le dessous du menton, dans l'ombre
    for m in (-1, 1):
        f.fuseau(sym(courbe((2, 168), (36, 154), (74, 172), (96, 214)), m), (26, 24, 6), ROUX2, 4)
        for x0, y0, x1, y1, ton in ((12, 222, 12, 330, ROUX2), (30, 220, 36, 318, ROUX1), (48, 214, 60, 306, ROUX2), (66, 206, 86, 286, ROUX2), (80, 196, 98, 246, ROUX1)):
            f.fuseau(sym([(x0, y0), ((x0 + x1) / 2 + 5, (y0 + y1) / 2), (x1, y1)], m), (13, 12, 3), ton)
        tresse = sym(courbe((92, 210), (160, 236), (150, 340), (206, 372), n=9), m)
        f.fuseau(tresse, (32, 28, 12), ROUX1, 5)
        for x, y in tresse[1:-1]:
            f.trait([(x - 12, y - 6), (x, y + 6), (x + 12, y - 6)], ROUX0, 5)


def lanieres(f):
    """Ce qui flotte a la taille : deux bouts de ceinture, souleves."""
    for m, a, b in ((-1, (268, 860), (310, 960)), (1, (252, 836), (330, 900))):
        c = sym(courbe((150, 764), (230, 756), a, b), m)
        f.fuseau(c, (32, 28, 22), CUIR1, 5)
        f.fuseau([(x, y - 5) for x, y in c[2:-2]], (7, 5), CUIR2)


def cambre():
    f = Esquisse()
    jambes(f)
    lanieres(f)
    f.piece("pan", (CX, 804), -3)
    for m in (-1, 1):
        bras(f, m)
    torse(f)
    f.piece("ceinture", (CX, 770), 0, True)
    f.piece("ceinture", (CX, 770))
    cheveux(f)
    for m in (-1, 1):
        f.piece("fourrure", (CX + m * 146, 326), -12 * m, m < 0, 1.08)
    tete(f)
    return f.im


if __name__ == "__main__":
    im = cambre()
    print(im.getbbox())
    g = Image.new("RGBA", (L, H), FOND + (255,))
    g.alpha_composite(im)
    g.convert("RGB").save(os.path.join(".work", "berserker_oublie_cambre_base.png"))
    im.save(os.path.join(".work", "berserker_oublie_cambre_nu.png"))
