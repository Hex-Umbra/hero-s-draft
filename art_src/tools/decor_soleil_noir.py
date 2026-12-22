"""Le decor de combat des Enfers, sous le soleil noir, dessine entierement par le code : 640 x 360, un calque par objet.

    python decor_soleil_noir.py <decor.png> [--niveau <n>] [--aseprite <decor.aseprite>]

Un desert de cendre rouge sous une eclipse. Le crane cornu d'un demon geant y est a demi enterre, ses os affleurent, et
des ames errent au loin. La camera est celle du gabarit (decor_gabarit.py). La lumiere vient du soleil, au fond : elle
borde les os, et tire les ombres vers nous. Un objet peint son ombre dans son propre calque.

Les mesures du sol sont en rayons de l'arc : X lateral, Y la hauteur, Z la profondeur ; celles du crane, en demi-largeurs.
"""
import argparse
import math
import os
import random
from concurrent.futures import ProcessPoolExecutor

from PIL import Image

from aseprite_io import build, check_independent, work, write_manifest
from decor_crane import Crane
from decor_interieur import F, OEIL, ecran, rayon
from decor_matiere import H, W, bruit, calque, cam, case, put, ramp, ton

CIEL = ramp("16060c 2d0912 4b0e19 721520 9c2127 c5382f e4633f f4a067 fde3b4")
CENDRE = ramp("110a10 1c1118 2a1a21 3c242a 512f35 6c4447 85605e a8827a cfaea0")
OS = ramp("16090f 2b1119 471d24 6b3331 935645 bb8463 dcb48d f7e2c0")
AME = ramp("4a3844 6e5a68 978793 c3b7bf eee8ea")

SOLEIL = (320, 35, 19)            # x, y, rayon
PENTE = .42                       # la hauteur du soleil, pour les ombres


def lisse(a, b, x):
    t = max(0, min(1, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


# ---------------------------------------------------------------- le ciel
def ciel(soleil):
    im = calque()
    px = im.load()
    sx, sy, sr = soleil
    for y in range(66):
        for x in range(W):
            dx, dy = rayon(x, y)
            Z, d = 1 / max(.004, dy), math.hypot(x + .5 - sx, y + .5 - sy)
            v = .30 + .30 * math.exp(-d / 100) + .16 * math.exp(-max(0, dy) / .035)
            v += .62 * (bruit(dx * Z * .45 + 9, Z * .3, 4) - .5) * min(1, dy * 16 + .2)
            couronne = sr + 3 + 15 * bruit(math.atan2(y - sy, x - sx) * 4 + 20, 1, 3) ** 2
            if d < sr:
                put(px, x, y, CIEL[0])
                continue
            v = min(v, .80)
            if d < sr + 1.7:
                v = 1
            elif d < couronne:
                v = max(v, .97 - .035 * (d - sr))
            put(px, x, y, ton(CIEL, v))
    return im


def montagnes():
    im = calque()
    px = im.load()
    for k, (c, bord, base, am, pas) in enumerate(((CIEL[2], CIEL[4], 62, 30, 46), (CENDRE[1], CIEL[4], 66, 24, 27))):
        for x in range(W):
            creux = lisse(20, 210, abs(x - W / 2))
            h = base - am * creux * bruit(x / pas + 9 * k, 4 + k, 2) ** 1.4 - 7 * creux * bruit(x / 6, 7 + k, 2)
            for y in range(max(0, round(h)), 74):
                put(px, x, y, bord if y - h < 1 else c)
    return im


# ---------------------------------------------------------------- le sol
SOL, COUVERT = {}, None


def terrain(lignes):
    out = {}
    def h(a, b):
        return bruit(a * .75 + 3 + b * .25, b * .55, 3) * 1.15 + .035 * bruit(a * 2.2 + 1.3 * bruit(a, b, 2), b * 6 + a * 2.5, 1)
    for y in lignes:
        z = -OEIL / rayon(0, y)[1]
        for x in range(W):
            X = rayon(x, y)[0] * z
            v = .37 + .23 * lisse(1.5, 2.1, z + .35 * (bruit(X * 1.8, z * 2, 3) - .5)) - 3.4 * (h(X, z + .05) - h(X, z)) * lisse(9, 4.5, z)
            v += .30 * (bruit(X * .42 + 5, z * .30 + X * .10, 3) - .5) * lisse(4.5, 9, z) + .07 * lisse(16, 6, z) * (bruit(X * 11, z * 7, 2) - .5)
            v += .15 * lisse(5, 16, z) - .13 * lisse(3.0, 1.35, z + .5 * (bruit(X * 2.4, z * 2.4, 3) - .5)) + .10 * math.exp(-(X / 1.1) ** 2) * lisse(3.0, 9, z)
            if z < 9 and bruit(X * 21, z * 15, 1) > .95:
                v += .13
            out[x, y] = (X, z, max(.05, v))
    return out


def sol():
    im = calque()
    px = im.load()
    for (x, y), (_, _, v) in SOL.items():
        put(px, x, y, ton(CENDRE, v))
    return im


def ombre(im, obstacles):
    """L'ombre portee de colonnes (X, Z, rayon, hauteur), tiree vers nous ; jamais par-dessus un objet deja pose."""
    px, pris = im.load(), COUVERT.load()
    zmin = min(b - h / PENTE for _, b, _, h in obstacles)
    zmax = max(b for _, b, _, _ in obstacles)
    for (x, y), (X, z, v) in SOL.items():
        if zmin < z < zmax and not pris[x, y][3]:
            for a, b, r, h in obstacles:
                t = b - z
                if 0 < t < h / PENTE and abs(X - a) < r * (1 - .35 * t * PENTE / h) + .03 * (bruit(X * 9, z * 9, 2) - .5):
                    put(px, x, y, ton(CENDRE, v - .19))
                    break


def enterrer(im, os_, y0):
    """Pose un os sur son ombre, sans ce qui passerait sous la cendre."""
    im.alpha_composite(os_.crop((0, 0, W, min(H, round(y0)))))


def tertre(im, x0, x1, y0, haut, g):
    """La cendre amassee au pied d'un objet : elle en couvre le bas."""
    px = im.load()
    for x in range(math.floor(x0), math.ceil(x1) + 1):
        u = (x - (x0 + x1) / 2) / ((x1 - x0) / 2)
        if abs(u) >= 1:
            continue
        k = haut * (1 - u * u) ** .6 * (.45 + 1.1 * bruit(x / 11 + g, g, 3))
        for y in range(round(y0 - k), round(y0 + haut * .30 * math.sqrt(1 - u * u)) + 1):
            q = (y - y0 + k) / max(1, k)
            put(px, x, y, ton(CENDRE, (.80 if y - y0 + k < 1 else .56 - .22 * min(1, q)) + .16 * (bruit(x / 5 + g, y / 3, 2) - .5)))


# ---------------------------------------------------------------- les os
def tube(im, pts, soleil, g, base=.30, anneaux=0, sous=None, rampe=OS):
    """Un os ou une corne : des points (x, y, rayon) a l'ecran. Le cote du soleil prend un lisere clair. sous(x) : la
    hauteur du sol, sous laquelle rien ne se peint."""
    px = im.load()
    sx, sy, _ = soleil
    total = 0
    for (xa, ya, ra), (xb, yb, rb) in zip(pts, pts[1:]):
        L = math.hypot(xb - xa, yb - ya) or 1e-6
        nx, ny = -(yb - ya) / L, (xb - xa) / L
        if nx * (sx - xa) + ny * (sy - ya) < 0:
            nx, ny = -nx, -ny
        for i in range(math.ceil(L * 2)):
            t = i / (L * 2)
            x, y, r = xa + (xb - xa) * t, ya + (yb - ya) * t, ra + (rb - ra) * t
            s = total + t * L
            m = max(1, math.ceil(r * 2))
            for j in range(-m, m + 1):
                u = j / m
                a, b = round(x + nx * r * u), round(y + ny * r * u)
                if sous and b > sous(a):
                    continue
                v = base + .30 * max(0, u) ** 1.5 - .18 * max(0, -u) + .24 * (bruit(s / 9 + g, u * 1.6 + g, 3) - .5)
                if anneaux and ((s + u * u * 2.5) / anneaux) % 1 < .26:
                    v -= .15
                if (1 - u) * r < 1.2 and r > .8:
                    v = .86
                put(px, a, b, ton(rampe, v))
        total += L


def courbe(P, n=60):
    """Une courbe de Bezier sur des points (x, y, rayon)."""
    out = []
    for i in range(n + 1):
        Q, t = list(P), i / n
        while len(Q) > 1:
            Q = [tuple(a + (b - a) * t for a, b in zip(p, q)) for p, q in zip(Q, Q[1:])]
        out.append(Q[0])
    return out


BOSSES = [(0, -.34, .62, .46, .58), (0, -.08, .56, .34, .60)]                      # le front : x, y, demi-axes, relief
for _s in (-1, 1):
    BOSSES += [(_s * .40, .16, .41, .46, .36), (_s * .46, -.02, .26, .30, .48), (_s * .50, .24, .30, .20, .50), (_s * .34, .44, .26, .22, .52)]
BOSSES += [(0, .34, .15, .40, .78), (0, .60, .36, .34, .64), (0, .80, .31, .18, .62)]   # l'arete du nez, le museau


def relief(u, v):
    h = 0
    for a, b, rx, ry, k in BOSSES:
        q = 1 - ((u - a) / rx) ** 2 - ((v - b) / ry) ** 2
        if q > 0:
            h = max(h, k * (.40 + .60 * math.sqrt(q)))
    a = abs(u)                                       # l'arcade, froncee vers le nez
    d = abs(v - (.02 - .40 * a)) / .085
    if .06 < a < .72 and d < 1:
        h += .17 * (1 - d * d)
    return h


def orbite(u, v):
    """Positif dans un oeil ou dans le nez, negatif en dehors."""
    a = abs(u)
    x, y = a - .325, v - .125
    c, s = math.cos(.30), math.sin(.30)
    x, y = x * c + y * s, -x * s + y * c
    oeil = 1 - (abs(x) / .215) ** 2.4 - (abs(y) / .175) ** 2.4 if v > .10 - .40 * a else -1
    nez = 1 - ((a - .055) / .052) ** 2 - ((v - .52 - .6 * a) / .115) ** 2
    return max(oeil, nez)


def dent(u, v):
    """Dans une dent de la machoire du haut ? Les crocs sont les plus longs."""
    a = abs(u)
    for x, l, w in ((.035, .10, .032), (.105, .09, .032), (.190, .27, .052), (.268, .11, .034)):
        q = (v - .88) / l
        if -1 < q < 1 and abs(a - x) < w * (1 - max(0, q) ** 1.6):
            return True
    return False


def tete(im, x0, cy, S, ang, soleil, base=.16):
    """Un crane vu de face, a contre-jour : la lumiere prend le haut et le cote du soleil."""
    px = im.load()
    c, s = math.cos(ang), math.sin(ang)
    lx = max(-.62, min(.62, (soleil[0] - x0) / 260))
    for y in range(max(0, round(cy - S * 1.0)), min(H, round(cy + S * 1.25))):
        for x in range(round(x0 - S * 1.1), round(x0 + S * 1.1) + 1):
            a, b = (x + .5 - x0) / S, (y + .5 - cy) / S
            u, v = a * c + b * s, -a * s + b * c
            u += .03 * (bruit(v * 5, 3, 2) - .5) * (S > 30)
            h, d = relief(u, v) if v < .90 else 0, dent(u, v)
            if h <= 0 and not d:
                continue
            p = 1.4 / S
            o = orbite(u, v)
            if o > 0:
                put(px, x, y, ton(OS, .02 + .13 * (o < .30 and v > .10)))
                continue
            if d and v > .80:
                put(px, x, y, ton(OS, .74 - .30 * (v - .80) - (.30 if not dent(u - lx * 1.3 / S * 2, v) else 0) * (S > 30)))
                continue
            nx, ny = (relief(u - p, v) - relief(u + p, v)) / (2 * p), (relief(u, v - p) - relief(u, v + p)) / (2 * p)
            n = math.sqrt(nx * nx + ny * ny + 1)
            lum = max(-.22, (nx * lx - ny * .72 + .30) / n)
            t = base + .66 * lum + .15 * (bruit(u * 7 + 3, v * 7, 3) - .5)
            if orbite(u, v - 1.6 / S) > 0 or orbite(u - 1.6 / S, v) > 0 and u > 0:
                t += .20                             # la levre basse des orbites prend la lumiere
            if S > 30 and v < 0:
                f = abs(bruit(u * 2.6 + 11, v * 2.6 + 4, 3) - .5)
                t -= .16 if f < .011 else 0
            if v > .80:
                t -= .12
            if relief(u, v - 1.5 / S) <= 0 or relief(u + math.copysign(1.5 / S, lx), v) <= 0:
                t = .92
            put(px, x, y, ton(OS, t))


# le crane du demon : X, Z, demi-largeur en pixels, sa pose (lacet, tangage, roulis), et la hauteur de la cendre sur lui
CRANE = (-2.62, 6.0, 86, (.56, .34, .27), .13)


def felure(x, z):
    """La distance a la plus proche des felures du front : des traits brises, qui partent de la crete."""
    d = 9
    for a, b, pas in ((.04, .55, (.20, -.10)), (.24, .45, (.05, -.22)), (.29, .23, (.16, -.05)), (-.10, .20, (-.20, -.12)), (-.30, .08, (-.04, -.24)), (.24, .45, (.17, .08))):
        n = _seg(x + .03 * (bruit(x * 16, z * 16, 2) - .5), z, a, b, a + pas[0], b + pas[1], 0, True)
        d = min(d, n)
    return d


def _vues(lignes):
    """Ce qu'on voit du crane, ligne par ligne : le calcul se partage."""
    C, S = Crane(*CRANE[3]), CRANE[2]
    return [(i, j, h) for j in lignes for i in range(-88, 100) if (h := C.touche((i + .5) / S, -(j + .5) / S))]


def corne(C, k, S, x0, cy):
    """L'axe d'une corne a l'ecran ; k : son cote."""
    P = ((.42, .52, .02, .22), (1.05, .98, -.12, .22), (1.72, 1.02, -.50, .19), (2.20, .40, -.30, .14), (2.15, 1.45, .50, .012))
    pts = [(C.point((k * a, b, c)), r) for a, b, c, r in P]
    return courbe([(x0 + S * q[0], cy - S * q[1], S * r) for q, r in pts])


def crane(soleil, vues):
    """La tete du demon, de trois quarts, renversee vers le soleil et prise aux trois quarts dans la cendre."""
    X, Z, S, pose, niveau = CRANE
    im, haut, C = calque(), calque(), Crane(*pose)
    x0, yb = ecran(X, 0, Z)
    cy = yb + S * niveau
    r = S / (F / Z)
    ombre(im, [(X, Z, r * .82, .75), (X + r * 1.2, Z, r * .55, .60)])
    tube(haut, corne(C, 1, S, x0, cy), soleil, 7, .24, S * .085)
    px = haut.load()
    vu = {(i, j): h for i, j, h in vues}
    for (i, j), (z, n, p, o) in vu.items():
        lum = max(-.25, n[0] * .50 + n[1] * .62 + n[2] * .30)
        grain = bruit(p[0] * 6 + 9, p[1] * 6 + p[2] * 5, 3) - .5
        t = .19 + .52 * lum + .16 * grain
        if o < .02:                                  # dans l'orbite : le noir, puis un fond qui prend un peu de jour
            t = .02 + .16 * max(0, n[1]) + .06 * (p[2] > .62)
        else:
            f, g = (felure(p[0] + d, p[2] + d) for d in (0, .022))
            if p[1] > .05 and f < .016:              # une felure, et son bord eclaire
                t -= .26
            elif p[1] > .05 and g < .016:
                t += .10
            if bruit(p[0] * 15, p[1] * 15 + p[2] * 13, 1) > .86:
                t -= .10
            if o < .045:                             # la levre de l'orbite
                t += .16 if n[1] > -.1 else -.06
        devant = vu.get((i, j - 1)), vu.get((i + 1, j))
        if any(d is None or z - d[0] > .22 for d in devant) and o > .02:
            t = max(t, .90 if devant[0] is None or devant[1] is None else .66)
        put(px, round(x0) + i, round(cy) + j, ton(OS, t))
    tube(haut, corne(C, -1, S, x0, cy), soleil, 5, .24, S * .085)
    # la cendre monte derriere la tete et entre dans l'orbite
    sol_ = calque()
    ps = sol_.load()
    for x in range(0, round(x0 + S * 1.3)):
        u = (x - x0) / S
        h = yb + 5 - S * (.30 * math.exp(-((u + .95) / .55) ** 2) + .13 * math.exp(-((u - .30) / .60) ** 2)) - 7 * (bruit(x / 13, 5, 3) - .4)
        fin = yb + 6 + 10 * lisse(1.3, .4, abs(u + .2))
        for y in range(round(h), H):
            haut.putpixel((x, y), (0, 0, 0, 0))
            if y <= fin:
                q = y - h
                put(ps, x, y, ton(CENDRE, (.84 if q < 1 else .60 - .010 * q) + .20 * (bruit(x / 9, y / 4, 3) - .5)))
    im.alpha_composite(haut)
    im.alpha_composite(sol_)
    return im


def cote_plantee(soleil, X, Z, haut, large, r, g, coupe=1.0):
    """Une cote plantee seule dans la cendre, recourbee, parfois brisee."""
    im = calque()
    x0, yb = ecran(X, 0, Z)
    p = F / Z
    ombre(im, [(X, Z, r * 1.2, haut * coupe * .8), (X + large * .3, Z, r, haut * coupe)])
    P = [(x0, yb + 3, r * p * 1.15), (x0 - large * .55 * p, yb - haut * .60 * p, r * p), (x0 + large * .10 * p, yb - haut * 1.12 * p, r * p * .8), (x0 + large * p, yb - haut * p, r * p * .25)]
    tube(im, courbe(P)[:round(61 * coupe)], soleil, g, .32)
    tertre(im, x0 - r * p * 3.4, x0 + r * p * 3.4, yb + 2, r * p * 1.5, g)
    return im


def vertebres(soleil):
    """L'echine du geant, qui affleure derriere le crane et s'enfonce dans la cendre."""
    im = calque()
    for k in range(7):
        X, Z = 2.0 + k * .62 + .12 * math.sin(k * 2), 13.4 - k * .92
        x0, yb = ecran(X, 0, Z)
        p, t = F / Z, .26 - .012 * k
        ombre(im, [(X, Z, t * .8, t * 1.5)])
        for s in (-1, 1):
            tube(im, courbe([(x0, yb - t * .5 * p, t * .30 * p), (x0 + s * t * 1.0 * p, yb - t * .8 * p, t * .22 * p), (x0 + s * t * 1.5 * p, yb - t * .15 * p, t * .10 * p)], 16), soleil, k, .26)
        tube(im, courbe([(x0, yb, t * .62 * p), (x0, yb - t * p, t * .52 * p), (x0 + t * .3 * p, yb - t * 2.2 * p, t * .12 * p)], 20), soleil, k + 3, .34)
        tertre(im, x0 - t * 1.7 * p, x0 + t * 1.7 * p, yb + 1, t * .45 * p, k)
    return im


def main_geante(soleil):
    """Une main du geant, qui sort de la cendre a droite, les doigts recourbes."""
    im = calque()
    X, Z = 2.34, 4.55
    x0, yb = ecran(X, 0, Z)
    p = F / Z
    doigts = ((.40, 16, .62), (.21, 9, .86), (.02, 1, .95), (-.17, -8, .86), (-.36, -24, .50))   # sa base, son angle, sa longueur
    ombre(im, [(X + d, Z, .05, l * .8) for d, _, l in doigts])
    for k, (d, ang, l) in enumerate(doigts):
        x, y, a = x0 + d * p, yb + 5, math.radians(ang)
        for i, (part, plie, r) in enumerate(((.44, 0, .060), (.29, -20, .050), (.20, -34, .042), (.17, -34, .036))):
            a += math.radians(plie)
            L, r = part * l * p, r * p
            bx, by = x + math.sin(a) * L, y - math.cos(a) * L
            q = lambda t: (x + (bx - x) * t, y + (by - y) * t)
            if i == 3:                               # la griffe
                tube(im, [(x, y, r), (*q(.5), r * .75), (*q(1.15), .4)], soleil, k * 5, .16)
            else:
                tube(im, [(x, y, r * 1.05), (*q(.20), r * .66), (*q(.75), r * .60), (*q(.95), r * 1.0)], soleil, k * 5 + i, .28)
            x, y = bx, by
    tertre(im, x0 - .58 * p, x0 + .66 * p, yb + 4, .15 * p, 9)
    return im


def restes(soleil, cote):
    """De petits ossements, au premier plan : deux cranes d'hommes, un femur, des cotes."""
    im = calque()
    for X, Z, S, ang in ((-1.13, 2.30, 10, -.3), (-1.08, 2.04, 12, .22)) if cote < 0 else ((1.10, 2.16, 13, -.28),):
        x0, yb = ecran(X, 0, Z)
        ombre(im, [(X, Z, .05, .10)])
        haut = calque()
        tete(haut, x0, yb - S * .62, S, ang, soleil, .26)
        enterrer(im, haut, yb + 1)
        tertre(im, x0 - S * 1.5, x0 + S * 1.5, yb + 1, S * .35, round(S))
    x0, yb = ecran(1.05 * cote, 0, 1.86 if cote < 0 else 1.98)
    a, b = (x0 - 17 * cote, yb + 1), (x0 + 13 * cote, yb - 6)
    q = lambda t: (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
    tube(im, [(*a, 3.4), (*q(.15), 1.9), (*q(.85), 1.8), (*b, 3.4)], soleil, 4, .36)
    return im


# ---------------------------------------------------------------- les ames
def _seg(u, q, a, b, c, d, e, distance=False):
    t = max(0, min(1, ((u - a) * (c - a) + (q - b) * (d - b)) / ((c - a) ** 2 + (d - b) ** 2)))
    n = math.hypot(u - a - (c - a) * t, q - b - (d - b) * t)
    return n if distance else n < e


def ame(X, Z, g, sens, pose):
    """Une ame : un corps voute sous un linceul, sans pieds, qui s'effiloche. pose : 0, les bras tombants ; 1, un bras
    tendu ; 2, le visage dans les mains ; 3, la tete renversee, les bras ouverts."""
    im = calque()
    px = im.load()
    x0, yb = ecran(X, .03, Z)
    h = (.36 + .05 * (case(g, 2) - .5)) * F / Z
    pres = h > 20
    tx, ty = ((.13, .885), (.14, .885), (.15, .85), (.02, .915))[pose]
    bras = (((.02, .72, .10, .52, .034), (.10, .52, .13, .36, .028)), ((.03, .73, .20, .68, .034), (.20, .68, .36, .74, .026)),
            ((.02, .70, .16, .62, .034), (.16, .62, .19, .80, .030)), ((.02, .74, .20, .82, .032), (.20, .82, .27, .97, .026), (-.05, .74, -.20, .84, .030), (-.20, .84, -.25, .98, .024)))[pose]
    for y in range(round(yb - h * 1.08), round(yb) + 1):
        q = (yb - y - .5) / h                        # 0 en bas, 1 au sommet
        for x in range(round(x0 - h * .62), round(x0 + h * .62) + 1):
            u = (x + .5 - x0) / h * sens             # vers l'avant
            w = u + .09 * (1 - q) ** 2 * math.sin(q * 8 + g) + .30 * max(0, .5 - q) ** 1.4
            t = math.hypot((u - tx) / .080, (q - ty) / .098)
            dos = .05 * lisse(.35, .8, q)
            demi = .125 * lisse(.86, .72, q) if q > .64 else .125 - .015 * lisse(.64, .5, q) + .035 * lisse(.5, .15, q)
            buste = .0 < q < .86 and abs(w - dos) < demi
            main = any(_seg(u, q, *b) for b in bras)
            if not (t < 1 or buste or main):
                continue
            if q < .36 and bruit(w * 16 + g, q * 3.5, 2) > .26 + q * 1.6:       # le linceul en lambeaux
                continue
            if t < 1:
                a, b = (u - tx) / .080, (q - ty) / .098
                v = .74 - .12 * a + .22 * max(0, b)
                if pres and pose != 2 and (math.hypot(a - .10, b - .12) < .24 or math.hypot(a - .72, b - .12) < .22 or math.hypot(a - .45, b + .52) < .26):
                    v = .0                           # les yeux creux, la bouche ouverte
                elif not pres and h > 12 and abs(a - .45) < .4 and abs(b) < .3:
                    v = .30
            elif main:
                v = .80
            else:
                v = .16 + .55 * lisse(0, .8, q) - .9 * max(0, -(w - dos)) - .10 * (abs(w - dos) > demi - 1 / h)
                v += .34 * (bruit((w - dos) * 17 + g * 3, q * 2.2, 2) - .5)     # les plis
            put(px, x, y, ton(AME, v))
    return im


# les ames, tirees au sort par plaques, loin de l'axe du soleil et des objets
AMES = ((-.52, 12.5, 1, 1, 0), (.98, 7.4, 2, -1, 1), (1.72, 9.6, 3, -1, 0), (-1.28, 9.2, 4, 1, 2), (2.75, 9.0, 5, -1, 0), (-4.75, 8.9, 6, 1, 3), (1.6, 15.5, 7, 1, 0),
        (-2.2, 14.5, 8, 1, 1), (4.9, 12.0, 9, -1, 0), (-.80, 6.9, 10, 1, 0), (-6.4, 12, 11, 1, 2), (.50, 11.4, 12, -1, 3), (-1.05, 7.3, 13, 1, 1), (.42, 7.0, 14, -1, 2), (1.42, 6.3, 15, -1, 3),
        (-2.9, 12.0, 16, 1, 0), (-1.55, 17, 17, 1, 0), (.9, 18, 18, -1, 0), (2.9, 16, 19, -1, 2), (4.2, 17, 20, -1, 1), (6.6, 15, 21, -1, 0), (-4.3, 17, 22, 1, 0), (-6.2, 18, 23, 1, 3),
        (2.05, 7.2, 24, -1, 0), (3.55, 13.8, 25, -1, 3), (-.42, 8.8, 26, 1, 0), (-1.02, 5.6, 27, 1, 0), (1.05, 5.4, 28, -1, 1), (2.42, 11.8, 29, 1, 0), (-.18, 16.5, 30, 1, 1), (-2.05, 10.6, 31, -1, 3), (1.22, 11.8, 32, -1, 2))


def poussiere():
    """La cendre et les braises qui volent."""
    im = calque()
    px = im.load()
    r = random.Random(8)
    for _ in range(120):
        x, y, q = r.randrange(W), r.randrange(H), r.random()
        put(px, x, y, CIEL[6] if q > .82 else CENDRE[6])
        if q > .82:
            put(px, x + 1, y - 1, CIEL[5])
    return im


# ce qui se dresse pres de l'arc : son pied, sa demi-largeur en pixels
OCCUPE = (("Le crane", *CRANE[:2], CRANE[2]), ("La main", 2.34, 4.55, 62), ("Un crane d'homme", -1.13, 2.30, 10), ("Un crane d'homme", 1.10, 2.16, 13),
          ("Une cote", -2.42, 4.15, 20))


def scene():
    """Les calques, du fond vers l'avant."""
    global COUVERT
    COUVERT = calque()
    SOL.clear()
    with ProcessPoolExecutor(6) as bassin:
        sols = [bassin.submit(terrain, range(64 + k, H, 6)) for k in range(6)]
        faces = [bassin.submit(_vues, range(-90 + k, 26, 6)) for k in range(6)]
        for f in sols:
            SOL.update(f.result())
        vues = [h for f in faces for h in f.result()]
    soleil = SOLEIL
    objets = [("Échine", 13, lambda: vertebres(soleil)), ("Crâne", CRANE[1], lambda: crane(soleil, vues)), ("Main", 4.55, lambda: main_geante(soleil)),
              ("Restes de gauche", 2, lambda: restes(soleil, -1)), ("Restes de droite", 1.9, lambda: restes(soleil, 1))]
    for k, c in enumerate(((-1.35, 11.2, 1.0, -.55, .085, 1, .62), (-1.95, 13.5, 1.1, .5, .085, 2),
                           (1.15, 14, 1.0, .5, .08, 6, .7), (-2.42, 4.15, .62, .34, .06, 7), (-2.62, 3.75, .42, .22, .05, 8, .66))):
        objets.append((f"Côte {k + 1}", c[1], lambda c=c: cote_plantee(soleil, *c)))
    for k, a in enumerate(AMES):
        objets.append((f"Âme {k + 1}", a[1], lambda a=a: ame(*a)))
    for nom, X, Z, l in OCCUPE:
        x, y = ecran(X, 0, Z)
        if not cam.libre(x - l, x + l, y):
            raise SystemExit(f"{nom} empiete sur la place des ennemis ou du heros")
    calques = [("Ciel", ciel(soleil)), ("Montagnes", montagnes()), ("Sol", sol())]
    for nom, _, f in sorted(objets, key=lambda o: -o[1]):
        im = f()
        COUVERT.alpha_composite(im)
        calques.append((nom, im))
    return calques + [("Cendre au vent", poussiere())]


def plat(calques):
    out = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    for _, im in calques:
        out.alpha_composite(im)
    return out.convert("RGB")


def ecrire(calques, image, sortie):
    """Le .aseprite, un calque par objet, relu et compare au rendu."""
    check_independent(calques, {"Ciel", "Sol"})
    nom = "decor_soleil_noir"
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
    ap.add_argument("--niveau", type=float, default=CRANE[4], help="la hauteur de la cendre sur le crane : plus grand, plus enterre")
    ap.add_argument("--aseprite", help="ecrit aussi le .aseprite, un calque par objet")
    a = ap.parse_args()
    CRANE = CRANE[:4] + (a.niveau,)
    C = scene()
    image = plat(C)
    image.save(a.sortie)
    print(f"{a.sortie} : {len(C)} calques, {len(image.getcolors(W * H))} couleurs")
    if a.aseprite:
        ecrire(C, image, a.aseprite)
