"""L'epee du Paladin seule, sur fond transparent, en 8, 16, 32, 64 et 96 pixels de cote.

    python epee.py

La meme arme que l'animation de la Frappe (maquette du 04/12/2026) : lame a gouttiere, garde a boules, gemme en
losange, poignee de cuir brun, pommeau rond a gemme. Le 8 et le 16 sont poses pixel par pixel ; a partir de 32,
chaque piece est dessinee dans le repere de la lame, s le long et t en travers : ses bords suivent la diagonale en
marches regulieres d'un pixel. La lumiere vient d'en haut a gauche. Une piece = un calque entier.
"""
import math
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "..", "art_src", "tools"))

TAILLES = (8, 16, 32, 64, 96)
CALQUES = ("Poignée", "Pommeau", "Lame", "Garde", "Gemme")

ENCRE = (22, 18, 34)
ACIER = [(44, 46, 66), (74, 80, 106), (112, 120, 148), (152, 160, 186), (190, 198, 218), (222, 228, 240), (250, 252, 255)]
ROUGE = [(78, 16, 30), (122, 24, 38), (170, 36, 46), (214, 62, 60), (255, 176, 160)]
CUIR = [(46, 28, 26), (78, 48, 36), (112, 72, 48), (150, 102, 66)]

# --- 8 et 16 : poses a la main, une lettre par pixel, une grille par calque ---------------

POSES = {
    8: {
        "pal": {"w": ACIER[6], "g": ACIER[3], "s": ACIER[4], "d": ACIER[2], "r": ROUGE[3], "b": CUIR[2], "p": ROUGE[2]},
        "Lame": [".......w", "......wg", ".....wg.", "....wg..", "...wg...", "........", "........", "........"],
        "Garde": ["........", "........", "........", "s.......", ".s......", "........", "...d....", "....d..."],
        "Gemme": ["........", "........", "........", "........", "........", "..r.....", "........", "........"],
        "Poignée": ["........", "........", "........", "........", "........", "........", ".b......", "........"],
        "Pommeau": ["........", "........", "........", "........", "........", "........", "........", "p......."],
    },
}
EPEE16 = [
    ".............kkk",
    "............kwwk",
    "...........kwwgk",
    "..........kwwgk.",
    ".........kwwgk..",
    "........kwwgk...",
    "..kk...kwwgk....",
    ".kwsk.kwwgk.....",
    ".kssskwwgk......",
    "..kksrrgk.......",
    "....krRdk.......",
    "...kbkdddk......",
    "..kbBk.kddk.....",
    ".krBk...kkk.....",
    ".kRrk...........",
    "..kk............",
]
PAL16 = {"k": ENCRE, "w": ACIER[6], "g": ACIER[3], "s": ACIER[5], "d": ACIER[3], "r": ROUGE[3], "R": ROUGE[2], "b": CUIR[3], "B": CUIR[2]}

# --- 32, 64 et 96 : les mesures de chaque taille, dans le repere de la lame ----------------

MESURES = {
    32: dict(pommeau=(7, 2.95, 0.8), poignee=(11, 20, 2), garde=(20, 23, 13), boule=(15, 1.9), gemme=(21.5, 4.6, 3.6), lame=(22, 53, 61, 4), gouttiere=(26, 46, 0)),
    64: dict(pommeau=(12, 5.2, 2.5), poignee=(18, 42, 4), virole=25, garde=(41, 47, 29), boule=(33, 3.3), gemme=(44, 8.5, 6.5), lame=(45, 104, 122, 6), gouttiere=(56, 100, 1)),
    96: dict(pommeau=(17, 7.8, 3.9), poignee=(26, 62, 6), virole=34, garde=(61, 70, 44), boule=(50, 4.9), gemme=(66, 12.9, 9.8), lame=(67, 154, 187, 10), gouttiere=(86, 152, 3)),
}


class Piece:
    """Une piece sur sa propre image ; contour() la cerne d'un pixel d'encre."""

    def __init__(self, n):
        self.n, self.im = n, Image.new("RGBA", (n, n), (0, 0, 0, 0))

    def peindre(self, couleur):
        """couleur(s, t, px, py) rend une teinte, ou None hors de la piece."""
        for y in range(self.n):
            for x in range(self.n):
                yy = self.n - 1 - y
                c = couleur(x + yy, x - yy, x, yy)
                if c:
                    self.im.putpixel((x, y), c + (255,))
        return self

    def contour(self):
        plein = [(x, y) for y in range(self.n) for x in range(self.n) if self.im.getpixel((x, y))[3]]
        dedans = set(plein)
        for x, y in plein:
            for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if q not in dedans and 0 <= q[0] < self.n and 0 <= q[1] < self.n:
                    self.im.putpixel(q, ENCRE + (255,))
        return self.im


def boule(dx, dy, r, tons):
    """Une bille eclairee d'en haut a gauche (dy vers le haut) : le ton selon la pente."""
    d = math.hypot(dx, dy) / r
    if d > 1:
        return None
    v = (-dx * 0.66 + dy * 0.75) / r * 0.75 + math.sqrt(max(0, 1 - d * d)) * 0.62
    return tons[max(0, min(len(tons) - 1, int((v + 0.35) / 1.32 * len(tons))))]


def lame(n, m):
    s0, s1, s2, w = m["lame"]
    g0, g1, gw = m["gouttiere"]

    def ton(s, t):
        bout = s > s1
        lim = w if not bout else w * (1 - ((s - s1) / (s2 - s1)) ** 1.12)
        if s < s0 or s > s2 or abs(t) > lim + 0.01:
            return None
        if n == 32:
            c = 6 if t <= -3 else 5 if t < 0 else 3 if t < 3 else 2
            if g0 <= s <= g1 and t == 0:
                c = 2
            return ACIER[c]
        dedans = g0 + abs(t) <= s <= g1 - abs(t)
        if dedans and abs(t) <= gw:  # la gouttiere : son bord gauche dans l'ombre, son bord droit eclaire
            c = 1 if t < 0 else 2 if t < gw else 5
            if n == 96:  # plus large : un fond uni entre une arete d'ombre et une arete de lumiere
                c = 0 if t == -gw else 2 if t < gw else 6
            return ACIER[c]
        if t <= -(lim - 1.2):
            c = 6
        elif t < 0:
            c = 5 if n == 64 or t < -w * 0.45 else 4
        elif t < lim - 1.9:
            c = 3
        else:
            c = 2
        # les reflets : des bandes en biais ou l'acier monte d'un ton
        b = s + t * 0.9
        for a, e in ((0.30, 0.05), (0.385, 0.012), (0.72, 0.035)):
            if abs(b - (s0 + a * (s2 - s0))) <= e * (s2 - s0) / 2 * 2:
                c = min(6, c + 1)
        if s < s0 + (6 if n == 64 else 13):  # l'ombre de la garde au talon
            c -= 1
        if n == 96 and s in (s0 + 13, s0 + 14):
            c = 1 if s == s0 + 13 else 6
        return ACIER[c]

    return Piece(n).peindre(lambda s, t, x, y: ton(s, t)).contour()


def garde(n, m):
    a, b, l = m["garde"]
    cs = (a + b) / 2
    bt, r = m["boule"]

    def ton(s, t, x, y):
        for sens in (-1, 1):  # les boules, au bout des quillons
            cx, cy = (cs + sens * bt) / 2, (cs - sens * bt) / 2
            c = boule(x - cx, y - cy, r, ACIER[1:])
            if c:
                return c
        if not (a <= s <= b and abs(t) <= l):
            return None
        k = (b - s) / (b - a)  # 0 cote lame, 1 cote poignee
        c = 6 if k < 0.2 else 5 if k < 0.45 else 3 if k < 0.8 else 2
        if n == 96 and 4 <= b - s <= 5 and abs(t) < l - 8:
            c = 2
        if t > 0:  # le bras droit descend : il prend moins de lumiere
            c -= 1
        if n >= 64 and l - abs(t) in (range(2, 4) if n == 64 else range(3, 6)):  # une bague avant la boule
            c = max(1, c - 2)
        if abs(t) < m["gemme"][2] + (2 if n < 96 else 4):
            c = max(1, c - 1)
        return ACIER[c]

    return Piece(n).peindre(ton).contour()


def poignee(n, m):
    a, b, w = m["poignee"]
    pas = {32: 4, 64: 6, 96: 8}[n]

    def ton(s, t, x, y):
        if not (a <= s <= b and abs(t) <= w):
            return None
        if n >= 64 and s <= m["virole"]:  # la virole, contre le pommeau
            return ACIER[5 if t < -w * 0.3 else 3 if t < w * 0.4 else 1]
        k = (s + t) % pas  # la laniere, enroulee en biais
        c = 3 if t < -w * 0.4 else 2 if t < w * 0.5 else 1
        if k < 2:
            c = 0 if n > 32 else max(0, c - 2)
        elif n == 96 and k in (2, 3):  # un fil d'acier suit la laniere
            return ACIER[4 if t < -w * 0.4 else 3 if t < w * 0.5 else 1]
        return CUIR[c]

    return Piece(n).peindre(ton).contour()


def pommeau(n, m):
    cs, r, r2 = m["pommeau"]

    def ton(s, t, x, y):
        dx, dy = x - cs / 2, y - cs / 2
        d = math.hypot(dx, dy)
        if d <= r2:
            return boule(dx, dy, r2, ROUGE[1:]) if n > 32 else ROUGE[3 if dx < dy else 2]
        if n > 32 and d <= r2 + 1.1:
            return ACIER[0] if dx - dy < 0 else ACIER[1]
        return boule(dx, dy, r, ACIER[1:])

    return Piece(n).peindre(ton).contour()


def gemme(n, m):
    cs, ls, lt = m["gemme"]

    def ton(s, t, x, y):
        ds = s - cs
        d = abs(ds) / ls + abs(t) / lt
        dx, dy = abs(x - cs / 2), abs(y - cs / 2)
        if (max(dx, dy) > 5 or dx + dy > 8) if n == 96 else (d > 1 or abs(ds) > ls * 0.82):  # au 96, les coins abattus
            return None
        if n == 32:
            return ROUGE[4] if t < 0 and ds > 0 and d < 0.75 else ROUGE[3] if t <= 0 else ROUGE[2] if ds > 0 else ROUGE[1]
        if d < 0.5:  # la table, plate, avec son eclat
            return ROUGE[4] if t < 0 and ds > ls * 0.12 else ROUGE[3] if t <= ds * 0.3 else ROUGE[2]
        return (ROUGE[3] if ds > 0 else ROUGE[2]) if t < 0 else (ROUGE[2] if ds > 0 else ROUGE[0])

    return Piece(n).peindre(ton).contour()


def calques(n):
    """[(nom, image)] du bas vers le haut."""
    if n == 8:
        p = POSES[8]
        return [(nom, grille(p[nom], p["pal"])) for nom in CALQUES]
    if n == 16:
        return [("Épée", grille(EPEE16, PAL16))]
    f = {"Poignée": poignee, "Pommeau": pommeau, "Lame": lame, "Garde": garde, "Gemme": gemme}
    return [(nom, f[nom](n, MESURES[n])) for nom in CALQUES]


def grille(lignes, pal):
    im = Image.new("RGBA", (len(lignes[0]), len(lignes)), (0, 0, 0, 0))
    for y, l in enumerate(lignes):
        assert len(l) == im.width, (y, len(l))
        for x, c in enumerate(l):
            if c != ".":
                im.putpixel((x, y), pal[c] + (255,))
    return im


def epee(n):
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    for _, c in calques(n):
        im.alpha_composite(c)
    return im


# --- les fichiers : PNG, .aseprite et planche ----------------------------------------------

def aseprites(nom_fichier="epee"):
    """Un .aseprite par taille, une piece par calque, relu dans Aseprite et compare au PNG."""
    from aseprite_io import build, work, write_manifest

    entrees = []
    for n in TAILLES:
        e = dict(out=os.path.join(HERE, f"{nom_fichier}_{n}.aseprite"), ref=work("epee", f"{n}_ref.png"), w=n, h=n, layers=[])
        epee(n).save(e["ref"])
        teintes = set()
        for i, (nom, im) in enumerate(calques(n)):
            png = work("epee", f"{n}_{i}.png")
            im.save(png)
            teintes |= {c[1][:3] for c in im.getcolors(99999) if c[1][3]}
            e["layers"].append(dict(name=nom, png=png))
        e["palette"] = [list(c) for c in sorted(teintes)]
        entrees.append(e)
    build(write_manifest("epee", entrees))


def planche(titre="L'épée du Paladin en cinq résolutions", legendes=None):
    from PIL import ImageDraw
    from styles import font

    noms = ("Commune", "Peu commune", "Rare", "Épique", "Légendaire")
    legendes = legendes or [f"{nom} · {n} × {n}" for nom, n in zip(noms, TAILLES)]
    im = Image.new("RGB", (2180, 900), (24, 24, 30))
    d = ImageDraw.Draw(im)
    d.text((40, 30), titre, font=font("segoeuib.ttf", 36), fill=(255, 255, 255))
    for i, n in enumerate(TAILLES):
        x = 40 + i * 424
        d.rectangle((x, 100, x + 403, 503), fill=(58, 62, 78))
        g = epee(n).resize((384, 384), Image.NEAREST)
        im.paste(g, (x + 10, 110), g)
        d.text((x + 202, 530), legendes[i], font=font("segoeuib.ttf", 24), fill=(255, 204, 80), anchor="mm")
    d.text((40, 590), "À la taille de la carte en jeu, en 1080p (levée, puis au repos)", font=font("segoeui.ttf", 24), fill=(200, 200, 212))
    for i, n in enumerate(TAILLES):
        x = 40 + i * 424
        for dx, h in ((60, 114), (230, 91)):
            d.rectangle((x + dx - 10, 640, x + dx + h + 10, 640 + h + 20), fill=(58, 62, 78))
            g = epee(n).resize((n * 12, n * 12), Image.NEAREST).resize((h, h), Image.LANCZOS)
            im.paste(g, (x + dx, 650), g)
    d.text((40, 826), "Les cinq images ont un fond transparent.", font=font("segoeui.ttf", 22), fill=(150, 150, 164))
    return im


if __name__ == "__main__":
    for n in TAILLES:
        im = epee(n)
        im.save(os.path.join(HERE, f"epee_{n}.png"))
        print(n, im.getchannel("A").getbbox(), len([c for c in im.getcolors(99999) if c[1][3]]), "couleurs")
    planche().save(os.path.join(HERE, "planche.png"))
    aseprites()
