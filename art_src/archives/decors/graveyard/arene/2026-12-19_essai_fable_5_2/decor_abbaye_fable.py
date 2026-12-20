"""Le decor de combat du cimetiere, l'abbaye en ruine, dessine entierement par le code (essai de Fable 5.2).

    python decor_abbaye_fable.py <decor.png> [--aseprite <decor.aseprite>]

Aucune image generee : chaque pixel des 640 x 360 est pose par ce script, avec Pillow seul. La camera est celle du
gabarit (decor_gabarit.py) et la composition celle du plan valide (decor_graveyard_abbaye.py) : la facade au fond, a
Z_MUR rayons de l'arc, la lune derriere sa rosace, quatre piliers rompus, des tombes au pied du mur et aux coins.

La lumiere se calcule : un point du sol est eclaire si le rayon qui monte vers la lune passe par une ouverture du
mur, ou par-dessus, et ne rencontre ni pilier ni tombe. La rosace se dessine ainsi sur les dalles, et chaque objet
porte son ombre. Un objet tient dans un calque, avec sa lumiere et son ombre portee : le masquer le retire en
entier, ombre comprise, et montre le dallage eclaire derriere lui. Le dallage, lui, est peint eclaire partout.

Les couleurs viennent de quelques rampes, des bleus nuit a l'ivoire de la lune : aucun degrade continu, aucun
lissage. Voir ../docs/workflow_decor.md, « Les decors d'arene de combat ».
"""
import argparse
import bisect
import math
import os
import random

from PIL import Image, ImageChops, ImageDraw

import decor_gabarit as dg
from aseprite_io import build, check_independent, work, write_manifest

W, H = 640, 360
CX = W / 2
cam = dg.Camera(W)
Z_MUR = 5.0                      # la profondeur de la facade, en rayons de l'arc
PIED = round(cam.y(Z_MUR))       # son pied a l'ecran : y = 134
U = 60                           # une unite de la facade du plan, en pixels
ECH_MUR = cam.px(1, Z_MUR)       # un rayon de l'arc au pied du mur, en pixels
LUNE = 0.9                       # la pente des rayons du plan
PENTE = LUNE * U / ECH_MUR       # la meme, en rayons de hauteur par rayon de profondeur
ROSE_H, ROSE_R = 94, 23          # la rosace : la hauteur de son centre au-dessus du pied, son rayon
LUNE_XY = (CX, PIED - ROSE_H)
HORIZON = cam.horizon            # y = 60
FUITE = cam._f / 3               # la focale sur la grille : l'ecrasement d'un cercle pose au sol en decoule
SURFACES = ("Ciel", "Lande", "Dallage")


def rampe(s):
    return [tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) for c in s.split()]


CIEL = rampe("0b1427 0f1c34 152843 1c3653 264764 335c76 487686 6a9598 94b6a7 bfd5b5 e4ecc8")
ASTRE = rampe("d6d2a8 ebe6c2 f8f5de")
NUAGE = rampe("111e36 18294a 21395a 2f506c 4a7284 7fa39c b4cdb0")
PIERRE = rampe("111929 1a2538 243247 2f4055 3c5063 4b6272 5e7883 7b9596 a3b9a8 cfdcbc")
SOL = rampe("1d2c3a 263946 30484f 3d595d 4d6d67 628478 7c9d8a 98b69b b5cdaa d3e1bd")
HERBE = rampe("14262c 1c3736 274d40 38664a 53835a 7aa16b a6c387")
LIERRE = rampe("11222a 183333 21473c 305f48 477a55 6e9b67")
LANDE = rampe("2b4759 385b6b 4a717c 618a8a 7fa496 a1bda4")
PALETTE = CIEL + ASTRE + NUAGE + PIERRE + SOL + HERBE + LIERRE + LANDE


def ton(r, v):
    return r[max(0, min(len(r) - 1, int(round(v))))] + (255,)


def calque():
    return Image.new("RGBA", (W, H), (0, 0, 0, 0))


# ---------------------------------------------------------------- le bruit
_alea = random.Random(1911)
_P = list(range(256))
_alea.shuffle(_P)
_P += _P


def case(i, j, k=0):
    """Une valeur de 0 a 1 propre a une case : une pierre du mur, une dalle du sol."""
    return _P[_P[_P[i & 255] + (j & 255)] + (k & 255)] / 255.0


def vn(x, y, k=0):
    i, j = math.floor(x), math.floor(y)
    u, v = x - i, y - j
    u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    a, b, c, d = case(i, j, k), case(i + 1, j, k), case(i, j + 1, k), case(i + 1, j + 1, k)
    return a + (b - a) * u + (c - a + (a - b + d - c) * u) * v


def fbm(x, y, octaves=3, k=0):
    s = t = 0.0
    a = 1.0
    for n in range(octaves):
        s += a * vn(x, y, k + n)
        t += a
        x, y, a = x * 2 + 17.3, y * 2 + 5.1, a * 0.5
    return s / t


def pas(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


# ---------------------------------------------------------------- la facade, en pixels autour de son axe
BAIES = ((-294, True), (-243, False), (-168, True), (-117, True), (117, True), (168, False), (243, True), (294, True))
PETITES = (-57, 57)
PORTAIL = (22, 65)               # sa demi-largeur, la hauteur de sa pointe


def _faite(X):
    """Le haut du mur, rompu par marches : le pignon au centre, les murs bas qui s'ecroulent vers les bords."""
    q = math.floor(X / 7) * 7 + 3.5
    a = abs(q)
    if a < 7:
        h = 126
    elif a < 81:
        h = 127 - 0.52 * a
        if q > 30:
            h -= 20 + 12 * vn(q / 14, 0.5, 41)      # l'epaule droite du pignon est tombee
        elif -72 < q < -52:
            h -= 9
    elif a < 91:
        h = 78 if q < 0 else 55                      # les contreforts
    else:
        h = (88 - 0.1 * a if q < 0 else 76 - 0.08 * a) + 48 * (fbm(q / 40, 8.3, 3, 43) - 0.5)
        if -162 < q < -138 or 196 < q < 218:
            h += 20                                  # deux moignons plus hauts
        if 258 < q < 286:
            h = 20 + 10 * vn(q / 9, 2.5, 44)         # la breche
        h = max(h, 18)
    return round(h / 3) * 3 + (1 if case(int(X), 5, 42) > 0.82 else 0)


FAITE = [_faite(x + 0.5 - CX) for x in range(W)]


def faite(X):
    return FAITE[max(0, min(W - 1, int(X + CX)))]


def ogive(dx, h, demi, bas, pointe):
    if dx > demi or h < bas or h > pointe:
        return False
    depart = pointe - 1.45 * demi
    return h <= depart or math.hypot(dx + demi * 0.55, h - depart) <= demi * 1.55


def baie(X, h):
    """Le numero de l'ouverture ou tombe ce point du mur (0 : aucune) : 1 le portail, 2 et 3 les petites, puis les baies."""
    if ogive(abs(X), h, PORTAIL[0], 0, PORTAIL[1]):
        return 1
    for n, c in enumerate(PETITES):
        if ogive(abs(X - c), h, 8.5, 6, 49):
            return 2 + n
    for n, (c, meneau) in enumerate(BAIES):
        dx = abs(X - c)
        if dx <= 15 and ogive(dx, h, 15, 13, 61):
            if meneau and (dx < 1.3 and h < 46 or h > 44 and abs(math.hypot(dx - 7.4, h - 40) - 8.6) < 1.0 and h < 53):
                return 0                             # le meneau et ses deux petits arcs
            return 4 + n
    return 0


def centre_baie(n):
    return 0 if n == 1 else PETITES[n - 2] if n < 4 else BAIES[n - 4][0]


def rose(X, h):
    """0 hors de la rosace, 1 dans une de ses lumieres, 2 sur la pierre de son remplage."""
    dx, dy = X, h - ROSE_H
    r = math.hypot(dx, dy)
    if r >= ROSE_R:
        return 0
    if r < 4.3:
        return 1 if r < 1.7 else 2
    a = math.atan2(dy, dx)
    pas_a = math.pi / 4
    if abs(r * math.sin(a - round(a / pas_a) * pas_a)) < 1.1 or abs(r - 12.2) < 1.2:
        return 2
    if r > 13.4:                                     # le haut de chaque lumiere est arrondi
        am = (math.floor(a / pas_a) + 0.5) * pas_a
        if math.hypot(dx - 16.4 * math.cos(am), dy - 16.4 * math.sin(am)) > 6.7:
            return 2
    return 1


def lune_voit(lat, z, haut=0.0):
    """La lune eclaire-t-elle ce point, a `haut` rayons au-dessus du sol ? Seul le mur lui fait de l'ombre ici."""
    if z >= Z_MUR:
        return True
    X, h = lat * ECH_MUR, haut * ECH_MUR + (Z_MUR - z) * LUNE * U
    return h >= faite(X) or rose(X, h) == 1 or baie(X, h) > 0


# ---------------------------------------------------------------- le ciel
def peindre_ciel():
    im = Image.new("RGBA", (W, H), CIEL[6] + (255,))
    px = im.load()
    for y in range(72):
        for x in range(W):
            v = 0.2 + 5.7 * min(1.0, y / 60) ** 1.15 + 1.4 * (fbm(x / 80, y / 9, 3, 20) - 0.5)
            d = math.hypot(x + 0.5 - LUNE_XY[0], y + 0.5 - LUNE_XY[1])
            g = max(0.0, 1 - d / 112)
            v += 10.5 * g ** 1.9 + 3.0 * g * (fbm(x / 19, y / 19, 2, 23) - 0.5)
            px[x, y] = ton(CIEL, min(v, 10))
    return im


def peindre_etoiles(ciel):
    im, alea, src = calque(), random.Random(7), ciel.load()
    px = im.load()
    for _ in range(170):
        x, y = alea.randrange(W), alea.randrange(52)
        if src[x, y][:3] in CIEL[:3]:
            px[x, y] = CIEL[alea.choice((6, 7, 7, 8, 9))] + (255,)
    return im


def peindre_lune():
    im = calque()
    px = im.load()
    cx, cy = LUNE_XY
    for y in range(int(cy) - 27, int(cy) + 28):
        for x in range(int(cx) - 27, int(cx) + 28):
            r = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            if r < 25.5:
                mer = fbm((x - cx) / 9, (y - cy) / 9, 3, 50)
                px[x, y] = ton(ASTRE, 2 if r < 24 and mer < 0.42 else 0 if mer > 0.6 else 1)
    return im


def peindre_nuages(k, ech, seuil, haut, bas):
    """Des bancs etires : le coeur est sombre, le bord tourne vers la lune s'allume."""
    im = calque()
    px = im.load()

    def banc(x, y):
        return fbm(x / ech, y / (ech / 5.0), 4, k) - 0.15 * pas(bas - 14, bas, y) - 0.1 * pas(haut + 8, haut, y)

    for y in range(haut, bas):
        for x in range(W):
            d = math.hypot(x + 0.5 - LUNE_XY[0], y + 0.5 - LUNE_XY[1])
            if d < 31:
                continue
            c = banc(x, y)
            if c <= seuil:
                continue
            tx, ty = (LUNE_XY[0] - x) / d, (LUNE_XY[1] - y) / d
            if d < 150 and banc(x + 1.6 * tx, y + 1.6 * ty) <= seuil:
                px[x, y] = ton(NUAGE, 6 if d < 58 else 5 if d < 100 else 4)
            else:
                px[x, y] = ton(NUAGE, (2 if d < 140 else 1) - (1 if c - seuil > 0.075 else 0) + (1 if banc(x, y - 2.2) <= seuil else 0))
    return im


# ---------------------------------------------------------------- la lande, derriere le mur
def peindre_lande():
    """Le cimetiere continue derriere la facade : une lande claire sous la lune, des collines sur l'horizon."""
    im = calque()
    px = im.load()
    for x in range(W):
        crete = 58.5 - 7 * fbm(x / 70, 1.7, 3, 30) + 3 - (2 if case(x // 3, 3, 31) > 0.8 else 0)
        for y in range(int(crete), H):
            if y < 61:
                px[x, y] = ton(CIEL, 3 + (1 if y - crete > 2.5 + 2 * vn(x / 9, 4, 32) else 0))
                continue
            z = cam.z(min(y, PIED + 6) + 0.5)
            lat = cam.lateral(x + 0.5, z)
            v = 4.4 - 3.1 * (y - 60) / 74 + 2.2 * (fbm(lat * 0.7, math.log(z) * 5, 3, 33) - 0.5)
            v += 0.9 * max(0.0, 1 - abs(x - CX) / 46)          # le reflet de la lune
            if abs(lat - 0.16 * math.sin(z * 0.55)) < 0.2 + 0.012 * z:
                v += 1.0                             # l'allee qui s'en va du portail
            px[x, y] = ton(LANDE, max(0, min(5, v)) if y <= PIED + 2 else 0)
    return im


def peindre_cypres():
    """Des cypres sur l'horizon, a contre-jour."""
    im, alea = calque(), random.Random(15)
    px = im.load()
    x = 6
    while x < W - 4:
        x += alea.choice((4, 5, 7, 9, 14, 23, 31))
        h, y0 = alea.randint(8, 16), 61 + alea.randint(-1, 1)
        if abs(x - CX) < 36:
            continue                                 # rien devant la lune
        for k in range(h):
            f = k / h
            demi = 0.5 + 1.2 * math.sin(min(1.0, 0.15 + f) * math.pi) ** 0.7
            for i in range(-2, 3):
                if abs(i) <= demi and 0 <= x + i < W:
                    vers = (1 if x < CX else -1) * i
                    px[x + i, y0 - k] = ton(CIEL, 3 if vers >= demi - 1 and abs(x - CX) < 230 else 2 if (i + k) % 3 else 1)
    return im


def peindre_tombes_lointaines():
    im, alea = calque(), random.Random(12)
    d = ImageDraw.Draw(im)
    semis = sorted(((5.7 + 24 * alea.random() ** 2.2, alea.uniform(-0.62, 0.62), alea.random()) for _ in range(64)), reverse=True)
    for z, f, nature in semis:
        x, y = cam.sol(f * z, z)
        h = cam.px(alea.uniform(0.2, 0.34), z)
        l = max(2, round(h * 0.5))
        x, y, h = round(x), round(y), max(3, round(h))
        corps, lisere = ton(PIERRE, 3 if z < 9 else 4), ton(PIERRE, 7)
        d.line([(x - l, y), (x + l, y)], fill=ton(LANDE, 0))
        if nature < 0.42 and h >= 6:                 # une croix
            bras = max(2, round(h * 0.3))
            d.line([(x, y - h), (x, y - 1)], fill=corps, width=1 if h < 13 else 2)
            d.line([(x - bras, y - round(h * 0.68)), (x + bras, y - round(h * 0.68))], fill=corps, width=1 if h < 13 else 2)
            d.point((x, y - h), fill=lisere)
        else:
            g, dr = x - l // 2, x + l // 2
            d.rectangle([g, y - h + 2, dr, y - 1], fill=corps)
            d.line([(g + 1, y - h + 1), (dr - 1, y - h + 1)], fill=corps if l > 4 else lisere)
            if l > 4:
                d.line([(g + 2, y - h), (dr - 2, y - h)], fill=lisere)
                d.line([(dr, y - h + 2), (dr, y - 2)] if x < CX else [(g, y - h + 2), (g, y - 2)], fill=ton(PIERRE, 5))
    return im


# ---------------------------------------------------------------- la facade
def grille_mur():
    """Pour chaque pixel au-dessus du pied : 0 le ciel par-dessus le mur, 1 la pierre, 3 une lumiere de la rosace,
    4 son remplage, 10 + n l'ouverture n."""
    g = []
    for y in range(PIED):
        h, ligne = PIED - y - 0.5, []
        for x in range(W):
            X = x + 0.5 - CX
            if h >= FAITE[x]:
                ligne.append(0)
                continue
            r = rose(X, h)
            n = 0 if r else baie(X, h)
            ligne.append(2 + r if r else 10 + n if n else 1)
        g.append(ligne)
    return g


def assises(alea):
    """Les rangs de pierres du mur : la hauteur de chacun et ses joints."""
    rangs, de = [], []
    h = 0
    while h < 150:
        e = alea.choice((5, 6, 6, 7, 7, 8))
        joints, x = [], -340 - alea.uniform(0, 14)
        while x < 340:
            joints.append(x)
            x += alea.choice((9, 11, 12, 14, 16, 19))
        de += [len(rangs)] * e
        rangs.append((h, joints))
        h += e
    return rangs, de


def peindre_facade(G):
    im, rosace = calque(), calque()
    px, pr = im.load(), rosace.load()
    rangs, de = assises(random.Random(3))

    def g(x, y):
        return G[y][x] if 0 <= x < W and 0 <= y < PIED else (0 if y < 0 else 1)

    for y in range(PIED):
        h = PIED - y - 0.5
        for x in range(W):
            c = G[y][x]
            X = x + 0.5 - CX
            vers = 1 if X < 0 else -1
            d_lune = math.hypot(X, h - ROSE_H)
            if c == 0 or c == 3:
                continue
            if c >= 10:                              # une ouverture : on y voit l'epaisseur du mur
                cb = centre_baie(c - 10)
                if c != 11 and g(x, y + 1) == 1:
                    px[x, y] = ton(PIERRE, 8)        # l'appui, eclaire par-dessus
                elif cb == 0:
                    if g(x - 1, y) == 1 or g(x + 1, y) == 1:
                        px[x, y] = ton(PIERRE, 6)
                else:
                    cote = -1 if cb < 0 else 1
                    if any(g(x + cote * k, y) == 1 for k in range(1, 2 + (abs(cb) > 100) + (abs(cb) > 230))):
                        px[x, y] = ton(PIERRE, 6 if g(x + cote, y) == 1 else 5)
                continue
            if c == 4:                               # le remplage de la rosace, a contre-jour
                bord = any(g(x + i, y + j) == 3 for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))
                pr[x, y] = ton(PIERRE, 6 if bord else 4)
                continue
            rg = de[int(h)]
            joints = rangs[rg][1]
            b = bisect.bisect_right(joints, X) - 1
            v = 4.15 + 2.6 * (fbm(X / 52, h / 34, 3, 40) - 0.5) + 1.5 * max(0.0, 1 - d_lune / 58)
            a = case(rg, b, 45)
            v += -0.85 if a < 0.15 else 0.85 if a > 0.86 else 0
            if h - rangs[rg][0] < 1 and case(rg, b, 46) < 0.5 or X - joints[b] < 1 and case(rg, b, 47) < 0.42:
                v -= 1.0                             # un joint creuse
            elif rg + 1 < len(rangs) and rangs[rg + 1][0] - h < 1 and case(rg, b, 48) < 0.16:
                v += 0.8
            if case(rg, b, 49) > 0.975 and 1 < h - rangs[rg][0] < 5 and 2 < X - joints[b] < 6:
                v = 1.0                              # un trou de boulin
            aX = abs(X)
            if 81 <= aX < 91:
                v += 0.75                            # les contreforts avancent
            elif 91 <= aX < 93:
                v -= 0.9
            if h < 5:
                v -= 0.7 - 0.5 * fbm(X / 8, 0, 2, 51)
            elif h < 6 or 13 <= h < 14 or (aX < 81 and 68 <= h < 69):
                v += 0.9                             # le socle et les bandeaux
            elif 12 <= h < 13 or (aX < 81 and 67 <= h < 68):
                v -= 0.7
            if ROSE_R <= d_lune < ROSE_R + 2.6:
                v += 1.6                             # la moulure de la rosace
            elif any(g(x + i, y + j) >= 10 for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1), (2, 0), (-2, 0), (0, 2), (0, -2), (1, 1), (-1, 1), (1, -1), (-1, -1))):
                v += 0.9                             # les claveaux d'une ouverture
            v = max(1.0, min(6.0, v))
            if h < 2 + 9 * fbm(X / 13, 0.5, 2, 52) - 3 and g(x, y - 1) != 0:
                px[x, y] = ton(HERBE, 1.2 + (0.8 if case(x // 2, y, 53) > 0.6 else 0))
                continue
            if g(x, y - 1) == 0:                     # le lisere de lune, sur la crete
                v = 9 if d_lune < 62 else 8 if d_lune < 170 else 7
            elif g(x, y - 2) == 0:
                v += 1.4 if d_lune < 170 else 0.8
            elif g(x + vers, y) == 0:
                v = 7 if d_lune < 120 else 6
            px[x, y] = ton(PIERRE, v)
    return im, rosace


# ---------------------------------------------------------------- les objets debout
class Objet:
    """Un objet pose sur le sol : son calque, sa silhouette, et ce qu'il faut pour projeter son ombre."""

    def __init__(self, nom, im, x, y, z, demi, haut, masque=None):
        self.nom, self.im, self.x, self.y, self.z = nom, im, x, y, z
        self.lat = cam.lateral(x, z)
        self.ech = cam.px(1, z)
        self.demi, self.haut = demi / self.ech, haut / self.ech
        self.masque = masque or im.getchannel("A")
        self.m = self.masque.load()

    def ombre(self, lat, z):
        """0 : rien ; 1 : son ombre portee ; 2 : l'ombre de contact, a son pied."""
        dz, dl = self.z - z, lat - self.lat
        if dz < -0.05 or abs(dl) > self.demi * 1.3:
            return 0
        if dz < 0.09 and (dl / (self.demi * 1.25)) ** 2 + ((dz - 0.02) / 0.07) ** 2 < 1:
            return 2
        hh = dz * PENTE
        if dz <= 0 or hh > self.haut or abs(dl) > self.demi:
            return 0
        sx, sy = int(self.x + dl * self.ech), int(self.y - hh * self.ech - 0.5)
        return 1 if 0 <= sx < W and 0 <= sy < H and self.m[sx, sy] else 0


def masque(dessine, k=4):
    """Une silhouette nette : la forme est tracee k fois plus grande, puis ramenee sur la grille."""
    grand = Image.new("L", (W * k, H * k), 0)
    dessine(ImageDraw.Draw(grand), k)
    return grand.resize((W, H), Image.BOX).point(lambda a: 255 if a >= 128 else 0)


def decale(m, dx, dy=0):
    out = Image.new("L", m.size, 0)
    out.paste(m, (dx, dy))
    return out


def tailler(face, x, y, z, ton_face, graine, epais, mousse=1.0, grave=None):
    """Peint une pierre dressee d'apres sa silhouette de face : son flanc du cote du centre, son lisere la ou la lune
    l'atteint, sa mousse au pied, et ce qui y est grave."""
    cote = 1 if x < CX else -1                       # le flanc que la camera voit regarde le centre
    tout = face
    for k in range(1, epais + 1):
        tout = ImageChops.lighter(tout, decale(face, k * cote))
    im = calque()
    px, f, t = im.load(), face.load(), tout.load()
    x0, y0, x1, y1 = tout.getbbox()
    lat, ech = cam.lateral(x, z), cam.px(1, z)
    for yy in range(y0, y1):
        haut = (y - yy) / ech
        eclaire = lune_voit(lat, z, haut)
        for xx in range(x0, x1):
            if not t[xx, yy]:
                continue
            dessus = yy == 0 or not t[xx, yy - 1]
            if not f[xx, yy]:                        # le flanc
                v = max(ton_face + 3.6, 7.4) if dessus and eclaire else ton_face + (2.3 if eclaire else 1.0)
            else:
                v = ton_face + 2.2 * (fbm(xx / 8, yy / 8, 2, graine) - 0.5) + 0.5 * min(1.0, (y - yy) / max(1, y - y0))
                if grave and grave(xx, yy):
                    v -= 1.5
                elif grave and grave(xx, yy - 1):
                    v += 0.5
                if dessus:
                    v = max(ton_face + 3.4, 7.0) if eclaire else ton_face + 1.3
                elif xx - cote >= 0 and xx - cote < W and not t[xx - cote, yy]:
                    v -= 0.9                         # l'arete du cote de l'ombre
                elif case(xx, yy, graine) > 0.972:
                    v -= 1.0
            if y - yy <= 1:
                v -= 0.8
            lichen = (y - yy) < 3.2 * mousse * (0.4 + 1.6 * vn(xx / 3.0, graine, graine)) or (
                f[xx, yy] and not dessus and fbm(xx / 4, yy / 4, 2, graine + 9) > 0.86 - 0.04 * mousse)
            px[xx, yy] = ton(HERBE, 1.2 + (v - ton_face) * 0.9 + (1.2 if eclaire and dessus else 0)) if lichen else ton(PIERRE, v)
    return im, tout


def stele(nom, x, y, h, l, penche, forme, ton_face, graine):
    z = cam.z(y)

    def trace(d, k):
        pts, hs = [(x - l / 2, y)], h - l / 2
        if forme == "ogive":
            hs = h - l * 0.7
            pts += [(x - l / 2 + penche * hs, y - hs), (x + penche * h, y - h), (x + l / 2 + penche * hs, y - hs)]
        elif forme == "epaules":
            hs = h - l * 0.62
            pts += [(x - l / 2 + penche * hs, y - hs), (x - l * 0.3 + penche * hs, y - hs)]
            pts += [(x + penche * (hs + l * 0.3) - math.cos(a * math.pi / 12) * l * 0.3, y - hs - l * 0.3 - math.sin(a * math.pi / 12) * l * 0.3) for a in range(13)]
            pts += [(x + l * 0.3 + penche * hs, y - hs), (x + l / 2 + penche * hs, y - hs)]
        else:
            pts += [(x + penche * hs - math.cos(a * math.pi / 14) * l / 2, y - hs - math.sin(a * math.pi / 14) * l / 2) for a in range(15)]
        d.polygon([(px_ * k, py_ * k) for px_, py_ in pts + [(x + l / 2, y)]], fill=255)

    def grave(xx, yy):
        u, v = xx + 0.5 - x - penche * (y - yy), (y - yy) / h
        if l < 11:
            return abs(u) < l * 0.22 and int(v * h) in (int(h * 0.45), int(h * 0.62))
        if abs(u) < 0.6 and 0.56 < v < 0.84 or abs(u) < l * 0.17 and abs(v - 0.74) * h < 0.6:
            return True                              # une petite croix
        return 0.2 < v < 0.5 and int(v * h) % 3 == 0 and abs(u) < l * (0.3 - 0.08 * (int(v * h) % 2))

    im, tout = tailler(masque(trace), x, y, z, ton_face, graine, max(1, round(l * 0.17)), grave=grave)
    return Objet(nom, im, x, y, z, l / 2 + 1, h, tout)


def croix(nom, x, y, h, penche, ton_face, graine):
    """Une croix celte : le montant, les bras, l'anneau, le socle a deux marches."""
    z = cam.z(y)
    t, bras, cy = h * 0.12, h * 0.29, h * 0.7

    def trace(d, k):
        def poly(pts):
            d.polygon([((x + u + penche * v) * k, (y - v) * k) for u, v in pts], fill=255)
        poly([(-h * 0.24, 0), (h * 0.24, 0), (h * 0.24, h * 0.07), (-h * 0.24, h * 0.07)])
        poly([(-h * 0.17, h * 0.07), (h * 0.17, h * 0.07), (h * 0.17, h * 0.13), (-h * 0.17, h * 0.13)])
        poly([(-t * 0.62, h * 0.13), (t * 0.62, h * 0.13), (t * 0.46, h), (-t * 0.46, h)])
        poly([(-bras, cy - t * 0.5), (bras, cy - t * 0.5), (bras, cy + t * 0.5), (-bras, cy + t * 0.5)])
        ax, ay, r = (x + penche * cy) * k, (y - cy) * k, bras * 0.74 * k
        d.ellipse([ax - r, ay - r, ax + r, ay + r], outline=255, width=max(1, round(t * 0.55 * k)))

    def grave(xx, yy):
        u, v = xx + 0.5 - x - penche * (y - yy), y - yy
        return h > 60 and (abs(math.hypot(u, v - cy) - t * 0.42) < 0.6 or (abs(u) < 0.6 and h * 0.2 < v < cy - t) and int(v) % 4 < 2)

    im, tout = tailler(masque(trace), x, y, z, ton_face, graine, max(1, round(t * 0.24)), mousse=0.8, grave=grave)
    return Objet(nom, im, x, y, z, h * 0.25, h, tout)


def bloc(nom, x, y, l, h, p, ton_face, graine):
    """Une pierre tombee du mur : sa face, son dessus eclaire, son flanc."""
    z = cam.z(y)
    cote = 1 if x < CX else -1
    fuite = (CX - x) / (y - HORIZON)                 # le dessus fuit vers le point de fuite

    def trace_face(d, k):
        d.polygon([((x - l / 2) * k, y * k), ((x + l / 2) * k, y * k), ((x + l / 2) * k, (y - h) * k), ((x - l / 2) * k, (y - h) * k)], fill=255)

    def trace_tout(d, k):
        trace_face(d, k)
        d.polygon([((x - l / 2) * k, (y - h) * k), ((x + l / 2) * k, (y - h) * k), ((x + l / 2 + fuite * p) * k, (y - h - p) * k), ((x - l / 2 + fuite * p) * k, (y - h - p) * k)], fill=255)
        s = x + cote * l / 2
        d.polygon([(s * k, y * k), (s * k, (y - h) * k), ((s + fuite * p) * k, (y - h - p) * k), ((s + fuite * p) * k, (y - p) * k)], fill=255)

    face, tout = masque(trace_face), masque(trace_tout)
    s = x + cote * l / 2
    im = calque()
    px, f, t = im.load(), face.load(), tout.load()
    x0, y0, x1, y1 = tout.getbbox()
    eclaire = lune_voit(cam.lateral(x, z), z, h / cam.px(1, z))
    for yy in range(y0, y1):
        for xx in range(x0, x1):
            if not t[xx, yy]:
                continue
            if f[xx, yy]:
                v = ton_face + 2.0 * (fbm(xx / 7, yy / 7, 2, graine) - 0.5) - (0.8 if y - yy <= 1 else 0)
                if yy - 1 >= 0 and not f[xx, yy - 1]:
                    v = ton_face + 2.2
                if (y - yy) < 2.5 * vn(xx / 3.0, graine, graine + 2):
                    px[xx, yy] = ton(HERBE, 1.4)
                    continue
            elif yy < y - h:                         # le dessus
                v = (8.2 if eclaire else ton_face + 1.4) + 1.2 * (fbm(xx / 5, yy / 3, 2, graine + 1) - 0.5)
                if fbm(xx / 4, yy / 2.5, 2, graine + 5) > 0.66:
                    px[xx, yy] = ton(HERBE, 4.4 if eclaire else 2)
                    continue
            else:
                v = ton_face + 1.2
            if not f[xx, yy] and fuite and cote * (xx + 0.5 - s) > 0 and yy + 0.5 > y - h - (xx + 0.5 - s) / fuite:
                v = ton_face + 1.2                   # le flanc, sous l'arete du dessus
            px[xx, yy] = ton(PIERRE, v)
    return Objet(nom, im, x, y, z, l / 2 + 1, h, tout)


def pilier(nom, lat, z, haut, graine, ton_face, casse):
    """Un pilier rompu de la nef : son socle carre, son tore, son fut cannele fait de tambours. La lune est derriere
    lui, vers le centre : elle ourle ce bord-la, l'autre ne recoit que le reflet du sol."""
    R, alea = 0.105, random.Random(graine)
    xc, yg, r, hp = cam.x(lat, z), cam.y(z), cam.px(0.105, z), cam.px(haut, z)
    cote = 1 if xc < CX else -1
    im = calque()
    d = ImageDraw.Draw(im)
    a, hs = 1.3 * R, 0.5 * R

    def P(l, zz, hh=0.0):
        return cam.x(l, zz), cam.y(zz) - cam.px(hh, zz)

    fl = lat + a * cote
    d.polygon([P(fl, z - a), P(fl, z + a), P(fl, z + a, hs), P(fl, z - a, hs)], fill=ton(PIERRE, ton_face + 1.6))
    d.polygon([P(lat - a, z - a, hs), P(lat + a, z - a, hs), P(lat + a, z + a, hs), P(lat - a, z + a, hs)], fill=ton(PIERRE, 8))
    g, dr = P(lat - a, z - a), P(lat + a, z - a, hs)
    px = im.load()
    for yy in range(round(dr[1]), round(g[1]) + 1):   # la face du socle, avec son grain
        for xx in range(max(0, round(g[0])), min(W, round(dr[0]) + 1)):
            v = ton_face - 0.5 + 1.8 * (fbm(xx / 9, yy / 5, 2, graine + 4) - 0.5)
            if yy == round(dr[1]):
                v = 7
            elif yy >= round(g[1]) - 1:
                v -= 0.9
            px[xx, yy] = ton(HERBE, 1.6) if g[1] - yy < 5 * vn(xx / 4.0, graine, graine + 6) - 1 else ton(PIERRE, v)
    ys = yg - cam.px(hs, z)                           # le dessus du socle, au centre du fut
    th = max(2, round(0.3 * r))
    joints, hj = [], ys - th
    while hj > yg - hp:
        hj -= alea.uniform(1.25, 1.85) * r
        joints.append(hj)
    for xi in range(max(0, math.ceil(xc - 1.16 * r)), min(W, math.floor(xc + 1.16 * r) + 1)):
        u = (xi + 0.5 - xc) / r
        ut = u / 1.16
        e = r * (ys - HORIZON) / FUITE
        yt = ys + 1.16 * e * math.sqrt(max(0.0, 1 - ut * ut))
        s = ut * cote
        for yy in range(round(yt) - th, round(yt) + 1):   # le tore
            if 0 <= yy < H:
                v = ton_face + (3.2 if s > 0.8 else 1.6 if s > 0.45 else 0.5 if s > -0.5 else 0.9)
                px[xi, yy] = ton(PIERRE, v + (1.2 if yy == round(yt) - th else -0.6 if yy == round(yt) else 0))
        if abs(u) >= 1:
            continue
        su = math.sqrt(1 - u * u)
        yb = ys - th + e * su
        marche = casse * (0.5 + 0.5 * u * (1 if graine % 2 else -1))
        haut_px = yg - hp + round((marche + 5 * vn(u * 2.2, graine, graine + 1)) / 3) * 3
        s = u * cote
        th_a = math.asin(u)
        cannelure = r * su * math.pi / 9 >= 2.6 and ((th_a / math.pi * 9 + 0.5) % 1)
        for yy in range(max(0, round(haut_px)), min(H, round(yb) + 1)):
            plat = yy - r * (yy - HORIZON) / FUITE * su
            v = ton_face + (3.7 if s > 0.9 else 2.3 if s > 0.72 else 1.1 if s > 0.45 else 0.3 if s > 0.1 else -0.3 if s > -0.45 else -0.9 if s > -0.86 else 0.2)
            v += 1.8 * (fbm(xi / 12, yy / 19, 3, graine + 2) - 0.5)
            if cannelure is not False:
                v += -0.6 if cannelure < 0.24 else 0.3 if cannelure > 0.84 else 0
            jj = min((abs(plat - j), plat - j) for j in joints) if joints else (9, 9)
            if jj[0] < 0.5:
                v -= 1.3
            elif 0.5 <= jj[1] < 1.5:
                v += 0.5
            if yy == round(haut_px):
                v = 9
            elif yy == round(haut_px) + 1:
                v += 1.6
            elif case(xi, yy, graine) > 0.988:
                v -= 1.2
            bas = yb - yy
            if s < 0.35 and bas < r * (0.5 + 2.4 * fbm(xi / 5, yy / 9, 2, graine + 3)) - r * 0.9:
                px[xi, yy] = ton(HERBE, 1.4 + (v - ton_face) * 0.8)
            else:
                px[xi, yy] = ton(PIERRE, v)
    return Objet(nom, im, xc, yg, z, 1.3 * r, hp)


# ---------------------------------------------------------------- le dallage et sa lumiere
def dallage(alea):
    """Les rangs de dalles, du joueur vers le mur : la profondeur de chaque rang et ses joints."""
    rangs, z = [], 0.95
    while z < Z_MUR + 0.3:
        joints, l = [], -5.2 - alea.uniform(0, 0.5)
        while l < 5.2:
            joints.append(l)
            l += alea.uniform(0.4, 0.82)
        rangs.append((z, joints))
        z += alea.uniform(0.3, 0.46)
    return rangs


# des dalles funeraires, prises dans le sol : le milieu de leur bord proche, leur largeur, leur longueur
FUNERAIRES = ((-0.62, 1.86, 0.3, 0.52), (0.72, 1.6, 0.3, 0.5), (-1.02, 2.72, 0.32, 0.56), (1.0, 3.0, 0.32, 0.56))


def matiere_sol(x, y, rangs, depuis, funeraires=True):
    """La matiere du sol en ce pixel, lumiere a part : (la rampe, le ton sans lumiere, le numero de la dalle funeraire)."""
    z = cam.z(y + 0.5)
    lat = cam.lateral(x + 0.5, z)
    ech = cam.px(1, z)
    trait = 0.5 + 0.45 * (y - PIED) / (H - PIED)
    for n, (lf, zf, lf_l, lf_p) in enumerate(FUNERAIRES if funeraires else ()):
        if abs(lat - lf) <= lf_l / 2 and zf <= z <= zf + lf_p:
            u, v = (lat - lf) / lf_l + 0.5, (z - zf) / lf_p
            bord = min(u, 1 - u) * lf_l * ech < trait + 0.3 or abs(y + 0.5 - cam.y(zf)) < trait + 0.3 or abs(y + 0.5 - cam.y(zf + lf_p)) < trait + 0.3
            t = 0.3 + 1.6 * (fbm(lat * 7, z * 7, 2, 77 + n) - 0.5)
            gras = max(0.8, 0.0045 * ech)
            if bord:
                t = -2.0
            elif abs(u - 0.5) * lf_l * ech < gras and 0.16 < v < 0.86 or abs(y + 0.5 - cam.y(zf + lf_p * 0.66)) < gras * 0.8 and abs(u - 0.5) < 0.27:
                t -= 1.6                             # la croix gravee
            elif min(u, 1 - u) * lf_l * ech < trait + 1.6 or y + 0.5 - cam.y(zf + lf_p) < trait + 1.6:
                t += 0.8                             # le chanfrein, vers la lune
            elif cam.y(zf) - y - 0.5 < trait + 1.6:
                t -= 0.6
            return SOL, t, n + 1
    rg = depuis(z)
    z0, joints = rangs[rg]
    z1 = rangs[rg + 1][0]
    b = bisect.bisect_right(joints, lat) - 1
    dl = min(lat - joints[b], joints[b + 1] - lat)
    dy0, dy1 = cam.y(z0) - (y + 0.5), (y + 0.5) - cam.y(z1)          # au joint proche, au joint lointain
    joint = dl * ech < trait or dy0 < trait or dy1 < trait
    pres = max(0.0, 1 - min(dl, z - z0, z1 - z) / 0.075)
    M = fbm(lat * 1.5 + 9, z * 1.5, 3, 60) + 0.2 * pas(0.5, 1.7, abs(lat)) + 0.17 * pas(4.2, 5.0, z)
    seuil = 0.86 - 0.27 * pres + 0.1 * (1 - pas(0.25, 0.9, abs(lat)))
    coin = dl * ech / (3 + 9 * trait) + min(dy0, dy1) / (1.5 + 5 * trait) < 1 and case(rg, b, 72) < 0.4
    if joint and M > 0.5 or M > seuil or coin and M > 0.42:
        brin = 2 + (y > 215) + (y > 290)
        a = case(x // brin, y, 61)
        return HERBE, 0.25 + (1.0 if a > 0.87 else -0.9 if a < 0.07 else 0) + (-0.5 if joint else 0), 0
    t = 1.7 * (case(rg, b, 62) - 0.5) + 1.7 * (fbm(lat * 2.4, z * 2.4, 3, 63) - 0.5) - 0.5 * pres * pres
    fin = 21 * (1 + 0.9 * pas(2.7, 1.3, z))          # les taches de la pierre, plus fines pres de la camera
    tache = fbm(lat * fin, z * fin, 2, 71)
    t += 0.55 if tache > 0.69 else -0.5 if tache < 0.23 else 0
    if joint or coin:
        t -= 2.3
    elif trait <= dy1 < trait + 1 and case(rg, b, 64) < 0.55 and (x + rg) % 11 > 2:
        t += 0.9                                     # le rebord d'une dalle, tourne vers la lune
    elif case(rg, b, 65) < 0.22:                     # une dalle fendue
        u, v = (lat - joints[b]) / (joints[b + 1] - joints[b]), (z - z0) / (z1 - z0)
        f0, f1, fm = 0.2 + 0.6 * case(rg, b, 66), 0.2 + 0.6 * case(rg, b, 67), 0.25 + 0.5 * case(rg, b, 68)
        uf = f0 + (fm - f0) * v * 2 if v < 0.5 else fm + (f1 - fm) * (v - 0.5) * 2
        if abs(u - uf) * (joints[b + 1] - joints[b]) * ech < 0.75:
            t -= 1.5
    if case(x, y, 69) > 0.996:
        t -= 0.9
    return SOL, t, 0


def couleur_sol(r, t, L, C, B):
    if r is HERBE:
        return ton(HERBE, t + 1.3 + 3.0 * L - 0.6 * C + 0.5 * B)
    return ton(SOL, t + 2.2 + 4.5 * L - 1.1 * C + 1.2 * B)


SOUS = ((0.25, 0.125), (0.75, 0.375), (0.125, 0.625), (0.625, 0.875))


def peindre_sol(objets):
    """Le dallage, eclaire partout, et l'ombre de chaque chose, pixel par pixel : {nom: {(x, y): couleur}}.
    Rend aussi la lumiere de chaque pixel, pour les herbes."""
    rangs = dallage(random.Random(21))
    fonds = [r[0] for r in rangs]

    def depuis(z):
        return max(0, min(len(rangs) - 2, bisect.bisect_right(fonds, z) - 1))

    im = calque()
    px = im.load()
    ombres, lumiere, dalles = {}, {}, {}
    for y in range(PIED, H):
        for x in range(W):
            L = C = B = 0.0
            qui = set()
            for ox, oy in SOUS:
                z = cam.z(y + oy)
                lat = cam.lateral(x + ox, z)
                X, h = lat * ECH_MUR, (Z_MUR - z) * LUNE * U
                clair = True
                if h < faite(X):
                    r = rose(X, h)
                    if r:
                        qui.add("Rosace")
                        if r == 1:
                            B += 0.25
                        else:
                            clair = False
                    elif not baie(X, h):
                        qui.add("Façade")
                        clair = False
                        if h < 2.2:
                            C += 0.25
                for o in objets:
                    k = o.ombre(lat, z)
                    if k:
                        qui.add(o.nom)
                        clair = False
                        if k == 2:
                            C += 0.25
                if clair:
                    L += 0.25
            r, t, n = matiere_sol(x, y, rangs, depuis)
            lumiere[x, y] = L
            if n:                                    # une dalle funeraire porte sa propre lumiere
                dalles.setdefault(n, {})[x, y] = couleur_sol(r, t, L, C, B)
                r, t, _ = matiere_sol(x, y, rangs, depuis, False)
            px[x, y] = couleur_sol(r, t, 1.0, 0, 0)
            if not n:
                for nom in qui:
                    ombres.setdefault(nom, {})[x, y] = couleur_sol(r, t, L, C, B)
    return im, ombres, lumiere, dalles


# ---------------------------------------------------------------- le lierre et les herbes
FEUILLES = (((0, 0), (1, 0), (0, 1)), ((0, 0), (1, 0)), ((0, 0), (0, 1)), ((0, 0), (1, 0), (1, 1), (0, 1)), ((0, 0), (1, 0), (-1, 0), (0, 1)), ((0, 0),))


def lierre(departs, tient, alea, eclaire=lambda x, y: False):
    """Le lierre pousse : chaque tige part d'un point, grimpe ou retombe en hesitant, se ramifie, et seme ses
    feuilles tant qu'elle tient sur de la pierre. departs : (x, y, direction, longueur)."""
    feuilles = {}
    tiges = [(x, y, sens, n, 1.0) for x, y, sens, n in departs]
    while tiges:
        x, y, sens, n, force = tiges.pop()
        derive = alea.uniform(-0.5, 0.5)
        for k in range(int(n)):
            x += derive + alea.uniform(-1.1, 1.1)
            y += sens * alea.uniform(0.8, 2.2)
            if not tient(round(x), round(y)):
                x -= derive * 2
                if not tient(round(x), round(y)):
                    break
            reste = 1 - k / n
            for _ in range(1 + int(3.2 * reste * force + alea.random())):
                rr = 0.6 + 3.4 * reste * force
                fx, fy = round(x + alea.uniform(-rr, rr)), round(y + alea.uniform(-rr * 0.8, rr * 0.8))
                for i, j in alea.choice(FEUILLES):
                    if tient(fx + i, fy + j, 1):
                        feuilles[fx + i, fy + j] = True
            if alea.random() < 0.07 and n - k > 8:
                tiges.append((x, y, sens, (n - k) * 0.7, force * 0.75))
    im = calque()
    px = im.load()
    for (x, y) in feuilles:
        if not (0 <= x < W and 0 <= y < H):
            continue
        haut, bas = (x, y - 1) in feuilles, (x, y + 1) in feuilles
        v = 2.4 + (0 if haut else 1.0) - (1.0 if haut and not bas else 0)
        a = case(x // 2, y // 2, 81)
        v += 1.0 if a > 0.74 else -1.0 if a < 0.22 and haut and bas else 0
        if not haut and eclaire(x, y):
            v = 5
        px[x, y] = ton(LIERRE, v)
    return im


def touffe(brins, x, y, h, n, clair, alea):
    for _ in range(n):
        bx = x + alea.randint(-(n // 2) - 1, n // 2 + 1)
        hb = max(2, round(h * alea.uniform(0.5, 1.0)))
        pen = alea.choice((-1, -0.5, 0, 0, 0.5, 1))
        for k in range(hb):
            f = k / max(1, hb - 1)
            brins[bx + round(pen * f * f * hb * 0.5), y - k] = ((2.6 + 3.4 * f) if clair else (0.8 + 2.4 * f), y)


# ---------------------------------------------------------------- la scene
def scene():
    """Les calques du decor, du fond vers l'avant : [(nom, image)]."""
    alea = random.Random(4)
    ciel = peindre_ciel()
    G = grille_mur()
    facade, rosace = peindre_facade(G)

    def sur_mur(x, y, marge=0):
        if not (0 <= x < W and 0 <= y < PIED):
            return False
        if G[y][x] in (1, 4):
            return True
        return marge and any(0 <= x + i < W and 0 <= y + j < PIED and G[y + j][x + i] == 1 for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))

    departs = []
    for X, nb, long in ((-272, 9, 66), (-205, 6, 58), (-147, 4, 40), (-88, 3, 30), (85, 3, 34), (143, 4, 40), (204, 6, 58), (232, 4, 44), (300, 8, 60)):
        for _ in range(nb):                                    # les pieds de lierre, au bas du mur
            departs.append((CX + X + alea.gauss(0, 6), PIED - 1, -1, alea.uniform(12, long)))
    for x in range(4, W, 3):                                   # et celui qui retombe de la crete
        if abs(x - CX) > 95 and fbm(x / 26, 3.3, 2, 83) > 0.56:
            departs.append((x, PIED - FAITE[x] + 1, 1, alea.uniform(5, 22)))
    lierre_mur = lierre(departs, sur_mur, random.Random(8), lambda x, y: y > 0 and G[y - 1][x] == 0)

    # les tombes et les piliers, a la place du plan : nature, position laterale, profondeur, taille, penche, forme
    pose = [("stele", -2.3, 4.3, .28, -.06, "ronde"), ("stele", -1.75, 4.5, .26, .05, "ronde"), ("croix", -1.32, 4.7, .34, 0, ""),
            ("stele", -0.86, 4.78, .2, .04, "ogive"), ("stele", 0.8, 4.8, .19, -.05, "epaules"),
            ("stele", 1.36, 4.65, .24, -.06, "epaules"), ("croix", 1.86, 4.5, .36, .04, ""), ("stele", 2.35, 4.4, .26, .08, "ogive"),
            ("pilier", -1.5, 3.3, .95, 0, 13), ("pilier", 1.5, 3.4, .55, 0, 14), ("pilier", -1.3, 2.35, .6, 0, 20), ("pilier", 1.3, 2.3, 1.6, 0, 0)]
    objets, n = [], dict(stele=0, croix=0, pilier=0)
    for k, (nature, lat, z, taille, penche, forme) in enumerate(sorted(pose, key=lambda o: -o[2])):
        x, y = cam.sol(lat, z)
        h = cam.px(taille, z)
        demi = cam.px(0.105, z) * 1.3 if nature == "pilier" else h * 0.32
        if not cam.libre(x - demi, x + demi, y):
            raise SystemExit(f"{nature} en ({lat}, {z}) empiete sur la place des ennemis ou du heros")
        n[nature] += 1
        cote = "gauche" if lat < 0 else "droite"
        if nature == "pilier":
            objets.append(pilier(f"Pilier {cote} {'du fond' if z > 3 else 'de devant'}", lat, z, taille, 30 + k, 2.8 if z > 3 else 2.3, forme))
        elif nature == "croix":
            objets.append(croix(f"Croix du fond {n[nature]}", round(x), round(y), h, penche, 5.2, 30 + k))
        else:
            objets.append(stele(f"Stèle du fond {n[nature]}", round(x), round(y), h, h * 0.62, penche, forme, 5.3, 30 + k))
    # des pierres tombees, au pied de la breche et des murs
    for k, (x, y, l, h, p) in enumerate(((588, 139, 13, 6, 3), (574, 142, 9, 5, 3), (601, 144, 8, 4, 2), (246, 137, 9, 4, 2), (399, 138, 11, 5, 3), (71, 140, 10, 5, 2))):
        objets.append(bloc(f"Pierre tombée {k + 1}", x, y, l, h, p, 3.6, 60 + k))
    # le premier plan, dans les coins
    objets.append(stele("Stèle du premier plan", 34, 351, 92, 56, -.05, "ronde", 1.9, 70))
    objets.append(bloc("Pierre du premier plan 1", 96, 354, 30, 15, 7, 2.0, 71))
    objets.append(bloc("Pierre du premier plan 2", 121, 358, 20, 9, 5, 2.2, 72))
    objets.append(croix("Croix du premier plan", 604, 353, 128, .04, 1.9, 73))
    objets.append(bloc("Pierre du premier plan 3", 546, 356, 28, 13, 7, 2.0, 74))
    objets.append(bloc("Pierre du premier plan 4", 520, 358, 16, 8, 4, 2.2, 75))
    objets.sort(key=lambda o: -o.z)
    lierres = {}
    for o, part in zip([o for o in objets if o.nom.startswith("Pilier")], (0.5, 0.2, 0.3, 0.17)):
        r, vers, pousse = o.demi * o.ech / 1.3, (1 if o.x < CX else -1), random.Random(len(o.nom) + int(o.x))
        departs = [(o.x - vers * pousse.uniform(0.0, 0.9) * r, o.y - 1.5 * r, -1, pousse.uniform(0.3, 1) * part * o.haut * o.ech / 1.5) for _ in range(5)]
        lierres[o.nom] = lierre(departs, lambda x, y, marge=0, o=o: 0 <= x < W and 0 <= y < o.y - 0.9 * (o.demi * o.ech / 1.3) and o.m[x, y], pousse,
                                lambda x, y, o=o, r=r, vers=vers: (x - o.x) * vers > 0.35 * r)

    sol, ombres, lumiere, dalles = peindre_sol(objets)

    def poser(im, pixels):
        px = im.load()
        for (x, y), c in pixels.items():
            if not px[x, y][3]:
                px[x, y] = c

    poser(facade, ombres.get("Façade", {}))
    poser(rosace, ombres.get("Rosace", {}))
    for o in objets:
        poser(o.im, ombres.get(o.nom, {}))

    # les herbes : au pied du mur, au pied de chaque chose, dans les joints des cotes, hautes dans les coins
    semis = []
    for x in range(0, W, 2):
        if alea.random() < 0.62 and not (abs(x - CX) < 20):
            semis.append((x, PIED + alea.randint(0, 3), alea.randint(2, 5), alea.randint(2, 4)))
    for o in objets:
        e = max(2.0, o.ech / 28)
        for _ in range(int(3 + o.demi * o.ech / 3)):
            semis.append((round(o.x + alea.uniform(-1.25, 1.25) * o.demi * o.ech), round(o.y + alea.uniform(0, 2.4) * e / 2), round(alea.uniform(1.6, 3.4) * e), alea.randint(2, 4)))
    for _ in range(2600):
        x, y = alea.randrange(W), alea.randrange(PIED + 3, H)
        z = cam.z(y)
        lat = cam.lateral(x, z)
        cote = pas(0.45, 1.5, abs(lat))
        if alea.random() < 0.035 + 0.5 * cote * fbm(lat * 1.5 + 9, z * 1.5, 3, 60):
            semis.append((x, y, round((2 + 9 * (y - PIED) / (H - PIED)) * alea.uniform(0.6, 1.2)), alea.randint(2, 4)))
    for _ in range(90):
        x = alea.choice((alea.randint(0, 140), alea.randint(500, W - 1)))
        semis.append((x, alea.randint(318, H + 6), alea.randint(9, 19), alea.randint(3, 6)))
    bandes = [("Herbes du fond", 3.55, 9.0), ("Herbes du milieu", 2.6, 3.55), ("Herbes de devant", 1.6, 2.6), ("Herbes du premier plan", 0.0, 1.6)]
    herbes = {}
    for nom, z0, z1 in bandes:
        brins = {}
        for x, y, h, nb in semis:
            z = cam.z(max(y, PIED + 1))
            if z0 <= z < z1:
                touffe(brins, x, y, h, nb, lumiere.get((x, min(H - 1, max(PIED, y))), 1.0) > 0.5, alea)
        im = calque()
        px = im.load()
        devant = [o for o in objets if z0 <= o.z < z1]
        for (x, y), (v, pied) in brins.items():
            if 0 <= x < W and 0 <= y < H and not any(o.m[x, y] and o.y > pied for o in devant):
                px[x, y] = ton(HERBE, v)
        herbes[nom] = im

    calques = [("Ciel", ciel), ("Étoiles", peindre_etoiles(ciel)), ("Lune", peindre_lune()),
               ("Nuages du fond", peindre_nuages(90, 64, 0.6, 0, 56)), ("Nuages", peindre_nuages(95, 128, 0.575, 0, 64)),
               ("Lande", peindre_lande()), ("Cyprès", peindre_cypres()), ("Tombes de la lande", peindre_tombes_lointaines()),
               ("Dallage", sol)]
    for n_d, pixels in sorted(dalles.items()):
        im = calque()
        poser(im, pixels)
        calques.append((f"Dalle funéraire {n_d}", im))
    calques += [("Façade", facade), ("Rosace", rosace), ("Lierre de la façade", lierre_mur)]
    for nom, z0, z1 in bandes:
        for o in objets:
            if z0 <= o.z < z1:
                calques.append((o.nom, o.im))
                if o.nom in lierres:
                    calques.append((f"Lierre du {o.nom.lower()}", lierres[o.nom]))
        calques.append((nom, herbes[nom]))
    return calques


def aplatir(calques):
    flat = calque()
    for _, im in calques:
        flat = Image.alpha_composite(flat, im)
    return flat


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("decor")
    ap.add_argument("--aseprite")
    a = ap.parse_args()
    calques = scene()
    check_independent(calques, SURFACES)
    flat = aplatir(calques)
    flat.convert("RGB").save(a.decor)
    print(f"{a.decor} : {W} x {H}, {len(calques)} calques, {len(flat.convert('RGB').getcolors(1 << 16))} couleurs")
    if a.aseprite:
        entrees = []
        for k, (nom, im) in enumerate(calques):
            chemin = work("abbaye_fable", "calques", f"{k:02d}.png")
            im.save(chemin)
            entrees.append(dict(name=nom, png=chemin))
        ref = work("abbaye_fable", "abbaye_fable_ref.png")
        flat.save(ref)
        build(write_manifest("abbaye_fable/abbaye_fable", [dict(out=os.path.abspath(a.aseprite), ref=ref, w=W, h=H, rgb=True,
                                                   palette=[list(c) for c in PALETTE], layers=entrees, surfaces=list(SURFACES))]))


if __name__ == "__main__":
    main()
