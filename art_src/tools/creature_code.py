"""Dessiner une creature entierement par le code : un volume en 3D, rendu au pixel dans une petite palette.

    python creature_code.py <main|ame|crane> <sprite.png> [--aseprite <sprite.aseprite>]
    python creature_code.py <main|ame|crane> <prefixe>_base.png --esquisse

--esquisse ecrit l'image de depart d'une repeinte par ComfyUI : la creature en grand, sans ombre, sur le fond uni du
generateur, en 1024 x 1536 (workflow_creature.md, l'esquisse peinte par le code puis repeinte).

Aucune generation. La creature est faite de formes simples (capsules, ellipsoides) fondues entre elles ; chaque
pixel du sprite lance un rayon, lit la matiere et la lumiere du point touche, et prend un ton de la rampe de cette
matiere. Un pixel du sprite vaut un pixel d'ecran en 1080p, et le sol est a MARGE pixels du bas du canevas, comme
pour les autres creatures (creature_grille.py).

Le repere : x vers la droite, y vers le haut, z vers le joueur ; une unite vaut un pixel, le sol est a y = 0.
"""
import argparse
import math
import os
import random
from multiprocessing import Pool

from PIL import Image, ImageDraw

from creature_grille import MARGE

LUM = (-0.46, 0.72, 0.52)          # la lumiere, dans le repere de l'ecran : d'en haut a gauche, devant
_n = math.hypot(*LUM)
LUM = tuple(c / _n for c in LUM)
BORD = 5                           # le vide autour de la creature

_r = random.Random(3)
_V = [_r.random() for _ in range(4096)]


def ramp(s):
    return [tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) for c in s.split()]


def bruit(x, y, z):
    i, j, k = math.floor(x), math.floor(y), math.floor(z)
    u, v, w = x - i, y - j, z - k
    u, v, w = u * u * (3 - 2 * u), v * v * (3 - 2 * v), w * w * (3 - 2 * w)
    t = 0.0
    for a, fa in ((0, 1 - u), (1, u)):
        for b, fb in ((0, 1 - v), (1, v)):
            for c, fc in ((0, 1 - w), (1, w)):
                t += fa * fb * fc * _V[((i + a) * 73 + (j + b) * 1153 + (k + c) * 419 + (i + a) * (j + b) * 7) & 4095]
    return t


def bruit2(x, y, z):
    return (bruit(x, y, z) + 0.5 * bruit(2 * x + 9, 2 * y + 5, 2 * z + 3)) / 1.5


# ---------------------------------------------------------------- les formes
def cap(a, b, ra, rb=None):
    """Une capsule de a a b, dont le rayon passe de ra a rb."""
    rb = ra if rb is None else rb
    d = [b[i] - a[i] for i in range(3)]
    return ("c", *a, *d, 1 / max(1e-9, sum(c * c for c in d)), ra, rb - ra)


def ell(c, r):
    return ("e", *c, *r)


def dist(f, x, y, z):
    if f[0] == "c":
        _, ax, ay, az, dx, dy, dz, inv, ra, dr = f
        px, py, pz = x - ax, y - ay, z - az
        h = (px * dx + py * dy + pz * dz) * inv
        h = 0.0 if h < 0 else 1.0 if h > 1 else h
        px -= dx * h
        py -= dy * h
        pz -= dz * h
        return math.sqrt(px * px + py * py + pz * pz) - ra - dr * h
    _, cx, cy, cz, rx, ry, rz = f
    px, py, pz = (x - cx) / rx, (y - cy) / ry, (z - cz) / rz
    k0 = math.sqrt(px * px + py * py + pz * pz)
    k1 = math.sqrt((px / rx) ** 2 + (py / ry) ** 2 + (pz / rz) ** 2)
    return k0 * (k0 - 1) / k1 if k1 > 1e-9 else -min(rx, ry, rz)


class Masse:
    """Des formes fondues ensemble (k : la douceur du raccord), moins des creux, dans une seule matiere.
    relief s'ajoute a la distance ; coupe retire tout ce qui depasse d'elle."""

    def __init__(self, matiere, formes, k=4.0, creux=(), kc=2.5, relief=None, marge=2.0, coupe=None):
        self.m, self.f, self.k, self.creux, self.kc, self.relief, self.coupe = matiere, formes, k, creux, kc, relief, coupe
        pts = []
        for f in formes:
            if f[0] == "c":
                pts += [(f[1:4], f[8]), (tuple(f[1 + i] + f[4 + i] for i in range(3)), f[8] + f[9])]
            else:
                pts.append((f[1:4], max(f[4:7])))
        self.c = tuple(sum(p[0][i] for p in pts) / len(pts) for i in range(3))
        self.R = max(math.dist(self.c, p) + r for p, r in pts) + marge + k * 0.25

    def d(self, x, y, z):
        k = self.k
        t = 1e9
        for f in self.f:
            e = dist(f, x, y, z)
            if t - e >= k:
                t = e
            elif e - t < k:
                h = (k - abs(t - e)) / k
                t = min(t, e) - h * h * k * 0.25
        for f in self.creux:
            e = -dist(f, x, y, z)
            h = max(self.kc - abs(t - e), 0.0) / self.kc
            t = max(t, e) + h * h * self.kc * 0.25
        if self.relief:
            t += self.relief(x, y, z)
        return max(t, self.coupe(x, y, z)) if self.coupe else t


class Creature:
    def __init__(self, masses, matieres, tangage, lacet, echelle=1.0, flotte=0, ombre=None):
        """tangage : la plongee de la camera ; lacet : la creature tournee ; flotte : les pixels sous elle, sans appui."""
        self.masses, self.mat, self.e, self.flotte, self.ombre = masses, matieres, echelle, flotte, ombre
        ct, st, cl, sl = math.cos(tangage), math.sin(tangage), math.cos(lacet), math.sin(lacet)
        # les axes de l'ecran (droite, haut, vers le joueur) dans le repere de la creature
        self.X = (cl, 0.0, -sl)
        self.Y = (-st * sl, ct, -st * cl)
        self.Z = (ct * sl, st, ct * cl)

    def champ(self, x, y, z):
        t, q = 1e9, -1
        for i, m in enumerate(self.masses):
            c = m.c
            b = math.sqrt((x - c[0]) ** 2 + (y - c[1]) ** 2 + (z - c[2]) ** 2) - m.R
            if b < t:
                d = m.d(x, y, z) if b < 6 else b
                if d < t:
                    t, q = d, i
        return t, q

    def pixel(self, sx, sy):
        X, Y, Z = self.X, self.Y, self.Z
        sx, sy = sx / self.e, sy / self.e
        o = [X[i] * sx + Y[i] * sy + Z[i] * 190 for i in range(3)]
        t = 0.0
        for _ in range(110):
            x, y, z = o[0] - Z[0] * t, o[1] - Z[1] * t, o[2] - Z[2] * t
            d, q = self.champ(x, y, z)
            if d < 0.12:
                break
            t += d * 0.82
            if t > 400:
                return None
        else:
            if d > 0.7:
                return None
        e = 0.45
        n = [0.0, 0.0, 0.0]
        for a, b, c in ((1, -1, -1), (-1, -1, 1), (-1, 1, -1), (1, 1, 1)):
            v = self.champ(x + a * e, y + b * e, z + c * e)[0]
            n[0] += a * v
            n[1] += b * v
            n[2] += c * v
        l = math.hypot(*n) or 1
        n = [c / l for c in n]
        # la normale dans le repere de l'ecran
        ns = [sum(n[i] * A[i] for i in range(3)) for A in (X, Y, Z)]
        diff = sum(ns[i] * LUM[i] for i in range(3))
        # l'ombre douce des creux : ce qui manque de vide devant la surface
        occ = 0.0
        for h, w in ((3, .42), (7, .30), (14, .16)):
            occ += w * max(0.0, 1 - self.champ(x + n[0] * h, y + n[1] * h, z + n[2] * h)[0] / h)
        # l'ombre portee d'une partie sur une autre
        L = [sum(A[i] * LUM[j] for j, A in enumerate((X, Y, Z))) for i in range(3)]
        s, ombre = 3.0, 1.0
        if diff > 0:
            for _ in range(16):
                d = self.champ(x + n[0] * 1.2 + L[0] * s, y + n[1] * 1.2 + L[1] * s, z + n[2] * 1.2 + L[2] * s)[0]
                ombre = min(ombre, max(0.0, 7 * d / s))
                s += max(1.5, d)
                if ombre < 0.02 or s > 60:
                    break
        nom = self.masses[q].m
        v = 0.26 + 0.56 * max(0.0, diff) * (0.45 + 0.55 * ombre) + 0.10 * max(0.0, ns[1]) - 0.06 * max(0.0, -ns[1])
        v *= 1 - 0.75 * min(1.0, occ)
        return q, self.mat[nom][1](v, x, y, z, ns, diff * ombre), t


def _preparer(nom, facteur):
    """Chaque processus construit la creature : ses fonctions ne passent pas de l'un a l'autre."""
    global _C
    _C = CREATURES[nom]()
    _C.e *= facteur


def _ligne(a):
    y, x0, x1 = a
    return [_C.pixel(x + 0.5, y) for x in range(x0, x1)]


def rendre(nom, facteur=1):
    """(image RGBA de la creature seule, image de son ombre), sur le meme canevas."""
    c = CREATURES[nom]()
    c.e *= facteur
    xs, ys = [], []
    for m in c.masses:
        sx, sy = (sum(m.c[i] * A[i] for i in range(3)) * c.e for A in (c.X, c.Y))
        xs += [sx - m.R * c.e, sx + m.R * c.e]
        ys += [sy - m.R * c.e, sy + m.R * c.e]
    x0, x1, y0, y1 = math.floor(min(xs)), math.ceil(max(xs)), math.floor(min(ys)), math.ceil(max(ys))
    with Pool(min(5, os.cpu_count() or 2), _preparer, (nom, facteur)) as p:
        L = p.map(_ligne, [(y - 0.5, x0, x1) for y in range(y1, y0, -1)], chunksize=2)
    w, h = x1 - x0, y1 - y0
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    for y in range(h):
        for x in range(w):
            g = L[y][x]
            if not g:
                continue
            rampe = c.mat[c.masses[g[0]].m][0]
            k = round(g[1] * (len(rampe) - 1))
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                u = L[y + dy][x + dx] if 0 <= x + dx < w and 0 <= y + dy < h else None
                if not u:
                    k = 0                          # le contour de la silhouette
                elif g[2] - u[2] > 5 * facteur / c.e:
                    k = min(k, 1) if g[2] - u[2] < 12 else 0   # le trait entre deux parties, cote du fond
            px[x, y] = rampe[max(0, min(len(rampe) - 1, k))] + (255,)
    nettoyer(im)
    bb = im.getbbox()
    cr = im.crop(bb)
    W = 2 * max(-x0 - bb[0], bb[2] + x0) + 2 * BORD if c.ombre else cr.width + 2 * BORD
    H = cr.height + BORD + MARGE + c.flotte
    toile = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    toile.paste(cr, (W // 2 + x0 + bb[0] if c.ombre else BORD, BORD))
    ombre = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    if c.ombre:
        l, dy, ep = c.ombre
        sombre = min((q for r, _ in c.mat.values() for q in r), key=sum)
        ImageDraw.Draw(ombre).ellipse([W // 2 - l, H - MARGE - dy - ep, W // 2 + l, H - MARGE - dy + ep], fill=sombre + (255,))
    return toile, ombre


def nettoyer(im):
    """Retire les morceaux detaches de la silhouette, de moins de 12 pixels."""
    a = im.getchannel("A").load()
    px = im.load()
    vus = set()
    for y in range(im.height):
        for x in range(im.width):
            if a[x, y] and (x, y) not in vus:
                pile, bloc = [(x, y)], []
                vus.add((x, y))
                while pile:
                    u, v = pile.pop()
                    bloc.append((u, v))
                    for du in (-1, 0, 1):
                        for dv in (-1, 0, 1):
                            q = (u + du, v + dv)
                            if 0 <= q[0] < im.width and 0 <= q[1] < im.height and a[q] and q not in vus:
                                vus.add(q)
                                pile.append(q)
                if len(bloc) < 12:
                    for q in bloc:
                        px[q] = (0, 0, 0, 0)


# ---------------------------------------------------------------- les matieres
def trait(x, y, z, f, e):
    """Vrai sur une ligne sinueuse : une veine, une fissure."""
    return abs(bruit2(x * f, y * f, z * f) - 0.5) < e


def main():
    """La Main rampante : une main coupee, pale, campee sur ses doigts, le poignet dresse derriere elle."""
    PEAU = ramp("1d1a26 37323f 57525a 7b7874 9c9b8d bdbfa9 dcdfc6 f2f4df")
    CHAIR = ramp("1a0c14 3d1420 6b1f28 98352f c05a44")
    OS = ramp("2b2426 6f6353 b09f7c e2d7b0")
    ONGLE = ramp("17141c 332c33 57503f 8b8260")
    doigts, joints, ongles = [], [], []
    #        base              milieu           derniere phalange   pointe            rayon
    plans = [((-27, 44, 12), (-47, 55, 36), (-63, 29, 58), (-69, 8, 64), 8.8),
             ((-10, 48, 18), (-19, 62, 50), (-26, 33, 80), (-28, 8, 88), 9.6),
             ((9, 47, 17), (14, 60, 47), (21, 32, 75), (24, 8, 82), 9.2),
             ((26, 42, 10), (45, 51, 33), (59, 27, 52), (65, 7, 57), 7.8)]
    for a, b, c, d, r in plans:
        doigts += [cap(a, b, r * 1.05, r), cap(b, c, r, r * 0.86), cap(c, d, r * 0.86, r * 0.62), ell(b, (r * 1.10,) * 3), ell(c, (r * 0.92,) * 3)]
        joints += [(b, r), (c, r)]
        g = (d[0] * 1.02, d[1] - 9, d[2] + 4)
        ongles.append(cap((d[0], d[1] + 3, d[2] + r * 0.42), g, r * 0.46, 0.7))
    pouce = [(-24, 38, -22), (-62, 45, -14), (-86, 25, 4), (-92, 7, 13)]
    doigts += [cap(pouce[0], pouce[1], 12, 9.5), cap(pouce[1], pouce[2], 9.2, 8.2), cap(pouce[2], pouce[3], 8, 5.4), ell(pouce[1], (10,) * 3)]
    joints += [(pouce[1], 9.5), (pouce[2], 8.2)]
    ongles.append(cap((-92, 9, 17), (-94, -2, 20), 3.9, 0.7))
    paume = [cap((-18, 39, -28), (-24, 42, 10), 14), cap((0, 43, -32), (-3, 46, 15), 14.5), cap((17, 38, -28), (22, 41, 9), 13)]
    haut, coude = (17, 90, -58), (5, 54, -54)
    poignet = [cap((0, 42, -30), coude, 20, 17), cap(coude, haut, 17, 18)]
    axe = [haut[i] - coude[i] for i in range(3)]
    la = math.hypot(*axe)
    axe = [q / la for q in axe]
    tendons = [cap((p[0][0], p[0][1] + p[4] * 0.8, p[0][2]), (p[0][0] * 0.3, 60, -36), 3.4, 2.4) for p in plans]

    def au_bout(x, y, z):
        return (x - haut[0]) * axe[0] + (y - haut[1]) * axe[1] + (z - haut[2]) * axe[2]

    def coupe(x, y, z):
        """Le poignet s'arrete net, sur un bord dechire."""
        return (au_bout(x, y, z) + 1 + 9 * (bruit(x * .16 + 5, z * .16, 2) - 0.5)) * 0.8

    def peau(v, x, y, z, ns, l):
        v += 0.16 * (bruit2(x * .07, y * .07, z * .07) - 0.5)
        for j, r in joints:                               # les plis des phalanges
            dx, dy, dz = x - j[0], y - j[1], z - j[2]
            if dx * dx + dy * dy + dz * dz < (r * 1.5) ** 2 and dy > -r * .3 and abs(abs(dz * 0.8 - dy * 0.6) - 2.6) < 0.75 and abs(dx) < r * .75:
                v -= 0.17
        if y > 44 and z < 14 and trait(x, y, z, .045, .016):
            v -= 0.15                                     # les veines du dos de la main
        s = au_bout(x, y, z)
        if s > -13:
            v -= 0.20 * (s + 13) / 13 * (0.5 + bruit(x * .2, y * .2, z * .2))
        return v * 1.04 + 0.04

    def chair(v, x, y, z, ns, l):
        return v * 1.05 + 0.45 * (bruit2(x * .3, y * .3, z * .3) - 0.45)

    b0 = [haut[i] - axe[i] * 12 for i in range(3)]
    b1 = [haut[i] + axe[i] * 1 for i in range(3)]
    os_ = [cap((b0[0] - 6, b0[1], b0[2] + 2), (b1[0] - 7.5, b1[1] + 11, b1[2] + 2), 4.6, 5.2), cap((b0[0] + 7, b0[1], b0[2]), (b1[0] + 8, b1[1] + 5, b1[2]), 3.8, 4.4)]
    return Creature([
        Masse("peau", doigts + paume + poignet + tendons, 7.0, coupe=coupe, creux=[cap(b0, b1, 12.5, 13.5)], kc=1.0),
        Masse("chair", [cap(b0, haut, 13.2, 14.2)], 2, coupe=lambda x, y, z: (au_bout(x, y, z) + 4 + 4 * (bruit(x * .25, y * .25, z * .25) - 0.5)) * 0.8),
        Masse("os", os_, 1.5), Masse("ongle", ongles, 0.5)],
        {"peau": (PEAU, peau), "chair": (CHAIR, chair), "os": (OS, lambda v, x, y, z, ns, l: v * 1.25 + .05 - (.3 if trait(x, y, z, .2, .04) else 0)), "ongle": (ONGLE, lambda v, x, y, z, ns, l: v * 1.15)},
        tangage=0.62, lacet=0.30, echelle=0.80, ombre=(62, 10, 9))


def crane():
    """Le Crane mordeur : un crane sans corps, pose sur sa machoire grande ouverte, une braise dans chaque orbite."""
    OS = ramp("1c1720 3a3136 5f5349 86765f ab9a78 cdbf98 e8debb f7f2da")
    DENT = ramp("241a1c 5d4a38 97815a c9b98a ece4c2")
    NOIR = ramp("0d0a12 17111a 241922")
    FEU = ramp("7a1d12 d8481a ff9a35 ffe9a0")
    T = 0.20                                              # le crane rejete en arriere, la machoire au sol
    c, s = math.cos(T), math.sin(T)

    def h(x, y, z):
        """Un point du crane, machoire fermee, dans la pose ouverte."""
        y, z = y - 46, z + 8
        return (x, 60 + y * c + z * s, -8 - y * s + z * c)

    OR = [h(-15.5, 64, 33), h(15.5, 64, 33)]
    voute = [ell(h(0, 84, -10), (37, 33, 42)), ell(h(0, 74, -20), (35, 28, 34)), ell(h(0, 51, 22), (20, 17, 17)),
             cap(h(-24, 76, 27), h(-6, 72, 35), 6.5, 5.5), cap(h(24, 76, 27), h(6, 72, 35), 6.5, 5.5), cap(h(0, 70, 34), h(0, 58, 39), 4.2, 3.2),
             cap(h(-27, 60, 25), h(-34, 58, -2), 6.2, 4.4), cap(h(27, 60, 25), h(34, 58, -2), 6.2, 4.4),
             cap(h(-27, 60, 25), h(-14, 46, 31), 6, 5), cap(h(27, 60, 25), h(14, 46, 31), 6, 5)]
    creux = [ell(OR[0], (10.5, 9.8, 15)), ell(OR[1], (10.5, 9.8, 15)),
             cap(h(-2.6, 55, 43), h(-4.6, 48.5, 42), 2.2, 3.6), cap(h(2.6, 55, 43), h(4.6, 48.5, 42), 2.2, 3.6),
             ell(h(-43, 72, 10), (10, 14, 17)), ell(h(43, 72, 10), (10, 14, 17)), ell(h(-25, 43, 14), (6, 8, 12)), ell(h(25, 43, 14), (6, 8, 12))]
    dents, bas = [], []
    for k in range(-5, 6):
        a = k * 0.265
        r = 3.5 if abs(k) < 2 else 3.3
        x, z = 20.5 * math.sin(a), 15 + 21 * math.cos(a)
        if k != 2:                                        # une dent manque
            croc = 4.5 if abs(k) == 3 else 0
            dents.append(cap(h(x, 41, z), h(x * 1.02, 33 - croc, z + 1), r, r * (0.35 if croc else 0.75)))
        x, z = 20 * math.sin(a), 17 + 20 * math.cos(a)
        if k != -1:
            croc = 4 if abs(k) == 3 else 0
            bas.append(cap((x, 15, z), (x * 1.03, 23.5 + croc, z + .5), r, r * (0.35 if croc else 0.72)))
    machoire = [cap((-25, 14, -2), (-19, 10.5, 22), 7, 7.2), cap((25, 14, -2), (19, 10.5, 22), 7, 7.2), cap((-19, 10.5, 22), (-7, 8.5, 37), 7.2, 8),
                cap((19, 10.5, 22), (7, 8.5, 37), 7.2, 8), cap((-7, 8.5, 37), (7, 8.5, 37), 8.4), cap((-25, 15, -4), (-29, 42, -12), 8, 7), cap((25, 15, -4), (29, 42, -12), 8, 7), cap((-27, 36, -2), (-30, 64, -3), 5.5, 4), cap((27, 36, -2), (30, 64, -3), 5.5, 4), cap((-29, 42, -12), (-30, 68, -18), 7, 5), cap((29, 42, -12), (30, 68, -18), 7, 5)]

    def os_(v, x, y, z, ns, l):
        v += 0.20 * (bruit2(x * .06, y * .06, z * .06) - 0.5) + 0.10 * (bruit(x * .33, y * .33, z * .33) - 0.5)
        if trait(x + 40, y, z, .030, .0075) and y > 84:
            v -= 0.34                                     # les fissures de la voute
        if bruit(x * .16 + 3, y * .16, z * .16) > 0.80:
            v -= 0.14
        for o in OR:                                      # la braise eclaire le bord de l'orbite
            if math.dist((x, y, z), o) < 12.5 and z < o[2] - 2:
                v -= 0.10
        return v * 1.08 + 0.02

    return Creature([
        Masse("os", voute, 7, creux, 3.0), Masse("os", machoire, 6), Masse("dent", dents, 0.6), Masse("dent", bas, 0.6),
        Masse("noir", [ell((0, 43, -8), (20, 25, 13)), ell(h(0, 66, 4), (28, 14, 20))], 4),
        Masse("feu", [ell((OR[0][0] + 1.5, OR[0][1] - 1, OR[0][2] - 4.5), (3.9, 3.5, 3.5)), ell((OR[1][0] - 1.5, OR[1][1] - 1, OR[1][2] - 4.5), (3.9, 3.5, 3.5))], 0.5)],
        {"os": (OS, os_), "dent": (DENT, lambda v, x, y, z, ns, l: v * 1.2 + 0.07 + 0.12 * (bruit(x * .3, y * .3, z * .3) - .5)),
         "noir": (NOIR, lambda v, x, y, z, ns, l: v * 0.7), "feu": (FEU, lambda v, x, y, z, ns, l: 0.15 + 0.95 * max(0, ns[2]) ** 2.2)},
        tangage=0.10, lacet=0.42, echelle=0.93, ombre=(36, 3, 8))


def ame():
    """L'Ame errante : un petit spectre bleme, un suaire en lambeaux autour d'un visage creuse, qui flotte les mains tendues."""
    DRAP = ramp("16232f 28404a 41626a 63898b 8db0aa b7d2c4 d9ebd9 f4fcee")
    FACE = ramp("1b2730 47575c 84978f bfcfbb e9f2da")
    NOIR = ramp("0a0f18 121b26 1d2b36")
    LUEUR = ramp("4fb7b0 b9fff0")
    corps = [ell((0, 131, -3), (23, 25, 22)), cap((0, 138, -6), (3, 147, -17), 18, 12), cap((0, 118, -4), (0, 94, -5), 20, 21), cap((-19, 106, -2), (19, 106, -2), 11.5),
             cap((0, 94, -5), (-1, 64, -6), 21, 15.5), cap((-1, 64, -6), (-6, 40, -4), 15.5, 10), cap((-6, 40, -4), (2, 20, 0), 10, 6.2),
             cap((2, 20, 0), (18, 9, 3), 6.2, 3.8), cap((18, 9, 3), (33, 13, 3), 3.8, 2), cap((33, 13, 3), (38, 23, 2), 2, 0.8)]
    r = random.Random(8)                                  # les lambeaux du suaire
    for x, z, y0, y1, dx in ((-13, 3, 86, 45, -17), (-4, 6, 80, 32, -13), (6, 5, 80, 39, 8), (14, 0, 84, 47, 16), (-17, -8, 88, 58, -16), (17, -10, 88, 61, 15)):
        m = ((x + dx * .35 + r.uniform(-1, 1)), y0 * .45 + y1 * .55, z - 2)
        corps += [cap((x, y0, z), m, 8, 6), cap(m, (x + dx, y1, z - 5), 6, 0.8)]
    manches, mains = [], []
    for c, e, p in ((-1, (-40, 96, 14), (-41, 101, 38)), (1, (37, 84, 17), (34, 80, 42))):
        manches += [cap((c * 21, 108, 0), e, 10, 8.5), cap(e, p, 8.5, 11), cap((p[0], p[1] - 4, p[2] - 5), (p[0] + c * 3, p[1] - 27, p[2] - 12), 7.5, 1), cap((e[0], e[1] - 4, e[2]), (e[0] + c * 4, e[1] - 25, e[2] - 5), 6.5, 1)]
        q = (p[0] + 0, p[1] + 2, p[2] + 11)
        mains.append(cap(p, q, 4.5, 5.2))
        for k, (a, b) in enumerate(((-7.5, 9), (-2.7, 13), (2.5, 12.5), (7.5, 8))):
            g = (q[0] + a, q[1] + b * .62, q[2] + 8)
            mains += [cap((q[0] + a * .5, q[1] + 2, q[2] + 1), g, 2.5, 2.2), cap(g, (g[0] + a * .12, g[1] - 7.5, g[2] + 8), 2.1, 0.9)]

    def plis(x, y, z):
        """Les plis du drap : plus creux vers le bas."""
        a = math.atan2(x - 2, z + 8)
        f = min(1.0, max(0.0, (122 - y) / 45)) * min(1.0, max(0.0, (y - 22) / 25))
        return 2.7 * f * math.sin(a * 8 + y * 0.045 + 2.2 * bruit(x * .03, y * .03, z * .03)) + 0.9 * (bruit(x * .08, y * .08, z * .08) - .5)

    def drap(v, x, y, z, ns, l):
        v += 0.13 * (bruit2(x * .05, y * .035, z * .05) - 0.5)
        bas = max(0.0, (74 - y) / 74)
        v = v * (1.15 - 0.36 * bas) + 0.08 * (1 - bas)
        return v

    creux = [ell((0, 127, 21), (14.5, 19, 15))]
    yeux = [(-5.6, 131, 21), (5.6, 131, 21)]
    return Creature([
        Masse("drap", corps, 8, creux, 2.5, relief=plis, marge=4), Masse("drap", manches, 5, [ell((-41, 101, 48), (7.5, 7.5, 9)), ell((34, 80, 52), (7.5, 7.5, 9))], 1.5),
        Masse("noir", [ell((0, 127, 4), (15, 19, 8))], 1), Masse("face", mains, 2.0),
        Masse("face", [ell((0, 129, 12), (11, 13.5, 9.5)), ell((0, 119, 13), (7.8, 10, 8)), cap((-7, 136.5, 18), (7, 136.5, 18), 2.4)], 4,
              [ell(yeux[0], (3.9, 4.6, 5)), ell(yeux[1], (3.9, 4.6, 5)), ell((0, 115.5, 22), (3.7, 8, 6)), ell((-10, 123, 20), (3, 5, 5)), ell((10, 123, 20), (3, 5, 5))], 1.4),
        Masse("lueur", [ell((yeux[0][0] + .4, 130.6, 17.6), (1.35,) * 3), ell((yeux[1][0] - .4, 130.6, 17.6), (1.35,) * 3)], .3)],
        {"drap": (DRAP, drap), "noir": (NOIR, lambda v, x, y, z, ns, l: v * .8), "face": (FACE, lambda v, x, y, z, ns, l: v * 1.25 + .06 if math.hypot(x, y - 116.5) > 6 and min(math.dist((x, y), e[:2]) for e in yeux) > 3.6 or z > 30 else 0.0),
         "lueur": (LUEUR, lambda v, x, y, z, ns, l: ns[2])},
        tangage=0.12, lacet=-0.30, echelle=0.98, flotte=20, ombre=(26, 0, 5))


CREATURES = {"main": main, "crane": crane, "ame": ame}


def esquisse(nom, sortie, fond=(150, 152, 156)):
    """La creature en grand sur un fond uni : rendue trois fois plus fine, puis agrandie a la place d'une figure."""
    S, _ = rendre(nom, 3)
    S = S.crop(S.getbbox())
    k = min(880 / S.width, 1180 / S.height)
    S = S.resize((round(S.width * k), round(S.height * k)), Image.LANCZOS)
    im = Image.new("RGBA", (1024, 1536), fond + (255,))
    im.alpha_composite(S, ((1024 - S.width) // 2, (1536 - S.height) // 2))
    im.convert("RGB").save(sortie)


def ecrire(nom, sprite, ombre, sortie):
    """Le .aseprite a deux calques, Ombre et Creature, relu et compare au rendu."""
    from aseprite_io import build, work, write_manifest
    d = f"creature_code_{nom}"
    layers = []
    for n, im in (("Ombre", ombre), ("Créature", sprite)):
        png = work(d, f"{len(layers)}.png")
        im.save(png)
        layers.append(dict(name=n, png=png))
    plat = Image.alpha_composite(ombre, sprite)
    ref = work(d, "detail_ref.png")
    plat.save(ref)
    pal = sorted({c[:3] for _, c in plat.getcolors(9999) if c[3]}, key=sum)
    build(write_manifest(d, [dict(out=os.path.abspath(sortie), ref=ref, w=plat.width, h=plat.height, palette=[list(c) for c in pal], layers=layers)]))


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("creature", choices=CREATURES)
    ap.add_argument("sortie")
    ap.add_argument("--aseprite", help="ecrit aussi le .aseprite : Ombre, puis Creature")
    ap.add_argument("--esquisse", action="store_true", help="l'image de depart d'une repeinte par ComfyUI")
    a = ap.parse_args()
    if a.esquisse:
        esquisse(a.creature, a.sortie)
        raise SystemExit
    S, O = rendre(a.creature)
    Image.alpha_composite(O, S).save(a.sortie)
    b = S.getbbox()
    print(f"{a.sortie} : creature de {b[2] - b[0]} x {b[3] - b[1]}, {len({c[:3] for _, c in S.getcolors(9999) if c[3]})} couleurs")
    if a.aseprite:
        ecrire(a.creature, S, O, a.aseprite)
