"""Les matieres communes aux decors dessines par le code : bruit, rampes, soleil, sol, herbe, troncs, feuillages, pierres.

Chaque fonction peint sur un calque RGBA de 640 x 360, dans la camera du gabarit (decor_gabarit.py). Les mesures du sol
sont en rayons de l'arc : lat, la position laterale, et z, la profondeur. Une rampe est une liste de couleurs, de la plus
sombre a la plus claire. Aucun hasard sans graine : un decor se rejoue a l'identique. Voir ../docs/workflow_decor.md.
"""
import math
import random

from PIL import Image, ImageDraw

import decor_gabarit as dg

W, H = 640, 360
cam = dg.Camera(W)
BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))
_r = random.Random(5)
_V = [_r.random() for _ in range(8192)]


# ---------------------------------------------------------------- les couleurs et le bruit
def ramp(s):
    return [tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) for c in s.split()]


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


def put(px, x, y, c):
    if 0 <= x < W and 0 <= y < H:
        px[x, y] = c + (255,)


# ---------------------------------------------------------------- la lumiere
class Soleil:
    """Des rayons paralleles. (dx, dz) : la direction du soleil au sol ; pente : sa hauteur ; flou : le bord des ombres,
    plus large loin de l'objet. Appele sur un point du sol et des obstacles (lat, z, rayon, hauteur), il donne la part de
    lumiere qui passe, de 0 a 1."""

    def __init__(self, dx, dz, pente, flou):
        n = math.hypot(dx, dz)
        self.dx, self.dz, self.pente, self.flou = dx / n, dz / n, pente, flou

    def __call__(self, lat, z, obstacles):
        L = 1.0
        for a, b, r, h in obstacles:
            t = (a - lat) * self.dx + (b - z) * self.dz
            if t <= 0 or t * self.pente > h:
                continue
            p, e = abs((a - lat) * self.dz - (b - z) * self.dx), self.flou * t
            if p < r + e:
                L = min(L, max(0.0, (p - r + e) / (2 * e + 1e-6)))
        return L


def au_clair(L, lat, z):
    """Un point du sol qui recoit la part L est-il peint au soleil ? Le bord d'une ombre est net, a peine irregulier : pas de
    points qui s'en detachent."""
    return L > 0.5 + 0.22 * (bruit(lat * 9, z * 6, 2) - 0.5)


# ---------------------------------------------------------------- le sol
def sol(im, z_fond, ombre, soleil, plaque_o, plaque_s, lumiere, part):
    """Le sol jusqu'a z_fond : une matiere, et des plaques d'une autre la ou le bruit depasse part."""
    px = im.load()
    fond = cam.y(z_fond)
    for y in range(math.floor(fond), H):
        z = cam.z(max(y + 0.5, fond))
        pas = cam.px(1, z)
        for x in range(W):
            lat = cam.lateral(x + 0.5, z)
            clair = lumiere(lat, z) > 0.5
            plaque = bruit(lat * 1.5 + 40, z * 1.7, 4) > part
            devant = bruit(lat * 1.5 + 40, (z - 2.2 * z / pas) * 1.7, 4) > part
            if plaque:
                v = 0.5 + 0.5 * (bruit(lat * 4, z * 4 + 9, 3) - 0.5) + 0.5 * (bruit(lat * 18, z * 9, 2) - 0.5)
                v += 0 if devant else 0.16
            else:
                v = 0.46 + 0.75 * (bruit(lat * 2.6, z * 2.8, 3) - 0.5) + 0.42 * (bruit(lat * 13, z * 7, 2) - 0.5)
                v -= 0.18 if devant else 0
            rampe = (plaque_s if clair else plaque_o) if plaque else (soleil if clair else ombre)
            put(px, x, y, ton(rampe, v, x, y, 0.45))


def touffe(im, r, x, y, h, n, rampe):
    """Une touffe d'herbe : des brins qui s'ecartent, clairs a la pointe."""
    d = ImageDraw.Draw(im)
    for k in range(n):
        bx = x + (k - n / 2) * 1.3 + r.uniform(-.6, .6)
        hh = max(2, h) * r.uniform(.5, 1)
        pen = (k - n / 2) / n * h * .6
        d.line([(bx, y), (bx + pen * .4, y - hh * .6)], fill=ton(rampe, .25 + .2 * r.random()) + (255,))
        d.line([(bx + pen * .4, y - hh * .6), (bx + pen, y - hh)], fill=ton(rampe, .6 + .4 * r.random()) + (255,))


def herbe(im, graine, essais, z_fond, ombre, soleil, lumiere):
    """Des touffes par plaques, plus rases au milieu, ou se tiennent les creatures et le heros."""
    r = random.Random(graine)
    places = []
    for _ in range(essais):
        z = 1 / r.uniform(1 / z_fond, 1 / (cam.z_bas + 0.02))
        lat = cam.lateral(r.uniform(0, W), z)
        if bruit(lat * 2 + 7, z * 2, 3) > 0.47:
            places.append((z, lat))
    for z, lat in sorted(places, reverse=True):
        x, y = cam.sol(lat, z)
        touffe(im, r, x, y, cam.px(0.033 if abs(lat) < 1 else 0.06, z), r.randrange(3, 7), soleil if lumiere(lat, z) > 0.5 else ombre)


# ---------------------------------------------------------------- les arbres
def tronc(im, lat, z, rayon, rampe, gauche, droite, base, graine, penche=0.0, evase=0.8, racines=5, lisere=None):
    """Un tronc qui sort par le haut de l'ecran : l'ecorce en plaques fendues, les racines ; gauche et droite : la lumiere
    de chaque cote ; lisere : la couleur du bord qui la prend de face."""
    x0, y0 = cam.sol(lat, z)
    R = cam.px(rayon, z)
    px = im.load()
    r = random.Random(graine * 97)

    def ecorce(cx, cy, ep):
        for yy in range(round(cy - ep), round(cy + ep * 0.7) + 1):
            for xx in range(round(cx - ep), round(cx + ep) + 1):
                u, v = (xx - cx) / ep, (yy - cy) / ep
                if u * u + v * v <= 1:
                    k = (gauche * -u if u < 0 else droite * u) * 0.5 + 0.35 * (bruit(xx / 2.6 + graine, yy / 5, 2) - 0.5)
                    put(px, xx, yy, ton(rampe, base + 0.02 - 0.28 * v + k, xx, yy, 0.2))
    for k in range(racines):
        s = -1 if k % 2 else 1
        a = (k // 2 + 0.6 + r.random() * 0.5) / max(1, racines / 2)
        L = R * (1.5 + 1.1 * r.random())
        phase = r.random() * 6
        for i in range(42):
            t = i / 42
            ecorce(x0 + s * (R * 0.55 + L * t * (0.55 + 0.45 * a)),
                   y0 - R * 0.25 * (1 - t) ** 2 + R * 0.62 * t * (1 - a * 0.75) + math.sin(t * 5 + phase) * R * 0.06,
                   max(0.8, R * 0.34 * (1 - t) ** 1.2))
    for y in range(min(H - 1, round(y0 + R * 0.3)), -1, -1):
        dy = y0 - y
        pied = math.exp(-dy / (R * 0.75)) if dy >= 0 else math.sqrt(max(0, 1 - (dy / (R * 0.32)) ** 2))
        demi = R * (1 - 0.0007 * max(0, dy)) + R * evase * pied * 0.55
        cx = x0 + penche * dy + (bruit(y / 70 + graine, graine, 2) - 0.5) * R * 0.5 + (bruit(y / 9 + graine * 3, 2, 2) - 0.5) * min(R * 0.12, 4)
        for x in range(math.floor(cx - demi), math.ceil(cx + demi) + 1):
            u = (x + 0.5 - cx) / demi
            if abs(u) > 1:
                continue
            s = math.asin(u) * R
            v = base + 0.5 * (bruit(s / 4 + graine * 7, y / 13, 2) - 0.5) - 0.16 * abs(u) ** 3
            if abs(bruit(s / 5.2 + graine * 13, y / 25, 3) - 0.5) < 0.028:            # une fente
                v -= 0.2
            elif abs(bruit((s - 1.3) / 5.2 + graine * 13, y / 25, 3) - 0.5) < 0.028:  # et son bord
                v += 0.1
            if u < -0.15:
                v += gauche * ((-u - 0.15) / 0.85) ** 1.3
            if u > 0.15:
                v += droite * ((u - 0.15) / 0.85) ** 1.3
            c = ton(rampe, v, x, y, 0.25)
            bord = gauche > 0.2 and x + 0.5 - cx + demi < 1.4 or droite > 0.2 and cx + demi - x - 0.5 < 1.4
            if lisere and bord and bruit(y / 5, graine, 2) > 0.36:
                c = lisere
            put(px, x, y, c)


def feuillage(im, r, boules, rampe, lx, ly, dens=0.22, base=0.28, force=0.55):
    """Des masses de feuilles (x, y, rx, ry) : un fond sombre au bord dechire, puis des feuilles posees des plus sombres
    aux plus claires ; (lx, ly) : d'ou vient la lumiere."""
    px = im.load()
    feuilles = []
    for k, (cx, cy, rx, ry) in enumerate(boules):
        for y in range(max(0, math.floor(cy - ry)), min(H, math.ceil(cy + ry) + 1)):
            for x in range(max(0, math.floor(cx - rx)), min(W, math.ceil(cx + rx) + 1)):
                if math.hypot((x - cx) / rx, (y - cy) / ry) < 0.80 + 0.32 * bruit(x / 4.5, y / 4.5, 2):
                    put(px, x, y, ton(rampe, base - 0.2 + 0.25 * (bruit(x / 6, y / 6, 2) - 0.5), x, y, 0.3))
        for _ in range(int(math.pi * rx * ry * dens)):
            a, q = r.uniform(0, 2 * math.pi), math.sqrt(r.random())
            nx, ny = q * math.cos(a), q * math.sin(a)
            x, y = cx + nx * rx, cy + ny * ry
            v = base + force * 0.8 * (nx * lx + ny * ly) + 0.55 * (bruit(x / 9, y / 7, 2) - 0.5) + r.uniform(-.1, .1)
            feuilles.append((v + k * 0.02, v, round(x), round(y)))
    for _, v, x, y in sorted(feuilles):
        c = ton(rampe, v)
        put(px, x, y, c)
        put(px, x + 1, y, c)
        put(px, x + 1, y + 1, ton(rampe, v - 0.16))


def etage(im, r, x, y, demi, epais, tombe, rampe, base, gauche):
    """Un etage de branches de pin : il ploie vers ses pointes, sa frange d'aiguilles est dentelee et claire, son dessous
    sombre. gauche : la lumiere du cote gauche."""
    px = im.load()
    pas, phase, g = r.uniform(5.5, 8), r.random() * 9, r.randrange(999)
    for dx in range(-round(demi), round(demi) + 1):
        t = abs(dx) / demi
        s = 1 if dx > 0 else -1
        dent = ((abs(dx) + phase) / pas) % 1                                     # une pointe par touffe, tournee vers le dehors
        num = math.floor((abs(dx) + phase) / pas)
        longueur = (.45 + .75 * case(num + g, s + 2)) * epais * .55 * (1 - abs(dent - .62) / .62 if dent < .62 else (1 - dent) / .38)
        bout = min(1, (1 - t) * 4 + .12)                                         # la branche finit en pointe
        longueur *= (.45 + .55 * min(1, t * 2.4)) * bout
        haut = y + tombe * t ** 1.5 - 1.5 * math.sin(t * 6 + g)
        bas = haut + epais * (1 - .62 * t) * .62 * bout + longueur
        for yy in range(round(haut), round(bas) + 1):
            j = max(0, yy - haut) / max(1, bas - haut)
            fil = bruit((dx - s * (yy - haut) * .55) / 1.7, yy / 5 + g, 2) - .5  # les aiguilles, en biais
            v = base + .26 * j ** 1.4 + .50 * fil + (gauche * t if dx < 0 else -.06 * t) - .20 * (1 - t) * (1 - j)
            if bas - yy < 1.6:
                v += .16 * min(1, t * 3)
            elif yy - haut < 1.2 and t > .35:
                v += .14
            put(px, round(x + dx), yy, ton(rampe, v))


def ombre_du_feuillage(im, rampe, vert, bas, fondu):
    """Le tronc entre dans ses branches : du vert le plus sombre au-dessus de bas, puis un ton, deux tons plus clairs sur
    fondu pixels, puis l'ecorce."""
    px = im.load()
    for y in range(min(H, bas + fondu + 6)):
        for x in range(W):
            c = px[x, y]
            if c[3] and c[:3] in rampe:
                q = (y - bas - 9 * (bruit(x / 3.2, y / 9, 2) - .5)) / fondu
                if q < 1:
                    put(px, x, y, vert[0] if q < 0 else rampe[max(0, rampe.index(c[:3]) - (3 if q < .45 else 1))])


def ramure(im, r, x, sommet, bas, demi, rampe, base=.30, gauche=.14, pas=None):
    """Le feuillage d'un pin : des etages du bas vers le sommet, de plus en plus etroits, celui du dessus par-dessus l'autre."""
    y = bas
    while y > max(sommet, -40):
        k = (y - sommet) / (bas - sommet)
        l = max(2.0, demi * k ** .8 * r.uniform(.82, 1.12))
        e = max(4.0, l * .42)
        etage(im, r, x + r.uniform(-.06, .06) * l, y - e, l, e * 1.5, l * .34, rampe, base, gauche)
        y -= (pas or e * .92) * r.uniform(.85, 1.15)


def buisson(im, r, x, y, demi, haut, rampe, lx, ly=-0.9, base=0.28, force=0.55):
    boules = [(x + r.uniform(-.75, .75) * demi, y - haut * r.uniform(.2, .72), demi * r.uniform(.28, .5), haut * r.uniform(.28, .45)) for _ in range(9)]
    feuillage(im, r, sorted(boules, key=lambda b: b[1]), rampe, lx, ly, base=base, force=force)


def fougere(im, r, x, y, h, rampe, frondes=11, clair=0.0):
    px = im.load()
    for k in range(frondes):
        a = math.radians(-90 + (k - (frondes - 1) / 2) * 150 / frondes + r.uniform(-6, 6))
        L = h * r.uniform(.75, 1.05)
        v = 0.30 + 0.28 * r.random() + clair
        for i in range(round(L)):
            t = i / L
            cx, cy = x + math.cos(a) * i, y + math.sin(a) * i + 0.62 * L * t * t * (0.35 + abs(math.cos(a)))
            put(px, round(cx), round(cy), ton(rampe, v + 0.25))
            if i % 2:
                continue
            for s in (-1, 1):
                for j in range(1, round((1 - t) * h * 0.17 * min(1, t * 5) + 0.6) + 1):
                    put(px, round(cx - s * math.sin(a) * j + math.cos(a) * j * .5), round(cy + s * math.cos(a) * j + math.sin(a) * j * .5 + j * .25),
                        ton(rampe, v + (0.14 if s * math.cos(a) < 0 else -0.08) + 0.12 * t))


# ---------------------------------------------------------------- les pierres
def rocher(im, x, y, demi, haut, pierre, mousse, graine, gauche=0.2, droite=0.0, base=0.42, couvert=0.5):
    """Un rocher a facettes, son arete claire, et la mousse sur la part couvert de son dessus."""
    px = im.load()
    r = random.Random(graine * 31)
    facettes = [(r.uniform(-1, 1), r.uniform(-1, .35), r.uniform(-.17, .17)) for _ in range(9)]
    for yy in range(math.floor(y - haut), math.ceil(y + haut * 0.12) + 1):
        for xx in range(math.floor(x - demi), math.ceil(x + demi) + 1):
            u, v = (xx + .5 - x) / demi, (yy + .5 - y) / haut
            bord = 0.86 + 0.288 * (bruit(math.atan2(-v, u) * 1.6 + graine * 5, graine, 2) - 0.5)
            if abs(u) ** 2.5 + (abs(v) if v < 0 else v * 8) ** 2.2 > bord:
                continue
            arete = abs(u) ** 2.5 + (abs(v - 1.6 / haut) ** 2.2 if v < 0 else 0) > bord
            cote = gauche * max(0, -u) + droite * max(0, u)
            if -v + 0.5 * (bruit(xx / 9 + graine, yy / 7, 3) - 0.5) > 1 - couvert + 0.25 * abs(u):
                t = 0.45 + 0.5 * (bruit(xx / 3, yy / 3, 2) - 0.5) + (0.25 if arete else 0) + 0.35 * (-v - .6) + cote
                put(px, xx, yy, ton(mousse, t, xx, yy, .3))
                continue
            q = sorted(((u - a) ** 2 + ((v - b) * 0.9) ** 2, c) for a, b, c in facettes)
            t = base + q[0][1] - 0.30 * (v + 0.45) + cote + 0.22 * (bruit(xx / 4, yy / 4, 2) - 0.5)
            t += (-0.17 if math.sqrt(q[1][0]) - math.sqrt(q[0][0]) < 1.3 / demi else 0) + (0.22 if arete else 0) - (0.16 if v > -0.12 else 0)
            put(px, xx, yy, ton(pierre, t, xx, yy, 0.25))
