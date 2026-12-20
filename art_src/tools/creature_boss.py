"""Les trois boss du Cimetiere dessines en volume par le code (M40) : leur esquisse, dont la pose est validee.

    python creature_boss.py <fossoyeur|sonneur|roi> <sprite.png> [--facteur 1.8]
    python creature_boss.py <fossoyeur|sonneur|roi> <prefixe>_base.png --esquisse

Sans --esquisse, le boss a la taille du jeu, sans ombre ; --esquisse ecrit l'image de depart d'une repeinte par
ComfyUI, en grand sur le fond uni du generateur. Le rendu est celui de creature_code.py ; ce fichier n'ajoute que
des formes (plaque decoupee, objet tourne, chaine, tissu dechire) et les trois boss.
"""
import argparse
import math
import random

from PIL import Image

import creature_code as cc
from creature_code import Creature, Masse, bruit, bruit2, cap, ell, ramp, trait

FER = ramp("12141d 272c38 454d5a 6b7580 9aa4a4 ccd3c6")
BOIS = ramp("17100f 301e19 4d3122 6f4a2e 946a41 b98f5c")
OS = ramp("1c1720 3a3136 5f5349 86765f ab9a78 cdbf98 e8debb f7f2da")
NOIR = ramp("0a0910 14111a 201b26")
FEU = ramp("8a2a10 e0661c ffb040 fff0b0")
SPECTRE = ramp("2a7f86 5fc9c0 b9fff0 f2fffb")


def unit(v):
    l = math.sqrt(sum(c * c for c in v)) or 1
    return tuple(c / l for c in v)


def croix(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def poly(pts, u, v):
    d, s = 1e18, 1
    n = len(pts)
    for i in range(n):
        ax, ay = pts[i]; bx, by = pts[i - 1]
        ex, ey, wx, wy = bx - ax, by - ay, u - ax, v - ay
        t = max(0.0, min(1.0, (wx * ex + wy * ey) / (ex * ex + ey * ey + 1e-12)))
        qx, qy = wx - ex * t, wy - ey * t
        d = min(d, qx * qx + qy * qy)
        a, b, c = v >= ay, v < by, ex * wy > ey * wx
        if (a and b and c) or (not a and not b and not c):
            s = -s
    return s * math.sqrt(d)


class Plaque:
    """Un contour plan, epaissi. U : sa droite ; V : son haut ; arr : le rayon des aretes."""
    def __init__(self, m, pts, ep, c, U=(1, 0, 0), V=(0, 1, 0), arr=.6):
        self.m, self.p, self.ep, self.c, self.arr = m, pts, ep, c, arr
        self.U = unit(U); N = unit(croix(self.U, unit(V))); self.N = N; self.V = croix(N, self.U)
        self.R = max(math.hypot(*p) for p in pts) + ep + 2
    def local(self, x, y, z):
        w = (x - self.c[0], y - self.c[1], z - self.c[2])
        return [sum(w[i] * A[i] for i in range(3)) for A in (self.U, self.V, self.N)]
    def d(self, x, y, z):
        u, v, n = self.local(x, y, z)
        a, b = poly(self.p, u, v), abs(n) - self.ep
        return min(max(a, b), 0) + math.hypot(max(a, 0), max(b, 0)) - self.arr


class Tour:
    """Un profil (rayon, hauteur) tourne autour de l'axe V."""
    def __init__(self, m, profil, c, V=(0, 1, 0), arr=.5):
        self.m, self.p, self.c0, self.V, self.arr = m, profil, c, unit(V), arr
        h = [p[1] for p in profil]; mi = (min(h) + max(h)) / 2
        self.c = tuple(c[i] + self.V[i] * mi for i in range(3))
        self.R = max(math.hypot(p[0], p[1] - mi) for p in profil) + 2
    def rh(self, x, y, z):
        w = (x - self.c0[0], y - self.c0[1], z - self.c0[2])
        h = sum(w[i] * self.V[i] for i in range(3))
        return math.sqrt(max(0, sum(c * c for c in w) - h * h)), h
    def d(self, x, y, z):
        return poly(self.p, *self.rh(x, y, z)) - self.arr


def chaine(a, b, n, r=2.6, fil=1.0, creux=0):
    """Des maillons de a a b, un de face, un de profil ; creux : le ventre de la chaine."""
    out = []
    P = lambda t: tuple(a[i] + (b[i] - a[i]) * t - (creux * 4 * t * (1 - t) if i == 1 else 0) for i in range(3))
    for k in range(n):
        p, q = P(k / n), P((k + 1.15) / n)
        D = unit([q[i] - p[i] for i in range(3)])
        S = unit(croix(D, (0, 0, 1) if abs(D[2]) < .8 else (1, 0, 0)))
        if k % 2:
            S = croix(D, S)
        for s in (-1, 1):
            out.append(cap(tuple(p[i] + S[i] * r * s * .8 for i in range(3)), tuple(q[i] + S[i] * r * s * .8 for i in range(3)), fil))
    return out


def serree(p, A, D, r, a0=100, a1=-60, sens=1, e=1.0):
    """Une main fermee sur un manche d'axe A et de rayon r, au point p. Les doigts s'enroulent de l'angle a0 (cote de la paume)
    a a1, comptes depuis D (la face vue) vers A x D ; le pouce part de la paume par l'autre cote, vers sens."""
    A = unit(A); D = unit([D[i] - A[i] * sum(A[j] * D[j] for j in range(3)) for i in range(3)]); E = croix(A, D)
    def q(u, a, R):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        return tuple(p[i] + A[i] * u + (D[i] * c + E[i] * s) * R for i in range(3))
    f, g = 2.5 * e, 5.3 * e
    out = [cap(q(-1.4 * g, a0 + 14 * (1 if a0 > a1 else -1), r + 3 * e), q(1.4 * g, a0 + 14 * (1 if a0 > a1 else -1), r + 3 * e), 4.2 * e)]
    for k in range(4):
        u = (k - 1.5) * g; fin = a1 + (12 if k in (0, 3) else 0) * (1 if a0 > a1 else -1)
        P = [q(u, a0 + (fin - a0) * t, r + f * .75) for t in (0, .36, .7, 1)]
        out += [cap(P[0], P[1], f * 1.1, f * 1.06), cap(P[1], P[2], f * 1.06, f), cap(P[2], P[3], f, f * .85)]
    o = a0 + (360 - (a0 - a1)) * .3 * (1 if a0 > a1 else -1); w = a1 - 46 * (1 if a0 > a1 else -1)
    if a0 > a1: w += 360
    else: w -= 360
    P = [q(sens * g * 1.2, a0 + (w - a0) * .25, r + 2.6 * e), q(sens * g * 1.8, a0 + (w - a0) * .62, r + 2.4 * e), q(sens * g * 1.1, w, r + 2 * e)]
    out += [cap(P[0], P[1], 3.2 * e, 2.8 * e), cap(P[1], P[2], 2.8 * e, 2.2 * e)]
    return out


def plis(cx, cz, haut, bas, n, amp, ph=0):
    def f(x, y, z):
        a = math.atan2(x - cx, z - cz)
        g = min(1.0, max(0.0, (haut - y) / (haut - bas)))
        return amp * g * math.sin(a * n + ph + y * .02 + 2.4 * bruit(x * .025, y * .02, z * .025)) + 1.2 * (bruit(x * .07, y * .07, z * .07) - .5)
    return f


def dechire(base, amp, f=.11):
    return lambda x, y, z: (base + amp * (bruit(x * f + 7, 3, z * f) - .5) + amp * .5 * (bruit(x * f * 3, 1, z * f * 3) - .5) - y) * .75


def tissu(clair=1.0, usure=.14, f=.05):
    return lambda v, x, y, z, ns, l: v * clair + usure * (bruit2(x * f, y * f * .6, z * f) - .5) + .07 * (bruit(x * .5, y * .12, z * .5) - .5)


def veine(clair=1.1, axe=0):
    return lambda v, x, y, z, ns, l: v * clair + .22 * (bruit(x * (.06 if axe == 0 else .35), y * (.35 if axe == 0 else .06), z * .35) - .5)


# ---------------------------------------------------------------- 1. le Fossoyeur
def fossoyeur():
    MANTEAU = ramp("100f17 1e1c24 302b2c 463c35 62523f 846e4e ad9466")
    PEAU = ramp("1a1822 35343f 575a5a 7f8476 a9ab90 d0cfae")
    ECHARPE = ramp("14131b 262831 3d434a 5b6464 84897c")
    TERRE = ramp("120f12 251c1b 3b2c25 56412f 75593c")
    PIERRE = ramp("1b2029 363e48 58636a 828d8b aeb7a8 d3d8c2")
    CARTE = ramp("3a2c2a 8a6a48 d0b27c f3e3b3")
    LAMPE = (88, 54, 46)
    def lueur(x, y, z):
        return .24 * max(0.0, 1 - math.dist((x, y, z), LAMPE) / 84)
    corps = [ell((0, 92, -6), (47, 48, 37)), ell((4, 144, -24), (58, 46, 42)), cap((-36, 134, 0), (36, 134, 0), 23), ell((0, 60, 0), (47, 40, 36)),
             cap((-18, 62, 0), (-24, 12, 4), 33, 33), cap((18, 62, 0), (24, 12, 4), 33, 33), cap((0, 60, -8), (0, 14, -8), 34, 38)]
    col = [cap((-27, 146, 12), (-8, 132, 34), 11, 8), cap((27, 146, 12), (8, 132, 34), 11, 8), cap((-27, 146, 12), (0, 158, -10), 11, 12), cap((27, 146, 12), (0, 158, -10), 11, 12)]
    coudeG, mainG, coudeD, mainD = (-78, 104, 14), (-66, 84, 46), (80, 112, 12), (86, 104, 42)
    bras = [cap((-46, 138, -2), coudeG, 21, 16), cap(coudeG, (-69, 88, 38), 16, 14), cap((46, 138, -2), coudeD, 21, 16), cap(coudeD, (85, 106, 34), 16, 14)]
    H = (0, 140, 48)
    tete = [ell(H, (14, 18, 14)), cap((-9, 147, 59), (-2, 144, 62), 3.2, 2.6), cap((9, 147, 59), (2, 144, 62), 3.2, 2.6), cap((0, 143, 60), (0.5, 133, 67), 2.8, 3.2), cap((-11, 136, 54), (-7, 131, 58), 3.6, 3), cap((11, 136, 54), (7, 131, 58), 3.6, 3)]
    YEUX = [(-5.8, 140, 62), (5.8, 140, 62)]
    chapeau = Tour("chapeau", [(0, 0), (25, 0), (27, 2.2), (15.5, 4.5), (14.5, 14), (16, 27), (13, 30), (0, 26)], (0, 150, 47), (.24, 1, -.10), 1)
    ruban = Tour("echarpe", [(0, 5), (16, 5), (15.6, 11), (0, 11)], (0, 150, 47), (.24, 1, -.10), .5)
    # la pelle, plantee
    haut, bas = (-74, 178, 34), (-62, 30, 54)
    A = unit([haut[i] - bas[i] for i in range(3)])
    lame = [(-15, 14), (-12, 18), (12, 18), (15, 14), (14, -14), (7, -27), (0, -32), (-7, -27), (-14, -14)]
    # le cercueil sur le dos
    cer = [(-13, -78), (13, -78), (27, 34), (15, 66), (-15, 66), (-27, 34)]
    UC, VC = (math.cos(.80), -math.sin(.80), 0), (math.sin(.80), math.cos(.80), 0)
    CC = (2, 160, -62)
    couv = [(x * .74, y * .84 + 1) for x, y in cer]
    croix_pierre = [(-7, -60), (7, -60), (7, 12), (25, 12), (25, 26), (7, 26), (7, 46), (-7, 46), (-7, 26), (-25, 26), (-25, 12), (-7, 12)]
    lanterne = [Tour("fer", [(0, 33), (3, 33), (5, 29), (14, 23), (15, 20), (0, 20)], (88, 38, 46)), Tour("fer", [(0, -2), (12, -2), (15, 1), (13, 4), (0, 4)], (88, 38, 46))]
    barres = [cap((88 + 12.2 * math.cos(a), 41, 46 + 12.2 * math.sin(a)), (88 + 12.2 * math.cos(a), 59, 46 + 12.2 * math.sin(a)), 1.3) for a in (.26, 1.31, 2.35, 3.4, 4.45, 5.5)]
    tertre = [ell((-58, 2, 56), (44, 15, 22)), ell((-84, 1, 52), (22, 9, 16)), ell((-30, 1, 62), (22, 8, 14))]
    def carte(c, rot, inc):
        return Plaque("carte", [(-8, -12), (8, -12), (8, 12), (-8, 12)], .6, c, (math.cos(rot), math.sin(rot), .2), (-math.sin(rot), math.cos(rot), inc), .7)
    cartes = [carte((-36, 17, 70), .35, -.3), carte((-84, 14, 64), -.45, -.2), carte((-19, 10, 68), -.75, -.5)]
    def bois(v, x, y, z, ns, l):
        u, w, n = CE.local(x, y, z)
        return v * 1.15 + .24 * (bruit(u * .38, w * .05, 2) - .5) - (.25 if abs((u + 60) % 13 - 6.5) < .6 else 0) + lueur(x, y, z) * .4
    CE = Plaque("bois", cer, 11, CC, UC, VC, 1)
    def m(f, g=1.0):
        return lambda v, x, y, z, ns, l: f(v, x, y, z, ns, l) + lueur(x, y, z) * g
    def peau(v, x, y, z, ns, l):
        return v * 1.15 + .08 + .14 * (bruit2(x * .15, y * .15, z * .15) - .5) + lueur(x, y, z) * .6
    chaines = chaine((-44, 150, 24), (38, 84, 37), 19, 3.4, 1.4, 2) + chaine((44, 150, 22), (-42, 88, 35), 19, 3.4, 1.4, 3)
    masses = [Masse("manteau", corps, 12, relief=plis(0, -6, 105, 25, 9, 3.4), marge=5, coupe=dechire(13, 17)), Masse("manteau", col, 4),
              Masse("manteau", bras, 7, relief=plis(0, 0, 150, 60, 4, 1.2)), Masse("peau", tete, 4, [ell(YEUX[0], (4.6, 3.8, 6)), ell(YEUX[1], (4.6, 3.8, 6))], 1.5),
              Masse("echarpe", [cap((-17, 124, 42), (17, 124, 42), 8.5), cap((-12, 121, 52), (12, 121, 52), 8), cap((11, 118, 50), (17, 96, 48), 6, 5), cap((17, 96, 48), (14, 66, 46), 5, 2)], 4, relief=plis(0, 40, 140, 80, 9, 1)),
              Masse("feu", [ell((YEUX[0][0], YEUX[0][1], 57.5), (2.0, 1.6, 2)), ell((YEUX[1][0], YEUX[1][1], 57.5), (2.0, 1.6, 2))], .3), chapeau, ruban,
              Masse("peau", [ell((-66, 84, 47), (9, 12, 8))] + [cap((-74, 93 - k * 5.4, 51), (-60, 92 - k * 5.4, 56), 3.1, 2.7) for k in range(4)], .8), Masse("peau", [ell((87, 106, 43), (9, 8, 8))] + [cap((81 + k * 4.4, 109, 49), (81 + k * 4.4, 99, 53), 2.6, 2.3) for k in range(4)], 1),
              Masse("bois", [cap(haut, bas, 3.2), cap((haut[0] - 13, haut[1] + 1, haut[2]), (haut[0] + 13, haut[1] - 1, haut[2]), 3.6)], 2),
              Plaque("fer", lame, 1.6, (-61, 24, 55), (1, .08, 0), A), CE, Plaque("bois", couv, 13, CC, UC, VC, 1),
              Plaque("pierre", croix_pierre, 6, (-34, 172, -52), (math.cos(.34), math.sin(.34), 0), (-math.sin(.34), math.cos(.34), 0), 1),
              Masse("fer", chaines, .5), Masse("fer", chaine((88, 104, 46), (88, 70, 46), 7, 2.2, 1.0), .5), *lanterne, Masse("fer", barres, .3),
              Masse("feu", [ell((88, 49, 46), (7.5, 9.5, 7.5))], .3), Masse("terre", tertre, 8, relief=lambda x, y, z: 3 * (bruit(x * .16, y * .16, z * .16) - .5) + 1.6 * (bruit(x * .4, y * .4, z * .4) - .5)), *cartes,
              Masse("chapeau", [cap((-20, 8, 4), (-22, 6, 26), 10, 9), cap((20, 8, 4), (22, 6, 26), 10, 9)], 4)]
    def carte_m(v, x, y, z, ns, l):
        for c in cartes:
            u, w, n = c.local(x, y, z)
            if abs(u) < 9.5 and abs(w) < 13.5 and abs(n) < 3:
                return .05 if abs(u) > 7.3 or abs(w) > 11.3 else (.45 if abs(u) + abs(w) < 5 else .9)
        return v
    return Creature(masses, {"manteau": (MANTEAU, m(tissu(1.02, .2))), "peau": (PEAU, peau), "echarpe": (ECHARPE, m(tissu(1.25), .5)), "chapeau": (MANTEAU, lambda v, x, y, z, ns, l: v * .72 + .05 * (bruit(x * .2, y * .2, z * .2) - .5)),
                             "fer": (FER, lambda v, x, y, z, ns, l: v * .95 - .5 * max(0, bruit2(x * .12, y * .12, z * .12) - .5) + lueur(x, y, z) * .15), "bois": (BOIS, bois),
                             "pierre": (PIERRE, lambda v, x, y, z, ns, l: v * 1.05 + .3 * (bruit2(x * .1, y * .1, z * .1) - .5)), "feu": (FEU, lambda v, x, y, z, ns, l: .2 + .9 * max(0, ns[2]) ** 1.6),
                             "terre": (TERRE, lambda v, x, y, z, ns, l: v * 1.15 + .3 * (bruit(x * .3, y * .3, z * .3) - .5)), "carte": (CARTE, carte_m)},
                    tangage=.13, lacet=.10, ombre=(84, 4, 13))


# ---------------------------------------------------------------- 2. le Sonneur de glas
def sonneur():
    BURE = ramp("111019 211e29 363038 50474a 70635d 948473 bcab8e"); BRONZE = ramp("10161b 1e302f 35463a 57583a 82703c b0914c e2c781")
    LINGE = ramp("2a2630 5d5653 918672 c3b693 e8ddb9"); PEAU = ramp("1f1d29 45464f 747874 a5aa97 d4d7bd"); CORDE = ramp("1d1513 46331f 77592f a98548 d4b273")
    corps = [cap((-14, 168, -4), (-4, 120, -6), 24, 24), cap((-4, 120, -6), (-8, 60, -4), 24, 32), cap((-8, 60, -4), (-10, 8, -2), 32, 43), cap((-42, 170, -6), (20, 172, -6), 14),
             cap((-24, 60, 6), (-34, 8, 14), 20, 26), cap((8, 60, 6), (20, 8, 14), 20, 26)]
    T = (-11, 190, 22)
    capuche = [ell((T[0], T[1] + 2, T[2] - 8), (23, 27, 25)), cap((T[0], T[1] + 16, T[2] - 14), (T[0] + 3, T[1] + 27, T[2] - 34), 15, 4), cap((T[0] - 15, T[1] - 18, T[2] - 8), (T[0] + 15, T[1] - 18, T[2] - 8), 16)]
    visage = [ell((T[0], T[1] - 2, T[2] + 3), (13, 17, 11)), cap((T[0], T[1] - 13, T[2] + 8), (T[0], T[1] - 21, T[2] + 9), 8, 5), cap((T[0], T[1] + 1, T[2] + 14), (T[0], T[1] - 5, T[2] + 17), 2.6, 3)]
    # le bandeau couvre les deux orbites
    bande = [cap((T[0] - 13, T[1] + 7, T[2] + 7), (T[0] + 13, T[1] + 4, T[2] + 7), 6.2), cap((T[0] - 13, T[1] + 1, T[2] + 7), (T[0] + 13, T[1] + 6, T[2] + 7), 5.6)]
    Z = (0, 0, 1)
    mains, bras, fers = [], [], []
    def manche(*P):
        """Une manche : de l'epaule au coude et au poignet, puis la toile qui pend."""
        a, c, w = P
        bras.extend([cap(a, c, 15, 13.5), cap(c, w, 13.5, 11)])
        m = tuple((c[i] + w[i]) / 2 for i in range(3))
        bras.extend([cap(m, (m[0], m[1] - 40, m[2] - 2), 10, 1), cap(c, (c[0], c[1] - 32, c[2] - 2), 11, 2)])
    def bracelet(w, v):
        v = unit(v); fers.append(cap(w, tuple(w[i] + v[i] * 5 for i in range(3)), 8.6))
    # une main tient la cloche, l'autre leve le marteau
    p = (84, 176, 14); co = (54, 150, 4); w = (72, 168, 10)
    manche((20, 168, -4), co, w); bracelet(w, (.8, .5, .2))
    mains += serree(p, (1, .15, 0), Z, 4.2, 110, -80, -1); mains.append(cap(w, (80, 180, 8), 5.4, 6)); metal = [cap((70, 174, 14), (98, 178, 14), 3.4)]
    q = (-84, 150, 26); A = unit((-.42, 1, -.08)); co = (-72, 112, 4); w = (-76, 138, 18)
    manche((-40, 166, -4), co, w); bracelet((-77, 137, 18), (0, 1, .2))
    a, z = tuple(q[i] - A[i] * 26 for i in range(3)), tuple(q[i] + A[i] * 62 for i in range(3))
    bois = [cap(a, z, 4, 4.4)]; mains += serree(q, A, (.25, 0, 1), 4.4, 108, -78, 1); mains.append(cap(w, (-79, 147, 22), 5.4, 6))
    N = unit(croix(A, Z)); t = tuple(q[i] + A[i] * 60 for i in range(3)); M = lambda k: tuple(t[i] + N[i] * k for i in range(3))
    tete = Tour("fer2", [(0, -21), (12, -21), (13, -19), (13, -13), (9.5, -11), (9.5, 11), (13, 13), (13, 19), (12, 21), (0, 21)], t, N, .5)
    # la cloche
    bx, by, bz = 84, 34, 12
    CL, V = (bx, by, bz), (-.10, 1, 0)
    prof = [(46, 0), (48, 3), (42, 9), (35, 22), (30, 42), (28, 62), (24, 74), (12, 82), (0, 84), (0, 76), (14, 70), (21, 60), (23, 42), (28, 22), (36, 8), (42, 0)]
    cloche = Tour("bronze", prof, CL, V, .8)
    anse = [cap((bx - 8, 82 + by, bz), (bx - 13, 96 + by, bz), 3.4), cap((bx - 18, 82 + by, bz), (bx - 13, 96 + by, bz), 3.4)]
    fente = [(0, 1), (3.5, 9), (-1, 17), (4, 26), (1, 33), (6, 42), (3.5, 49)]
    def bronze(v, x, y, z, ns, l):
        r, h = cloche.rh(x, y, z); a = math.atan2(x - (CL[0] - .1 * h), z - CL[2]) * 34 + 4
        d = min(abs(a - (p[0] + (q[0] - p[0]) * (h - p[1]) / (q[1] - p[1]))) for p, q in zip(fente, fente[1:]) if p[1] <= h <= q[1]) if 1 <= h < 49 else 99
        if d < 2.0 - h * .028: return 0
        if d < 3.2 - h * .03: return v * 1.3 + .25
        k = v * 1.25 - .75 * max(0, bruit2(x * .07 + 3, y * .045, z * .07) - .47) - .2 * max(0, bruit(x * .3, y * .06, z * .3) - .6)
        for q in (12, 15.5, 60, 66):
            k += .18 if abs(h - q) < .8 else -.18 if abs(h - q - 1.6) < .8 else 0
        return k
    haut = (bx - 13, 97 + by, bz)
    att = (84, 170, 14)
    fer = chaine(att, haut, max(3, round((att[1] - haut[1]) / 5)), 3.2, 1.4)
    petites = [((-32, 114, 22), 12), ((-24, 110, 26), 26)]          # a la ceinture
    cloches = [Tour("bronze2", [(0, 0), (9.5, 0), (7, 5), (5.5, 13), (3, 17), (0, 18)], (p[0], p[1] - L - 18, p[2]), (0, 1, 0), .4) for p, L in petites]
    for p, L in petites: fer += chaine((p[0], p[1], p[2] - 3), (p[0], p[1] - L, p[2]), max(2, round(L / 5)), 2, .8)
    corde = [cap((-30, 116, 18), (-7, 110, 22), 3), cap((-7, 110, 22), (18, 114, 16), 3), cap((-9, 109, 24), (-14, 66, 38), 2.6), cap((-14, 66, 38), (-12, 58, 39), 4.5), cap((-6, 109, 24), (-3, 76, 34), 2.6), cap((-3, 76, 34), (-2, 69, 35), 4.3)]
    M = [Masse("bure", corps, 12, relief=plis(-6, -6, 130, 30, 8, 3.6), marge=5, coupe=dechire(8, 27, .08)),
        Masse("bure", capuche, 8, [ell((T[0], T[1] - 2, T[2] + 13), (15.5, 20, 17))], 3, relief=plis(T[0], T[2], 215, 165, 5, 1.4), marge=3),
        Masse("noir", [ell((T[0], T[1], T[2] - 4), (17, 20, 10))], 1), Masse("peau", visage, 3, [ell((T[0], T[1] - 13.5, T[2] + 17), (4.6, 7, 8))], 1),
        Masse("linge", bande + [cap((T[0] + 12, T[1] + 4, T[2] + 6), (T[0] + 17, T[1] - 18, T[2] + 12), 3, 1.5)], 1.5, relief=lambda x, y, z: .7 * math.sin(y * 1.5 + x * .2)),
        Masse("bure", bras, 6, relief=plis(-10, 0, 190, 120, 5, 1.3)), Masse("peau", mains, .9), Masse("fer", fers, .5),
        Masse("bois", bois, 1, relief=lambda x, y, z: 1.0 * (bruit(x * .05, y * .4, z * .4) - .5)),
        cloche, Masse("fer", anse, 1.5), Masse("fer", [cap((bx - 2, by + 28, bz), (bx + 1, by - 4, bz), 2.4), ell((bx + 1, by - 5, bz), (8.5, 9.5, 8.5))], 1), *cloches, Masse("fer", fer, .4), Masse("corde", corde, 1)]
    M += [Masse("fer", metal, 1.2), tete]
    return Creature(M, {"bure": (BURE, tissu(1.08, .2)), "noir": (NOIR, lambda v, *a: v * .6), "peau": (PEAU, lambda v, x, y, z, ns, l: v * 1.2 + .08 + .12 * (bruit2(x * .15, y * .15, z * .15) - .5)),
         "linge": (LINGE, tissu(1.2, .3, .12)), "fer": (FER, lambda v, x, y, z, ns, l: v * 1.2), "bois": (BOIS, veine(1.15)), "fer2": (FER, lambda v, x, y, z, ns, l: v * 1.0 - .25 * max(0, bruit2(x * .12, y * .12, z * .12) - .5)), "bronze": (BRONZE, bronze), "bronze2": (BRONZE, lambda v, *a: v * 1.35 + .03),
         "corde": (CORDE, lambda v, x, y, z, ns, l: v * 1.2 + .15 * math.sin(y * 1.4 + x))}, tangage=.10, lacet=-.12, ombre=(62, 3, 12))


# ---------------------------------------------------------------- 3. le Roi exhume
def pied(s):
    """Un pied de squelette, de face : la cheville, le talon, le tarse, cinq metatarses et leurs orteils. s : -1 ou 1, le cote."""
    th=math.radians(20); c,n=math.cos(th),math.sin(th)
    F=lambda u,y,w:(s*(28+u*c+w*n), y, 4+w*c-u*n)
    P=[ell(F(0,23,0),(6.6,5,6)),ell(F(-6,20,1),(3.2,5,3.6)),ell(F(6.2,18,-1),(3,5.5,3.2)),ell(F(0,7,-8),(6,6.5,7)),ell(F(0,16,4),(6.6,4.6,6))]
    P+=[ell(F(u,y,w),(3.7,3.4,4)) for u,y,w in ((-4.6,13,9.5),(0,13.4,10.5),(4.6,11.4,9))]
    for k in range(5):
        u0,u1,w1=-5.6+2.9*k,-11.2+5.7*k,(26,28.5,27,24.5,21)[k]; g=1.35 if k==0 else 1
        t=F(u1,5.2,w1); P+=[cap(F(u0,11.8-k*.8,12),t,1.7*g,1.75*g),ell(t,(2.7*g,2.7*g,2.8*g))]
        m=F(u1*1.1,6.6,w1+5.5); z=F(u1*1.14,3.2,w1+10); P+=[cap(t,m,1.6*g,1.5*g),ell(m,(2.2*g,2.2*g,2.2*g)),cap(m,z,1.6*g,1.15*g)]
    return P


def roi():
    SUAIRE = ramp("17161f 302f39 514f55 7a766f a59e88 cbc3a2 e9e2c2")
    OR = ramp("180f13 38201b 603521 8d5a2a ba8a3e e6c575")
    LAME = ramp("12141d 2a2c33 4c4640 74604a 9a9080 d0d2c4")
    POURPRE = ramp("160d18 32152b 542240 7c3a56 a3607a")
    T = (0, 196, 22)
    def h(x, y, z):
        return (T[0] + x, T[1] + y, T[2] + z)
    OY = [h(-8.3, 1, 15), h(8.3, 1, 15)]
    voute = [ell(h(0, 10, -4), (21, 19, 23)), ell(h(0, -5, 8), (11.5, 10, 11)), cap(h(-14, 7.5, 12), h(-3, 5.5, 18), 3.8, 3), cap(h(14, 7.5, 12), h(3, 5.5, 18), 3.8, 3), cap(h(0, 4, 18), h(0, -2, 20), 2.4, 1.8),
             cap(h(-15, -2, 12), h(-19, -2, -2), 3.6, 2.6), cap(h(15, -2, 12), h(19, -2, -2), 3.6, 2.6), cap(h(-15, -2, 12), h(-8, -10, 16), 3.5, 3), cap(h(15, -2, 12), h(8, -10, 16), 3.5, 3)]
    creux = [ell(OY[0], (5.8, 5.4, 8)), ell(OY[1], (5.8, 5.4, 8)), cap(h(-1.4, -5, 22), h(-2.4, -8.5, 21), 1.2, 2), cap(h(1.4, -5, 22), h(2.4, -8.5, 21), 1.2, 2)]
    mach = [cap(h(-15, -14, 3), h(-5.5, -28, 16), 3.6, 3.8), cap(h(15, -14, 3), h(5.5, -28, 16), 3.6, 3.8), cap(h(-5.5, -28, 16), h(5.5, -28, 16), 4.4), cap(h(-16, 0, -2), h(-15, -14, 3), 3.6, 4), cap(h(16, 0, -2), h(15, -14, 3), 3.6, 4)]
    dents = [cap(h(10.5 * math.sin(a), -13, 8 + 10.5 * math.cos(a)), h(10.5 * math.sin(a), -18, 8.5 + 10.5 * math.cos(a)), 1.8, 1.3) for a in [k * .33 for k in range(-4, 5)]]
    dents += [cap(h(9.5 * math.sin(a), -25, 9 + 9.5 * math.cos(a)), h(9.5 * math.sin(a), -20.5, 9.5 + 9.5 * math.cos(a)), 1.7, 1.2) for a in [k * .34 for k in range(-3, 4) if k != 1]]
    # le squelette
    rachis = [cap((0, 170, 4), (0, 150, 0), 6), cap((0, 150, -4), (0, 92, -2), 7)] + [ell((0, 88 + k * 9, 2), (8.5, 3.4, 8)) for k in range(4)]
    cotes = []
    for k in range(7):
        y, w, dz = 160 - k * 8.6, (22, 28, 32, 34, 34, 31, 26)[k], (12, 17, 21, 23, 23, 20, 15)[k]
        for s in (-1, 1):
            P = [(0, y + 3, -12), (s * w * .72, y + 3, -15), (s * w, y - 4, 0), (s * w * .72, y - 11, dz * .8), (s * (6 if k < 5 else 14), y - 14 + (k > 4) * 3, dz + 2)]
            cotes += [cap(P[i], P[i + 1], 3.1, 2.9) for i in range(4)]
    sternum = [cap((0, 155, 15), (0, 112, 26), 5, 4)]
    clav = [cap((-4, 160, 14), (-42, 165, 0), 4, 5), cap((4, 160, 14), (42, 165, 0), 4, 5)]
    bassin = [cap((-6, 82, 0), (-25, 88, -2), 8, 6), cap((6, 82, 0), (25, 88, -2), 8, 6), cap((-25, 88, -2), (-19, 70, 4), 6, 5), cap((25, 88, -2), (19, 70, 4), 6, 5), cap((-12, 70, 8), (12, 70, 8), 4.5)]
    jambes = []
    for s in (-1, 1):
        a, g, p = (s * 22, 74, 2), (s * 29, 42, 14), (s * 28, 23, 5)
        jambes += [cap(a, g, 5, 4.6), ell(a, (8, 8, 8)), ell(g, (8, 7.5, 8)), cap((s * 27, 38, 14), p, 4.6, 4.4), cap((s * 33, 36, 10), (s * 33.5, 21, 3), 2.6, 2.4)]
    # les mains sur le pommeau
    POM = (0, 108, 62)
    bras, ph = [], []
    for s in (-1, 1):
        e, c, p = (s * 46, 162, 0), (s * 62, 118, 20), (s * 11, 112 + s * 3, 60)
        bras += [cap(e, c, 5.4, 4.8), ell(e, (9, 9, 9)), ell(c, (7, 7, 7)), cap(c, (p[0] + s * 5, p[1], p[2] - 4), 4.2, 3.4), cap((c[0], c[1] - 5, c[2] + 3), (p[0] + s * 4, p[1] - 5, p[2] - 2), 2.8, 2.5)]
        ph.append(ell((s * 9, p[1], 61), (8, 6, 6)))
        for k in range(4):
            y = p[1] + 4 - k * 3.6
            ph += [cap((s * 7, y, 64), (-s * 4, y - 1, 70), 2.1, 1.9)]
    # l'epee royale, brisee, plantee
    epee = Plaque("lame", [(-9, 0), (9, 0), (9.5, -70), (6, -82), (2, -95), (-3, -90), (-8, -80)], 1.5, (0, 92, 63), (1, 0, 0), (0, 1, 0), .5)
    garde = [cap((-30, 91, 63), (-12, 95, 63), 4, 4.2), cap((30, 91, 63), (12, 95, 63), 4, 4.2), cap((-13, 95, 63), (13, 95, 63), 4.8), ell((-32, 90, 63), (5.5, 5.5, 5)), ell((32, 90, 63), (5.5, 5.5, 5)), cap((0, 94, 63), (0, 124, 62), 3.4), ell((0, 129, 62), (7, 7, 6.5))]
    # la couronne : un cercle et ses pointes, une cassee
    VCo = unit((.12, 1, -.12)); CCo = h(0, 18, -3)
    couronne = [Tour("or", [(19.5, 0), (22.5, 0), (23.5, 9), (20.8, 9)], CCo, VCo, .7)]
    pointes = []
    for k in range(8):
        a = k * math.pi / 4 + .39
        b = (CCo[0] + 22 * math.sin(a) + VCo[0] * 8, CCo[1] + 8 - 22 * math.sin(a) * VCo[0] - 22 * math.cos(a) * VCo[2], CCo[2] + 22 * math.cos(a))
        L = (20, 23, 19, 22, 20, 21, 7, 23)[k]
        t = (b[0] + 3.5 * math.sin(a) + VCo[0] * L, b[1] + L, b[2] + 3.5 * math.cos(a) + VCo[2] * L)
        pointes += [cap(b, t, 4.6, 1.1)] + ([ell(t, (2.5, 2.5, 2.5))] if L > 10 else [])
    # le suaire : une cape posee sur les epaules, qui tombe derriere lui, ouverte devant
    cape = [cap((-46, 170, -6), (46, 170, -6), 14), cap((-50, 168, -8), (-60, 92, -22), 17, 20), cap((50, 168, -8), (60, 92, -22), 17, 20), cap((-60, 92, -22), (-72, 8, -20), 20, 25), cap((60, 92, -22), (72, 8, -20), 20, 25),
            cap((-28, 150, -26), (-36, 8, -32), 20, 28), cap((28, 150, -26), (36, 8, -32), 20, 28), cap((0, 150, -28), (0, 8, -34), 20, 26)]
    col = [cap((-44, 172, 6), (-16, 160, 22), 10, 8), cap((44, 172, 6), (16, 160, 22), 10, 8), cap((-16, 160, 22), (-5, 150, 28), 8, 6), cap((16, 160, 22), (5, 150, 28), 8, 6), cap((-5, 150, 28), (-13, 112, 32), 6, 2), cap((-30, 162, 16), (-44, 120, 20), 8, 2)]
    pagne = [cap((-22, 84, 10), (22, 84, 10), 6), cap((-9, 82, 13), (-8, 34, 18), 8, 7), cap((7, 82, 13), (10, 28, 16), 8, 6)]
    def os_(v, x, y, z, ns, l):
        v += .20 * (bruit2(x * .08, y * .08, z * .08) - .5) + .08 * (bruit(x * .4, y * .4, z * .4) - .5)
        d = math.dist((x, y, z), (0, 134, 2))
        if d < 36 and y < 168 and ns[2] < .6:
            v += .14 * (1 - d / 36)
        return v * 1.14 + .03 - (.3 if y > T[1] + 4 and trait(x + 40, y, z, .05, .010) else 0)
    def lame(v, x, y, z, ns, l):
        return v * 1.15 + (.22 if abs(x) < 1.1 else 0) + .4 * (bruit2(x * .12, y * .07, 3) - .5)
    return Creature([
        Masse("os", voute, 4, creux, 2), Masse("os", mach, 3), Masse("os", dents, .5), Masse("noir", [ell(h(0, -10, 2), (12, 14, 8)), ell(h(0, 2, 1), (15, 8, 11))], 2),
        Masse("spectre", [ell((OY[0][0] + .6, OY[0][1], OY[0][2] - 2.6), (2.5, 2.3, 2)), ell((OY[1][0] - .6, OY[1][1], OY[1][2] - 2.6), (2.5, 2.3, 2))], .3),
        Masse("os", rachis, 2), Masse("os", cotes, 2), Masse("os", sternum + clav, 2), Masse("os", bassin, 5, [ell((-15, 80, 8), (5, 5, 9)), ell((15, 80, 8), (5, 5, 9))], 2), Masse("os", jambes, 2.5), Masse("os", pied(-1) + pied(1), .8), Masse("os", bras, 2.5), Masse("os", ph, 1.2),
        Masse("spectre", [ell((-13, 137, 4), (7, 12, 7)), ell((12, 143, 4), (7, 11, 7)), ell((0, 128, 3), (10, 11, 7))], 6), epee, Masse("or", garde, 2), *couronne, Masse("or", pointes, .8),
        Masse("suaire", cape, 10, relief=plis(0, -10, 175, 60, 11, 4.2), marge=6, coupe=dechire(13, 42, .06)), Masse("suaire", col, 5, relief=plis(0, 0, 180, 120, 12, 1.2)),
        Masse("pourpre", pagne, 5, relief=plis(0, 0, 84, 50, 14, 1.5), coupe=dechire(38, 22, .15))],
        {"os": (OS, os_), "noir": (NOIR, lambda v, *a: v * .6), "spectre": (SPECTRE, lambda v, x, y, z, ns, l: .2 + .9 * max(0, ns[2]) ** 1.5), "lame": (LAME, lame),
         "or": (OR, lambda v, x, y, z, ns, l: v * 1.3 + .02 - .9 * max(0, bruit2(x * .13, y * .13, z * .13) - .5)), "suaire": (SUAIRE, tissu(1.0, .22)), "pourpre": (POURPRE, tissu(1.2, .2))},
        tangage=.09, lacet=.16, ombre=(70, 4, 14))


cc.CREATURES.update(fossoyeur=fossoyeur, sonneur=sonneur, roi=roi)
TAILLE = dict(fossoyeur=1.72, sonneur=1.95, roi=1.8)      # le facteur qui donne la taille du jeu


def esquisse(nom, sortie, taille, fond=(150, 152, 156)):
    S, _ = cc.rendre(nom, TAILLE[nom])  # agrandi ensuite : un rendu en grand est bien plus long, sans gain pour la repeinte
    S = S.crop(S.getbbox())
    k = min((taille[0] - 110) / S.width, (taille[1] - 110) / S.height)
    S = S.resize((round(S.width * k), round(S.height * k)), Image.NEAREST)
    im = Image.new("RGBA", taille, fond + (255,))
    im.alpha_composite(S, ((taille[0] - S.width) // 2, (taille[1] - S.height) // 2))
    im.convert("RGB").save(sortie)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("boss", choices=TAILLE)
    ap.add_argument("sortie")
    ap.add_argument("--facteur", type=float, help="le grossissement ; par defaut, la taille du jeu")
    ap.add_argument("--esquisse", action="store_true", help="l'image de depart d'une repeinte par ComfyUI")
    ap.add_argument("--taille", default="1152x1280", help="la taille de l'esquisse, LARGEURxHAUTEUR")
    a = ap.parse_args()
    if a.esquisse:
        esquisse(a.boss, a.sortie, tuple(map(int, a.taille.split("x"))))
    else:
        S, _ = cc.rendre(a.boss, a.facteur or TAILLE[a.boss])
        S.save(a.sortie)
        print(a.boss, S.size)
