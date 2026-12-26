"""Quatre visages possibles du Vide, en maquette : python idees.py <dossier> [nom ...]

Les objets des cinq lieux viennent de leurs decors en calques (art_src/decors), lus par Aseprite."""
import math, os, random, sys
from concurrent.futures import ProcessPoolExecutor
ICI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(ICI, "..", "..", "..", "art_src", "tools"), os.path.join(ICI, "..", "2026-12-23_theme_abysses")]
from PIL import Image, ImageDraw, ImageOps
from aseprite_io import read_layers
from decor_matiere import W, H, bruit, calque, case, put, ramp, ramure, ton
from decor_interieur import F, OEIL, ecran, rayon
import importlib.util
_s = importlib.util.spec_from_file_location("abysses_idees", os.path.join(ICI, "..", "2026-12-23_theme_abysses", "idees.py"))
_m = importlib.util.module_from_spec(_s); _s.loader.exec_module(_m)
lisse, sol, trait = _m.lisse, _m.sol, _m.trait

LIEUX = dict(foret="forest/arene/forest_arene_matin", cim="graveyard/arene/graveyard_arene_abbaye", donjon="dungeon/arene/dungeon_arene_piliers",
             enfers="hell/arene/hell_arene_soleil_noir", abysses="abyss/arene/abyss_arene_autre_cote")
def calques(lieu, cle):
    p = os.path.join(ICI, "..", "..", "..", "art_src", "decors", LIEUX[lieu] + "_detail.aseprite")
    return [im.convert("RGBA") for _, im in read_layers(p, f"vide_{cle}_{lieu}")]

def teinte(im, c, q):
    """Rapproche une image d'une couleur : l'air, ou la lumiere du lieu."""
    a = im.getchannel("A"); o = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, c), q).convert("RGBA"); o.putalpha(a.point(lambda v: 255 if v > 127 else 0)); return o

def poser(im, obj, x, y, e=1.0, retourne=False, miroir=False):
    """Pose un objet, son milieu en x et sa base en y ; retourne, il pend de y."""
    if e != 1: obj = obj.resize((max(1, round(obj.width * e)), max(1, round(obj.height * e))), Image.NEAREST)
    if miroir: obj = ImageOps.mirror(obj)
    if retourne: obj = ImageOps.flip(obj)
    x0, y0 = round(x - obj.width / 2), round(y if retourne else y - obj.height)
    t = calque(); t.paste(obj, (x0, y0)); im.alpha_composite(t)

def fine(r, n=5):
    """La meme rampe, avec n tons entre deux couleurs."""
    return [fondre(a, b, k / n) for a, b in zip(r, r[1:]) for k in range(n)] + [r[-1]]

def fondre(a, b, q): return tuple(round(i + (j - i) * q) for i, j in zip(a, b))

def pin(h, rampe, bois, g):
    c = calque(); d = ImageDraw.Draw(c); d.rectangle([318, 300 - h * .16, 322, 300], fill=bois + (255,))
    ramure(c, random.Random(g), 320, 300 - h, 300 - h * .08, h * .30, rampe, .34, .2)
    return c.crop(c.getbbox())

# ============================================================ 1. les ombres restees
BLANC = ramp("8f97a6 a9b0bc bfc5ce d0d5da dfe2e4 eaecea f3f3ef fbfaf6")
ENCRE = ramp("0b0c14 14161f 1f2230 2d3244 434a60 626b84")

def silhouettes():
    L = {}
    def neuf(w, h): m = Image.new("L", (w, h), 0); return m, ImageDraw.Draw(m)
    p = pin(280, ENCRE, ENCRE[0], 5); L["pin"] = p.getchannel("A")
    m, d = neuf(150, 300)                              # la croix du Cimetiere
    d.rectangle([60, 10, 90, 300], fill=255); d.rectangle([15, 72, 135, 102], fill=255); d.ellipse([28, 40, 122, 134], outline=255, width=13); d.rectangle([40, 270, 110, 300], fill=255); L["croix"] = m
    m, d = neuf(320, 300)                              # la facade de l'abbaye et sa rosace
    d.polygon([(0, 300), (0, 150), (40, 140), (52, 100), (90, 92), (160, 10), (226, 88), (250, 120), (284, 128), (320, 175), (320, 300)], fill=255)
    d.ellipse([122, 62, 198, 138], fill=0); d.ellipse([148, 88, 172, 112], fill=255)
    for k in range(8): a = k * math.pi / 4; d.line([(160, 100), (160 + 40 * math.cos(a), 100 + 40 * math.sin(a))], fill=255, width=5)
    for x, w, h in ((160, 34, 128), (62, 22, 100), (258, 22, 100)):
        d.rectangle([x - w, 300 - h + w, x + w, 300], fill=0); d.polygon([(x - w, 301 - h + w), (x, 300 - h - 12), (x + w, 301 - h + w)], fill=0)
    L["abbaye"] = m
    m, d = neuf(170, 300)                              # le pilier du Donjon et sa chaine
    d.rectangle([20, 0, 100, 300], fill=255); d.rectangle([6, 262, 114, 300], fill=255); d.rectangle([6, 0, 114, 26], fill=255)
    for k in range(9): d.ellipse([136, 6 + k * 19, 148, 28 + k * 19], outline=255, width=4)
    d.rectangle([128, 176, 156, 214], fill=255); L["pilier"] = m
    m = calque(); a = m.load()                         # la main d'os des Enfers
    for k, (x, l, c) in enumerate(((60, 120, -50), (105, 200, -34), (155, 235, -8), (205, 205, 22), (245, 150, 50))):
        trait(a, [(x, 300), (x + c * .1, 300 - l * .5), (x + c * .6, 300 - l * .85), (x + c * 1.5, 300 - l)], lambda t: 11 * (1 - .7 * t) + 4 * abs(math.sin(t * 9)), lambda *_: (0, 0, 0))
    ImageDraw.Draw(m).rectangle([45, 270, 262, 300], fill=(0, 0, 0, 255)); L["main"] = m.getchannel("A").crop((0, 40, 340, 300))
    m = calque(); a = m.load()                         # le tentacule des Abysses
    pts = [(200, 300), (222, 220), (200, 130), (140, 70), (75, 80), (52, 130), (82, 168), (112, 150)]
    fin = [tuple(pts[i][j] + (pts[i + 1][j] - pts[i][j]) * k / 8 for j in (0, 1)) for i in range(len(pts) - 1) for k in range(8)]
    for _ in range(5): fin = [fin[0]] + [tuple((fin[i - 1][j] + 2 * fin[i][j] + fin[i + 1][j]) / 4 for j in (0, 1)) for i in range(1, len(fin) - 1)] + [fin[-1]]
    trait(a, fin, lambda t: 32 * (1 - t) ** .8 + 3, lambda *_: (0, 0, 0)); L["tentacule"] = m.getchannel("A").crop((20, 40, 260, 300))
    return L

def ombres():
    im = calque(); px = im.load(); S = silhouettes()
    for y in range(64):
        for x in range(W): put(px, x, y, ton(BLANC, .80 + .16 * lisse(0, 60, y) + .10 * (bruit(x / 120, y / 16, 3) - .5)))
    # (silhouette, X et Z du pied absent, hauteur, longueur de l'ombre par hauteur, sens)
    # elles s'allongent toutes vers le joueur : (silhouette, X du pied a l'ecran, sa profondeur, celle de la pointe, hauteur)
    pose = [("pilier", 188, 8.5, 3.6, 1.9), ("pin", 262, 9.0, 2.75, 2.3), ("croix", 322, 5.6, 2.55, 1.1), ("abbaye", 388, 10.5, 3.6, 1.8),
            ("tentacule", 462, 7.0, 2.45, 1.35), ("main", 560, 11.0, 5.0, 1.9)]
    pose = [(n, (x - W / 2) * Z / F, Z, h, (Z - z) / h) for n, x, Z, z, h in pose]
    P = [(S[n], S[n].load(), X, Z, h, k) for n, X, Z, h, k in pose]
    def ombre(X, z):
        for m, a, Xb, Zb, h, k in P:
            q = (Zb - z) / k
            if not 0 <= q < h: continue
            u = (X - Xb + .10 * (Zb - z)) / h * m.height + m.width / 2; v = m.height - 1 - q / h * m.height
            if 0 <= u < m.width and 0 <= v < m.height and a[int(u), int(v)] > 127: return q / h
    def f(X, z, x, y):
        q = ombre(X, z)
        n = bruit(X * 1.2 + 9, z * 1.6, 4)
        if q is not None: return ton(ENCRE, .20 + .42 * q + .22 * (n - .5) + .20 * lisse(5, 12, z))
        v = .93 - .30 * lisse(2.4, 1.2, z) + .05 * lisse(8, 40, z)
        r = math.sin(z * 9 + X * 1.3 + 7 * bruit(X * .7, z * .8, 3))            # une poussiere que rien n'a foulee
        v += .16 * (n - .5) - (.09 if r > .80 and z < 14 else 0) + (.05 if r < -.82 else 0)
        return max(.10, v)
    sol(im, BLANC, f)
    # la dechirure : la seule chose debout
    bord = lambda y, s: 462 + s * (3 + 15 * math.sin(math.pi * min(1, (y + 26) / 100)) ** 1.4) + 9 * (bruit(y / 11, 3 + s, 3) - .5) + 10 * (bruit(y / 24, 8, 2) - .5)
    for y in range(0, 75):
        a, b = bord(y, -1), bord(y, 1); f_ = lisse(75, 60, y); m_ = (a + b) / 2; a, b = m_ + (a - m_) * f_, m_ + (b - m_) * f_
        for x in range(round(a) - 2, round(b) + 3):
            if a <= x <= b: put(px, x, y, ton(ENCRE, .02 + .10 * bruit(x / 9, y / 5, 3)))
            else: put(px, x, y, BLANC[1] if x < a else BLANC[7])
    R = random.Random(4); d = ImageDraw.Draw(im)
    def fente(x, y, a, L, e):                          # elle court dans le sol
        while L > 0 and y < 235:
            x1, y1 = x + math.cos(a) * 9, y + math.sin(a) * 4.5; d.line([(x, y), (x1, y1)], fill=ENCRE[1], width=max(1, round(e))); d.line([(x + 1, y + round(e)), (x1 + 1, y1 + round(e))], fill=BLANC[7])
            if R.random() < .22: fente(x1, y1, a + R.choice((-1, 1)) * .8, L * .4, e * .6)
            x, y, L, e, a = x1, y1, L - 1, e * .97, max(.2, min(2.9, a + R.uniform(-.55, .55)))
    fente(462, 73, 1.2, 26, 3.4); fente(458, 72, 2.5, 13, 2); fente(468, 72, .4, 15, 2)
    for _ in range(26):                                # les eclats du ciel tombes vers le haut
        r = R.uniform(18, 74); a = R.uniform(0, 6.28); x, y, t = 462 + r * math.cos(a), 34 + r * .45 * math.sin(a), R.uniform(1, 4.2) * (1.2 - r / 90)
        if y > 56: continue
        d.polygon([(x - t, y), (x + t * .3, y - t * 1.3), (x + t, y + t * .5)], fill=ENCRE[2 + (R.random() > .6)])
    return im

# ============================================================ 2. les debris de la boucle
SOIR = ramp("3a2352 5b2f66 8a3f70 bb5870 e07a66 f2a068 fac784 fde6b0")
ROC = ramp("1f1430 33203f 4b2f4e 6a435a 8f6066 b98674 e0b48c")

def debris():
    C = {l: calques(l, "debris") for l in LIEUX}
    def nuit(x, y):                                    # le ciel, au-dessus et au-dessous
        v = .30 + .62 * math.exp(-((y - 66) / 46) ** 2) if y > 66 else .46 + .46 * lisse(-10, 62, y)
        v -= .20 * abs(x - 300) / 320; b = bruit(x / 85 + 2, y / 9, 4)
        return v + (.16 if b > .60 else .07 if b > .53 else 0) - .08 * lisse(230, 360, y)
    im = calque(); px = im.load()
    for y in range(H):
        for x in range(W): put(px, x, y, ton(SOIR, nuit(x, y)))
    d = ImageDraw.Draw(im); d.ellipse([284, 28, 336, 80], fill=SOIR[7]); d.ellipse([288, 32, 332, 76], fill=(255, 247, 216))
    def ile(x, y, l, h, g):
        for xx in range(round(x - l), round(x + l) + 1):
            u = (xx - x) / l; bas = h * (1 - abs(u) ** 1.6) * (.45 + .95 * bruit(xx / 6, g, 3)); haut = 3 * bruit(xx / 9, g + 3, 2) * (1 - u * u)
            for yy in range(round(y - haut), round(y + bas) + 1):
                q = (yy - y) / h
                put(px, xx, yy, ton(ROC, .85 if yy - y + haut < 1.3 else .52 - .40 * q - .22 * u * (1 if x > 310 else -1) + .30 * (bruit(xx / 5, yy / 8, 3) - .5)))
    def objet(lieu, ks, cadre):
        o = calque()
        for k in ks: o.alpha_composite(C[lieu][k])
        o = o.crop(cadre); return o.crop(o.getbbox())
    air = (190, 96, 112)
    abbaye = objet("cim", (3, 4), (206, 0, 436, 134))
    for x, y, l, h, g in ((398, 26, 12, 8, 3), (250, 24, 8, 6, 5), (372, 47, 7, 5, 9), (560, 30, 16, 12, 12), (60, 22, 11, 8, 2), (268, 50, 5, 4, 7)): ile(x, y, l, h, g)
    ile(168, 72, 70, 44, 21); poser(im, teinte(abbaye, air, .24), 168, 73, .52)
    ile(474, 66, 56, 40, 33)
    vert = ramp("16262f 1c3a3a 28524a 3d6f52 63925a 9dba68 d8d886")
    for x, h, g in ((436, 40, 1), (506, 46, 7), (456, 56, 3), (488, 62, 9), (472, 50, 5)): poser(im, teinte(pin(h, vert, (74, 42, 48), g), air, .14), x, 67 + g % 3)
    # le sol : les cinq sols, arraches et reposes ensemble
    fl = {}
    for l, ks in dict(foret=(4, 5), cim=(5, 6), donjon=(3,), enfers=(2,), abysses=(1,)).items():
        o = calque()
        for k in ks: o.alpha_composite(C[l][k])
        fl[l] = teinte(o, (150, 78, 104), .16).load()
    tours = ("donjon", "abysses", "enfers", "foret", "cim")
    def morceau(X, z):
        """Le sol en ce point, ou None : le plateau en cinq parts, puis des eclats de plus en plus rares."""
        ox, oz = X, z - 2.35
        r = math.hypot(ox, oz) + .34 * (bruit(X * 2.2 + 3, z * 2.2, 3) - .5)
        a = (math.degrees(math.atan2(oz, ox)) - 18 + 26 * (bruit(X * 2 + 7, z * 2, 3) - .5) * min(1, r)) % 360
        k = int(a / 72); bord = min(a % 72, 72 - a % 72) * math.pi / 180 * r
        if r < 1.72: return None if bord < .020 + .020 * r else tours[k]
        i, j = X * 1.35, z * .95; ci, cj = math.floor(i), math.floor(j); p = s = 9; c = None
        for m in range(ci - 1, ci + 2):
            for n in range(cj - 1, cj + 2):
                q = math.hypot(i - m - case(m + 60, n + 3), j - n - case(m + 91, n + 47))
                if q < p: p, s, c = q, p, (m, n)
                elif q < s: s = q
        if s - p < .16 + .05 * r or r < 1.84 or case(c[0] + 31, c[1] + 77) < .16 + .10 * (r - 1.7): return None
        return tours[k]
    ima = {}
    def f(X, z, x, y):
        if z > 15: return None
        l = morceau(X, z)
        if l:
            c = fl[l][x, y]
            if not c[3]: c = fl["enfers"][x, y]
            v = c[:3]; e = morceau(X, z * (1 + 1.4 / (y - 59))); ep = morceau(X, z * (1 - 1.2 / (y - 59)))
            if not e: v = fondre(v, SOIR[6], .55)      # l'arete du fond prend le soleil
            elif not ep: v = fondre(v, SOIR[7], .30)
            return v
        for k in range(1, max(2, round(15 / z)) + 1):  # la tranche, sous le bord d'avant
            if y - k > 61 and (dz := -OEIL / rayon(x, y - k)[1]) and morceau(rayon(x, y - k)[0] * dz, dz):
                return ton(ROC, .50 - .32 * k / (15 / z) + .25 * (bruit(x / 3, k / 3, 2) - .5))
    sol(im, SOIR, f)
    # ce qui tient encore debout, pres du joueur
    pil = objet("donjon", (8,), (0, 0, 62, 137)); poser(im, teinte(pil, air, .18), 34, 172, 1.0)
    main = objet("enfers", (40,), (513, 40, 640, 146)); poser(im, teinte(main, air, .10), 584, 168, .92)
    st = objet("abysses", (13,), (32, 38, 104, 128)); poser(im, teinte(st, air, .16), 92, 128, .62)
    croix = objet("cim", (24,), (586, 195, 640, 356)); poser(im, teinte(croix, air, .14), 621, 330, 1.0)
    tent = objet("abysses", (12,), (520, 15, 640, 126)); poser(im, teinte(tent, air, .16), 40, 330, 1.0, miroir=True)
    R = random.Random(8); d = ImageDraw.Draw(im)
    for _ in range(80):
        x, y = R.randrange(W), R.randrange(20, 210)
        if 150 < x < 490 and y > 90: continue
        t = R.choice((1, 1, 1, 2, 3)); d.polygon([(x - t, y), (x, y - t), (x + t, y + t // 2), (x, y + t)], fill=ROC[R.choice((1, 2, 5))])
    return im

# ============================================================ 3. le metier a tisser
PETROLE = ramp("04100f 07191a 0b2526 103435 184747 245e5b 3a7b73")
TOILE = ramp("0c1430 14204a 1d2f63 294179 3a5790 5673a6 7f97bd")
FIL = ramp("3a2410 6b4218 a06a22 d09a36 f0c861 fff0b0")
IVOIRE = ramp("5a4a48 8a7566 b8a184 dcc9a4 f4e8c8")
ACIER = ramp("1a2430 324354 566c7c 8aa0a8 c2d2d0 f6fcf4")
ROUGE = ramp("4a0f20 8a1c2c c8353a f0685a")

def metier():
    im = calque(); px = im.load(); R = random.Random(3)
    for y in range(H):
        for x in range(W): put(px, x, y, ton(PETROLE, .10 + .46 * lisse(-10, 62, y) * math.exp(-((x - 330) / 230) ** 2) + .10 * (bruit(x / 60, y / 30, 3) - .5) + (.10 * lisse(120, 62, y) if y > 61 else 0)))
    Zb, pas = 13.0, .115                               # l'ensouple, au loin, et l'ecart entre deux fils
    yb = ecran(0, 0, Zb)[1]
    # les doigts de celle qui tisse, derriere les fils
    peau = ramp("0b2224 15393a 235451 38736a 5c9a88 94c8aa cfeccb")
    for x0, x1, L, e, g in ((108, 150, 44, 9, 1), (142, 178, 58, 9.5, 2), (182, 206, 62, 9.5, 3), (222, 232, 52, 9, 4), (300, 262, 50, 10, 5)):
        pts = [(x0 - 26, -30), (x0, -4), (x0 + (x1 - x0) * .35, L * .42), (x1, L * .78), (x1 + 3, L)]
        fin = [tuple(pts[i][j] + (pts[i + 1][j] - pts[i][j]) * k / 6 for j in (0, 1)) for i in range(4) for k in range(6)] + [pts[-1]]
        for _ in range(3): fin = [fin[0]] + [tuple((fin[i - 1][j] + 2 * fin[i][j] + fin[i + 1][j]) / 4 for j in (0, 1)) for i in range(1, len(fin) - 1)] + [fin[-1]]
        def coul(t, u, x, y):
            v = .40 + .34 * u + .12 * (bruit(x / 5 + g, y / 5, 2) - .5) - (.16 if abs(t - .56) < .018 or abs(t - .60) < .012 else 0)
            if t > .86 and u > -.2: v = .95
            if abs(u) > .82: v = .80 if u > 0 else .16
            return ton(peau, v)
        trait(px, fin, lambda t: e * (1 - .38 * t + .10 * math.sin(t * 11)) * (1 if t < .93 else .72), coul)
    n = 46
    for k in range(-n, n + 1):                         # les fils montent de l'ensouple vers le haut
        x, _ = ecran(k * pas * 1.25, 0, Zb); x2 = 330 + (x - 320) * 1.55
        for y in range(round(yb), -1, -1):
            q = (yb - y) / yb; xx = x + (x2 - x) * q
            if case(k + 80, y // 9) > .10 and (k % 2 or not (70 < xx < 300 and y < 64)): put(px, round(xx), y, ton(FIL, .34 + .30 * q + .34 * (bruit(k * .7, y / 16, 2) - .3)))
    front = lambda X: 6.6 + 2.6 * (bruit(X * 1.3 + 4, 2, 3) - .5) + .9 * math.sin(X * 1.1)     # jusqu'ou la toile est tissee
    lisiere = lambda s, z: 3.15 + .55 * (bruit(z * 1.1, 5 + s, 3) - .5)
    def f(X, z, x, y):
        s = 1 if X > 0 else -1; par = F / z
        if z > Zb: return None
        fil = abs((X / pas) % 1 - .5) * pas * par
        if abs(X) > lisiere(s, z) or z > front(X):      # les fils nus
            if abs(X) > 5.2: return None
            if abs(X) > lisiere(s, z):                  # la lisiere s'effiloche en travers
                q = (z * 9) % 1; long = lisiere(s, z) + .9 * case(math.floor(z * 9), 7 + s)
                return ton(IVOIRE, .55) if q < .22 and abs(X) < long and z < front(X) else None
            return ton(FIL, .62 + .3 * (bruit(X * 9, z, 2) - .5) + .2 * lisse(8, 13, z)) if fil < .62 else None
        v = .46 - .20 * lisse(2.2, 1.2, z) + .17 * math.exp(-((z - 3.3) / 1.6) ** 2) + .16 * (bruit(X * .9, z * .9 + 3, 4) - .5) + .09 * math.sin(X * 1.6 + 3 * bruit(X, z, 2))
        if z < 4.6:                                     # l'armure de la toile, un fil dessus, un fil dessous
            i, j = math.floor(X / .045), math.floor(z / .07)
            v += .050 if (i + j) & 1 else -.030
        b = abs(X); c = None
        if 2.10 < b < 2.62:                             # le galon des bords
            q = (z * 1.8) % 1; w = abs(b - 2.36) / .26
            if w > .86: c = ton(FIL, .66)
            elif abs(w - 2 * abs(q - .5)) < .20: c = ton(IVOIRE, .74)
            elif w < .30 and abs(q - .5) > .36: c = ton(ROUGE, .70)
        for zb_, h in ((5.35, .34), (1.50, .055)):       # deux bandes en travers
            if b < 2.10 and abs(z - zb_) < h:
                w = abs(z - zb_) / h; q = (X * (1.7 if h > .2 else 5.2) + .25) % 1
                if w > .84: c = ton(FIL, .62)
                elif abs(w - 2 * abs(q - .5)) < .22: c = ton(IVOIRE, .66)
                elif w < .3 and abs(q - .5) > .34: c = ton(ROUGE, .66)
        if c: return fondre(c, ton(TOILE, .1), .10 + .40 * lisse(2.0, 1.2, z) + (.10 if v < .42 else 0))
        if front(X) - z < .10 * z / 4: return ton(IVOIRE, .8)
        return max(.06, v)
    sol(im, fine(TOILE, 4), f)
    d = ImageDraw.Draw(im); g, _ = ecran(-5.3, 0, Zb); h_, _ = ecran(5.3, 0, Zb)
    for k in range(5): d.line([(g, yb - 3 + k), (h_, yb - 3 + k)], fill=IVOIRE[(3, 4, 3, 1, 0)[k]])
    for xx in (g, h_): d.ellipse([xx - 7, yb - 8, xx + 7, yb + 7], fill=IVOIRE[1], outline=IVOIRE[3])
    # l'aiguille plantee dans la toile, et son fil rouge
    x0, y0 = ecran(1.60, 0, 3.75); xh, yh = x0 + 46, y0 - 136
    d.ellipse([x0 - 17, y0 - 4, x0 + 13, y0 + 5], fill=TOILE[0])
    trait(px, [(x0, y0), (xh, yh)], lambda t: 1.6 + 5.2 * t ** .7, lambda t, u, x, y: None if .80 < t < .93 and abs(u) < .42 else ton(ACIER, .46 + .42 * u * -1 + (.3 if -.5 < u < -.25 else 0)))
    def courbe(pts, n=26):
        o = []
        for i in range(len(pts) - 1):
            p = [pts[max(0, i - 1)], pts[i], pts[i + 1], pts[min(len(pts) - 1, i + 2)]]
            for k in range(n):
                t = k / n; o.append(tuple(.5 * (2 * p[1][j] + (p[2][j] - p[0][j]) * t + (2 * p[0][j] - 5 * p[1][j] + 4 * p[2][j] - p[3][j]) * t * t + (3 * p[1][j] - p[0][j] - 3 * p[2][j] + p[3][j]) * t ** 3) for j in (0, 1)))
        return o + [pts[-1]]
    xc, yc = x0 + 46 * .87, y0 - 136 * .87
    trait(px, courbe([(xc, yc), (xc + 24, yc + 40), (xc + 12, yc + 104), (xc + 32, yc + 150), (xc - 18, yc + 178), (xc + 4, yc + 206), (xc + 70, yc + 214)]), lambda t: 1.5, lambda t, u, x, y: ton(ROUGE, .72 - .4 * u))
    trait(px, courbe([(xc, yc), (xc - 60, yc + 16), (380, 30), (263, 50)]), lambda t: 1, lambda t, u, x, y: ton(ROUGE, .74 - .3 * u))
    # une bobine, a gauche
    bx, by = ecran(-1.60, 0, 3.35); by += 4
    d.ellipse([bx - 40, by - 9, bx + 42, by + 9], fill=TOILE[0])
    for y in range(round(by - 92), round(by) + 4):
        q = (by - y) / 92
        for x in range(round(bx - 40), round(bx + 41)):
            u = (x + .5 - bx) / 38; cour = 5 * math.sqrt(max(0, 1 - u * u)); yy = y - cour
            q = (by - yy) / 92
            if abs(u) >= 1: continue
            if q < .13 or .86 < q < 1: v = .50 - .34 * u + .16 * (bruit(x / 12, y / 2, 2) - .5) + (.2 if .97 < q < 1 or .10 < q < .13 else 0); c = IVOIRE
            elif .13 <= q <= .86 and abs(u) < .76: v = .56 - .46 * u + (.16 if (round(yy + u * 3)) % 4 == 0 else -.12 if (round(yy + u * 3)) % 4 == 2 else 0); c = FIL
            else: continue
            put(px, x, y, ton(c, v))
    return im

# ============================================================ 4. le ciel sous les pieds
AZUR = ramp("2f6fb4 3f86c8 5a9fd8 7fb8e4 a6cfec cbe3f2 e8f2f4 fffaf0")
NUAGE = ramp("8a9cc8 a9b4d8 c9c8e2 e6d8e4 f8e8e2 fff8ee")
def ciel():
    C = {l: calques(l, "ciel") for l in ("cim", "donjon", "enfers")}
    im = calque(); px = im.load()
    for y in range(64):
        for x in range(W): put(px, x, y, ton(AZUR, .55 + .42 * lisse(0, 60, y) + .16 * (bruit(x / 70, y / 8, 4) - .5)))
    dens = lambda X, z: bruit(X * .62 + 2.3, z * .50 + .4, 5)
    def f(X, z, x, y):
        q_ = math.hypot((X + .74) / 1.0, (z - 1.72) / 1.25); s = .62 * math.exp(-(q_ / .55) ** 2)      # le soleil, sous les pieds
        if q_ < .155: return (255, 252, 232)
        a = .47 + .05 * lisse(1.6, .3, math.hypot(X * .9, (z - 2.0) * .55)) - .05 * lisse(1.6, 3, abs(X)); n = dens(X, z)
        if n > a:
            q = min(1, (n - a) / .16); e = dens(X + .10, z + .16) - n                # ses bords prennent la lumiere
            c = ton(fine(NUAGE, 3), .34 + .46 * q - 2.6 * e + .35 * s + .10 * (bruit(X * 5, z * 4, 2) - .5) - .20 * lisse(1.9, 1.15, z))
        else: c = ton(fine(AZUR), .20 + .24 * lisse(1.5, 9, z) + .9 * s + .8 * max(0, n - a + .07) - .10 * lisse(1.9, 1.15, z))
        return fondre(c, AZUR[6], .85 * lisse(6, 30, z))
    sol(im, fine(AZUR), f)
    for X, Z, e in ((-.87, 2.15, .30), (-.48, 2.85, .30), (0, 3.18, .34), (.48, 2.85, .30), (.87, 2.15, .30), (0, 1.46, .26)):  # des ronds, la ou l'on marche
        for k in range(2):
            for i in range(420):
                a = i / 420 * 6.283; x, y = ecran(X + e * .62 * (1 + .55 * k) * math.cos(a), 0, Z + e * .62 * (1 + .55 * k) * 1.1 * math.sin(a))
                if bruit(a * 3, k + X, 2) > .40 + .07 * k: put(px, round(x), round(y), AZUR[7 - k // 2])
    # le monde, a l'envers, pend au-dessus
    air = (166, 200, 228)
    def objet(l, ks, cadre):
        o = calque()
        for k in ks: o.alpha_composite(C[l][k])
        o = o.crop(cadre); return o.crop(o.getbbox())
    vert = ramp("16323c 1d4a48 2a6552 45855a 74a866 b4cc78")
    R = random.Random(6)
    for k in range(34):                                 # une foret lointaine
        x = 10 + k * 19 + R.uniform(-6, 6)
        if 232 < x < 408: continue
        poser(im, teinte(pin(R.uniform(26, 40), vert, (70, 60, 70), k), air, .55), x, 6 + 3 * math.sin(x / 40), retourne=True)
    terre = ramp("4a4458 5f5668 786c78 968a8c")
    for x in range(W):
        for y in range(round(8 + 3 * math.sin(x / 40) + 5 * bruit(x / 14, 2, 3))): put(px, x, y, ton(terre, .3 + .5 * bruit(x / 7, y / 4, 3)))
    poser(im, teinte(objet("cim", (3, 4), (196, 0, 446, 134)), air, .26), 322, 4, .40, retourne=True)
    for x, h, g in ((222, 46, 3), (410, 52, 4), (180, 58, 5), (446, 44, 8), (488, 62, 9), (132, 50, 10)): poser(im, teinte(pin(h, vert, (78, 58, 56), g), air, .22), x, 5, retourne=True)
    poser(im, teinte(objet("cim", (16,), (40, 0, 101, 164)), air, .12), 74, -34, 1.0, retourne=True)
    poser(im, teinte(objet("donjon", (15,), (455, 0, 560, 172)), air, .14).crop((26, 0, 105, 166)), 574, -22, .92, retourne=True)
    poser(im, teinte(objet("cim", (19,), (0, 60, 54, 226)), air, .04), 24, 12, 1.0, retourne=True)
    for x, L in ((112, 34), (536, 52), (598, 0)):       # des chaines qui pendent, ou qui montent
        for k in range(L // 4): d = ImageDraw.Draw(im); d.ellipse([x - 1, 6 + k * 4, x + 1, 10 + k * 4], outline=(70, 70, 92))
    for k in range(60):                                 # la terre s'effrite, et tombe vers le haut
        x, y = R.randrange(W), R.randrange(14, 58); put(px, x, y, terre[R.randrange(3)])
    return im

SCENES = dict(ombres=ombres, debris=debris, metier=metier, ciel=ciel)
def faire(a):
    n, d = a; im = SCENES[n]().convert("RGB"); im.save(f"{d}/{n}.png"); return n
if __name__ == "__main__":
    d = sys.argv[1]; noms = sys.argv[2:] or list(SCENES)
    with ProcessPoolExecutor(4) as b:
        for n in b.map(faire, [(n, d) for n in noms]): print(n)
