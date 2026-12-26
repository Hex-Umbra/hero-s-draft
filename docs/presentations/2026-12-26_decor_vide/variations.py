"""Quatre variations du Vide blanc, en maquette : python variations.py <dossier> [nom ...]

Part de la maquette « les ombres restees » (../2026-12-26_theme_vide/idees.py), dont il reprend les outils."""
import importlib.util, math, os, random, sys
from concurrent.futures import ProcessPoolExecutor
ICI = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location("vide_idees", os.path.join(ICI, "..", "2026-12-26_theme_vide", "idees.py"))
v0 = importlib.util.module_from_spec(_s); _s.loader.exec_module(v0)
from PIL import Image, ImageDraw, ImageOps
from decor_matiere import W, H, bruit, calque, case, put, ramp, ton
from decor_interieur import F, OEIL, ecran, rayon
lisse, sol, calques, pin, fine, fondre, BLANC, ENCRE = v0.lisse, v0.sol, v0.calques, v0.pin, v0.fine, v0.fondre, v0.BLANC, v0.ENCRE
PLATRE = fine(ramp("7d879b a3adbe c4ccd8 dde2e8 eff1f2 fbfbf8 ffffff"), 3)
VERT = ramp("12262c 1c3f3c 2a5f4c 3f7f50 6da25a a9c86c")

def objets(cle):
    """Les objets des cinq lieux, sans leur ombre ni leur reflet : image, et hauteur en rayons de l'arc."""
    c, d, e, a = calques("cim", cle), calques("donjon", cle), calques("enfers", cle), calques("abysses", cle)
    def coupe(ims, cadre):
        o = calque()
        for i in ims: o.alpha_composite(i)
        o = o.crop(cadre); return o.crop(o.getbbox())
    return dict(abbaye=coupe((c[3], c[4]), (206, 0, 436, 134)), pilier=coupe((c[16],), (40, 0, 101, 164)), croix=coupe((c[7],), (150, 88, 190, 136)),
                donjon=coupe((d[15],), (481, 0, 560, 166)), crane=coupe((e[37],), (0, 0, 200, 126)), main=coupe((e[40],), (513, 40, 640, 146)),
                stele=coupe((a[13],), (32, 38, 104, 118)), tentacule=coupe((a[12],), (520, 15, 640, 118)),
                pin=pin(200, VERT, (74, 50, 44), 5), pin2=pin(200, VERT, (74, 50, 44), 11), pin3=pin(200, VERT, (74, 50, 44), 8))

class Pose:
    """Un objet debout : son image a sa taille, son pied au sol, et l'ombre qu'il jette vers le joueur."""
    def __init__(self, O, nom, x, Z, h, k=1.6, miroir=False, biais=.10):
        im = O[nom]; self.nom, self.Z, self.h, self.k, self.biais = nom, Z, h, k, biais
        if miroir: im = ImageOps.mirror(im)
        e = h * F / Z / im.height; self.im = im.resize((max(2, round(im.width * e)), max(2, round(im.height * e))), Image.NEAREST)
        self.X = (x - W / 2) * Z / F; self.x, self.y = x, ecran(0, 0, Z)[1]; self.a = self.im.getchannel("A").load()
    def ombre(self, X, z):
        q = (self.Z - z) / self.k
        if not 0 <= q < self.h: return None
        w, h = self.im.size; u = (X - self.X + self.biais * (self.Z - z)) / self.h * h + w / 2; v = h - 1 - q / self.h * h
        return q / self.h if 0 <= u < w and 0 <= v < h and self.a[int(u), int(v)] > 127 else None
    def peindre(self, im, couleur):
        """couleur(rgb, x, y, i, j, w, h) donne la couleur d'un pixel, ou None."""
        px, s = im.load(), self.im.load(); w, h = self.im.size; x0, y0 = round(self.x - w / 2), round(self.y - h)
        for j in range(h):
            for i in range(w):
                if s[i, j][3] > 127 and (c := couleur(s[i, j][:3], x0 + i, y0 + j, i, j, w, h)): put(px, x0 + i, y0 + j, c)

def lum(c): return (.30 * c[0] + .59 * c[1] + .11 * c[2]) / 255
def cadran(ims):
    """La clarte de chaque objet, etalee de 0 a 1 : une matiere sombre fait un platre aussi net qu'une claire."""
    r = {}
    for p in ims:
        v = sorted(lum(c) for c in p.im.getdata() if c[3] > 127); r[p] = (v[len(v) // 25], v[-1 - len(v) // 25])
    return r

def ciel_blanc(im, a=.80):
    px = im.load()
    for y in range(64):
        for x in range(W): put(px, x, y, ton(BLANC, a + .16 * lisse(0, 60, y) + .10 * (bruit(x / 120, y / 16, 3) - .5)))

def poussiere(X, z):
    n = bruit(X * 1.2 + 9, z * 1.6, 4); r = math.sin(z * 9 + X * 1.3 + 7 * bruit(X * .7, z * .8, 3))
    return .93 - .30 * lisse(2.4, 1.2, z) + .05 * lisse(8, 40, z) + .16 * (n - .5) - (.09 if r > .80 and z < 14 else 0) + (.05 if r < -.82 else 0)

def dechirure(im, cx, l, pied, haut=0):
    """La fente noire, debout dans le ciel."""
    px = im.load()
    for y in range(haut, pied + 1):
        q = 1 - (pied - y) / (pied + 26); f = lisse(pied, pied - 16, y) * (lisse(haut - 1, haut + 14, y) if haut else 1)
        m = cx + 10 * (bruit(y / 24, 8, 2) - .5); e = l * (.35 + .65 * math.sin(math.pi * min(1, max(0, q)))) * f
        a, b = m - e + 8 * f * (bruit(y / 7, 3, 3) - .5), m + e + 8 * f * (bruit(y / 7, 5, 3) - .5)
        for x in range(round(a) - 2, round(b) + 3): put(px, x, y, ton(ENCRE, .02 + .10 * bruit(x / 9, y / 5, 3)) if a <= x <= b else BLANC[1] if x < a else BLANC[7])

def eclats(im, cx, cy, n, g, l=74, couleurs=ENCRE[2:4]):
    R, d = random.Random(g), ImageDraw.Draw(im)
    for _ in range(n):
        r, a = R.uniform(18, l), R.uniform(0, 6.28); x, y, t = cx + r * math.cos(a), cy + r * .45 * math.sin(a), R.uniform(1, 4.2) * (1.2 - r / l * .9)
        if y < 57: d.polygon([(x - t, y), (x + t * .3, y - t * 1.3), (x + t, y + t * .5)], fill=R.choice(couleurs))

# ============================================================ 1. les statues : tout est encore la, blanc sur blanc
def statues():
    O = objets("statues"); im = calque(); ciel_blanc(im, .70); dechirure(im, 400, 6, 66)
    P = [Pose(O, "pin", 236, 12.0, 1.7, 3.6), Pose(O, "pin3", 200, 10.8, 1.5, 3.4), Pose(O, "pin2", 270, 11.2, 1.3, 3.6), Pose(O, "abbaye", 484, 10.0, 1.45, 3.9),
         Pose(O, "croix", 356, 7.4, .62, 4.6), Pose(O, "crane", 82, 6.6, 1.20, 2.4), Pose(O, "donjon", 594, 5.2, 1.6, 1.9), Pose(O, "tentacule", 46, 3.9, .80, 1.9, True)]
    def f(X, z, x, y):
        for p in reversed(P):
            q = p.ombre(X, z)
            if q is not None: return ton(ENCRE, .24 + .42 * q + .20 * (bruit(X * 1.2, z * 1.6, 4) - .5) + .20 * lisse(5, 12, z))
        return ton(BLANC, max(.1, poussiere(X, z)))
    sol(im, BLANC, f); platre(im, P); return im

def platre(im, P, force=0, tient={}):
    """Les statues : leur matiere, blanche, et leur haut qui s'efface. force creuse leurs ombres propres."""
    K = cadran(P); px = im.load(); R = random.Random(5)
    for g, p in enumerate(P):
        a, b = K[p]; use = .62 if p.nom in ("abbaye", "donjon", "pin", "pin2", "pin3") else .30
        use = tient.get(p.nom, use)
        def coul(c, x, y, i, j, w, h):
            t = 1 - j / h; r = t - use + .55 * (bruit(x / 7 + g, y / 7, 3) - .5) + .30 * (i / w - .5)     # le blanc efface par le haut
            if r > .30: return None
            q = min(1, max(0, (lum(c) - a) / (b - a + .001)))
            if r > .20: return PLATRE[-1] if case(x, y) > .4 else None
            bord = p.a[i - 1, j] < 128 if i else 1; bord2 = p.a[i + 1, j] < 128 if i < w - 1 else 1
            return ton(PLATRE, .12 - force + (.80 + force) * q ** .75 + (.10 if bord2 else -.22 if bord else 0) + .16 * lisse(5, 13, p.Z) * (1 - q))
        p.peindre(im, coul)
        w, h = p.im.size
        for _ in range(round(w * .5)):                  # ce qu'il perd s'envole
            put(px, round(p.x + R.uniform(-.5, .7) * w), round(p.y - h * R.uniform(use, 1.15)), PLATRE[R.choice((2, 5, 7))])

# ============================================================ 2. la coulee : le blanc descend sur ce qui reste
SOLS = dict(foret=ramp("16302c 23493a 3a6a44 5d8a4c"), cim=ramp("22343f 34505a 4d6f75 6f928f"), donjon=ramp("2a1c20 5a3326 8a4e2e"), enfers=ramp("3f2230 6b3c46 7d5058"), abysses=ramp("2a2a2c 4a4a4c"))
def coulee():
    O = objets("coulee"); im = calque(); ciel_blanc(im, .42); C = {}
    for l, ks in dict(foret=(4, 5), cim=(5, 6), donjon=(3,), enfers=(2,), abysses=(1,)).items():
        o = calque(); cs = calques(l, "coulee_sol")
        for k in ks: o.alpha_composite(cs[k])
        C[l] = o.load()
    P = [Pose(O, "pin", 196, 12.5, 1.9), Pose(O, "pin3", 160, 10.8, 1.7), Pose(O, "pin2", 236, 11.6, 1.5), Pose(O, "abbaye", 470, 10.0, 1.4),
         Pose(O, "croix", 392, 7.6, .55), Pose(O, "donjon", 590, 5.0, 1.75), Pose(O, "main", 612, 3.5, .62), Pose(O, "crane", 60, 5.6, 1.05), Pose(O, "tentacule", 44, 3.9, .80, 1, True)]
    lieu = dict(pin="foret", pin2="foret", pin3="foret", abbaye="cim", croix="cim", donjon="donjon", main="enfers", crane="enfers", tentacule="abysses")
    def trou(X, z):                                     # le sol d'avant ne tient plus qu'au pied des choses
        m, l = -9, None
        for p in P:
            w = p.im.width / F * p.Z / 2; q = 1 - math.hypot((X - p.X) / (w * 1.25 + .10), (z - p.Z + .10 * p.Z) / (.17 * p.Z + .12)) + 1.3 * (bruit(X * 3.2 + p.Z, z * 2.6, 3) - .5)
            if q > m: m, l = q, lieu[p.nom]
        return m, l
    def f(X, z, x, y):
        m, l = trou(X, z)
        if m > 0:
            c = C[l][x, y]; c = c[:3] if c[3] else ton(SOLS[l], .5 + 1.1 * (bruit(X * 2, z * 2, 3) - .5))
            m2, _ = trou(X, z * (1 + 2.2 / (y - 59)))
            return fondre(c, ENCRE[0], .45) if m2 < 0 else fondre(c, (255, 255, 255), .10)        # l'epaisseur du blanc jette son ombre
        v = poussiere(X, z)
        if m > -.10: v = 1
        elif trou(X, z * (1 - 1.6 / (y - 59)))[0] > 0: v = .55
        return ton(BLANC, max(.1, v))
    sol(im, BLANC, f); K = cadran(P); px = im.load()
    for g, p in enumerate(P):
        a, b = K[p]; w, h = p.im.size; part = dict(crane=.50, tentacule=.42, main=.52, croix=.45).get(p.nom, .60)
        def bas(x):                                     # jusqu'ou le blanc a coule dans cette colonne
            n = bruit(x / 5.5 + 7 * g, g, 2); d = max(0, n - .58) * 2.4
            return h * (part - .16 + .30 * bruit(x / 17 + g, 3, 2)) + d * min(60, h * .55)
        def coul(c, x, y, i, j, w_, h_):
            B = bas(x)
            if j < B:
                q = min(1, max(0, (lum(c) - a) / (b - a + .001))); u = bas(x + 1) - bas(x - 1)
                v = .50 + .42 * q ** .8 + (.14 if j > B - 3 else 0) - (.10 if u > 5 else 0)
                bord = i == 0 or p.a[i - 1, j] < 128
                return ton(PLATRE, v - (.18 if bord else 0))
            return fondre(c, ENCRE[0], .45) if j < B + 2.5 else c
        p.peindre(im, coul)
    for x in range(W):                                  # le blanc descend aussi du ciel, en nappe
        def nappe(x): return 9 + 13 * bruit(x / 46, 6, 2) + max(0, bruit(x / 6.5, 9, 2) - .60) * 130 * (.4 + bruit(x / 30, 2, 2))
        b = nappe(x)
        for y in range(round(b) + 1):
            if im.getpixel((x, y))[:3] != PLATRE[-1]: put(px, x, y, PLATRE[-1] if y < b - 2 else PLATRE[-4])
        for k in (1, 2): put(px, x, round(b) + k, BLANC[1 + k])
    return im

# ============================================================ 3. les ombres debout : elles se sont levees
def debout():
    O = objets("debout"); im = calque(); ciel_blanc(im)
    P = [Pose(O, "pin", 226, 15, 2.2), Pose(O, "pin2", 188, 13.5, 2.0), Pose(O, "pin3", 258, 14, 1.6), Pose(O, "pin", 152, 12.5, 2.1), Pose(O, "abbaye", 440, 13, 1.75), Pose(O, "croix", 356, 11, .75), Pose(O, "croix", 520, 10, .8),
         Pose(O, "crane", 66, 7.6, 1.15), Pose(O, "main", 566, 6.6, 1.0), Pose(O, "donjon", 622, 4.9, 1.9), Pose(O, "tentacule", 304, 9.5, .95)]
    def flaque(X, z):
        m = -9
        for p in P:
            w = p.im.width / F * p.Z / 2
            m = max(m, 1 - math.hypot((X - p.X) / (w * .95 + .06), (z - p.Z) / (.085 * p.Z + .05)) + .9 * (bruit(X * 4 + p.Z, z * 3, 3) - .5))
        return m
    def f(X, z, x, y):
        m = flaque(X, z)
        if m > 0: return ton(ENCRE, .10 + .45 * lisse(4, 15, z) + (.25 if flaque(X, z * (1 + 1.6 / (y - 59))) < 0 else 0))
        # le sol garde, plus clair, la place ou elles etaient couchees
        for p in P[4:]:
            q = p.ombre(X, z)
            if q is not None and z < 12: return ton(BLANC, max(.1, poussiere(X, z) - .20 * (1 - .4 * q)))
        return ton(BLANC, max(.1, poussiere(X, z)))
    for p in P: p.k, p.biais = 1.6, .06 if p.x > 300 else -.10
    sol(im, BLANC, f); px = im.load(); R = random.Random(9)
    for g, p in enumerate(P):
        base = .02 + .50 * lisse(5, 16, p.Z)
        def coul(c, x, y, i, j, w, h):
            if j / h < .18 and bruit(x / 3 + g, y / 9, 2) < .46 - 1.4 * j / h: return None         # elles fument par le haut
            bord = i == w - 1 or p.a[i + 1, j] < 128
            return ton(ENCRE, base + (.22 if bord else 0) + .10 * (bruit(x / 14, y / 10, 3) - .5))
        p.peindre(im, coul); w, h = p.im.size
        for _ in range(round(w * .35)):
            x, y = p.x + R.uniform(-.5, .5) * w, p.y - h * R.uniform(.95, 1.25)
            for k in range(R.randrange(1, 5)): put(px, round(x), round(y - k), ton(ENCRE, base + .15))
    for x, y in ((150, 66), (188, 72), (224, 64), (256, 72), (437, 84), (618, 60), (618, 92)):          # elles regardent
        for s in (0, 5): put(px, x + s, y, BLANC[7]); put(px, x + s + 1, y, BLANC[7]); put(px, x + s, y + 1, BLANC[7]); put(px, x + s + 1, y + 1, BLANC[7])
    return im

# ============================================================ 4. les ombres aspirees : les dernieres couleurs s'en vont
TEINTES = dict(pin=ramp("123a34 1f5a47 35805a 63a873"), abbaye=ramp("1c2f55 2f4c7d 4a72a4 7ea3c6"), donjon=ramp("6b2c14 9c4a1c cc7430 eaa860"),
               main=ramp("5c0f1f 8f1c28 c23a37 e5735c"), tentacule=ramp("241a44 3c2c68 5c4892 8b78ba"))
def aspirees():
    S = v0.silhouettes(); S["donjon"] = S.pop("pilier"); im = calque(); ciel_blanc(im)
    Zt = 17.0; Xt = (438 - W / 2) * Zt / F; pied = ecran(0, 0, Zt)[1]
    # (silhouette, X du pied a l'ecran, sa profondeur, celle de la pointe, hauteur)
    P = [("donjon", 176, 7.0, 3.1, 1.7), ("pin", 268, 7.6, 2.6, 2.1), ("abbaye", 384, 8.6, 3.2, 1.75), ("tentacule", 470, 6.6, 2.4, 1.3), ("main", 590, 8.4, 4.0, 1.5)]
    M = [(n, S[n], S[n].load(), (x - W / 2) * Z / F, Z, h, (Z - z) / h) for n, x, Z, z, h in P]
    def f(X, z, x, y):
        for n, m, s, Xb, Zb, h, k in M:
            R_ = TEINTES[n]; q = (Zb - z) / k; l = m.width / m.height * h / 2
            if 0 <= q < h:
                u = (X - Xb + .10 * (Zb - z)) / h * m.height + m.width / 2; v = m.height - 1 - q / h * m.height
                if 0 <= u < m.width and 0 <= v < m.height and s[int(u), int(v)] > 127:
                    return ton(fine(R_, 3), .12 + .50 * q / h + .34 * (bruit(X * 1.6, z * 2, 4) - .5))
            if Zb - .25 < z < Zt:                       # depuis le pied, la couleur file vers la dechirure, brin par brin
                t = max(0, (z - Zb) / (Zt - Zb)); c = Xb + (Xt - Xb) * t ** .75; w = l * .85 * (1 - t) ** 1.2 + .10; u = (X - c) / w
                if abs(u) < 1 and bruit(u * 6 + Xb * 9, t * 3, 2) > .36 + .20 * math.sin(math.pi * t): return ton(R_, .42 - .42 * t)
        if math.hypot((X - Xt) / 1.1, (z - Zt) / 2.6) < .55 + .7 * bruit(X * 3, z, 2): return ENCRE[0]
        return ton(BLANC, max(.1, poussiere(X, z)))
    sol(im, BLANC, f); dechirure(im, 438, 21, round(pied))
    eclats(im, 438, 32, 70, 4, 120, [R_[k] for R_ in TEINTES.values() for k in (0, 1, 2)])
    return im

# ============================================================ 5. tour 2 : les statues, leurs ombres en couleur, et la fissure qui les avale
def melange():
    O = objets("melange"); im = calque(); ciel_blanc(im, .72)
    Zt = 17.0; Xt = (438 - W / 2) * Zt / F; pied = ecran(0, 0, Zt)[1]
    # (objet, x a l'ecran, profondeur, hauteur, longueur de l'ombre, biais) : le biais tourne chaque ombre vers le heros
    pose = [("pin", 206, 10.4, 1.65, 3.0, -.10), ("pin3", 176, 9.4, 1.45, 3.7, -.13), ("abbaye", 338, 10.6, 1.55, 4.2, .02), ("pin2", 238, 9.0, 1.35, 4.2, -.09), ("crane", 74, 7.2, 1.30, 2.9, -.30),
            ("tentacule", 514, 7.8, 1.25, 3.7, .30), ("donjon", 603, 5.9, 1.70, 1.75, .48)]
    P = [Pose(O, n, x, Z, h, k, False, b) for n, x, Z, h, k, b in pose]
    T = [TEINTES[dict(pin2="pin", pin3="pin", crane="main").get(p.nom, p.nom)] for p in P]
    def f(X, z, x, y):
        for p, R_ in reversed(list(zip(P, T))):
            q = p.ombre(X, z)
            if q and p.nom == "abbaye" and abs(X - p.X + p.biais * (p.Z - z)) > p.im.width / F * p.Z / 2 * (1.02 - .75 * q * bruit(q * 9, X > p.X, 2)): q = None     # ses murs finissent en ruine
            if q and p.nom in ("donjon", "crane") and q > 1 - .55 * bruit(X * 5, z * 2.5, 2) ** 1.5: q = None      # la pointe, usee
            if q is not None: return ton(fine(R_, 3), .10 + .52 * q + .34 * (bruit(X * 1.6, z * 2, 4) - .5))
        for p, R_ in reversed(list(zip(P, T))):         # du pied de la statue, la couleur file vers la fissure, brin par brin
            if p.Z - .15 < z < Zt:
                l = p.im.width / F * p.Z / 2; t = max(0, (z - p.Z) / (Zt - p.Z)); c = p.X + (Xt - p.X) * t ** .75; w = l * .85 * (1 - t) ** 1.2 + .10; u = (X - c) / w
                if abs(u) < 1 and bruit(u * 6 + p.X * 9, t * 3, 2) > .36 + .20 * math.sin(math.pi * t): return ton(R_, .42 - .42 * t)
        if math.hypot((X - Xt) / 1.1, (z - Zt) / 2.6) < .55 + .7 * bruit(X * 3, z, 2): return ENCRE[0]
        return ton(BLANC, max(.1, poussiere(X, z) - .17 * math.exp(-(X / .75) ** 2 - ((z - 1.62) / .42) ** 2)))      # un sol plus gris sous le heros
    sol(im, BLANC, f); dechirure(im, 438, 21, round(pied))
    eclats(im, 438, 32, 70, 4, 120, [R_[k] for R_ in TEINTES.values() for k in (0, 1, 2)])
    platre(im, P, .10, dict(tentacule=.86, crane=.62)); return im

SCENES = dict(statues=statues, coulee=coulee, debout=debout, aspirees=aspirees, melange=melange)
def faire(a):
    n, d = a; im = SCENES[n]().convert("RGB"); im.save(f"{d}/{n}.png"); return n
if __name__ == "__main__":
    d = sys.argv[1]; noms = sys.argv[2:] or list(SCENES)
    with ProcessPoolExecutor(4) as b:
        for n in b.map(faire, [(n, d) for n in noms]): print(n)
