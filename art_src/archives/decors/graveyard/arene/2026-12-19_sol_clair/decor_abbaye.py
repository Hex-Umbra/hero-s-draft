"""Le decor de combat du Cimetiere, l'abbaye en ruine, dessine entierement par le code : 640 x 360, un calque par objet.

    python decor_abbaye.py <decor.png> [--aseprite <decor.aseprite>]

La camera est celle du gabarit (decor_gabarit.py). Aucune generation : la matiere (pierres, dalles, mousse, lierre,
herbe) sort de bruits et de regles, et la lumiere d'un calcul. La lune est derriere la rosace ; un point du sol est
eclaire si le rayon qui vient d'elle passe par une ouverture de la facade, ou par-dessus. Chaque objet porte sa
lumiere et son ombre dans son calque : le masquer le retire en entier, et montre ce qu'il cachait.

Les mesures du sol sont en rayons de l'arc ; celles de la facade, en unites de U pixels.
"""
import argparse
import math
import os
import random

from PIL import Image, ImageDraw, ImageFilter

import decor_gabarit as dg
from aseprite_io import build, check_independent, work, write_manifest

W, H = 640, 360
CX = W / 2
cam = dg.Camera(W)
Z_MUR = 5.0
PIED = cam.y(Z_MUR)               # le pied de la facade, a l'ecran
U = 60                            # une unite de la facade, en pixels
Q = cam.px(1, Z_MUR) / U          # un rayon de l'arc, au pied du mur, en unites de la facade
PENTE = 0.8                       # la pente des rayons de lune, en unites de la facade par rayon de l'arc
ROSE_H, ROSE_R = 1.60, 0.37       # la rosace : la hauteur de son centre, son rayon
BAIES = ((-4.95, 0), (-4.15, 1), (-3.0, 0), (-2.1, 0), (2.1, 0), (3.0, 1), (4.15, 0), (4.95, 0))  # centre, remplage brise
CONTREFORTS = (-3.58, -2.55, -1.45, 1.45, 2.55, 3.58)


def ramp(s):
    return [tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) for c in s.split()]


CIEL = ramp("101d33 15273f 1c344c 25455b 33596b 477480")
NUAGE = ramp("1f3850 2d4c61 426874 64908f 98bfac")
LOIN = ramp("1b3242 264352 33565f")
PIERRE = ramp("141d2b 1d2938 283848 34485a 43596a 567079 6f8c8c 95b0a2 c6d8b8 eaf0cf")
DALLE_O = ramp("1d2b38 263844 304550 3c535c 486168 567274")        # les dalles a l'ombre
DALLE_L = ramp("405a5c 52706c 64827a 779586 8ca893 a6bd9f c6d4b0")  # les dalles au clair de lune
HERBE_O = ramp("152a2e 1d3937 284a41 35594a")
HERBE_L = ramp("2a4f43 3e684f 567e5c 76986b 9fb780")
LIERRE = ramp("10232b 18343a 244a46 356350 558463 86ad7c")
IVOIRE = ramp("d9e3bd eef0cf fbf8e2")
BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))

_r = random.Random(5)
_V = [_r.random() for _ in range(8192)]


def case(i, j=0):
    return _V[(i * 7919 + j * 104729 + (i * j) * 31 + (i >> 3) * 17) & 8191]


def bruit(x, y, octaves=3):
    s = t = 0.0
    a = 1.0
    for k in range(octaves):
        xx, yy = x * 2 ** k + 17 * k, y * 2 ** k + 5 * k
        i, j = math.floor(xx), math.floor(yy)
        u, v = xx - i, yy - j
        u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
        p, q = case(i, j), case(i, j + 1)
        s += a * ((p + (case(i + 1, j) - p) * u) * (1 - v) + (q + (case(i + 1, j + 1) - q) * u) * v)
        t += a
        a *= 0.55
    return s / t


def seuil(x, y):
    return (BAYER[y & 3][x & 3] + 0.5) / 16


def ton(rampe, v, x=0, y=0, trame=0.0):
    """La couleur de la rampe pour v de 0 a 1 ; trame : la part du passage entre deux tons rendue en points."""
    q = v * (len(rampe) - 1) + (seuil(x, y) - 0.5) * trame
    return rampe[max(0, min(len(rampe) - 1, round(q)))]


def calque():
    return Image.new("RGBA", (W, H), (0, 0, 0, 0))


# ---------------------------------------------------------------- la facade : ses formes
def faite(x):
    """Le haut du mur, rompu par rangs de pierres : le pignon au centre, les murs bas qui s'ecroulent vers les bords."""
    x = math.floor(x / 0.085) * 0.085 + 0.04
    a = abs(x)
    if a < 1.4:
        h = 2.16 - 0.5 * max(0, a - 0.3) - 0.22 * max(0, a - 0.75) + 0.13 * (bruit(x * 5, 3, 2) - 0.5) - (0.42 if 0.72 < x else 0)
    else:
        h = (1.46 - 0.07 * a if x < 0 else 1.30 - 0.05 * a) + 0.62 * (bruit(x * 1.9, 8) - 0.5)
        if min(abs(x - c) for c in CONTREFORTS) < 0.13:
            h += 0.26  # les contreforts ont mieux tenu
    return round(h / 0.052) * 0.052


def ogive(x, h, centre, demi, bas, pointe):
    dx = abs(x - centre)
    if dx > demi or not bas <= h <= pointe:
        return False
    depart = pointe - 1.45 * demi
    return h <= depart or math.hypot(dx + demi * 0.55, h - depart) <= demi * 1.55


def baie(x, h, marge=0.0):
    """Le numero de l'ouverture dont le point fait partie : 0 le portail, 1 et plus les baies ; None hors d'elles."""
    if ogive(x, h, 0, 0.34 + marge, 0, 1.06 + marge * 1.3):
        return 0
    for n, (c, _) in enumerate(BAIES):
        if ogive(x, h, c, 0.27 + marge, 0.24 - marge, 1.02 + marge * 1.3):
            return n + 1
    for n, c in enumerate((-0.92, 0.92)):
        if ogive(x, h, c, 0.14 + marge, 0.2 - marge, 0.86 + marge * 1.3):
            return 10 + n
    return None


def remplage(x, h, n):
    """La dentelle de pierre d'une baie : deux lancettes et un cercle."""
    c, brise = BAIES[n - 1]
    dx = x - c
    if brise and (dx > -0.03 or h > 0.72):
        return False
    vide = ogive(x, h, c - 0.133, 0.112, 0.2, 0.74) or ogive(x, h, c + 0.133, 0.112, 0.2, 0.74) or math.hypot(dx, h - 0.80) < 0.078
    return not vide


def rosace(x, h):
    """'vide' ou 'pierre' dans la rosace, None hors d'elle."""
    r = math.hypot(x, h - ROSE_H)
    if r > ROSE_R:
        return None
    a = math.atan2(h - ROSE_H, x) + math.pi / 8
    if r < 0.055 or 0.095 < r < 0.125 or abs(r - 0.262) < 0.013:
        return "pierre"
    if r > 0.12:
        if abs(math.sin(a * 4)) * r < 0.044 and r < 0.262:
            return "pierre"
        if r > 0.262 and abs(math.sin(a * 8)) * r < 0.075:
            return "pierre"
    return "vide"


def ouvert(x, h):
    if h > faite(x):
        return True
    r = rosace(x, h)
    if r:
        return r == "vide"
    n = baie(x, h)
    return n is not None and not (1 <= n <= 8 and remplage(x, h, n))


def passe(x, h):
    """La lune passe-t-elle ? Comme ouvert, mais la rosace y est plus simple : un moyeu, un anneau et huit
    rayons fins, les petales arrondis au bord, pour que son dessin se lise encore une fois couche sur les dalles."""
    r = math.hypot(x, h - ROSE_H)
    if r < ROSE_R + 0.06 and h < faite(x):
        pas = math.pi / 4
        a = (math.atan2(h - ROSE_H, x) + pas / 2) % pas - pas / 2       # l'angle depuis l'axe du petale le plus proche
        cote = r * math.sin(pas / 2 - abs(a))                           # la distance au rayon de pierre voisin
        if r < 0.21:
            return 0.07 < r < 0.185 and cote > 0.014
        return cote > 0.016 and r < 0.415 - 0.55 * max(0.0, 0.075 - cote)
    return ouvert(x, h)


# la carte des ouvertures, floutee de plus en plus : loin du mur, le bord d'une ombre est moins net
PAS = 0.0125
LX, LH = 7.2, 3.2
_carte = Image.new("L", (round(2 * LX / PAS), round(LH / PAS)), 255)
_p = _carte.load()
for _i in range(_carte.width):
    for _j in range(_carte.height):
        if not passe(_i * PAS - LX, _j * PAS):
            _p[_i, _j] = 0
FLOUS = [im.load() for im in (_carte, _carte.filter(ImageFilter.GaussianBlur(1.2)), _carte.filter(ImageFilter.GaussianBlur(2.6)))]


def sous_rosace(lat, z):
    """Le point du sol est-il dans la tache de la rosace ou tout pres ? Son dessin y garde des bords nets."""
    return math.hypot(lat * Q, (Z_MUR - z) * PENTE - ROSE_H) < ROSE_R + 0.09


def lumiere(lat, z):
    """La part de lune que recoit un point du sol, de 0 a 1."""
    h = (Z_MUR - z) * PENTE
    i, j = round((lat * Q + LX) / PAS), round(h / PAS)
    if not 0 <= i < _carte.width or j >= _carte.height:
        return 1.0
    return FLOUS[0 if h < 0.7 or sous_rosace(lat, z) else 1 if h < 2.0 else 2][i, max(0, j)] / 255


# ---------------------------------------------------------------- le fond
def ciel():
    im = calque()
    px = im.load()
    my = PIED - ROSE_H * U
    for y in range(round(PIED) + 2):
        for x in range(W):
            d = math.hypot(x - CX, (y - my) * 1.1)
            halo = max(0.0, 1 - d / 190)
            v = 0.62 * (y / PIED) ** 1.5 + 0.55 * halo ** 2.2
            c = ton(CIEL, v, x, y, 0.3)
            n = bruit(x / 105 + 3, y / 19 + 1, 4) + 0.05 * halo
            if n > 0.53:
                bord = n - bruit(x / 105 + 3, (y + 3) / 19 + 1, 4)   # le bas du nuage, ou le haut
                k = min(1.0, (n - 0.53) * 4.5) * 0.42 + halo * 0.62 + (0.16 if bord > 0.02 else 0) - (0.1 if bord < -0.02 else 0)
                c = ton(NUAGE, k, x, y, 0.4)
            px[x, y] = c + (255,)
    r = random.Random(9)
    for _ in range(90):
        x, y = r.randrange(W), r.randrange(70)
        if abs(x - CX) > 70 and px[x, y][:3] in CIEL[:3]:
            px[x, y] = (NUAGE[4] if r.random() < 0.25 else NUAGE[3] if r.random() < 0.5 else NUAGE[2]) + (255,)
    return im


def lune():
    im = calque()
    px = im.load()
    cy = PIED - ROSE_H * U
    for y in range(0, 100):
        for x in range(round(CX) - 75, round(CX) + 75):
            d = math.hypot(x + 0.5 - CX, y + 0.5 - cy)
            if d < 25.5:
                tache = bruit(x / 7, y / 7, 2)
                px[x, y] = (IVOIRE[2] if d < 24 and tache < 0.56 else IVOIRE[1] if tache < 0.64 else IVOIRE[0]) + (255,)
            elif d < 60:  # le halo, en points de plus en plus rares
                k = (1 - (d - 25.5) / 34.5) ** 1.7
                if k > 0.30 + 0.12 * seuil(x, y):
                    px[x, y] = (IVOIRE[0] if k > 0.78 else NUAGE[4] if k > 0.54 else NUAGE[3]) + (255,)
    return im


def lointain():
    """Derriere les ouvertures : une colline, des croix et des cypres, dans le bleu."""
    im = calque()
    d = ImageDraw.Draw(im)
    r = random.Random(12)
    for k, (base, amp) in enumerate(((112, 15), (122, 10))):
        pts = [(x, base - amp * bruit(x / 70, base, 2)) for x in range(0, W + 3, 3)]
        d.polygon([(0, PIED + 1)] + pts + [(W, PIED + 1)], fill=LOIN[2 - k] + (255,))
        for x in range(4, W, 9):
            x += r.randrange(-3, 4)
            y = base - amp * bruit(x / 70, base, 2)
            c = LOIN[1 - k] + (255,)
            if r.random() < 0.14:
                h = r.randrange(20, 34)
                for j in range(h):
                    w = 3.4 * math.sin(math.pi * min(1, (j / h) ** 0.65)) + r.random()
                    d.line([(x - w, y - h + j + 2), (x + w, y - h + j + 2)], fill=c)
            elif r.random() < 0.6:
                h = r.randrange(6, 11)
                d.line([(x, y - h), (x, y + 2)], fill=c, width=1 + k)
                d.line([(x - 2, y - h + 3), (x + 2 + k, y - h + 3)], fill=c)
    return im


# ---------------------------------------------------------------- la facade
def facade():
    im = calque()
    px = im.load()
    RANG = 0.105
    for y in range(round(PIED) + 1):
        for x in range(W):
            fx, h = (x + 0.5 - CX) / U, (PIED - y - 0.5) / U
            cote = 1 if fx > 0 else -1
            haut = faite(fx)
            if h > haut or h < 0:
                continue
            n = baie(fx, h)
            r = math.hypot(fx, h - ROSE_H)
            ros = rosace(fx, h)
            if ros == "vide":
                continue
            if ros == "pierre":  # les rayons de la rosace, a contre-jour
                px[x, y] = PIERRE[2 if r > 0.06 else 3] + (255,)
                continue
            if n is not None:
                if 1 <= n <= 8 and remplage(fx, h, n):
                    px[x, y] = PIERRE[5 if ouvert(fx - cote * 0.018, h) else 3] + (255,)
                elif baie(fx + cote * 0.06, h) is None and n != 0 or n == 0 and abs(fx) > 0.285 and h < 0.62:
                    # l'epaisseur du mur, que la lune prend de cote
                    px[x, y] = ton(PIERRE, 0.66 + 0.16 * (case(round(h / 0.09), n) - 0.5), x, y, 0) + (255,)
                continue
            contre = min(CONTREFORTS, key=lambda c: abs(c - fx))
            sur_contre = abs(fx - contre) < 0.115 and h < haut - 0.02
            # les pierres : un rang, des largeurs inegales, un ton par pierre
            rang = math.floor(h / RANG)
            larg = 0.17 + 0.07 * case(rang, 3)
            pos = fx / larg + case(rang, 7) * 3
            pierre = math.floor(pos)
            v = 0.33 + 0.13 * (case(pierre, rang) - 0.5) + 0.22 * (bruit(fx * 1.6 + 4, h * 1.9, 3) - 0.5)
            v -= 0.09 * max(0, 1 - h / 0.35)                              # l'humidite du pied
            fh, fp = (h / RANG) % 1, pos % 1
            joint = case(pierre + 50, rang) > 0.2
            if fh * RANG * U < 1 and joint:
                v -= 0.12
            elif fp * larg * U < 1 and joint:
                v -= 0.09
            elif (1 - fh) * RANG * U < 1.05 and case(pierre, rang + 40) > 0.45:
                v += 0.07                                                  # l'arete du haut accroche un peu de ciel
            if case(pierre + 9, rang + 9) > 0.965:
                v -= 0.16                                                  # une pierre manque
            # l'archivolte autour des ouvertures, en claveaux
            anneau = baie(fx, h, 0.085)
            if anneau is not None:
                v = 0.43 + (0.07 if baie(fx, h, 0.045) is None else -0.04)
                if baie(fx, h, 0.022) is not None:
                    v = 0.56
                if math.floor((fx * 3 + h * 8) / 0.9) % 2 == 0:
                    v -= 0.035
            if r < ROSE_R + 0.13:  # les moulures de la rosace
                e = r - ROSE_R
                v = 0.66 if e < 0.03 else 0.30 if e < 0.055 else 0.47 if e < 0.1 else 0.26
                if 0.055 <= e < 0.1 and math.floor(math.atan2(h - ROSE_H, fx) * 12 / math.pi) % 2:
                    v -= 0.05
            # les bandeaux : un filet clair, son ombre dessous
            for hb in ((1.2,) if abs(fx) < 1.4 else ()) + (0.17,):
                if 0 <= h - hb < 0.034:
                    v = 0.5
                elif -0.03 <= h - hb < 0:
                    v = 0.17
            if sur_contre:
                t = (fx - contre) / 0.115 * -cote        # +1 du cote de la lune
                v += 0.05 + 0.10 * (t > 0.72) - 0.10 * (t < -0.72)
                if abs((h % 0.62) - 0.55) < 0.02:
                    v += 0.14
            elif 0.115 <= abs(fx - contre) < 0.15 and (fx - contre) * cote > 0:
                v -= 0.12                                                  # l'ombre du contrefort
            # le lisere de lune : le haut rompu, et les ebrasements
            dh = (haut - h) * U
            if dh < 1.2:
                v = 0.80 + 0.15 * max(0, 1 - abs(fx) / 2.4)
            elif dh < 2.6:
                v = max(v, 0.58)
            elif h > faite(fx - cote * 0.03):
                v = max(v, 0.62)
            px[x, y] = ton(PIERRE, v, x, y, 0.25) + (255,)
    return im


def lierre():
    im = calque()
    px = im.load()
    r = random.Random(31)

    def feuille(x, y, v):
        for dx, dy, dv in ((0, 0, .18), (1, 0, 0), (0, 1, -.05), (1, 1, -.22), (2, 1, -.3), (-1, 0, .0)):
            if r.random() < 0.85 and 0 <= x + dx < W and 0 <= y + dy < H:
                fx, h = (x + dx + .5 - CX) / U, (PIED - y - dy - .5) / U
                if h < faite(fx) + 0.06 and rosace(fx, h) is None and (baie(fx, h) is None or r.random() < 0.12):
                    px[x + dx, y + dy] = ton(LIERRE, v + dv) + (255,)
    for fx0, longueur, brins in ((-1.28, 1.35, 15), (-2.62, 1.0, 11), (-3.66, 1.1, 12), (1.12, 1.1, 13), (2.5, 1.05, 13), (3.5, .8, 8), (-4.6, .9, 9), (4.6, .9, 10)):
        for _ in range(brins):
            fx = fx0 + r.gauss(0, 0.13)
            h = faite(fx) + 0.03
            fin = h - longueur * r.uniform(0.35, 1.0)
            while h > max(fin, 0.0):
                haut = faite(fx) - h
                feuille(round(CX + fx * U), round(PIED - h * U), 0.36 + 0.5 * max(0, 1 - haut / 0.14) + 0.24 * (r.random() - 0.5))
                h -= 0.032
                fx += r.gauss(0, 0.022)
    return im


# ---------------------------------------------------------------- le sol
# les dalles funeraires, couchees dans le sol : position laterale, profondeur, demi-largeur, demi-longueur
GISANTS = ((-0.86, 1.86, 0.15, 0.2), (0.98, 2.02, 0.16, 0.22), (-0.62, 3.85, 0.17, 0.3), (0.86, 4.05, 0.16, 0.28))


DZ, DL = 0.27, 0.35              # une dalle : sa profondeur et sa largeur


def herbe_en(lat, z):
    """L'herbe qui a pris les dalles : davantage vers les cotes et au pied du mur."""
    bord = cam.px(abs(lat), z) / CX                  # 0 au milieu de l'ecran, 1 a son bord
    n = bruit(lat * 2.3 + 9, z * 2.3 + 2, 4) + 0.17 * max(0.0, bord - 0.45) + 0.14 * max(0, 1 - (Z_MUR - z) / 0.3)
    joint = min((z / DZ) % 1, 1 - (z / DZ) % 1)
    return n + (0.05 if joint < 0.12 else 0) > 0.69 + 0.16 * max(0.0, min(1.0, (0.80 - bord) / 0.25)) * (Z_MUR - z > 0.5)


def au_sol(lat, z, x, y, eclat=None):
    """La couleur du sol en un point ; eclat remplace la part de lune (une ombre portee : 0)."""
    L = lumiere(lat, z) if eclat is None else eclat
    tache = sous_rosace(lat, z)
    clair = L > (0.5 if tache else 0.36 + 0.28 * seuil(x, y))
    pas = cam.px(1, z)
    if herbe_en(lat, z) and not tache:
        v = 0.5 + 0.9 * (bruit(lat * 9, z * 5, 2) - 0.5)
        if not herbe_en(lat, z - 1.6 / pas * z / 2):     # le bord proche de la touffe retombe en ombre
            v -= 0.35
        elif not herbe_en(lat, z + 1.6 / pas * z / 2):
            v += 0.3
        return ton(HERBE_L if clair else HERBE_O, v, x, y, 0.5)
    rang = math.floor(z / DZ)
    pos = lat / DL + 0.5 * (rang & 1) + 0.16 * (case(rang, 5) - 0.5)
    dalle = math.floor(pos)
    v = 0.44 + 0.42 * (case(dalle, rang) - 0.5) + 0.34 * (bruit(lat * 3, z * 2.2) - 0.5)
    if clair:                                             # au clair de lune, des dalles plus claires et plus egales
        v = 0.60 + 0.62 * (v - 0.44)
    grain = bruit(lat * 17, z * 9, 2)
    v += -0.13 if grain < 0.27 else (0.03 if clair else 0.09) if grain > 0.76 else 0
    # les joints : sombres, et l'arete voisine qui prend la lune
    ey = cam.y(z) - cam.y((rang + 1) * DZ)                # les pixels depuis le bord du fond de la dalle
    ex = min(pos % 1, 1 - pos % 1) * DL * pas
    use = bruit(lat * 2.1 + 30, z * 2.1, 2)
    if ey < 1 or ex < 0.75:
        v -= 0.36 if use < 0.64 else 0.18
    elif ey < 2:
        v += 0.13
    for la, zz, dl, dz in GISANTS:
        a, b = (lat - la) / dl, (z - zz) / dz
        if abs(a) < 1 and abs(b) < 1:
            bx, by = (1 - abs(a)) * dl * pas, (cam.y(z) - cam.y(zz + dz), cam.y(zz - dz) - cam.y(z))
            v = 0.66 + 0.22 * (bruit(lat * 8, z * 6, 2) - 0.5)
            if min(bx, *by) < 1.1:
                v = 0.06
            elif min(bx, *by) < 2.1:
                v = 0.9 if by[0] < by[1] else 0.4
            elif abs(a) < 0.10 and -0.72 < b < 0.72 or abs(b - 0.3) < 0.09 and abs(a) < 0.5:
                v = 0.22                                    # la croix gravee
            elif abs(a) > 0.74 and abs(a) < 0.80 or abs(abs(b) - 0.84) < 0.03:
                v = 0.42
    fissure = abs(bruit(lat * 1.2 + 50, z * 1.1 + 7, 4) - 0.5) < 0.0045 * z
    if fissure:
        v -= 0.2 if clair else 0.3
    if tache and clair:                                   # la rosace : une lumiere franche, la pierre encore visible
        v = 0.78 + 0.55 * (v - 0.6)
    return ton(DALLE_L if clair else DALLE_O, v, x, y, 0.35)


def sol():
    im = calque()
    px = im.load()
    for y in range(round(PIED) - 1, H):
        z = cam.z(max(y + 0.5, PIED))
        for x in range(W):
            px[x, y] = au_sol(cam.lateral(x + 0.5, z), z, x, y) + (255,)
    return im


def brins(im, r, x, y, h, n, clair):
    """Une touffe d'herbe : des brins qui s'ecartent, clairs a la pointe."""
    d = ImageDraw.Draw(im)
    rp = HERBE_L if clair else HERBE_O
    for k in range(n):
        bx = x + (k - n / 2) * 1.3 + r.uniform(-.6, .6)
        hh = h * r.uniform(0.5, 1.0) * (1 - 0.5 * abs(k - n / 2) / max(1, n / 2))
        pen = (k - n / 2) / max(1, n) * h * 0.55 + r.uniform(-.6, .6)
        d.line([(bx, y), (bx + pen * 0.4, y - hh * 0.6)], fill=ton(rp, 0.25 + 0.2 * r.random()) + (255,))
        d.line([(bx + pen * 0.4, y - hh * 0.6), (bx + pen, y - hh)], fill=ton(rp, 0.6 + 0.4 * r.random()) + (255,))


def herbes():
    im = calque()
    r = random.Random(77)
    places = []
    for _ in range(2600):
        z = 1 / r.uniform(1 / (Z_MUR - 0.02), 1 / (cam.z_bas + 0.02))
        lat = cam.lateral(r.uniform(0, W), z)
        dedans = herbe_en(lat, z)
        if dedans and r.random() < 0.42 or not dedans and r.random() < 0.022:
            places.append((z, lat))
    for z, lat in sorted(places, reverse=True):
        x, y = cam.sol(lat, z)
        # dans la zone des pieds et devant le heros, l'herbe reste rase
        h = cam.px(0.045 if abs(lat) < 1.0 else 0.075, z)
        # pas de touffe dans la tache de la rosace ; elle est tiree quand meme, pour que les autres ne bougent pas
        brins(calque() if sous_rosace(lat, z) else im, r, x, y, max(2.2, h), r.randrange(3, 7), lumiere(lat, z) > 0.5)
    return im


# ---------------------------------------------------------------- les objets debout
def ombre_portee(im, lat, z, demi, haut):
    """L'ombre d'un objet, couchee vers le joueur et ecartee de la lune : le sol, sans lune."""
    q = cam.px(1, Z_MUR) / U
    longueur = min(haut * q / PENTE, 1.5)
    ecart = lat / max(0.5, 7.5 - z) * longueur
    pts = [cam.sol(lat - demi, z), cam.sol(lat + demi, z),
           cam.sol(lat + demi + ecart, max(0.9, z - longueur)), cam.sol(lat - demi + ecart, max(0.9, z - longueur))]
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).polygon(pts, fill=255)
    mp, px = m.load(), im.load()
    bb = m.getbbox()
    if not bb:
        return
    for y in range(max(bb[1], round(PIED)), bb[3]):
        zz = cam.z(y + 0.5)
        for x in range(bb[0], bb[2]):
            if mp[x, y]:
                px[x, y] = au_sol(cam.lateral(x + 0.5, zz), zz, x, y, 0.0) + (255,)


def peindre(im, dedans, boite, valeur, trame=0.3):
    """Remplit ce que dedans(x, y) accepte, au ton de valeur(x, y)."""
    px = im.load()
    for y in range(max(0, math.floor(boite[1])), min(H, math.ceil(boite[3]) + 1)):
        for x in range(max(0, math.floor(boite[0])), min(W, math.ceil(boite[2]) + 1)):
            if dedans(x + 0.5, y + 0.5):
                px[x, y] = ton(PIERRE, valeur(x + 0.5, y + 0.5), x, y, trame) + (255,)


def mousse(im, r, x0, x1, y, h, clair=False):
    """La mousse et l'herbe au pied d'un objet."""
    for _ in range(max(3, round((x1 - x0) / 2.6))):
        brins(im, r, r.uniform(x0, x1), y + r.uniform(0, 1.5), h * r.uniform(.5, 1), r.randrange(2, 5), clair)


def stele(lat, z, haut, penche=0.0, graine=0, forme="ronde"):
    """Une stele vue de face : a contre-jour, son arete et son sommet pris par la lune, sa tranche au-dehors."""
    im = calque()
    x, y = cam.sol(lat, z)
    h, l = cam.px(haut, z), cam.px(haut * 0.31, z)     # l : la demi-largeur
    ombre_portee(im, lat, z, haut * 0.29, haut)
    vers = 1 if lat < 0 else -1                        # le cote de la lune
    ep = l * 0.30

    def contour(X, Y, dec=0.0):
        b = y - Y
        a = X - x - dec - penche * b
        if not 0 <= b <= h or abs(a) > l:
            return False
        if forme == "ronde":
            return b <= h - l or math.hypot(a, b - (h - l)) <= l
        if forme == "ogive":
            return b <= h - 1.25 * l or math.hypot(abs(a) + 0.45 * l, b - (h - 1.25 * l)) <= 1.45 * l
        return not (b > h * 0.8 and abs(a) > l * 0.62)

    def v(X, Y):
        a, b = (X - x - penche * (y - Y)) / l, (y - Y) / h
        if not contour(X, Y):
            return 0.12                                # la tranche
        w = 0.34 + 0.22 * (bruit(X / 5 + graine, Y / 5, 3) - 0.5) + 0.08 * b - 0.13 * max(0, 0.25 - b) / 0.25
        if not contour(X + vers * 1.1, Y) or not contour(X, Y - 1.1):
            return 0.88 if l > 5 else 0.74
        if l > 9 and (not contour(X + vers * 2.2, Y) or not contour(X, Y - 2.2)):
            return 0.62
        if l > 7:
            cadre = contour(x + (X - x) / 0.78, y - (y - Y - h * 0.08) / 0.84) and b > 0.16
            if cadre != (contour(x + (X - x - 1.2) / 0.78, y - (y - Y - h * 0.08) / 0.84) and b > 0.16):
                w -= 0.15
            if 0.62 < b < 0.86 and (abs(a) < 0.09 or abs(b - 0.77) < 0.022 and abs(a) < 0.3):
                w -= 0.2                               # une croix gravee
            if b < 0.56 and b > 0.22 and abs(a) < 0.5 and int((y - Y) / max(2.5, h * 0.075)) % 2 and bruit(X / 2.2 + graine, int((y - Y) / max(2.5, h * .075)), 1) > 0.42:
                w -= 0.11                              # l'inscription usee
        if abs(bruit(X / 14 + graine * 3, Y / 14, 3) - 0.5) < 0.012:
            w -= 0.2
        return w
    peindre(im, lambda X, Y: contour(X, Y) or contour(X, Y, -vers * ep), (x - l * 2 - h * .3, y - h, x + l * 2 + h * .3, y), v)
    mousse(im, random.Random(graine), x - l * 1.2, x + l * 1.2, y, max(2.5, h * 0.13))
    return im


def croix(lat, z, haut, penche=0.0, graine=0):
    """Une croix celte sur son socle."""
    im = calque()
    x, y = cam.sol(lat, z)
    h = cam.px(haut, z)
    t, bras = h * 0.068, h * 0.235
    cy = h * 0.70
    ombre_portee(im, lat, z, haut * 0.13, haut)
    vers = 1 if lat < 0 else -1

    def contour(X, Y):
        b = y - Y
        if 0 <= b < h * 0.075:
            return abs(X - x) < t * 3.0
        if b < h * 0.14:
            return 0 <= b and abs(X - x) < t * 2.1
        a = X - x - penche * b
        if b > h:
            return False
        if abs(a) <= t * (1.25 - 0.25 * b / h) or abs(b - cy) <= t and abs(a) <= bras:
            return True
        return bras * 0.60 <= math.hypot(a, b - cy) <= bras * 0.83

    def v(X, Y):
        if not contour(X, Y):
            return 0.12
        b = y - Y
        a = X - x - penche * b
        w = 0.35 + 0.2 * (bruit(X / 4 + graine, Y / 4, 3) - 0.5) - 0.1 * max(0, 0.2 - b / h) / 0.2
        if not contour(X + vers * 1.1, Y) or not contour(X, Y - 1.1):
            return 0.88 if h > 26 else 0.74
        if h > 60 and (not contour(X + vers * 2.2, Y) or not contour(X, Y - 2.2)):
            return 0.60
        if h > 60 and abs(a) < t * 0.55 and b > h * 0.18 and abs(math.sin(b / t * 1.6)) * t * 0.55 > abs(a) - 0.6 and abs(abs(math.sin(b / t * 1.6)) * t * 0.5 - abs(a)) < 0.8:
            w -= 0.17                                  # l'entrelacs
        if h > 60 and abs(math.hypot(a, b - cy) - t * 0.6) < 0.7:
            w -= 0.17
        return w
    ep = t * 0.7
    peindre(im, lambda X, Y: contour(X, Y) or contour(X + vers * ep, Y), (x - bras * 1.6 - h * .1, y - h, x + bras * 1.6 + h * .1, y), v)
    mousse(im, random.Random(graine), x - t * 3.4, x + t * 3.4, y, max(2.5, h * 0.09))
    return im


def pilier(lat, z, haut, graine=0):
    """Un pilier rompu de la nef : des cannelures, des tambours, une base ; la lune en fait un lisere au-dedans."""
    im = calque()
    x, y = cam.sol(lat, z)
    h, r = cam.px(haut, z), cam.px(0.105, z)
    vers = 1 if lat < 0 else -1
    ombre_portee(im, lat, z, 0.14, haut)
    tambour = cam.px(0.36, z)

    def sommet(X):
        a = (X - x) / r
        return h + r * 0.75 * (bruit(a * 1.4 + graine, graine, 2) - 0.5) + r * 0.12 * round(2 * case(round(a * 3), graine))

    def fut(X, Y):
        return abs(X - x) <= r and r * 0.9 <= y - Y <= sommet(X)

    def v(X, Y):
        a, b = (X - x) / r * vers, y - Y               # a = +1 du cote de la lune
        if b < r * 0.9:
            return 0
        angle = math.asin(max(-1, min(1, a)))
        w = 0.21 + 0.16 * max(0, a) + 0.07 * max(0, -a - 0.5) + 0.16 * (bruit(X / 6 + graine, Y / 9, 3) - 0.5)
        canne = (angle / math.pi * 11) % 1
        w += 0.08 if canne < 0.35 else -0.06 if canne > 0.7 else 0
        if a > 1 - 2.1 / r:
            w = 0.86 if bruit(Y / 5, graine, 2) > 0.34 else 0.6
        elif a > 1 - 4.4 / r:
            w = 0.58
        reste = (b - r * 0.9) % tambour
        if reste < 1:
            w = 0.10
        elif reste < 2:
            w += 0.1
        if sommet(X) - b < 1.4:
            w = 0.84
        if bruit(X / 4 + 70, Y / 4 + graine, 3) > 0.79:
            w -= 0.15                                  # un eclat parti
        return w
    peindre(im, fut, (x - r, y - h - r, x + r, y), v)

    def base(X, Y):
        a, b = abs(X - x) / r, (y - Y) / r
        return 0 <= b < 0.42 and a < 1.48 or 0.42 <= b < 0.66 and a < 1.28 + 0.08 * math.sin((b - .42) / .24 * math.pi) or 0.66 <= b < 0.92 and a < 1.10 + 0.08 * math.sin((b - .66) / .26 * math.pi)

    def vb(X, Y):
        a, b = (X - x) / r * vers, (y - Y) / r
        w = 0.32 + 0.1 * a + 0.2 * (bruit(X / 5, Y / 4 + graine, 2) - 0.5)
        if not base(X, Y - 1.1) or not base(X, Y - 1.1) or abs(b - .42) * r < .7:
            w = 0.66 + 0.16 * max(0, a)
        elif not base(X + vers * 1.1, Y):
            w = 0.82
        elif abs(b - .66) * r < .8:
            w = 0.14
        return w
    peindre(im, base, (x - r * 1.6, y - r, x + r * 1.6, y), vb)
    mousse(im, random.Random(graine), x - r * 1.6, x + r * 1.6, y, max(3, r * 0.45))
    return im


def eboulis(lat, z, taille, graine):
    """Des pierres tombees de la facade, en blocs tailles."""
    im = calque()
    r = random.Random(graine)
    d = ImageDraw.Draw(im)
    blocs = []
    for k in range(5):
        blocs.append((z + r.uniform(-.09, .12) * taille, lat + r.uniform(-.2, .2) * taille, r.uniform(.08, .13) * taille, r.uniform(.05, .08) * taille))
    for zz, la, l, h in sorted(blocs, reverse=True):
        x, y = cam.sol(la, zz)
        L, hh, p = cam.px(l, zz), cam.px(h, zz), cam.px(h, zz) * 0.5
        tour = r.uniform(-.14, .14)
        d.polygon([(x - L * 1.15, y + 1), (x + L * 1.15, y + 1), (x + L, y + p), (x - L, y + p)], fill=DALLE_O[1] + (255,))
        P = lambda a, b: (x + a * L, y - b + a * L * tour)  # noqa: E731
        face, dessus = [P(-1, 0), P(1, 0), P(1, hh), P(-1, hh)], [P(-1, hh), P(1, hh), P(.84, hh + p), P(-.84, hh + p)]
        d.polygon(face, fill=PIERRE[3] + (255,))
        d.polygon(dessus, fill=PIERRE[6] + (255,))
        d.line([P(-1, hh), P(1, hh)], fill=PIERRE[8] + (255,))
        d.line([P(-.84, hh + p), P(.84, hh + p)], fill=PIERRE[7] + (255,))
        d.line([P(-1, 0), P(1, 0)], fill=PIERRE[1] + (255,))
    px = im.load()
    bb = im.getbbox()
    tons = {PIERRE[3]: 3, PIERRE[6]: 6}
    for y in range(bb[1], bb[3]):
        for x in range(bb[0], bb[2]):
            k = tons.get(px[x, y][:3]) if px[x, y][3] else None
            if k:
                n = bruit(x / 3.2 + graine, y / 3.2, 2)
                px[x, y] = PIERRE[k + (1 if n > 0.66 else -1 if n < 0.36 else 0)] + (255,)
    x, y = cam.sol(lat, z - .08 * taille)
    mousse(im, r, x - cam.px(.24 * taille, z), x + cam.px(.24 * taille, z), y + 2, cam.px(.04, z))
    return im


# nom, fonction, position laterale, profondeur, puis la taille et le reste ; tout se tient hors de la place des ennemis
OBJETS = [
    ("Stèle du fond 1", stele, -1.72, 4.55, .27, .05, 1), ("Croix du fond 1", croix, -1.28, 4.72, .40, -.02, 2),
    ("Stèle du fond 2", stele, 1.30, 4.70, .25, -.07, 3, "ogive"), ("Croix du fond 2", croix, 1.80, 4.55, .42, .04, 4),
    ("Stèle du fond 3", stele, 2.30, 4.40, .30, .09, 5), ("Stèle du fond 4", stele, -2.25, 4.35, .30, -.06, 6, "ogive"),
    ("Croix du fond 3", croix, -2.80, 4.15, .44, .03, 7), ("Stèle du fond 5", stele, 2.80, 4.10, .30, -.03, 8),
    ("Pilier 1", pilier, -1.52, 3.40, 1.02, 3), ("Pilier 2", pilier, 1.54, 3.45, .50, 5),
    ("Stèle 1", stele, 1.95, 3.05, .34, .08, 9), ("Stèle 2", stele, -2.00, 3.00, .36, -.07, 10, "ogive"),
    ("Pilier 3", pilier, -1.33, 2.42, .62, 8), ("Pilier 4", pilier, 1.33, 2.40, 1.55, 11),
]
COINS = [  # le premier plan, dans les coins, hors de la bande des ennemis
    ("Éboulis 1", eboulis, -.74, 1.42, .62, 21), ("Éboulis 2", eboulis, .80, 1.47, .50, 22),
    ("Grande stèle", stele, -.715, 1.285, .24, -.05, 12), ("Grande croix", croix, .715, 1.275, .345, .035, 13),
]


def scene():
    """Les calques, du fond vers l'avant."""
    calques = [("Ciel", ciel()), ("Lune", lune()), ("Lointain", lointain()), ("Façade", facade()), ("Lierre", lierre()),
               ("Sol", sol()), ("Herbes", herbes())]
    for nom, dessin, lat, z, taille, *reste in OBJETS:
        x, y = cam.sol(lat, z)
        demi = cam.px(.15 if dessin is pilier else taille * .3, z)
        if not cam.libre(x - demi, x + demi, y):
            raise SystemExit(f"{nom} empiete sur la place des ennemis ou du heros")
    for nom, dessin, lat, z, taille, *reste in sorted(OBJETS + COINS, key=lambda o: -o[3]):
        calques.append((nom, dessin(lat, z, taille, *reste)))
    return calques


def plat(calques):
    out = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    for _, im in calques:
        out.alpha_composite(im)
    return out.convert("RGB")


def ecrire(calques, image, sortie):
    """Le .aseprite, un calque par objet, relu et compare au rendu."""
    check_independent(calques, {"Ciel", "Sol"})
    nom = "decor_abbaye"
    layers = []
    for i, (n, im) in enumerate(calques):
        png = work(nom, f"{i:02d}.png")
        im.save(png)
        layers.append(dict(name=n, png=png))
    ref = work(nom, "detail_ref.png")
    image.save(ref)
    nuancier = sorted({c for _, c in image.getcolors(W * H)}, key=sum)
    build(write_manifest(nom, [dict(out=os.path.abspath(sortie), ref=ref, w=W, h=H, palette=[list(c) for c in nuancier], rgb=True, layers=layers)]))


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sortie")
    ap.add_argument("--aseprite", help="ecrit aussi le .aseprite, un calque par objet")
    a = ap.parse_args()
    C = scene()
    image = plat(C)
    image.save(a.sortie)
    print(f"{a.sortie} : {len(C)} calques, {len(image.getcolors(W * H))} couleurs")
    if a.aseprite:
        ecrire(C, image, a.aseprite)
