"""Les cinq creatures du Vide, en esquisse : des ombres decollees du sol, une par statue du decor (decor_vide.py).

    python creature_vide.py planche <dossier>                    les cinq, dans chaque matiere, a la taille du jeu
    python creature_vide.py esquisse <nom> <prefixe>_base.png    une seule, en grand sur fond uni, sans flaque, a repeindre
    python creature_vide.py teinte <nom> <figure> <sortie> [--force 1.0]   une figure generee, ramenee a l'encre et a la rampe de son lieu

Chaque creature est un empilement de pieces, du fond vers l'avant ; chaque piece est un masque, bombe par un flou et
eclaire d'en haut a gauche. Le tout ne donne qu'une clarte, que la matiere traduit dans la rampe du lieu : les
memes rampes que les ombres au sol du decor. Une unite vaut un pixel d'ecran en 1080p ; x part du milieu, y du sol.
"""
import argparse
import math
import os
import random
from concurrent.futures import ProcessPoolExecutor

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from creature_grille import MARGE
from decor_matiere import bruit
from decor_vide import BLEU, ORANGE, ROUGE, VERT, VIOLET, courbe

S = 3                                  # le dessin se fait en trois fois plus grand
BLANC = (251, 250, 246)                # le blanc du Vide, vu par les trous du regard
MATIERES = ("aplat", "encre", "volume")


def mele(a, b, t):
    return tuple(round(p + (q - p) * t) for p, q in zip(a, b))


class Fig:
    au_sol = True                      # faux : sans la flaque, que le sprite porte sur son calque Ombre

    def __init__(self, w, h):
        self.w, self.h = w, h
        self.v, self.a, self.oeil = (Image.new("L", (w * S, h * S), 0) for _ in range(3))

    def p(self, x, y):
        return ((self.w / 2 + x) * S, (self.h - MARGE - y) * S)

    def vide(self):
        m = Image.new("L", self.a.size, 0)
        return m, ImageDraw.Draw(m)

    def poly(self, pts, lisse=False, trous=()):
        m, d = self.vide()
        d.polygon([self.p(*q) for q in (courbe(list(pts) + [pts[0]], 10) if lisse else pts)], fill=255)
        for t in trous:
            d.polygon([self.p(*q) for q in t], fill=0)
        return m

    def ell(self, x, y, rx, ry, angle=0):
        c, s = math.cos(angle), math.sin(angle)
        return self.poly([(x + rx * math.cos(t) * c - ry * math.sin(t) * s, y + rx * math.cos(t) * s + ry * math.sin(t) * c)
                          for t in (k * math.pi / 30 for k in range(60))])

    def tube(self, P, r0, r1, expo=1.0, epines=0, g=1, ventouses=0, gros=1.0):
        """Un membre, le long d'une courbe ; epines : leur ecart ; ventouses : de quel cote de la courbe (1 ou -1)."""
        m, d = self.vide()
        A = courbe(P, max(24, round(max(math.dist(a, b) for a, b in zip(P, P[1:])) * 1.5)))
        L = [0.0]
        for a, b in zip(A, A[1:]):
            L.append(L[-1] + math.dist(a, b))
        fait, k, q = epines * .6, g, random.Random(g)
        suc = []
        for i, (x, y) in enumerate(A):
            r = r1 + (r0 - r1) * (1 - L[i] / L[-1]) ** expo
            a, b = self.p(x, y)
            d.ellipse([a - r * S, b - r * S, a + r * S, b + r * S], fill=255)
            u, w = A[min(len(A) - 1, i + 1)], A[max(0, i - 1)]
            t = math.atan2(u[1] - w[1], u[0] - w[0])
            if epines and L[i] > fait and L[i] < L[-1] - 8:
                fait += epines * q.uniform(.75, 1.25)
                k += 1
                c, l, d_ = t + (1 if k % 2 else -1) * math.pi / 2, r + (5 + r * .75) * gros, (r * .5 + 2) * gros ** .6
                b0, b1 = (x - math.cos(t) * d_, y - math.sin(t) * d_), (x + math.cos(t) * d_, y + math.sin(t) * d_)
                d.polygon([self.p(*b0), self.p(*b1), self.p(x + math.cos(c) * l + math.cos(t) * l * .45, y + math.sin(c) * l + math.sin(t) * l * .45)], fill=255)
            if ventouses and L[i] > fait and r > 3:
                fait = L[i] + r * 1.05 + 1.5
                c = t + ventouses * math.pi / 2
                suc.append((x + math.cos(c) * r * .62, y + math.sin(c) * r * .62, r * .40))
        return (m, suc) if ventouses else m

    def pose(self, m, r=9, base=.42, gain=1.0, occ=.55):
        """Pose une piece devant les autres : r, la largeur de son arrondi ; occ, l'ombre qu'elle jette dessous."""
        if occ:
            o = ImageChops.offset(m.filter(ImageFilter.BoxBlur(3 * S)), 2 * S, 3 * S).point(lambda k: round(k * occ))
            self.v = Image.composite(Image.new("L", self.v.size, 0), self.v, o)
        h = m.filter(ImageFilter.GaussianBlur(r * S / 2))
        d = max(1, round(r * S / 3))
        l = ImageChops.subtract(ImageChops.offset(h, -d, -d), ImageChops.offset(h, d, d), 1.15 / gain, round(255 * base))
        self.v.paste(l, (0, 0), m)
        self.a = ImageChops.lighter(self.a, m)

    def ton(self, m, k):
        """Eclaircit (k > 0) ou assombrit (k < 0) ce qui est deja la, sous le masque."""
        m = ImageChops.multiply(m, self.a).point(lambda q: round(q * abs(k)))
        self.v = Image.composite(Image.new("L", self.v.size, 255 if k > 0 else 0), self.v, m)

    def trait(self, P, l, k, fin=.3):
        self.ton(self.tube(P, l, l * fin), k)

    def ventouses(self, suc):
        for x, y, r in suc:
            self.ton(self.ell(x, y, r + .6, r + .6), .55)
            self.ton(self.ell(x, y, r * .55, r * .55), -.8)

    def coupe(self, m):
        self.a = ImageChops.subtract(self.a, m)

    def regard(self, m):
        self.ton(m.filter(ImageFilter.MaxFilter(4 * S + 1)), -.85)
        self.oeil = ImageChops.lighter(self.oeil, m)

    def flaque(self, demi, g):
        """Le pied encore colle au sol : une flaque d'ombre, dechiree, dont montent des filaments."""
        if not self.au_sol:
            return
        r = random.Random(g)
        m, d = self.vide()
        P = []
        for k in range(44):
            t = k / 44 * 2 * math.pi
            q = 1 + (.34 * r.random() if k % 2 else -.10 * r.random())
            P.append(self.p(demi * q * math.cos(t), 6 + 7.5 * min(1.2, q) * math.sin(t)))
        d.polygon(P, fill=255)
        self.pose(m, 4, .16, .25, 0)
        for k in range(11):
            x = r.uniform(-.8, .8) * demi
            h = r.uniform(12, 42) * (1.15 - abs(x) / demi)
            self.pose(self.tube([(x, 4), (x * .94, 4 + h * .5), (x * .82 + r.uniform(-3, 3), 4 + h)], r.uniform(3, 5), .5), 3, .2, .4, 0)


# ---------------------------------------------------------------- les cinq
def tete_pin(f, x, y, e=1.0, penche=0.0):
    """La tete de la Ronce : la pointe d'un pin, quatre etages de palmes dentelees ; le regard dans l'ombre du plus bas."""
    def q(a, b):
        return x + (a + penche * b) * e, y + b * e
    for k, (bas, haut, l, n) in enumerate(((0, 50, 54, 6), (31, 76, 43, 5), (59, 100, 32, 4), (84, 128, 21, 3))):
        P = [q(0, haut), q(l * .22, bas + (haut - bas) * .52), q(l * .55, bas + (haut - bas) * .24)]
        for i in range(2 * n + 1):                   # le bord du bas : une palme sur deux pend en pointe, les plus longues dehors
            u = 1 - i / n
            P.append(q(u * l * (1 if i % 2 == 0 else .76), bas + (-9 - 3 * abs(u) if i % 2 == 0 else 4)))
        P += [q(-l * .55, bas + (haut - bas) * .24), q(-l * .22, bas + (haut - bas) * .52)]
        f.pose(f.poly(P), 8, .47 + .02 * k, 1.1, .95)
        for i in range(1, n):
            u = 1 - 2 * i / n
            f.trait([q(u * l * .2, haut - 18), q(u * l * .8, bas)], 1.4, -.4)
        if k == 0:
            f.ton(f.poly([q(-34, 20), q(34, 20), q(29, 0), q(0, -7), q(-29, 0)], True), -.8)
            for s in (-1, 1):
                f.regard(f.poly([q(s * 5, 5), q(s * 25, 17), q(s * 23, 7), q(s * 11, 0)]))


def fouets(f, L, ecart, r, clarte, g, gros=1.0):
    for k, P in enumerate(L):
        f.pose(f.tube(P, r, 1.2, 1, ecart, g + k, gros=gros), 6, clarte)


def ronce(gros=2.1, ecart=1.75):
    """Un tronc de tiges torsadees sort de la flaque ; ses fouets sont ses bras. gros, ecart : la taille et l'espacement des epines."""
    f = Fig(300, 300)
    f.flaque(66, 3)
    fouets(f, (((10, 96), (56, 134), (96, 190), (124, 180), (122, 152)), ((-10, 96), (-50, 128), (-84, 196), (-116, 200), (-124, 170))), 15 * ecart, 6.5, .30, 4, gros)
    for k, P in enumerate((((-34, 4), (-24, 30), (12, 62), (6, 118)), ((36, 4), (22, 28), (-12, 60), (-8, 118)), ((-60, 3), (-34, 16), (-14, 44), (12, 84)), ((60, 3), (30, 18), (14, 46), (-8, 90)), ((2, 2), (-6, 34), (4, 74), (0, 122)))):
        f.pose(f.tube(P[::-1], 12, 1.6, .7, 19 * ecart, k + 9, gros=gros), 9, .40)
    tete_pin(f, 0, 126)
    fouets(f, (((-10, 84), (-58, 78), (-98, 104), (-124, 84), (-112, 58), (-96, 70)), ((10, 80), (54, 62), (98, 80), (126, 56), (112, 32), (96, 46))), 14 * ecart, 8, .48, 31, gros)
    return f


def pleureuse(pose="genoux", tient="larmes"):
    """pose : "coupe", debout, les mains tendues en coupe ; "ballants", debout, les bras le long du corps ; "genoux". tient : "larmes" ou "chapelet"."""
    f = Fig(290, 340)
    if pose == "genoux":                             # le bas du corps se tasse et s'etale, le haut descend d'un bloc
        droit = f.p
        f.p = lambda x, y: droit(x * (1 + .42 * max(0, 1 - y / 170)), y - 82 if y > 170 else y * 88 / 170)
    f.flaque(98, 5)
    # le voile, rond et lache, qui traine en pans dechires
    bas = [(112, 4), (92, 16), (84, 1), (66, 18), (54, 0), (34, 16), (20, 0), (2, 14), (-16, 0), (-32, 16), (-50, 0), (-62, 18), (-82, 1), (-92, 16), (-116, 4)]
    f.pose(f.poly([(0, 304), (14, 301), (26, 291), (33, 274), (35, 254), (34, 238), (52, 222), (58, 200), (46, 168), (38, 138), (46, 96), (66, 48)] + bas
                  + [(-70, 48), (-48, 96), (-40, 138), (-46, 168), (-58, 200), (-52, 222), (-34, 238), (-35, 254), (-33, 274), (-26, 291), (-14, 301)]), 22, .36, 1.1)
    for s in (-1, 1):
        for x0, x1, x2, k in ((34, 36, 92, -.5), (26, 28, 70, .22), (18, 20, 50, -.55), (11, 12, 28, .2), (5, 6, 10, -.5)):
            f.trait([(s * x0, 170), (s * x1, 120), (s * x2, 14)], 3.2, k, .8)
    for k in range(-4, 5):                           # l'ourlet : une dentelle d'arcs, ceux de l'abbaye
        x, y = k * 17.5, 38 - abs(k) * 1.4
        f.ton(f.poly([(x - 5, y - 12), (x - 5, y + 3), (x, y + 13), (x + 5, y + 3), (x + 5, y - 12)]), -.62)
        f.trait([(x - 7.5, y - 12), (x - 6, y + 6), (x, y + 17), (x + 6, y + 6), (x + 7.5, y - 12)], 1.1, .45, 1)
    # le visage baisse, dans le noir du voile
    f.ton(f.poly([(0, 285), (17, 276), (24, 250), (17, 222), (0, 210), (-17, 222), (-24, 250), (-17, 276)], True), -.95)
    f.pose(f.poly([(0, 270), (12, 262), (14, 244), (8, 224), (0, 215), (-8, 224), (-14, 244), (-12, 262)], True), 10, .36, .8, 0)
    f.ton(f.poly([(0, 276), (16, 268), (16, 254), (0, 260), (-16, 254), (-16, 268)]), -.6)
    f.ton(f.ell(0, 226, 3, 2.2), -.8)
    for s in (-1, 1):                                # deux yeux tombants ; une larme coule de chacun
        f.regard(f.poly([(s * 2.5, 250), (s * 8, 247), (s * 13.5, 238), (s * 7, 241)]))
        f.regard(f.tube([(s * 9, 240), (s * 8.6, 228), (s * 9, 214)], .9, .6))
        f.regard(f.ell(s * 9, 211, 1.7, 2.8))
    # les bras maigres sortent des manches ; les longues mains se tendent, en coupe
    if pose == "ballants":
        for s in (-1, 1):
            f.pose(f.poly([(s * 38, 228), (s * 58, 212), (s * 72, 170), (s * 84, 122), (s * 76, 128), (s * 70, 104), (s * 62, 126), (s * 52, 116), (s * 44, 160), (s * 34, 190)]), 14, .46)
            f.trait([(s * 48, 208), (s * 60, 166), (s * 68, 124)], 2.4, -.5)
            f.pose(f.tube([(s * 62, 134), (s * 67, 112), (s * 68, 96)], 5, 4), 5, .62, 1, .4)
            for k in range(4):
                f.pose(f.tube([(s * (63 + 3.4 * k), 100), (s * (59 + 6.5 * k), 78), (s * (60 + 5 * k), 50 + 3 * abs(k - 1.5))], 2.6, .9), 2.5, .70, 1, .4)
    else:
        for s in (-1, 1):
            f.pose(f.poly([(s * 40, 226), (s * 60, 206), (s * 78, 168), (s * 96, 96), (s * 84, 106), (s * 80, 74), (s * 70, 104), (s * 62, 82), (s * 54, 122), (s * 34, 152), (s * 26, 172), (s * 34, 184)]), 14, .46)
            f.trait([(s * 50, 204), (s * 64, 160), (s * 76, 104)], 2.4, -.5)
            f.trait([(s * 42, 180), (s * 52, 150), (s * 60, 112)], 2.0, -.45)
            f.pose(f.tube([(s * 36, 166), (s * 22, 164), (s * 11, 170)], 6, 4.6), 5, .62, 1, .4)
            for k in range(4):
                f.pose(f.tube([(s * (10 + k * 2), 169 + k), (s * (13 + 5 * k), 182 + k), (s * (10 + 6.5 * k), 199 - 3 * k)], 2.5, 1.0), 2.5, .70, 1, .4)
    if tient == "chapelet":                          # des grains en boucle sous les mains, et la croix
        for k in range(15):
            t = math.pi * (k / 14 - 1)
            f.regard(f.ell(21 * math.cos(t), 160 + 58 * math.sin(t), 2.1, 2.1))
        f.regard(f.poly([(-1.8, 98), (1.8, 98), (1.8, 86), (8, 86), (8, 81), (1.8, 81), (1.8, 58), (-1.8, 58), (-1.8, 81), (-8, 81), (-8, 86), (-1.8, 86)]))
    else:
        f.regard(f.ell(0, 176, 15, 3.4))             # les larmes amassees dans les mains, qui debordent
        for x, y, r in ((-3, 150, 2.4), (4, 128, 2.0), (-4, 104, 2.2), (2, 82, 1.7)):
            f.regard(f.poly([(x, y + 3.4 * r), (x + r, y), (x, y - r), (x - r, y)]))
    return f


def heaume_vide(pose="debout"):
    """pose : "debout" ; "garde", ramasse derriere le bouclier plante, la lanterne levee ; "eclate", les pieces sans rien entre elles."""
    f = Fig(400, 390)
    f.flaque(92, 7)
    droit, garde, eclate = f.p, pose == "garde", pose == "eclate"

    def decale(dx=0, dy=0):
        f.p = lambda x, y: droit(x + dx, y + dy)

    if garde:                                        # les jambes flechies : le haut du corps descend d'un bloc
        f.p = lambda x, y: droit(x * 1.25, y * .72)
    for s in (-1, 1):                                # les jambieres, debout toutes seules
        f.pose(f.poly([(s * 14, 74), (s * 46, 76), (s * 50, 60), (s * 41, 18), (s * 21, 18), (s * 12, 56)]), 12, .40)
        f.pose(f.poly([(s * 14, 16), (s * 44, 16), (s * 56, 4), (s * 50, 0), (s * 12, 0)]), 8, .38)
        f.pose(f.ell(s * 30, 74, 15, 12), 9, .48)
    decale(0, -30 if garde else 8 if eclate else 0)
    f.pose(f.poly([(-40, 142), (40, 142), (58, 92), (42, 98), (34, 82), (18, 94), (0, 80), (-18, 94), (-34, 82), (-42, 98), (-58, 92)]), 14, .38)   # les tassettes
    for x in (-20, 0, 20):
        f.trait([(x * .8, 140), (x * 1.3, 90)], 1.8, -.6, 1)
    if eclate:
        decale(0, 26)
    f.pose(f.poly([(-54, 232), (-20, 226), (20, 226), (54, 232), (58, 200), (40, 148), (-40, 148), (-58, 200)]), 22, .42)      # la cuirasse
    f.trait([(0, 226), (0, 150)], 1.6, .5, 1)
    for y in (170, 160):
        f.trait([(-44, y), (0, y - 8), (44, y)], 1.5, -.55, 1)
    f.ton(f.poly([(-24, 240), (-18, 222), (0, 216), (18, 222), (24, 240)]), -.95)                                              # le col, vide
    # le bras droit, tendu de cote, et la lanterne du pilier au poing
    if garde:
        decale(0, 0)
        f.pose(f.poly([(-62, 176), (-84, 180), (-112, 202), (-104, 218), (-70, 196)]), 11, .40)
        decale(-4, 62)
    elif eclate:
        decale(-26, 6)
    else:
        f.pose(f.poly([(-70, 200), (-94, 192), (-108, 164), (-92, 154), (-72, 172)]), 11, .40)
        f.pose(f.poly([(-90, 178), (-108, 170), (-116, 152), (-96, 150)]), 8, .50)
    f.pose(f.poly([(-98, 166), (-104, 148), (-130, 156), (-126, 178)]), 10, .44)
    f.pose(f.poly([(-128, 182), (-134, 154), (-140, 158), (-137, 184)]), 5, .55)
    for k in range(4):
        f.pose(f.tube([(-146 + k * 1, 178 - k * 7), (-135, 178 - k * 7)], 4.4, 4.4), 4, .52)
    for k in range(3):
        f.pose(f.ell(-137, 150 - k * 9, 2.6, 4.6), 2, .4, 1, 0)
    f.pose(f.poly([(-137, 128), (-118, 112), (-156, 112)]), 5, .5)
    f.pose(f.poly([(-152, 112), (-122, 112), (-122, 74), (-152, 74)]), 6, .4)
    f.pose(f.poly([(-157, 76), (-117, 76), (-122, 66), (-152, 66)]), 5, .46)
    for x in (-149, -135):
        f.regard(f.poly([(x, 106), (x + 11, 106), (x + 11, 82), (x, 82)]))
    for s in (-1, 1):                                # les epaulieres, a trois lames
        decale(s * 16 if eclate else 0, -30 if garde else 32 if eclate else 0)
        for k in range(3):
            f.pose(f.ell(s * (72 + 5 * (2 - k)), 200 + 9 * k, 33 - 4 * k, 24 - 2 * k, -s * .42), 12, .40 + .05 * k)
    # le heaume, pose sur rien : le jour passe entre lui et le col
    decale(0, -30 if garde else 42 if eclate else 0)
    f.pose(f.poly([(-30, 304), (-22, 317), (0, 323), (22, 317), (30, 304), (33, 268), (25, 252), (0, 243), (-25, 252), (-33, 268)]), 20, .46)
    f.trait([(-31, 304), (0, 309), (31, 304)], 1.6, -.6, 1)
    f.trait([(0, 322), (0, 288)], 2.2, .5, 1)
    f.regard(f.poly([(-25, 288), (-3, 284), (-3, 279), (-25, 281)]))
    f.regard(f.poly([(25, 288), (3, 284), (3, 279), (25, 281)]))
    for s in (-1, 1):
        for x, y in ((8, 268), (15, 270), (8, 260), (15, 262)):
            f.ton(f.ell(s * x, y, 1.8, 1.8), -.9)
    # le grand bouclier, plante devant, avec la frise du pilier
    X = 66
    if garde:
        f.p = lambda x, y: droit((x - X) * 1.12 + 12, y * .98 - 2)
    else:
        decale(34 if eclate else 0, 10 if eclate else 0)
    f.pose(f.poly([(X - 50, 196), (X, 210), (X + 50, 196), (X + 52, 60), (X + 36, 22), (X, 2), (X - 36, 22), (X - 52, 60)]), 26, .42, 1.15, .8)
    f.trait([(X - 44, 190), (X, 202), (X + 44, 190), (X + 45, 62), (X + 31, 28), (X, 11), (X - 31, 28), (X - 45, 62), (X - 44, 190)], 1.7, -.6, 1)
    for y in (142, 92):
        f.trait([(X - 45, y), (X + 45, y)], 1.7, -.6, 1)
    for k in (-1, 0, 1):
        x = X + k * 29
        f.regard(f.poly([(x, 136), (x + 10, 117), (x, 98), (x - 10, 117)]))
    f.trait([(X, 196), (X, 146)], 2.2, .45, 1)
    f.trait([(X, 88), (X, 16)], 2.2, .45, 1)
    for k in range(4):                               # les doigts du gantelet, par-dessus le bord
        f.pose(f.tube([(X + 36 + k * 1, 186 - k * 8), (X + 54, 187 - k * 8)], 4.6, 4.6), 4, .55)
    f.p = droit
    return f


def cornu(criniere="flammes", pose="poings"):
    """pose : « poings », appuye sur ses poings ; « elan », la tete au ras du sol, un bras arme en arriere ; « dresse », debout."""
    f = Fig(420, 420)
    f.flaque(120, 9)
    droit, elan, dresse = f.p, pose == "elan", pose == "dresse"

    def monte(dy):
        f.p = lambda x, y: droit(x, y + dy)

    for s in (-1, 1):                                # les pattes de derriere
        f.pose(f.tube([(s * 34, 190), (s * 62, 118), (s * 42, 62), (s * 54, 12)] if dresse else [(s * 34, 130), (s * 58, 84), (s * 40, 46), (s * 50, 12)], 29 if dresse else 27, 13), 14, .26)
    monte(62 if dresse else 0)
    f.pose(f.poly([(-62, 214), (0, 232), (62, 214), (70, 150), (36, 88), (-36, 88), (-70, 150)], True), 34, .32)
    f.pose(f.ell(0, 214, 74, 44), 30, .40)           # la bosse du dos
    if criniere == "flammes":                        # des langues dechirees, couchees par l'elan
        for x in (-4, 4, -3, 3, -2, 2, -1, 1, 0):
            h, y = 78 - abs(x) * 9, 232 - x * x * 2.2
            f.pose(f.poly([(x * 17 - 14, y - 8), (x * 19 - 15, y + h * .45), (x * 22 - 3, y + h * .62), (x * 21 + 5, y + h), (x * 20 + 14, y + h * .5), (x * 17 + 14, y - 8)], True), 9, .42, 1.2)
    for x in range(-4, 5) if criniere == "epines" else ():
        f.pose(f.poly([(x * 14 - 9, 238 - x * x * 1.6), (x * 17, 274 - x * x * 2.6), (x * 14 + 9, 238 - x * x * 1.6)]), 6, .30)
    bras = {
        "poings": ((1, [(72, 212), (122, 170), (124, 108), (108, 50)], 34), (-1, [(-72, 212), (-128, 176), (-138, 106), (-124, 26)], 36)),
        "elan": ((1, [(72, 214), (134, 214), (168, 176), (166, 122)], 33), (-1, [(-72, 210), (-134, 168), (-146, 98), (-128, 24)], 38)),
        "dresse": ((1, [(72, 212), (124, 170), (134, 104), (122, 44)], 33), (-1, [(-72, 212), (-124, 170), (-134, 104), (-122, 44)], 33))}
    for s, P, r in bras[pose]:
        f.pose(f.tube(P, r, r * .62), 20, .40, 1.1)
        f.trait([(P[1][0] + s * 8, P[1][1] + 14), (P[2][0] + s * 2, P[2][1] + 10), (P[2][0], P[2][1] - 20)], 3, -.4)
        x, y = P[3]
        f.pose(f.ell(x, y - 2, 27, 21), 13, .44)      # le poing au sol
        for k in range(4):
            f.pose(f.ell(x - 19 + k * 12.5, y - 12, 6.6, 9), 5, .50)
    if not elan:                                     # le poitrail, que la tete basse cache
        f.pose(f.poly([(-56, 196), (0, 210), (56, 196), (40, 132), (0, 108), (-40, 132)], True), 22, .36)
    monte(-66 if elan else 62 if dresse else 0)
    for s in (-1, 1):                                # les cornes du crane, avec leurs anneaux
        P = [(s * 18, 200), (s * 62, 200), (s * 104, 226), (s * 120, 276), (s * 96, 328)]
        f.pose(f.tube(P, 21, 1.5, .8), 14, .50, 1.15)
        A = courbe(P, 24)
        for i in range(12, 84, 7):
            (x, y), (u, w) = A[i], A[i + 1]
            t, r = math.atan2(w - y, u - x) + math.pi / 2, 21 * (1 - i / 96) ** .8 + 1.5
            f.trait([(x - math.cos(t) * r, y - math.sin(t) * r), (x + 2 * s, y), (x + math.cos(t) * r, y + math.sin(t) * r)], 1.7, -.55, 1)
    f.pose(f.poly([(0, 222), (26, 216), (37, 196), (35, 176), (24, 160), (19, 126), (10, 112), (0, 108), (-10, 112), (-19, 126), (-24, 160), (-35, 176), (-37, 196), (-26, 216)]), 18, .52, 1.1, .8)
    f.trait([(0, 220), (2, 196), (0, 170)], 1.8, -.5)
    for s in (-1, 1):
        f.trait([(s * 34, 204), (s * 18, 194), (s * 7, 184)], 3, .45)
        f.regard(f.poly([(s * 7, 180), (s * 29, 194), (s * 27, 180), (s * 15, 172)]))
        f.ton(f.poly([(s * 2, 150), (s * 10, 140), (s * 7, 130), (s * 1, 134)]), -.95)
        for k in range(3):
            f.ton(f.poly([(s * (1 + 5.2 * k), 122), (s * (2.4 + 5.2 * k), 122), (s * (2 + 4.6 * k), 110), (s * (1 + 4.6 * k), 110)]), -.8)
    return f


def noye(signe="dos", pose="dresses"):
    """signe : « bras », un bras devenu tentacule ; « visage », des tentacules a la place de la bouche ; « dos », quatre dans le dos.
    pose, pour « dos » : « dresses », les quatre en eventail ; « porte », plantes au sol, le corps pend ; « saisit », deux dresses, deux tendus bas ;
    « mixte », deux plantes qui le portent, deux dresses."""
    f = Fig(460, 460)
    f.flaque({"porte": 170, "mixte": 140}.get(pose, 98), 11)
    droit = f.p
    # le bras devenu tentacule : la crosse de la statue, dressee au-dessus de lui
    crosse = [(36, 226), (92, 196), (138, 222), (146, 288), (110, 338), (62, 330), (54, 300), (76, 292)]
    def paire(P, r):                                 # un tentacule et son pendant, a peine decale
        return [([(-x, y) for x, y in P], r, -1), ([(x * 1.03 + 2, y + 5 if y > 30 else y) for x, y in P], r, 1)]

    haut = paire([(16, 232), (54, 290), (52, 356), (86, 396), (114, 368), (94, 346)], 19)
    dos = {"mixte": paire([(16, 280), (50, 330), (44, 386), (76, 424), (106, 400), (88, 376)], 18) + paire([(26, 276), (102, 336), (152, 262), (138, 130), (142, 42), (172, 6)], 21),
           "dresses": haut + paire([(28, 216), (104, 214), (150, 250), (152, 306), (122, 322), (114, 296)], 20),
           "saisit": haut + paire([(28, 206), (106, 226), (164, 190), (170, 120), (140, 88), (122, 112)], 20),
           "porte": paire([(12, 290), (62, 356), (108, 300), (96, 150), (88, 40), (112, 10)], 19) + paire([(26, 286), (112, 376), (178, 290), (160, 140), (164, 44), (196, 6)], 21)}[pose]
    for P, r, cote in {"bras": [(crosse, 29, 1)], "visage": [], "dos": dos}[signe]:
        m, suc = f.tube(P, r, 3, .8, ventouses=cote)
        f.pose(m, 15, .42, 1.1)
        f.ventouses(suc)
    if pose in ("porte", "mixte"):                   # le corps quitte le sol
        f.p = lambda x, y: droit(x, y + 62)
    if signe != "bras":                              # le second bras, humain, qui pend
        f.pose(f.tube([(52, 224), (86, 180), (92, 128), (84, 84)], 19, 10), 12, .42, 1.1)
        for k in range(4):
            f.pose(f.tube([(76 + k * 6, 84), (74 + k * 7, 66), (78 + k * 6, 48)], 5, 1), 4, .54, 1, .45)
    for s, P in ((-1, [(-26, 122), (-46, 70), (-32, 8)]), (1, [(26, 122), (44, 72), (38, 8)])):
        f.pose(f.tube(P, 25, 12), 12, .32)
        f.pose(f.poly([(P[2][0] - 14, 16), (P[2][0] + 14, 16), (P[2][0] + s * 24, 2), (P[2][0] - s * 14, 1)]), 6, .34)
    # le corps gonfle d'eau, voute, plus lourd du ventre
    f.pose(f.poly([(-34, 262), (10, 268), (44, 246), (62, 216), (56, 176), (62, 136), (44, 98), (0, 86), (-46, 98), (-62, 136), (-56, 180), (-66, 214), (-58, 244)], True), 32, .42, 1.15)
    for s in (-1, 1):
        for k in range(4):
            f.trait([(s * 5, 214 - k * 12), (s * 28, 212 - k * 13), (s * 48, 196 - k * 11)], 2.2, -.5)
    f.ton(f.ell(0, 128, 2.8, 4), -.85)
    for k, x in enumerate(range(-52, 58, 13)):       # des algues en lambeaux sur les hanches
        l = (26, 52, 38, 60, 30, 48, 22, 56, 34)[k]
        f.pose(f.tube([(x, 104 - abs(x) * .06), (x * 1.04 + 4, 104 - l * .55), (x * 1.08 - 3, 104 - l)], 7, 1), 5, .28)
    # l'autre bras, trop long, s'avance bas, les doigts en crochets
    f.pose(f.tube([(-54, 222), (-92, 186), (-112, 142)], 20, 12), 12, .42, 1.1)
    f.pose(f.tube([(-112, 142), (-120, 112), (-138, 92)], 12, 10), 9, .50)
    f.pose(f.ell(-140, 88, 14, 12, .5), 9, .52)
    for x, y, a, b, c, d in ((-150, 94, -168, 96, -170, 74), (-150, 86, -164, 76, -158, 50), (-142, 80, -150, 62, -140, 40), (-133, 80, -134, 60, -122, 42), (-130, 92, -116, 84, -110, 66)):
        f.pose(f.tube([(x, y), (a, b), (c, d)], 5.4, 1.0), 4, .56, 1, .45)
    # la tete pend de cote, la bouche ouverte sous les cheveux trempes
    f.pose(f.poly([(-48, 306), (-36, 328), (-12, 332), (10, 316), (14, 290), (4, 262), (-12, 246), (-28, 254), (-42, 278)], True), 18, .52, 1.1, .85)
    f.ton(f.ell(-31, 296, 10, 9, .3), -.8)
    f.ton(f.ell(-6, 300, 10, 9, .3), -.8)
    f.regard(f.ell(-31, 295, 5.2, 4.2, .3))
    f.regard(f.ell(-6, 299, 5.2, 4.2, .3))
    f.ton(f.poly([(-26, 282), (-10, 284), (-6, 268), (-14, 253), (-26, 262)], True), -.97)
    if signe == "visage":                            # la barbe de tentacules, qui coule sur le torse
        for x, y, a, b, c, d, r in ((-34, 272, -52, 230, -34, 186, 7), (2, 276, 34, 236, 22, 190, 7), (-24, 266, -26, 214, -46, 160, 8), (-6, 268, 6, 212, 30, 160, 8), (-14, 270, -12, 204, -6, 134, 9)):
            f.pose(f.tube([(x, y), (a, b), (c, d), (c + (10 if x < -10 else -10), d - 6)], r, 1.5), 6, .50, 1.1, .6)
    for x0, x1, y1, x2, y2, r in ((-14, -46, 316, -60, 226, 7), (-14, -40, 318, -48, 240, 6), (-14, -24, 316, -21, 268, 5), (-12, 4, 318, 16, 250, 7), (-12, 14, 312, 30, 222, 7), (-12, -4, 320, 3, 288, 4)):
        f.pose(f.tube([(x0, 331), (x1, y1), (x2, y2)], r, 1.2), 5, .28, 1, .45)
    for x, y, l in ((-58, 216, 24), (-68, 206, 17), (-80, 186, 22), (-98, 164, 17), (48, 214, 18), (118, 200, 22), (134, 212, 15), (106, 192, 13)) if signe == "bras" else ((-58, 216, 24), (-68, 206, 17), (-80, 186, 22), (-98, 164, 17), (62, 198, 18), (76, 180, 22)):
        f.pose(f.poly([(x - 5, y), (x + 5, y), (x + .5, y - l)]), 3, .80, .5, .3)            # le givre qui pend
    return f


CREATURES = dict(ronce=(ronce, VERT, 210), pleureuse=(pleureuse, BLEU, 300), heaume_vide=(heaume_vide, ORANGE, 330),
                 cornu=(cornu, ROUGE, 330), noye=(noye, VIOLET, 330))


# ---------------------------------------------------------------- les matieres
def rendre(f, rampe, matiere, k=1):
    """k : 1 a la taille du jeu, S en grand."""
    n = S // k
    v, a, o = (i.reduce(n) if n > 1 else i for i in (f.v, f.a, f.oeil))
    w, h = a.size
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    pv, pa, po, px = v.load(), a.load(), o.load(), out.load()
    noir = mele((7, 8, 14), rampe[0], .28)
    tons = dict(aplat=rampe, encre=[noir, mele(noir, rampe[0], .45), rampe[0], rampe[1], rampe[2], rampe[3], rampe[4]],
                volume=[noir, mele(noir, rampe[0], .6)] + list(rampe) + [mele(rampe[5], BLANC, .35)])[matiere]
    for y in range(h):
        q = 1 - y / h
        for x in range(w):
            if pa[x, y] < 128:
                continue
            if po[x, y] > 110:
                px[x, y] = BLANC + (255,)
                continue
            t, g = pv[x, y] / 255, bruit(x / k / 7, y / k / 9, 3) - .5
            if matiere == "aplat":
                t = .06 + .62 * q + .22 * g
            elif matiere == "encre":
                t = max(0.0, (t - .36) * 1.55) + .10 * g + .05
            else:
                t = .04 + .92 * t + .14 * g - .16 * max(0, .16 - q) / .16
            px[x, y] = tons[max(0, min(len(tons) - 1, int(t * len(tons))))] + (255,)
    return out


def _faire(nom):
    dessin, rampe, _ = CREATURES[nom]
    f = dessin()
    return {m: rendre(f, rampe, m) for m in MATIERES}


def planche(dossier):
    os.makedirs(dossier, exist_ok=True)
    with ProcessPoolExecutor(5) as b:
        faits = dict(zip(CREATURES, b.map(_faire, CREATURES)))
    for nom, d in faits.items():
        for m, im in d.items():
            c = im.getbbox()
            im.crop((0, c[1], im.width, im.height)).save(os.path.join(dossier, f"{nom}_{m}.png"))
        print(nom, c[2] - c[0], "x", c[3] - c[1])
    larg = sum(d["volume"].width for d in faits.values())
    P = Image.new("RGB", (larg, 400 * len(MATIERES)), (243, 243, 239))
    for j, m in enumerate(MATIERES):
        x = 0
        for d in faits.values():
            P.paste(d[m], (x, 400 * (j + 1) - d[m].height), d[m])
            x += d[m].width
    P.save(os.path.join(dossier, "planche.png"))


def teinter(figure, sortie, rampe, force=1.0):
    """Une figure generee, ramenee a l'encre de son lieu : la clarte choisit la couleur, le blanc du regard reste blanc.
    force : sous 1, un corps plus noir, quand les grands aplats de la figure sont trop clairs pour de l'encre."""
    im = Image.open(figure).convert("RGB")
    couleurs = [(8, 10, 14), (11, 18, 22)] + [tuple(v) for v in rampe[:5]]
    seuils = (0, 14, 30, 42, 56, 80, 120)            # la clarte ou commence chaque couleur ; entre deux, un melange
    table = []
    for v in range(256):
        k = max(i for i, t in enumerate(seuils) if v >= t)
        fin = k == len(seuils) - 1
        table.append(couleurs[k] if fin else mele(couleurs[k], couleurs[k + 1], (v - seuils[k]) / (seuils[k + 1] - seuils[k])))
    clarte = im.convert("L").point(lambda v: round(v * force))
    teint = Image.merge("RGB", [clarte.point([t[i] for t in table]) for i in range(3)])
    teint.paste(BLANC, (0, 0), im.getchannel("B").point(lambda v: 255 if v > 210 else 0))
    teint.save(sortie)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    s = ap.add_subparsers(dest="quoi", required=True)
    p = s.add_parser("planche")
    p.add_argument("dossier")
    p = s.add_parser("esquisse")
    p.add_argument("nom", choices=CREATURES)
    p.add_argument("sortie")
    p.add_argument("--matiere", choices=MATIERES, default="encre")
    p = s.add_parser("teinte")
    p.add_argument("nom", choices=CREATURES)
    p.add_argument("figure")
    p.add_argument("sortie")
    p.add_argument("--force", type=float, default=1.0, help="sous 1 : un corps plus noir")
    a = ap.parse_args()
    if a.quoi == "teinte":
        teinter(a.figure, a.sortie, CREATURES[a.nom][1], a.force)
    elif a.quoi == "planche":
        planche(a.dossier)
    else:
        dessin, rampe, _ = CREATURES[a.nom]
        Fig.au_sol = False
        im = rendre(dessin(), rampe, a.matiere, S)
        im = im.crop(im.getbbox())
        L, H = (1280, 1280) if im.width > .8 * im.height else (1024, 1536)      # une creature large va sur une toile carree
        fond = Image.new("RGB", (L, H), (214, 208, 190))
        z = min((L - 130) / im.width, (H - 170) / im.height)
        im = im.resize((round(im.width * z), round(im.height * z)), Image.LANCZOS)
        fond.paste(im, ((L - im.width) // 2, H - 80 - im.height), im)
        fond.save(a.sortie)
