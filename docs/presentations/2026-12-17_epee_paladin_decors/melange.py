"""Les lieux de la direction A eclaires par la lumiere de l'arme (direction C), pour la rare, l'epique et la legendaire.

    python melange.py

dose 0 : le lieu seul ; dose 1 : les rayons ; dose 2 : les rayons et le halo. La lumiere se pose sur le fond du lieu et
passe derriere ses objets (le foyer, le vitrail, les cierges, les nuages) : elle eclaire la piece, elle ne la recouvre pas.
"""
import math
import os

import decors as X
from decors import M, Toile, dist, rayons

CU, CV = 0.625, 0.5  # le milieu de la lame


def eclat(t, teinte, nb, dose, anneaux=(), force=1.0, pointes=0):
    if not dose:
        return
    px, f, p = t.im.load(), dist(CU, CV), rayons(CU, CV, nb, 0.4)
    paliers = ((0.2, 0.5), (0.34, 0.37), (0.5, 0.25), (0.68, 0.15), (9, 0.08)) if t.n >= 64 else ((0.28, 0.42), (0.5, 0.25), (9, 0.12))
    for y in range(t.n):
        for x in range(t.w):
            u, v = (x + 0.5) / t.n, (y + 0.5) / t.n
            r = f(u, v)
            bord = r + (X.BAYER[y % 4][x % 4] / 16 - 0.47) * (0.12 if t.n >= 64 else 0)
            a = next(k for lim, k in paliers if bord < lim) * force * (1 if p(u, v) > 0.1 else 0.3)
            c = px[x, y]
            if dose == 2:
                for r0, e, ca in anneaux:
                    if r0 <= r < r0 + e:
                        c, a = ca, 0
                if pointes and 0.49 < r < 0.56 - 0.5 * abs(math.sin(math.atan2(v - CV, u - CU) * pointes)):
                    c, a = anneaux[0][2], 0
            px[x, y] = tuple(round(i + (j - i) * a) for i, j in zip(c, teinte))


def forge(n, dose):
    t = Toile(n, (44, 28, 40))
    for y in range(0, 32, 4):
        t.d.line([(0, y + 3), (39, y + 3)], fill=(32, 20, 32))
        for x in range((y // 4 % 2) * 4, 40, 8):
            t.d.line([(x, y), (x, y + 2)], fill=(32, 20, 32))
    f = dist(1.0, 0.86, 0.52)
    t.degrade([(112, 46, 38), (78, 36, 40)], f, lambda u, v: f(u, v) < 1)
    eclat(t, (236, 112, 66), 8, dose, ((0.43, 0.032, (250, 160, 84)),), 0.85)
    for r, c in ((0.31, (28, 16, 26)), (0.25, (196, 64, 24)), (0.18, (246, 138, 36)), (0.1, (255, 222, 120))):
        t.disque(1.0, 0.93, r, c)
    t.rect(0, 0.94, 1.25, 1, (24, 14, 24))
    t.rect(0.12, 0.06, 0.16, 0.36, (22, 13, 23))
    t.rect(0.06, 0.06, 0.25, 0.16, (22, 13, 23))
    t.points(9, (255, 170, 60), (0.7, 0.2, 1.2, 0.7))
    return t.im


def chapelle(n, dose):
    t = Toile(n, (40, 30, 66))
    for y in range(0, 64, 8):
        t.d.line([(0, y + 7), (79, y + 7)], fill=(32, 24, 54))
        for x in range((y // 8 % 2) * 8, 80, 16):
            t.d.line([(x, y), (x, y + 6)], fill=(32, 24, 54))
    if not dose:
        t.aplat((62, 46, 92), lambda u, v: v > 0.1 and (v - 0.62) * 0.9 < u - 0.1 and u - 0.46 < (v - 0.1) * 0.95)
    eclat(t, (184, 140, 244), 12, dose, ((0.42, 0.019, (214, 182, 250)),))
    cu, o = 0.28, 0.12

    def arc(r):
        return lambda u, v: math.hypot(abs(u - cu) + o, v - 0.3) < r + o if v < 0.3 else abs(u - cu) < r and v < 0.455 + r

    t.aplat((24, 18, 42), arc(0.205))
    # le vitrail calme : des bleus et des violets sourds, une croix d'or pour seul accent
    px, cols = t.im.load(), [(50, 70, 134), (74, 54, 124), (58, 88, 150), (92, 58, 122)]
    for y in range(n):
        for x in range(t.w):
            u, v = (x + 0.5) / n, (y + 0.5) / n
            if arc(0.165)(u, v):
                plomb = (x - y) % 8 == 0 or (x + y) % 8 == 0
                croix = abs(u - cu) < 0.02 and 0.14 < v < 0.5 or abs(v - 0.26) < 0.02 and abs(u - cu) < 0.1
                px[x, y] = (226, 178, 84) if croix else (34, 28, 62) if plomb else cols[((x - y) // 8 + (x + y) // 8 * 3) % 4]
    halo = dist(1.04, 0.66, 0.3)
    if not dose:
        t.degrade([(112, 66, 92), (86, 52, 90), (62, 42, 82)], halo, lambda u, v: halo(u, v) < 1, trame=1.0)
    for u, h in ((0.93, 0.2), (1.04, 0.28), (1.14, 0.16)):
        t.rect(u - 0.022, 0.93 - h, u + 0.022, 0.96, (226, 214, 204))
        t.rect(u + 0.005, 0.93 - h, u + 0.022, 0.96, (170, 150, 168))
        t.rect(u - 0.015, 0.865 - h, u + 0.017, 0.93 - h, (255, 206, 92))
    t.rect(0.84, 0.94, 1.22, 0.97, (214, 154, 60))
    t.rect(0, 0.97, 1.25, 1, (24, 18, 42))
    return t.im


def ciel(n, dose):
    if not dose:
        return X.a_ciel(n)
    t = Toile(n)  # le soleil s'efface : la lumiere vient de l'epee
    t.degrade([(22, 34, 100), (28, 46, 122), (36, 62, 146), (48, 82, 172), (66, 108, 196)], lambda u, v: v / 0.95, trame=0.9)
    eclat(t, (156, 208, 255), 16, dose, ((0.43, 0.015, (255, 226, 150)), (0.465, 0.011, (232, 176, 84))), 1.5, 8)
    t.nuages(0.84, ((126, 158, 222), (92, 122, 198), (70, 96, 172)), 0.2, 0.15, 3)
    t.nuages(0.97, ((246, 226, 226), (206, 190, 222), (150, 148, 204)), 0.16, 0.12, 5)
    t.points(26, (255, 240, 190), (0.05, 0.05, 1.2, 0.8), 6)
    return t.im


LIEUX = ((forge, 32), (chapelle, 64), (ciel, 96))
DOSES = (("Le lieu seul", "le repère, avec un vitrail plus calme"), ("Le lieu et les rayons", "la lumière part de l'épée et éclaire la pièce"),
         ("Le lieu, les rayons et le halo", "la même chose, avec un cercle de lumière"))


def planche():
    im, d = M.planche(1960, 1640, "Les lieux et la lumière de l'arme", "Frappe du Paladin, rare, épique et légendaire. À droite de chaque carte, sa taille réelle au repos, en 1080p.")
    for i in range(3):
        M.leg(d, 628 + i * 485, 130, M.NOMS[i + 2], True, c=(255, 255, 255))
    for dose, (titre, sous) in enumerate(DOSES):
        y = 130 + dose * 485
        d.text((40, y + 170), str(dose + 1), font=M.font("segoeuib.ttf", 60), fill=(255, 204, 80))
        for j, mots in enumerate((titre, sous)):
            f, ligne, k = M.font("segoeuib.ttf" if not j else "segoeui.ttf", 28 if not j else 21), "", 0
            for mot in mots.split() + [None]:
                if mot is None or d.textlength(ligne + mot, font=f) > 380:
                    d.text((40, y + (250 if not j else 292) + k * 34), ligne, font=f, fill=(255, 255, 255) if not j else (176, 176, 190))
                    ligne, k = "", k + 1
                ligne += (mot or "") + " "
        for i, (lieu, n) in enumerate(LIEUX):
            c = M.carte("strike_paladin", i + 2, image=X.image(lambda n: lieu(n, dose), n))
            for e, dx, dy in ((1.9, 0, 40), (0.95, 300, 235)):
                s = M.a_l_echelle(c, e)
                im.paste(s, (480 + i * 485 + dx, y + dy), s)
    return im


def serie():
    """La progression conseillee : pas de lumiere, puis les rayons, puis les rayons et le halo."""
    im, d = M.planche(1940, 640, "La Frappe du Paladin, la série conseillée", "Le lieu suit la matière de l'épée ; sa lumière s'allume à la rare et prend son halo à la légendaire.")
    fonds = (X.a_pre, X.a_bois, lambda n: forge(n, 1), lambda n: chapelle(n, 1), lambda n: ciel(n, 2))
    for i, (f, n) in enumerate(zip(fonds, X.TAILLES)):
        s = M.a_l_echelle(M.carte("strike_paladin", i, image=X.image(f, n)), 1.9)
        im.paste(s, (70 + i * 370, 130), s)
        M.leg(d, 218 + i * 370, 540, M.NOMS[i], True)
        M.leg(d, 218 + i * 370, 572, ("le pré, sans lumière", "le sous-bois, sans lumière", "la forge et les rayons", "la chapelle et les rayons", "le ciel, les rayons et le halo")[i], c=(200, 200, 212), taille=19)
    return im


if __name__ == "__main__":
    for lieu, n in LIEUX:
        for dose in range(3):
            lieu(n, dose).save(os.path.join(X.HERE, f"melange_{n}_{dose + 1}.png"))
    planche().save(os.path.join(X.HERE, "planche_melange.png"))
    serie().save(os.path.join(X.HERE, "planche_serie.png"))
