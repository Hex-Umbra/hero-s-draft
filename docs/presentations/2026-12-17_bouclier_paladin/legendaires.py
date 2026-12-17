"""D'autres formes pour le bouclier legendaire, toujours en lumiere : python legendaires.py

Le rendu (la lumiere, la bordure d'or, la croix) vient de bouclier.py ; ici on ne change que la silhouette et les pieces.
"""
import math
import os

import bouclier as B
from PIL import Image, ImageDraw

E, OR, R, LUMIERE = B.E, B.OR, B.R, B.LUMIERE
N = 96
BRAISE = (150, 52, 16)


def forme(contour, cy, croix, gravures=(), bord=6):
    return dict(contour=contour, bord=bord, cy=cy, croix=croix, gravures=gravures)


def lueur(dedans, encre, seuils=(1, 2.2, 3.6, 5)):
    """Une piece faite de lumiere seule : le coeur blanc, les bords de braise."""
    e = B.relief(dedans)

    def ton(x, y, dx):
        if (x, y) not in e:
            return None
        d, l = e[x, y]
        c = 2 + sum(d > s for s in seuils)
        return LUMIERE[max(1, c - (l < -0.4 and c < 5))]

    return B.poser(N, ton, encre)


def polygone(pts):
    k = 8
    im = Image.new("L", (N * k, N * k), 0)
    ImageDraw.Draw(im).polygon([(x * k, y * k) for x, y in pts], fill=255)
    px = im.resize((N, N), Image.BOX).load()
    return {(x, y) for y in range(N) for x in range(N) if px[x, y] >= 128}


def miroir(p):
    return {(N - 1 - x, y) for x, y in p}


def superposer(couches):
    im = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    for c in couches:
        im.alpha_composite(c)
    return im


def ecu_complet(f):
    e = B.relief(B.masque(N, f["contour"]))
    return [("Champ", B.champ(N, e, f)), ("Bordure", B.bordure(N, e, f)), ("Croix", B.croix(N, e, f))]


def soleil():
    """Une rondache, et seize rayons qui depassent tout autour."""
    c = (N - 1) / 2 + 0.5
    pts = []
    for i in range(32):
        a = math.pi * i / 16
        r = (47 if i % 4 == 0 else 42) if i % 2 == 0 else 31
        pts.append((c + r * math.sin(a), c - r * math.cos(a)))
    disque = [(0.355 * math.sin(math.pi * i / 24), 0.5 - 0.355 * math.cos(math.pi * i / 24)) for i in range(25)]
    f = forme(disque, 47.5, (3, 4, 9, 21, 21, 21), ((-13, -13), (13, -13), (-13, 14), (13, 14)))
    return [("Rayons", lueur(polygone(pts), E.ENCRE))] + ecu_complet(f)


def plume(x0, y0, x1, y1, l):
    """Une plume au bout rond, de l'attache (x0, y0) a la pointe (x1, y1), un peu courbee vers le bas."""
    n = math.hypot(x1 - x0, y1 - y0)
    ux, uy = (x1 - x0) / n, (y1 - y0) / n
    axe = lambda t: (x0 + (x1 - x0) * t - uy * -2.5 * math.sin(math.pi * t), y0 + (y1 - y0) * t + ux * -2.5 * math.sin(math.pi * t))
    large = lambda t: l * (0.55 + 0.45 * min(1, t / 0.5)) * (1 if t < 0.8 else math.sqrt(max(0, 1 - ((t - 0.8) / 0.2) ** 2)))
    ts = [i / 16 for i in range(17)]
    return polygone([(axe(t)[0] - uy * large(t), axe(t)[1] + ux * large(t)) for t in ts] + [(axe(t)[0] + uy * large(t), axe(t)[1] - ux * large(t)) for t in reversed(ts)])


def ailes():
    """Un ecu etroit, porte par deux ailes deployees : les grandes plumes en eventail, les petites par-dessus."""
    grandes = [((62, 46), (71, 78)), ((64, 42), (78, 72)), ((66, 36), (85, 64)), ((68, 30), (90, 54)), ((69, 25), (93, 43)), ((69, 20), (94, 31)), ((68, 17), (93, 19)), ((66, 16), (87, 8))]
    petites = [((60, 42), (69, 56)), ((61, 35), (74, 48)), ((62, 28), (77, 38)), ((62, 23), (78, 28)), ((62, 18), (77, 18))]
    droite, gauche = [], []
    for plumes, l, seuils in ((grandes, 4.6, (1, 2, 2.9, 3.6)), (petites, 4.4, (1, 1.8, 2.4, 3))):
        for a, b in plumes:
            p = plume(*a, *b, l)
            droite.append(lueur(p, BRAISE, seuils))
            gauche.append(lueur(miroir(p), BRAISE, seuils))

    def cerne(im):  # un contour d'encre autour de l'aile entiere
        px = im.load()
        plein = {(x, y): px[x, y][:3] for y in range(N) for x in range(N) if px[x, y][3]}
        return B.poser(N, lambda x, y, dx: plein.get((x, y)), E.ENCRE)

    contour = [(0, 0.04), (0.06, 0.09), (0.14, 0.115), (0.215, 0.09), (0.205, 0.2), (0.22, 0.36), (0.21, 0.56), (0.155, 0.77), (0.08, 0.91), (0, 0.995)]
    f = forme(contour, 38.5, (2, 3, 6, 21, 11, 34), bord=5)
    return [("Aile gauche", cerne(superposer(gauche))), ("Aile droite", cerne(superposer(droite)))] + ecu_complet(f)


def cathedrale():
    """Un grand pavois a l'arc brise, traverse de verrieres."""
    contour = [(0, 0.005), (0.07, 0.04), (0.16, 0.105), (0.24, 0.19), (0.295, 0.29), (0.325, 0.4), (0.325, 0.82), (0.25, 0.87), (0.12, 0.91), (0, 0.99)]
    f = forme(contour, 40.5, (3, 4, 8, 24, 18, 35))
    e = B.relief(B.masque(N, contour))
    couches = ecu_complet(f)

    def plombs(x, y, dx):
        if (x, y) not in e or e[x, y][0] < f["bord"] + 1:
            return None
        a, d = math.atan2(abs(dx), y - f["cy"]), math.hypot(dx, y - f["cy"])
        if abs(d - 17) < 0.6 or d > 17 and any(abs(math.sin(a - b)) * d < 0.6 for b in (0.62, 2.35)):
            return LUMIERE[2]
        return None

    return couches[:2] + [("Verrière", B.poser(N, plombs))] + couches[2:]


def etoile():
    """Une etoile a huit branches, la plus longue vers le bas."""
    contour = [(0, 0.005), (0.10, 0.17), (0.30, 0.10), (0.29, 0.29), (0.49, 0.40), (0.30, 0.51), (0.285, 0.69), (0.13, 0.72), (0, 0.99)]
    return ecu_complet(forme(contour, 38.5, (2, 3, 7, 19, 19, 29), bord=5))


def eclats():
    """Quatre plaques ecartees par la croix, qui flotte dans la lumiere."""
    contour = [(0, 0.06), (0.2, 0.06), (0.35, 0.03), (0.475, 0.0), (0.45, 0.14), (0.44, 0.35), (0.40, 0.52), (0.30, 0.72), (0.16, 0.89), (0.0, 1.0)]
    plein, cy = B.masque(N, contour), 35.5
    f = forme(contour, cy, (3, 4, 8, 25, 25, 42), bord=5)
    lames = {(x, y) for x, y in plein if abs(x - 47.5) < 9 or abs(y - cy) < 9}
    couches = [("Lumière", B.poser(N, lambda x, y, dx: LUMIERE[6 if min(abs(dx), abs(y - cy)) < 6 else 4] if (x, y) in lames else None, E.ENCRE))]
    for nom, sx, sy in (("Plaque haut gauche", -1, -1), ("Plaque haut droite", 1, -1), ("Plaque bas gauche", -1, 1), ("Plaque bas droite", 1, 1)):
        e = B.relief({(x, y) for x, y in plein if (x - 47.5) * sx > 10 and (y - cy) * sy > 10})
        im = B.poser(N, lambda x, y, dx: LUMIERE[min(6, 3 + int((e[x, y][0] - f["bord"]) / 1.5))] if (x, y) in e else None, E.ENCRE)
        im.alpha_composite(B.bordure(N, e, f))
        couches.append((nom, im))
    libre = {p: (99, 0) for p in plein}
    return couches + [("Croix", B.croix(N, libre, f))]


def actuelle():
    """L'ecu a pointes dans sa premiere largeur, celle qui servait de repere au choix."""
    f = dict(forme(B.SACRE, 36.5, (3, 4, 9, 27, 22, 40), ((-18, -15), (18, -15), (-15, 16), (15, 16))), serre=0)
    e = B.relief(B.masque(N, f["contour"]))
    return ecu_complet(f) + [("Rubis des épaules", B.ornements(N, e, f))]


CHOIX = [("0 · L'actuelle", "l'écu à pointes, sans la gemme", actuelle), ("1 · Le soleil", "une rondache et ses rayons", soleil), ("2 · Les ailes", "un écu étroit et deux ailes", ailes),
         ("3 · La cathédrale", "un pavois en arc brisé", cathedrale), ("4 · L'étoile", "huit branches, la longue en bas", etoile), ("5 · Les éclats", "quatre plaques autour de la croix", eclats)]


def image(f):
    return superposer(c for _, c in f())


def planche():
    from styles import font

    im = Image.new("RGB", (1940, 1560), (24, 24, 30))
    d = ImageDraw.Draw(im)
    d.text((40, 30), "Le bouclier légendaire : cinq autres formes", font=font("segoeuib.ttf", 36), fill=(255, 255, 255))
    d.text((40, 82), "À droite de chaque image, la taille réelle sur la carte en 1080p : levée, puis au repos dans la main.", font=font("segoeui.ttf", 21), fill=(176, 176, 190))
    for i, (titre, sous, f) in enumerate(CHOIX):
        x, y, g = 40 + i % 3 * 630, 130 + i // 3 * 710, image(f)
        d.rectangle((x, y, x + 595, y + 595), fill=(58, 62, 78))
        a = g.resize((480, 480), Image.NEAREST)
        im.paste(a, (x + 2, y + 57), a)
        for h, dy in ((114, 160), (91, 330)):
            p = g.resize((N * 12, N * 12), Image.NEAREST).resize((h, h), Image.LANCZOS)
            im.paste(p, (x + 534 - h // 2, y + dy), p)
        d.text((x + 298, y + 622), titre, font=font("segoeuib.ttf", 26), fill=(255, 204, 80), anchor="mm")
        d.text((x + 298, y + 656), sous, font=font("segoeui.ttf", 21), fill=(200, 200, 212), anchor="mm")
    return im


def aseprites():
    """Une forme par fichier, une piece par calque, pour la retouche a la main."""
    from aseprite_io import build, work, write_manifest

    entrees = []
    for i, (_, _, f) in enumerate(CHOIX[1:], 1):
        e = dict(out=os.path.join(B.HERE, f"legendaire_{i}_{f.__name__}.aseprite"), ref=work("formes", f"{i}_ref.png"), w=N, h=N, layers=[])
        image(f).save(e["ref"])
        teintes = set()
        for j, (nom, c) in enumerate(f()):
            png = work("formes", f"{i}_{j}.png")
            c.save(png)
            teintes |= {k[1][:3] for k in c.getcolors(99999) if k[1][3]}
            e["layers"].append(dict(name=nom, png=png))
        e["palette"] = [list(c) for c in sorted(teintes)]
        entrees.append(e)
    build(write_manifest("formes", entrees))


if __name__ == "__main__":
    for i, (_, _, f) in enumerate(CHOIX[1:], 1):
        image(f).save(os.path.join(B.HERE, f"legendaire_{i}_{f.__name__}.png"))
    planche().save(os.path.join(B.HERE, "planche_legendaires.png"))
    aseprites()
