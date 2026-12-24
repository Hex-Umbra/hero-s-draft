"""Le Reflet, essaye de trois manieres sur le portrait de face de chaque heros. Hors du jeu, pour la page.

    python encre.py

« blanc », retenue : une silhouette d'un seul blanc ; l'arme et deux yeux ronds en noir ; un tourbillon noir
tourne sur son torse, dessine a part. « analogue » : chaque teinte glisse vers sa voisine (30 degres).
« complementaire » : chaque teinte passe a son opposee (180 degres). La clarte de chaque pixel ne bouge pas dans les deux
dernieres. L'image est retournee comme dans un miroir. L'arme et les yeux sont traces a la main, heros par heros, dans
le repere du portrait non retourne : les portraits n'ont qu'un calque. Le vrai sprite : /workflow-creature.
"""
import base64
import json
import math
import os

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ICI = os.path.dirname(os.path.abspath(__file__))
CLASSES = os.path.join(ICI, "..", "..", "..", "assets", "data", "classes")
MANIERES = ("blanc", "analogue", "complementaire")

# L'arme : des contours pleins, puis ce qui passe devant elle (la main, le corps).
ARMES = {
    "paladin": ([[(44, 140), (57, 140), (60, 165), (52, 168)],
                 [(47, 196), (82, 182), (88, 182), (88, 190), (58, 204), (47, 204)],
                 [(62, 196), (79, 189), (117, 318), (115, 335), (109, 330)]], []),
    "mage": ([[(16, 4), (50, 4), (50, 119), (28, 119)], [(32, 119), (43, 119), (43, 305), (40, 309), (40, 328), (37, 328), (36, 309), (32, 305)]],
             [[(29, 120), (46, 120), (47, 138), (29, 138)]]),
    "berserker": ([[(48, 6), (99, 6), (99, 20), (84, 24), (76, 36), (97, 39), (97, 49), (74, 46), (72, 62), (50, 62)],
                   [(134, 48), (168, 57), (168, 66), (134, 56)], [(198, 62), (230, 62), (230, 84), (198, 74)],
                   [(3, 168), (24, 168), (28, 186), (3, 186)],
                   [(53, 200), (57, 199), (66, 206), (78, 215), (82, 214), (85, 218), (91, 219), (95, 214), (98, 210),
                    (100, 204), (95, 199), (97, 197), (105, 203), (118, 213), (110, 215), (104, 222), (99, 228),
                    (102, 230), (103, 236), (100, 241), (95, 242), (92, 240), (93, 249), (95, 255), (100, 264),
                    (104, 268), (102, 270), (95, 272), (87, 272), (79, 270), (69, 263), (61, 254), (56, 245), (55, 241),
                    (60, 242), (66, 240), (74, 240), (79, 236), (81, 233), (76, 229), (75, 221), (70, 218), (54, 208)]],
                  [[(86, 17), (89, 17), (95, 13), (95, 2), (99, 2), (99, 9), (96, 9), (96, 37), (86, 31)]]),
}
# La silhouette blanche : les centres des deux yeux ronds, puis leur rayon.
MARQUES = {
    "paladin": ((110, 33), (123, 33), 4),
    "mage": ((102, 47), (113, 47), 3),
    "berserker": ((110, 51), (125, 51), 4),
}
MARGE = 8  # autour du portrait, pour le lisere
TOURBILLON, POSES = 26, 24  # le rayon du tourbillon, et ses images pour un demi-tour : ses deux bras sont pareils
# Les yeux des deux manieres en couleurs, dessines rangee par rangee : (x, y, longueur).
YEUX = {
    "paladin": [(106, 31, 8), (106, 32, 8), (106, 33, 8), (107, 34, 6), (118, 32, 9), (118, 33, 8), (119, 31, 8)],
    "mage": [(101, 45, 3), (100, 46, 5), (101, 47, 4), (112, 45, 3), (111, 46, 5), (111, 47, 4)],
    "berserker": [(109, 50, 3), (109, 51, 5), (110, 52, 4), (124, 50, 3), (122, 51, 5), (122, 52, 4)],
}


def arme(nom, taille):
    m = Image.new("L", taille)
    d = ImageDraw.Draw(m)
    for i, formes in enumerate(ARMES[nom]):
        for f in formes:
            d.polygon(f, fill=0 if i else 255)
    return m


def tourbillon(tour):
    """Deux bras enroules sur un tour et demi, epais au coeur, effiles au bout ; dessine huit fois plus grand, puis reduit.

    Il tourne dans le sens de son enroulement : les bras semblent aspires vers le coeur."""
    z, cote = 8, 2 * TOURBILLON + 5
    m = Image.new("L", (cote * z, cote * z))
    d = ImageDraw.Draw(m)
    for bras in (0, math.pi):
        for i in range(901):
            t = i / 900
            rayon, angle = z * TOURBILLON * (0.06 + 0.94 * t), tour + bras + 3 * math.pi * t
            e = z * TOURBILLON * (0.135 - 0.1 * t)
            x, y = cote * z / 2 + rayon * math.cos(angle), cote * z / 2 + rayon * math.sin(angle)
            d.ellipse((x - e, y - e, x + e, y + e), fill=255)
    return m.resize((cote, cote), Image.BOX).point(lambda v: 255 if v > 110 else 0)


def contour(im):
    """Les pixels autour de la silhouette, et leur distance de 1 a 5 : trois octets chacun, pour le lisere de particules.js."""
    l, h = im.width + 2 * MARGE, im.height + 2 * MARGE
    m = Image.new("L", (l, h))
    m.paste(im.getchannel("A").point(lambda a: 255 if a > 127 else 0), (MARGE, MARGE))
    octets = bytearray()
    for d in range(1, 6):
        if d % 2:                                         # en croix, puis en carre : le bord reste rond
            large = m
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                large = ImageChops.lighter(large, ImageChops.offset(m, dx, dy))
        else:
            large = m.filter(ImageFilter.MaxFilter(3))
        for i, v in enumerate(ImageChops.subtract(large, m).tobytes()):
            if v:
                octets += (d << 17 | i).to_bytes(3, "big")
        m = large
    return {"l": l, "h": h, "points": base64.b64encode(bytes(octets)).decode()}


def oklab(r, v, b):
    r, v, b = ((c / 255) ** 2.2 for c in (r, v, b))
    l = (0.4122 * r + 0.5363 * v + 0.0515 * b) ** (1 / 3)
    m = (0.2119 * r + 0.6807 * v + 0.1074 * b) ** (1 / 3)
    s = (0.0883 * r + 0.2817 * v + 0.6300 * b) ** (1 / 3)
    return 0.2105 * l + 0.7936 * m - 0.0041 * s, 1.9780 * l - 2.4286 * m + 0.4506 * s, 0.0259 * l + 0.7828 * m - 0.8087 * s


def rvb(L, a, b):
    l, m, s = (L + 0.3963 * a + 0.2158 * b) ** 3, (L - 0.1056 * a - 0.0639 * b) ** 3, (L - 0.0895 * a - 1.2915 * b) ** 3
    c = (4.0767 * l - 3.3077 * m + 0.2310 * s, -1.2684 * l + 2.6098 * m - 0.3413 * s, -0.0042 * l - 0.7034 * m + 1.7076 * s)
    return tuple(int(255 * max(0, min(1, x)) ** (1 / 2.2) + 0.5) for x in c)


def tourne(c, angle, dominante, teinte):
    """La couleur [c], sa teinte tournee de [angle] ; un gris prend un peu de la [dominante] du heros, tournee aussi."""
    L, a, b = oklab(*c)
    force = max(0, 1 - math.hypot(a, b) / 0.04) * teinte * min(1, 2.2 * L)
    a, b = a + force * dominante[0], b + force * dominante[1]
    a, b = 1.15 * a, 1.15 * b
    k, s = math.cos(math.radians(angle)), math.sin(math.radians(angle))
    return rvb(L, a * k - b * s, a * s + b * k)


def reflet(nom, maniere):
    im = Image.open(os.path.join(CLASSES, nom, "portrait.png")).convert("RGBA")
    corps = im.getchannel("A").point(lambda a: 255 if a > 127 else 0)
    lame = ImageChops.multiply(arme(nom, im.size), corps)
    px, pm, pl = im.load(), corps.load(), lame.load()
    points = [(x, y) for y in range(im.height) for x in range(im.width) if pm[x, y]]
    if maniere == "blanc":
        for p in points:
            px[p] = (8, 8, 12, 255) if pl[p] else (250, 250, 254, 255)
        # L'arme noire se detache du corps et de l'eau noire par un filet blanc.
        autour = ImageChops.subtract(lame.filter(ImageFilter.MaxFilter(3)), lame)
        im.paste((250, 250, 254, 255), (0, 0), autour)
        oeil = (4, 4, 8, 255)
    else:
        labs = [oklab(*px[p][:3]) for p in points]
        # La dominante : la teinte moyenne des pixels colores.
        vifs = [(c[1], c[2]) for c in labs if math.hypot(c[1], c[2]) > 0.05]
        a, b = sum(v[0] for v in vifs), sum(v[1] for v in vifs)
        n = math.hypot(a, b)
        for p in points:
            px[p] = (*tourne(px[p][:3], 30 if maniere == "analogue" else 180, (a / n, b / n), 0.045), 255)
        oeil = (255, 255, 255, 255)
    yeux = Image.new("L", im.size)
    d = ImageDraw.Draw(yeux)
    if maniere == "blanc":
        *centres, rayon = MARQUES[nom]
        for x, y in centres:
            d.ellipse((x - rayon, y - rayon, x + rayon, y + rayon), fill=255)
    else:
        for x, y, l in YEUX[nom]:
            d.line((x, y, x + l - 1, y), fill=255)
    im.paste(oeil, (0, 0), yeux)
    im = im.transpose(Image.FLIP_LEFT_RIGHT)
    im.save(os.path.join(ICI, "img", f"reflet_{nom}_{maniere}.webp"), lossless=True)
    return im


if __name__ == "__main__":
    images = {(heros, m): reflet(heros, m) for heros in ARMES for m in MANIERES}
    with open(os.path.join(ICI, "contours.js"), "w", encoding="utf-8", newline="\n") as f:
        f.write("// Ecrit par encre.py : ne pas modifier a la main.\n")
        f.write(f"const MARGE_CONTOUR = {MARGE};\nconst CONTOURS = {json.dumps({n: contour(images[n, 'blanc']) for n in ARMES})};\n")
    poses = [tourbillon(math.pi * i / POSES) for i in range(POSES)]
    c = poses[0].width
    planche = Image.new("RGBA", (c * POSES, c))
    for i, p in enumerate(poses):
        planche.paste((4, 4, 8, 255), (c * i, 0), p)
    planche.save(os.path.join(ICI, "img", "tourbillon.webp"), lossless=True)
