"""Le bouclier du Paladin, seul, du bois a la lumiere : python bouclier.py

Les matieres sont celles de l'epee (../2026-12-17_epee_paladin_legendaire/). La croix rouge reste aux cinq paliers :
peinte, ecaillee, emaillee, puis cernee d'or et de rubis. Le contour est trace une fois, puis pose sur chaque grille.
Coordonnees en fractions du cote, x compte depuis l'axe ; la lumiere vient d'en haut a gauche.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_epee_paladin_legendaire"))

import legendaire as L  # noqa: E402

E, M = L.E, L.M
OR, R, LUMIERE, ARGENT, ACIER = L.OR, M.RUBIS, L.LUMIERE, M.ARGENT, M.ACIER
EMAIL = [(96, 18, 32), (142, 28, 40), (186, 40, 46), (222, 68, 62), (250, 140, 120)]
NOMS = M.NOMS
TITRES = {8: "Bois", 16: "Fer brut, rouillé", 32: "Acier", 64: "Argent et or", 96: "Lumière"}

BOIS = [
    ".wgvsgf.",
    "wwgRrgfd",
    "wvRRrrfd",
    "wwgRrsfd",
    "wvgRrgfd",
    ".wgvsgf.",
    "..vgfd..",
    "...gf...",
]
PAL_BOIS = {"w": (206, 152, 88), "v": (178, 122, 66), "s": (170, 114, 62), "g": (146, 94, 52), "f": (122, 76, 42), "d": (98, 60, 36),
            "R": (190, 66, 50), "r": (150, 46, 42)}
FER = [
    "..kkkkkkkkkkkk..",
    ".kwwwwwwwwwssdk.",
    "kwggggghhgghhhdk",
    "kwggghhRrhhoOhdk",
    "kwghhhhRrhhhOhdk",
    "kwghRRRRrRrrhhdk",
    "kwghhhhRrhhhhhdk",
    "ksoOhhhRrhhhhhdk",
    "ksOghhhhrhhhhodk",
    ".ksghhhRrhhhOdk.",
    ".ksohhhRrhhhhdk.",
    "..ksOhhhhhhodk..",
    "...ksghhhhhdk...",
    "....ksgoOhdk....",
    ".....kksddk.....",
    ".......kk.......",
]
PAL_FER = dict(M.PAL_FER, h=(98, 98, 108), g=(124, 124, 130), d=(70, 68, 80), R=(160, 48, 46), r=(120, 34, 40))

# --- 32, 64 et 96 : la moitie droite du contour, de l'axe du haut a la pointe ---------------------------------------
SIMPLE = [(0, 0.02), (0.18, 0.03), (0.31, 0.065), (0.395, 0.13), (0.415, 0.26), (0.40, 0.42), (0.345, 0.6), (0.23, 0.79), (0.11, 0.91), (0, 0.985)]
ORNE = [(0, 0.015), (0.05, 0.06), (0.14, 0.095), (0.25, 0.09), (0.35, 0.055), (0.45, 0.015), (0.425, 0.12), (0.385, 0.22), (0.395, 0.3), (0.425, 0.38),
        (0.40, 0.5), (0.345, 0.63), (0.24, 0.79), (0.12, 0.91), (0, 0.985)]
SACRE = [(0, 0.005), (0.035, 0.05), (0.10, 0.085), (0.22, 0.085), (0.34, 0.045), (0.465, 0.005), (0.435, 0.11), (0.385, 0.2), (0.38, 0.27), (0.41, 0.33),
         (0.475, 0.365), (0.43, 0.45), (0.395, 0.56), (0.32, 0.69), (0.21, 0.82), (0.10, 0.92), (0, 0.99)]

# la legendaire est resserree d'un cinquieme : serre rentre d'autant les rubis des epaules
FORMES = {
    32: dict(contour=SIMPLE, bord=2, cy=12.5, croix=(1, 1.5, 1.5, 6.5, 6.5, 9.5)),
    64: dict(contour=ORNE, bord=4, cy=24.5, croix=(2, 3, 6, 18, 14, 26)),
    96: dict(contour=[(x * 0.8, y) for x, y in SACRE], serre=9, bord=6, cy=36.5, croix=(3, 4, 8, 27, 17, 35), gravures=((-14, -16), (14, -16), (-13, 16), (13, 16))),
}


def masque(n, pts):
    """Les pixels du contour donne par sa moitie droite."""
    k = 8
    m = (n - 2) * k  # un pixel de marge de chaque cote pour le contour d'encre
    im = Image.new("L", (n * k, n * k), 0)
    poly = [(n * k / 2 + x * m, k + y * m) for x, y in pts] + [(n * k / 2 - x * m, k + y * m) for x, y in reversed(pts)]
    ImageDraw.Draw(im).polygon(poly, fill=255)
    px = im.resize((n, n), Image.BOX).load()
    return {(x, y) for y in range(n) for x in range(n) if px[min(x, n - 1 - x), y] >= 128}


def relief(dedans):
    """{(x, y): (d, l)} : la distance au bord, et l'eclairage du biseau, de -1 (bas droite) a 1 (haut gauche)."""
    bord = [(x + i, y + j) for x, y in dedans for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)) if (x + i, y + j) not in dedans]
    out = {}
    for x, y in dedans:
        d2, bx, by = min(((bx - x) ** 2 + (by - y) ** 2, bx, by) for bx, by in bord)
        d = math.sqrt(d2)
        out[x, y] = d, -((bx - x) + (by - y)) / d / math.sqrt(2)
    return out


def poser(n, ton, encre=None, cotes=((1, 0), (-1, 0), (0, 1), (0, -1))):
    """Un calque : ton(x, y, dx) rend une teinte ou None ; encre cerne la piece, a l'interieur de l'image."""
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    plein = {}
    for y in range(n):
        for x in range(n):
            c = ton(x, y, x - (n - 1) / 2)
            if c:
                plein[x, y] = c
    if encre:
        for x, y in list(plein):
            for i, j in cotes:
                q = x + i, y + j
                if q not in plein and 0 <= q[0] < n and 0 <= q[1] < n:
                    im.putpixel(q, encre + (255,))
    for p, c in plein.items():
        im.putpixel(p, c + (255,))
    return im


def champ(n, e, f):
    cy = f["cy"]

    def acier(x, y, dx):
        if (x, y) not in e:
            return None
        b = dx + (y - cy) * 0.9
        c = 5 if dx < 0 else 3
        if abs(b + 5) < 1.6 or abs(b - 10) < 1.1:  # deux reflets en travers du plat
            c += 1
        return ACIER[c - (y > n * 0.62)]

    def argent(x, y, dx):
        if (x, y) not in e:
            return None
        b = dx + (y - cy) * 0.9
        c = (5 if y < cy else 4) if dx < 0 else (3 if y < cy else 2)  # quatre facettes autour de la croix
        if any(abs(b - m) < l for m, l in ((-22, 2.4), (-17, 0.8), (14, 2.4), (19, 0.8))):
            c += 1
        return ARGENT[c]

    def lumiere(x, y, dx):
        if (x, y) not in e:
            return None
        d = e[x, y][0] - f["bord"]
        c = 6 if d > 11 else 5 if d > 8 else 4 if d > 5.5 else 3 if d > 3 else 2
        for ox, oy in f["gravures"]:  # les croix gravees de l'epee, une par quartier
            if abs(dx - ox - (0.5 if ox > 0 else -0.5)) + abs(y - cy - oy + 0.5) <= 3 and (abs(dx - ox - (0.5 if ox > 0 else -0.5)) < 0.6 or abs(y - cy - oy + 0.5) < 0.6):
                return LUMIERE[2]
        return LUMIERE[c]

    return poser(n, {32: acier, 64: argent, 96: lumiere}[n], E.ENCRE)


def bordure(n, e, f):
    b = f["bord"]
    a = ACIER if n == 32 else OR

    def ton(x, y, dx):
        if (x, y) not in e:
            return None
        d, l = e[x, y]
        if d >= b + 1:
            return None
        if n == 32:
            return a[1] if d >= b else a[6 if l > 0.3 else 4 if l > -0.4 else 2]
        if d >= b:  # l'ombre de la bordure sur le champ
            return OR[0] if n == 64 else (150, 52, 16)
        if n == 96 and 2.9 <= d < 4.3:  # le filet d'email, comme dans la garde de l'epee
            return R[3 if l > 0.2 else 2 if l > -0.5 else 1]
        if d < 2:
            return a[6 if l > 0.35 else 4 if l > -0.2 else 3 if l > -0.6 else 2]
        if d < b - 1:
            return a[4 if l > 0.35 else 3 if l > -0.4 else 2]
        return a[1 if l > 0.2 else 2 if l > -0.5 else 4]

    return poser(n, ton)


def croix(n, e, f):
    cy, (liser, h0, h1, haut, cote, bas), b = f["cy"], f["croix"], f["bord"]

    def ton(x, y, dx):
        if (x, y) not in e or e[x, y][0] < b + 1:
            return None
        dy = y - cy
        marge = None
        for long_, trav, l in ((abs(dy), abs(dx), haut if dy < 0 else bas), (abs(dx), abs(dy), cote)):
            h = math.floor(h0 + (h1 - h0) * min(1, long_ / l) ** 2.2) + 0.5  # des demi-pixels : des traits continus
            if long_ <= l and trav <= h:
                marge = max(marge or 0, min(h - trav, math.floor(l) + 0.5 - long_) + 0.5)
        if marge is None:
            return None
        clair = dx + dy < 0
        if n == 32:
            return EMAIL[3 if dx < 0 and abs(dx) < 1 or dy < 0 and abs(dy) < 1 and abs(dx) > 1 else 2]
        if marge < liser:
            return OR[6 if marge < 1 and clair else 5 if clair else 3 if marge < 1 else 4] if n == 96 else OR[5 if clair else 3]
        if marge < liser + 1 and n == 96:
            return OR[1]
        return R[3 if clair else 2]

    if n == 32:  # une ombre portee seulement, pour une croix plus fine
        return poser(n, ton, EMAIL[0], ((1, 0), (0, 1)))
    return poser(n, ton, OR[0])


def ornements(n, e, f):
    """Un petit rubis en triangle, serti dans l'or de chaque epaule, comme au bout de la garde."""
    rangs = {64: ((4, 22, 24), (5, 21, 24), (6, 22, 23)), 96: ((6, 33, 38), (7, 32, 38), (8, 33, 37), (9, 33, 36), (10, 34, 36), (11, 34, 35))}[n]
    haut = {y: (a - f.get("serre", 0), b - f.get("serre", 0)) for y, a, b in rangs}

    def ton(x, y, dx):
        u = abs(dx) - 0.5
        if y in haut and haut[y][0] <= u <= haut[y][1]:
            return R[4 if dx < 0 and y == rangs[0][0] else 3 if dx < 0 or y < rangs[1][0] + 1 else 2]
        return None

    return poser(n, ton, OR[1])


def gemme(cy):
    """La gemme de la rare ; l'epique et la legendaire n'en ont pas."""
    def ton(x, y, dx):
        dy = y - cy
        if max(abs(dx), abs(dy)) > 2:
            return None
        return E.ROUGE[4 if -1 < dx < 0 and -1 < dy < 0 else 3 if dx + dy < 1 else 1]

    return poser(32, ton, E.ROUGE[0])


def calques(n):
    if n in (8, 16):
        return [("Bouclier", E.grille(*((BOIS, PAL_BOIS) if n == 8 else (FER, PAL_FER))))]
    f = FORMES[n]
    e = relief(masque(n, f["contour"]))
    out = [("Champ", champ(n, e, f)), ("Bordure", bordure(n, e, f)), ("Croix", croix(n, e, f))]
    return out + [("Gemme", gemme(f["cy"]))] if n == 32 else out + [("Rubis des épaules", ornements(n, e, f))]


if __name__ == "__main__":
    E.HERE, E.calques = HERE, calques
    for n in E.TAILLES:
        E.epee(n).save(os.path.join(HERE, f"bouclier_{n}.png"))
    E.planche("Le bouclier du Paladin, du bois à la lumière", [f"{NOMS[n]} · {TITRES[n]}" for n in E.TAILLES]).save(os.path.join(HERE, "planche.png"))
    E.aseprites("bouclier")
