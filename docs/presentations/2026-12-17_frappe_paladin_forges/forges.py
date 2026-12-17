"""D'autres forges derriere l'epee d'acier de la Frappe rare, en 40 x 32 : python forges.py

L'epee tient la diagonale : le sujet va en bas a droite, le second plan en haut a gauche.
"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_epee_paladin_decors"))

import melange as X  # noqa: E402

D, M = X.X, X.M
Toile, dist = D.Toile, D.dist
N = 32
FEU = {"r": (150, 40, 28), "o": (214, 84, 28), "j": (246, 150, 42), "b": (255, 224, 128)}


def sprite(t, x0, y0, lignes, pal):
    for y, l in enumerate(lignes):
        for x, c in enumerate(l):
            if c != "." and 0 <= x0 + x < t.w and 0 <= y0 + y < t.n:
                t.im.putpixel((x0 + x, y0 + y), pal[c])


def briques(t, joint, y1=32):
    for y in range(0, y1, 4):
        t.d.line([(0, y + 3), (39, y + 3)], fill=joint)
        for x in range((y // 4 % 2) * 4, 40, 8):
            t.d.line([(x, y), (x, y + 2)], fill=joint)


def lueur(t, u, v, r, cols):
    """Une lueur en aplats qui eclaircit le mur sans effacer ses joints."""
    px, f = t.im.load(), dist(u, v, r)
    for y in range(t.n):
        for x in range(t.w):
            k = f((x + 0.5) / N, (y + 0.5) / N)
            if k < 1:
                c, a = cols[int(k * len(cols))]
                px[x, y] = tuple(round(i + (j - i) * a) for i, j in zip(px[x, y], c))


def enclume():
    t = Toile(N, (46, 32, 46))
    briques(t, (34, 23, 36))
    lueur(t, 1.02, 0.5, 0.62, [((255, 140, 60), 0.42), ((236, 100, 50), 0.28), ((200, 70, 50), 0.15)])
    t.d.rectangle([0, 29, 39, 31], fill=(28, 19, 30))
    sprite(t, 26, 18, [
        "...bbbj.......",
        "hhhhhhhhhhhhhh",
        ".mmmmmmmmmmmmd",
        "...mmmmmmmmmdd",
        ".....mmmmmd...",
        ".....mmmmmd...",
        "....mmmmmmmd..",
        "...hhhhhhhhhh.",
        "...wwwvwwwvwv.",
        "...wwwvwwwvwv.",
        "...iiiiiiiiii.",
        "...wwwvwwwvwv.",
        "...wwwvwwwvwv.",
    ], {**FEU, "h": (150, 156, 184), "m": (84, 88, 116), "d": (52, 54, 78), "w": (112, 72, 50), "v": (82, 50, 40), "i": (62, 64, 88)})
    for x, y, c in ((27, 15, "b"), (30, 13, "j"), (33, 15, "b"), (35, 12, "j"), (25, 13, "j"), (31, 10, "o"), (37, 16, "j"), (38, 9, "o"), (28, 16, "b"), (32, 16, "b")):
        t.d.point((x, y), fill=FEU[c])
    return t.im


def brasier():
    t = Toile(N, (40, 18, 28))
    t.degrade([(40, 18, 28), (62, 22, 30), (92, 30, 32), (128, 42, 32)], lambda u, v: v * 0.95)
    flammes = [(2, 11), (7, 8), (12, 10), (17, 7), (22, 9), (27, 14), (32, 19), (37, 15)]
    for c, k in (("r", 1.0), ("o", 0.68), ("j", 0.4), ("b", 0.18)):
        for i, (x, h) in enumerate(flammes):
            for y in range(int(h * k) + 1):
                l = 3.6 * (1 - (y / (h * k + 1)) ** 1.4) * (0.55 + 0.45 * k)
                o = math.sin(y * 0.55 + i * 2) * 1.1 * y / h
                t.d.line([(round(x + o - l), 29 - y), (round(x + o + l) - 1, 29 - y)], fill=FEU[c])
    p = {"p": (74, 62, 78), "c": (98, 84, 98), "s": (50, 40, 58)}  # le linteau et les buches
    for x in range(0, 40, 8):
        t.d.rectangle([x, 0, x + 6, 3], fill=p["p"])
        t.d.line([(x, 0), (x + 6, 0)], fill=p["c"])
        t.d.line([(x + 7, 0), (x + 7, 3)], fill=p["s"])
    t.d.line([(0, 4), (39, 4)], fill=(26, 14, 24))
    t.d.rectangle([0, 30, 39, 31], fill=(36, 18, 24))
    t.d.line([(1, 30), (12, 30)], fill=(92, 50, 38))
    t.d.line([(24, 30), (37, 30)], fill=(92, 50, 38))
    for x, y, c in ((3, 12, "j"), (12, 14, "o"), (29, 8, "j"), (36, 10, "o"), (33, 6, "o"), (6, 7, "o"), (38, 6, "j")):
        t.d.point((x, y), fill=FEU[c])
    return t.im


def trempe():
    t = Toile(N, (34, 54, 66))
    briques(t, (26, 42, 54))
    sprite(t, 3, 1, ["..kkkk..", ".krookk.", "kroojork", "krojjork", "kkkkkkkk", "krojjork", "kroojork", "kkkkkkkk"], {**FEU, "k": (20, 30, 40)})  # la fenetre du foyer
    for c, boules in (((46, 70, 82), ((36, 2, 3), (32, 5, 3), (38, 7, 3), (34, 10, 4), (37, 14, 3), (30, 13, 3), (33, 16, 5))),
                      ((66, 96, 108), ((37, 3, 1.6), (33, 6, 2), (36, 10, 2.4), (32, 13, 2), (36, 16, 3), (31, 17, 2.4))),
                      ((104, 140, 150), ((37, 11, 1), (33, 14, 1.2), (36, 17, 1.6), (31, 18, 1.2)))):
        for x, y, r in boules:
            t.disque(x / N, y / N, r / N, c)
    t.d.rectangle([0, 29, 39, 31], fill=(22, 34, 44))
    sprite(t, 27, 18, [
        "..eeeeeeeee..",
        ".eeefeeffeee.",
        "iiiiiiiiiiiii",
        "wwvwwvwwvwwvu",
        "wwvwwvwwvwwvu",
        "iiiiiiiiiiiii",
        "wwvwwvwwvwwvu",
        "wwvwwvwwvwwvu",
        "wwvwwvwwvwwvu",
        "iiiiiiiiiiiii",
        ".wvwwvwwvwwu.",
    ], {"e": (92, 160, 178), "f": (190, 226, 230), "i": (70, 76, 98), "w": (136, 92, 58), "v": (100, 64, 46), "u": (72, 46, 40)})
    return t.im


def atelier():
    t = Toile(N, (74, 48, 42))
    for x in range(0, 40, 5):
        t.d.line([(x, 0), (x, 31)], fill=(56, 35, 34))
    lueur(t, 1.06, 0.5, 0.5, [((255, 190, 96), 0.5), ((240, 150, 80), 0.28), ((220, 120, 70), 0.14)])
    t.d.line([(0, 1), (21, 1)], fill=(40, 25, 28))
    t.d.line([(0, 2), (21, 2)], fill=(104, 70, 52))
    outils = {"a": (176, 184, 206), "m": (116, 122, 150), "w": (150, 100, 62), "k": (34, 22, 28)}
    sprite(t, 1, 3, [".kkk.", "aaaam", "aaamm", "mkwkm", ".kwk.", ".kwk.", ".kwk.", ".kwk."], outils)  # le marteau
    sprite(t, 9, 3, [".am.", "a..m", "a..m", ".am.", ".am.", "a..m", "a..m", "a..m"], outils)  # la pince
    sprite(t, 16, 3, ["w", "w", "a", "a", "m"], outils)  # le burin
    t.d.rectangle([24, 24, 39, 25], fill=(146, 98, 62))
    t.d.rectangle([24, 26, 39, 31], fill=(48, 30, 32))
    t.d.rectangle([37, 26, 38, 31], fill=(104, 68, 48))
    sprite(t, 31, 14, ["..kk..", ".k..k.", "kkkkkk", "kjbbjk", "kbbbbk", "kbbbbk", "kjbbjk", "kojjok", "kkkkkk", "kkkkkk"], {**FEU, "k": (34, 26, 36)})  # la lanterne
    return t.im


def nuit():
    t = Toile(N)
    t.degrade([(24, 24, 60), (34, 34, 80), (50, 46, 100), (74, 60, 116)], lambda u, v: v / 0.9)
    for x, y in ((2, 3), (8, 6), (14, 2), (19, 8), (5, 12), (22, 3), (1, 18)):
        t.d.point((x, y), fill=(200, 204, 240))
    for x, y, r, c in ((34, 2, 3, (74, 68, 112)), (37, 5, 3, (90, 82, 126)), (35, 8, 2, (108, 98, 140))):  # la fumee
        t.disque(x / N, y / N, r / N, c)
    t.d.polygon([(0, 26), (12, 24), (39, 27), (39, 31), (0, 31)], fill=(30, 32, 66))
    sprite(t, 24, 10, [
        "..........ccd...",
        "..........ccd...",
        "..........ccd...",
        ".....hhhhhhhhhhh",
        "....hrrrrrrrrrrr",
        "...hrrrrrrrrrrrr",
        "..hrrrrrrrrrrrrr",
        ".hrrrrrrrrrrrrrr",
        "kkkkkkkkkkkkkkkk",
        "..wwwwwwwwwwwwww",
        "..wwkkkkkkwwkkkk",
        "..wkoojjookwkjjk",
        "..wkojbbjokwkjjk",
        "..wkojbbjokwkkkk",
        "..wkjbbbbjkwwwww",
        "..wkjbbbbjkwwwww",
        "..wkjbbbbjkwwwww",
        ".gggggggggggg...",
        "..ggggggggg.....",
    ], {**FEU, "c": (92, 80, 104), "d": (62, 54, 80), "h": (128, 78, 84), "r": (92, 50, 68), "k": (28, 20, 40), "w": (84, 66, 88), "g": (150, 84, 64)})
    for x, y, c in ((33, 7, "j"), (36, 4, "o"), (34, 3, "o")):
        t.d.point((x, y), fill=FEU[c])
    return t.im


CHOIX = [("Actuelle", "le foyer rond et le marteau", lambda: X.forge(N, 0)), ("1 · L'enclume", "un fer rouge et des étincelles", enclume),
         ("2 · Le brasier", "l'épée devant les flammes", brasier), ("3 · La trempe", "le baril d'eau et la vapeur", trempe),
         ("4 · L'atelier", "les outils au mur, une lanterne", atelier), ("5 · La forge de nuit", "vue du dehors, porte allumée", nuit)]


def planche():
    im, d = M.planche(1500, 1170, "Cinq autres forges pour la Frappe rare", "À droite de chaque carte, sa taille réelle au repos dans la main, en 1080p.")
    for i, (titre, sous, f) in enumerate(CHOIX):
        x, y = 40 + i % 3 * 485, 125 + i // 3 * 515
        c = M.carte("strike_paladin", 2, image=D.image(lambda n: f(), N))
        for e, dx, dy in ((1.9, 0, 0), (0.95, 300, 195)):
            s = M.a_l_echelle(c, e)
            im.paste(s, (x + dx, y + dy), s)
        M.leg(d, x + 148, y + 415, titre, True)
        M.leg(d, x + 148, y + 447, sous, c=(200, 200, 212), taille=20)
    return im


if __name__ == "__main__":
    for i, (_, _, f) in enumerate(CHOIX):
        if i:
            f().save(os.path.join(HERE, f"forge_{i}_{f.__name__}.png"))
    planche().save(os.path.join(HERE, "planche.png"))
