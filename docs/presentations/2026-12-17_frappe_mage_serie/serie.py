"""La Frappe du Mage : cinq lieux derriere le baton, de la colline au ciel etoile.

    python serie.py

Le baton (../2026-12-17_baton_mage/) tient la diagonale : il laisse un triangle en haut a gauche et un autre en bas a
droite. Le sujet de chaque lieu va en bas a droite, le ciel ou le mur en haut a gauche. La lumiere de l'arme (les
rayons et le halo) est reservee a la legendaire, comme pour les deux autres classes ; elle part de la flamme.
"""
import importlib.util
import math
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_baton_mage"))

import baton as B  # noqa: E402

spec = importlib.util.spec_from_file_location("frappe_berserker", os.path.join(HERE, "..", "2026-12-17_frappe_berserker_serie", "serie.py"))
S = importlib.util.module_from_spec(spec)
spec.loader.exec_module(S)

M, F, X, D, Toile, dist = S.M, S.F, S.X, S.D, S.Toile, S.dist


def colline(n):
    t = Toile(n)
    return t.texte(["aaaaaaaaaa", "aoaaaaaaaa", "bbbbbbbbbb", "bbbbbbbbbb", "ccccccccyy", "chhhccccyy", "hhhhhhhhhh", "gggggggggg"],
                   dict(a=(226, 140, 132), b=(244, 178, 138), c=(254, 212, 158), o=(255, 244, 220), y=(255, 246, 196), h=(162, 128, 172), g=(130, 102, 154)))


CHAMPI = dict(c=(120, 236, 206), C=(70, 188, 176), l=(214, 255, 236), p=(188, 206, 178), P=(120, 146, 138))


def marais(n):
    t = Toile(n)
    t.degrade([(44, 78, 84), (58, 98, 98), (78, 124, 114), (104, 150, 130)], lambda u, v: v / 0.8)
    for x, l, c in ((1, 2, (38, 66, 74)), (6, 1, (62, 102, 102)), (17, 2, (38, 66, 74)), (13, 1, (70, 112, 108))):  # les troncs noyes
        t.d.rectangle([x, 0, x + l - 1, 11], fill=c)
    for x, y in ((0, 3), (3, 5), (4, 2), (7, 3)):  # les lianes
        t.d.line([(x, 0), (x, y)], fill=(46, 84, 78))
    t.d.rectangle([0, 12, 19, 15], fill=(48, 92, 96))
    for x0, x1, y in ((0, 3, 13), (9, 11, 14), (16, 19, 14), (5, 6, 12)):
        t.d.line([(x0, y), (x1, y)], fill=(86, 142, 132))
    F.sprite(t, 12, 9, ["..ccc...", ".clcCc..", "ccccCCC.", "...pP...", "...pP.cc", "...pP.pP"], CHAMPI)
    F.sprite(t, 0, 9, [".cc", "clC", ".p.", ".p."], CHAMPI)
    return t.im


def rayonnages(n, cx, cy):
    """Trois rayons de livres, et la lueur d'une bougie posee en (cx, cy), en pixels."""
    t = Toile(n, (20, 22, 42))
    a = random.Random(4)
    livres = [(46, 56, 96), (36, 70, 86), (70, 44, 78), (56, 46, 92), (40, 52, 80)]  # sourds, pour que le manche brun s'en detache
    for y in (8, 17, 26):  # trois rayons, des livres de deux ou trois pixels
        x = 0
        while x < 40:
            l, h = a.choice((2, 2, 3)), a.choice((5, 6, 6, 7))
            c = a.choice(livres)
            if a.random() > 0.1:
                t.d.rectangle([x, y - h, x + l - 1, y - 1], fill=c)
                t.d.line([(x + l - 1, y - h), (x + l - 1, y - 1)], fill=tuple(k * 2 // 3 for k in c))
                t.d.point((x, y - h + 1), fill=(150, 124, 92) if a.random() < 0.35 else c)
            x += l
        t.d.line([(0, y), (39, y)], fill=(78, 60, 78))
        t.d.line([(0, y + 1), (39, y + 1)], fill=(30, 24, 44))
    px = t.im.load()  # la lueur de la bougie, en trois aplats
    for y in range(n):
        for x in range(t.w):
            d = math.hypot(x - cx, y - cy)
            k = 0.46 if d < 4.5 else 0.26 if d < 7.5 else 0.12 if d < 11 else 0
            px[x, y] = tuple(round(i + (j - i) * k) for i, j in zip(px[x, y], (255, 176, 92)))
    t.d.rectangle([0, 30, 39, 31], fill=(70, 46, 56))
    t.d.line([(0, 30), (39, 30)], fill=(134, 92, 78))
    return t


BOUGIE = dict(j=(255, 190, 84), w=(255, 246, 206), o=(226, 120, 56), c=(240, 226, 204), C=(190, 168, 164), k=(24, 18, 36), r=(176, 62, 70), R=(126, 42, 60), b=(232, 214, 182),
              v=(62, 122, 130), V=(42, 88, 104))


def bibliotheque(n):
    t = rayonnages(n, 32.5, 20)
    F.sprite(t, 24, 17, [
        "........j.....",
        ".......jw.....",
        ".......jwj....",
        "........o.....",
        ".......ccC....",
        ".......ccC....",
        "....kkkkkkk...",
        "...krrrrrrRk..",
        "...krbbbbbbk..",
        "..kkkkkkkkkk..",
        ".kvvvvvvvvVVk.",
        ".kvbbbbbbbbbk.",
        ".kvvvvvvvvVVk.",
    ], BOUGIE)
    return t.im


def observatoire(n):
    t = Toile(n, (44, 36, 70))
    for y in range(0, 64, 8):  # le mur de pierre
        t.d.line([(0, y + 7), (79, y + 7)], fill=(34, 28, 58))
        for x in range((y // 8 % 2) * 8, 80, 16):
            t.d.line([(x, y), (x, y + 6)], fill=(34, 28, 58))
    cu, cv, r = 0.625, 0.60, 0.56
    arche = lambda k: lambda u, v: math.hypot(u - cu, v - cv) < r + k if v < cv else abs(u - cu) < r + k and v < 0.86
    t.aplat((24, 18, 44), arche(0.035))
    t.degrade([(40, 56, 122), (54, 78, 148), (76, 106, 170), (112, 142, 190), (160, 178, 204)], lambda u, v: v / 0.86, arche(0), trame=0.5)
    ciel = arche(-0.02)
    a = random.Random(11)
    for _ in range(46):
        x, y = a.randrange(80), a.randrange(44)
        if ciel((x + 0.5) / n, (y + 0.5) / n):
            t.d.point((x, y), fill=a.choice(((176, 196, 232), (232, 240, 255), (124, 152, 204))))
    t.aplat((250, 240, 206), lambda u, v: math.hypot(u - 0.49, v - 0.26) < 0.105 < math.hypot(u - 0.54, v - 0.23) + 0.012)  # la lune
    for pts, c in (([(0.05, 0.86), (0.05, 0.75), (0.2, 0.69), (0.34, 0.77), (0.5, 0.7), (0.66, 0.78), (0.86, 0.71), (1.04, 0.77), (1.2, 0.72), (1.2, 0.86)], (96, 112, 168)),):
        t.poly(pts, c)
    for k in (-0.28, 0.28):  # les montants de la verriere
        t.aplat((24, 18, 44), lambda u, v: abs(u - cu - k) < 0.009 and arche(0)(u, v))
    t.aplat((24, 18, 44), lambda u, v: abs(v - cv) < 0.009 and arche(0)(u, v))
    t.rect(0, 0.86, 1.25, 1, (70, 50, 74))
    t.rect(0, 0.86, 1.25, 0.88, (128, 92, 96))
    for i in range(9):  # le parquet
        t.d.line([(i * 10 + 2, 57), (40 + (i * 10 + 2 - 40) * 1.2, 63)], fill=(52, 36, 60))
    lunette(t)
    return t.im


def lunette(t, x0=62, y0=45, g=1.0):
    """La lunette de bronze sur son trepied, pointee vers le ciel a droite ; g : sa taille."""
    n, px = t.n, t.im.load()
    k, or_ = (26, 16, 34), [(40, 24, 36), (84, 46, 48), (122, 70, 56), (160, 98, 68), (194, 130, 88), (228, 176, 126)]  # un bronze plus sourd que l'or du baton
    for x1 in (x0 - round(8 * g), x0, x0 + round(9 * g)):
        t.d.line([(x0, y0 + 1), (x1, 61)], fill=k, width=3)
        t.d.line([(x0, y0 + 1), (x1, 61)], fill=(138, 92, 70))
    a = -math.radians(30)
    for y in range(n):
        for x in range(t.w):
            dx, dy = (x - x0) / g, (y - y0) / g
            s, p = dx * math.cos(a) + dy * math.sin(a), -dx * math.sin(a) + dy * math.cos(a)
            if not -15 <= s <= 15:
                continue
            e = 1.6 if s < -11 else 2.6 if s < -2 else 3.6 if s < 11 else 4.6
            if abs(p) > e + 1:
                continue
            c = or_[5 if p < -e * 0.45 else 4 if p < 0 else 3 if p < e * 0.55 else 1]
            if any(abs(s - b) < 0.7 for b in (-11, -2, 11)):
                c = or_[1]
            if abs(p) > e or s < -14 or s > 14:
                c = k
            px[x, y] = c
    t.disque((x0 + 0.5) / n, (y0 + 1) / n, 0.028, k)
    t.d.point([(x0, y0), (x0, y0 + 1)], fill=or_[5])


FLAMME = ((B.CU * B.TETE[96] + round((B.CU + B.CV) * (96 - B.TETE[96]))) / 96, (B.CV - 0.01) * B.TETE[96] / 96)


def etoile(t, x, y, g, c, blanc=(255, 255, 255)):
    for k in range(1, g + 1):
        t.d.point([(x - k, y), (x + k, y), (x, y - k), (x, y + k)], fill=c)
    t.d.point((x, y), fill=blanc)


def ciel_etoile(n, centre, anneaux, force=0.95):
    """Le ciel, la Voie lactee, et la lumiere de l'arme qui part de centre."""
    t = Toile(n)
    t.degrade([(12, 14, 46), (16, 24, 66), (22, 38, 88), (30, 58, 108), (46, 84, 128)], lambda u, v: (u * 0.25 + v) / 1.25, trame=0.9)
    # la voie lactee, en travers du baton
    voie = lambda u, v: abs((v - 0.5) - (u - 0.42) * 0.85 + 0.05 * math.sin(u * 9)) / 0.2
    t.degrade([(62, 84, 160), (44, 64, 136), (32, 50, 112)], voie, lambda u, v: voie(u, v) < 1, trame=1.2)
    t.points(70, (126, 150, 214), (0, 0, 1.25, 0.95))
    t.points(40, (206, 220, 255), (0, 0, 1.25, 0.95))
    avant, (X.CU, X.CV) = (X.CU, X.CV), centre
    try:
        X.eclat(t, (176, 120, 250), 14, 2, anneaux, force)
    finally:
        X.CU, X.CV = avant
    return t


def constellation(t, *lignes):
    for l in lignes:
        t.d.line(l, fill=(112, 124, 200))
    for x, y in {p for l in lignes for p in l}:
        etoile(t, x, y, 2 if (x + y) % 2 else 1, (190, 206, 255))


HALO = ((226, 200, 255), (140, 92, 232))


def cosmos(n):
    t = ciel_etoile(n, FLAMME, ((0.262, 0.015, HALO[0]), (0.293, 0.011, HALO[1])))
    constellation(t, [(8, 34), (17, 21), (29, 25), (38, 12), (52, 17)], [(29, 25), (34, 39)])
    planete(t, 0.98, 0.80, 0.125)
    t.nuages(1.0, ((92, 84, 168), (64, 62, 138), (42, 44, 106)), 0.17, 0.08, 9)
    return t.im


def planete(t, cu, cv, r):
    """Une planete corail et son anneau, qui passe derriere puis devant."""
    px, n, a = t.im.load(), t.n, -0.35
    tons = [(110, 44, 92), (164, 66, 100), (218, 100, 104), (248, 150, 122), (255, 204, 160)]
    for y in range(n):
        for x in range(t.w):
            u, v = (x + 0.5) / n - cu, (y + 0.5) / n - cv
            p, q = u * math.cos(a) + v * math.sin(a), -u * math.sin(a) + v * math.cos(a)
            d, o = math.hypot(u, v), math.hypot(p, q / 0.26)
            if d < r + 0.011:
                c = (34, 20, 58)
                if d < r:
                    l = -(u * 0.7 + v * 0.7) / r + (D.BAYER[y % 4][x % 4] / 16 - 0.47) * 0.18 + 0.12 * math.sin(q / r * 9)
                    c = tons[4 if l > 0.62 else 3 if l > 0.25 else 2 if l > -0.15 else 1 if l > -0.5 else 0]
                px[x, y] = c
            if 1.28 * r < o < 1.85 * r and (q > 0 or d > r + 0.011):
                px[x, y] = (34, 20, 58) if not 1.36 * r < o < 1.78 * r else (236, 214, 250) if o > 1.6 * r else (170, 142, 220)


SERIE = [(8, "commune", colline, "la colline au crépuscule"), (16, "peu_commune", marais, "le marais aux champignons"), (32, "rare", bibliotheque, "la bibliothèque"),
         (64, "epique", observatoire, "l'observatoire"), (96, "legendaire", cosmos, "le ciel étoilé et la lumière de l'arme")]

if __name__ == "__main__":
    images = S.fichiers("frappe_mage", HERE, [(n, nom, [("Décor", lieu(n).convert("RGBA"))] + B.calques(n)) for n, nom, lieu, _ in SERIE])
    S.planche(images, "La Frappe du Mage", "Un lieu par matière.", "strike_mage", SERIE).save(os.path.join(HERE, "planche.png"))
