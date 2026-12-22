"""Quatre idees de decor pour les Enfers, en maquette : python idees.py <dossier> [nom ...]"""
import math, os, random, sys
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "art_src", "tools"))
from PIL import Image, ImageDraw
from decor_matiere import W, H, bruit, calque, cam, case, put, ramp, rocher, ton, Soleil
from decor_interieur import F, OEIL, ecran, rayon

def lisse(a, b, x):
    t = max(0, min(1, (x - a) / (b - a))); return t * t * (3 - 2 * t)

def sol(im, rampe, f, y0=61):
    px = im.load()
    for y in range(y0, H):
        dy = rayon(0, y)[1]
        if dy >= -.001: continue
        z = -OEIL / dy
        for x in range(W):
            c = f(rayon(x, y)[0] * z, z, x, y)
            if c is not None: put(px, x, y, c if isinstance(c, tuple) else ton(rampe, c))

def dalles(X, z, dl=.62, dz=.52, g=0):
    """clarte, numero de dalle, au joint ?"""
    X += .012 * (bruit(X * 9, z * 9, 2) - .5)
    par, pas = F * OEIL / z / z, F / z
    r = math.floor(z / dz); pos = X / dl + .5 * (r & 1) + .2 * (case(r, 5 + g) - .5); k = math.floor(pos)
    ex, ez = min(pos % 1, 1 - pos % 1) * dl, (r + 1) * dz - z
    if ez * par < 1 or ex * pas < .6: return -.14, (k, r), True
    w = .10 * (case(k, r + g) - .5) + .10 * (bruit(X * 5 + k * 3, z * 3.6, 3) - .5)
    if ez * par < 2.1: w += .10
    f, h = (abs(bruit(X * 1.1 + 50 + g, (z + d) * 1.1 + 7, 4) - .5) for d in (0, 1 / par))
    if f < .0025 * z: return w - .13, (k, r), False
    return w + (.07 if h < .0025 * z else 0), (k, r), False

def poly(im, pts, c): ImageDraw.Draw(im).polygon(pts, fill=c + (255,))

# ============================================================ 1. la cite noire
CIEL1 = ramp("10060f 200916 380d1e 591427 832031 b0373c d65f50 f09a70 fccf9c")
OBS = ramp("08070d 0f0c16 181320 241b2b 342437 492e43 673a4b 8d4a52 b9695f e29a7c")

def ciel1(dx, dy):
    d = max(.004, dy); Z = 1.1 / d
    n = bruit(dx * Z * .55 + 3, Z * .30, 4)
    v = .70 - 2.9 * dy + 1.2 * (n - .5) * min(1, dy * 16 + .25)
    return v + .24 * math.exp(-(dx / .30) ** 2) * math.exp(-dy / .10)

def cite():
    im = calque(); px = im.load()
    for y in range(62):
        for x in range(W):
            put(px, x, y, ton(CIEL1, ciel1(*rayon(x, y)), x, y, .15))
    r = random.Random(4)
    # deux plans de tours
    for plan, (coul, bas, n, hmin, hmax) in enumerate(((CIEL1[2], 74, 46, 10, 34), (OBS[2], 82, 30, 12, 48))):
        for _ in range(n):
            x = r.uniform(-10, W + 10); ec = abs(x - W / 2) / 320
            h = r.uniform(hmin, hmax) * (.55 + .45 * ec); w = r.uniform(5, 13) + plan * 5; t = 62 - h
            d = ImageDraw.Draw(im)
            d.rectangle([x - w / 2, t + 6, x + w / 2, bas], fill=coul)
            d.polygon([(x - w / 2 - 1, t + 7), (x, t - 7 - 6 * plan), (x + w / 2 + 1, t + 7)], fill=coul)
            for s in (-1, 1):
                d.line([(x + s * w / 2, t + 9), (x + s * (w / 2 + 3), t + 4), (x + s * (w / 2 + 2), t - 1)], fill=coul)
            if plan:
                b = x + (w / 2 if x < W / 2 else -w / 2)
                d.line([(b, t + 8), (b, bas)], fill=OBS[5])
                for k in range(r.randrange(2, 7)):
                    put(px, round(x + r.uniform(-w / 3, w / 3)), round(r.uniform(t + 12, bas - 6)), CIEL1[7])
    # le palais, au bout de l'avenue
    Zp = 13.5; p = F / Zp; by = round(cam.y(Zp)); d = ImageDraw.Draw(im)
    def tour(cx, demi, haut, cornes):
        top = by - haut
        for y in range(max(0, round(top)), by):
            q = (y - top) / haut; dd = demi * (.80 + .20 * q)
            for x in range(round(cx - dd), round(cx + dd) + 1):
                u = (x - cx) / dd
                k = math.floor((u + 1) * demi / 5); e = ((u + 1) * demi / 5) % 1
                v = .10 + .07 * (case(k, 3) - .5) + (.06 if e < .25 else -.05 if e > .8 else 0)
                if y % 13 == 0: v -= .06
                if abs(u) > 1 - 1.4 / dd: v = .52 - .2 * q
                put(px, x, y, ton(OBS, v))
        for s in (-1, 1):
            for i in range(60):
                t = i / 59; xx = cx + s * (demi * .8 + cornes * .55 * math.sin(t * 2.6)); yy = top + 4 - cornes * t
                e = 3.4 * (1 - t) + .5
                for j in range(-round(e), round(e) + 1): put(px, round(xx + j), round(yy), OBS[6] if j * s < -e + 1.3 else OBS[2])
    for s in (-1, 1):
        tour(W / 2 + s * 104, 15, 74, 17); tour(W / 2 + s * 66, 19, 92, 22)
    tour(W / 2, 52, 84, 34)
    for y in range(by - 62, by):                      # la porte
        for x in range(W // 2 - 24, W // 2 + 25):
            u = abs(x - W / 2 + .5) / 22; hh = 60 * (1 - u ** 2.2 * .62)
            if u < 1 and by - y < hh:
                b = min((1 - u) * 22, hh - (by - y))
                put(px, x, y, OBS[7] if b < 1.3 else OBS[3] if b < 4 else ton(CIEL1, .92 - .55 * ((by - y) / 60) - .35 * u + .25 * (bruit(x / 5, y / 9, 2) - .5)))
    for y in range(by - 62, by):                      # la herse de lances
        for x in range(W // 2 - 18, W // 2 + 19):
            if (x - W // 2) % 6 == 0 and by - y < 52 and px[x, y][:3] in CIEL1: put(px, x, y, OBS[1])
    # le sol : de l'obsidienne polie, qui rend le ciel
    ob = []
    def f(X, z, x, y):
        if z > Zp + .2: return .12 if z > 30 else .16
        w, (k, r_), joint = dalles(X, z)
        if abs(abs(X) - 1.0) < .05: w += .16 if abs(abs(X) - 1.0) > .035 else -.05
        pente = .05 * (case(k, r_ + 60) - .5)
        dx, dy = rayon(x, y)
        fres = .62 / (1 + z ** -1.2 * 4) + .16
        ref = max(0, ciel1(dx + pente, -dy * .55 + pente * .5))
        yb = 2 * by - y                               # le palais s'y mire
        if y - by < 88 and abs(x - W / 2) < 122: 
            a = abs(x - W / 2)
            a += 9 * (bruit(X * 7, z * 7, 2) - .5) + 60 * pente
            haut = 84 if a < 50 else 92 if a < 85 else 74 if a < 120 else 0
            m = lisse(haut * .9 + 8, haut * .9 - 14, y - by)
            ref *= 1 - .62 * m * (1 if a > 21 or y - by > 60 else 0)
            if a < 21: ref += .55 * lisse(62, 30, y - by) * lisse(21, 15, a)
        v = .20 + fres * ref * 1.0 + w * (.75 + 1.3 * fres * ref)
        if joint: v = min(v - .06, .22)
        v += .13 * lisse(.95, .2, abs(X)) * lisse(2.0, 7, z)
        return min(.80, v) - .05 * lisse(2.1, 1.3, z)
    sol(im, OBS, f)
    d = ImageDraw.Draw(im)
    for k in range(7):                                # l'escalier du palais
        z = Zp - 1.9 + k * .27; Y = k * .055
        (x0, y0), (x1, y1) = ecran(-2.9 + k * .1, Y + .055, z), ecran(2.9 - k * .1, Y, z)
        d.rectangle([x0, y0, x1, y1 + 1], fill=OBS[2 + k % 2]); d.line([(x0, y0), (x1, y0)], fill=OBS[6 if abs(k) else 5])
        d.line([(W / 2 - 20, y0), (W / 2 + 20, y0)], fill=OBS[8])
    # des obelisques cornus de chaque cote de l'avenue, une chaine entre eux
    def obel(X, Z, h, r0):
        s = 1 if X > 0 else -1
        x0, yb = ecran(X, 0, Z); pz = F / Z; ht = h * pz; g = round(X * 9 + Z)
        for y in range(max(0, round(yb - ht)), min(H, round(yb) + 1)):
            Y = (yb - y) / pz; q = Y / h
            rr = (r0 * (1.45 if Y < .10 else 1.25 if Y < .16 else 1 - .42 * q)) * pz
            if q > .93: rr *= (1 - q) / .07
            cote = rr * .42                           # la face tournee vers l'allee
            a, b = x0 - rr, x0 + rr
            if s > 0: a -= cote
            else: b += cote
            for x in range(round(a), round(b) + 1):
                face = (x < x0 - rr) if s > 0 else (x > x0 + rr)
                u = (x - x0) / rr
                rang = math.floor(Y / .30); w = .10 * (bruit(x / 5 + g, y / 7, 3) - .5) + .05 * (case(rang, g) - .5)
                if (Y % .30) * pz < 1: w -= .10
                if face: v = .46 - .22 * q * .5 + w * 1.6
                else:
                    v = .20 + w
                    ry = (Y % .30) / .30
                    if .2 < Y and abs(u) < .55 and .22 < ry < .80:          # un signe grave par bloc
                        m = case(rang, g + 3); a_ = abs(u)
                        gr = abs(a_ - (.40 - abs(ry - .5))) < .06 if m < .33 else (abs(a_ - .28) < .06 or abs(ry - .5) < .04) if m < .66 else abs(math.hypot(a_, (ry - .5) * 1.4) - .3) < .06
                        if gr: v = .60
                if abs(x - (x0 - s * rr)) < 1: v = .74
                put(px, x, y, ton(OBS, v))
    for Z in (10.2, 7.6, 5.3, 3.55):
        for s in (-1, 1): obel(s * 1.95, Z, 2.0, .17)
    return im

# ============================================================ 2. le lac gele
GLACE = ramp("0a0816 141026 211a3b 322853 4a3d72 685a94 8f82b6 bcb2d6 ece6f4")
NUIT2 = ramp("07060f 0f0b1a 1a1128 2c1631 4c1c38 7c2a3e b34645 e07c58")

def ange(im):
    """Le prisonnier : un geant cornu pris dans la glace jusqu'a la taille, ailes ouvertes."""
    d = ImageDraw.Draw(im); px = im.load(); cx = W / 2; N = NUIT2[1]; M = NUIT2[2]
    for s in (-1, 1):
        P = lambda x, y: (cx + s * x, y)
        poly(im, [P(12, 62), P(40, 30), P(78, 12), P(128, 6), P(176, 22), P(214, 56), P(222, 84), P(196, 70), P(186, 88), P(160, 66), P(146, 90), P(120, 66), P(104, 92), P(80, 70), P(56, 94), P(30, 90)], M)
        for q in ((222, 84), (186, 88), (146, 90), (104, 92), (56, 94)):
            d.line([P(78, 12), P(*q)], fill=NUIT2[0], width=2)
        for a, b in (((12, 62), (40, 30)), ((40, 30), (78, 12)), ((78, 12), (128, 6)), ((128, 6), (176, 22)), ((176, 22), (214, 56)), ((214, 56), (222, 84))):
            d.line([P(*a), P(*b)], fill=NUIT2[0], width=5); d.line([P(a[0], a[1] - 2), P(b[0], b[1] - 2)], fill=GLACE[4])
        poly(im, [P(0, 38), P(20, 42), P(38, 50), P(46, 66), P(40, 98), P(0, 98)], N)
        d.line([P(8, 40), P(20, 42), P(38, 50), P(46, 66), P(44, 84)], fill=GLACE[3])
        for i in range(70):
            t = i / 69; x = 8 + 30 * t ** .8; y = 29 + 9 * math.sin(t * 3.3) - 17 * t ** 2.2; e = 3.6 * (1 - t) + .6
            for j in range(-round(e), round(e) + 1): put(px, round(cx + s * x), round(y + j), NUIT2[0] if j > -e + 1 else GLACE[5])
    poly(im, [(cx - 11, 20), (cx + 11, 20), (cx + 12, 32), (cx + 5, 46), (cx - 5, 46), (cx - 12, 32)], N)
    for s in (-1, 1):
        for i in range(4): put(px, round(cx + s * (4 + i) - .5), 32 - i // 2, NUIT2[7])

def lac():
    im = calque(); px = im.load()
    for y in range(70):
        for x in range(W):
            dx, dy = rayon(x, y); d_ = max(.004, dy); Z = 1 / d_
            v = .60 * math.exp(-max(0, dy) / .035) + .16 + .35 * (bruit(dx * Z * .5, Z * .3, 4) - .5) * min(1, dy * 14)
            put(px, x, y, ton(NUIT2, v + .16 * math.exp(-max(0, dy) / .03), x, y, .15))
    for x in range(W):                                # les montagnes de glace
        h = 57 - 26 * bruit(x / 34, 3, 3) * lisse(60, 250, abs(x - W / 2)) - 4 * bruit(x / 5, 8, 2)
        for y in range(max(0, round(h)), 88):
            a = bruit((x + (y - h) * .7) / 7, 5, 2)
            put(px, x, y, ton(GLACE, .20 + (.24 if a > .55 else 0) + (.2 if y - h < 1.2 else 0) - .004 * (y - h)))
    ange(im)
    # les damnes sous la glace : des corps etendus, vus par transparence
    r = random.Random(11); corps = []
    for z, X in ((2.05, -.62), (2.35, .55), (2.75, -1.35), (3.0, 1.32), (3.3, -.2), (4.1, .85), (4.3, -1.0), (5.6, .1), (6.2, 1.9), (6.3, -1.8), (1.75, 1.0), (1.72, -1.12), (3.9, 2.3), (4.0, -2.4)):
        corps.append((X, z, r.choice((-1, 1)) * 1.57 + r.uniform(-.5, .5), r.choice((-1, 1))))
    def sdf(X, z):
        best = 9
        for cx, cz, a, m in corps:
            x, y = X - cx, z - cz
            x += .05 * (bruit(X * 9, z * 9, 2) - .5); y /= .8 + .16 * cz
            if x * x + y * y > .45: continue
            c, s = math.cos(a), math.sin(a); u, v = (x * c + y * s) / .52, (-x * s + y * c) / .52 * m
            def seg(ax, ay, bx, by, e):
                t = max(0, min(1, ((u - ax) * (bx - ax) + (v - ay) * (by - ay)) / ((bx - ax) ** 2 + (by - ay) ** 2 + 1e-9)))
                return math.hypot(u - ax - (bx - ax) * t, v - ay - (by - ay) * t) - e
            best = min(best, math.hypot(u - .58, v) - .125, seg(.36, 0, -.1, .02, .135), seg(-.1, .06, -.55, .16, .07), seg(-.55, .16, -.95, .08, .05),
                       seg(-.1, -.05, -.45, -.22, .07), seg(-.45, -.22, -.8, -.12, .05), seg(.34, .12, .50, .42, .05), seg(.50, .42, .86, .46, .04), seg(.34, -.12, .62, -.36, .05), seg(.62, -.36, .95, -.26, .04))
            for dd in (-.08, 0, .08): best = min(best, seg(.86, .46, 1.02, .46 + dd, .016), seg(.95, -.26, 1.1, -.26 + dd, .016))
        return best
    def fente(X, z):                                  # des plaques a bords droits (Voronoi)
        X, z = X / 1.15 + .10 * (bruit(X * 3, z * 3, 2) - .5), z / 1.15
        i, j = math.floor(X), math.floor(z); L = []
        for a in range(i - 1, i + 2):
            for b in range(j - 1, j + 2):
                L.append((math.hypot(X - a - case(a + 50, b), z - b - case(a + 90, b + 40)), a * 31 + b, a + case(a + 50, b), b + case(a + 90, b + 40)))
        L.sort(); A, B = L[0], L[1]; D = math.hypot(A[2] - B[2], A[3] - B[3]) or 1
        return (B[0] ** 2 - A[0] ** 2) / 2 / D, A[1]
    def f(X, z, x, y):
        par = F * OEIL / z / z
        n = bruit(X * .9 + 20, z * .8, 4)
        v = .40 + .34 * (n - .5) + .12 * (bruit(X * 5, z * 3, 3) - .5) + .10 * lisse(3, 12, z)
        s = sdf(X, z) if z < 8 else 9
        if s < 0: v = .12 + .07 * (s > -.035)
        elif s < .16: v += .15 * (1 - s / .16)
        q, num = fente(X, z); l = max(.0065, .0016 * z)              # les fentes : un trait clair, une ombre derriere
        v += .16 * (case(num, 3) - .5)
        if q < l * (.6 + 1.1 * bruit(X * 3, z * 3, 2)): return .86
        if fente(X, z - 2.2 / par)[0] < l: v -= .14
        elif q < .035 + .05 * bruit(X * 8, z * 8, 2): v += .10
        nei = bruit(X * 1.3 + 90, z * 1.5, 4)                        # la neige
        if nei > .70 and s > .1: return ton(GLACE, .60 + .9 * (nei - .70) + .25 * (bruit(X * 9, z * 6, 2) - .5) - (.16 if bruit(X * 1.3 + 90, (z - 2 / par) * 1.5, 4) < .70 else 0))
        rouge = .5 * math.exp(-(z - 40) ** 2 / 900) if z > 12 else 0
        return max(.03, v - .10 * lisse(2.0, 1.45, z))
    sol(im, GLACE, f, 80)
    # des lames de glace, un damne pris dans deux d'entre elles
    def lame(X, Z, w, h, pen, g, corps_=False):
        x0, yb = ecran(X, 0, Z); p = F / Z; hh = h * p; ww = w * p
        for y in range(max(0, round(yb - hh)), min(H, round(yb + ww * .16))):
            q = (yb - y) / hh
            c = x0 + pen * (yb - y); demi = ww * (1 - max(0, q) ** 1.5) * (1 + .12 * (case(math.floor(q * 7), g) - .5))
            if q < 0: demi = ww * math.sqrt(max(0, 1 - (q * hh / (ww * .16)) ** 2))
            for x in range(round(c - demi), round(c + demi) + 1):
                u = (x - c) / max(1, demi)
                ar = -.15 + .25 * bruit(q * 3, g, 2)
                v = (.52 if u < ar else .30) + .22 * (bruit(x / 6 + g, (y + x * .6) / 12, 3) - .5) - .12 * q
                if abs(u - ar) * demi < .8 or demi - abs(x - c) < 1.2: v = .80 if u < ar + .05 else .58
                if corps_ and .10 < q < .66:
                    hy = (q - .10) / .56; uu = (x - x0 - pen * hh * .3) / (ww * .5)
                    if (hy > .80 and math.hypot(uu / .30, (hy - .90) / .10) < 1) or (hy <= .80 and abs(uu) < (.50 if .5 < hy < .76 else .30) - .1 * abs(hy - .5)): v = .12 + .06 * (uu < 0)
                put(px, x, y, ton(GLACE, v))
    for a in ((-3.6, 8.5, .22, .75, .1, 5), (3.4, 8.2, .25, .9, -.1, 6), (-2.75, 6.1, .30, 1.2, .08, 1), (2.75, 6.0, .28, 1.05, -.12, 2), (-2.05, 3.75, .15, .55, .2, 3), (2.10, 3.8, .16, .50, -.2, 4), (-1.98, 3.35, .24, .95, .06, 7, True), (1.98, 3.25, .24, .88, -.05, 8, True), (-1.62, 2.72, .11, .26, .3, 9), (1.60, 2.66, .12, .28, -.3, 10)):
        lame(*a)
    return im

# ============================================================ 3. sous le soleil noir
CENDRE = ramp("121018 1d1a23 2b2630 3c353e 51474d 6b5e60 8a7a76 ac9b90 d2c3b0")
CIEL3 = ramp("15111a 261c26 3e2c35 5d4045 825a55 a97b69 cfa383 eccfa4 fdf2d2")
OS = ramp("17131a 2a232a 443a3d 675954 8c7d70 b4a58f d8cbae f6eed6")

def cendres():
    im = calque(); px = im.load(); sx, sy, sr = W / 2, 34, 19
    for y in range(64):
        for x in range(W):
            dx, dy = rayon(x, y); Z = 1 / max(.004, dy); d = math.hypot(x + .5 - sx, y + .5 - sy)
            v = .30 + .42 * math.exp(-d / 90) + .55 * (bruit(dx * Z * .45 + 9, Z * .3, 4) - .5) * min(1, dy * 16 + .2) + .10 * math.exp(-max(0, dy) / .03)
            a = math.atan2(y - sy, x - sx)
            cour = sr + 3 + 13 * bruit(a * 4 + 20, 1, 3) ** 2
            if d < sr: put(px, x, y, CIEL3[0]); continue
            if d < sr + 1.6: v = 1
            elif d < cour: v = max(v, .97 - .035 * (d - sr))
            put(px, x, y, ton(CIEL3, v, x, y, .12))
    for k, (coul, base, am) in enumerate(((CENDRE[5], 61, 9), (CENDRE[3], 65, 10))):   # des dunes, au loin
        for x in range(W):
            h = base - am * (bruit(x / (70 - 25 * k) + 9 * k, 4 + k, 3) - .25)
            for y in range(max(0, round(h)), 72): put(px, x, y, CENDRE[7] if y - h < 1 and abs(x - 320) < 220 else coul)
    COTES = [(Z, s) for Z in (15.5, 12.6, 10.1, 7.9, 6.0, 4.35) for s in (-1, 1)]
    def pt(Z, s, t):                                  # une cote : du sol au dos
        a = -.30 + 1.72 * t
        return s * (2.55 * math.cos(a) - .28 * t), .62 + 1.75 * math.sin(a) , Z + .28 * t
    obst = [(s * (2.42 + .0), Z, .10, 2.2) for Z, s in COTES]
    ombres = []                                       # l'ombre des cotes, tirees vers nous depuis le soleil
    for Z, s in COTES:
        for i in range(46):
            X, Y, z = pt(Z, s, .05 + i / 45 * .62)
            if Y < 0: continue
            L = Y * 1.15; dl = math.hypot(X, z + 14)   # le soleil bas, au loin
            ombres.append((X + X / 26 * L * 2, z - L, .075 + .02 * L))
    grille = {}
    for o in ombres:
        for i in range(math.floor((o[0] - o[2]) * 5), math.floor((o[0] + o[2]) * 5) + 1):
            for j in range(math.floor((o[1] - o[2]) * 5), math.floor((o[1] + o[2]) * 5) + 1): grille.setdefault((i, j), []).append(o)
    def f(X, z, x, y):
        h = lambda a, b: bruit(a * .75 + 3 + b * .25, b * .55, 2) * 1.25 + .035 * bruit(a * 2.2 + 1.3 * bruit(a, b, 2), b * 6 + a * 2.5, 1)
        dn = (h(X, z + .05) - h(X, z)) * 3.6
        v = .42 - 1.1 * dn + .07 * (bruit(X * 11, z * 7, 2) - .5) + .16 * lisse(4, 14, z) - .16 * lisse(3.0, 1.3, z)
        v += .15 * math.exp(-(X / 1.2) ** 2) * lisse(2.6, 9, z)
        if any((X - a) ** 2 + (z - b) ** 2 < c * c for a, b, c in grille.get((math.floor(X * 5), math.floor(z * 5)), ())): v -= .22
        q = bruit(X * 21, z * 15, 1)
        if q > .95: v += .14
        return max(.05, v)
    sol(im, CENDRE, f)
    for Z, s in COTES:
        pz = F / Z
        prev = None
        N = 420
        for i in range(N):
            t = i / N
            X, Y, z = pt(Z, s, t)
            if Y < -.05: continue
            e = (.105 - .05 * t + .03 * math.exp(-Y * 9)) * F / z
            x0, y0 = ecran(X, Y, z)
            if y0 < -20: break
            X2, Y2, z2 = pt(Z, s, t + .01); x2, y2 = ecran(X2, Y2, z2); n = math.hypot(x2 - x0, y2 - y0) or 1
            nx, ny = -(y2 - y0) / n, (x2 - x0) / n
            if nx * s > 0: nx, ny = -nx, -ny              # vers le dedans, ou est le soleil
            m = max(2, round(e * 2.6))
            for j in range(-m, m + 1):
                u = j / m
                lo = .0 if Z < 9 else .10
                v = .30 + lo + .42 * max(0, u) ** 1.6 - .16 * max(0, -u) + .20 * (bruit(u * 2 + Z, t * 60, 3) - .5) - (.16 if abs(bruit(u * 1.6 + Z * 3, t * 14, 2) - .5) < .03 else 0)
                if u > 1 - 1.3 / max(1.6, e): v = .84 - .1 * bruit(t * 40, Z, 2)
                put(px, round(x0 + nx * e * u), round(y0 + ny * e * u), ton(OS, v))
    # au premier plan : un crane de geant a demi enfoui, des lances
    for X, Z, l, h, g in ((-2.36, 4.2, 24, 12, 3), (2.38, 4.2, 26, 12, 4), (-2.4, 5.9, 18, 9, 5), (2.4, 5.9, 18, 9, 6)):
        x, y = ecran(X, 0, Z); rocher(im, x, y + 3, l, h, CENDRE[1:8], CENDRE, g, gauche=.2 if X > 0 else 0, droite=.2 if X < 0 else 0, base=.35, couvert=0)
    d = ImageDraw.Draw(im); r = random.Random(8)
    for k in range(26):
        s = r.choice((-1, 1)); Z = r.uniform(4.6, 15); X = s * r.uniform(1.75, 4.6); x, y = ecran(X, 0, Z); x2, y2 = ecran(X + r.uniform(-.12, .12), r.uniform(.35, .62), Z)
        if not cam.libre(x - 2, x + 2, y): continue
        d.line([(x, y), (x2, y2)], fill=CENDRE[0], width=2 if Z < 8 else 1)
        d.line([(x2 - 3, y2 + 3), (x2 + 3, y2 + 4)], fill=CENDRE[1])
        if k % 3 == 0: d.polygon([(x2, y2 + 4), (x2 + s * -9, y2 + 7), (x2 + s * -7, y2 + 12), (x2 + s * -10, y2 + 17), (x2, y2 + 15)], fill=(92, 34, 40))
    for k in range(150):                              # la cendre qui tombe
        x, y = r.randrange(W), r.randrange(H); q = r.random()
        put(px, x, y, CENDRE[7 if q > .5 else 6])
        if q > .8: put(px, x + 1, y, CENDRE[6])
    return im

# ============================================================ 4. les cercles
SOUFRE = ramp("0b0a10 15131a 231e20 382e26 56472c 7d6a35 aa9645 d6c764 f4eea0 fffde0")
ROC4 = ramp("0b0a11 14131c 1f1d28 2d2a34 403b40 5b5348 7e7350 a99a5c d6cb80")

def cercles():
    im = calque(); px = im.load(); R0, pas_r, ht, lev = 9.6, 1.12, .92, 5.3
    Zc = lev + R0
    KS = range(-7, 6)
    def r_(k): return R0 - (-k if k < 0 else 0) * pas_r + (k if k > 0 else 0) * pas_r   # k < 0 : plus bas
    bas = min(KS) * ht
    def lum(X, Y, Z):
        d2 = (X * X + (Z - Zc) ** 2) / 14 + (Y - bas - .5) ** 2 / 9
        return 1.05 / (1 + d2 * .75)
    for y in range(0, 135):
        for x in range(W):
            dx, dy = rayon(x, y); best = None
            A = dx * dx + 1
            for k in KS:
                Yk = k * ht
                if abs(dy) > 1e-6:                    # la corniche du cercle k
                    t = (Yk - OEIL) / dy
                    if t > lev - 1.5 and (best is None or t < best[0]):
                        rr = math.hypot(dx * t, t - Zc)
                        if r_(k) <= rr <= r_(k + 1): best = (t, "sol", k, rr)
                R = r_(k + 1); B = -Zc; C = Zc * Zc - R * R     # le mur entre k et k + 1
                D = B * B - A * C
                if D > 0:
                    t = (-B + math.sqrt(D)) / A; Y = OEIL + dy * t
                    if Yk <= Y <= Yk + ht and (best is None or t < best[0]): best = (t, "mur", k, Y - Yk)
            if best is None:
                put(px, x, y, SOUFRE[8] if dy < 0 else SOUFRE[0]); continue
            t, q, k, e = best; X, Y, Z = dx * t, OEIL + dy * t, t
            L = lum(X, Y, Z); th = math.atan2(X, Z - Zc); p = F / t
            if q == "sol": v = .10 + L * .95 + .10 * (bruit(X * 2, Z * 2, 2) - .5) + (.14 if (e - r_(k)) * p * abs(dy) < .8 else 0)
            else:
                arc = th * r_(k + 1); c = (arc / .62) % 1; n = math.floor(arc / .62); u = abs(c - .5) / .5
                w = .16 * (bruit(arc * 1.4, Y * 2.2, 3) - .5) + .06 * (case(n, k) - .5)
                v = .06 + L * .62 + w * (.4 + L)
                if e > ht - 1.3 / p: v += .16
                elif u < .52 and e < .60 * math.sqrt(max(0, 1 - (u / .52) ** 2 * .6)):      # une cellule
                    v = .02 + .10 * L
                    if case(n * 3 + 1, k + 20) > .80: v = .78 - .5 * u
                elif u > .86: v += .07
            put(px, x, y, ton(SOUFRE, min(.93, v)))
    # la colonne des ames, qui monte du fond
    r = random.Random(3); d = ImageDraw.Draw(im)
    for y in range(0, 135):
        demi = 9 + 15 * lisse(40, 134, y) + 9 * lisse(40, 0, y)
        for x in range(round(W / 2 - demi * 2), round(W / 2 + demi * 2) + 1):
            c = W / 2 + 4 * math.sin(y / 15); u = (x + .5 - c) / demi
            n = bruit(u * 1.8 + y / 26, y / 34 + u * .7, 3) + .10 * math.sin(u * 5 + y / 6)
            v = 1.22 - .72 * abs(u) + 1.3 * (n - .5)
            if v > .52: put(px, x, y, ton(SOUFRE, min(1, .62 + .55 * (v - .52))))
    for k in range(16):                               # des ames qui s'y enroulent
        y = r.uniform(4, 128); a = r.uniform(0, 6.28); L = r.uniform(16, 30); R = r.uniform(26, 62) * (.5 + y / 170)
        for i in range(round(L)):
            b = a + i * .045; xx = W / 2 + R * math.cos(b); yy = y + R * .22 * math.sin(b) - i * .12
            
            for jj in range(1 + (i > L - 4)): put(px, round(xx), round(yy) + jj, SOUFRE[8 if i > L - 4 else 6 if i > L / 2 else 5])
    def levre(X): return lev + .5 * (bruit(X * .9, 2, 3) - .5) + .16 * (case(math.floor(X / .33), 3) - .5)
    lum0 = lambda X, z: .52 / (1 + ((X * X) / 5.0 + (z - lev - .4) ** 2 / 3.2))
    def f(X, z, x, y):
        b = levre(X)
        if z > b:
            zz = -(OEIL + .16) / rayon(x, y)[1]
            return None
        w, _, joint = dalles(X, z, .80, .60, 3)
        e = (b - z) * F * OEIL / z / z
        L = lum0(X, z)
        if e < 1.3: return ton(SOUFRE, .82 - .06 * abs(X))
        t = (abs(X) % 1)
        return max(.04, .33 + L + w * (.9 + L) - .10 * lisse(2.4, 1.3, z))
    sol(im, ROC4, f)
    # des chaines de geant, tendues entre les bornes et le gouffre
    def chaine(P, Q, fleche, taille, fond=False):
        n = 200; pts = []
        for i in range(n + 1):
            t = i / n; X, Y, Z = (P[j] + (Q[j] - P[j]) * t for j in range(3)); Y -= fleche * 4 * t * (1 - t)
            pts.append((*ecran(X, Y, Z), F / Z))
        reste = 0; k = 0; L = []
        for i in range(1, n + 1):
            reste += math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1])
            if reste > taille * pts[i][2] * 1.45:
                a = math.atan2(pts[i][1] - pts[i - 1][1], pts[i][0] - pts[i - 1][0]); L.append((pts[i], a, k)); k += 1; reste = 0
        for (x, y, p), a, k in L:
            A = taille * p; Bc = A * (.60 if k % 2 else .24); c, s = math.cos(a), math.sin(a)
            for yy in range(math.floor(y - A - 1), math.ceil(y + A + 1)):
                for xx in range(math.floor(x - A - 1), math.ceil(x + A + 1)):
                    u, v = ((xx - x) * c + (yy - y) * s) / A, (-(xx - x) * s + (yy - y) * c) / Bc
                    q = math.hypot(u, v)
                    if fond and 0 <= yy < H and 0 <= xx < W and yy > 122 and px[xx, yy][:3] in ROC4: continue
                    if q < 1 and (q > .52 or not k % 2):
                        put(px, xx, yy, ton(ROC4, .16 + .20 * (bruit(xx / 3, yy / 3, 2) - .5) + (.42 if (x < W / 2) == (xx > x) and q > .74 else 0)))
    def borne(X, Z, r0, h):
        s = 1 if X > 0 else -1; x0, yb = ecran(X, 0, Z); p = F / Z
        for y in range(max(0, round(yb - h * p)), min(H, round(yb + 2))):
            Y = (yb - y) / p; rr = r0 * p * (1.35 if Y < .10 else 1.18 if Y > h - .12 else 1 - .12 * Y)
            for x in range(round(x0 - rr), round(x0 + rr) + 1):
                u = (x - x0) / rr; v = .20 + .42 * max(0, -u * s) ** 1.5 + .22 * (bruit(x / 6 + X, y / 6, 3) - .5)
                if (Y % .22) * p < 1: v -= .12
                if abs(Y - h * .60) < .05: v = .50 + .3 * -u * s + (.12 if (x // 3) % 3 == 0 else 0)
                if -u * s > 1 - 1.6 / rr: v = .84
                put(px, x, y, ton(ROC4, v))
    for s in (-1, 1):
        chaine((s * 3.0, .78, 5.6), (s * 1.2, -3.0, 14.5), .3, .15, True)
        chaine((s * 3.4, 2.6, 6.2), (s * .9, -1.0, 15), .7, .17, True)
        borne(s * 2.95, 5.35, .27, 1.05)
        chaine((s * 1.98, .50, 3.5), (s * 2.95, .62, 5.3), .22, .085)
        borne(s * 1.98, 3.4, .16, .62)
    return im

SCENES = dict(cite=cite, lac=lac, cendres=cendres, cercles=cercles)
def faire(a):
    n, d = a; im = SCENES[n]().convert("RGB"); im.save(f"{d}/{n}.png"); return n
if __name__ == "__main__":
    d = sys.argv[1]; noms = sys.argv[2:] or list(SCENES)
    with ProcessPoolExecutor(4) as b:
        for n in b.map(faire, [(n, d) for n in noms]): print(n)
