"""Quatre themes possibles pour les Abysses, en maquette : python idees.py <dossier> [nom ...]"""
import math, os, random, sys
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "art_src", "tools"))
from PIL import Image, ImageDraw
from decor_matiere import W, H, bruit, calque, cam, case, put, ramp, rocher, ton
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

def trait(px, pts, ep, couleur):
    """Une ligne epaisse le long de points : ep(t) son demi-diametre, couleur(t, u, x, y) sa couleur, u de -1 a 1 en travers."""
    n = len(pts)
    for i in range(n - 1):
        (x0, y0), (x1, y1) = pts[i], pts[i + 1]
        L = math.hypot(x1 - x0, y1 - y0) or 1e-6
        nx, ny = -(y1 - y0) / L, (x1 - x0) / L
        for k in range(math.ceil(L * 1.6) + 1):
            q = k / (L * 1.6 + 1e-6)
            if q > 1: q = 1
            t = (i + q) / (n - 1); e = ep(t); m = max(1, math.ceil(e * 1.6))
            cx, cy = x0 + (x1 - x0) * q, y0 + (y1 - y0) * q
            for j in range(-m, m + 1):
                u = j / m; x, y = math.floor(cx + nx * e * u), math.floor(cy + ny * e * u)
                c = couleur(t, u, x, y)
                if c: put(px, x, y, c)

def neige(im, rampe, n, g, a=.55):
    """Ce qui flotte dans l'eau."""
    px = im.load(); r = random.Random(g)
    for _ in range(n):
        x, y, q = r.randrange(W), r.randrange(H), r.random()
        put(px, x, y, ton(rampe, a + .3 * q))
        if q > .85: put(px, x + 1, y, ton(rampe, a))

# ============================================================ 1. la cite engloutie
EAU = ramp("0a2036 0d2f4a 11425f 175873 227186 358c97 58aba5 8ccab4 c8e8c8 f3fbdc")
SABLE = ramp("0d2438 12344a 1a475a 285c69 3d7478 5a8d86 7fa794 aac3a2 d5dcb4")
PIERRE = ramp("0b1d30 112b40 1a3c50 294f60 3e6671 5a7f82 7f9c93 aebfa6 dde0bd")
CORAIL = ramp("3a1c3a 6b2a4c a63e58 dc6660 f59a78 ffd2a0")
ALGUE = ramp("08202c 0c3038 134640 1f6048 367f4e 63a255 a3c66a")

def cite():
    im = calque(); px = im.load()
    def eau(x, y):
        d = math.hypot((x - 410) / 330, (y + 34) / 150)
        v = .92 - .72 * d
        a = math.atan2(x - 410, y + 60)                # les rayons qui descendent de la surface
        r = bruit(a * 11 + 4, 1, 3)
        return max(.17, v + (.20 if r > .60 else .09 if r > .52 else 0) * lisse(150, 20, y))
    for y in range(110):
        for x in range(W): put(px, x, y, ton(EAU, eau(x, y), x, y, .2))
    r = random.Random(7); d = ImageDraw.Draw(im)
    for plan, (coul, clair, base, n) in enumerate(((EAU[4], EAU[5], 72, 24), (EAU[3], EAU[5], 80, 15))):   # la ville, au loin
        for _ in range(n):
            x = r.choice((r.uniform(-10, 235), r.uniform(405, W + 10))); w = r.uniform(12, 24) + 9 * plan; h = r.uniform(10, 34) + 7 * plan
            t = base - h; q = r.random()
            if q < .35:                                # un dome
                d.rectangle([x - w / 2, t + w / 2, x + w / 2, 96], fill=coul); d.pieslice([x - w / 2 - 1, t, x + w / 2 + 1, t + w + 2], 180, 360, fill=coul)
                d.line([(x, t - 6), (x, t)], fill=coul)
            elif q < .7:                               # une colonnade
                d.rectangle([x - w, t, x + w, t + 5], fill=coul)
                for k in range(5): d.rectangle([x - w + 2 + k * (2 * w - 7) / 4, t, x - w + 5 + k * (2 * w - 7) / 4, 96], fill=coul)
            else:                                      # une tour cassee
                d.polygon([(x - w / 3, 96), (x - w / 3, t - 4), (x, t + 4), (x + w / 3, t - 10), (x + w / 3, 96)], fill=coul)
            d.line([(x + w / 3, t + 6), (x + w / 3, 90)], fill=clair)
    # le temple, au bout de l'allee
    Z = 13.0; p = F / Z; by = round(cam.y(Z)); cx = W // 2; demi = 88; haut = 50
    for k in range(4): d.rectangle([cx - demi - 14 + 4 * k, by - 3 * k - 2, cx + demi + 14 - 4 * k, by - 3 * k + 1], fill=PIERRE[4 + k % 2]); d.line([(cx - demi - 14 + 4 * k, by - 3 * k - 2), (cx + demi + 14 - 4 * k, by - 3 * k - 2)], fill=PIERRE[7])
    b = by - 11
    d.rectangle([cx - demi + 4, b - haut, cx + demi - 4, b], fill=PIERRE[1])
    d.rectangle([cx - 17, b - 42, cx + 17, b], fill=PIERRE[0])
    for k in range(8):
        x = cx - demi + 9 + k * (2 * demi - 18) / 7
        for yy in range(b - haut, b):
            for xx in range(round(x) - 5, round(x) + 6):
                u = (xx - x) / 5.5
                put(px, xx, yy, ton(PIERRE, .50 + .30 * u - (.12 if (xx - round(x)) % 3 == 0 else 0) + .12 * (bruit(xx / 4, yy / 6, 2) - .5)))
        d.rectangle([x - 7, b - haut, x + 7, b - haut + 3], fill=PIERRE[7])
    t = b - haut
    d.rectangle([cx - demi - 3, t - 8, cx + demi + 3, t - 1], fill=PIERRE[5]); d.line([(cx - demi - 3, t - 8), (cx + demi + 3, t - 8)], fill=PIERRE[8])
    for k in range(17): d.rectangle([cx - demi + 3 + k * 10.6, t - 6, cx - demi + 7 + k * 10.6, t - 3], fill=PIERRE[3])
    d.polygon([(cx - demi - 6, t - 9), (cx - 10, t - 27), (cx + 6, t - 24), (cx + 20, t - 27), (cx + demi + 6, t - 9)], fill=PIERRE[4])
    d.line([(cx + 20, t - 27), (cx + demi + 6, t - 9)], fill=PIERRE[8]); d.line([(cx - demi - 6, t - 9), (cx - 10, t - 27)], fill=PIERRE[6])
    # le sol : une allee dallee que le sable reprend, et les reflets de la surface
    def reseau(X, z):
        X, z = X + .12 * bruit(X * 3, z * 3, 2), z + .12 * bruit(X * 3 + 9, z * 3, 2); i, j = math.floor(X), math.floor(z); a = b_ = 9
        for m in range(i - 1, i + 2):
            for n in range(j - 1, j + 2):
                q = math.hypot(X - m - case(m + 50, n), z - n - case(m + 90, n + 40))
                if q < a: a, b_ = q, a
                elif q < b_: b_ = q
        return b_ - a
    def f(X, z, x, y):
        par = F * OEIL / z / z; loin = lisse(6, 24, z)
        v = .45 + .10 * loin - .17 * lisse(2.5, 1.3, z) - .06 * lisse(1.2, 3, abs(X))
        s = bruit(X * 1.1 + 5, z * 1.0 + 3, 4) + .20 * lisse(.9, 2.0, abs(X)) - .06
        if s < .50:                                    # les dalles
            dz = .55; q = math.floor(z / dz); pos = X / .62 + .5 * (q & 1); k = math.floor(pos)
            ez, ex = (q + 1) * dz - z, min(pos % 1, 1 - pos % 1) * .62
            v += .09 * (case(k, q) - .5) + .10 * (bruit(X * 5, z * 4, 3) - .5) + .02
            if ez * par < 1 or ex * F / z < .7: v -= .13
            elif ez * par < 2: v += .07
        else:
            v += .05 + .10 * (bruit(X * 3, z * 9 + X * 2, 2) - .5) + (.10 if bruit(X * 1.1 + 5, (z - 1.6 / par) + 3, 4) + .20 * lisse(.9, 2.0, abs(X)) - .06 < .50 else 0)
            if math.sin(z * 22 + X * 5 + 5 * bruit(X * 1.5, z * 1.5, 2)) > .72 and z < 7: v -= .055
        if z < 11 and reseau(X * 1.7, z * 1.5) < .05 + .010 * z: v += .10
        return max(.05, v)
    sol(im, SABLE, f, by)
    # les colonnes de l'allee
    def colonne(X, Z, h, g, r0=.24, chapiteau=True):
        x0, yb = ecran(X, 0, Z); p = F / Z; R = r0 * p
        for y in range(max(0, round(yb - h * p - 6)), min(H, round(yb + R * .35))):
            Y = (yb - y) / p
            for x in range(round(x0 - R * 1.5), round(x0 + R * 1.5) + 1):
                rr = R * (1.38 if Y < .10 else 1.2 if Y < .17 else 1.0 - .05 * Y)
                if chapiteau and Y > h - .20: rr = R * (1.02 + 1.9 * (Y - h + .20))
                u = (x + .5 - x0) / rr
                if abs(u) > 1: continue
                bas = -R * .30 * math.sqrt(1 - u * u)
                if yb - y < bas: continue
                if not chapiteau and Y > h - .22 * (bruit(u * 2.2 + g, g, 2) + .4 * u): continue
                if chapiteau and Y > h: continue
                a = math.asin(u); v = .34 + .30 * u + .16 * (bruit(a * 3 + g, Y * 5, 3) - .5)
                if .17 < Y and not (chapiteau and Y > h - .20):
                    c = (a / math.pi * 11) % 1
                    v += -.13 if c < .28 else .06 if c > .75 else 0
                if (Y + g * .1) % .62 < 1.2 / p: v -= .14
                if u > .93 - 1 / rr: v = .78
                m = bruit(x / 9 + g, y / 11, 3)
                if m > .63 - .10 * (Y < .3): put(px, x, y, ton(ALGUE, .30 + .4 * u + 2.2 * (m - .63) + .2 * (bruit(x / 2, y / 2, 1) - .5))); continue
                put(px, x, y, ton(PIERRE, v))
    def algues(X, Z, n, h, g):
        rr = random.Random(g)
        for k in range(n):
            x0, y0 = ecran(X + rr.uniform(-.28, .28), 0, Z + rr.uniform(-.1, .1)); L = h * F / Z * rr.uniform(.55, 1); ph = rr.uniform(0, 6)
            pts = [(x0 + (3 + 9 * t) * math.sin(ph + t * 5) - 3 * math.sin(ph) + 14 * t * t, y0 - L * t) for t in (i / 22 for i in range(23))]
            cl = rr.uniform(-.1, .12)
            trait(px, pts, lambda t: max(.8, (2.6 + 1.6 * math.sin(t * 40)) * (1 - t) ** .5 * 3 / Z ** .6), lambda t, u, x, y: ton(ALGUE, .24 + cl + .5 * t * .8 + .22 * u))
    def corail(X, Z, h, g):
        rr = random.Random(g); x0, y0 = ecran(X, 0, Z); p = F / Z
        def branche(x, y, a, L, e, n):
            x1, y1 = x + math.cos(a) * L, y - math.sin(a) * L
            trait(px, [(x, y), (x1, y1)], lambda t: e * (1 - .25 * t), lambda t, u, xx, yy: ton(CORAIL, .42 + .30 * u + .10 * (5 - n)))
            if n:
                for s in (-1, 1): branche(x1, y1, a + s * rr.uniform(.25, .65), L * rr.uniform(.62, .85), e * .74, n - 1)
        for k in range(3): branche(x0 + (k - 1) * h * p * .12, y0, 1.57 + (k - 1) * .45, h * p * .30, h * p * .055 + .6, 4)
    for Z_, h1, h2 in ((9.4, 2.3, 1.5), (7.0, 1.2, 2.3), (5.15, 2.4, 2.4)):
        colonne(-2.15, Z_, h1, Z_, chapiteau=h1 > 2)
        if Z_ > 6: colonne(2.15, Z_, h2, Z_ + 3, chapiteau=h2 > 2)
        for s, h in ((-1, h1), (1, h2)):
            if h > 2 and Z_ > 9:                       # un morceau d'architrave tient encore
                (xa, ya), (xb, yb) = ecran(s * 2.15, h, Z_), ecran(s * 3.6, h + .26, Z_)
                d.rectangle([min(xa, xb) - 6, yb, max(xa, xb) + 6, ya], fill=PIERRE[4]); d.line([(min(xa, xb) - 6, yb), (max(xa, xb) + 6, yb)], fill=PIERRE[7])
    # le bras d'un colosse, sorti du sable, serre encore son trident
    x0, y0 = ecran(2.72, 0, 5.6)
    hampe = [(x0 - 34 + 5 * t, y0 - 2 - 118 * t) for t in (0, .5, 1)]
    metal = ramp("0d2a36 17464a 2b6a5c 57966c a0c684 e8efb0")
    trait(px, hampe, lambda t: 2.4, lambda t, u, x, y: ton(metal, .45 + .35 * u))
    hx, hy = hampe[-1]
    for s in (-1, 0, 1):
        pts = [(hx, hy + 16), (hx + s * 13, hy + 10), (hx + s * 14, hy - 6), (hx + s * 11, hy - 24 - 5 * (s == 0))] if s else [(hx, hy + 16), (hx, hy - 28)]
        trait(px, pts, lambda t: 2.6 * (1 - .8 * t ** 3) + .5, lambda t, u, x, y: ton(metal, .52 + .35 * u))
    chair = lambda t, u, x, y: ton(PIERRE, .42 + .34 * u + .16 * (bruit(x / 6, y / 6, 3) - .5) - (.16 if abs(bruit(x / 14 + 3, y / 14, 2) - .5) < .02 else 0))
    trait(px, [(x0 + 34, y0 + 8), (x0 + 22, y0 - 26), (x0 - 4, y0 - 54), (x0 - 20, y0 - 66)], lambda t: 19 - 8 * t + 3 * math.sin(t * 3), chair)
    for k in range(4):
        yy = y0 - 78 + k * 7.4
        trait(px, [(x0 - 16, yy), (x0 - 29, yy - 1), (x0 - 38, yy + 1), (x0 - 37, yy + 4)], lambda t: 3.7, lambda t, u, x, y: ton(PIERRE, .55 - .32 * u))
    trait(px, [(x0 - 14, y0 - 72), (x0 - 24, y0 - 86), (x0 - 35, y0 - 84)], lambda t: 4.2, lambda t, u, x, y: ton(PIERRE, .60 - .25 * u))
    rocher(im, x0 + 36, y0 + 12, 44, 15, SABLE, ALGUE, 3, droite=.2, base=.5, couvert=.1)
    # les cotes, plus pres
    for X, Z, l, h, g in ((-2.72, 5.0, 40, 24, 1), (-2.02, 3.75, 36, 17, 5), (1.92, 3.5, 34, 16, 9)):
        x, y = ecran(X, 0, Z); rocher(im, x, y + 3, l, h, PIERRE, ALGUE, g, gauche=0, droite=.2, base=.42, couvert=.5)
    corail(-2.5, 4.7, .55, 4); corail(-1.95, 3.65, .30, 8); corail(1.84, 3.4, .36, 2)
    algues(-2.42, 4.3, 6, .9, 3); algues(1.72, 3.0, 6, .42, 5); algues(-1.6, 2.8, 6, .40, 6)
    rr = random.Random(2)                              # un banc de poissons
    for k in range(46):
        a = rr.gauss(0, 1); x, y = 150 + 34 * a, 34 + 7 * rr.gauss(0, 1) - 5 * a; c = EAU[8 if rr.random() > .5 else 2]
        for i in range(4): put(px, round(x + i), round(y), c)
        put(px, round(x + 5), round(y - 1), c); put(px, round(x + 5), round(y + 1), c); put(px, round(x + 1), round(y + 1), c)
    neige(im, EAU, 90, 5, .5)
    return im

# ============================================================ 2. les grands fonds
NOIR = ramp("03050d 060b17 0a1322 0f1e30 162c40 1f3f52 2f5866")
VASE = ramp("0a0b14 14141f 20202b 2e2d37 403f46 575557 757269 9d9a84 cfcba8")
BOIS = ramp("06080f 0e1018 191a22 28262b 3b3536 534842 6f6151 948468 c2b48c")
LUEUR = ramp("0b2836 0f4a55 14787a 2fb09a 7be3b6 d3ffd8 ffffff")
PEAU = ramp("05060f 0c0d1b 171629 27233a 3d344b 5b4a5c 82696c b69a84")

def fonds():
    im = calque(); px = im.load(); d = ImageDraw.Draw(im); LX, LY = 428, 62      # le leurre
    def lum(x, y): return 1 / (1 + (math.hypot(x - LX, (y - LY) * 1.1) / 46) ** 2)
    for y in range(90):
        for x in range(W):
            put(px, x, y, ton(NOIR, .20 + .62 * lum(x, y) + .22 * (bruit(x / 90, y / 24, 3) - .5) + .10 * lisse(40, 80, y), x, y, .15))
    for plan, (coul, base, am) in enumerate(((NOIR[2], 66, 46), (NOIR[1], 74, 40))):                     # des cheminees de roche
        for x in range(W):
            h = base - am * max(0, bruit(x / (26 + 10 * plan) + 40 * plan, 3, 3) - .42) * 2.4 * lisse(20, 150, abs(x - W / 2))
            for y in range(max(0, round(h)), 92): put(px, x, y, coul)
    gx, gz = 2.35, 7.6                                 # la flaque de lumiere sous le leurre
    ex, ez = -2.3, 5.2                                 # et celle de l'epave
    def f(X, z, x, y):
        par = F * OEIL / z / z
        h = lambda a, b: bruit(a * 1.5 + 3, b * 1.3, 3) * .62
        dn = (h(X, z + .05) - h(X, z) + .7 * (h(X + (.05 if X < .6 else -.05), z) - h(X, z))) * 3
        L = .46 / (1 + ((X - gx) ** 2 + (z - gz) ** 2 * .6) / 3.2) + .24 / (1 + ((X - ex) ** 2 + (z - ez) ** 2) / 2.2) + .15 / (1 + (X * X * .5 + (z - 3.0) ** 2) / 2)
        v = .27 + L * (1 - 1.5 * dn) - .55 * dn + .06 * (bruit(X * 11, z * 7, 2) - .5) - .12 * lisse(2.6, 1.3, z) - .10 * lisse(10, 30, z)
        q = bruit(X * 15, z * 13, 1)
        if q > .90: v += .13                           # des cailloux, leur ombre dessous
        elif bruit(X * 15, (z + 1.6 / par) * 13, 1) > .90: v -= .13
        if (X - ex + .5) ** 2 / 3 + (z - 5.0) ** 2 / .16 < 1 and X < -.7: v -= .12
        return max(.03, v)
    sol(im, VASE, f)
    # l'epave : un galion couche sur le flanc, sa coque ouverte
    c, s = math.cos(.17), math.sin(.17); ox, oy = -52, 113                    # l'arriere, a la quille ; il pique vers la droite
    def ec(a, b): return ox + a * c + b * s, oy + a * s * .55 - b * c
    def bord(a): return (106 if a < 58 else 84 if a < 100 else 60 + 24 * ((a - 180) / 110) ** 2) if a < 290 else 60 + 24
    for y in range(0, 176):
        for x in range(0, 300):
            dx, dy = x - ox, oy - y
            a = (dx * c - dy * s) ; b = (dy * c + dx * s * .55 + 0)
            a = dx - b * s
            if not 0 < a < 292: continue
            q = a / 292; top = bord(a); fond = 34 * max(0, (q - .72) / .28) ** 2
            if not fond - 6 < b < top: continue
            ventre = b / top
            rang = math.floor(b / 6.2); pl = math.floor((a + 31 * case(rang, 3)) / 44)
            v = .30 + .14 * lisse(.2, .75, ventre) + .08 * (case(pl, rang) - .5) + .16 * (bruit(a / 13, b / 2.6, 3) - .5) + .30 * lisse(170, 300, a) * (1 - .4 * ventre)
            if b % 6.2 < 1: v -= .13
            trou = math.hypot((a - 176) / 44, (b - 26) / 20) + .55 * (bruit(a / 9, b / 7, 3) - .5)
            if trou < .82:                             # la breche : les membrures, une lueur dedans
                v = .04; k = (a + b * .15) % 15
                if k < 4: v = .40 - .05 * k + .15 * lisse(150, 200, a)
                elif trou < .55: put(px, x, y, ton(LUEUR, .10 + .22 * (.55 - trou) + .10 * bruit(a / 6, b / 5, 2))); continue
            elif trou < .95: v += .20
            for i in range(6):                         # les sabords
                sa, sb = 74 + i * 34, 48
                if abs(a - sa) < 6 and abs(b - sb) < 5 and trou > .95:
                    v = .02 if abs(a - sa) < 5 and abs(b - sb) < 4 else .52
            if a < 58 and b > 62:                      # le chateau arriere et ses fenetres encore eclairees
                fx, fb = (a - 6) % 17, (b - 66) % 19
                if 2 < fx < 12 and 3 < fb < 14 and a > 6:
                    put(px, x, y, ton(LUEUR, .50 + .32 * (1 - abs(fx - 7) / 5) - (.35 if abs(fx - 7) < .6 or abs(fb - 8) < .6 else 0))); continue
            if top - b < 3.4: v = .66 - (.12 if a % 9 < 1 else 0) + .15 * lisse(180, 292, a)
            if 0 < top - 17 - b < 2.4: v = .52
            m = bruit(x / 8 + 60, y / 8, 3)
            if m > .66: put(px, x, y, ton(VASE, .25 + 1.8 * (m - .66) + .2 * lisse(150, 292, a))); continue
            put(px, x, y, ton(BOIS, v))
    bois = lambda t, u, x, y: ton(BOIS, .36 + .30 * u + .14 * (bruit(x / 3, y / 9, 2) - .5))
    trait(px, [ec(286, 76), ec(352, 118)], lambda t: 3.6 - 2 * t, bois)       # le beaupre
    for a, L, p_ in ((92, 92, 10), (196, 58, 16)):                           # les mats, le second casse
        x, y = ec(a, 62); trait(px, [(x, y), (x + p_, y - L)], lambda t: 4.2 - 1.5 * t, bois)
        trait(px, [(x + p_ * .55 - 36, y - L * .56 - 5), (x + p_ * .55 + 38, y - L * .56 + 8)], lambda t: 1.9, bois)
        for k in range(26):                            # une voile en lambeaux
            xx = x + p_ * .55 - 30 + k * 2.4; L2 = 28 * bruit(k / 3.2, a, 2) ** 1.3 + 2
            for j in range(round(L2)): put(px, round(xx + 2.5 * math.sin(j / 7)), round(y - L * .56 - 3 + k * .45 + j), VASE[3 if (k + j // 5) % 5 else 2]); put(px, round(xx + 1 + 2.5 * math.sin(j / 7)), round(y - L * .56 - 3 + k * .45 + j), VASE[3])
        for q in (-44, 46): d.line([(x + p_ * .8, y - L * .8), (x + q, y + 5)], fill=BOIS[3])
    # le predateur : une baudroie geante, que son propre leurre eclaire
    cx, cy, rx, ry = 584, 70, 112, 60
    def eclaire(x, y): return .95 / (1 + (math.hypot(x - LX, y - LY) / 74) ** 2.2)
    for y in range(0, 150):
        for x in range(440, W):
            u, v_ = (x - cx) / rx, (y - cy) / (ry * (1 if y < cy else .92)); q = u * u + v_ * v_
            if q > 1 + .10 * (bruit(math.atan2(v_, u) * 6, 2, 2) - .5): continue
            nz = math.sqrt(max(0, 1 - q)); E = eclaire(x, y)
            v = .13 + E * (.55 + .55 * max(0, -u) + .2 * nz) + .20 * (bruit(x / 7, y / 6, 3) - .5) * (.4 + E)
            if q > .93: v = max(v, .34 + .3 * E)
            hy = (y - 78) / 34; mu = (x - 478) / 86        # la gueule ouverte
            if abs(hy) < 1 and x < 556 and abs(hy) < math.sqrt(max(0, 1 - max(0, mu) ** 2)):
                v = .02 + .10 * lisse(520, 474, x)
                if abs(hy) > .90: v = .42 + .4 * E
            put(px, x, y, ton(PEAU, v))
    r = random.Random(6)
    for k in range(13):                                # les dents
        mu = k / 13; x = 478 + mu * 70; hh = 34 * math.sqrt(1 - (mu * .82) ** 2)
        for s_ in (-1, 1):
            L = r.uniform(11, 25) * (1 - .45 * mu); y0 = 78 + s_ * hh; x_ = x + r.uniform(-2, 2) + 3 * s_
            trait(px, [(x_, y0), (x_ - 2, y0 - s_ * L * .6), (x_ + 1.5, y0 - s_ * L)], lambda t: 2.2 * (1 - t) + .45, lambda t, u, xx, yy: ton(LUEUR if t > 2 else VASE, .98 - .38 * mu - .25 * max(0, u)))
    for y in range(-9, 10):                            # l'oeil
        for x in range(-9, 10):
            q = math.hypot(x, y)
            if q < 8.5: put(px, 536 + x, 32 + y, PEAU[0] if q > 6.6 else LUEUR[0] if math.hypot(x + 1, y) < 2.6 else ton(LUEUR, .74 - .05 * q))
    put(px, 533, 29, LUEUR[6]); put(px, 534, 29, LUEUR[6])
    trait(px, [(530, 16), (506, 2), (470, 2), (442, 18), (430, 42), (LX, LY - 7)], lambda t: 3 - 1.9 * t, lambda t, u, x, y: ton(PEAU, .40 + .42 * t - .2 * u))
    for k in range(7): trait(px, [(560 + k * 13, 20 + abs(k - 3) * 1.5), (566 + k * 14, -2)], lambda t: 1.3, lambda t, u, x, y: PEAU[4])
    for y in range(-12, 13):
        for x in range(-12, 13):
            q = math.hypot(x, y)
            if q < 6.5: put(px, LX + x, LY + y, ton(LUEUR, 1 - .06 * q))
            elif q < 11 and bruit(math.atan2(y, x) * 5, 3, 2) > .3 + .05 * (q - 6): put(px, LX + x, LY + y, LUEUR[3])
    # des meduses, au loin
    for x, y, t in ((262, 30, 8), (302, 52, 5), (372, 24, 6), (338, 40, 4), (240, 58, 4), (404, 88, 4)):
        for yy in range(-t, 1):
            for xx in range(-t, t + 1):
                q = math.hypot(xx, yy * 1.15)
                if q <= t: put(px, x + xx, y + yy, ton(LUEUR, .72 if q > t - 1.5 else .30 + .03 * abs(xx)))
        for k in range(-t + 1, t, 2):
            for j in range(round(t * (1.3 + .8 * case(k + 20, x)))): put(px, round(x + k + 1.5 * math.sin(j / 2.6 + k)), y + 1 + j, LUEUR[2 if j < t else 1])
    # le premier plan : des roches, une ancre, un canon, des vers tubicoles
    for X, Z, l, h, g in ((-1.98, 3.7, 40, 17, 3), (2.75, 5.2, 46, 20, 4), (1.9, 3.4, 36, 16, 6)):
        x, y = ecran(X, 0, Z); rocher(im, x, y + 3, l, h, VASE[:7], VASE, g, gauche=.2 if X > 0 else 0, droite=.18 if X < 0 else 0, base=.36, couvert=0)
    def vers(X, Z, n, g):
        rr = random.Random(g)
        for k in range(n):
            x, y = ecran(X + rr.uniform(-.2, .2), 0, Z); L = rr.uniform(.12, .42) * F / Z; pn = rr.uniform(-6, 6)
            trait(px, [(x, y), (x + pn * .3, y - L * .5), (x + pn, y - L)], lambda t: 2.1, lambda t, u, xx, yy: ton(VASE, .62 + .28 * u))
            trait(px, [(x + pn, y - L), (x + pn * 1.2, y - L - 7)], lambda t: 3.2 - 1.6 * t, lambda t, u, xx, yy: ton(CORAIL, .32 + .35 * u + .2 * t))
    vers(2.42, 4.6, 12, 3); vers(-1.72, 3.2, 8, 5)
    x, y = ecran(1.44, 0, 2.85)                         # l'ancre, plantee de biais
    fer = lambda t, u, xx, yy: ton(BOIS, .48 - .3 * u + .2 * (bruit(xx / 3, yy / 3, 2) - .5))
    trait(px, [(x - 2, y - 3), (x + 23, y - 62)], lambda t: 3.6, fer); trait(px, [(x + 6, y - 55), (x + 37, y - 43)], lambda t: 3, fer)
    trait(px, [(x - 27, y - 20), (x - 17, y - 4), (x - 2, y - 1), (x + 14, y + 3), (x + 28, y - 4)], lambda t: 4.4 - 5 * abs(t - .5) * .8, fer)
    for k in range(40): a = k / 40 * 6.3; put(px, round(x + 26 + 6 * math.cos(a)), round(y - 68 + 6 * math.sin(a)), BOIS[7]); put(px, round(x + 26 + 5 * math.cos(a)), round(y - 68 + 5 * math.sin(a)), BOIS[5])
    neige(im, VASE, 170, 4, .45)
    return im

# ============================================================ 3. le gouffre
ROC = ramp("0b0a16 171426 252037 362e4a 4b3f5e 655472 866f86 ae949c dcc4b2")
CRI = ramp("2a0f4a 4c1a78 7c2fa8 b553d0 e28ae8 fbd0f6 ffffff")
CHUTE = ramp("0e1a30 163250 235a78 3f8ea0 7cc6c4 c8f0e2 ffffff")

def gouffre():
    im = calque(); px = im.load(); lev = 4.75
    for y in range(150):
        for x in range(W):
            v = .30 + .34 * lisse(150, 30, y) * math.exp(-((x - 300) / 120) ** 2) + .14 * (bruit(x / 60, y / 30, 3) - .5)
            put(px, x, y, ton(CHUTE, v * .75))
    for plan, (demi, clair, g) in enumerate(((66, .36, 3), (120, .27, 7), (188, .19, 11))):    # les parois, plan par plan
        for y in range(150):
            for s in (-1, 1):
                b = demi + 34 * (bruit(y / 34 + g, s * 5 + g, 3) - .5) + 16 * (case(math.floor(y / 13 + g), g + s) - .5) - .16 * (y - 60) * (1 if y > 60 else .2)
                for x in (range(0, max(0, round(300 - b))) if s < 0 else range(min(W, round(300 + b)), W)):
                    e = abs(x - 300) - b
                    st = bruit(x / 40, y / 5 + 1.6 * bruit(x / 30, 3, 2), 2)
                    v = clair + .20 * (st - .5) + .14 * (bruit(x / 8, y / 16, 3) - .5) + (.24 if e < 1.4 else .10 if e < 5 else 0) - .10 * lisse(60, 150, y) - (.12 if bruit(x / 7 + g, y / 40, 2) < .30 else 0)
                    put(px, x, y, ton(ROC, v))
        if plan < 2:                                   # les chutes, entre deux plans
            for x0, w, g2 in (((262, 9, 1), (336, 13, 2)) if plan == 0 else ((196, 15, 3), (424, 10, 4))):
                for y in range(0, 150):
                    for x in range(round(x0 - w), round(x0 + w) + 1):
                        u = (x - x0) / w; e = bruit(x / 1.7, y / 26 + g2, 3)
                        if abs(u) > .80 + .5 * (bruit(y / 9, x0, 2) - .5): continue
                        put(px, x, y, ton(CHUTE, .52 + .85 * (e - .5) + .16 * (1 - abs(u)) - .30 * lisse(70, 150, y)))
    def levre(X): return lev + .55 * (bruit(X * .8 + 4, 2, 3) - .5) + .18 * (case(math.floor(X / .30), 3) - .5) + .10 * abs(X)
    sources = ((-2.4, 4.4, .42), (2.45, 4.2, .42), (-1.95, 3.3, .18), (1.8, 3.0, .18))
    def f(X, z, x, y):
        b = levre(X)
        if z > b: return None
        par = F * OEIL / z / z; e = (b - z) * par
        L = .26 * math.exp(-((X + .1) / 1.5) ** 2) * lisse(2.0, 4.6, z)
        if e < 1.4: return ton(ROC, .82 - .10 * abs(X))
        n = bruit(X * 1.3 + 8, z * 1.2, 4); n2 = bruit(X * 1.3 + 8, (z - 1.8 / par) * 1.2, 4)
        v = .39 + L + .24 * (n - .5) + .12 * (bruit(X * 6, z * 5, 3) - .5) - .16 * lisse(2.7, 1.3, z)
        q, q2 = math.floor(n * 8), math.floor(n2 * 8)
        if q > q2: v += .10
        elif q < q2: v -= .10
        if abs(bruit(X * 1.0 + 70, z * 1.1, 4) - .5) < .0035 * z: v -= .15
        cr = sum(k / (1 + ((X - a) ** 2 + (z - c) ** 2) * 2.6) for a, c, k in sources)
        mare = bruit(X * .9 + 31, z * 1.5 + 4, 3)      # des flaques, qui rendent la lueur des chutes
        if mare > .68: return ton(CHUTE, .24 + .5 * L + .35 * (bruit(X * 2, z * 14, 2) - .5) + (.28 if bruit(X * .9 + 31, (z + 1.4 / par) * 1.5 + 4, 3) < .68 else 0))
        if cr > .11:
            t = (.5 * v + cr * .8)
            return tuple(round(a * (1 - min(.7, cr * 1.3)) + b_ * min(.7, cr * 1.3)) for a, b_ in zip(ton(ROC, v + .08), ton(CRI, t)))
        return max(.05, v)
    sol(im, ROC, f, 118)
    # un pont casse, qui part de la corniche
    for s, X0, Z0, Z1 in ((1, -.95, 4.6, 7.4),):
        for i in range(240, -1, -1):
            z = Z0 + (Z1 - Z0) * i / 240
            if i > 214 - 22 * case(i // 9, 2): continue
            (xa, ya), (xb, yb) = ecran(X0 - .42, .0, z), ecran(X0 + .42, 0, z); ep = .24 * F / z
            for x in range(round(xa), round(xb) + 1):
                u = (x - xa) / (xb - xa); k = math.floor((z + .08 * math.sin(u * 9)) / .26)
                put(px, x, round(ya), ton(ROC, .50 + .12 * (case(k, math.floor(u * 3)) - .5) + .10 * (bruit(u * 5, z * 5, 2) - .5) - (.16 if z % .26 < .03 else 0)))
                if i in (0, 1) or i > 200:
                    for j in range(round(ep)): put(px, x, round(ya) + j + 1, ton(ROC, .20)) if i > 200 else None
            for x in (xa, xb):
                if i % 34 < 4:
                    for j in range(round(.26 * F / z)): put(px, round(x), round(ya) - j, ROC[6 if j % 5 else 3])
    # les cristaux
    def cristal(x, y, L, w, a, g):
        ca, sa = math.cos(a), math.sin(a); R = random.Random(g); k = R.uniform(-.25, .25)
        for yy in range(max(0, math.floor(y - L - w)), min(H, math.ceil(y + w)) + 1):
            for xx in range(math.floor(x - L - w), math.ceil(x + L + w) + 1):
                t = (xx - x) * ca - (yy - y) * sa; u = ((xx - x) * sa + (yy - y) * ca) / w
                if not -2 < t < L: continue
                lim = 1 if t < L * .74 else (L - t) / (L * .26)
                if abs(u) > lim: continue
                kk = k * lim
                v = (.62 if u < kk else .34) + .24 * t / L + .12 * (bruit(xx / 5, yy / 9 + g, 2) - .5)
                if abs(u - kk) * w < .8 or lim - abs(u) < 1.2 / w: v = .86 if u < kk + .1 else .55
                put(px, xx, yy, ton(CRI, v))
    def bouquet(X, Z, n, h, g):
        R = random.Random(g); x, y = ecran(X, 0, Z); p = F / Z; L = []
        for k in range(n):
            a = 1.57 + (k - (n - 1) / 2) / n * 1.9 + R.uniform(-.1, .1); L.append((abs(a - 1.57), a, h * p * R.uniform(.6, 1) * (1 - .35 * abs(a - 1.57)), R.uniform(.05, .09) * p))
        for i, (_, a, l, w) in enumerate(sorted(L, reverse=True)): cristal(x + math.cos(a) * w * 2, y, l, w * min(1, h + .3), a, g + i)
        rocher(im, x, y + 5, h * p * .52, h * p * .20, ROC, ROC, g, gauche=.1, droite=.1, base=.34, couvert=0)
    bouquet(-2.35, 4.75, 7, 1.05, 4); bouquet(2.42, 4.6, 7, 1.15, 9)
    bouquet(-1.92, 3.55, 5, .40, 14); bouquet(1.78, 3.25, 5, .42, 19)
    for k in range(34):                                # les stalactites
        x = W * case(k, 5); L = 10 + 40 * case(k, 9) * lisse(60, 260, abs(x - 300)) + 6; w = 3 + 6 * case(k, 11)
        for y in range(round(L)):
            for xx in range(round(x - w * (1 - y / L)), round(x + w * (1 - y / L)) + 1): put(px, xx, y, ton(ROC, .10 + .16 * (xx < x) + .1 * y / L))
    R = random.Random(9)
    for k in range(70):
        x, y = R.randrange(W), R.randrange(130); put(px, x, y, CRI[4 if R.random() > .5 else 3])
    return im

# ============================================================ 4. l'autre cote
ASTRE = ramp("05040f 0a0820 150e36 27154f 431f6a 6d2f80 a44a8c d97d98 f7bfae fff3d6")
MIROIR = ramp("06050f 0c0a1e 16122f 231c43 352a59 4d3d72 6c588c 9682a6 cbb8c4")
CHAIR = ramp("07060f 100d1c 1c1730 2d2446 45325c 634670 8b6383 bd8d97 eec8ac")
OR = ramp("2a1420 5a2a20 95501f d08a2c f3c552 fff0a8")

def ciel4(x, y):
    dx, dy = (x - 420) / 150, (y - 18) / 40            # une galaxie, vue de biais
    q = math.hypot(dx, dy); a = math.atan2(dy, dx)
    bras = .5 + .5 * math.cos(2 * a - 5.2 * math.log(q + .12))
    v = .22 + .75 * math.exp(-q * 2.6) + .48 * bras * math.exp(-q * 1.05) + .34 * (bruit(x / 46 + 5, y / 17, 4) - .5)
    return v

def ailleurs():
    im = calque(); px = im.load(); R = random.Random(12); d = ImageDraw.Draw(im)
    for y in range(62):
        for x in range(W): put(px, x, y, ton(ASTRE, ciel4(x, y), x, y, .2))
    for _ in range(230):
        x, y = R.randrange(W), R.randrange(60); put(px, x, y, ASTRE[9 if R.random() > .7 else 7])
    tent = []
    def f(X, z, x, y):                                 # une eau noire et lisse, qui rend le ciel
        r = math.hypot(X, z - 1.46); onde = math.sin(r * 15) * math.exp(-r * .55)
        yb = 60 + (60 - y) * .0 + (y - 60) * .62
        dx = 5 * (bruit(X * 3, z * 7, 2) - .5) * (1 + 3 / z) + 7 * onde
        v = ciel4(x + dx * 2, 60 - yb + 60 if yb < 118 else 2 + 8 * bruit(x / 30, y / 30, 2))
        v = .20 + .52 * v * lisse(300, 60, y) + .13 * lisse(3.2, 1.8, z) * lisse(1.2, 1.9, z) + .11 * (bruit(X * 1.1 + 3, z * 1.0, 4) - .5) * 1.6
        if onde > .30: v += .10
        elif onde < -.34: v -= .07
        if z > 40: v += .15
        return max(.05, v)
    sol(im, MIROIR, f)
    for _ in range(120):                               # les etoiles s'y mirent
        y = round(62 + 180 * R.random() ** 1.6); x = R.randrange(W)
        for k in range(1 + (y > 120)): put(px, x, y + k, MIROIR[7])
    # l'oeil, a demi leve sur l'horizon
    cx, cy, rx, ry = 176, 60, 104, 48
    for y in range(8, 100):
        for x in range(cx - rx - 14, cx + rx + 15):
            u, v_ = (x - cx) / rx, (y - cy) / ry; refl = y > 60
            if refl: v_ = -(y - 60) * 1.35 / ry; u += .02 * math.sin(y * 1.7)
            lim = (1 - abs(u) ** 2.0); vv = -v_
            if abs(u) >= 1.09 or vv < 0: continue
            pau = (1 - (abs(u) / 1.09) ** 2) * 1.0 + .0
            if vv > pau: continue
            ouv = lim * .74
            if vv > ouv:                               # la paupiere
                q = (vv - ouv) / max(.02, pau - ouv)
                v = .28 + .34 * q + .20 * (bruit(u * 9, q * 3, 3) - .5) - (.14 if abs(q - .45) < .10 else 0) + (.2 if q > .86 else 0)
                c = CHAIR
            else:
                X, Y = u * rx, vv * ry - 6; ri = math.hypot(X, Y)
                if ri < 33:
                    a = math.atan2(Y, X); fil = bruit(a * 12, ri / 12, 2)
                    fente = abs(X) < 5.5 * math.sqrt(max(0, 1 - ((Y - 4) / 31) ** 2))
                    v = 0 if fente else .98 - .017 * ri + .55 * (fil - .5) - (.5 if ri > 30 else 0); c = OR
                    if fente: v = 0; c = ASTRE
                else: v = .80 - .35 * abs(u) - .24 * lisse(.55, .74, vv / max(.05, lim)) - (.18 if abs(bruit(u * 7 + 3, vv * 6, 3) - .5) < .025 else 0); c = CHAIR
            if refl: v = v * .60;
            if refl and bruit(x / 14, y / 1.6, 2) > .60: continue
            put(px, x, y, ton(c, v))
    for k in range(5): put(px, 190 + k, 24, OR[5]); put(px, 191 + k, 25, OR[5])
    # des tentacules colossaux
    def tentacule(pts, e0, g, sens):
        fin = []
        for i in range(len(pts) - 1):                  # une courbe de Catmull-Rom
            p = [pts[max(0, i - 1)], pts[i], pts[i + 1], pts[min(len(pts) - 1, i + 2)]]
            for k in range(12):
                t = k / 12; fin.append(tuple(.5 * (2 * p[1][j] + (p[2][j] - p[0][j]) * t + (2 * p[0][j] - 5 * p[1][j] + 4 * p[2][j] - p[3][j]) * t * t + (3 * p[1][j] - p[0][j] - 3 * p[2][j] + p[3][j]) * t ** 3) for j in (0, 1)))
        def coul(t, u, x, y):
            u *= sens; e = e0 * (1 - t) ** .8
            v = .30 + .28 * u + .20 * (bruit(x / 6 + g, y / 6, 3) - .5)
            if u > .28 and e > 3:                      # les ventouses
                c = (t ** .8 * 26) % 1; q = math.hypot((c - .5) * 2.3, (u - .66) / .30)
                v = .86 if .62 < q < 1 else .30 if q <= .62 else v + .10
            if abs(u) > 1 - 1.3 / max(1.4, e): v = .70 if u < 0 else .5
            return ton(CHAIR, v)
        trait(px, fin, lambda t: max(.8, e0 * (1 - t) ** .8), coul)
        x, y = pts[0]
        for k in range(3):
            for i in range(200):
                a = i / 200 * 6.283; put(px, round(x + (e0 * 1.25 + 6 * k) * math.cos(a)), round(y + (e0 * .26 + 1.8 * k) * math.sin(a)), MIROIR[6 - k])
    tentacule([(470, 74), (478, 44), (498, 20), (520, 16), (528, 30), (518, 38)], 7, 2, 1)
    tentacule([(392, 70), (388, 50), (396, 34), (408, 30)], 4, 5, 1)
    tentacule([(28, 84), (22, 50), (40, 18), (66, 14), (74, 32), (62, 40)], 10, 7, 1)
    tentacule([(590, 126), (606, 78), (584, 34), (546, 22), (530, 46), (548, 62), (562, 52)], 19, 9, -1)
    # des pierres qui ne tombent plus, un arc de porte sur l'une d'elles
    def ile(x, y, l, h, g):
        for xx in range(round(x - l), round(x + l) + 1):
            u = (xx - x) / l; bas = h * (1 - abs(u) ** 1.5) * (.55 + .8 * bruit(xx / 6, g, 3)); haut = 3 * bruit(xx / 9, g + 3, 2) * (1 - u * u)
            for yy in range(round(y - haut), round(y + bas) + 1):
                q = (yy - y) / h
                put(px, xx, yy, ton(CHAIR, .72 if yy - y + haut < 1.2 else .40 - .24 * q + .15 * (u > 0) + .22 * (bruit(xx / 5, yy / 8, 3) - .5)))
    ile(322, 27, 15, 13, 3); ile(356, 44, 8, 8, 5); ile(292, 46, 6, 6, 8)
    pierre = lambda t, u, x, y: ton(CHAIR, .50 - .3 * u + .15 * (bruit(x / 3, y / 3, 2) - .5))
    for X, Z, h, g, pen in ((-2.42, 5.1, .95, 5, -.08), (-1.93, 3.75, .55, 3, .10), (1.68, 3.05, .42, 7, .16)):       # des steles
        x0, y0 = ecran(X, .05, Z); p = F / Z; w = .15 * p * (1 + .3 * h)
        for yy in range(round(y0 - h * p), round(y0) + 1):
            q = (y0 - yy) / (h * p); c = x0 + pen * (y0 - yy)
            for xx in range(round(c - w), round(c + w) + 1):
                u = (xx - c) / w
                if q > 1 - .13 * (bruit(u + g, g, 2) + .5 * u + .3) or q < .10 * bruit(u * 2 + g, 4, 2): continue
                v = .38 + .17 * u + .20 * (bruit(xx / 6, yy / 8 + g, 3) - .5)
                ry = (q * h * 5.2) % 1; m = case(math.floor(q * h * 5.2), g)
                if abs(u) < .55 and .12 < q < .85 and .18 < ry < .82:
                    r_ = math.hypot(u * 1.2, ry - .5)
                    if (abs(r_ - .27) < .07 or r_ < .08) if m < .5 else (abs(abs(u) - (ry - .15) * .7) < .10): put(px, xx, yy, OR[4]); continue
                if 1 - abs(u) < 1.4 / w: v = .74 if u > 0 else .18
                put(px, xx, yy, ton(CHAIR, v))
        for i in range(160):
            a = i / 160 * 6.283; put(px, round(x0 + w * 1.5 * math.cos(a)), round(y0 + 7 + w * .22 * math.sin(a)), MIROIR[6])
    return im

SCENES = dict(cite=cite, fonds=fonds, gouffre=gouffre, ailleurs=ailleurs)
def faire(a):
    n, d = a; im = SCENES[n]().convert("RGB"); im.save(f"{d}/{n}.png"); return n
if __name__ == "__main__":
    d = sys.argv[1]; noms = sys.argv[2:] or list(SCENES)
    with ProcessPoolExecutor(4) as b:
        for n in b.map(faire, [(n, d) for n in noms]): print(n)
