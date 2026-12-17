"""Les decors derriere l'epee du Paladin : trois directions, cinq paliers chacune.

    python decors.py

Chaque decor est dessine sur la grille de son epee (10 x 8, 20 x 16, 40 x 32, 80 x 64, 120 x 96). L'epee prend la
diagonale : le sujet du decor va dans les deux coins libres, en haut a gauche et en bas a droite. Coordonnees en
fractions de la hauteur : u de 0 a 1,25, v de 0 (haut) a 1 (bas).
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
for d in ("2026-12-17_cartes_de_base_par_classe", "2026-12-17_epee_paladin_legendaire"):
    sys.path.insert(0, os.path.join(HERE, "..", d))

import planches as C  # noqa: E402  (les cartes du 17/12 : le cadre, le titre, les valeurs)

M = C.M
TAILLES = (8, 16, 32, 64, 96)


def dist(u0, v0, k=1.0):
    return lambda u, v: math.hypot(u - u0, v - v0) / k


def rayons(u0, v0, nb, phase=0.0):
    return lambda u, v: math.sin(math.atan2(v - v0, u - u0) * nb + phase)


BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))


class Toile:
    def __init__(self, n, fond=(0, 0, 0)):
        self.n, self.w = n, n * 5 // 4
        self.im = Image.new("RGB", (self.w, n), fond)
        self.d = ImageDraw.Draw(self.im)
        self.alea = random.Random(7)

    def degrade(self, cols, champ, masque=None, trame=0.0):
        """Des aplats selon champ(u, v), de 0 a 1, la ou masque(u, v) est vrai ; trame melange les bords, sur les
        grilles fines seulement."""
        px, force = self.im.load(), trame if self.n >= 64 else 0
        for y in range(self.n):
            for x in range(self.w):
                u, v = (x + 0.5) / self.n, (y + 0.5) / self.n
                if masque is None or masque(u, v):
                    k = champ(u, v) * len(cols) + (BAYER[y % 4][x % 4] / 16 - 0.47) * force
                    px[x, y] = cols[max(0, min(len(cols) - 1, int(k)))]

    def aplat(self, c, masque):
        self.degrade([c], lambda u, v: 0, masque)

    def poly(self, pts, c):
        self.d.polygon([(u * self.n, v * self.n) for u, v in pts], fill=c)

    def rect(self, u0, v0, u1, v1, c):
        n = self.n
        self.d.rectangle([round(u0 * n), round(v0 * n), max(round(u0 * n), round(u1 * n) - 1), max(round(v0 * n), round(v1 * n) - 1)], fill=c)

    def disque(self, u, v, r, c):
        self.aplat(c, lambda a, b: math.hypot(a - u, b - v) <= r)

    def points(self, k, c, zone=(0, 0, 1.25, 1), gros=0):
        for i in range(k):
            x = int(self.alea.uniform(zone[0], zone[2]) * self.n)
            y = int(self.alea.uniform(zone[1], zone[3]) * self.n)
            self.d.point((x, y), fill=c)
            if i < gros:
                self.d.point([(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)], fill=c)

    def texte(self, lignes, cols):
        for y, l in enumerate(lignes):
            for x, k in enumerate(l):
                self.im.putpixel((x, y), cols[k])
        return self.im

    def nuages(self, base, cols, pas, r, graine):
        """Un banc de nuages : des boules, chaque rang plus bas et plus sombre ; cols = (clair, moyen, sombre)."""
        a = random.Random(graine)
        boules = [(u * pas + a.uniform(-0.3, 0.3) * pas, base + a.uniform(-0.4, 0.4) * r, r * a.uniform(0.7, 1.15)) for u in range(-1, int(1.25 / pas) + 2)]
        for dv, dr, c in ((0, 0, cols[0]), (0.22 * r, -0.1 * r, cols[1]), (0.55 * r, -0.2 * r, cols[2])):
            for u, v, b in boules:
                self.disque(u + dv * 0.5, v + dv, b + dr, c)
            self.rect(0, base + dv + r * 0.5, 1.25, 1, c)


# --- A : un lieu par matiere -------------------------------------------------------------------------------------
def a_pre(n):
    t = Toile(n)
    return t.texte(["ssssssssss", "sccsssssss", "ccccssssss", "ssssssssss", "ssssssssss", "ssssssshhh", "gggghhhhhh", "gggggggggg"],
                   dict(s=(138, 200, 214), c=(222, 240, 238), h=(104, 168, 104), g=(74, 138, 88)))


def a_bois(n):
    t = Toile(n, (34, 62, 60))
    t.degrade([(62, 104, 84), (46, 82, 72), (34, 62, 60)], dist(0.2, 0.1, 0.9))
    for x, l, c in ((1, 2, (24, 44, 46)), (6, 1, (28, 52, 52)), (12, 1, (28, 52, 52)), (16, 3, (20, 38, 42))):
        t.d.rectangle([x, 0, x + l - 1, 13], fill=c)
    t.d.rectangle([0, 13, 19, 15], fill=(22, 36, 34))
    t.d.line([(0, 12), (3, 12)], fill=(22, 36, 34))
    t.d.line([(11, 12), (19, 12)], fill=(22, 36, 34))
    for x in (4, 13, 18):
        t.d.point((x, 13), fill=(70, 112, 70))
    return t.im


def a_forge(n):
    t = Toile(n, (44, 28, 40))
    for y in range(0, 32, 4):  # le mur de briques
        t.d.line([(0, y + 3), (39, y + 3)], fill=(32, 20, 32))
        for x in range((y // 4 % 2) * 4, 40, 8):
            t.d.line([(x, y), (x, y + 2)], fill=(32, 20, 32))
    f = dist(1.0, 0.86, 0.52)
    t.degrade([(112, 46, 38), (78, 36, 40)], f, lambda u, v: f(u, v) < 1)
    for r, c in ((0.31, (28, 16, 26)), (0.25, (196, 64, 24)), (0.18, (246, 138, 36)), (0.1, (255, 222, 120))):
        t.disque(1.0, 0.93, r, c)
    t.rect(0, 0.94, 1.25, 1, (24, 14, 24))
    t.rect(0.12, 0.06, 0.16, 0.36, (26, 16, 26))  # le marteau pendu
    t.rect(0.06, 0.06, 0.25, 0.16, (26, 16, 26))
    t.points(9, (255, 170, 60), (0.7, 0.2, 1.2, 0.7))
    return t.im


def a_chapelle(n):
    t = Toile(n, (40, 30, 66))
    for y in range(0, 64, 8):
        t.d.line([(0, y + 7), (79, y + 7)], fill=(32, 24, 54))
        for x in range((y // 8 % 2) * 8, 80, 16):
            t.d.line([(x, y), (x, y + 6)], fill=(32, 24, 54))
    # la lumiere du vitrail, en travers de la nef
    t.aplat((62, 46, 92), lambda u, v: v > 0.1 and (v - 0.62) * 0.9 < u - 0.1 and u - 0.46 < (v - 0.1) * 0.95)
    cols = [(64, 120, 210), (214, 60, 84), (240, 184, 72), (70, 170, 150)]
    cu, o = 0.28, 0.12

    def arc(r):  # l'arc brise : deux cercles qui se croisent, puis les jambages
        return lambda u, v: math.hypot(abs(u - cu) + o, v - 0.3) < r + o if v < 0.3 else abs(u - cu) < r and v < 0.455 + r

    t.aplat((24, 18, 42), arc(0.205))
    px = t.im.load()
    for y in range(n):
        for x in range(t.w):
            u, v = (x + 0.5) / n, (y + 0.5) / n
            if arc(0.165)(u, v):
                plomb = (x - y) % 6 == 0 or (x + y) % 6 == 0 or abs(u - cu) < 0.008
                px[x, y] = (36, 28, 58) if plomb else cols[((x - y) // 6 + (x + y) // 6 * 3) % 4]
    halo = dist(1.04, 0.66, 0.3)
    t.degrade([(112, 66, 92), (86, 52, 90), (62, 42, 82)], halo, lambda u, v: halo(u, v) < 1, trame=1.0)
    for u, h in ((0.93, 0.2), (1.04, 0.28), (1.14, 0.16)):  # les cierges
        t.rect(u - 0.022, 0.93 - h, u + 0.022, 0.96, (226, 214, 204))
        t.rect(u + 0.005, 0.93 - h, u + 0.022, 0.96, (170, 150, 168))
        t.rect(u - 0.015, 0.865 - h, u + 0.017, 0.93 - h, (255, 206, 92))
    t.rect(0.84, 0.94, 1.22, 0.97, (214, 154, 60))
    t.rect(0, 0.97, 1.25, 1, (24, 18, 42))
    return t.im


def a_ciel(n):
    t = Toile(n)
    f, p = dist(0.1, 0.02, 1.35), rayons(0.1, 0.02, 22, 0.6)
    t.degrade([(92, 150, 224), (62, 112, 200), (42, 80, 170), (30, 56, 138), (22, 38, 106), (18, 28, 84)], f, trame=0.9)
    t.degrade([(124, 176, 236), (84, 134, 214), (54, 96, 186), (40, 70, 156), (28, 48, 122)], f, lambda u, v: p(u, v) > 0.45, trame=0.9)
    for r, c in ((0.17, (190, 220, 250)), (0.12, (255, 246, 206)), (0.08, (255, 255, 255))):
        t.disque(0.1, 0.02, r, c)
    t.nuages(0.84, ((126, 158, 222), (92, 122, 198), (70, 96, 172)), 0.2, 0.15, 3)
    t.nuages(0.97, ((246, 226, 226), (206, 190, 222), (150, 148, 204)), 0.16, 0.12, 5)
    t.points(26, (255, 240, 190), (0.1, 0.1, 1.2, 0.8), 5)
    return t.im


# --- B : le meme chateau, sous une lumiere qui monte ---------------------------------------------------------------
def chateau(t, base, c, ombre, fen):
    """Un donjon et ses tours dans le coin bas droit ; fen : la couleur des fenetres, None sur les petites grilles."""
    for u, l, h, toit in ((0.74, 0.1, 0.22, 0), (1.12, 0.12, 0.3, 1), (0.86, 0.26, 0.2, 0), (0.93, 0.13, 0.42, 1)):
        t.rect(u, base - h, u + l, 1, c)
        t.rect(u + l * 0.62, base - h, u + l, 1, ombre)
        if toit:
            t.poly([(u - 0.025, base - h), (u + l / 2, base - h - 0.17), (u + l + 0.02, base - h)], ombre)
        else:
            p = max(1 / t.n, 0.032)
            for k in range(int(l / p / 2) + 1):
                t.rect(u + k * 2 * p, base - h - p, min(u + (2 * k + 1) * p, u + l), base - h, c)
        if fen:
            for k in range(1, int(h / 0.1)):
                t.rect(u + l * 0.3, base - h + k * 0.1 - 0.04, u + l * 0.3 + 0.026, base - h + k * 0.1 + 0.01, fen)


def b_jour(n):
    t = Toile(n)
    return t.texte(["ssssssssss", "syysssssss", "syysssssss", "ssssssssss", "sssssssksk", "ssssssskkk", "ggggggkkkk", "gggggggggg"],
                   dict(s=(150, 206, 216), y=(255, 236, 150), k=(116, 140, 164), g=(92, 158, 98)))


def b_pluie(n):
    t = Toile(n)
    t.degrade([(38, 58, 84), (50, 76, 100), (66, 94, 114)], lambda u, v: v)
    for x, y, l in ((1, 2, 6), (0, 3, 9), (3, 4, 4), (13, 1, 6)):
        t.d.line([(x, y), (x + l, y)], fill=(28, 42, 66))
    k = (30, 42, 62)
    t.d.rectangle([13, 9, 19, 15], fill=k)
    t.d.rectangle([15, 7, 17, 9], fill=k)
    t.d.point([(13, 8), (19, 8), (15, 6), (17, 6)], fill=k)
    t.d.point((16, 9), fill=(232, 176, 84))
    t.d.rectangle([0, 14, 19, 15], fill=(30, 54, 54))
    return t.im


def b_couchant(n):
    t = Toile(n)
    t.degrade([(60, 34, 84), (96, 44, 92), (142, 58, 88), (190, 86, 76), (226, 130, 76)], lambda u, v: v / 0.95)
    t.disque(0.27, 0.3, 0.15, (250, 186, 100))
    t.rect(0.06, 0.3, 0.5, 0.34, (142, 58, 88))
    t.rect(0.0, 0.4, 0.3, 0.44, (96, 44, 92))
    t.poly([(0, 0.86), (0.4, 0.8), (0.8, 0.84), (1.25, 0.76), (1.25, 1), (0, 1)], (62, 34, 70))
    chateau(t, 0.86, (74, 40, 80), (50, 28, 62), None)
    t.rect(0.99, 0.66, 1.02, 0.72, (255, 206, 110))
    t.poly([(0, 0.93), (1.25, 0.9), (1.25, 1), (0, 1)], (40, 24, 52))
    return t.im


def b_nuit(n):
    t = Toile(n)
    t.degrade([(24, 22, 62), (32, 30, 80), (44, 42, 100), (62, 58, 122)], lambda u, v: v / 0.95, trame=0.8)
    f = dist(0.25, 0.26, 0.3)
    t.degrade([(82, 82, 152), (56, 56, 120)], f, lambda u, v: f(u, v) < 1, trame=0.8)
    t.disque(0.25, 0.26, 0.15, (236, 236, 250))
    for u, v, r in ((0.2, 0.22, 0.03), (0.3, 0.31, 0.04), (0.27, 0.17, 0.02)):
        t.disque(u, v, r, (200, 202, 232))
    t.points(34, (190, 196, 240), (0, 0, 1.25, 0.6), 2)
    t.poly([(0, 0.84), (0.3, 0.76), (0.62, 0.84), (1.25, 0.74), (1.25, 1), (0, 1)], (40, 38, 88))
    chateau(t, 0.86, (54, 50, 106), (36, 32, 78), (255, 204, 96))
    t.poly([(0, 0.92), (0.5, 0.9), (1.25, 0.86), (1.25, 1), (0, 1)], (24, 22, 56))
    return t.im


def b_miracle(n):
    t = Toile(n)
    f, p = dist(0.22, 0.12, 1.2), rayons(0.22, 0.12, 26)
    t.degrade([(86, 118, 196), (56, 84, 168), (38, 58, 136), (28, 42, 108), (22, 30, 84)], f, trame=0.9)
    # la colonne de lumiere tombe sur le chateau
    t.degrade([(146, 180, 232), (102, 140, 210), (72, 104, 182)], f, lambda u, v: abs(math.atan2(v - 0.12, u - 0.22) - 0.72) < 0.5 and p(u, v) > -0.2, trame=0.9)
    for r, c in ((0.2, (150, 184, 236)), (0.15, (255, 232, 170)), (0.1, (255, 255, 255))):
        t.disque(0.22, 0.12, r, c)
    t.poly([(0, 0.84), (0.3, 0.76), (0.62, 0.84), (1.25, 0.72), (1.25, 1), (0, 1)], (34, 50, 112))
    chateau(t, 0.86, (170, 178, 220), (104, 112, 172), (255, 216, 110))
    t.poly([(0, 0.93), (0.5, 0.9), (1.25, 0.87), (1.25, 1), (0, 1)], (24, 34, 82))
    t.poly([(0.6, 0.91), (1.25, 0.87), (1.25, 0.89), (0.6, 0.93)], (112, 136, 196))
    t.points(24, (255, 240, 190), (0.05, 0.1, 1.2, 0.85), 5)
    return t.im


# --- C : pas de lieu, seulement la lumiere de l'arme --------------------------------------------------------------
def c_plat(n):
    t = Toile(n, (150, 190, 196))
    t.d.polygon([(0, 5), (5, 0), (9, 0), (0, 9)], fill=(168, 206, 208))
    return t.im


def c_disque(n):
    t = Toile(n, (34, 58, 74))
    t.disque(0.625, 0.5, 0.42, (50, 84, 98))
    return t.im


def c_rayons(n):
    t = Toile(n, (74, 30, 50))
    p = rayons(0.625, 0.5, 8, 0.4)
    t.aplat((102, 40, 58), lambda u, v: p(u, v) > 0)
    t.disque(0.625, 0.5, 0.3, (136, 56, 66))
    return t.im


def c_halo(n):
    t = Toile(n)
    f, p = dist(0.625, 0.5), rayons(0.625, 0.5, 12, 0.4)
    g = dist(0.625, 0.5, 0.78)
    t.degrade([(112, 74, 168), (86, 54, 142), (62, 38, 114), (44, 28, 88)], g, trame=0.8)
    t.degrade([(136, 96, 190), (106, 70, 164), (78, 50, 134), (56, 36, 104)], g, lambda u, v: p(u, v) > 0.25, trame=0.8)
    t.aplat((176, 140, 220), lambda u, v: 0.4 < f(u, v) < 0.42)
    t.points(22, (240, 214, 150), gros=3)
    return t.im


def c_gloire(n):
    t = Toile(n)
    f, g, p = dist(0.625, 0.5), dist(0.625, 0.5, 0.8), rayons(0.625, 0.5, 16, 0.4)
    t.degrade([(96, 140, 226), (62, 100, 196), (42, 70, 160), (30, 48, 124), (22, 32, 92)], g, trame=0.9)
    t.degrade([(150, 186, 244), (98, 140, 224), (62, 98, 190), (42, 66, 150), (30, 46, 116)], g, lambda u, v: p(u, v) > 0.2, trame=0.9)
    t.aplat((255, 226, 150), lambda u, v: 0.43 < f(u, v) < 0.445)
    t.aplat((232, 176, 84), lambda u, v: 0.465 < f(u, v) < 0.476)
    t.aplat((255, 226, 150), lambda u, v: 0.49 < f(u, v) < 0.56 - 0.5 * abs(math.sin(math.atan2(v - 0.5, u - 0.625) * 8)))
    t.points(34, (255, 244, 206), gros=7)
    return t.im


DIRECTIONS = [
    ("A", "Un lieu par matière", "le pré d'entraînement, le sous-bois, la forge, la chapelle, le ciel", (a_pre, a_bois, a_forge, a_chapelle, a_ciel)),
    ("B", "Le même château", "le jour, la pluie, le couchant, la nuit, le miracle", (b_jour, b_pluie, b_couchant, b_nuit, b_miracle)),
    ("C", "La lumière de l'arme", "pas de lieu : un fond simple qui rayonne de plus en plus", (c_plat, c_disque, c_rayons, c_halo, c_gloire)),
]


def image(f, n):
    im = f(n).convert("RGBA")
    ep = Image.open(os.path.join(HERE, "..", "2026-12-17_epee_paladin_legendaire", f"epee_{n}.png")).convert("RGBA")
    im.alpha_composite(ep, ((im.width - n) // 2, 0))
    return im.convert("RGB")


def planche():
    im, d = M.planche(2500, 1640, "Les décors derrière l'épée du Paladin : trois directions", "À droite de chaque carte, sa taille réelle au repos dans la main, en 1080p.")
    for i, nom in enumerate(M.NOMS):
        M.leg(d, 188 + i * 485, 130, nom, True, c=(255, 255, 255))
    for r, (k, titre, sous, fs) in enumerate(DIRECTIONS):
        y = 170 + r * 485
        d.text((40, y), f"{k} · {titre}", font=M.font("segoeuib.ttf", 28), fill=(255, 204, 80))
        d.text((420, y + 6), sous, font=M.font("segoeui.ttf", 21), fill=(176, 176, 190))
        for i, (f, n) in enumerate(zip(fs, TAILLES)):
            c = M.carte("strike_paladin", i, image=image(f, n))
            for e, dx, dy in ((1.9, 0, 40), (0.95, 300, 235)):
                s = M.a_l_echelle(c, e)
                im.paste(s, (40 + i * 485 + dx, y + dy), s)
    return im


if __name__ == "__main__":
    for k, _, _, fs in DIRECTIONS:
        for f, n in zip(fs, TAILLES):
            f(n).save(os.path.join(HERE, f"decor_{k}_{n}.png"))
    planche().save(os.path.join(HERE, "planche.png"))
