"""L'esquisse de la Mere des araignees (boss de la foret), pour une generation sous ComfyUI.

Elle n'est pas humanoide : pas de carte OpenPose. Elle est vue bien de face, a hauteur d'yeux : la tete et les
cheliceres au premier plan, l'abdomen qui ne depasse que par le haut, derriere la carapace, la paire de pattes avant
levee en menace, les trois autres plantees en eventail. Sans guide, une araignee sort vue de dessus, quelle que soit
la phrase (l'Araignee venimeuse). Les oeufs n'y sont pas : ce sont des ennemis a part (le proprietaire, 15/12/2026).

Le tour 1 a montre qu'un trace en contours detaille est recopie au trait par Z-Image. Deux sorties a la place :
- <prefixe>_base.png, l'esquisse peinte, en couleurs : l'image de depart d'un img2img, sans guide
  (comfy_gen.py --creature --guide base --pose 0 --edges 0 --depth 0 --denoise D --size 1536x1024) ;
- <prefixe>_edges.png, le pourtour de la silhouette seul, et <prefixe>_guide.png, le fond uni : un guide lache
  (comfy_gen.py --creature --pose 0 --edges 0.35 --edges-fin 0.4 --size 1536x1024).

    python creature_mere_araignees_pose.py <prefixe>
"""
import math
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from pose import EDGE

W, H = 1536, 1024  # la toile est en largeur : la creature est plus large que haute
S = 2  # l'esquisse se peint deux fois plus grande, puis se reduit
CX = W // 2
FOND = (128, 128, 128)  # le gris moyen du brief
NOIR, SOMBRE, CORPS, CLAIR, REFLET = (20, 18, 22), (36, 32, 37), (58, 52, 57), (88, 81, 86), (132, 128, 136)
ANNEAU, OS, VENIN = (92, 80, 68), (176, 164, 134), (134, 190, 46)

# une patte : les articulations (ecart au centre, y), puis la largeur a chacune ; a gauche, puis a droite.
# Les deux cotes different un peu : parfaitement symetrique, la creature serait raide.
ARRIERE = [([(150, 560), (455, 400), (560, 630), (590, 865)], (52, 46, 28, 6)),
           ([(150, 560), (470, 415), (585, 640), (604, 872)], (52, 46, 28, 6))]
COTES = [([(170, 590), (610, 330), (690, 620), (722, 915)], (70, 60, 36, 7)),
         ([(170, 590), (590, 310), (680, 610), (700, 905)], (70, 60, 36, 7))]
AVANT = [([(170, 650), (350, 530), (438, 760), (405, 985)], (84, 74, 44, 8)),
         ([(170, 650), (368, 545), (446, 765), (430, 990)], (84, 74, 44, 8))]
LEVEES = [([(150, 560), (318, 390), (440, 190), (330, 28)], (84, 72, 46, 7)),
          ([(150, 560), (330, 405), (462, 225), (376, 52)], (84, 72, 46, 7))]
YEUX = [(30, 566, 16), (76, 552, 15), (122, 530, 12), (56, 512, 12)]  # d'un cote, en miroir : huit


class Toile:
    def __init__(self):
        self.im = Image.new("RGB", (W * S, H * S), FOND)
        self.d = ImageDraw.Draw(self.im)

    def poly(self, pts, c):
        self.d.polygon([(x * S, y * S) for x, y in pts], fill=c)

    def rond(self, x, y, rx, ry, c):
        self.d.ellipse([(x - rx) * S, (y - ry) * S, (x + rx) * S, (y + ry) * S], fill=c)

    def trait(self, pts, w, c):
        self.d.line([(x * S, y * S) for x, y in pts], fill=c, width=round(w * S), joint="curve")


def fuseau(t, a, b, wa, wb, c, dx=0, dy=0, part=1.0):
    """Un segment de patte renfle en son milieu ; part en reduit la largeur, pour un reflet."""
    n = 40
    for i in range(n + 1):
        k = i / n
        r = (wa + (wb - wa) * k) / 2 * (1 + 0.16 * math.sin(math.pi * k)) * part
        t.rond(a[0] + (b[0] - a[0]) * k + dx, a[1] + (b[1] - a[1]) * k + dy, r, r, c)


def patte(t, cote, points, largeurs, fonce):
    pts = [(CX + cote * x, y) for x, y in points]
    base, haut = (SOMBRE, CORPS) if fonce else (CORPS, CLAIR)
    for i in range(3):
        a, b, wa, wb = pts[i], pts[i + 1], largeurs[i], largeurs[i + 1]
        long = math.hypot(b[0] - a[0], b[1] - a[1])
        nx, ny = (b[1] - a[1]) / long, -(b[0] - a[0]) / long
        if ny > 0 or (abs(ny) < 0.2 and nx * cote < 0):
            nx, ny = -nx, -ny
        for k in range(1, 6):  # les epines, sur le dessus de la patte
            f = k / 6
            w = wa + (wb - wa) * f
            x, y = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
            e = 13 + w * 0.35
            ux, uy = (b[0] - a[0]) / long, (b[1] - a[1]) / long
            for s in (1, -1):
                px, py = x + s * nx * w * 0.45, y + s * ny * w * 0.45
                t.poly([(px - ux * 5, py - uy * 5), (px + ux * 5, py + uy * 5),
                        (px + s * nx * e + ux * 9, py + s * ny * e + uy * 9)], NOIR)
        fuseau(t, a, b, wa + 7, wb + 5, NOIR)
        fuseau(t, a, b, wa, wb, base)
        fuseau(t, a, b, wa, wb, haut, nx * wa * 0.16, ny * wa * 0.16, 0.5)
    for i in (1, 2):  # sous chaque articulation, un anneau terne en travers de la patte
        a, b = pts[i], pts[i + 1]
        for f, c in ((0.14, NOIR), (0.24, ANNEAU), (0.34, NOIR)):
            g = [(a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k) for k in (f, f + 0.09)]
            w = largeurs[i] + (largeurs[i + 1] - largeurs[i]) * f
            t.trait(g, w * (1.16 if c == ANNEAU else 1.1), c if not fonce or c == NOIR else SOMBRE)


def abdomen(t):
    """Le dos bombe qui depasse derriere la carapace, en plaques, ses rayures os pale."""
    for rx, ry, dy, c in ((272, 236, 0, NOIR), (262, 226, 0, SOMBRE), (214, 180, -22, CORPS), (120, 84, -78, CLAIR)):
        t.rond(CX, 372 + dy, rx, ry, c)
    t.poly([(CX - 34, 150), (CX, 112), (CX + 34, 150)], NOIR)  # la pointe, au sommet
    for y, half, fl in ((205, 120, 24), (262, 176, 32), (322, 214, 38)):
        arc = [(CX + half * k / 10, y + fl * (k / 10) ** 2 + (7 if k % 2 else -4)) for k in range(-10, 11)]
        t.trait([(x, yy + 8) for x, yy in arc], 12, NOIR)
        t.trait(arc[1:9], 9, OS)
        t.trait(arc[12:20], 9, OS)


def tete(t):
    """La carapace vue de face, les huit yeux, les cheliceres et les crochets."""
    contour = [(-212, 560), (-188, 470), (-112, 408), (0, 386), (112, 408), (188, 470), (212, 560), (176, 650),
               (96, 700), (-96, 700), (-176, 650)]
    t.poly([(CX + x * 1.04, 550 + (y - 550) * 1.05) for x, y in contour], NOIR)
    t.poly([(CX + x, y) for x, y in contour], CORPS)
    t.poly([(CX + x, y) for x, y in [(-165, 480), (-100, 424), (0, 402), (100, 424), (165, 480), (90, 474), (0, 456), (-90, 474)]], CLAIR)
    t.poly([(CX - 14, 396), (CX + 14, 396), (CX + 6, 520), (CX - 6, 520)], REFLET)  # l'arete
    t.poly([(CX + x, y) for x, y in [(-160, 590), (0, 606), (160, 590), (120, 676), (-120, 676)]], SOMBRE)
    for a, b in (((-150, 500), (-96, 540)), ((120, 440), (160, 520)), ((-40, 430), (-72, 470))):  # des entailles
        t.trait([(CX + a[0], a[1]), (CX + b[0], b[1])], 6, NOIR)
    for s in (-1, 1):
        palpe = [(CX + s * 120, 660), (CX + s * 196, 730), (CX + s * 168, 830)]
        fuseau(t, palpe[0], palpe[1], 50, 42, NOIR); fuseau(t, palpe[1], palpe[2], 42, 18, NOIR)
        fuseau(t, palpe[0], palpe[1], 40, 32, CORPS); fuseau(t, palpe[1], palpe[2], 32, 10, SOMBRE)
        t.poly([(CX + s * x, y) for x, y in [(4, 618), (104, 618), (126, 730), (92, 812), (26, 806), (4, 730)]], NOIR)
        t.poly([(CX + s * x, y) for x, y in [(11, 626), (97, 626), (116, 730), (86, 802), (32, 796), (11, 730)]], CORPS)
        t.poly([(CX + s * x, y) for x, y in [(30, 634), (74, 634), (84, 730), (62, 778), (40, 730)]], CLAIR)
        t.poly([(CX + s * x, y) for x, y in [(34, 790), (92, 794), (118, 856), (72, 962), (78, 872), (56, 836)]], NOIR)
        t.poly([(CX + s * x, y) for x, y in [(50, 800), (86, 802), (106, 856), (84, 916), (86, 866), (70, 830)]], REFLET)
        t.poly([(CX + s * x, y) for x, y in [(105, 866), (72, 962), (84, 880)]], VENIN)
        for x, y, r in YEUX:
            t.rond(CX + s * x, y, r + 5, r + 5, CLAIR)
            t.rond(CX + s * x, y, r, r, (8, 8, 11))
            t.rond(CX + s * x - r * 0.3, y - r * 0.35, r * 0.28, r * 0.28, (235, 238, 242))


def esquisse():
    t = Toile()
    for pattes, fonce in ((ARRIERE, True), (COTES, False)):
        for cote, (pts, larg) in zip((-1, 1), pattes):
            patte(t, cote, pts, larg, fonce)
    abdomen(t)
    for pattes in (LEVEES, AVANT):
        for cote, (pts, larg) in zip((-1, 1), pattes):
            patte(t, cote, pts, larg, False)
    tete(t)
    return t.im.resize((W, H), Image.LANCZOS)


def pourtour(im):
    """Le bord de la silhouette seul, blanc sur noir : rien de l'interieur."""
    ecart = ImageChops.difference(im, Image.new("RGB", im.size, FOND)).split()
    plein = ImageChops.lighter(ImageChops.lighter(*ecart[:2]), ecart[2]).point(lambda v: 255 if v > 24 else 0)
    plein = plein.filter(ImageFilter.MedianFilter(5))
    return ImageChops.subtract(plein, plein.filter(ImageFilter.MinFilter(EDGE)))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("usage : creature_mere_araignees_pose.py <prefixe>")
    base = esquisse()
    base.save(sys.argv[1] + "_base.png")
    pourtour(base).save(sys.argv[1] + "_edges.png")
    Image.new("RGB", (W, H), FOND).save(sys.argv[1] + "_guide.png")
