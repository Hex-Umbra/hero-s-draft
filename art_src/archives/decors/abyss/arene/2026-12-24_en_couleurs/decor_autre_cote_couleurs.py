"""Le decor de combat des Abysses, « l'autre cote », dessine entierement par le code : 640 x 360, un calque par objet.

    python decor_autre_cote.py <decor.png> [--theme noir|encre|violet] [--etoiles] [--aseprite <decor.aseprite>]

Une mer noire et lisse, hors du monde, qui rend les etoiles. Un oeil geant s'y leve a demi ; son reflet le complete. Des
tentacules et des steles gravees en sortent. La camera est celle du gabarit (decor_gabarit.py).

La mer est un miroir : un pixel d'eau rend le ciel qui est a la meme hauteur au-dessus de l'horizon, decale par la pente
des vagues (ONDE). Un objet peint son reflet dans son propre calque, par le meme decalage. Le ciel se calcule bien plus
haut que l'ecran : une voie d'etoiles y passe, qu'on ne voit que dans l'eau, et c'est elle qui eclaire la mer sous l'arc.

Tout est en noir et blanc : les trefonds, pas l'espace. Deux lumieres : l'oeil, au fond a gauche ; la galaxie, a droite.
Les mesures du sol sont en rayons de l'arc : X lateral, Y la hauteur, Z la profondeur.
"""
import argparse
import math
import os
import random
from concurrent.futures import ProcessPoolExecutor

from PIL import Image

from aseprite_io import build, check_independent, work, write_manifest
from decor_interieur import F, OEIL, Boite, ecran, rayon
from decor_matiere import H, W, bruit, calque, cam, case, put, ramp, ton

# les rampes, une par matiere, dans chaque theme de couleurs ; IRIS_ est celle de l'oeil, OR celle des signes des steles
NOIR = dict(
    ASTRE=ramp("000000 030303 070707 0c0c0c 141414 1f1f1f 5c5c5c a2a2a2 d8d8d8 ffffff"),
    MER=ramp("010101 050505 0b0b0b 131313 202020 343434 4e4e4e 787878 b0b0b0 ececec"),
    CHAIR=ramp("040404 101010 202020 343434 4b4b4b 666666 8a8a8a bcbcbc f2f2f2"),
    VENTOUSE=ramp("0a0a0a 222222 424242 6c6c6c 9c9c9c cccccc"),
    BLANC=ramp("0e0e0e 202020 3a3a3a 5c5c5c 848484 b0b0b0 dadada"),
    IRIS_=ramp("0a0a0a 262626 5a5a5a a0a0a0 dcdcdc ffffff"),
    OR=ramp("0e0e0e 303030 646464 a4a4a4 dedede ffffff"),
    PIERRE=ramp("060606 121212 212121 333333 474747 5f5f5f 7d7d7d a8a8a8 e2e2e2"))
COULEUR = dict(
    ASTRE=ramp("05040f 0a0820 150e36 27154f 431f6a 6d2f80 a44a8c d97d98 f7bfae fff3d6"),
    MER=ramp("04050d 070a17 0b1122 101931 182542 233356 34456e 4f5f8c 8593b8 ccd6e4"),
    CHAIR=ramp("07060f 120c1e 21142f 351f42 4e2e55 6d4268 93607d bd8996 e6bfae"),
    VENTOUSE=ramp("160d20 38213f 623b58 8d5c70 b4838b d9b0a6"),
    BLANC=ramp("22142e 412a45 684a5c 8f6f72 b3958a d2bba3 ecdfc2"),
    IRIS_=ramp("2a1420 5a2a20 95501f d08a2c f3c552 fff0a8"),
    OR=ramp("2a1420 5a2a20 95501f d08a2c f3c552 fff0a8"),
    PIERRE=ramp("080a14 11141f 1d2130 2c3142 3e4456 545a6b 737888 9a9ca6 c9c4c0"))
THEMES = dict(noir=NOIR, encre=COULEUR,
              violet={**COULEUR, "MER": ramp("06050f 0c0a1e 14102b 1e173b 2c2250 3e3167 56467f 77659c a492b9 d8c9d8")})
globals().update(NOIR)

IRIS = (186, 100, 47, 34)         # l'oeil : x, demi-largeur, hauteur des paupieres, hauteur de l'ouverture
GALAXIE = (432, 30)
ZH = cam.z_heros


def lisse(a, b, x):
    t = max(0, min(1, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def mele(a, b, t):
    return tuple(round(p + (q - p) * t) for p, q in zip(a, b))


# ---------------------------------------------------------------- le ciel, bien plus haut que l'ecran
def cieux(x, e):
    """La clarte du ciel en x, a e pixels au-dessus de l'horizon ; e depasse l'ecran, pour les reflets."""
    a, b = x / 150, e / 62
    p, q = bruit(a * 1.3 + 3, b * 1.7 + 8, 3) - .5, bruit(a * 1.2 + 31, b * 1.4 + 2, 3) - .5
    n = bruit(a * 1.8 + 2.4 * p + 5, b * 2.0 + 2.4 * q + 1, 4)
    v = .20 + .62 * (n - .42) + .16 * math.exp(-e / 13)                              # le bord du monde luit un peu
    v += .13 * math.exp(-((x - GALAXIE[0]) / 130) ** 2 - ((e - 30) / 40) ** 2)
    c = 104 + 40 * abs(math.sin((x - 330) / 215)) + 16 * math.sin(x / 90) + 24 * p                                # la voie d'etoiles, hors de l'ecran
    d = abs(e - c) / (56 + 24 * bruit(x / 70, 4, 2))
    if d < 1:
        v += .30 * (1 - d * d) * (.55 + .9 * n) - .16 * (abs(q) < .035 and d < .5)
    return v


def ciel():
    im = calque()
    px = im.load()
    for y in range(62):
        for x in range(W):
            put(px, x, y, ton(ASTRE, max(.04, min(.52, cieux(x, 60 - y)))))
    for x, y, q in ETOILES if ETOILE else ():
        if y < 59:
            put(px, x, y, ASTRE[9 if q > .72 else 7 if q > .3 else 6])
            if q > .955:
                for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    put(px, x + i, y + j, ASTRE[7])
    return im


_r = random.Random(12)
ETOILES = [(_r.randrange(W), _r.randrange(1, 59), _r.random()) for _ in range(250)]


def spirale(x, y):
    """La clarte de la galaxie en ce point du ciel, None en dehors. Un disque penche, deux bras, de la poussiere."""
    cx, cy = GALAXIE
    dx, dy = x + .5 - cx, y + .5 - cy
    c, s = math.cos(-.17), math.sin(-.17)
    u, v = (dx * c + dy * s) / 72, (-dx * s + dy * c) / 23
    r = math.hypot(u, v)
    if r > 1.12:
        return None
    a = math.atan2(v, u)
    b = .5 + .5 * math.cos(2 * (a - 3.1 * math.log(r + .06)) + 1.1)                  # les bras
    g = bruit(u * 7 + 3, v * 5, 3)
    t = 1.10 * math.exp(-(r / .20) ** 1.5) + (.30 + .62 * b ** 1.6) * lisse(1.12, .15, r + .22 * (g - .5)) * (.60 + .8 * g)
    if .20 < r < .95 and b < .32 and g > .47:                                        # la poussiere, entre les bras
        t -= .16
    return t


def galaxie():
    """La galaxie, et son image dans l'eau."""
    im = calque()
    px = im.load()
    for y in range(60):
        for x in range(GALAXIE[0] - 90, GALAXIE[0] + 91):
            t = spirale(x, y)
            if t is not None and t > .37:
                put(px, x, y, ton(ASTRE, t))
    r = random.Random(4)
    for _ in range(46):
        a, d = r.random() * 6.283, r.random() ** .6 * .95
        x, y = round(GALAXIE[0] + 70 * d * math.cos(a)), round(GALAXIE[1] + 21 * d * math.sin(a) - 12 * d * math.cos(a))
        if 0 < y < 58:
            put(px, x, y, ASTRE[9 if r.random() > .5 else 8])
    haut = im.copy().load()
    for y in range(61, 124):
        for x in range(GALAXIE[0] - 110, GALAXIE[0] + 111):
            i, j = eau(x, y, 60)
            if 0 <= i < W and 0 <= j < 60 and haut[i, j][3]:
                k = ASTRE.index(haut[i, j][:3])
                if ONDE[x, y][2] > .30 * (y - 60) / 60 + .52:
                    continue
                put(px, x, y, mele(ASTRE[max(3, k - 1)], MER[4], .42))
    return im


# ---------------------------------------------------------------- la mer
ONDE = {}                         # x, y : le decalage lateral, le decalage en hauteur, la pente vers nous, X, z
REMOUS = []                       # X, Z, force : ce qui sort de l'eau y fait des ronds


def vague(X, z):
    h = .30 * (bruit(X * .9 + 7, z * 1.5 + X * .16, 1) - .5) + .07 * (bruit(X * 2.2 + 1, z * 4.4 - X * .3, 1) - .5)
    for a, b, f in REMOUS:
        d = math.hypot(X - a, z - b)
        if d < 1.3:
            h += f * math.sin(d * 26 - 1) * math.exp(-d * 3.6) * .05
    return h


def houle(lignes):
    out = {}
    for y in lignes:
        z = -OEIL / rayon(0, y)[1]
        for x in range(W):
            X = rayon(x, y)[0] * z
            if z < 11:
                e = .012 * z
                h = vague(X, z)
                sz, sx = (vague(X, z + e) - h) / e, (vague(X + e, z) - h) / e
                sz = max(-1.6, min(1.6, sz))
            else:                                    # au loin, les vagues sont plus fines qu'un pixel : des traits couches
                sz, sx = 0, 0
            q = lisse(13, 7, z)
            loin = 1.3 * (bruit(x / 26 + 5, y * .61, 2) - .5)
            sz, sx = sz * q + loin * (1 - q), sx * q + loin * .5 * (1 - q)
            out[x, y] = (sx * 5 * min(1, 6 / z), sz * (2 + (y - 60) * .15), .5 + .32 * sz, X, z)
    return out


def eau(x, y, pied):
    """Le pixel que rend l'eau en (x, y), pour un objet dont le pied est a la hauteur pied."""
    dx, dy = ONDE[x, y][:2]
    k = min(1, (y - pied) / 26)
    return round(x + dx * k), round(2 * pied - y + dy * k * .55)


def ronde(X, z):
    """Les grands ronds qui partent des pieds du heros et courent sur toute la mer : de -1 a 1, plus faibles au loin."""
    r = math.hypot(X, z - ZH) + .05 * (bruit(X * 1.3 + 2, z * 1.3, 2) - .5)
    return math.sin(r * 14.5 - .6) * math.exp(-r * .62) * lisse(9, 4, z)


def clarte_mer(x, y):
    dx, dy, p, X, z = ONDE[x, y]
    o = ronde(X, z)
    e = max(0, y - 60 + dy + 16 * o)
    v = .10 + .98 * max(0, cieux(x + dx * 2, e)) + (.10 if o > .22 else -.07 if o < -.26 else 0)
    v += .20 * (p - .5)                              # la face des vagues tournee vers nous montre le noir du fond
    v -= .24 * lisse(1.95, 1.25, z + .25 * (bruit(X * 1.6 + 4, z * 1.4, 3) - .5))      # sous les cartes, on voit le fond
    return max(.03, min(.66, v))


def mer():
    im = calque()
    px = im.load()
    for x, y in ONDE:
        put(px, x, y, ton(MER, clarte_mer(x, y)))
    for x in range(W):                               # le trait de l'horizon
        put(px, x, 60, MER[6 if bruit(x / 23, 3, 2) > .42 else 5])
    r = random.Random(31)
    for _ in range(330 if ETOILE else 0):                             # les etoiles dans l'eau, plus serrees dans la voie
        x, e, q = r.randrange(W), r.random() ** 1.25 * 235, r.random()
        y = round(60 + e)
        if y < 63 or cieux(x, e) < .30 and q < .62:
            continue
        for k in range(1 if y < 130 else 2):
            put(px, x + (k and q > .5), y + k, MER[9 if q > .93 else 8 if q > .55 else 7])
    return im


def refleter(im, x0, x1, pied, bas, fondu=.45, teinte=3, force=1.0, coupe=0.0):
    """Ajoute a un objet son image dans l'eau, sous son pied : assombrie, coupee par les vagues, jamais sur un objet pose."""
    px, src, pris = im.load(), im.copy().load(), COUVERT.load()
    for y in range(max(61, math.ceil(pied)), min(H, round(bas))):
        t = (y - pied) / max(1, bas - pied)
        for x in range(max(0, round(x0)), min(W, round(x1) + 1)):
            if px[x, y][3] or pris[x, y][3]:
                continue
            i, j = eau(x, y, pied)
            if not (0 <= i < W and 0 <= j < H and j <= pied) or not src[i, j][3]:
                continue
            trou = bruit(x / 19 + 3, y * .47 + pied, 2)              # des lames d'eau couchees coupent l'image, de plus en plus
            if trou > .93 - coupe - .42 * t ** 1.3 * force:
                continue
            put(px, x, y, mele(src[i, j][:3], MER[teinte], fondu + .14 * math.floor(3 * t)))


def collier(im, X, Z, r, g):
    """L'eau autour d'un objet : deux ronds brises, plus clairs du cote des lumieres."""
    px, pris = im.load(), COUVERT.load()
    x0, y0 = ecran(X, 0, Z)
    p = F / Z
    for k, (q, c) in enumerate(((1.18, 7), (1.62, 6), (2.2, 5))):
        a, b = r * q * p, max(1.2, r * q * p * OEIL / Z)
        n = round(a * 7)
        for i in range(n):
            t = i / n * 6.283
            if bruit(t * 1.7 + g, k * 3 + g, 2) < .40 + .07 * k:
                continue
            x, y = round(x0 + a * math.cos(t)), round(y0 + b * math.sin(t))
            if 0 <= x < W and 61 < y < H and not px[x, y][3] and not pris[x, y][3]:
                put(px, x, y, MER[c])


# ---------------------------------------------------------------- l'oeil
def oeil(regard=0, pupille=1.0, ouvert=1.0):
    """L'oeil a demi leve : une paupiere lourde et plissee, un globe veine, un iris clair. L'eau fait l'autre moitie.
    regard : l'iris se deplace d'autant de pixels ; pupille : la largeur de la fente ; ouvert : 0, la paupiere est close."""
    im = calque()
    px = im.load()
    cx, L, hp, ho = IRIS
    ix, ri = cx + 9 + regard, 32
    plat = 1 / math.sqrt(max(.2, 1 - ((ix - cx) / (L * 1.05)) ** 2)) if regard else 1      # un iris de cote se voit en biais
    for y in range(6, 61):
        for x in range(cx - L - 16, cx + L + 17):
            u, h = (x + .5 - cx) / L, 60.5 - y
            a = abs(u)
            pau = hp * max(0, 1 - (a / 1.13) ** 2.1) + 1.6 * (bruit(u * 9, 2, 2) - .5)
            ouv = ho * max(0, 1 - a ** 2.0) ** .86 * ouvert
            if h > pau:
                continue
            if h > ouv:                              # la paupiere : des plis qui suivent l'oeil, un bord mouille
                q = (h - ouv) / max(1, pau - ouv)
                pli = q * 3.1 + .55 * (bruit(u * 5 + 2, q * 2, 2) - .5)
                f = pli % 1
                v = .30 + .20 * q + .20 * f - (.20 if f < .20 else 0) + .16 * (bruit(u * 16, q * 5, 2) - .5)
                v += .10 * max(0, u)
                if h - ouv < 1.5:
                    v = .80 - .30 * a
                elif h - ouv < 3.2:
                    v = .16
                if pau - h < 1.3:
                    v = .84 if u > -.1 else .66
                put(px, x, y, ton(CHAIR, v))
                continue
            X = (x + .5 - ix) * plat
            d = math.hypot(X, h)
            ombre = lisse(0, 9, ouv - h)             # l'ombre de la paupiere sur le globe
            if d < ri:
                t = math.atan2(h, X)
                fil = bruit(t * 15 + 3, d / 15, 2) - .5
                fente = abs(X) < (5.6 * max(0, 1 - (h / 32) ** 1.7) + .3) * pupille
                if fente:
                    put(px, x, y, ASTRE[0])
                    continue
                q = d / ri
                v = .97 - .50 * q ** 1.6 + .70 * fil - (.42 if q > .92 else 0) + (.16 if .30 < q < .42 else 0)
                v = v * (.50 + .50 * ombre)
                put(px, x, y, ton(IRIS_, max(.04, v)))
                continue
            rond = 1 - .62 * a ** 2.2
            v = .20 + .66 * rond * (.30 + .70 * ombre) - .13 * lisse(ri + 9, ri, d) + .10 * (bruit(u * 9, h / 9, 2) - .5)
            n = abs(bruit(a * 6 + (7 if u > 0 else 21) + .8 * bruit(u * 8, h / 6, 2), h / 7, 2) - .5)
            if n < .022 + .03 * a and d > ri + 5 + 9 * bruit(u * 11, h / 5, 1):              # les veines, vers les coins
                v -= .24
            put(px, x, y, ton(BLANC, v))
    for i, j, c in ((13, 25, 5), (14, 25, 5), (15, 25, 5), (12, 24, 5), (13, 24, 5), (14, 24, 5), (12, 23, 5), (13, 23, 5), (-15, 10, 4), (-14, 9, 4)):
        if j < ho * ouvert * max(0, 1 - ((ix + i - cx) / L) ** 2) ** .86 - 1:
            put(px, ix + i, 60 - j, IRIS_[c])               # deux eclats
    refleter(im, cx - L - 20, cx + L + 20, 60.5, 60 + hp * 1.10, .56, 2, 1.0, .17)
    return im


# ---------------------------------------------------------------- les tentacules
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


def tentacule(P, e0, g, sens, pres=1.0, force=1.0):
    """Un tentacule : son axe en pixels, du pied a la pointe ; e0, son rayon au pied ; sens : le cote des ventouses.
    Chaque pixel cherche le point de l'axe le plus proche : le bras se modele en rond, et passe devant lui-meme."""
    im = calque()
    px = im.load()
    A = courbe(P)
    n = len(A)
    long_ = [0]
    for a, b in zip(A, A[1:]):
        long_.append(long_[-1] + math.dist(a, b))
    R = [max(.9, e0 * (1 - s / long_[-1]) ** .78) for s in long_]
    ty = [math.atan2(A[min(n - 1, i + 1)][1] - A[max(0, i - 1)][1], A[min(n - 1, i + 1)][0] - A[max(0, i - 1)][0]) for i in range(n)]
    pied = P[0][1]
    x0, x1 = min(a[0] for a in A) - e0 - 2, max(a[0] for a in A) + e0 + 2
    y0 = min(a[1] for a in A) - e0 - 2
    def lire(x, y):
        mieux = None
        for i in range(n):
            dx, dy = x - A[i][0], y - A[i][1]
            if abs(dx) > R[i] or abs(dy) > R[i]:
                continue
            q = math.hypot(dx, dy) / R[i]
            if q <= 1 and (mieux is None or q < mieux[0] - (.25 if i - mieux[1] < -8 else 0) or i - mieux[1] > 14):
                mieux = (q, i)
        return mieux
    for y in range(max(0, round(y0)), min(H, round(pied + e0 * .30) + 1)):
        for x in range(max(0, round(x0)), min(W, round(x1) + 1)):
            m = lire(x + .5, y + .5)
            if not m:
                continue
            i, r = m[1], R[m[1]]
            if y > pied + e0 * .26 * math.sqrt(max(0, 1 - ((x + .5 - P[0][0]) / (e0 * 1.05)) ** 2)):
                continue
            t = ty[i]
            dx, dy = (x + .5 - A[i][0]) / r, (y + .5 - A[i][1]) / r
            u = (-dx * math.sin(t) + dy * math.cos(t)) * sens                        # en travers, les ventouses vers +1
            s = long_[i] + (dx * math.cos(t) + dy * math.sin(t)) * r
            nz = math.sqrt(max(0, 1 - dx * dx - dy * dy))
            v = .30 + .30 * max(0, -.62 * dy - .30 * abs(dx) * 0 + .42 * nz) - .16 * max(0, dy)
            v += .22 * (bruit(s / 7 + g, u * 2.2 + g, 3) - .5) * min(1, r / 5)
            tache = bruit(s / 11 + g * 3, u * 1.5 + 9, 2)
            if u < .15 and tache > .62 and r > 5:
                v += .10
            if u < -.05 and r > 6 and (s / (r * .62 + 2)) % 1 < .14:                 # les plis du dos
                v -= .09
            ram = CHAIR
            if u > .22 and r > 2.2:                  # le dessous, plus clair, et ses ventouses
                v = .50 + .12 * nz - .10 * (u > .9)
                pas = r * .92 + 1.4
                c, k = (s / pas) % 1 - .5, math.floor(s / pas)
                d = math.hypot(c * pas, (u - .60) * r * 1.15) / (r * .40 + .35)
                if d < 1:
                    ram, v = VENTOUSE, (.92 if d > .60 else .30 - .2 * (dy < 0)) if r > 5 else (.80 if d > .45 else .35)
            gauche, haut = dx, -dy
            bord = (1 - m[0]) * r
            if bord < 1.15 and r > 1.6:              # le lisere : l'oeil a gauche, la galaxie ailleurs
                lum = haut * .75 + abs(dx) * .45
                if lum > .30:
                    ram, v = CHAIR, .72 + .24 * lum
                else:
                    ram, v = CHAIR, .10
            elif r <= 1.6:
                ram, v = CHAIR, .62
            put(px, x, y, ton(ram, v * (1 if pres >= 1 else pres)))
    if pied > 60:
        refleter(im, x0 - 6, x1 + 6, pied + e0 * .10, min(H, pied + (pied - y0) * 1.05), .50, 3, force)
        Z = F * OEIL / (pied - 60)
        collier(im, (P[0][0] - W / 2) * Z / F, Z, e0 * Z / F, g)
    return im


# le pied, puis les points de l'axe ; le rayon au pied, la graine, le cote des ventouses
TENTACULES = (
    ("Tentacule de droite", ((593, 126), (607, 92), (598, 52), (566, 27), (537, 36), (534, 58), (551, 67), (561, 55)), 18, 9, -1),
    ("Tentacule de gauche", ((22, 98), (13, 66), (26, 32), (52, 20), (67, 33), (59, 47), (49, 41)), 11, 7, 1),
    ("Tentacule du fond", ((377, 70), (370, 54), (377, 39), (388, 38), (391, 46), (385, 49)), 4.0, 5, 1),
    ("Tentacule du large", ((318, 65), (322, 56), (319, 49), (313, 50)), 1.9, 6, -1),
)


# ---------------------------------------------------------------- les steles
def _oeil(u, v):
    a = abs(u) / .42
    return a < 1 and (abs(abs(v) - .25 * (1 - a * a)) < .055 or math.hypot(u, v) < .10)


def _spirale(u, v):
    r, a = math.hypot(u, v), math.atan2(v, u) / 6.283
    return r < .36 and ((r / .145 - a) % 1) < .42


def _vagues(u, v):
    return abs(u) < .40 and any(abs(v - k - .07 * math.sin(u * 15)) < .055 for k in (-.22, .0, .22))


def _chevrons(u, v):
    return abs(u) < .38 and any(abs(v - k + abs(u) * .62) < .06 for k in (-.06, .26))


def _bras(u, v):
    return abs(v) < .34 and any(abs(u - k - .09 * math.sin(v * 9 + k * 6)) < .055 for k in (-.26, 0, .26))


def _lune(u, v):
    return math.hypot(u, v) < .32 and math.hypot(u - .15, v) > .27


SIGNES = (_oeil, _spirale, _vagues, _chevrons, _bras, _lune)


def stele(X, Z, large, haut, epais, angle, penche, g, cassure, eclat=1.0):
    """Une pierre levee, cassee en biais, penchee ; ses signes sont creuses et gardent un peu d'or."""
    im = calque()
    px = im.load()
    B = Boite(X, Z, large, epais, -.05, haut, angle, cassure)
    p = F / Z
    x0, y0 = ecran(X, 0, Z)
    xa, ya, xb, yb = B.cadre()
    marge = abs(penche) * haut * p + 3
    pas = large * 1.55                               # la hauteur d'un signe
    rangs = max(1, math.floor((haut * .92 - .10) / pas))
    def signe(u, v):
        k = math.floor((v - .09) / pas)
        if not 0 <= k < rangs:
            return False
        return SIGNES[(k * 5 + g) % 6](u / large * .62, ((v - .09) / pas - k - .5) * 1.0)
    def vue(x, y):
        dx, dy = rayon(x - penche * (y0 - y), y)
        t = B.touche(dx, dy)
        if t and t[4] == "devant" and t[2] * (1 if X > 0 else -1) > large * (1 - .14 * bruit(t[3] * 14, g, 2) ** 2) or t and t[3] < 0 and t[4] in ("devant", "cote"):
            return None
        return t
    for y in range(max(0, round(ya)), min(H, round(yb) + 2)):
        for x in range(max(0, round(xa - marge)), min(W, round(xb + marge) + 1)):
            t = vue(x, y)
            if not t:
                continue
            z, n, u, v, face = t
            grain = bruit(u * 13 + g, v * 13, 3) - .5
            if face == "devant":
                c = .40 + .30 * grain + .10 * (v / haut) - .22 * lisse(.055, .02, v + .03 * grain)
                f = abs(bruit(u * 3.4 + g * 2, v * 3.4, 3) - .5)
                if f < .013 and p > 90:
                    c -= .18                         # une fissure
                if bruit(u * 30, v * 30 + g, 1) > .90 and p > 100:
                    c -= .10
                if signe(u, v):
                    use = bruit(u * 9 + g * 5, v * 9, 2)
                    if use < .30:                    # le signe s'est efface par endroits
                        put(px, x, y, PIERRE[1])
                    else:
                        put(px, x, y, OR[max(1, min(4, round((2.4 + 2.6 * use) * eclat)))])
                    continue
                if signe(u, v + 1.1 / p) :
                    c = .14                          # l'ombre dans le haut du creux
                elif signe(u, v - 1.1 / p):
                    c += .20                         # et son bord du bas, eclaire
            elif face == "cote":
                c = .22 + .24 * grain + (.10 if n[0] < 0 else .14)
            else:
                c = .62 + .24 * grain
            if vue(x, y - 1) is None:
                c = .92                              # l'arete du haut prend le ciel
            elif vue(x - 1, y) is None or vue(x + 1, y) is None:
                c = .74 if (vue(x + 1, y) is None) == (X < 0) else .56
            if v < .018 + .022 * bruit(u * 24, g, 2):
                c = min(c, .16)                      # la ligne mouillee
            put(px, x, y, ton(PIERRE, max(.03, c)))
    refleter(im, xa - marge - 4, xb + marge + 4, y0 + .5, y0 + haut * p * 1.02, .55, 3)
    collier(im, X, Z, large * 1.12, g)
    return im


# X, Z, demi-largeur, hauteur, demi-epaisseur, angle, inclinaison, graine, cassure (nx, ny, d), l'eclat de l'or
STELES = (
    ("Stèle 1", -1.37, 2.62, .115, .66, .055, .34, -.05, 1, (.45, 1, .62), 1.0),
    ("Stèle 2", -2.12, 4.75, .150, .84, .070, .26, .07, 4, (-.55, 1, .80), .92),
    ("Stèle 3", -3.10, 8.60, .170, .62, .085, .20, -.12, 2, (.8, 1, .55), .80),
    ("Stèle 4", 1.80, 3.32, .135, .52, .065, -.32, .09, 3, (-.60, 1, .47), 1.0),
    ("Stèle 5", 2.26, 6.90, .160, .92, .075, -.24, -.05, 0, (.5, 1, .88), .85),
    ("Stèle 6", 3.95, 13.6, .200, 1.0, .100, -.20, .06, 5, (-.4, 1, .92), .75),
)


# ---------------------------------------------------------------- les pierres qui ne tombent plus
def ile(x, y, l, h, g):
    im = calque()
    px = im.load()
    for xx in range(round(x - l), round(x + l) + 1):
        u = (xx - x) / l
        bas = h * max(0, 1 - abs(u) ** 1.6) * (.45 + .95 * bruit(xx / 4.2, g, 2))
        haut = 2.6 * bruit(xx / 6, g + 3, 2) * (1 - u * u)
        for yy in range(round(y - haut), round(y + bas) + 1):
            q = (yy - y) / h
            face = bruit((xx + (yy - y) * .5) / 5 + g, 3, 1)
            put(px, xx, yy, ton(PIERRE, .86 if yy - y + haut < 1 else .42 + .30 * (face - .5) - .24 * q + .10 * u))
    refleter(im, x - l - 8, x + l + 8, 60.5, 122 - y + 6, .55, 3)
    return im


ILES = ((338, 27, 17, 14, 3), (366, 43, 7, 8, 5), (310, 40, 9, 9, 8))

COUVERT = None
ETOILE = False                    # les etoiles et la galaxie, au ciel et dans l'eau


def scene():
    """Les calques, du fond vers l'avant."""
    global COUVERT
    COUVERT = calque()
    ONDE.clear()
    REMOUS[:] = [(s[1], s[2], 1.0) for s in STELES if s[2] < 5]
    for _, P, e, *_ in TENTACULES[:2]:
        Z = F * OEIL / (P[0][1] - 60)
        REMOUS.append(((P[0][0] - W / 2) * Z / F, Z, 1.3))
    for nom, X, Z, l, *_ in STELES:
        x, y = ecran(X, 0, Z)
        if not cam.libre(x - l * F / Z, x + l * F / Z, y):
            raise SystemExit(f"{nom} empiete sur la place des ennemis ou du heros")
    for nom, P, e, *_ in TENTACULES:
        if not cam.libre(P[0][0] - e, P[0][0] + e, P[0][1]):
            raise SystemExit(f"{nom} empiete sur la place des ennemis ou du heros")
    with ProcessPoolExecutor(6, initializer=_remous, initargs=(REMOUS,)) as bassin:
        for f in [bassin.submit(houle, range(61 + k, H, 6)) for k in range(6)]:
            ONDE.update(f.result())
    objets = [("Galaxie", 99, galaxie)] * ETOILE + [("Œil", 90, oeil)]
    objets += [(f"Pierre suspendue {k + 1}", 60 + k, lambda i=i: ile(*i)) for k, i in enumerate(ILES)]
    objets += [(t[0], F * OEIL / (t[1][0][1] - 60), lambda t=t: tentacule(*t[1:])) for t in TENTACULES]
    objets += [(s[0], s[2], lambda s=s: stele(*s[1:])) for s in STELES]
    calques = [("Ciel", ciel()), ("Mer", mer())]
    for nom, _, f in sorted(objets, key=lambda o: -o[1]):
        im = f()
        if nom != "Galaxie":
            COUVERT.alpha_composite(im)
        calques.append((nom, im))
    return calques


def _remous(r):
    REMOUS[:] = r


def plat(calques):
    out = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    for _, im in calques:
        out.alpha_composite(im)
    return out.convert("RGB")


def ecrire(calques, image, sortie):
    """Le .aseprite, un calque par objet, relu et compare au rendu."""
    check_independent(calques, {"Ciel", "Mer"})
    nom = "decor_autre_cote"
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
    ap.add_argument("--theme", choices=list(THEMES), default="noir", help="noir : tout en noir et blanc, le decor retenu")
    ap.add_argument("--aseprite", help="ecrit aussi le .aseprite, un calque par objet")
    ap.add_argument("--etoiles", action="store_true", help="ajoute les etoiles et la galaxie, ecartees")
    a = ap.parse_args()
    ETOILE = a.etoiles
    globals().update(THEMES[a.theme])
    C = scene()
    image = plat(C)
    image.save(a.sortie)
    print(f"{a.sortie} : {len(C)} calques, {len(image.getcolors(W * H))} couleurs")
    if a.aseprite:
        ecrire(C, image, a.aseprite)
