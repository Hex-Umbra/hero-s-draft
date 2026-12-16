"""L'esquisse du Seigneur cornu (boss de la foret), pour une generation sous ComfyUI.

Un esprit des bois de face, voute : le crane de cerf bas devant le torse, les bras trop longs, les griffes presque au
sol, la ramure plus large que tout le reste. Le corps est un faisceau de branches torsadees, pas un corps muscle : des
epaules pleines le font lire comme un grand singe. Les deux cotes different partout, la ramure d'abord : un motif
repete dans l'esquisse ressort repete dans l'image (le Roi des slimes).

Ecrit <prefixe>_base.png, l'image de depart d'un img2img, sans guide
(comfy_gen.py --creature --guide base --pose 0 --edges 0 --depth 0 --denoise D --size 1280x1280).

    python creature_seigneur_cornu_pose.py <prefixe>
"""
import math
import random
import sys

from PIL import Image, ImageDraw

W = H = 1280
S = 2  # l'esquisse se peint deux fois plus grande, puis se reduit
CX = W // 2
FOND = (128, 128, 128)  # le gris moyen du brief
NOIR = (18, 17, 20)
BOIS = ((34, 32, 36), (54, 51, 54), (78, 74, 74), (112, 106, 102))  # de l'ombre au clair
OS = ((112, 102, 84), (168, 158, 134), (212, 203, 178), (238, 232, 212))
MOUSSE = ((38, 56, 50), (58, 82, 70), (84, 112, 94), (124, 150, 126))
CHAMPIGNON = ((96, 46, 30), (164, 80, 46), (206, 122, 74))
LAITON = ((70, 54, 34), (128, 100, 56), (180, 148, 88))
CORDE = (124, 104, 76)

# La ramure : la perche (ecart au centre, y, rayon), ses andouillers (point de la perche, suite), puis leurs fourches.
GAUCHE = ([(-44, 432, 25), (-150, 420, 24), (-270, 392, 22), (-385, 336, 19), (-475, 256, 16), (-532, 160, 11), (-548, 62, 3)],
          [(1, [(-178, 344, 13), (-186, 262, 3)]), (2, [(-286, 300, 15), (-318, 196, 11), (-312, 84, 3)]),
           (3, [(-384, 248, 13), (-398, 128, 3)]), (4, [(-452, 188, 10), (-430, 112, 3)]),
           (2, [(-322, 420, 11), (-372, 428, 3)]), (4, [(-518, 262, 9), (-566, 232, 3)])],
          [(-300, 238, 9, -262, 172, -240, 92)])
DROITE = ([(44, 430, 25), (146, 424, 24), (262, 404, 22), (372, 356, 19), (470, 284, 16), (540, 186, 11), (572, 84, 3)],
          [(1, [(150, 344, 12), (136, 284, 3)]), (2, [(276, 312, 15), (290, 222, 11), (330, 130, 3)]),
           (3, [(392, 270, 13), (424, 196, 9), (420, 66, 3)]), (5, [(508, 108, 8), (486, 52, 3)]),
           (3, [(430, 384, 10), (482, 378, 3)])],
          [(286, 244, 9, 250, 178, 246, 104), (410, 226, 8, 372, 176, 362, 118)])


class Toile:
    def __init__(self):
        self.im = Image.new("RGB", (W * S, H * S), FOND)
        self.d = ImageDraw.Draw(self.im)

    def poly(self, pts, c):
        self.d.polygon([((CX + x) * S, y * S) for x, y in pts], fill=c)

    def rond(self, x, y, rx, ry, c):
        self.d.ellipse([(CX + x - rx) * S, (y - ry) * S, (CX + x + rx) * S, (y + ry) * S], fill=c)

    def trait(self, pts, w, c):
        self.d.line([((CX + x) * S, y * S) for x, y in pts], fill=c, width=max(1, round(w * S)), joint="curve")


def courbe(pts, pas=3):
    """Une ligne lisse (Catmull-Rom) qui passe par tous les points (x, y, rayon)."""
    p = [pts[0]] + list(pts) + [pts[-1]]
    out = []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]):
        n = max(2, int(math.dist(b[:2], c[:2]) / pas))
        for i in range(n):
            t = i / n
            out.append(tuple(0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t
                                    + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in range(3)))
    return out + [tuple(pts[-1])]


def tube(t, pts, tons, contour=4):
    """Un volume rond le long d'une courbe, eclaire d'en haut a gauche : contour, ombre, base, clair."""
    c = courbe(pts)
    for x, y, r in c:
        t.rond(x, y, r + contour, r + contour, NOIR)
    for dx, k, ton in ((0, 1.0, tons[0]), (-0.14, 0.80, tons[1]), (-0.34, 0.46, tons[2]), (-0.48, 0.18, tons[3])):
        for x, y, r in c:
            if r * k >= 1:
                t.rond(x + dx * r, y + dx * r * 0.6, r * k, r * k, ton)


def fagot(t, pts, rnd, brins):
    """Un membre fait de branches torsadees : la masse sombre, puis des brins qui ondulent dans sa largeur."""
    c = courbe(pts)
    for x, y, r in c:
        t.rond(x, y, r + 5, r + 5, NOIR)
    for x, y, r in c:
        t.rond(x, y, r, r, BOIS[0])
    for i in range(brins):
        place = -0.85 + 1.7 * (i + rnd.uniform(0.2, 0.8)) / brins
        tour, phase, amp = rnd.uniform(0.004, 0.010), rnd.uniform(0, 6.28), rnd.uniform(0.10, 0.28)
        debut, fin = int(len(c) * rnd.uniform(0, 0.12)), int(len(c) * rnd.uniform(0.86, 1))
        ligne, long_ = [], 0
        for j in range(debut, fin):
            (x0, y0, _), (x1, y1, r) = c[max(0, j - 1)], c[min(len(c) - 1, j + 1)]
            n = math.hypot(x1 - x0, y1 - y0) or 1
            ecart = place + amp * math.sin(phase + long_ * tour * 6.28)
            ligne.append((c[j][0] + (y1 - y0) / n * -ecart * r, c[j][1] + (x1 - x0) / n * ecart * r, r))
            long_ += 3
        larg = rnd.uniform(0.26, 0.40) * 3.4 / brins ** 0.6
        lum = 2 if place > 0.15 else 1 if place > -0.5 else 0  # place > 0 : le cote gauche d'un membre qui descend
        for x, y, r in ligne:
            t.rond(x + 2, y + 2, r * larg + 3, r * larg + 3, NOIR)
        for x, y, r in ligne:
            t.rond(x, y, r * larg, r * larg, BOIS[lum])
        for x, y, r in ligne[4:-4]:
            t.rond(x - r * larg * 0.4, y - r * larg * 0.3, r * larg * 0.32, r * larg * 0.32, BOIS[lum + 1])


def griffe(t, pts):
    tube(t, pts, BOIS, 4)


def mousse(t, haut, rnd, longueur, densite=1.0):
    """Des meches effilees qui pendent d'une ligne (x, y) : les sombres et longues dessous, les claires dessus."""
    c = courbe([(x, y, 0) for x, y in haut], 4)
    for ton, part, nb, larg in ((0, 1.0, 0.5, 15), (1, 0.86, 0.45, 13), (2, 0.62, 0.34, 10), (3, 0.34, 0.16, 7)):
        for x, y, _ in c:
            if rnd.random() > nb * densite:
                continue
            l = longueur * part * rnd.uniform(0.45, 1.15)
            w = larg * rnd.uniform(0.6, 1.1)
            x, y, flex = x + rnd.uniform(-6, 6), y + rnd.uniform(-10, 8), rnd.uniform(-10, 10)
            t.poly([(x - w, y), (x, y - w * 0.6), (x + w, y), (x + w * 0.5 + flex * 0.5, y + l * 0.6), (x + flex, y + l),
                    (x - w * 0.5 + flex * 0.5, y + l * 0.55)], MOUSSE[ton])


def champignon(t, x, y, r):
    """Un champignon en console, vu de face et un peu de dessus."""
    t.rond(x, y, r + 4, r * 0.56 + 4, NOIR)
    t.rond(x, y + r * 0.12, r, r * 0.46, (206, 190, 154))
    t.rond(x, y - r * 0.06, r, r * 0.46, CHAMPIGNON[0])
    t.rond(x - r * 0.04, y - r * 0.12, r * 0.9, r * 0.36, CHAMPIGNON[1])
    t.rond(x - r * 0.28, y - r * 0.22, r * 0.40, r * 0.15, CHAMPIGNON[2])


def corde(t, x, y, l, flex=6):
    pts = [(x + flex * math.sin(k * 3.1), y + l * k) for k in (0, 0.25, 0.5, 0.75, 1)]
    t.trait(pts, 13, NOIR)
    t.trait(pts, 7, CORDE)
    return pts[-1]


def crane(t, x, y, r):
    """Un petit crane pendu par le sommet."""
    t.rond(x, y, r + 4, r * 0.94 + 4, NOIR)
    t.poly([(x - r * 0.62 - 4, y + r * 0.5), (x + r * 0.62 + 4, y + r * 0.5), (x + r * 0.5 + 3, y + r * 1.42 + 4),
            (x - r * 0.5 - 3, y + r * 1.42 + 4)], NOIR)
    t.rond(x, y, r, r * 0.94, OS[1])
    t.rond(x - r * 0.18, y - r * 0.14, r * 0.74, r * 0.68, OS[2])
    t.poly([(x - r * 0.6, y + r * 0.5), (x + r * 0.6, y + r * 0.5), (x + r * 0.46, y + r * 1.4), (x - r * 0.46, y + r * 1.4)], OS[1])
    for cote in (-1, 1):
        t.rond(x + cote * r * 0.40, y + r * 0.18, r * 0.27, r * 0.29, NOIR)
    t.poly([(x, y + r * 0.50), (x + r * 0.12, y + r * 0.78), (x - r * 0.12, y + r * 0.78)], NOIR)
    for k in (-0.22, 0, 0.22):
        t.trait([(x + k * r, y + r * 1.04), (x + k * r, y + r * 1.4)], 2.4, NOIR)


def os_long(t, x, y, l, penche):
    tube(t, [(x, y, 9), (x + penche * 0.2, y + l * 0.2, 6), (x + penche * 0.8, y + l * 0.8, 6), (x + penche, y + l, 9)], OS, 4)


def cloche(t, x, y, r):
    def forme(m, dx=0.0, k=1.0):
        return [(x + dx + sx * r * k * a + m * (1 if sx > 0 else -1), y + r * b + m * (1 if b > 0 else -1))
                for sx, a, b in ((-1, 0.36, -0.8), (1, 0.36, -0.8), (1, 0.62, 0.3), (1, 1.0, 0.92), (-1, 1.0, 0.92), (-1, 0.62, 0.3))]
    t.rond(x, y + r * 1.05, r * 0.2 + 3, r * 0.26 + 3, NOIR)
    t.poly(forme(4), NOIR)
    t.poly(forme(0), LAITON[0])
    t.poly(forme(0, -r * 0.10, 0.82), LAITON[1])
    t.poly(forme(0, -r * 0.34, 0.26), LAITON[2])
    t.trait([(x + r * 0.5, y + r * 0.1), (x + r * 0.2, y + r * 0.5), (x + r * 0.45, y + r * 0.9)], 3, NOIR)  # felee


def tete(t):
    """Le crane de cerf, nu, de face, un peu penche vers le sol : long, etroit au museau, des orbites creuses."""
    contour = [(-60, 424), (0, 408), (60, 424), (86, 468), (80, 510), (56, 540), (44, 612), (40, 672), (22, 704),
               (-22, 704), (-40, 672), (-44, 612), (-56, 540), (-80, 510), (-86, 468)]
    t.poly([(x * 1.07, 556 + (y - 556) * 1.04) for x, y in contour], NOIR)
    t.poly(contour, OS[1])
    t.poly([(-54, 428), (0, 414), (40, 428), (56, 466), (34, 520), (24, 600), (20, 668), (-24, 676), (-36, 612), (-48, 536), (-78, 500), (-80, 468)], OS[2])
    t.poly([(-44, 434), (-6, 424), (6, 470), (-2, 560), (-8, 640), (-22, 640), (-26, 560), (-34, 490)], OS[3])
    t.poly([(60, 520), (48, 560), (40, 640), (30, 690), (24, 640), (30, 560)], OS[0])
    for cote in (-1, 1):
        t.poly([(cote * 30, 484), (cote * 58, 466), (cote * 78, 484), (cote * 70, 512), (cote * 44, 518)], NOIR)
        t.rond(cote * 55, 494, 13, 11, (150, 72, 20))
        t.rond(cote * 55, 494, 8, 7, (250, 176, 60))
        t.poly([(cote * 5, 676), (cote * 20, 640), (cote * 24, 616), (cote * 11, 628)], NOIR)
    t.trait([(4, 418), (-5, 450), (8, 486), (-2, 530)], 3.4, OS[0])  # la suture du front
    t.trait([(-36, 440), (-52, 456), (-48, 470)], 3.4, OS[0])
    for x in (-14, -4, 7, 16):
        t.trait([(x, 690), (x, 703)], 3, NOIR)


def peindre():
    t, rnd = Toile(), random.Random(16)
    for cote, pts in ((-1, [(-70, 826, 46), (-150, 940, 32), (-100, 1086, 20), (-120, 1168, 18)]),
                      (1, [(70, 826, 46), (166, 930, 33), (128, 1080, 20), (142, 1168, 18)])):
        fagot(t, pts, rnd, 5)
        x, y = pts[-1][:2]
        for dx, dy in ((-64, 30), (-14, 46), (44, 38)) if cote < 0 else ((-46, 40), (12, 48), (66, 28)):
            griffe(t, [(x, y - 4, 15), (x + dx * 0.6, y + dy * 0.6, 11), (x + dx, y + dy, 3)])
    fagot(t, [(0, 452, 118), (4, 560, 100), (-6, 690, 66), (0, 790, 72), (0, 850, 66)], rnd, 9)
    for pts, doigts in (([(-128, 462, 56), (-262, 620, 32), (-292, 770, 25), (-322, 906, 23)], ((-62, 118, 0), (-30, 190, 8), (12, 204, 10), (50, 150, 0))),
                        ([(128, 458, 56), (276, 604, 33), (286, 764, 25), (318, 922, 23)], ((-48, 146, 0), (-8, 196, -8), (34, 186, 6), (70, 108, 0)))):
        fagot(t, pts, rnd, 5)
        x, y = pts[-1][:2]
        tube(t, [(x, y - 14, 25), (x + 2, y + 22, 31), (x + 2, y + 44, 22)], BOIS, 5)  # la paume
        for dx, dy, pli in doigts:
            griffe(t, [(x + dx * 0.35, y + 26, 13), (x + dx * 0.9, y + dy * 0.52, 11), (x + dx + pli, y + dy, 2.5)])
    for x0, y0, x1, y1 in ((-196, 520, -262, 492), (238, 548, 306, 520), (-280, 690, -330, 668), (64, 600, 108, 566)):
        griffe(t, [(x0, y0, 9), ((x0 + x1) / 2 - 4, (y0 + y1) / 2 + 4, 7), (x1, y1, 2.5)])  # des rameaux casses
    for pts in ([(-104, 420, 18), (-72, 356, 13), (-84, 312, 4)], [(-30, 372, 20), (-8, 322, 13), (14, 290, 4)], [(70, 392, 18), (82, 338, 12), (112, 304, 4)]):
        griffe(t, pts)  # des branches cassees, sur le dos
    mousse(t, [(-112, 408), (-70, 360), (0, 340), (72, 358), (114, 410)], rnd, 120)
    mousse(t, [(-88, 800), (-40, 820), (10, 812), (58, 824), (92, 798)], rnd, 150)
    mousse(t, [(-236, 560), (-190, 486), (-120, 428), (0, 400), (120, 426), (186, 478), (232, 540)], rnd, 190)
    for x, y, r in ((-236, 590, 44), (-196, 538, 33), (-272, 648, 27), (262, 598, 38), (212, 530, 25)):
        champignon(t, x, y, r)
    for perche, pointes, fourches in (GAUCHE, DROITE):
        for x0, y0, r, x1, y1, x2, y2 in fourches:
            tube(t, [(x0, y0, r), (x1, y1, r * 0.75), (x2, y2, 3)], OS)
        for i, suite in pointes:
            x, y, r = perche[i]
            tube(t, [(x, y, r * 0.8)] + suite, OS)
        tube(t, perche, OS)
        mousse(t, [(p[0], p[1] + 10) for p in perche[1:5]], rnd, 62, 0.34)
    for x, y, l, quoi, taille in ((-458, 278, 130, "crane", 32), (-352, 356, 66, "os", 78), (190, 416, 196, "cloche", 34),
                                  (402, 340, 58, "cloche", 23), (496, 250, 126, "crane", 25)):
        fx, fy = corde(t, x, y, l)
        if quoi == "crane":
            crane(t, fx, fy + taille * 0.9, taille)
        elif quoi == "cloche":
            cloche(t, fx, fy + taille * 0.8, taille)
        else:
            os_long(t, fx - 8, fy + 4, taille, -12)
            os_long(t, fx + 9, fy + 8, taille * 0.78, 12)
    tete(t)
    return t.im.resize((W, H), Image.LANCZOS)


if __name__ == "__main__":
    peindre().save(sys.argv[1] + "_base.png")
    print(sys.argv[1] + "_base.png")
