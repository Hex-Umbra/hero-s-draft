"""Le casque a cornes du Berserker, seul, du bois a la fureur : python casque.py

Les matieres sont celles des haches (../2026-12-17_haches_berserker/). Le regard rouge reste aux cinq paliers.
Coordonnees en fractions de la hauteur : x depuis l'axe, y vers le bas ; l'image a les proportions de la fenetre de la
carte (5:4). Les formes sont symetriques, l'eclairage non : la lumiere vient d'en haut a gauche.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_haches_berserker"))

import haches as H  # noqa: E402

E, M, ENCRE = H.E, H.M, H.ENCRE
BRONZE = [(52, 28, 26), (88, 50, 34), (128, 78, 44), (168, 108, 58), (204, 146, 82), (232, 188, 124), (248, 222, 170)]
NUIT = [(14, 10, 20), (34, 12, 22), (70, 14, 26)]
REGARD = [(150, 20, 34), (236, 48, 44), (255, 150, 110)]

BOIS8 = [
    "h........i",
    "hh..gf..ii",
    ".hhwggfii.",
    "..wggffd..",
    "..bbbbbb..",
    "..gRgfRd..",
    "..gkgfkd..",
    "..f.kk.d..",
]
PAL8 = {"h": (232, 198, 140), "i": (204, 164, 106), "w": (206, 152, 88), "g": (170, 116, 64), "f": (142, 92, 50), "d": (106, 66, 38), "b": (92, 54, 36),
        "k": (44, 26, 26), "R": (214, 56, 46)}

FER16 = [  # o et O : la rouille
    ".kik............kIk.",
    ".kik...kkkkkk...kIk.",
    ".kiik.kwwasssk.kIIk.",
    ".kiijkwwaasssdkjIIk.",
    "..kijkwaoassddkjIk..",
    "..kjjkwaoOssodkjJk..",
    "...kkbbbbbBBBBBkk...",
    "....kbbbbbBBBBBk....",
    "....kwRRkaskRRsk....",
    "....kwkRRasRRkdk....",
    "....kwakkaskksdk....",
    "....kwaakaskosdk....",
    "....koaakkkkOsdk....",
    ".....kOakkkksdk.....",
    "......kakkkksk......",
    ".......k....k.......",
]
PAL16 = {"k": ENCRE, "i": H.OS[4], "I": H.OS[3], "j": H.OS[2], "J": H.OS[1], "w": H.FER[6], "a": H.FER[4], "s": H.FER[2], "d": H.FER[1], "b": BRONZE[3], "B": BRONZE[2],
         "R": REGARD[1], "o": H.OXYDE[1], "O": H.OXYDE[0]}

# --- 32 a 96 : la moitie droite de chaque piece -------------------------------------------------------------------
SIMPLE = dict(
    timbre=[(0, 0.13), (0.09, 0.145), (0.18, 0.20), (0.245, 0.30), (0.265, 0.42), (0.265, 0.50), (0, 0.50)],
    bandeau=[(0, 0.43), (0.275, 0.43), (0.285, 0.55), (0, 0.55)],
    nasal=[(0, 0.46), (0.045, 0.46), (0.038, 0.64), (0.058, 0.74), (0, 0.80)],
    joue=[(0.275, 0.50), (0.28, 0.70), (0.235, 0.85), (0.15, 0.97), (0.105, 0.93), (0.115, 0.80), (0.10, 0.71), (0.19, 0.675), (0.215, 0.61), (0.21, 0.50)],
    dedans=[(0, 0.48), (0.24, 0.48), (0.24, 0.75), (0.14, 0.93), (0, 0.90)],
    cornes=[dict(axe=((0.23, 0.37), (0.43, 0.46), (0.55, 0.30), (0.515, 0.04)), l=0.088)], bague=0.16, oeil=(0.125, 0.61, 0.052, 0.021))
# la legendaire : des cornes plus longues qui se referment, deux autres aux joues, une crete, des crocs
FURIE = dict(
    timbre=[(0, 0.10), (0.035, 0.17), (0.10, 0.17), (0.185, 0.225), (0.25, 0.32), (0.265, 0.42), (0.265, 0.50), (0, 0.50)],
    bandeau=[(0, 0.40), (0.05, 0.44), (0.16, 0.42), (0.29, 0.375), (0.295, 0.52), (0.20, 0.545), (0.10, 0.575), (0, 0.60)],
    nasal=[(0, 0.37), (0.035, 0.42), (0.05, 0.50), (0.034, 0.66), (0.062, 0.75), (0, 0.85)],
    joue=[(0.275, 0.48), (0.295, 0.66), (0.265, 0.80), (0.235, 0.84), (0.215, 0.95), (0.185, 0.88), (0.135, 0.985), (0.10, 0.88), (0.118, 0.79), (0.095, 0.72), (0.19, 0.685), (0.22, 0.62), (0.21, 0.48)],
    dedans=[(0, 0.48), (0.24, 0.48), (0.24, 0.75), (0.13, 0.90), (0, 0.88)],
    cornes=[dict(axe=((0.25, 0.62), (0.36, 0.69), (0.44, 0.66), (0.47, 0.53)), l=0.045), dict(axe=((0.23, 0.36), (0.52, 0.52), (0.68, 0.18), (0.43, 0.035)), l=0.098)], bague=0.15, oeil=(0.128, 0.63, 0.06, 0.024))
FORMES = {32: SIMPLE, 64: SIMPLE, 96: FURIE}


def masque(n, pts):
    """Les pixels de la piece et de son reflet, en (x, y)."""
    k, w = 8, n * 5 // 4
    im = Image.new("L", (w * k, n * k), 0)
    ImageDraw.Draw(im).polygon([((w / 2 + x * n) * k, y * n * k) for x, y in pts], fill=255)
    px = im.resize((w, n), Image.BOX).load()
    return {(x, y) for y in range(n) for x in range(w) if px[max(x, w - 1 - x), y] >= 128}


def piece(n, ton, encre=ENCRE):
    w = n * 5 // 4
    im = Image.new("RGBA", (w, n), (0, 0, 0, 0))
    plein = {(x, y): c for y in range(n) for x in range(w) for c in (ton(x, y),) if c}
    for x, y in plein:
        for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if encre and q not in plein and 0 <= q[0] < w and 0 <= q[1] < n:
                im.putpixel(q, encre + (255,))
    for p, c in plein.items():
        im.putpixel(p, c + (255,))
    return im


def xy(n, x, y):
    return (x + 0.5 - n * 5 / 8) / n, (y + 0.5) / n


def corne(n, c, cote, ton):
    """Des disques de plus en plus petits le long d'une courbe ; ton(k, t) : l'eclairage, et 0 a l'attache, 1 au bout."""
    a = c["axe"]
    pts = []
    for i in range(81):
        t = i / 80
        b = [(1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t * t * (1 - t), t ** 3]
        pts.append((cote * sum(k * p[0] for k, p in zip(b, a)), sum(k * p[1] for k, p in zip(b, a)), c["l"] * (1 - t) ** 0.75 + 0.35 / n, t))

    def f(x, y):
        u, v = xy(n, x, y)
        d, cx, cy, r, t = min((math.hypot(u - px, v - py) / r, px, py, r, t) for px, py, r, t in pts)
        return ton(-((u - cx) * 0.6 + (v - cy) * 0.8) / r, t) if d <= 1 else None

    return piece(n, f)


def bombe(n, x, y):
    """L'eclairage du timbre, de 0 (ombre) a 1 (lumiere) : une demi-sphere."""
    u, v = xy(n, x, y)
    a, b = u / 0.30, (v - 0.46) / 0.36
    return (-a * 0.55 - b * 0.6 + math.sqrt(max(0, 1 - a * a - b * b)) * 0.45) / 1.0


def seuil(v, bornes):
    return sum(v > b for b in bornes)


def casque(n, t):
    """t : les teintes et les ornements du palier."""
    f = FORMES[n]
    T, G = t["metal"], t["garni"]
    b0 = t.get("plat", 2)
    e = {c: H.relief(masque(n, f[c])) for c in ("timbre", "bandeau", "nasal", "joue")}
    dedans = masque(n, f["dedans"])
    ou, ov, ol, oh = f["oeil"]

    def biseau(c, x, y, S, k):
        d, l = e[c][x, y]
        if d < 1.5:
            return S[min(6, k + 2) if l > 0.3 else max(0, k - 2) if l < -0.3 else k]
        return None

    def interieur(x, y):
        if (x, y) not in dedans:
            return None
        u, v = xy(n, x, y)
        r = math.hypot((abs(u) - ou) / 0.10, (v - ov) / 0.07)
        return NUIT[2 if r < 0.75 and n > 32 else 1 if r < 1.1 else 0]

    def yeux(x, y):
        u, v = xy(n, x, y)
        du = abs(u) - ou
        dv = v - (ov - du * 0.45)  # penches vers le nasal : un regard mauvais
        m = abs(du) / ol + abs(dv) / oh
        if abs(du) > ol or abs(dv) > oh * (1.15 - 0.6 * (abs(du) / ol) ** 2) + 0.1 / n:
            return None
        return REGARD[(2 if m < 0.75 else 1) if n > 32 else 1]

    def timbre(x, y):
        if (x, y) not in e["timbre"]:
            return None
        u, v = xy(n, x, y)
        orne = t.get("timbre") and t["timbre"](x, y, u, v)
        if orne:
            return orne
        if abs(u) < 0.02:  # l'arete
            return T[min(6, b0 + 3)] if u < 0 else T[max(0, b0 - 1)]
        k = seuil(bombe(n, x, y), (0.05, 0.35, 0.62, 0.85)) + b0 - 2
        return T[max(0, min(6, k))]

    def joues(x, y):
        if (x, y) not in e["joue"]:
            return None
        u, v = xy(n, x, y)
        orne = t.get("joue") and t["joue"](x, y, u, v)
        k = b0 + (1 if u < 0 else 0) - (1 if v > 0.82 else 0)
        return biseau("joue", x, y, T, k) or orne or T[k]

    def bandeau(x, y):
        if (x, y) not in e["bandeau"]:
            return None
        u, v = xy(n, x, y)
        k = 3 if u < -0.1 else 2 if u < 0.12 else 1
        for cu in (0.09, 0.165, 0.24):  # les rivets
            du, dv = abs(u) - cu, v - (0.49 if n < 96 else 0.515 - cu * 0.28)
            if max(abs(du), abs(dv)) < (0.75 if n == 32 else 1.3) / n + (0.004 if n > 64 else 0):
                return G[6 if (du * (1 if u > 0 else -1) + dv) < 0 else 4] if n > 32 else G[6 if u < 0.1 else 5]
        return biseau("bandeau", x, y, G, k) or G[k]

    def nasal(x, y):
        if (x, y) not in e["nasal"]:
            return None
        return t.get("nasal", T)[5 if x < n * 5 // 8 else 2]

    cornes = []
    for i, c in enumerate(f["cornes"]):
        for cote, cle in ((-1, "gauche"), (1, "droite")):
            nom = "Corne" if c is f["cornes"][-1] else "Corne de joue"
            cornes.append((f"{nom} {cle}", corne(n, c, cote, t["corne"])))
    return cornes + [("Intérieur", piece(n, interieur)), ("Regard", piece(n, yeux, None)), ("Timbre", piece(n, timbre)), ("Joues", piece(n, joues)),
                     ("Bandeau", piece(n, bandeau)), ("Nasal", piece(n, nasal))]


def ivoire(n, bague=None, bout=None):
    """Une corne d'ivoire, brunie a l'attache, avec ses anneaux de croissance."""
    def ton(k, t):
        if bague and t < FORMES[n]["bague"]:
            return bague[5 if k > 0.45 else 3 if k > -0.3 else 1]
        if bout and t > 0.86:
            return bout[5 if k > 0 else 3]
        c = 4 if k > 0.4 else 3 if k > -0.25 else 2 if k > -0.7 else 1
        if t < 0.62 and (t * (26 if n > 32 else 16)) % 3 < 0.8:
            c -= 1
        return H.OS[max(0, c - (t < 0.28))]

    return ton


def peinture(n):
    """Trois traits de peinture de guerre sur chaque joue, sous le regard."""
    def ton(x, y, u, v):
        for k in range(3):
            if abs(abs(u) - 0.15 - k * 0.048 + (v - 0.76) * 0.12) < 0.0125 and 0.715 - k * 0.01 < v < 0.86 - k * 0.035:
                return M.RUBIS[3 if u < 0 else 2]
        return None

    return ton


def braise(k, t):
    """Les cornes de la legendaire : la pierre noire a l'attache, la braise au bout."""
    if t < 0.15:
        return M.OR[5 if k > 0.45 else 3 if k > -0.3 else 1]
    if t < 0.42:
        return H.CENDRE[4 if k > 0.5 else 2 if k > -0.4 else 1]
    q = (t - 0.42) / 0.58 * 5.2 + k * 0.9
    return H.BRAISE[max(0, min(6, 1 + int(q + 0.5)))]


FENTES = [[(0.06, 0.39), (0.075, 0.33), (0.05, 0.28), (0.08, 0.22)], [(0.075, 0.33), (0.13, 0.30), (0.14, 0.25)], [(0.17, 0.40), (0.19, 0.35), (0.17, 0.31), (0.215, 0.29)]]
FENTES_JOUE = [[(0.28, 0.60), (0.245, 0.68), (0.20, 0.73), (0.155, 0.80), (0.15, 0.90)], [(0.20, 0.73), (0.225, 0.80), (0.21, 0.87)]]


def lave(fentes):
    segs = [(p, q) for l in fentes for p, q in zip(l, l[1:])]

    def ton(x, y, u, v):
        d = min(H.segment(abs(u), v, p, q) for p, q in segs) * 96
        return H.BRAISE[5 if d < 0.45 else 4] if d < 0.75 else H.BRAISE[2] if d < 1.6 else None

    return ton


CENDRES = [(14, 10, 18), (24, 16, 28), (38, 25, 38), (54, 35, 48), (74, 49, 60), (100, 68, 76), (130, 92, 96)]
TEINTES = {
    32: dict(metal=M.ACIER, garni=BRONZE, corne=ivoire(32), plat=3),
    64: dict(metal=H.NOIR, garni=M.OR, nasal=M.OR, corne=ivoire(64, M.OR, M.OR), plat=2, joue=peinture(64)),
    96: dict(metal=CENDRES, garni=M.OR, nasal=M.OR, corne=braise, plat=2, timbre=lave(FENTES), joue=lave(FENTES_JOUE)),
}


def calques(n):
    if n in (8, 16):
        return [("Casque", E.grille(*((BOIS8, PAL8) if n == 8 else (FER16, PAL16))))]
    return casque(n, TEINTES[n])


def ecrire(nom, titre, dossier, calques, titres):
    """La planche, les PNG et les .aseprite d'une serie de cinq paliers en 5:4."""
    H.HERE, H.calques, H.TITRES = dossier, calques, titres
    for n in E.TAILLES:
        H.image(n).save(os.path.join(dossier, f"{nom}_{n}.png"))
    H.planche(titre).save(os.path.join(dossier, "planche.png"))
    H.aseprites(nom)


if __name__ == "__main__":
    ecrire("casque", "Le casque du Berserker, du bois à la fureur", HERE, calques, H.TITRES)
