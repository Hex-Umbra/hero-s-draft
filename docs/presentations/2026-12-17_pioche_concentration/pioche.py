"""Le sujet de Concentration, seul : une pioche et les deux cartes qui en sortent, du bois a la lumiere.

    python pioche.py

La carte fait piocher deux cartes : il y en a toujours deux, jamais plus. Le losange d'or au centre de chaque carte
reste aux cinq paliers. Le bandeau USAGE UNIQUE couvre le bas de l'image, a droite du milieu : rien d'important n'y va.
Coordonnees en fractions de la hauteur, u de 0 a 1,25 ; dans une carte, a et b sont des demi-pixels comptes depuis son centre.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_baton_mage"))

import baton as B  # noqa: E402

K, H, E, M = B.K, B.H, B.E, B.M
ENCRE, OR, ACIER = B.ENCRE, M.OR, M.ACIER
TITRES = {8: "Planchettes de bois", 16: "Cuir et parchemin", 32: "Papier et acier", 64: "Émail, or et saphir", 96: "Lumière"}

PAPIER = [(150, 122, 108), (196, 172, 146), (228, 210, 180), (246, 236, 212), (255, 251, 238)]
SAPHIR = [(12, 18, 52), (22, 36, 92), (36, 62, 142), (62, 106, 200), (118, 168, 238), (206, 232, 255)]
CYAN = [(14, 58, 92), (26, 112, 152), (58, 184, 212), (140, 236, 240), (232, 255, 252)]

BOIS8 = [
    ".......ccc",
    ".......cyc",
    "...ccc.cyc",
    "...cyc.ccd",
    "bbbcyc....",
    "bybccd....",
    "bybD......",
    "bbDD......",
]
PAL8 = {"c": (222, 178, 118), "d": (178, 128, 76), "b": (142, 92, 54), "D": (94, 58, 38), "y": (248, 196, 66)}

FACE16 = [
    ".kkkkk.",
    "kPPPPPk",
    "kPppppk",
    "kPpgppk",
    "kpgygpk",
    "kpgygqk",
    "kppgpqk",
    "kppppqk",
    "kpqqqk.",
    ".kkkk..",
]
DOS16 = [  # i, o : les coins de fer et leur rouille
    ".kkkkkkk.",
    "kiillloik",
    "killlllok",
    "klllgllmk",
    "kllgygmmk",
    "kllgygmmk",
    "klllgmmmk",
    "kolmmmmik",
    "koimmmiik",
    "kPPPPPPPk",
    "kqqqqqqqk",
    ".kkkkkkk.",
]
PAL16 = {"k": ENCRE, "P": PAPIER[3], "p": PAPIER[2], "q": PAPIER[1], "g": OR[3], "y": OR[5], "l": (152, 82, 58), "m": (116, 58, 48), "i": H.FER[4], "o": H.OXYDE[1]}


def tourner(n, dx, dy, angle):
    """Une rotation en trois glissements entiers : chaque pixel va sur un seul pixel, les filets ne se coupent pas."""
    t = math.radians(angle)
    if n < 64:  # sur une petite grille, un seul glissement : les cotes restent droits
        return dx, dy - round(math.sin(t) * dx)
    k, z = math.tan(t / 2), math.sin(t)
    a = dx + round(k * dy)
    b = dy - round(z * a)
    return a + round(k * b), b


def carte(n, cx, cy, hw, hh, angle, ton, encre=ENCRE, forme=None, pile=()):
    """Une carte tournee, de demi-cotes (hw, hh) en pixels, centree en (cx, cy) ; ton(a, b, d) : d = 0 au bord, puis
    1, 2... vers l'interieur ; forme(a, b) peut remplacer le rectangle ; pile : les teintes des cartes du dessous."""
    X0, Y0 = round(cx * n), round(cy * n)

    def bord(a, b):
        d = forme(a, b) if forme else min(hw - abs(a), hh - abs(b))
        return -1 if d < 0 or not forme and n >= 64 and hw - abs(a) + hh - abs(b) < 1.5 else int(d)

    def brut(x, y):
        a, b = tourner(n, x + 0.5 - X0, y + 0.5 - Y0, angle)
        d = bord(a, b)
        if d >= 0 or not pile:
            return ton(a, b, d) if d >= 0 else None
        return next((c for k, c in enumerate(pile) if bord(a - (k + 1) // 3, b - k - 1) >= 0), None)

    pixels = {(x, y): c for y in range(n) for x in range(n * 5 // 4) for c in (brut(x, y),) if c}
    for x, y in [p for p in pixels if sum((p[0] + i, p[1] + j) in pixels for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))) < 2]:
        del pixels[x, y]  # les pixels qui depassent d'un coin
    return K.piece(n, lambda x, y: pixels.get((x, y)), encre)


def dans(a, b, l, h):
    """0 au centre d'un losange, 1 sur son bord."""
    return abs(a) / l + abs(b) / h


def lumiere(T, a, b, clair=5, sombre=2):
    """Un filet de metal : clair en haut a gauche, sombre en bas a droite."""
    return T[clair if a + b < -2 else (clair + sombre + 1) // 2 if a + b < 4 else sombre]


def pioche(n, cx, cy, hw, hh, angle, dos, pile):
    """La pioche, en deux calques : la tranche des cartes, puis le dos de la premiere."""
    tranche = carte(n, cx, cy, hw, hh, angle, lambda a, b, d: pile[0], pile=pile)
    return [("Tranche", tranche), ("Pioche", carte(n, cx, cy, hw, hh, angle, dos))]


def rare():
    n = 32

    def losange(a, b):
        return OR[5 if a + b < -1 else 4 if a + b < 1 else 2] if abs(a) + abs(b) < 3.5 else None

    def face(a, b, d):
        if d == 0 and abs(a) > 3 and abs(b) > 5:  # des coins d'acier
            return lumiere(ACIER, a, b, 3, 1)
        if d == 1:  # un filet bleu
            return SAPHIR[4]
        return losange(a, b) or PAPIER[3 if a + b < 6 and d or a + b < 0 else 2]

    def dos(a, b, d):
        if d == 0:
            return lumiere(ACIER, a, b, 5, 3)
        return losange(a, b) or SAPHIR[4 if d == 2 else 3 if a + b < 0 else 2]

    return pioche(n, 0.27, 0.50, 7, 9, -12, dos, (PAPIER[1], PAPIER[3], PAPIER[1], PAPIER[3])) + [
        ("Première carte", carte(n, 0.69, 0.45, 6, 8, 0, face)), ("Seconde carte", carte(n, 1.03, 0.33, 6, 8, 13, face))]


def epique():
    n = 64

    def pierre(a, b, l, h):
        k = dans(a, b, l, h)
        if k >= 1:
            return None
        return lumiere(OR, a, b) if k > 0.74 else SAPHIR[5 if a < 0 and b < -1 else 4 if a + b < 0 else 3 if a + b < 3 else 2]

    def face(a, b, d):
        if d == 0:
            return lumiere(OR, a, b)
        if d == 2 or abs(a) < 1 and d in (3, 4):
            return OR[3]
        if 0 <= dans(abs(a) - 6, abs(b) - 10, 2, 2) < 1:
            return SAPHIR[3]
        return pierre(a, b, 7, 9) or PAPIER[4 if a + b < -6 else 3 if a + b < 10 else 2]

    def dos(a, b, d):
        if d <= 1:
            return lumiere(OR, a, b)
        if d == 3 or 9.5 < abs(a) + abs(b) * 0.75 < 10.8:
            return OR[3]
        return pierre(a, b, 7, 10) or SAPHIR[3 if a + b < -8 else 2 if a + b < 9 else 1]

    return pioche(n, 0.27, 0.47, 13, 17, -12, dos, (OR[1], PAPIER[2], PAPIER[3], PAPIER[1]) * 2) + [
        ("Première carte", carte(n, 0.67, 0.45, 11, 16, 0, face)), ("Seconde carte", carte(n, 1.03, 0.35, 11, 16, 13, face))]


def oeil(a, b, l, h, T):
    """Le losange d'or s'ouvre : un oeil de lumiere dedans."""
    k = dans(a, b, l, h)
    if k >= 1:
        return None
    if k > 0.76:
        return lumiere(OR, a, b)
    paupiere = math.hypot(a, abs(b) + l * 0.42)
    if paupiere < l * 0.78:
        r = math.hypot(a, b)
        return (255, 255, 255) if r < l * 0.13 else T[0] if r < l * 0.2 else T[3] if r < l * 0.34 else T[4]
    return SAPHIR[1]


def legendaire():
    n = 96

    def gothique(a, b):
        """Une ogive en haut et en bas, des epaules rentrees."""
        q = abs(a) / 16
        return min(16 - abs(a) - (abs(b) > 17), 21 + (6.5 * (1 - q / 0.62) ** 1.15 if q < 0.62 else -1) - abs(b))

    def face(a, b, d):
        if d <= 1:
            return lumiere(OR, a, b)
        c = oeil(a, b, 11, 13, CYAN)
        if c:
            return c
        if d == 2:
            return SAPHIR[0]
        if d == 4:
            return CYAN[3]
        if abs(a) < 1 and 14 < abs(b) < 19 or dans(abs(a) - 8, abs(b) - 13, 2, 2) < 1:
            return CYAN[4]
        t = math.hypot(a, b) / 24
        return CYAN[2 if t < 0.56 else 1 if t < 0.82 else 0]

    def dos(a, b, d):
        if d <= 1:
            return lumiere(OR, a, b)
        c = oeil(a, b, 13, 16, CYAN)
        if c:
            return c
        if d == 3 or 17 < abs(a) + abs(b) * 0.8 < 18.4:
            return OR[3]
        if d > 4 and (int(a + 40) * 7 + int(b + 40) * 13) % 61 == 0:
            return CYAN[3]
        return SAPHIR[2 if a + b < -8 else 1 if a + b < 12 else 0]

    def ruban(p, r):
        pts = [tuple(sum(m * q[i] for m, q in zip(((1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t * t * (1 - t), t ** 3), p)) for i in (0, 1)) for t in (k / 60 for k in range(61))]
        return B.trace(n, [(u, v, r * (0.5 + 0.5 * i / 60)) for i, (u, v) in enumerate(pts)], lambda k, t, u, v: CYAN[3 if k > -0.3 else 2], CYAN[1])

    rubans = B.superposer([ruban(((0.34, 0.40), (0.36, 0.10), (0.56, 0.06), (0.66, 0.22)), 0.02), ruban(((0.22, 0.40), (0.22, -0.02), (0.74, -0.06), (1.03, 0.10)), 0.02)])
    eclats = B.superposer([B.facettes(n, u, v, 0.034, 0.022, [OR[k] for k in (1, 2, 3, 4, 5, 6)], ENCRE) for u, v in ((0.09, 0.22), (0.47, 0.27), (0.84, 0.80), (1.17, 0.74))])
    pile = (OR[1], SAPHIR[3], CYAN[3], SAPHIR[3], SAPHIR[1]) * 2
    return [("Rubans de lumière", rubans)] + pioche(n, 0.27, 0.56, 19, 24, -12, dos, pile) + [
        ("Première carte", carte(n, 0.67, 0.49, 0, 0, 0, face, forme=gothique)), ("Seconde carte", carte(n, 1.04, 0.36, 0, 0, 13, face, forme=gothique)), ("Éclats", eclats)]


def calques(n):
    if n == 8:
        return [("Pioche et cartes", E.grille(BOIS8, PAL8))]
    if n == 16:
        return [("Pioche", B.coller(n, DOS16, 0, 4, PAL16)), ("Première carte", B.coller(n, FACE16, 7, 3, PAL16)), ("Seconde carte", B.coller(n, FACE16, 13, 0, PAL16))]
    return {32: rare, 64: epique, 96: legendaire}[n]()


if __name__ == "__main__":
    K.ecrire("pioche", "La pioche de Concentration, du bois à la lumière", HERE, calques, TITRES)
