"""Le decor de combat du Donjon, la salle des piliers, dessine entierement par le code : 640 x 360, un calque par objet.

    python decor_piliers.py <decor.png> [--aseprite <decor.aseprite>]

Une salle sans fin, creusee sous la montagne : ni mur ni voute, des rangees de piliers jusqu'au noir. Une faille en feu
la traverse derriere l'arc, une autre plus loin. La camera est celle du gabarit (decor_gabarit.py), les volumes et les
feux viennent de decor_interieur.py, les couleurs et le bruit de decor_matiere.py.

Les ombres : pour chaque point du sol, on note quels feux chaque objet lui cache. Un objet peint son ombre dans son
propre calque, en tenant compte des objets deja poses sous lui : l'ecran est exact, et masquer l'objet retire son ombre.

Les mesures sont en rayons de l'arc : X lateral, Y la hauteur, Z la profondeur.
"""
import argparse
import math
import os
from concurrent.futures import ProcessPoolExecutor

from PIL import Image, ImageDraw

from aseprite_io import build, check_independent, work, write_manifest
from decor_interieur import F, OEIL, Boite, Feu, appareil, ecran, rayon, recu
from decor_matiere import H, W, bruit, calque, cam, case, put, ramp, rocher, ton

ROC = ramp("090b13 10131d 191c28 252634 383240 553c40 7d4a3e ab613c d6894a f2bd72 fde6a8")
BRAISE = ramp("3a1a22 6e2622 b03a20 e0662a f79c3c fdd070 fff2b8")
BOIS = ramp("120d12 21161a 352220 4e3227 6d4830 906440 b98a54 e0b878")
FER = ramp("0c0d14 171a22 262a33 3a3e46 585a5e 85807a c0ac90 f0d8a8")
FEU = ramp("8c2f1c c8501e ec8428 f8b844 fde48a fff8d8")

TRAVEE = 1.42                     # l'ecart entre deux files de piliers
R = 0.20                          # le demi-cote d'un pilier
PRES = (3.55, 5.10)               # les rangees de ce cote de la faille : un calque par pilier
LOIN = (10.0, 11.6, 13.3, 15.1, 18.9, 20.6, 22.4, 24.3, 26.3, 32.0, 34.5, 37.0, 40.0, 43.0, 46.0, 53.0, 57.0, 61.0, 66.0)
FAILLES = ((7.35, 8.95), (16.4, 17.8), (28.4, 30.4), (48.5, 51.0))
FIN = 72.0                        # au-dela, le noir

# les feux : la faille, en trois points, et les deux lanternes des piliers de devant
BRASIERS = [Feu(0, .30, 8.1, 1.20, 3.1), Feu(-3.6, .30, 7.9, .92, 2.8), Feu(3.6, .30, 8.1, .92, 2.8)]
LANTERNES = [Feu(s * (TRAVEE - .06), .60, 2.70, .86, .58) for s in (-1, 1)]
FEUX = BRASIERS + LANTERNES


def levre(X, n=0):
    """Les deux bords d'une faille, ebreches dalle par dalle."""
    a, b = FAILLES[n]
    k = 1 + n
    cran = .22 * k * (case(math.floor(X / (.30 * k)), 3 + n) - .5)
    return a + .75 * k * (bruit(X * .8 / k, 1 + n * 5, 3) - .5) + cran, b + .8 * k * (bruit(X * .7 / k, 8 + n * 5, 3) - .5) - cran


# ---------------------------------------------------------------- les piliers
def pilier(X, Z):
    return [Boite(X, Z, R * 1.42, R * 1.42, 0, .09), Boite(X, Z, R * 1.24, R * 1.24, .09, .17), Boite(X, Z, R, R, .17, 9)]


def pierre(g, r=R, sens=1):
    """La matiere d'un pilier, en relief : des blocs, un panneau en creux, une frise gravee, des aretes abattues, des
    fissures et des eclats. sens : le cote d'ou vient la lumiere (1, la droite)."""
    def relief(u, v, p):
        a = abs(u) / r
        if v < .17:                                    # le socle, a deux marches
            return -.09 if bruit(u * 24 + g, v * 24, 2) > .70 else 0
        usure = bruit(v * 13 + g, u * 9, 2)
        if a > .90 - .22 * max(0, usure - .62):
            return -.10 if usure > .66 else -.03
        h = 0
        y = min((v - .60, v - 1.24), key=abs)
        if abs(y) < .105:
            if abs(y) > .086:
                h = .04
            else:
                t = abs((u / r * 1.5 + .5) % 1 - .5) * 2           # 0 a la pointe, 1 au creux
                bord = .072 * (1 - t)
                h = -.10 if abs(abs(y) - bord) < .0085 else 0
                if abs(y) < bord - .026:
                    h = -.08
                if abs(y) < bord - .044:
                    h = .02
        elif a < .72 and v > .23:
            h = -.09 if a > .56 or not (.275 < v < .445 or .755 < v < 1.08) else -.01
        rang = math.floor(v / .34)
        pos = u / .46 + case(rang, g + 7) * 3
        f = min(pos % 1, 1 - pos % 1) * .46 * p
        if (v % .34) * p < 1 or f < .6:
            h = -.13
        elif min((v % .34) * p, f) < 5 and bruit(u * 30 + g, v * 30, 2) > .68:
            h -= .09
        if abs(bruit(u * 8 + g, v * 2.2 + g, 3) - .5) < 1.1 / p and bruit(u * 2 + g, v * 2 + 40, 2) > .54:
            h = -.14
        return h

    def m(face, u, v, z):
        p = F / z
        if p < 80 or face == "cote":                   # au loin et de biais, le detail se perd
            return ROC, lointaine(face, u, v, min(p, 44) if face == "cote" else p, g, r)
        if face == "dessus":
            return ROC, .12 + .12 * (bruit(u * 20 + g, v * 20, 2) - .5)
        rang = math.floor(v / .34)
        k = math.floor(u / .46 + case(rang, g + 7) * 3)
        h = relief(u, v, p)
        dv = h - relief(u, v + 1 / p, p)
        du = h - relief(u + sens / p, v, p)
        w = .12 * (case(k, rang + g) - .5) + .26 * (bruit(u * 9 + g, v * 9, 3) - .5) + .6 * h
        if v < .17 and (v > .17 - 1.2 / p or .09 - 1.2 / p < v < .09):
            w += .10
        return ROC, w + max(-.09, min(.12, .8 * dv + .8 * du))
    return m


def lointaine(face, u, v, p, g, r):
    if face == "dessus":
        return .12
    a = abs(u) / r
    w = appareil(u, v, .34, 1.3, g, p, p) * .75
    if v < .17:
        return w + (.10 if v > .17 - 1.2 / p or .09 - 1.2 / p < v < .09 else 0)
    if a > .84:
        return w + (.10 if a > .92 else -.08)
    y = min((v - .60, v - 1.24), key=abs)
    if abs(y) < .105:
        c = abs((u / r * 1.5 + .5) % 1 - .5) * .22
        return w - .15 if abs(y) > .088 else w + .06 - (.15 if p > 45 and min(abs(y + .055 - c), abs(y - .055 + c)) < .013 else 0)
    return w - (.11 if .30 < a < .30 + 1.4 / p / r and v > .22 else 0)


# ---------------------------------------------------------------- le fond et le sol
def noir():
    """Le bout de la salle, qu'on ne voit pas : du noir, et la lueur d'autres failles."""
    im = calque()
    px = im.load()
    for y in range(math.ceil(cam.y(FIN)) + 2):
        for x in range(W):
            q = math.hypot((x - W / 2) / 60, (y - 64) / 24)
            put(px, x, y, ton(ROC, .01 + .46 * max(0, 1 - q) ** 1.5))
    return im


def braise_en(X, dy, b):
    """La paroi du fond d'une faille, vue par-dessus son bord : de la roche en dents, puis le feu, plus clair en bas."""
    Y = -(OEIL + dy * b)
    if b > 9.5:
        return ton(BRAISE, .42 + Y / OEIL * 1.2 + .5 * (bruit(X * 2, Y * 9, 2) - .5))
    dent = .012 + .07 * bruit(X * 7, 3, 2) ** 2 + .03 * case(math.floor(X * 9), 2)
    if Y < dent:
        return ton(ROC, .16 + .30 * (Y / dent) ** 2 + .18 * (bruit(X * 14, Y * 30, 2) - .5))
    veine = abs(bruit(X * 5, Y * 9, 3) - .5)
    return ton(BRAISE, .34 + (Y - dent) / OEIL * 2.5 + .5 * (bruit(X * 3, Y * 14, 3) - .5) - (.25 if veine < .03 else 0))


def dallage(X, z, pas):
    """L'ecart de clarte du sol : un ton par dalle, des joints ebreches, de l'usure en plaques, des trous, des fissures.
    La lumiere vient du fond : le bord eloigne d'une dalle s'eclaire."""
    X += .012 * (bruit(X * 9, z * 9, 2) - .5)
    dl, dz = .56, .46
    rang = math.floor(z / dz)
    pos = X / dl + .5 * (rang & 1) + .16 * (case(rang, 5) - .5)
    k = math.floor(pos)
    par = F * OEIL / z / z                             # les pixels par unite de profondeur
    ex, ez = min(pos % 1, 1 - pos % 1) * dl, (rang + 1) * dz - z
    coin = ex + min(ez, dz - ez)
    if ez * par < 1 or ex * pas < .7:
        return -.15
    if coin < .10 * case(k * 2 + (pos % 1 > .5), rang + 20) - .03:
        return -.12 + .16 * (bruit(X * 40, z * 30, 2) - .5)
    w = .15 * (case(k, rang) - .5)
    if ez * par < 2 or bruit(X * 26, rang, 2) > .62 and ez * par < 3:
        w += .09
    use = bruit(X * 5 + k * 3, z * 3.6, 3)
    w += -.08 if use < .36 else .07 if use > .63 else 0
    w += .10 * (bruit(X * 26 + k, z * 11, 2) - .5)
    trou = bruit(X * 34, z * 22, 1)
    if trou > .87:
        w += -.10 if bruit(X * 34, (z + 1 / par) * 22, 1) > .87 else -.16
    elif bruit(X * 34, (z + 1 / par) * 22, 1) > .87:
        w += .08
    f, g = (abs(bruit(X * 1.2 + 50, (z + d) * 1.1 + 7, 4) - .5) for d in (0, 1 / par))
    if f < .0030 * z:
        return w - .16
    return w + (.09 if g < .0030 * z else 0)


def filet(X):
    """La bande gravee qui borde l'allee du milieu."""
    a = abs(abs(X) - .98)
    return a < .055


def ECLAT(i, P):
    return FEUX[i].eclat(P, (0, 1, 0), (), .55 if i < 3 else .30)


TOUS = tuple(range(len(FEUX)))
Y0 = math.ceil(cam.y(FIN))


def terrain(lignes):
    """Le sol, mesure une fois : pour chaque pixel, son point, ce que chaque feu y envoie, sa matiere, et sa couleur
    quand aucun feu n'y change rien (le dedans d'une faille)."""
    for y in lignes:
        dy = rayon(0, y)[1]
        z = -OEIL / dy
        pas = cam.px(1, z)
        for x in range(W):
            X = rayon(x, y)[0] * z
            bords = [levre(X, n) for n, (a, b) in enumerate(FAILLES) if a - 2 - 2 * n < z < b + 2 + 2 * n]
            dedans = next((b for a, b in bords if a < z < b), None)
            if dedans:
                yield (x, y), (None, None, braise_en(X, dy, dedans), 0, 0)
                continue
            P = (X, 0, z)
            w = dallage(X, z, pas)
            if filet(X):
                t = (z / .30) % 1
                w = -.10 + (.11 if abs((abs(X) - .98) / .055) < abs(t - .5) * 2 else 0) + .3 * w
            fond = max(.02, .18 - .011 * max(0, z - 5))
            if z > 9:
                fond += .34 / (1 + (min(abs(z - (a + b) / 2) / (1 + .5 * n) for n, (a, b) in enumerate(FAILLES) if n) / 1.4) ** 2)
                w *= max(.2, 1 - (z - 9) / 25)
            e = min([(a - z) * pas * OEIL / z for a, _ in bords if a > z] + [99])
            yield (x, y), (P, [ECLAT(i, P) for i in TOUS], w, fond, .95 if e < 1.2 else 0)


SOL = {}                          # rempli par scene()


def sol_en(x, y, caches=()):
    """La couleur du sol au pixel (x, y), sans les feux caches."""
    P, eclats, w, fond, bord = SOL[x, y]
    if P is None:
        return w
    L = sum(e for i, e in enumerate(eclats) if i not in caches)
    return ton(ROC, max(bord, min(.74, fond + L) + w * (.6 + min(1, L))))


def sol():
    im = calque()
    px = im.load()
    for y in range(Y0, H):
        for x in range(W):
            put(px, x, y, sol_en(x, y))
    return im


CACHE = {}                        # pour chaque point du sol, les feux deja caches par les objets poses


def ombre(im, volumes):
    """L'ombre d'un objet, dans son calque."""
    px = im.load()
    X0, Z0, r0 = volumes[0].X, volumes[0].Z, max(math.hypot(v.X - volumes[0].X, v.Z - volumes[0].Z) + math.hypot(v.a, v.b) for v in volumes)
    for y in range(math.floor(cam.y(FAILLES[0][0])) - 3, H):
        for x in range(W):
            P, eclats = SOL[x, y][:2]
            if P is None:
                continue
            avant = CACHE.get((x, y), ())
            pris = ()
            for i, e in enumerate(eclats):
                if e < .004 or i in avant:
                    continue
                L = FEUX[i].P
                vx, vz = L[0] - P[0], L[2] - P[2]
                t = max(0, min(1, ((X0 - P[0]) * vx + (Z0 - P[2]) * vz) / (vx * vx + vz * vz)))
                if (P[0] + vx * t - X0) ** 2 + (P[2] + vz * t - Z0) ** 2 < r0 * r0 and any(v.coupe(P, L) for v in volumes):
                    pris += (i,)
            if pris:
                CACHE[x, y] = avant + pris
                put(px, x, y, sol_en(x, y, CACHE[x, y]))


def peindre(im, objet, matiere, feux, obstacles=(), ambiance=.12, doux=.05):
    """Un volume, eclaire par ses feux ; les obstacles lui font de l'ombre."""
    px = im.load()
    x0, y0, x1, y1 = objet.cadre()
    for y in range(max(0, math.floor(y0)), min(H, math.ceil(y1) + 1)):
        for x in range(max(0, math.floor(x0)), min(W, math.ceil(x1) + 1)):
            dx, dy = rayon(x, y)
            t = objet.touche(dx, dy)
            if not t:
                continue
            z, N, u, v, face = t
            m = matiere(face, u, v, z)
            if m:
                L = recu((dx * z, OEIL + dy * z, z), N, feux, obstacles, doux)
                put(px, x, y, ton(m[0], ambiance + m[1] * (.55 + min(1, L)) + L))


# les files : la premiere est a une travee du milieu, pour laisser une allee large
def positions(z):
    n = math.ceil((W / 2 / F * z + R * 1.5) / TRAVEE)
    return [s * k * TRAVEE for k in range(1, n + 1) for s in (-1, 1)]


def lointains(profondeurs):
    """Les rangees d'au-dela de la faille. Chacune est eclairee au pied par la faille qu'elle regarde ; son haut se perd."""
    im = calque()
    for Z in profondeurs:
        n = max(k for k, (a, _) in enumerate(FAILLES) if a < Z)
        b = FAILLES[n][1]
        for X in positions(Z)[:16 if Z < 27 else 10]:
            feu = [Feu(X * .85, -.10, b - .6, .78 - .10 * n, 1.7 + .9 * n)]
            for v in pilier(X, Z):
                peindre(im, v, pierre(round(X * 7 + Z)), feu, (), max(.04, .10 - .012 * n), .0)
    return im


# ---------------------------------------------------------------- les objets
# Un objet se peint a part, sans son ombre : scene() les peint a plusieurs, puis pose les ombres dans l'ordre.
# le troncon tombe, casse en biais a son bout droit
BLOC = Boite(-1.55, 2.88, .34, .17, 0, .30, .12, (.95, .31, .33))
WAGONNET = Boite(1.62, 2.86, .25, .17, .095, .32, .30)
ECHAFAUD = (-TRAVEE, PRES[1])
_X, _Z, _E = *ECHAFAUD, .36
PERCHES = [Boite(_X + a * _E, _Z + b * _E, .022, .022, 0, 2.2) for b in (1, -1) for a in (-1, 1)]
PLANCHES = [Boite(_X + d, _Z - _E + k * .075, _E + .10 + e, .034, h, h + .026)
            for h, dec in ((.47, 0), (.96, 3)) for k, d, e in ((1, .02, 0), (0, -.03, .03), (-1, .04, -.02)) for d in (d * (1 - dec / 2),)]
LISSES = [Boite(_X, _Z - _E - .03, _E + .06, .013, h, h + .026) for h in (.44, .72, .93, 1.22)]


def un_pilier(X, Z, autres):
    im = calque()
    froid = Feu(X * .5, .9, .4, .12, 4)
    for b in pilier(X, Z):
        peindre(im, b, pierre(round(X * 7 + Z * 3), sens=-1 if X > 0 else 1), FEUX + [froid], autres, .12, -.02)
    return im


LAMPE = """\
....#####....
....#o=o#....
.....#o#.....
......o......
.....o.o.....
.....o.o.....
......o......
....#####....
...##ooo##...
..#########..
..=ooooooo=..
...#bcdcb#...
...#cdedc#...
...#defed#...
...#dfffd#...
...#dfffd#...
...#defed#...
...#cdedc#...
..=ooooooo=..
..#########..
....#####...."""


def lanterne(s):
    """Une lanterne de mineur, pendue a un piton du pilier."""
    im = calque()
    px = im.load()
    x, y = (round(c) for c in ecran(s * (TRAVEE - .06), .78, 3.30))
    teinte = {"#": FER[1], "o": FER[3], "=": FER[5], **{c: FEU[k] for k, c in enumerate("abcdef")}}
    for j, ligne in enumerate(LAMPE.split("\n")):
        for i, c in enumerate(ligne):
            if c != ".":
                put(px, x + i - 6, y + j - 14, teinte[c])
    return im


def bois(g=0):
    """Du bois brut : le fil, des noeuds, des fentes."""
    def m(face, u, v, z):
        long, court = (v, u) if g else (u, v)
        fil = bruit(long * 4 + g, court * 90 + 5, 2)
        w = .34 * (fil - .5) + (.10 if face == "dessus" else 0)
        return BOIS, w - (.14 if bruit(long * 9 + g, court * 30, 1) > .86 else 0)
    return m


def echafaudage():
    """L'echafaudage laisse autour d'un pilier du deuxieme rang : perches liees, planches, etai et echelle."""
    im = calque()
    feux = FEUX + [Feu(_X, .7, 3.6, .22, 1.5)]
    d = ImageDraw.Draw(im)

    def corde(x, y):
        for k in range(-3, 4):
            d.line([(x - 3, y + k), (x + 3, y + k - 1)], fill=BOIS[6 if k % 2 else 3])

    for v in PERCHES[:2]:
        peindre(im, v, bois(3), feux, (), .12, .3)
    for v in PLANCHES + LISSES:
        peindre(im, v, bois(), feux, (), .15, .3)
    zf = _Z - _E - .04
    a, b = ecran(_X - _E, .50, zf), ecran(_X + _E, .92, zf)           # l'etai
    for k, c in enumerate((2, 4, 3, 1)):
        d.line([(a[0], a[1] + k), (b[0], b[1] + k)], fill=BOIS[c])
    for v in PERCHES[2:]:
        peindre(im, v, bois(3), feux, (), .17, .3)
    for X in (-_E, _E):
        for Y in (.455, .945):
            corde(*(round(c) for c in ecran(_X + X, Y, zf)))
    (xa, ya), (xb, yb) = ecran(_X + .02, 0, _Z - _E - .26), ecran(_X + .11, .56, _Z - _E - .13)
    n = 11                                                            # l'echelle
    for k in range(1, n):
        t = k / n
        x, y = round(xa + (xb - xa) * t), round(ya + (yb - ya) * t)
        d.line([(x, y + 1), (x + 12, y + 1)], fill=BOIS[2])
        d.line([(x, y), (x + 12, y)], fill=BOIS[5])
    for k in (0, 11):
        d.line([(xa + k, ya), (xb + k, yb)], fill=BOIS[3])
        d.line([(xa + k + 1, ya), (xb + k + 1, yb)], fill=BOIS[6])
    return im


def benne():
    """Une benne de minerai, pendue a sa chaine au-dessus de la faille : le feu la prend par-dessous."""
    im = calque()
    px = im.load()
    x0, y0 = (round(c) for c in ecran(.72, .36, 7.6))
    for y in range(0, y0 - 16):
        if y % 5 < 3:
            put(px, x0, y, FER[3 if y < 30 else 4])
        else:
            put(px, x0 - 1, y, FER[2])
            put(px, x0 + 1, y, FER[4])
    d = ImageDraw.Draw(im)
    d.line([(x0, y0 - 16), (x0 - 10, y0 - 7)], fill=FER[3])
    d.line([(x0, y0 - 16), (x0 + 10, y0 - 7)], fill=FER[5])
    for k in range(-8, 9):
        for j in range(round(3 + 2.5 * bruit(k / 3, 4, 2)) - abs(k) // 4):
            put(px, x0 + k, y0 - 8 - j, ROC[2 + (k * 7 + j * 3) % 3])
    for k in range(17):
        demi = 11 - k * .22
        for x in range(round(x0 - demi), round(x0 + demi) + 1):
            q = (x - x0) / demi
            v = .20 + .66 * (k / 16) ** 1.9 + .12 * (bruit(x / 3, k / 3, 2) - .5)
            if k in (0, 5, 12):                        # le bord et les cercles de fer
                v += .16
            elif k in (1, 6, 13) or (x - x0) % 5 == 2:
                v -= .10
            put(px, x, y0 - 7 + k, ton(ROC, v + (.12 if abs(q) > .88 else 0)))
    return im


def wagonnet():
    """Un wagonnet verse au bord de l'allee, encore plein."""
    im = calque()
    d = ImageDraw.Draw(im)

    def m(face, u, v, z):
        if face == "dessus":
            return BOIS, -.12
        demi = .21 if face == "devant" else .14
        cote = abs(abs(u) - demi)
        if v > .292 or v < .118 or cote < .016:
            bord = v > .314 or .118 > v > .112 or .010 < cote < .016 and .118 < v < .292
            clou = (u * 1 + .012) % .06 < .010 and (.299 < v < .309 or .100 < v < .108) or cote < .005 and (v + .01) % .045 < .010
            return FER, -.10 + (.20 if clou else .12 if bord else 0) + .14 * (bruit(u * 40, v * 40, 2) - .5)
        k = math.floor(v / .044)
        w = .12 * (case(k, 3) - .5) + .30 * (bruit(u * 7 + k, v * 130, 2) - .5)
        return BOIS, w - (.20 if v / .044 % 1 < .14 else 0) + (.10 if v / .044 % 1 > .86 else 0)
    peindre(im, WAGONNET, m, [Feu(1.2, .72, 2.3, .55, .9)] + BRASIERS, (), .15, .3)
    for X, Z in ((1.35, 2.88), (1.41, 2.69)):
        x, y = (round(c) for c in ecran(X, .075, Z))
        d.ellipse([x - 11, y - 13, x + 11, y + 13], fill=FER[2], outline=FER[4])
        d.ellipse([x - 8, y - 10, x + 8, y + 10], fill=FER[0], outline=FER[1])
        for a in range(0, 180, 45):
            ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
            d.line([(x - 7 * ca, y - 9 * sa), (x + 7 * ca, y + 9 * sa)], fill=FER[3], width=2)
        d.ellipse([x - 3, y - 3, x + 3, y + 3], fill=FER[3], outline=FER[1])
        d.arc([x - 11, y - 13, x + 11, y + 13], 180, 300, fill=FER[6])
    x, y = ecran(1.62, .32, 2.86)
    for k, (a, b, l) in enumerate(((-26, 0, 15), (20, 1, 17), (-5, -3, 20), (8, 3, 15))):
        rocher(im, x + a, y + b, l, 16, ROC[1:8], ROC, k + 3, gauche=.25, base=.40, couvert=0)
    return im


def bloc_tombe():
    """Un troncon de pilier, couche et brise, avec sa frise et ses eclats, a gauche."""
    im = calque()
    couche = pierre(11, .15)

    def m(face, u, v, z):
        if face == "cassure":                          # de la pierre brute, en facettes
            return ROC, .24 * (bruit(u * 15, v * 15, 2) - .5) + (.14 if bruit(u * 32, v * 32, 2) > .66 else 0)
        y = v if face == "devant" else .30
        bout = (.33 - .31 * y) / .95 - u               # la distance a la cassure
        if bout < .012 + .03 * case(math.floor((v if face == "devant" else v + 9) * 45), 6):
            return ROC, .24
        if face == "devant" and v > .291 or face == "dessus" and abs(v) > .161:
            return ROC, .24
        w = couche("devant", (v - .15) if face == "devant" else v * .85, u + .55, z)[1]
        return ROC, w + (.10 if face == "dessus" else 0)
    peindre(im, BLOC, m, [Feu(-1.0, .75, 2.30, .55, .7)] + BRASIERS, (), .19, .10)
    for X, Z, l, h, k in ((-1.45, 2.52, 15, 13, 1), (-1.30, 2.62, 11, 9, 2), (-1.37, 2.44, 8, 6, 5), (-1.21, 2.66, 5, 4, 7)):
        x, y = ecran(X, 0, Z)
        rocher(im, x, y, l, h, ROC[2:9], ROC, k + 20, gauche=0, droite=.22, base=.42, couvert=0)
    return im


ECLATS = [Boite(X, Z, l, l, 0, h) for X, Z, l, h in ((-1.45, 2.52, .06, .05), (-1.30, 2.62, .045, .04), (-1.37, 2.44, .03, .025), (-1.21, 2.66, .02, .015))]


def _faire(tache):
    f, *args = tache
    return list(terrain(*args)) if f == "terrain" else globals()[f](*args)


def scene():
    """Les calques, du fond vers l'avant."""
    pres = sorted(((X, Z) for Z in PRES for X in positions(Z)), key=lambda p: (-p[1], -abs(p[0])))
    for nom, X, Z in ((f"Pilier {k + 1}", X, Z) for k, (X, Z) in enumerate(pres)):
        x0, x1 = (ecran(X + a * R * 1.42, 0, Z - R * 1.42)[0] for a in (-1, 1))
        if not cam.libre(x0, x1, cam.y(Z - R * 1.42)):
            raise SystemExit(f"{nom} empiete sur la place des ennemis ou du heros")
    for nom, v in (("Le bloc tombe", [BLOC] + ECLATS), ("Le wagonnet", [WAGONNET])):
        for b in v:
            x0, _, x1, y = b.cadre()
            if not cam.libre(x0, x1, y):
                raise SystemExit(f"{nom} empiete sur la place des ennemis ou du heros")

    corps = [pilier(a, b)[2] for a, b in pres]
    taches = [("un_pilier", X, Z, corps[:k] + corps[k + 1:]) for k, (X, Z) in enumerate(pres)]
    taches += [("echafaudage",), ("benne",), ("lanterne", -1), ("lanterne", 1), ("bloc_tombe",), ("wagonnet",), ("noir",)]
    loin = [LOIN[k:k + n][::-1] for k, n in ((9, 99), (4, 5), (0, 4))]
    bandes = [range(Y0 + k, H, 12) for k in range(12)]
    with ProcessPoolExecutor(4) as bassin:
        faits = list(bassin.map(_faire, [("terrain", b) for b in bandes] + [("lointains", z) for z in loin] + taches))
    for b in faits[:12]:
        SOL.update(b)
    lointain = faits[12]
    for im in faits[13:15]:
        lointain.alpha_composite(im)
    peints = dict(zip([t[:3] for t in taches], faits[15:]))

    def pose(cle, volumes=()):
        im = calque()
        if volumes:
            ombre(im, volumes)
        im.alpha_composite(peints[cle])
        return im

    calques = [("Noir du fond", peints["noir",]), ("Sol", sol()), ("Piliers lointains", lointain), ("Benne", pose(("benne",)))]
    for k, (X, Z) in enumerate(pres):
        calques.append((f"Pilier {k + 1}", pose(("un_pilier", X, Z), pilier(X, Z))))
        if (X, Z) == ECHAFAUD:
            calques.append(("Échafaudage", pose(("echafaudage",), PERCHES + PLANCHES)))
    return calques + [("Lanterne 1", pose(("lanterne", -1))), ("Lanterne 2", pose(("lanterne", 1))),
                      ("Bloc tombé", pose(("bloc_tombe",), [BLOC] + ECLATS)), ("Wagonnet", pose(("wagonnet",), [WAGONNET]))]


def plat(calques):
    out = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    for _, im in calques:
        out.alpha_composite(im)
    return out.convert("RGB")


def ecrire(calques, image, sortie):
    """Le .aseprite, un calque par objet, relu et compare au rendu."""
    check_independent(calques, {"Noir du fond", "Sol"})
    nom = "decor_piliers"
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
