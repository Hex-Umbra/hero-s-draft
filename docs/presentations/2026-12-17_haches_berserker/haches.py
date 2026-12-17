"""Les deux haches du Berserker, seules, du bois a la fureur : python haches.py

La forme vient du sprite de combat : un fer qui s'evase, une barbe longue, un talon en marteau. La prise de cuir rouge
reste aux cinq paliers. L'image a deja les proportions de la fenetre de la carte (5:4).
Repere d'une hache, en fractions de la hauteur depuis l'oeil du fer : a le long du manche, vers le haut ; b vers le
tranchant. Les manches sont a 45 degres exacts, en marches d'un pixel ; la lumiere vient d'en haut a gauche.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "2026-12-17_epee_paladin_legendaire"))

import legendaire as L  # noqa: E402

E, M = L.E, L.M
ENCRE, NOMS = E.ENCRE, M.NOMS
TITRES = {8: "Bois", 16: "Fer brut, rouillé", 32: "Acier", 64: "Acier noir et or", 96: "Fureur"}

FER = [(60, 56, 66), (84, 82, 92), (106, 106, 114), (128, 128, 134), (152, 152, 156), (176, 176, 178), (200, 200, 198)]
NOIR = [(22, 22, 36), (36, 38, 56), (52, 56, 78), (72, 78, 104), (98, 106, 134), (134, 144, 170), (178, 188, 208)]
BRAISE = [(44, 10, 22), (84, 14, 28), (138, 20, 32), (200, 34, 34), (246, 82, 38), (255, 158, 56), (255, 236, 150)]
CENDRE = [(20, 14, 24), (34, 22, 34), (50, 32, 44), (70, 46, 56), (96, 64, 70)]
BOIS = [(46, 28, 26), (78, 48, 36), (112, 72, 48), (150, 102, 66), (184, 134, 90)]
BRUN = [(40, 22, 24), (66, 36, 32), (96, 54, 42), (126, 76, 54), (158, 104, 72)]
OS = [(84, 60, 56), (140, 112, 92), (188, 162, 130), (226, 206, 172), (250, 240, 216)]
ROUGE = [(70, 14, 26), (112, 22, 34), (158, 34, 42), (202, 54, 52), (240, 104, 84)]

BOIS8 = [
    ".b......b.",
    "wgb....dgv",
    "wggb..dggv",
    ".wv.Rr.vv.",
    "....rR....",
    "...d..b...",
    "..d....b..",
    ".d......b.",
]
PAL8 = {"w": (222, 172, 106), "v": (196, 142, 80), "g": (158, 106, 60), "b": (122, 76, 42), "d": (98, 60, 36), "R": (196, 62, 50), "r": (152, 42, 42)}


ROUILLE = {"gauche": {(4, 4): 1, (4, 5): 1, (5, 5): 0, (3, 7): 1, (1, 5): None}, "droite": {(14, 3): 1, (15, 3): 0, (16, 5): 1, (17, 5): 0, (17, 6): 1}}
OXYDE = [(124, 62, 38), (176, 98, 52)]


def bez(p, c, q, k=24):
    return [tuple((1 - t) ** 2 * p[i] + 2 * t * (1 - t) * c[i] + t * t * q[i] for i in (0, 1)) for t in (j / k for j in range(k + 1))]


# le fer simple : la corne du haut, le fil du tranchant, la barbe
SIMPLE = dict(haut=((0.07, 0.03), (0.055, 0.15), (0.17, 0.25)), fil=((0.17, 0.25), (-0.02, 0.40), (-0.25, 0.185)), bas=((-0.25, 0.185), (-0.07, 0.15), (-0.07, 0.03)),
              talon=[(0.05, -0.02), (0.065, -0.125), (-0.065, -0.125), (-0.05, -0.02)])

# l'epique : un fer plus grand, la barbe plus longue et plus creusee
ORNE = dict(haut=((0.07, 0.03), (0.05, 0.17), (0.185, 0.275)), fil=((0.185, 0.275), (0.0, 0.46), (-0.30, 0.20)), bas=((-0.30, 0.20), (-0.085, 0.17), (-0.075, 0.03)),
            talon=[(0.045, -0.02), (0.05, -0.085), (0.08, -0.15), (-0.08, -0.15), (-0.05, -0.085), (-0.045, -0.02)])
# la legendaire : deux longues pointes, une pointe de lance en haut, une corne a la place du marteau
FURIE = dict(haut=((0.075, 0.03), (0.055, 0.165), (0.235, 0.265)), fil=((0.235, 0.265), (0.01, 0.50), (-0.345, 0.205)),
             bas=((-0.345, 0.205), (-0.10, 0.185), (-0.075, 0.03)), talon=[(0.075, -0.05), (0.075, 0.05), (0.15, 0.028), (0.225, 0), (0.15, -0.028)])

FORMES = {
    16: dict(SIMPLE, oeil=(0.215, 0.28), manche=1, bout=0.09, douille=(0.07, 0.05), prise=3, fil_l=1.3),
    32: dict(SIMPLE, oeil=(0.215, 0.25), manche=2, bout=0.15, douille=(0.075, 0.05), prise=6, fil_l=2.1),
    64: dict(ORNE, oeil=(0.22, 0.26), manche=3, bout=0.15, douille=(0.085, 0.05), prise=12, fil_l=3.4),
    96: dict(FURIE, oeil=(0.235, 0.225), manche=4, bout=0.10, douille=(0.085, 0.05), prise=18, fil_l=4.0),
}


def contour(pts):
    """Une suite de courbes (p, controle, p, controle, p...)."""
    return [q for i in range(0, len(pts) - 2, 2) for q in bez(*pts[i:i + 3])]


class Hache:
    """Une hache posee dans l'image : ecran <-> repere. cote = 1 a droite, -1 a gauche."""

    def __init__(self, n, cote):
        self.n, self.w, self.cote, self.f = n, n * 5 // 4, cote, FORMES[n]
        self.ox, self.oy = round(self.w / 2 + self.f["oeil"][1] * n), round(self.f["oeil"][0] * n)

    def local(self, x, y):
        """(a, b) en pixels ; b compte en pas de diagonale : b = 0 sur l'axe du manche."""
        x = x if self.cote > 0 else self.w - 1 - x
        dx, dy = x - self.ox, y - self.oy
        return dx - dy, dx + dy

    def ecran(self, a, b):
        x, y = self.ox + 0.5 + (a + b) * self.n / math.sqrt(2), self.oy + 0.5 + (b - a) * self.n / math.sqrt(2)
        return (x if self.cote > 0 else self.w - x), y

    def masque(self, pts):
        k = 8
        im = Image.new("L", (self.w * k, self.n * k), 0)
        ImageDraw.Draw(im).polygon([(x * k, y * k) for x, y in (self.ecran(*p) for p in pts)], fill=255)
        px = im.resize((self.w, self.n), Image.BOX).load()
        return {(x, y) for y in range(self.n) for x in range(self.w) if px[x, y] >= 128}

    def piece(self, ton, encre=ENCRE):
        """Un calque entier, cerne : ton(x, y) rend une teinte ou None."""
        im = Image.new("RGBA", (self.w, self.n), (0, 0, 0, 0))
        plein = {(x, y): c for y in range(self.n) for x in range(self.w) for c in (ton(x, y),) if c}
        for x, y in plein:
            for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if encre and q not in plein and 0 <= q[0] < self.w and 0 <= q[1] < self.n:
                    im.putpixel(q, encre + (255,))
        for p, c in plein.items():
            im.putpixel(p, c + (255,))
        return im


def relief(dedans):
    """{(x, y): (d, l)} : la distance au bord, et l'eclairage du biseau, de -1 (bas droite) a 1 (haut gauche)."""
    bord = {(x + i, y + j) for x, y in dedans for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)) if (x + i, y + j) not in dedans}
    out = {}
    for x, y in dedans:
        d2, bx, by = min(((bx - x) ** 2 + (by - y) ** 2, bx, by) for bx, by in bord)
        d = math.sqrt(d2)
        out[x, y] = d, -((bx - x) + (by - y)) / d / math.sqrt(2)
    return out


def clair(h, b, w):
    """Le ton d'un cylindre a 45 degres, de 0 a 1 : a droite la lumiere longe le flanc exterieur du haut."""
    t = (b if h.cote > 0 else b * 0.85) / max(1, w)
    return 1 if t < -0.35 else 0.55 if t < 0.4 else 0.15


def manche(h, teintes, pommeau=None):
    n, f = h.n, h.f
    w, haut = f["manche"], f["bout"] * n * math.sqrt(2)
    bas = -(n - 2 - h.oy) * 2 + w

    def ton(x, y):
        a, b = h.local(x, y)
        if abs(b) > w or not bas <= a <= haut:
            return None
        k = clair(h, b, w)
        c = 3 if k == 1 else 2 if k > 0.5 else 1
        if pommeau and a < bas + n * 0.09:
            return pommeau[5 if k == 1 else 3 if k > 0.5 else 2]
        if n >= 64 and (a * 7 + b * 3) % 29 < 2:  # le fil du bois
            c -= 1
        return teintes[c]

    return h.piece(ton)


def prise(h, teintes, fil=None):
    """Le cuir rouge, enroule la ou les manches se croisent."""
    n, f = h.n, h.f
    w = f["manche"] + (n >= 64)
    milieu = -2 * f["oeil"][1] * n  # l'axe de l'image, en pas de diagonale
    pas = {16: 4, 32: 6, 64: 6, 96: 8}[n]

    def ton(x, y):
        a, b = h.local(x, y)
        if abs(b) > w or abs(a - milieu) > f["prise"]:
            return None
        k = clair(h, b, w)
        c = 4 if k == 1 and n > 32 else 3 if k == 1 else 2 if k > 0.5 else 1
        if n > 16 and (a + b * h.cote) % pas < (2 if n > 32 else 1):
            c = max(0, c - 2)
        if fil and abs(abs(a - milieu) - f["prise"] + 1.5) < 2:
            return fil[5 if k == 1 else 3 if k > 0.5 else 2]
        return teintes[c]

    return h.piece(ton)


def fer(h, ton_fer):
    """Le fer d'un seul tenant : la lame, le talon et la douille. ton_fer(x, y, infos) choisit la teinte."""
    n, f = h.n, h.f
    fil = bez(*f["fil"])
    lame = h.masque(contour(f["haut"]) + fil + contour(f["bas"]) + [(0, 0)])
    talon = h.masque(f["talon"])
    da, db = f["douille"]
    douille = h.masque([(da, -db), (da, db), (-da, db), (-da, -db)])
    tout = lame | talon | douille
    e, ed, et = relief(tout), relief(douille), relief(talon | douille)
    pts = [h.ecran(*p) for p in bez(*f["fil"], 60)]

    def ton(x, y):
        if (x, y) not in tout:
            return None
        a, b = h.local(x, y)
        tr = min(math.hypot(x + 0.5 - px, y + 0.5 - py) for px, py in pts) if (x, y) in lame else 99
        piece = "douille" if (x, y) in douille else "talon" if (x, y) in talon else "lame"
        d, l = (ed if piece == "douille" else et if piece == "talon" else e)[x, y]
        return ton_fer(x, y, dict(a=a / n / math.sqrt(2), b=b / n / math.sqrt(2), d=d, l=l, tr=tr, piece=piece))

    return h.piece(ton)


def metal(h, T, plat):
    """Un fer ordinaire : le plat mat, le tranchant poli, la douille en relief."""
    f = h.f

    def ton(x, y, i):
        g = h.cote < 0
        if i["piece"] == "douille":
            return T[plat + 1 if i["d"] < 1.5 and i["l"] > 0.2 else plat - 2 if i["d"] < 1.5 and i["l"] < -0.2 else plat - 1]
        if i["piece"] == "talon":
            return T[plat + 2 if i["l"] > 0.3 and i["d"] < 1.5 else plat + 1 if g else plat]
        if i["tr"] < f["fil_l"]:
            return T[6 if i["tr"] < f["fil_l"] * 0.75 or g else 5]
        if i["tr"] < f["fil_l"] + 1 and h.n > 16:
            return T[plat - 2]
        if i["d"] < 1.5 and i["l"] > 0.2:
            return T[min(6, plat + 2)]
        return T[plat + (1 if g else 0) - (1 if i["b"] < 0.085 else 0)]

    return fer(h, ton)


def rouiller(im, cle):
    """La rouille de la peu commune, posee au pixel ; None ouvre une breche dans le tranchant."""
    for p, c in ROUILLE[cle].items():
        im.putpixel(p, (OXYDE[c] if c is not None else ENCRE) + (255,))
    return im


def griffes(h, x, y):
    """Les trois traits de peinture de guerre que le Berserker porte dans le dos, droits dans l'image."""
    x0, y0 = h.ecran(-0.045, 0.185)
    dy = y - math.floor(y0)
    for k, (haut, bas) in enumerate(((-4, 3), (-5, 4), (-4, 2))):
        if haut <= dy <= bas:
            dx = (x - math.floor(x0)) * h.cote - (k - 1) * 4 + (dy + 5) // 4 - 1
            if dx == 0 or dx == 1 and haut < dy < bas:
                return M.RUBIS[3 if dx == 0 else 2]
    return None


def fer_noir(h):
    """L'epique : acier noir, filet et viroles d'or, peinture de guerre."""
    f, T, g = h.f, NOIR, h.cote < 0

    def ton(x, y, i):
        hautg, basd = i["d"] < 1.5 and i["l"] > 0.2, i["d"] < 1.5 and i["l"] < -0.2
        if i["piece"] == "douille":
            if abs(i["a"]) > 0.05:
                return M.OR[5 if hautg else 2 if basd else 4 if g else 3]
            return T[4 if hautg else 1 if basd else 2]
        if i["piece"] == "talon":
            if i["b"] < -0.12:
                return M.OR[5 if hautg else 2 if basd else 4 if g else 3]
            return T[4 if hautg else 1 if basd else 3 if g else 2]
        if i["tr"] < f["fil_l"]:
            return M.ARGENT[6 if i["tr"] < 1.6 else 4 if g else 3]
        if i["tr"] < f["fil_l"] + 1:
            return T[0]
        if griffes(h, x, y):
            return griffes(h, x, y)
        if f["fil_l"] + 2 <= i["tr"] < f["fil_l"] + 3.1 and i["d"] > 1.5:
            return M.OR[4 if g else 3]
        if hautg:
            return T[5]
        return T[(3 if g else 2) - (i["b"] < 0.10)]

    return fer(h, ton)


def segment(x, y, p, q):
    vx, vy = q[0] - p[0], q[1] - p[1]
    t = max(0, min(1, ((x - p[0]) * vx + (y - p[1]) * vy) / (vx * vx + vy * vy)))
    return math.hypot(x - p[0] - t * vx, y - p[1] - t * vy)


FENTES = [[(0.02, 0.06), (0.035, 0.12), (0.01, 0.16), (0.045, 0.215), (0.06, 0.28)], [(0.035, 0.12), (0.09, 0.17), (0.12, 0.23)],
          [(-0.03, 0.06), (-0.07, 0.11), (-0.10, 0.185), (-0.15, 0.205), (-0.19, 0.25)], [(-0.07, 0.11), (-0.045, 0.17), (-0.075, 0.24), (-0.06, 0.30)]]


def fer_braise(h):
    """La legendaire : une pierre noire fendue de lave, le tranchant chauffe a blanc."""
    f, g = h.f, h.cote < 0
    fentes = [(h.ecran(*p), h.ecran(*q)) for l in FENTES for p, q in zip(l, l[1:])]

    def ton(x, y, i):
        hautg, basd = i["d"] < 1.5 and i["l"] > 0.2, i["d"] < 1.5 and i["l"] < -0.2
        if i["piece"] == "douille":
            if abs(i["a"]) > 0.055:
                return M.OR[6 if hautg else 2 if basd else 4 if g else 3]
            return CENDRE[4 if hautg else 1 if basd else 2]
        if i["piece"] == "talon":  # la pointe de lance, au bout du manche
            return BRAISE[5 if hautg else 2 if basd else 4 if i["a"] > 0.16 else 3]
        t = i["tr"]
        if t < 9:  # du blanc au rouge sombre, en partant du tranchant
            return BRAISE[6 if t < 2.4 else 5 if t < 4 else 4 if t < 5.6 else 3 if t < 7.2 else 2]
        fente = min(segment(x + 0.5, y + 0.5, p, q) for p, q in fentes)
        if fente < 0.75:
            return BRAISE[5 if t < 16 else 4]
        if fente < 1.7:
            return BRAISE[2]
        if hautg:
            return CENDRE[4]
        return CENDRE[2 if g else 1]

    return fer(h, ton)


def corne(h):
    """La corne d'ivoire, a la place du marteau, recourbee vers le bas comme celles du casque."""
    pts = bez((0.06, -0.03), (0.075, -0.15), (-0.085, -0.215)) + bez((-0.085, -0.215), (-0.015, -0.115), (-0.06, -0.03))
    e = relief(h.masque(pts))

    def ton(x, y):
        if (x, y) not in e:
            return None
        d, l = e[x, y]
        b = h.local(x, y)[1] / h.n / math.sqrt(2)
        if -0.085 < b:
            return M.OR[5 if l > 0.2 else 3 if l > -0.4 else 2]
        c = 4 if l > 0.25 else 3 if l > -0.35 else 2
        return OS[max(0, c - (b < -0.17) - (round(b * 96) % 5 == 0))]

    return h.piece(ton)


def calques_hache(n, cote):
    h = Hache(n, cote)
    cle = "droite" if cote > 0 else "gauche"
    if n == 16:
        ps = [("Manche", manche(h, BOIS)), ("Prise", prise(h, ROUGE)), ("Fer", rouiller(metal(h, FER, 2), cle))]
    elif n == 32:
        ps = [("Manche", manche(h, BOIS)), ("Prise", prise(h, ROUGE)), ("Fer", metal(h, M.ACIER, 3))]
    elif n == 64:
        ps = [("Manche", manche(h, BRUN, M.OR)), ("Prise", prise(h, ROUGE, M.OR)), ("Fer", fer_noir(h))]
    else:
        ps = [("Manche", manche(h, CENDRE, M.OR)), ("Prise", prise(h, ROUGE, M.OR)), ("Corne", corne(h)), ("Fer", fer_braise(h))]
    return [(f"{nom} {cle}", im) for nom, im in ps]


def calques(n):
    """Du bas vers le haut : la hache de gauche passe sous celle de droite."""
    if n == 8:
        return [("Haches", E.grille(BOIS8, PAL8))]
    return calques_hache(n, -1) + calques_hache(n, 1)


def image(n):
    cs = calques(n)
    im = cs[0][1].copy()
    for _, c in cs[1:]:
        im.alpha_composite(c)
    return im


def planche(titre="Les haches du Berserker, du bois à la fureur"):
    from styles import font

    im = Image.new("RGB", (2180, 820), (24, 24, 30))
    d = ImageDraw.Draw(im)
    d.text((40, 30), titre, font=font("segoeuib.ttf", 36), fill=(255, 255, 255))
    d.text((40, 526), "À la taille de la carte en jeu, en 1080p (levée, puis au repos)", font=font("segoeui.ttf", 24), fill=(200, 200, 212))
    for i, n in enumerate(E.TAILLES):
        x = 40 + i * 424
        d.rectangle((x, 100, x + 403, 423), fill=(58, 62, 78))
        k = {8: 38, 16: 19, 32: 9, 64: 5, 96: 3}[n]  # un nombre entier de pixels ecran par pixel du dessin
        g = image(n).resize((n * 5 // 4 * k, n * k), Image.NEAREST)
        im.paste(g, (x + 202 - g.width // 2, 262 - g.height // 2), g)
        d.text((x + 202, 455), f"{NOMS[n]} · {TITRES[n]}", font=font("segoeuib.ttf", 24), fill=(255, 204, 80), anchor="mm")
        for dx, h in ((10, 114), (200, 91)):
            w = h * 5 // 4
            d.rectangle((x + dx, 575, x + dx + w + 20, 575 + h + 20), fill=(58, 62, 78))
            g = image(n).resize((n * 15, n * 12), Image.NEAREST).resize((w, h), Image.LANCZOS)
            im.paste(g, (x + dx + 10, 585), g)
    d.text((40, 750), "Les cinq images ont un fond transparent.", font=font("segoeui.ttf", 22), fill=(150, 150, 164))
    return im


def aseprites(nom_fichier="haches"):
    """Un .aseprite par taille, une piece par calque, relu dans Aseprite et compare au PNG."""
    from aseprite_io import build, work, write_manifest

    entrees = []
    for n in E.TAILLES:
        e = dict(out=os.path.join(HERE, f"{nom_fichier}_{n}.aseprite"), ref=work(nom_fichier, f"{n}_ref.png"), w=n * 5 // 4, h=n, layers=[])
        image(n).save(e["ref"])
        teintes = set()
        for i, (nom, c) in enumerate(calques(n)):
            png = work(nom_fichier, f"{n}_{i}.png")
            c.save(png)
            teintes |= {k[1][:3] for k in c.getcolors(99999) if k[1][3]}
            e["layers"].append(dict(name=nom, png=png))
        e["palette"] = [list(c) for c in sorted(teintes)]
        entrees.append(e)
    build(write_manifest(nom_fichier, entrees))


if __name__ == "__main__":
    for n in E.TAILLES:
        image(n).save(os.path.join(HERE, f"haches_{n}.png"))
    planche().save(os.path.join(HERE, "planche.png"))
    aseprites()
