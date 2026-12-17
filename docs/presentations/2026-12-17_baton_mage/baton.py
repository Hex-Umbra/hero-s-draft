"""Le baton du Mage, seul, de la branche a l'arcane : python baton.py

La forme vient du sprite de combat : un manche, une fourche, une flamme violette. La flamme reste aux cinq paliers.
Le manche tient la diagonale, en marches d'un pixel ; la flamme monte toujours droit. Coordonnees en fractions de la
hauteur, u de 0 a 1,25 ; la lumiere vient d'en haut a gauche, la flamme porte la sienne.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_casque_berserker"))

import casque as K  # noqa: E402

H, E, M, ENCRE = K.H, K.E, K.M, K.ENCRE
TITRES = {8: "Branche", 16: "Bois noueux, fer rouillé", 32: "Bois sombre et acier", 64: "Ébène, or et améthyste", 96: "Arcane"}

VIOLET = [(48, 18, 92), (88, 34, 156), (134, 58, 214), (176, 102, 248), (214, 164, 255), (250, 238, 255)]
NOEUD = [(38, 26, 30), (62, 42, 40), (88, 62, 52), (118, 86, 68), (150, 114, 88), (180, 142, 110), (206, 172, 136)]
EBENE = [(14, 10, 22), (24, 18, 36), (38, 28, 52), (56, 42, 72), (80, 62, 98), (112, 92, 132), (150, 130, 170)]
NUIT = [(16, 12, 48), (28, 20, 78), (44, 30, 112), (66, 44, 150), (98, 70, 190), (140, 112, 226), (196, 178, 250)]
TRAIT = (34, 12, 62)  # le contour de la magie, plus doux que l'encre

BOIS8 = [
    ".......v..",
    "....b.vl..",
    "....b.vwv.",
    ".....bvvv.",
    "....b.db..",
    "...b......",
    "..d.......",
    ".d........",
]
PAL8 = {"b": (146, 98, 56), "d": (106, 68, 40), "v": VIOLET[2], "l": VIOLET[3], "w": VIOLET[5]}

PAL16 = {"k": ENCRE, "t": TRAIT, "a": VIOLET[1], "d": VIOLET[2], "g": VIOLET[3], "h": VIOLET[4], "w": VIOLET[5], "c": NOEUD[5], "f": NOEUD[6], "e": NOEUD[3],
         "j": NOEUD[2], "i": H.FER[2], "W": H.FER[5], "o": H.OXYDE[1], "O": H.OXYDE[0]}

FLAMME16 = ["..t..", ".tat.", ".tdgt", "tdhgt", "tdwht", ".ttt."]

CU, CV = 0.80, 0.41  # le coeur de la flamme


def uv(n, x, y):
    return (x + 0.5) / n, (y + 0.5) / n


def masque(n, pts):
    k, w = 8, n * 5 // 4
    im = Image.new("L", (w * k, n * k), 0)
    ImageDraw.Draw(im).polygon([(u * n * k, v * n * k) for u, v in pts], fill=255)
    px = im.resize((w, n), Image.BOX).load()
    return {(x, y) for y in range(n) for x in range(w) if px[x, y] >= 128}


def flamme(n, t):
    """Des contours emboites, du violet sombre au blanc ; chaque langue suit la precedente."""
    g, d = t.get("flamme", (1.22, 1.22))  # la hauteur, la largeur
    forme = [(0.0, 0.115)] + [(0.10, 0.095), (0.118, 0.01), (0.085, -0.07), (0.098, -0.15), (0.045, -0.10), (0.05, -0.19), (0.012, -0.31),
                              (-0.03, -0.20), (-0.055, -0.12), (-0.088, -0.17), (-0.085, -0.07), (-0.122, 0.005), (-0.095, 0.095)]
    niveaux = []
    for k, c in ((1.0, 1), (0.8, 2), (0.6, 3), (0.42, 4), (0.24, 5)):
        pts = [(CU + x * k * d, CV + 0.045 + (y - 0.045) * k * (g if y < 0 else 1)) for x, y in forme]
        if k < 0.7:  # le coeur est une goutte
            pts = [(CU + 0.12 * k * d * math.sin(a) * (1 if math.cos(a) < 0 else (1 - math.cos(a)) ** 0.6), CV + 0.045 - k * (0.075 if math.cos(a) < 0 else 0.27 * g) * math.cos(a)) for a in (i * math.pi / 18 for i in range(36))]
        niveaux.append((masque(n, pts), c))

    def ton(x, y):
        cs = [c for m, c in niveaux if (x, y) in m]
        return VIOLET[max(cs)] if cs else None

    return K.piece(n, ton, TRAIT)


def manche(n, t):
    """s le long du manche, p en travers : p = 0 sur l'axe, p > 0 du cote de l'ombre."""
    c = round((CU + CV) * n)
    w, T = t["largeur"], t["bois"]
    s0, s1 = round(t.get("bas", -0.70) * n), round((CU - CV + t.get("haut", -0.22)) * n)

    def ton(x, y):
        s, p = x - y, x + y - c
        q = p - round(t.get("noeuds", 0) * (math.sin(s * 22 / n) + 0.6 * math.sin(s * 41 / n)))
        l = w + (1 if t.get("noeuds") and (s * 31 // n) % 9 == 0 else 0)
        if not s0 <= s <= s1 or abs(q) > l:
            return None
        k = q / max(1, l)
        b = t.get("bagues") and t["bagues"](s / n, k)
        if b:
            return b
        i = 4 if k < -0.5 else 3 if k < 0 else 2 if k < 0.55 else 1
        if t.get("noeuds") and (s * 5 + p * 2) % 17 < 2:
            i -= 1
        return T[i]

    return K.piece(n, ton)


def griffe(n, axe, l, ton):
    return K.corne(n, dict(axe=[(u - 0.625, v) for u, v in axe], l=l), 1, ton)


def reflet(pts):
    """L'autre griffe : la symetrie autour de la diagonale du manche."""
    return [(CU - (v - CV), CV - (u - CU)) for u, v in pts]


def eclaire(T, ecl=0):
    return lambda k, t: T[max(0, min(6, (5 if k > 0.45 else 4 if k > 0 else 3 if k > -0.5 else 2) + ecl))]


GRIFFE = [(0.70, 0.50), (0.56, 0.49), (0.53, 0.33), (0.62, 0.19)]


def rond(n, u0, v0, r, T, cabochon=0, gemme=VIOLET):
    """Le collier ou les griffes se rejoignent ; cabochon : le rayon de la pierre."""
    def ton(x, y):
        u, v = uv(n, x, y)
        a, b = (u - u0) / r, (v - v0) / r
        d = math.hypot(a, b)
        if d > 1:
            return None
        if d < cabochon:
            return gemme[5 if a + b < -0.35 and d > 0.15 else 3 if a + b < 0.15 else 2]
        if d < cabochon + 0.2 and cabochon:
            return T[1]
        return T[5 if a + b < -0.7 else 4 if a + b < 0 else 3 if a + b < 0.7 else 2]

    return K.piece(n, ton)


def facettes(n, u0, v0, h, l, T, encre=TRAIT, angle=0.0):
    """Un cristal allonge, a deux pointes ; quatre facettes, une arete claire."""
    ca, sa = math.cos(angle), math.sin(angle)

    def ton(x, y):
        u, v = uv(n, x, y)
        a, b = ((u - u0) * ca + (v - v0) * sa) / l, (-(u - u0) * sa + (v - v0) * ca) / h
        if abs(a) > 1 or abs(b) > 1 or abs(a) + max(0, abs(b) - 0.35) / 0.65 > 1:
            return None
        if abs(a) < 0.2:
            return T[5 if b < 0.2 else 4]
        return T[(4 if b < -0.1 else 3) if a < 0 else (2 if b < 0.3 else 1)]

    return K.piece(n, ton, encre)


def bagues64(s, k):
    """L'ebene : des viroles d'or, une prise de cuir violet, un pommeau d'or."""
    o = M.OR[5 if k < -0.4 else 4 if k < 0.1 else 3 if k < 0.6 else 1]
    if s < -0.60 or any(abs(s - c) < 0.018 for c in (-0.40, -0.08, 0.20)):
        return o
    if -0.40 < s < -0.08:
        return VIOLET[(3 if k < -0.4 else 2 if k < 0.5 else 1) - (round(s * 64 + k * 3) % 5 == 0)]
    return None


def bagues32(s, k):
    if s < -0.58 or abs(s - 0.03) < 0.04 or abs(s + 0.27) < 0.04:
        return M.ACIER[5 if k < -0.4 else 4 if k < 0.2 else 2]
    return None


def helice(s, k):
    """L'arcane : un fil d'or et un fil de lumiere s'enroulent autour du cristal de nuit."""
    if s < -0.565:
        return M.OR[5 if k < -0.4 else 4 if k < 0.1 else 3 if k < 0.6 else 1]
    a = math.sin(s * 34)
    if math.cos(s * 34) > -0.2 and abs(k - a) < 0.26:
        return M.OR[5 if k < 0 else 4]
    if math.cos(s * 34 + math.pi) > -0.2 and abs(k + a) < 0.2:
        return VIOLET[4]
    return None


def etoile(n, u0, v0, r):
    """L'etoile blanche au coeur de la flamme."""
    def ton(x, y):
        u, v = uv(n, x, y)
        a, b = abs(u - u0) / r, abs(v - v0) / r
        return (VIOLET[5] if a + b < 0.75 else (255, 255, 255)) if math.sqrt(a) + math.sqrt(b) < 1.02 else None

    return K.piece(n, ton, VIOLET[4])


def bagues96(s, k):
    """Le fil d'or et le fil de lumiere, coupes par une prise sombre entre deux viroles."""
    if any(abs(s - c) < 0.02 for c in (-0.20, 0.06)):
        return M.OR[5 if k < -0.4 else 4 if k < 0.1 else 3 if k < 0.6 else 1]
    if -0.20 < s < 0.06:
        return EBENE[(5 if k < -0.4 else 4 if k < 0.2 else 2) - (round(s * 96 - k * 4) % 6 < 2)]
    if -0.565 <= s < -0.53:
        s = -0.6  # la virole de la pointe, un peu plus haute
    return helice(s, k)


COL = (CU - 0.135, CV + 0.135)
TETE = {32: 26, 64: 46, 96: 68}  # la tete est dessinee sur une grille plus petite, puis posee au bout du manche
TEINTES = {
    32: dict(largeur=2, bois=NOEUD, noeuds=0.3, griffe=eclaire(M.ACIER), l=0.06, bagues=bagues32, haut=0.0),
    64: dict(largeur=3, bois=EBENE, griffe=eclaire(M.OR), l=0.055, bagues=bagues64, haut=0.02),
    96: dict(largeur=4, bois=NUIT, bagues=bagues96, bas=-0.61, haut=-0.10),
}


def tete(n, t):
    if n == 96:
        return astrolabe(TETE[n])
    n = TETE[n]
    griffes = [("Griffe gauche", griffe(n, GRIFFE, t["l"], t["griffe"])), ("Griffe droite", griffe(n, reflet(GRIFFE), t["l"], t["griffe"]))]
    if n == TETE[64]:
        pierre = facettes(n, CU + 0.008, CV - 0.045, 0.115, 0.06, [VIOLET[1], VIOLET[2], VIOLET[3], VIOLET[3], VIOLET[4], VIOLET[5]], VIOLET[0])
        return [("Flamme", flamme(n, t)), ("Améthyste", pierre)] + griffes + [("Collier", rond(n, *COL, 0.085, M.OR, 0.5))]
    return [("Flamme", flamme(n, t))] + griffes + [("Collier", rond(n, *COL, 0.08, M.ACIER))]


def baton(n, t):
    pieces = [("Manche", manche(n, t))]
    if n == 96:
        pieces.append(("Pointe", facettes(n, 0.277, 0.933, 0.066, 0.038, VIOLET, TRAIT, math.pi / 4)))
    for nom, im in tete(n, t):  # le decalage garde la tete et le manche sur la meme diagonale
        c = Image.new("RGBA", (n * 5 // 4, n), (0, 0, 0, 0))
        c.paste(im, (round((CU + CV) * (n - TETE[n])), 0))
        pieces.append((nom, c))
    return pieces


def superposer(ims):
    im = ims[0].copy()
    for i in ims[1:]:
        im.alpha_composite(i)
    return im


def trace(n, pts, ton, encre=ENCRE):
    """Des disques le long d'une ligne [(u, v, rayon)] ; ton(k, t, u, v) : l'eclairage, et 0 au debut, 1 a la fin."""
    pts = [(u, v, r, i / (len(pts) - 1)) for i, (u, v, r) in enumerate(pts)]

    def f(x, y):
        u, v = uv(n, x, y)
        d, cu, cv, r, t = min((math.hypot(u - p[0], v - p[1]) / p[2],) + p for p in pts)
        return ton(-((u - cu) * 0.6 + (v - cv) * 0.8) / r, t, u, v) if d <= 1 else None

    return K.piece(n, f, encre)


def coller(n, lignes, x0, y0, pal):
    im = Image.new("RGBA", (n * 5 // 4, n), (0, 0, 0, 0))
    im.alpha_composite(E.grille(lignes, pal), (x0, y0))
    return im


def astrolabe(n):
    """Trois anneaux d'or tournent autour de la flamme ; chacun passe derriere, puis devant."""
    def anneau_(rx, ry, ang, r, devant):
        pts = []
        for i in range(241):
            a = i / 240 * 2 * math.pi
            x, y = rx * math.cos(a), ry * math.sin(a)
            pts.append((CU + x * math.cos(ang) - y * math.sin(ang), CV - 0.01 + x * math.sin(ang) + y * math.cos(ang), r))

        def ton(k, t, u, v):
            if devant is not None and (t < 0.5) != devant:
                return None
            return M.OR[5 if k > 0.35 else 4 if k > -0.2 else 2]

        return trace(n, pts, ton)

    def perle(u, v, r):
        return rond(n, u, v, r, VIOLET + [VIOLET[5]])

    arriere = superposer([anneau_(0.30, 0.11, -0.45, 0.014, False), anneau_(0.30, 0.10, 0.75, 0.014, False)])
    avant = superposer([anneau_(0.30, 0.11, -0.45, 0.014, True), anneau_(0.30, 0.10, 0.75, 0.014, True)])
    return [("Grand anneau", anneau_(0.315, 0.315, 0, 0.02, None)), ("Anneaux, derrière", arriere), ("Flamme", flamme(n, {"flamme": (0.86, 1.0)})),
                     ("Étoile", etoile(n, CU, CV + 0.02, 0.10)), ("Anneaux, devant", avant),
                     ("Perles", superposer([perle(CU, CV - 0.325, 0.035), perle(CU + 0.315, CV - 0.01, 0.035), perle(CU - 0.315, CV - 0.01, 0.03), perle(CU, CV + 0.305, 0.03)]))] + [("Collier", rond(n, COL[0] - 0.09, COL[1] + 0.09, 0.07, M.OR, 0.5))]


def bois(k, t, u, v):
    return NOEUD[5 if k > 0.35 else 3 if k > -0.45 else 2]


def manche16(bout):
    n = 16
    pts = [(0.215 + (bout[0] - 0.215) * i / 20, 0.98 + (bout[1] - 0.98) * i / 20, 0.07) for i in range(21)]
    return pts


def crosse_noueuse():
    """Une branche recourbee en crosse autour de la flamme."""
    n, cu, cv, r = 16, 0.86, 0.335, 0.25
    arc = [(cu + r * math.cos(a), cv + r * math.sin(a), 0.07 - 0.03 * i / 30) for i in range(31) for a in (3 * math.pi / 4 + i / 30 * 1.28 * math.pi,)]
    im = trace(n, manche16(arc[0][:2]) + arc, bois)
    for p, c in (((7, 10), H.FER[5]), ((8, 10), H.FER[3]), ((9, 10), H.OXYDE[0]), ((8, 9), H.FER[5]), ((9, 9), H.OXYDE[1]), ((10, 9), H.OXYDE[0])):
        im.putpixel(p, c + (255,))  # le collier de fer rouille
    return [("Branche", im), ("Flamme", coller(n, FLAMME16, 11, 2, PAL16))]


def calques(n):
    if n == 8:
        return [("Bâton", E.grille(BOIS8, PAL8))]
    if n == 16:
        return crosse_noueuse()
    return baton(n, TEINTES[n])


if __name__ == "__main__":
    K.ecrire("baton", "Le bâton du Mage, de la branche à l'arcane", HERE, calques, TITRES)
