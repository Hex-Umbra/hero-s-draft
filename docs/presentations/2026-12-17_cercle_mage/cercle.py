"""Le cercle arcanique du Mage, seul, de la branche a l'arcane : python cercle.py

Un cadre rond de la matiere du baton (../2026-12-17_baton_mage/), un voile de magie tendu dedans, un losange de
lumiere et un cristal blanc au centre. Le losange et le cristal restent aux cinq paliers. La lumiere vient d'en haut a
gauche. Le centre tombe entre quatre pixels : tout est symetrique.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_baton_mage"))

import baton as B  # noqa: E402

K, H, E, M = B.K, B.H, B.E, B.M
VIOLET, TRAIT, ENCRE = B.VIOLET, B.TRAIT, B.ENCRE
TITRES = B.TITRES
VOILE = [(24, 10, 52), (38, 15, 78), (54, 22, 108), (78, 32, 144), (112, 48, 190)]
BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))

BOIS8 = [
    "...bbbb.b.",
    "..bpvvpb..",
    ".bpvppvpb.",
    ".bvpwlpvd.",
    ".bvplwpvd.",
    ".bpvppvpd.",
    "..dpvvpd..",
    ".d.dddd...",
]
PAL8 = {"b": (146, 98, 56), "d": (106, 68, 40), "p": (54, 22, 108), "v": VIOLET[2], "l": VIOLET[4], "w": VIOLET[5]}

COURONNE16 = [  # une couronne de branches ; W et i : les attaches de fer, o et O : leur rouille
    ".......kkkkkk...k...",
    ".....kkcWWocckkkck..",
    "....kcccWiooeeeck...",
    "...kccee....eeejk...",
    "...kce........ejk...",
    "..kcce........eejk..",
    "..kce..........ejk..",
    "..kWi..........oOk..",
    "..kWo..........iOk..",
    "..kce..........ejk..",
    "..kcee........ejjk..",
    "...kee........jjk...",
    "...keeee....jjjjk...",
    "...kceeeoiOijjjk....",
    "..kckkkeoWOjjkk.....",
    "...k...kkkkkk.......",
]
PAL16 = {"k": ENCRE, "c": B.NOEUD[5], "e": B.NOEUD[3], "j": B.NOEUD[2], "W": H.FER[6], "i": H.FER[3], "o": H.OXYDE[1], "O": H.OXYDE[0]}
CRISTAL16 = ["wl", "wh", "wh", "hg"]


def polaire(n, x, y):
    """(i, j) depuis le centre, en pixels ; r en fraction de la hauteur ; l'angle, 0 a droite, vers le bas."""
    i, j = x + 0.5 - n * 5 / 8, y + 0.5 - n / 2
    return i, j, math.hypot(i, j) / n, math.atan2(j, i)


def piece(n, ton, encre=ENCRE):
    return K.piece(n, lambda x, y: ton(*polaire(n, x, y)), encre)


def jour(a):
    """1 face a la lumiere, en haut a gauche ; -1 a l'oppose."""
    return math.cos(a + 3 * math.pi / 4)


def anneau(n, r0, r1, T, motif=None, encre=ENCRE):
    """Un jonc rond ; motif(a, k, l) peut remplacer un ton, k va de 0 dedans a 1 dehors."""
    def ton(i, j, r, a):
        if not r0 <= r < r1:
            return None
        k = (r - r0) / (r1 - r0)
        l = jour(a) * (2 * k - 1) + 0.35 * jour(a)
        c = motif and motif(a, k, l)
        return c or T[5 if l > 0.75 else 4 if l > 0.2 else 3 if l > -0.3 else 2 if l > -0.8 else 1]

    return piece(n, ton, encre)


def voile(n, r1, rayons=0):
    def ton(i, j, r, a):
        if r >= r1:
            return None
        t = (BAYER[int(j) % 4][int(i) % 4] / 16 - 0.47) * (0.7 if n >= 64 else 0)
        k = 4.2 * (1 - r / r1) ** 0.8 + t + (0.7 if rayons and math.cos(a * rayons) > 0.3 else 0)
        return VOILE[max(0, min(4, int(k)))]

    return piece(n, ton, TRAIT)


def traits(n, test):
    """Des lignes de lumiere, sans contour ; test(i, j, r, a) rend une teinte ou None."""
    im = piece(n, test)
    px, garde = im.load(), [(x, y) for y in range(n) for x in range(im.width) if test(*polaire(n, x, y))]
    garde = set(garde)
    for y in range(n):
        for x in range(im.width):
            if (x, y) not in garde:
                px[x, y] = (0, 0, 0, 0)
    return im


def losange(n, R, c=VIOLET[3], e=1):
    """|i| + |j| = R : une diagonale nette, d'un pixel en un pixel."""
    return lambda i, j, r, a: c if R <= abs(i) + abs(j) < R + e else None


def polaires(nb, r, dec=0.0):
    return [(0.625 + r * math.cos(dec + k * 2 * math.pi / nb), 0.5 + r * math.sin(dec + k * 2 * math.pi / nb), dec + k * 2 * math.pi / nb) for k in range(nb)]


def cristal(n, h, l):
    return B.facettes(n, 0.625, 0.5, h, l, [VIOLET[1], VIOLET[2], VIOLET[3], VIOLET[4], VIOLET[5], (255, 255, 255)], VIOLET[1])


def peu_commune():
    n = 16
    return [("Voile", voile(n, 0.36)), ("Losange", traits(n, losange(n, 5))), ("Cristal", B.coller(n, CRISTAL16, 9, 6, B.PAL16 | {"l": (255, 255, 255)})),
            ("Couronne", E.grille(COURONNE16, PAL16))]


def rare():
    n = 32
    rivets = B.superposer([B.rond(n, u, v, 0.075, M.ACIER, 0.45) for u, v, _ in polaires(4, 0.40)])
    return [("Voile", voile(n, 0.34)), ("Losange", traits(n, losange(n, 9))), ("Cristal", cristal(n, 0.15, 0.10)),
            ("Bois", anneau(n, 0.32, 0.40, B.NOEUD)), ("Acier", anneau(n, 0.39, 0.465, M.ACIER)), ("Rivets", rivets)]


def epique():
    n = 64

    def ebene(a, k, l):
        if k < 0.2 or k > 0.8:
            return M.OR[5 if l > 0.6 else 4 if l > 0 else 3 if l > -0.6 else 2]
        s = (a / (2 * math.pi) * 40) % 1
        if 0.35 < k < 0.65 and s < 0.55 and abs(math.sin(2 * a)) > 0.45:  # les runes
            return VIOLET[3]
        return None

    def lignes(i, j, r, a):
        if 18 <= abs(i) + abs(j) < 20:
            return M.OR[5 if i + j < 0 else 4]
        return VIOLET[2] if abs(r - 0.325) < 0.009 else None

    pierres = B.superposer([p for u, v, a in polaires(4, 0.405) for p in (
        B.rond(n, u, v, 0.085, M.OR), B.facettes(n, u, v, 0.068, 0.05, VIOLET, TRAIT, a + math.pi / 2))])
    perles = B.superposer([B.rond(n, u, v, 0.034, VIOLET[:5] + [VIOLET[5]] * 2) for u, v, _ in polaires(4, 0.30)])
    return [("Voile", voile(n, 0.36)), ("Losange", traits(n, lignes)), ("Perles", perles), ("Cristal", cristal(n, 0.17, 0.095)),
            ("Ébène et or", anneau(n, 0.345, 0.46, B.EBENE, ebene)), ("Améthystes", pierres)]


def legendaire():
    n = 96

    def nuit(a, k, l):
        if k < 0.2 or k > 0.8:
            return M.OR[5 if l > 0.6 else 4 if l > 0 else 3 if l > -0.6 else 2]
        s = (a / (2 * math.pi) * 48) % 1
        return VIOLET[4] if 0.35 < k < 0.65 and s < 0.5 else None

    def lignes(i, j, r, a):  # l'etoile a huit branches : deux carres croises, et un cercle de runes
        if 27 <= abs(i) + abs(j) < 29 or 19 <= max(abs(i), abs(j)) < 20:
            return VIOLET[4] if i + j < 0 else VIOLET[3]
        if abs(r - 0.168) < 0.006:
            return VIOLET[4]
        return None

    grands = B.superposer([B.facettes(n, u, v, 0.115, 0.055, VIOLET, TRAIT, a + math.pi / 2) for u, v, a in polaires(4, 0.38)])
    petits = B.superposer([B.facettes(n, u, v, 0.095, 0.037, [M.OR[k] for k in (1, 2, 3, 4, 5, 6)], ENCRE, a + math.pi / 2) for u, v, a in polaires(4, 0.395, math.pi / 4)])
    bagues = B.superposer([B.rond(n, u, v, 0.05, M.OR, 0.5) for u, v, _ in polaires(8, 0.35, math.pi / 8)])
    return [("Voile", voile(n, 0.335, 8)), ("Étoile de lumière", traits(n, lignes)), ("Pointes d'or", petits), ("Grands cristaux", grands),
            ("Cristal de nuit", anneau(n, 0.305, 0.395, B.NUIT, nuit)), ("Chatons", bagues), ("Cristal", cristal(n, 0.19, 0.10))]


def calques(n):
    return {8: lambda: [("Cercle", E.grille(BOIS8, PAL8))], 16: peu_commune, 32: rare, 64: epique, 96: legendaire}[n]()


if __name__ == "__main__":
    K.ecrire("cercle", "Le cercle arcanique du Mage, de la branche à l'arcane", HERE, calques, TITRES)
