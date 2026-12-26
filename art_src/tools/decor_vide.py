"""Le decor de combat du Vide, « les statues et la fissure », dessine entierement par le code : 640 x 360.

    python decor_vide.py <decor.png> [--aseprite <decor.aseprite>] [--ordre forest,graveyard,dungeon,hell,abyss]
                         [--decoupe <dossier>]

Le blanc a tout recouvert. Chaque lieu de la boucle est une statue de platre qui s'efface par le haut ; sa couleur ne
tient plus que dans son ombre, et une fissure noire l'avale. La camera est celle du gabarit (decor_gabarit.py).

Les statues se rangent de gauche a droite dans l'ordre ou le joueur a visite les lieux : cinq places fixes (PLACES), ou
chacune des cinq statues tient entiere, a la taille de sa place. --decoupe ecrit les 25 statues et les 25 ombres.

Une statue rend, pour chacun de ses pixels, une normale et un creux : une seule fonction, platre(), en fait la matiere.
Son haut est ensuite casse en eclats qui se detachent et derivent vers la fissure (effacer).

Une ombre a son propre calque, sous toutes les statues, pour pouvoir s'animer. Elle est entiere, la ou la statue ne l'est
plus. Elle est posee dans l'image, de son pied a sa pointe (Ombre), et non projetee : une vraie projection ecrase le bas
de la forme, et le crane ne s'y reconnait pas. Le pied, la pointe et les largeurs restent ceux d'un objet pose au sol.
"""
import argparse
import json
import math
import os
import random
from concurrent.futures import ProcessPoolExecutor

from PIL import Image, ImageDraw, ImageFilter, ImageOps

from aseprite_io import build, check_independent, work, write_manifest
from decor_crane import Crane
from decor_interieur import F, OEIL, Boite, ecran, rayon
from decor_matiere import H, W, bruit, calque, cam, case, put, ramp, ton

BLANC = ramp("7b8496 8f97a6 a5acb9 bbc1cb d0d5da dfe2e4 eaecea f3f3ef fbfaf6")
PLATRE = ramp("566079 6f7a92 8b95aa a6b0c1 c0c8d4 d6dce3 e7eaed f5f6f4 ffffff")
ENCRE = ramp("07080e 0e0f18 171925 232738 353b50")
# la couleur de chaque lieu, du pied de l'ombre a sa pointe
ROUGE = ramp("4f0c1c 6d1220 8d1b27 a8282e c23a37 d65a4c")
VERT = ramp("102f2c 17433b 1f5a47 2b6f52 3b865f 5a9f70")
BLEU = ramp("1a2b50 243c69 2f4f82 3d6699 5180ae 74a0c4")
VIOLET = ramp("231942 32255c 443474 57468e 6e5da6 8f80c0")
ORANGE = ramp("5e2712 7d3715 9c4a1c b86024 d07a36 e59a58")

FISSURE = (438, 82)               # le pied de la fissure, sur la grille
LUM = (-.52, .62, .59)            # la clarte du ciel sur le platre : du haut, un peu de la gauche


def lisse(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def mele(a, b, t):
    return tuple(round(p + (q - p) * t) for p, q in zip(a, b))


def courbe(P, n=14):
    """Une courbe de Catmull-Rom, qui passe par les points."""
    out = []
    for i in range(len(P) - 1):
        p = [P[max(0, i - 1)], P[i], P[i + 1], P[min(len(P) - 1, i + 2)]]
        for k in range(n):
            t = k / n
            out.append(tuple(.5 * (2 * p[1][j] + (p[2][j] - p[0][j]) * t + (2 * p[0][j] - 5 * p[1][j] + 4 * p[2][j] - p[3][j]) * t * t
                                   + (3 * p[1][j] - p[0][j] - 3 * p[2][j] + p[3][j]) * t ** 3) for j in (0, 1)))
    return out + [P[-1]]


# ---------------------------------------------------------------- le ciel et le sol
def ciel():
    im = calque()
    px = im.load()
    for y in range(62):
        for x in range(W):
            n = bruit(x / 150 + 3, y / 17 + .35 * bruit(x / 60, 4, 2), 3)
            put(px, x, y, ton(BLANC, .70 + .12 * lisse(4, 60, y) + .24 * (n - .5)))
    return im


def clarte_sol(X, z):
    """Une poussiere que rien n'a foulee, en rides couchees ; plus grise sous le heros, dont la cape est blanche."""
    # la cuvette grise : des courbes larges, tournees autour du heros, assez hautes pour passer derriere ses epaules
    e = math.hypot(X / 1.30, (z - 1.70) / (1.02 if z > 1.70 else 1.5)) + .20 * (bruit(X * .9 + 4, z * 1.3 + 2, 2) - .5)
    creux = lisse(1.08, .30, e)
    v = .94 + .16 * (1 - creux) * (bruit(X * 1.1 + 9, z * 1.5, 3) - .5) - .60 * creux - .11 * lisse(.62, .34, e)
    r = math.sin(z * 9 + X * 1.1 + 6.5 * bruit(X * .6, z * .8, 2))
    if z < 9:
        f = .55 + .60 * lisse(4.5, 1.6, z)
        v += -.075 * f if r > .86 else .06 * f if r > .70 else 0
        if creux > .05:                              # et des rides plus fines dans la cuvette, tournees autour de la fissure qui aspire
            r = math.sin(math.hypot(X - 1.5, z - 6.2) * 30 + 7 * bruit(X * 1.1 + 2, z * 1.4, 2))
            q = bruit(X * 2.1 + 6, z * 3.0, 2)
            v += (-.09 if r > .90 else .08 if r > .74 else 0) * (q > .48)
    return v


def sol():
    im = calque()
    px = im.load()
    for y in range(61, H):
        z = -OEIL / rayon(0, y)[1]
        for x in range(W):
            put(px, x, y, ton(BLANC, max(.15, clarte_sol(rayon(x, y)[0] * z, z))))
    for x in range(W):
        put(px, x, 60, BLANC[5 if bruit(x / 19, 3, 2) > .46 else 6])
    return im


# ---------------------------------------------------------------- la fissure
def bords(y):
    """Les deux bords de la fissure a la hauteur y."""
    cx, pied = FISSURE
    q = (y + 30) / (pied + 30)
    f = lisse(pied + 1, pied - 24, y)
    e = 21 * (.45 + .55 * math.sin(math.pi * min(1, q * .92))) * f
    m = cx + 9 * (bruit(y / 25, 8, 2) - .5) * f
    def dent(g):                                     # des pans droits, comme une assiette cassee
        k = y / 8.5
        i = math.floor(k)
        a, b = case(i, g) - .5, case(i + 1, g) - .5
        return 11 * (a + (b - a) * (k - i)) * f
    return m - e + dent(31), m + e + dent(57)


def fissure():
    """La seule chose noire : le ciel a casse comme une porcelaine, et le sol se creuse a son pied."""
    im = calque()
    px, d = im.load(), ImageDraw.Draw(im)
    cx, pied = FISSURE
    r = random.Random(12)
    def fele(x, y, a, L, c):                         # une fine felure du ciel
        while L > 0 and y < 58:
            x1, y1 = x + math.cos(a) * 6, y + math.sin(a) * 6
            d.line([(x, y + 1), (x1, y1 + 1)], fill=BLANC[8] + (255,))
            d.line([(x, y), (x1, y1)], fill=c + (255,))
            if r.random() < .20 and L > 3:
                fele(x1, y1, a + r.choice((-1, 1)) * .9, L // 2, BLANC[3])
            x, y, L, a = x1, y1, L - 1, a + r.uniform(-.45, .45)
            c = BLANC[0] if L > 3 else BLANC[3]
    for y, s, a, L in ((8, -1, 3.5, 8), (27, -1, 2.95, 6), (48, -1, 3.6, 4), (6, 1, -.2, 7), (24, 1, .25, 5), (43, 1, -.45, 4)):
        fele(bords(y)[0 if s < 0 else 1], y, a, L, PLATRE[0])
    for y in range(61, 90):                          # le puits a son pied, en ellipse eclatee
        for x in range(cx - 60, cx + 61):
            t = math.atan2((y - pied) * 5, x - cx)
            if math.hypot((x - cx) / 27, (y - pied) / 3.6) < .70 + .75 * bruit(t * 2.6 + 9, 3, 2) ** 1.5:
                put(px, x, y, ENCRE[1 if y > pied else 0])
    for a, L in ((2.75, 34), (.42, 30), (1.9, 15), (1.25, 17)):       # des felures courent au sol
        x, y = cx + math.cos(a) * 20, pied + math.sin(a) * 3
        while L > 0:
            x1, y1 = x + math.cos(a) * 6, y + math.sin(a) * 1.9 + r.uniform(-.8, .8)
            d.line([(x, y + 1), (x1, y1 + 1)], fill=BLANC[8] + (255,))
            d.line([(x, y), (x1, y1)], fill=ENCRE[2 if L > 14 else 4] + (255,))
            x, y, L = x1, y1, L - 5
    for y in range(0, pied + 1):
        a, b = bords(y)
        for x in range(round(a) - 3, round(b) + 3):
            if a <= x <= b:
                n = bruit(x / 7 + y / 30, y / 26, 3)
                put(px, x, y, ENCRE[2] if x - a < 1.4 and n > .45 else ENCRE[1] if n > .60 else ENCRE[0])
            elif y > pied - 9:
                continue
            elif x < a:                              # l'epaisseur de la porcelaine
                put(px, x, y, PLATRE[3 if a - x < 1.5 else 5])
            else:
                put(px, x, y, PLATRE[8])
    return im


def eclats(im, rampe, gauche, g):
    """Les dernieres couleurs, en eclats : ils se serrent et rapetissent en approchant de la fissure, la pointe vers elle.
    Ils passent entre les statues, jamais derriere : un point de couleur y ferait un defaut de la pierre."""
    d, r = ImageDraw.Draw(im), random.Random(g)
    faits = []
    while len(faits) < 7:
        q, a = r.random() ** 1.6, r.uniform(-1.1, 1.1) + (math.pi if gauche else 0)
        m = 20 + 88 * q
        x, y = FISSURE[0] + m * math.cos(a), 24 + m * .42 * math.sin(a) + r.uniform(-9, 9)
        libre = y < 46 and x > 380 if gauche else y < 9 and x < 545 or y < 17 and x < 474
        if not (1 < y and libre) or any(math.hypot(x - i, y - j) < 7 for i, j in faits):
            continue
        faits.append((x, y))
        t, u, c = 1.5 + 2.2 * q, math.atan2(28 - y, FISSURE[0] - x), r.randrange(1, 5)
        P = [(x + math.cos(u) * t * 1.5, y + math.sin(u) * t * 1.5), (x + math.cos(u + 2.3) * t, y + math.sin(u + 2.3) * t),
             (x + math.cos(u - 2.2) * t * .8, y + math.sin(u - 2.2) * t * .8)]
        d.polygon(P, fill=rampe[c] + (255,))
        if t > 2.4:
            d.line([P[1], P[0]], fill=rampe[min(5, c + 1)] + (255,))


# ---------------------------------------------------------------- le platre
class Statue:
    """Ce qu'une statue sait de chacun de ses pixels : (normale, clarte ajoutee). Les coordonnees sont celles de l'image,
    et peuvent en sortir : le haut du pilier depasse l'ecran."""

    def __init__(self):
        self.p = {}

    def pose(self, x, y, n, v=0.0):
        self.p[x, y] = (n, v)

    def peindre(self, g, grain=.10):
        """La matiere commune : la lumiere, le grain, les aretes qui la prennent, le contour du cote de l'ombre."""
        out = {}
        for (x, y), (n, v) in self.p.items():
            k = n[0] * LUM[0] + n[1] * LUM[1] + n[2] * LUM[2]
            c = .30 + .50 * max(0.0, k) + .10 * n[1] + v
            c += grain * (bruit(x / 5 + g * 7, y / 4 + g, 3) - .5) * 2
            if (x, y - 1) not in self.p:
                c += .16
            elif (x - 1, y) not in self.p:
                c += .10
            elif (x + 1, y) not in self.p or (x, y + 1) not in self.p:
                c -= .16
            out[x, y] = PLATRE[max(0, min(8, round(c * 8)))]
        return out


def effacer(im, pix, g, bas, haut, cote, maille=5.0):
    """Pose une statue en l'effacant par le haut : entiere sous bas, partie en eclats entre bas et haut. Chaque eclat est une
    maille irreguliere ; plus il est haut, plus il est petit et plus il derive vers la fissure."""
    px = im.load()
    r = random.Random(g)
    centres = {}
    def centre(i, j):
        if (i, j) not in centres:
            q = random.Random(i * 7919 + j * 104729 + g * 31)
            centres[i, j] = ((i + q.uniform(.12, .88)) * maille, (j + q.uniform(.12, .88)) * maille, q.random())
        return centres[i, j]
    ecarts = {}
    for (x, y), c in pix.items():
        i, j = math.floor(x / maille), math.floor(y / maille)
        d, cle = min((math.hypot(x + .5 - centre(i + a, j + b)[0], y + .5 - centre(i + a, j + b)[1]), (i + a, j + b)) for a in (-1, 0, 1) for b in (-1, 0, 1))
        if cle not in ecarts:
            cx, cy, h = centre(*cle)
            ecarts[cle] = (bas - cy) / max(1, bas - haut) + .75 * (bruit(cx / 19 + g, cy / 15, 2) - .5) + .24 * (h - .5)
        t = ecarts[cle]
        if t <= 0:
            put(px, x, y, c)
        elif t < 1 and centre(*cle)[2] > t * .72:
            rayon_ = maille * (.80 - .52 * t)
            if d < rayon_:
                l = 1 + 17 * t ** 1.5
                put(px, round(x + cote * l * .8), round(y - l * .62), c)


def gravats(im, x0, x1, y, n, g):
    """Des miettes de platre tombees autour du pied, avec leur petite ombre grise."""
    r = random.Random(g)
    px = im.load()
    for _ in range(n):
        x, yy, t = round(r.uniform(x0, x1)), round(y + r.uniform(-1.5, 3)), r.choice((1, 1, 2, 2, 3))
        for i in range(-t, t + 1):
            h = round((t - abs(i)) * .8 * r.uniform(.7, 1.2))
            put(px, x + i, yy + 1, BLANC[2])
            for j in range(h + 1):
                put(px, x + i, yy - j, PLATRE[7 if j == h else 5 if i < 1 else 3])


# ---------------------------------------------------------------- l'abbaye : le Cimetiere
def ogive(x, y, w, spring, k=1.55):
    """La distance signee au bord d'une ouverture en ogive, negative dedans."""
    x = abs(x)
    R_ = w * k
    return x - w if y < spring else math.hypot(x + R_ - w, y - spring) - R_


def abbaye_jour(x, y):
    """Ce point est-il dans le portail ou dans une fenetre ?"""
    return ogive(x, y, 12.5, 20) < 0 or y > 9 and ogive(abs(x) - 41, y, 5.5, 24) < 0


def abbaye_forme(x, y):
    """La facade au point (x, y), y vers le haut, a la taille de la place la plus proche : son relief, ou None s'il n'y a rien."""
    a = abs(x)
    if a > 56 or y < 0:
        return None
    haut = 63 + (28 - a) * .74 if a < 28 else 46
    for c, h, l in ((29.5, 66, 3.5), (52.5, 52, 3.5)):              # les contreforts et leurs pinacles
        if abs(a - c) <= l:
            haut = max(haut, h) if abs(a - c) > l - .6 else h + (l - abs(a - c)) * 2.9
            if y <= haut:
                return 3.0 if y < h - 16 else 2.2
    if a < 1.2 and 83 <= y < 92 or a < 3.6 and 86.6 <= y < 89:      # la croix du faite
        return 1.0
    if y > haut or abbaye_jour(x, y):
        return None
    p, f = ogive(x, y, 12.5, 20), ogive(a - 41, y, 5.5, 24)
    if a < 28:
        if p < 5.4:
            return -1.5 + .5 * math.floor(p / 1.8)
        q = math.hypot(x, y - 57)
        if q < 11:                                   # la rosace : huit rayons, un moyeu, un cercle
            t = math.atan2(y - 57, x)
            b = abs((t / (math.pi / 4) + .5) % 1 - .5) * (math.pi / 4) * q
            return -.8 if q < 2.6 or b < .85 or 5.6 < q < 7.0 else None
        if q < 14 or haut - y < 2.6:
            return 1.4                               # son cercle, et le rampant du pignon
    elif y > 43.2:
        return 1.3                                   # la corniche des bas-cotes
    if y > 9 and f < 2.2:
        return 1.0
    return 1.8 if y < 5 else 0


def abbaye(x0, y0, e, sens):
    im, S = calque(), Statue()
    p = 1 / e                                        # un pixel de l'image, dans les mesures de la facade
    for j in range(0, math.ceil(93 * e)):
        for i in range(-math.ceil(57 * e), math.ceil(57 * e) + 1):
            x, y = (i + .01) * p, (j + .5) * p
            r = abbaye_forme(x, y)
            if r is None:
                if abbaye_jour(x, y) and (abbaye_forme(x - 2 * p, y) is not None or abbaye_forme(x, y + 2 * p) is not None):
                    S.pose(x0 + i, y0 - j, (.6, -.5, .3), -.10)      # l'epaisseur du mur, dans l'ouverture
                continue
            l, b = abbaye_forme(x - p, y), abbaye_forme(x, y + p)
            v = 0.0
            if l is not None:
                v += .11 * max(-1.4, min(1.4, r - l))
            if b is not None:
                v += .13 * max(-1.4, min(1.4, r - b))
            if r in (0, 2.2, 3.0, 1.8):              # les pierres de taille
                k = math.floor(y / 5)
                pas, dec = 9 + 3 * case(k, 5), .5 * (k % 2)
                q = math.floor((x + 200) / pas + dec)
                v += .10 * (case(q, k + 11) - .5)
                if math.floor((y - p) / 5) != k or math.floor((x - p + 200) / pas + dec) != q:
                    v -= .085 * e
            S.pose(x0 + i, y0 - j, (0, .10, .99), v - .02 - (.1 if j == 0 else 0))
    effacer(im, S.peindre(3, .07), 3, y0 - 66 * e, y0 - 106 * e, sens, 4.6 * e)
    gravats(im, x0 - 57 * e, x0 - 48 * e, y0, 3, 5)
    gravats(im, x0 + 46 * e, x0 + 56 * e, y0, 4, 6)
    return im


# ---------------------------------------------------------------- les pins : la Foret
PINS = ((0, 6, 72, 20, 5, 44, 92, 71, 56), (-34, 2, 68, 20, 11, 40, 88, 50, 52), (34, 0, 64, 19, 8, 38, 84, 53, 50))
# milieu, recul, hauteur, demi-largeur, graine, d'ou a ou il s'efface, longueur et largeur de son ombre


def pin_points(h, demi, g, e=1.0):
    """Les pixels d'un pin sculpte, de pied (0, 0), a l'echelle e : des etages de palmes arrondies, comme taillees au ciseau."""
    r = random.Random(g)
    out = {}
    for y in range(0, round(h * .12 * e) + 1):       # le tronc
        for x in range(-round(2.4 * e), round(2.4 * e) + 1):
            u = x / (2.4 * e)
            out[x, y] = ((u * .9, 0, math.sqrt(max(0, 1 - .8 * u * u))), -.22)
    N = 7                                            # les etages, du bas vers la pointe
    y, k = h * .10, 0
    pas = h * .90 * (1 - .84) / (1 - .84 ** N)
    while k < N:
        q = (y / h - .10) / .90
        l = max(2.0, demi * (1 - q) ** .85 * (1 + .12 * (r.random() - .5)))
        ep, n, ph, dx = pas * 1.45, max(3, round(l / 2.9)), r.random(), r.uniform(-.04, .04) * l
        for i in range(-round(l * e), round(l * e) + 1):
            u = i / (l * e)
            if abs(u) >= 1:
                continue
            s = ((math.asin(u) / math.pi + .5) * n + ph) % 1
            num = math.floor((math.asin(u) / math.pi + .5) * n + ph)
            dent = 1 - abs(2 * s - 1)                # chaque palme finit en pointe, et ploie vers le dehors
            bas = -pas * (.02 + .42 * dent * (.65 + .7 * case(num + 9 * k, g))) - pas * .34 * u * u
            sommet = ep * (1 - abs(u) ** .8) - pas * .34 * u * u + 1.0
            for j in range(math.floor(bas * e), math.ceil(sommet * e) + 1):
                w = (j / e - bas) / (sommet - bas)
                if not 0 <= w <= 1:
                    continue
                nx, ny = .50 * u + .42 * (2 * s - 1), .55 - .9 * (j / e - bas < 1.1)
                m = math.sqrt(nx * nx + ny * ny + .5)
                v = .10 - .46 * lisse(.35, .95, w) * (1 - .45 * abs(u)) - (.14 if dent < .22 else 0)
                out[round(i + dx * e), round(y * e + j)] = ((nx / m, ny / m, .7 / m), v)
        y += pas
        pas *= .84
        k += 1
    return out



def pins(x0, y0, e, sens):
    im = calque()
    for dx, dy, h, demi, g, bas, haut, *_ in PINS:
        S, x, y = Statue(), round(x0 + dx * e), round(y0 - dy * e)
        for (i, j), (n, v) in pin_points(h, demi, g, e).items():
            S.pose(x + i, y - j, n, v)
        effacer(im, S.peindre(g, .05), g, y - bas * e, y - haut * e, sens, 4.2 * e)
        gravats(im, x - 12 * e, x + 12 * e, y, 4, g)
    return im


# ---------------------------------------------------------------- les tubes : le tentacule, les cornes
def tube(P, r0, r1, n=16, expo=.8):
    """L'axe d'un tube et ses rayons : [(x, y, rayon, angle, longueur)]."""
    A = courbe(P, n)
    L = [0.0]
    for a, b in zip(A, A[1:]):
        L.append(L[-1] + math.dist(a, b))
    m = len(A)
    return [(A[i][0], A[i][1], r1 + (r0 - r1) * (1 - L[i] / L[-1]) ** expo,
             math.atan2(A[min(m - 1, i + 1)][1] - A[max(0, i - 1)][1], A[min(m - 1, i + 1)][0] - A[max(0, i - 1)][0]), L[i]) for i in range(m)]


def lire_tube(T, x, y):
    """(q, travers, long, rayon, normale) au point (x, y), ou None ; un point plus loin sur le tube passe devant."""
    mieux = None
    for i, (a, b, r, t, l) in enumerate(T):
        dx, dy = x - a, y - b
        if abs(dx) > r or abs(dy) > r:
            continue
        q = math.hypot(dx, dy) / r
        if q <= 1 and (mieux is None or q < mieux[0] or i - mieux[1] > 40):
            mieux = (q, i, dx / r, dy / r, t, l, r)
    if not mieux:
        return None
    q, _, dx, dy, t, l, r = mieux
    u = -dx * math.sin(t) + dy * math.cos(t)
    return q, u, l + (dx * math.cos(t) + dy * math.sin(t)) * r, r, (dx, -dy, math.sqrt(max(0.0, 1 - q * q)))



# l'axe du tentacule, du pied a la pointe ; il s'enroule vers la fissure
AXE = ((20, 0), (28, -29), (21, -59), (-4, -79), (-29, -73), (-37, -54), (-27, -43), (-15, -50))


def tentacule(x0, y0, e, sens):
    im, S = calque(), Statue()
    T = tube([(x0 - sens * a * e, y0 + b * e) for a, b in AXE], 15.5 * e, 1.6 * e)
    xp = x0 - sens * 20 * e
    for y in range(max(0, math.floor(y0 - 98 * e)), y0 + 5):
        for x in range(math.floor(x0 - 50 * e), math.ceil(x0 + 50 * e) + 1):
            m = lire_tube(T, x + .5, y + .5)
            if not m or y > y0 + 3 * e * math.sqrt(max(0, 1 - ((x - xp) / (16 * e)) ** 2)):
                continue
            q, u, l, r, n = m
            v, u, l, r = 0.0, u * sens, l / e, r / e  # les ventouses sont dans le creux de la courbe
            if u > .30 and r > 2.4:                  # la bande des ventouses : un anneau rond, un trou sombre
                pas = r * .98 + 1.3
                c = (l / pas) % 1 - .5
                d = math.hypot(c * pas, (u - .66) * r * 1.2) / (r * .42 + .4)
                v = -.06
                if d < 1:
                    v = -.40 if d < .52 else .24
                n = (n[0] * .5, n[1] * .5, .8)
            elif u > .22 and r > 5:
                v = -.16                             # le sillon qui borde les ventouses
            elif r > 5 and (l / (r * .55 + 2.5)) % 1 < .15 and u < .1:
                v = -.10                             # les plis du dos
            S.pose(x, y, n, v)
    effacer(im, S.peindre(8, .06), 8, y0 - 80 * e, y0 - 123 * e, sens, 4.6 * e)
    gravats(im, xp - 24 * e, xp - 13 * e, y0 + 1, 4, 12)
    gravats(im, xp + 12 * e, xp + 22 * e, y0 + 1, 4, 13)
    return im


# ---------------------------------------------------------------- le crane : les Enfers
def crane(x0, y0, e, sens):
    im, S = calque(), Statue()
    cote_heros = 1 if x0 < W / 2 else -1             # il se tourne vers le heros
    C, E = Crane(.30 * cote_heros, .06, .03 * cote_heros), 31.0 * e
    cy = y0 - E                                      # la machoire touche la poussiere
    for cote in (-1, 1):
        x, y = x0 + cote * (17 + 2 * cote * cote_heros) * e, cy - 17.5 * e
        P = [(x + a * cote * e, y - b * e) for a, b in ((0, 0), (17, 1), (31, 15), (33, 33), (24, 48))]
        T = tube(P, 8.6 * e, 1.0, 16, .85)
        for y in range(max(0, math.floor(cy - 72 * e)), y0):
            for x in range(math.floor(min(t[0] - t[2] for t in T)), math.ceil(max(t[0] + t[2] for t in T)) + 1):
                m = lire_tube(T, x + .5, y + .5)
                if m:
                    q, u, l, r, n = m
                    a = (l / (r * .55 + 1.6)) % 1    # les anneaux de la corne
                    S.pose(x, y, n, (-.17 if a < .26 else .05 if a < .55 else 0) - .22 * lisse(12, 2, l / e))
    for y in range(math.floor(cy - 1.15 * E), y0 + 1):
        for x in range(round(x0 - 40 * e), round(x0 + 40 * e) + 1):
            t = C.touche((x + .5 - x0) / E, (cy - y - .5) / E)
            if not t:
                continue
            z, n, p, creux = t
            v = 0.0
            if creux < .02:                          # le fond des orbites et du nez
                v = -.42 - .5 * max(0, -n[1])
            elif creux < .06:
                v = -.05
            elif p[1] < -.76 and p[2] > .3:          # les dents : des fentes nettes, sous une ligne de gencive
                v = -.24 if p[1] > -.80 else -.40 if (p[0] / (.125 / min(1, e + .08)) + .5) % 1 < .27 else .16
            f = abs(bruit(p[0] * 2.3 + 5, p[1] * 2.3 + p[2], 3) - .5)
            if f < .014 and p[1] > .05:
                v -= .20                             # une felure du front
            S.pose(x, y, n, v)
    effacer(im, S.peindre(6, .05), 6, y0 - 69 * e, y0 - 117 * e, sens, 4.8 * e)
    gravats(im, x0 - 40 * e, x0 - 24 * e, y0 - 1, 5, 21)
    gravats(im, x0 + 24 * e, x0 + 42 * e, y0 - 1, 5, 22)
    return im


# ---------------------------------------------------------------- le pilier et sa lanterne : le Donjon
LANTERNE = ("....#....", "...###...", "..#####..", ".#######.", "#########", ".#--#--#.", ".#--#--#.", ".#--#--#.", ".#--#--#.", ".#--#--#.",
            ".#--#--#.", "#########", ".#######.", "...###...")


def pilier(x0, y0, e, sens):
    """Un vrai volume, vu de sa place ; sa lanterne pend du cote de la fissure."""
    im, S = calque(), Statue()
    Z = F * OEIL / (y0 - 60)
    p = F / Z
    X = (x0 - sens * 11 * e - W / 2) / p
    volumes = [Boite(X, Z, a, a, b, c) for a, b, c in ((.36, -.02, .10), (.31, .10, .18), (.265, .18, .235), (.215, .235, 1.42), (.25, .92, .975), (.25, .60, .64))]
    def vue(x, y):
        dx, dy = rayon(x, y)
        c = [(t, i) for i, b in enumerate(volumes) if (t := b.touche(dx, dy))]
        return min(c, key=lambda k: k[0][0]) if c else None
    fut = {}
    for y in range(max(-8, round(y0 - 116 * e)), y0 + 6):
        for x in range(max(0, round(x0 - 60 * e)), min(W, round(x0 + 60 * e))):
            t = vue(x, y)
            if not t:
                continue
            (z, n, u, v_, face), i = t
            fut.setdefault(y, []).append(x)
            v = 0.0
            if face == "dessus":
                v = .12
            elif i == 3:                             # le fut : des assises, une frise de losanges entre deux bandeaux
                if .64 < v_ < .92:
                    a = (u / .143 + .5) % 1 - .5
                    d = abs(abs(a) * 2 + abs(v_ - .78) / .12 - .86)
                    v = -.26 if d < .13 else .10 if d < .28 and v_ < .78 else 0
                    v -= .10 * lisse(.88, .92, v_)
                else:
                    k = math.floor(v_ / .19)
                    s = u / .26 + .5 * (k % 2)
                    v = .03 * (case(math.floor(s) + (7 if face == "cote" else 0), k + 3) - .5)
                    j, l = (v_ / .19) % 1 * .19 * p, (s % 1) * .26 * p
                    v += -.20 if j < 1 or l < 1 else .07 if j > .19 * p - 1 else 0
                    v -= .10 * lisse(.53, .60, v_) + .14 * lisse(.29, .235, v_)
            else:
                haut = vue(x, y - 1)
                v = .23 if i < 3 and haut and haut[1] != i else .03           # l'arete de chaque marche
            f = abs(bruit(u * 2.6 + 3, v_ * 2.1 + 6 * (face == "cote"), 3) - .5)
            if f < .010 and face == "devant" and i == 3:
                v -= .26
            S.pose(x, y, (n[0], n[1], max(.3, -n[2])), v + (.05 if face == "cote" else -.03))
    # la potence, la chaine et la lanterne
    ly = round(y0 - 76 * e)
    bord = max(fut[ly]) if sens > 0 else min(fut[ly])
    lx = bord + sens * 10
    for k in range(0, 13):
        for j in range(3):
            S.pose(bord + sens * k, ly + j, (0, 1 - j, .5), .0)
    for k in range(7):                               # le contrefort de la potence
        for j in (0, 1):
            S.pose(bord + sens * k, ly + 9 - k + j, (0, .4, .8), -.05)
    n = 2 if e < .9 else 4
    for k in range(3, 3 + n):
        S.pose(lx, ly + k, (0, 0, 1), -.3 if k % 2 else .05)
    for j, l in enumerate(LANTERNE if e > .9 else LANTERNE[:6] + LANTERNE[9:]):
        for i, c in enumerate(l):
            if c != ".":
                S.pose(lx - 4 + i, ly + 3 + n + j, ((i - 4) / 6, .5 if j < 5 else 0, .7), -.45 if c == "-" else .04)
    effacer(im, S.peindre(9, .05), 9, y0 - 86 * e, y0 - 124 * e, sens, 5.6 * e)
    gravats(im, x0 + sens * 34 * e - 6, x0 + sens * 34 * e + 6, y0 + 1, 4, 33)
    return im


# ---------------------------------------------------------------- les formes des ombres, entieres, en grand
def masque(l, h):
    m = Image.new("L", (l, h), 0)
    return m, ImageDraw.Draw(m)


def forme_abbaye(e=4):
    m, _ = masque(114 * e, 94 * e)
    a = m.load()
    for y in range(m.height):
        for x in range(m.width):
            if abbaye_forme(x / e - 57 + .01, (m.height - 1 - y) / e) is not None:
                a[x, y] = 255
    return m


def forme_pin(h, demi, g, e=4):
    P = pin_points(h, demi, g, e)
    b = round(demi * e * 1.12)
    m, _ = masque(2 * b + 1, round(h * e * 1.02))
    a = m.load()
    for x, y in P:
        if abs(x) <= b and 0 <= y < m.height:
            a[x + b, m.height - 1 - y] = 255
    # la forme pleine : on bouche les trous d'un pixel entre deux etages
    return m.filter(ImageFilter.MaxFilter(3))



def forme_tentacule(e=4):
    m, d = masque(96 * e, 96 * e)
    P = [(48 + a, 95 + b) for a, b in AXE]
    fait = 0
    for x, y, r, t, l in tube(P, 15.5, 1.6, 40):
        d.ellipse([(x - r) * e, (y - r) * e, (x + r) * e, (y + r) * e], fill=255)
        if l > fait and r > 2.6:                     # les ventouses depassent, dans le creux de la courbe
            fait, q = l + r * .98 + 1.3, r * .36
            a, b = x + math.sin(t) * r * .98, y - math.cos(t) * r * .98
            d.ellipse([(a - q) * e, (b - q) * e, (a + q) * e, (b + q) * e], fill=255)
    return m


def forme_crane(e=4):
    """Le crane de face, entier : les orbites et le nez laissent passer le jour, les dents aussi. C'est ce qui le nomme."""
    m, d = masque(124 * e, 100 * e)
    def P(*pts):
        return [((62 + s) * e, (100 - h) * e) for s, h in pts]
    def deux(pts, c):
        for s in (-1, 1):
            d.polygon(P(*[(x * s, y) for x, y in pts]), fill=c)
    d.ellipse([(62 - 24) * e, (100 - 71) * e, (62 + 24) * e, (100 - 24) * e], fill=255)
    deux([(0, 60), (24, 50), (26, 38), (25, 28), (17, 20), (15, 6), (12, 1), (0, 0)], 255)
    deux([(4, 35), (19, 47), (21.5, 36), (17, 25), (8, 25.5)], 0)                          # l'oeil, mauvais
    deux([(0, 27), (4, 16), (1, 13.5), (0, 16)], 0)
    for k in range(-3, 4):                           # les dents
        d.rectangle([(62 + k * 3.7 - .55) * e, (100 - 8) * e, (62 + k * 3.7 + .55) * e, 100 * e], fill=0)
    for s in (-1, 1):
        A = courbe([(19 * s, 55), (36 * s, 53), (50 * s, 64), (52 * s, 82), (42 * s, 98)], 40)
        for i, (x, y) in enumerate(A):
            q = 8.4 * (1 - i / len(A)) ** .8 + .7
            q *= 1.09 if (i % 13) < 8 else .95        # ses anneaux
            d.ellipse([(62 + x - q) * e, (100 - y - q) * e, (62 + x + q) * e, (100 - y + q) * e], fill=255)
    return m


def forme_pilier(e=4):
    """Le pilier entier, avec le chapiteau que la statue n'a plus, sa potence et sa lanterne."""
    m, d = masque(100 * e, 150 * e)
    def R(x0, h0, x1, h1, c=255):
        d.rectangle([(56 + x0) * e, (150 - h1) * e, (56 + x1) * e - 1, (150 - h0) * e - 1], fill=c)
    for l, a, b in ((37, 0, 9), (32, 9, 18), (28, 18, 24), (23, 24, 128), (26, 56, 63), (26, 97, 104), (28, 124, 131), (33, 131, 140), (38, 140, 150)):
        R(-l, a, l, b)
    for k in range(3):                               # la frise de losanges, a jour
        x = 56 + (k - 1) * 15
        d.polygon([(x * e, (150 - 91) * e), ((x + 5.5) * e, (150 - 80) * e), (x * e, (150 - 69) * e), ((x - 5.5) * e, (150 - 80) * e)], fill=0)
    R(-48, 116, -20, 120)
    d.line([((56 - 40) * e, (150 - 117) * e), ((56 - 22) * e, (150 - 104) * e)], fill=255, width=3 * e)
    R(-45, 104, -43, 117)
    d.polygon([((56 - 44) * e, (150 - 108) * e), ((56 - 53) * e, (150 - 97) * e), ((56 - 35) * e, (150 - 97) * e)], fill=255)
    R(-52, 78, -36, 98)
    R(-49.5, 82, -45, 95, 0)
    R(-43, 82, -38.5, 95, 0)
    return m


# ---------------------------------------------------------------- les places et les lieux
# De gauche a droite, dans l'ordre ou le joueur a visite les lieux : le milieu de la statue, son pied, de combien son
# ombre penche, ou passent ses brins (0, au ras de la fissure ; 1, a la hauteur du pied).
PLACES = ((62, 112, 14, .42), (188, 107, 8, .16), (359, 103, -4, .45), (503, 97, -16, .42), (591, 102, -13, .10))
PREMIERE = ("forest", "graveyard", "dungeon", "hell", "abyss")       # la premiere boucle, toujours la meme
NOMS = dict(forest="la forêt", graveyard="l'abbaye", dungeon="le pilier", hell="le crâne", abyss="le tentacule")
LIEUX = dict(forest=(pins, VERT, 5), graveyard=(abbaye, BLEU, 3), dungeon=(pilier, ORANGE, 9), hell=(crane, ROUGE, 6), abyss=(tentacule, VIOLET, 8))


def mesures(place):
    x, y, _, _ = PLACES[place]
    return x, y, (y - 60) / 52, 1 if x < FISSURE[0] else -1          # la taille suit la profondeur, comme le sol


def statue(lieu, place):
    x, y, e, sens = mesures(place)
    return LIEUX[lieu][0](x, y, e, sens)


def poser_ombre(im, forme, pied, pointe, l0, l1, rampe, g):
    """Une ombre, de son pied a sa pointe, qui sont des points du sol ; l0 et l1 : la largeur de la forme aux deux bouts."""
    px, a = im.load(), forme.load()
    (x0, y0), (x1, y1), (w, h) = pied, pointe, forme.size
    for y in range(y0, round(y1) + 1):
        z, q = -OEIL / rayon(0, y)[1], (y + .5 - y0) / (y1 - y0)
        if q >= 1:
            break
        for x in range(W):
            u = (x + .5 - x0 - (x1 - x0) * q) / (l0 + (l1 - l0) * q) + .5
            if not 0 <= u < 1 or a[int(u * w), int((1 - q) * h - 1e-6)] < 128:
                continue
            X = rayon(x, y)[0] * z
            # la poussiere se devine sous la couleur, qui palit vers la pointe
            v = .10 + .56 * q + 1.1 * (clarte_sol(X, z) - .94) + .22 * (bruit(X * 1.6 + g, z * 2.2, 3) - .5)
            put(px, x, y, ton(rampe, max(0, min(.92, v))))


def filets(im, place, rampe, g):
    """Du pied de la statue, la couleur file au sol vers la fissure, en brins qui se rejoignent, puis elle y monte."""
    d, r = ImageDraw.Draw(im), random.Random(g * 17)
    x0, y0, e, cote = mesures(place)
    voie = PLACES[place][3]
    xf, yf = FISSURE
    n = 7
    for k in range(n):
        s = (k + .5) / n
        a = (x0 + cote * e * (10 + 30 * s), y0 - 1 - 3 * s)
        b = (a[0] + (xf - a[0]) * .42, yf + (y0 - yf) * voie + 4 * (s - .5) + r.uniform(-.6, .6))
        c = (xf - cote * min(30 - 5 * k % 13, abs(a[0] - xf) * .22), yf + 1.5 + 2.2 * (s - .5))
        A = courbe([a, b, c, (xf - cote * (9 - 3 * s), yf - 1)], 26)
        for i in range(len(A) - 1):
            t = i / len(A)
            if bruit(t * 5 + k * 3 + g, k, 2) < .33:                # le brin s'interrompt
                continue
            coul = mele(rampe[1 + (k + g) % 3], ENCRE[1], lisse(.62, 1, t))
            d.line([A[i], A[i + 1]], fill=coul + (255,), width=2 if t < .35 and k % 2 else 1)
    for k in range(4):                               # dans le noir, elle monte encore un peu
        x, y, L = xf - cote * r.uniform(1, 9), yf - 3, r.randrange(12, 30)
        for i in range(L):
            a, b = bords(round(y - i))
            xx = x + 2.2 * math.sin(i / 6 + g + k) + (xf - x) * i / L * .5
            if a + 1 < xx < b - 1:
                d.point((round(xx), round(y - i)), fill=mele(rampe[3], ENCRE[0], .15 + .85 * i / L) + (255,))


def ombre(lieu, place, seule=False):
    """Toute la couleur d'un lieu, a une place : ses eclats dans le ciel, ses brins au sol, et son ombre ; seule : l'ombre."""
    _, rampe, g = LIEUX[lieu]
    x, y, e, sens = mesures(place)
    penche, im = PLACES[place][2], calque()
    if not seule:
        eclats(im, rampe, sens > 0, g + 31 * place)
        filets(im, place, rampe, g)
    if lieu == "forest":
        for dx, dy, h, demi, gp, _, _, long_, large in PINS:
            yp = round(y - dy * e)
            poser_ombre(im, forme_pin(h, demi, gp), (round(x + dx * e), yp), (x + dx * e * 1.12 + penche, yp + long_ * e), demi * 2.24 * e, large * e, rampe, gp)
        return im
    f, l = dict(graveyard=(forme_abbaye, 114), hell=(forme_crane, 114), abyss=(forme_tentacule, 96), dungeon=(forme_pilier, 86))[lieu]
    m = f()
    if lieu == "abyss" and sens > 0 or lieu == "dungeon" and sens > 0:
        m = ImageOps.mirror(m)
    poser_ombre(im, m, (x, y), (x + penche, y + 73 * e), l * e, l * e * 1.18, rampe, g)
    return im


def _faire(t):
    genre, *a = t
    return dict(ciel=ciel, sol=sol, fissure=fissure, statue=statue, ombre=ombre)[genre](*a)


def peindre(taches):
    """Les calques demandes, sur six processus : ("ciel",), ("statue", lieu, place), ("ombre", lieu, place)..."""
    with ProcessPoolExecutor(6) as b:
        return dict(zip(taches, b.map(_faire, taches)))


FOND = (("ciel",), ("sol",), ("fissure",))


def scene(ordre=PREMIERE, faits=None):
    """Les calques, du fond vers l'avant : le lieu, les ombres a plat, puis les statues ; ordre : les lieux, de gauche a droite."""
    for k, (x, y, *_) in enumerate(PLACES):
        demi = 56 * mesures(k)[2]
        if not cam.libre(x - demi, x + demi, y):
            raise SystemExit(f"la place {k + 1} empiete sur celle des ennemis ou du heros")
    T = [(g, l, k) for g in ("ombre", "statue") for k, l in enumerate(ordre)]
    faits = faits or peindre(list(FOND) + T)
    noms = ["Ciel", "Sol", "Fissure"] + [("Ombre : " if g == "ombre" else "Statue : ") + f"{NOMS[l]}, place {k + 1}" for g, l, k in T]
    return list(zip(noms, [faits[t] for t in list(FOND) + T]))


def plat(calques):
    out = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    for _, im in calques:
        out.alpha_composite(im)
    return out.convert("RGB")


def decouper(faits, dossier):
    """Le decor en pieces, pour que le jeu le compose selon la run : fond.png, puis une statue et une ombre par lieu et par
    place, rognees, et places.json, qui dit ou poser le coin de chacune."""
    os.makedirs(dossier, exist_ok=True)
    plat([(None, faits[t]) for t in FOND]).save(os.path.join(dossier, "fond.png"))
    pieces = {}
    for (genre, *a), im in faits.items():
        if genre in ("statue", "ombre"):
            lieu, place = a
            b, nom = im.getbbox(), f"{lieu}_{place + 1}_{genre}.png"
            im.crop(b).save(os.path.join(dossier, nom))
            pieces.setdefault(lieu, {}).setdefault(str(place + 1), {})[genre] = dict(image=nom, at=[b[0], b[1]], size=[b[2] - b[0], b[3] - b[1]])
    with open(os.path.join(dossier, "places.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(dict(size=[W, H], fond="fond.png", premiere=PREMIERE, pieces=pieces), f, ensure_ascii=False, indent=1)


def ecrire(calques, image, sortie):
    """Le .aseprite, un calque par objet, relu et compare au rendu."""
    check_independent(calques, {"Ciel", "Sol"})
    nom = "decor_vide"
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
    ap.add_argument("--ordre", default=",".join(PREMIERE), help="les cinq lieux, de gauche a droite")
    ap.add_argument("--decoupe", metavar="DOSSIER", help="ecrit aussi les pieces de toutes les places")
    a = ap.parse_args()
    ordre = tuple(a.ordre.split(","))
    if sorted(ordre) != sorted(LIEUX):
        raise SystemExit(f"--ordre veut chacun des cinq lieux une fois : {', '.join(PREMIERE)}")
    faits = None
    if a.decoupe:
        faits = peindre(list(FOND) + [(g, l, k) for g in ("ombre", "statue") for l in LIEUX for k in range(5)])
        decouper(faits, a.decoupe)
    C = scene(ordre, faits)
    image = plat(C)
    image.save(a.sortie)
    print(f"{a.sortie} : {len(C)} calques, {len(image.getcolors(W * H))} couleurs")
    if a.aseprite:
        ecrire(C, image, a.aseprite)
