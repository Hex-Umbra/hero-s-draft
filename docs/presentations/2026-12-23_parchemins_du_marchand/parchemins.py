"""Les maquettes des parchemins du Marchand d'ames : trois aspects, trois moments du combat, en 1080p.

    python ../../docs/presentations/2026-12-23_parchemins_du_marchand/parchemins.py     (depuis art_src/tools)

Ecrit img/<aspect>_<moment>.webp et .work/parchemins_<aspect>_<moment>.png. Le heros, les barres et la lumiere
fantome viennent des maquettes de la balance du Juge ; les traits de l'interface sont simplifies. Les parchemins se
dessinent au quadruple, puis se reduisent a un pixel d'ecran par pixel, le grain des sprites. Les valeurs sont celles
de M79 a l'acte 4. C'est une maquette, pas le jeu.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.getcwd(), os.path.join(ICI, "..", "2026-12-23_balance_du_juge"), os.path.join(ICI, "..", "2026-12-18_icones_et_cadres")]
import decor_controle as dc
import decor_gabarit as dg
import maquettes as jeu
import planches
from creature_arc import feet
from creature_grille import MARGE

K = 4
NOIR = (20, 14, 18)
PAPIER = [(92, 62, 40), (150, 112, 70), (196, 160, 106), (226, 198, 144), (244, 226, 182)]
SOMBRE = [(52, 38, 46), (92, 72, 78), (130, 108, 106), (164, 142, 130), (194, 174, 156)]
CIRE = {"moi": [(92, 14, 20), (170, 30, 34), (232, 92, 80)], "lui": [(40, 14, 66), (96, 40, 150), (176, 116, 232)]}
ENCRE = {"force": (196, 84, 16), "mana": (16, 116, 156), "sang": (164, 20, 36)}
GAIN = {"moi": {"force": "+5", "mana": "+1", "sang": "+16"}, "lui": {"force": "+2", "mana": "+1 coup", "sang": "+21"}}
LONG = {"moi": {"force": "+5 Puissance", "mana": "+1 mana par tour", "sang": "+16 PV"},
        "lui": {"force": "+2 Puissance", "mana": "un coup de plus", "sang": "+21 PV"}}
DETTE = 7
# les Contrats dans l'ordre de M78 : force, mana, sang, force, mana, sang
SUITE = [("force", "moi"), ("mana", "lui"), ("sang", "moi"), ("force", "moi"), ("mana", "moi"), ("sang", "lui")]
MOMENTS = [("debut", 1, 354), ("milieu", 3, 226), ("fin", 6, 150)]
ASPECTS = ("papier", "fantome", "rouleau")


class Dessin:
    """Un petit dessin au quadruple, rendu en pixels francs sur sa palette."""

    def __init__(self, w, h):
        self.w, self.h = w, h
        self.im = Image.new("RGBA", (w * K, h * K), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)
        self.pal = {NOIR}

    def forme(self, pts, c):
        self.pal.add(c)
        self.d.polygon([(x * K, y * K) for x, y in pts], fill=c)

    def boite(self, x0, y0, x1, y1, c):
        self.forme([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c)

    def rond(self, x, y, r, c, q=None):
        q = q or r
        self.pal.add(c)
        self.d.ellipse(((x - r) * K, (y - q) * K, (x + r) * K, (y + q) * K), fill=c)

    def rendu(self):
        src = self.im.resize((self.w, self.h), Image.BOX).load()
        out = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        px = out.load()
        for y in range(self.h):
            for x in range(self.w):
                v = src[x, y]
                if v[3] >= 120:
                    px[x, y] = min(self.pal, key=lambda p: math.dist(p, v[:3])) + (255,)
        return out


def symbole(g, sorte, x, y, r):
    """Le bras de la Puissance (l'icone validee le 18/12), le losange du mana, la goutte du sang."""
    if sorte == "force":
        ic, e = planches.icone("status:might"), max(1, round(r / 6))
        for i in range(12):
            for j in range(12):
                v = ic.getpixel((i, j))
                if v[3]:
                    g.boite(x + (i - 6) * e, y + (j - 6) * e, x + (i - 5) * e, y + (j - 5) * e, v[:3])
        return
    if sorte == "mana":
        pts = [(-.5, -.8), (.5, -.8), (.95, -.25), (0, .95), (-.95, -.25)]
    else:
        pts = [(0, -1)] + [(.68 * math.cos(a), .32 + .66 * math.sin(a)) for a in (math.pi * k / 16 for k in range(-3, 20))]
    g.forme([(x + u * r * 1.0, y + v * r) for u, v in pts], ENCRE[sorte])
    if sorte == "mana":
        g.forme([(x - .5 * r, y - .8 * r), (x + .1 * r, y - .8 * r), (x - .35 * r, y - .25 * r), (x - .9 * r, y - .25 * r)], (90, 186, 214))
    elif sorte == "sang":
        g.rond(x - .26 * r, y + .4 * r, .16 * r, (236, 120, 110))


def sceau(g, qui, x, y, r):
    c = CIRE[qui]
    for k in range(9):
        a = 2 * math.pi * k / 9
        g.rond(x + r * .82 * math.cos(a), y + r * .82 * math.sin(a), r * .36, NOIR)
    for k in range(9):
        a = 2 * math.pi * k / 9
        g.rond(x + r * .76 * math.cos(a), y + r * .76 * math.sin(a), r * .28, c[1])
    g.rond(x, y, r * .86, c[1])
    g.rond(x, y, r * .58, c[0])
    g.rond(x - r * .1, y - r * .1, r * .4, c[1])
    g.rond(x - r * .5, y - r * .5, r * .16, c[2])


def feuille(g, x, y, l, h, p):
    """Une feuille, un rouleau en haut, le bas dechire."""
    n = 9
    bas = [(x + l * k / n, y + h + (0, 5, 1, 6, 2, 4, 0, 6, 2, 4)[k]) for k in range(n + 1)]
    g.forme([(x - 2, y), (x + l + 2, y)] + [(u + (2 if u > x + l / 2 else -2), v + 2.5) for u, v in reversed(bas)], NOIR)
    g.forme([(x, y), (x + l, y)] + bas[::-1], p[3])
    g.boite(x, y, x + 4, y + h, p[4])
    g.boite(x + l - 5, y, x + l, y + h + 1, p[2])
    for u, v in ((.2, .3), (.72, .22), (.3, .8), (.82, .62)):
        g.rond(x + l * u, y + h * v, 3, p[2], 2)
    g.boite(x - 7, y - 8, x + l + 7, y + 7, NOIR)
    g.boite(x - 5, y - 6, x + l + 5, y + 5, p[2])
    g.boite(x - 5, y - 5, x + l + 5, y - 2, p[4])
    g.boite(x - 5, y + 2, x + l + 5, y + 5, p[1])
    for u in (x - 5, x + l + 5):
        g.rond(u, y - .5, 5.5, NOIR, 7.5)
        g.rond(u, y - .5, 3.5, p[1], 5.5)
        g.rond(u, y - .5, 1.6, p[0], 2.6)


def lignes(g, x, y, l, n, c):
    for k in range(n):
        u = x
        while u < x + l * (1 if k < n - 1 else .6):
            m = 5 + (k * 5 + round(u) * 3) % 9
            g.boite(u, y + 6 * k, min(u + m, x + l), y + 6 * k + 1.6, c)
            u += m + 3


def carte(sorte, qui, n):
    """Un parchemin par sorte de Contrat ; une feuille de plus derriere pour chaque retour."""
    g = Dessin(116, 164)
    p = PAPIER if qui == "moi" else SOMBRE
    for k in range(min(n, 3) - 1, 0, -1):
        feuille(g, 13 + 7 * k, 18 - 5 * k, 80, 112, p)
    feuille(g, 13, 18, 80, 112, p)
    symbole(g, sorte, 53, 48, 17)
    lignes(g, 23, 99, 58, 3, p[1])
    sceau(g, qui, 53, 134, 13)
    return g.rendu()


def groupe(contrats, qui):
    sortes = []
    for s, q in contrats:
        if q == qui and s not in sortes:
            sortes.append(s)
    return [(s, sum(1 for c in contrats if c == (s, qui))) for s in sortes]


def mot(d, xy, s, t, c, bord=(10, 8, 12), e=3, ancre="mm"):
    d.text(xy, s, font=dc.font(t), fill=c + (255,), anchor=ancre, stroke_width=e, stroke_fill=bord + (255,))


def parchemins(c, contrats, fantome):
    calque = Image.new("RGBA", c.size, (0, 0, 0, 0))
    textes = []
    for qui, sens, depart in (("moi", -1, 762), ("lui", 1, 1158)):
        lot = groupe(contrats, qui)
        for k, (sorte, n) in enumerate(lot):
            x, y = depart + sens * k * 112, 128 + (0, 14, 0)[k]
            calque.alpha_composite(carte(sorte, qui, n), (x - 53, y))
            encre = (48, 12, 84) if fantome else (50, 24, 18)
            textes.append(((x, y + 82), GAIN[qui][sorte], 17 if len(GAIN[qui][sorte]) > 3 else 25, encre))
            if n > 1:
                textes.append(((x + 40, y + 30), f"×{n}", 24, None))
        if lot:
            milieu = depart + sens * 56 * (len(lot) - 1)
            nombre = sum(n for _, n in lot)
            if qui == "moi":
                textes.append(((milieu, 316), f"−{DETTE * nombre} PV par tour", 24, "dette"))
            else:
                textes.append(((milieu, 316), "Signé par lui" if nombre == 1 else "Signés par lui", 20, "lui"))
    c.alpha_composite(jeu.spectre(calque) if fantome else calque)
    d = ImageDraw.Draw(c)
    for xy, s, t, coul in textes:
        if coul is None:
            mot(d, xy, s, t, (255, 255, 255))
        elif isinstance(coul, str):
            mot(d, xy, s, t, (255, 122, 108) if coul == "dette" else (206, 176, 240))
        else:
            d.text(xy, s, font=dc.font(t), fill=coul + (255,), anchor="mm")


def rouleaux(c, contrats):
    d = ImageDraw.Draw(c)
    for qui, x in (("moi", 604), ("lui", 1120)):
        lot = groupe(contrats, qui)
        if not lot:
            continue
        p = PAPIER if qui == "moi" else SOMBRE
        l, pas = 196, 50
        h = 46 + pas * len(lot) + (62 if qui == "moi" else 40)
        g = Dessin(l + 40, h + 40)
        feuille(g, 18, 18, l, h, p)
        for k, (s, _) in enumerate(lot):
            symbole(g, s, 40, 78 + pas * k, 13)
            g.boite(30, 103 + pas * k, l + 6, 104.4 + pas * k, p[2])
        sceau(g, qui, l - 2, h + 12, 14)
        c.alpha_composite(g.rendu(), (x, 116))
        encre = (50, 24, 18)

        def t(u, v, s, taille, coul=encre, ancre="lm"):
            d.text((x + u, 116 + v), s, font=dc.font(taille), fill=coul + (255,), anchor=ancre)
        t(18 + l / 2, 42, "Signés par toi" if qui == "moi" else "Signés par lui", 18, encre, "mm")
        for k, (s, n) in enumerate(lot):
            t(60, 70 + pas * k, {"force": "Force", "mana": "Mana", "sang": "Sang"}[s] + (f"  ×{n}" if n > 1 else ""), 18)
            t(60, 90 + pas * k, LONG[qui][s], 15)
        if qui == "moi":
            t(30, h - 6, f"−{DETTE * sum(n for _, n in lot)} PV par tour", 18, (156, 14, 20))


def interface(c, pv, bords, main=True):
    d = ImageDraw.Draw(c)
    jeu.barre(d, 660, 28, 600, 28, pv / 354, f"{pv} / 354")
    jeu.texte(d, (960, 14), "Le Marchand d’âmes", 20, (255, 236, 179))
    d.rounded_rectangle((1274, 25, 1364, 58), 10, fill=(13, 10, 20, 240), outline=(255, 177, 77, 255), width=2)
    d.text((1297, 41), "⚔", font=dc.font(24, "seguisym.ttf"), fill=(255, 177, 77, 255), anchor="mm")
    jeu.texte(d, (1331, 41), "9", 22, (255, 177, 77))
    jeu.barre(d, 850, 572, 220, 24, .8, "86 / 108")
    for x in (bords[0] - 110, bords[1] + 110):
        d.ellipse((x - 40, 780, x + 40, 860), fill=(24, 20, 30, 255), outline=(217, 164, 65, 255), width=3)
    for x, r, t, col in ((465, 70, "3/3", (38, 92, 190)), (1455, 60, "Fin", (120, 40, 34))):
        d.ellipse((x - r, 1000 - r, x + r, 1000 + r), fill=col + (255,), outline=(217, 190, 130, 255), width=4)
        jeu.texte(d, (x, 1000), t, 30)
    for i, n in enumerate(("concentration", "frappe", "pacte", "sang", "eclat") if main else ()):
        im = Image.open(os.path.join(jeu.CARTES, n + ".webp")).convert("RGBA").resize((133, 202), Image.LANCZOS)
        a, r = (i - 2) * .08, 1.5 * 1080 * .8
        im = im.rotate(-math.degrees(a), resample=Image.BICUBIC, expand=True)
        y = round(1080 + r - r * math.cos(a) - im.height / 2)
        c.alpha_composite(im.crop((0, 0, im.width, min(im.height, 1080 - y))), (round(960 + r * math.sin(a) - im.width / 2), y))


def fond():
    c = dg.load(os.path.join(jeu.ART, "decors", "hell", "arene", "hell_arene_soleil_noir.png")).convert("RGBA")
    m = dc.flat(os.path.join(jeu.ART, "sprites", "marchand_ames", "boss", "marchand_ames.aseprite"), "maquette_marchand")
    x, y = feet(2)
    c.alpha_composite(m, (x - m.width // 2, y - (m.height - MARGE - 1)))
    return c


def main():
    f = fond()
    os.makedirs(os.path.join(ICI, "img"), exist_ok=True)
    for aspect in ASPECTS:
        for nom, n, pv in MOMENTS:
            c = f.copy()
            if aspect == "rouleau":
                rouleaux(c, SUITE[:n])
            else:
                parchemins(c, SUITE[:n], aspect == "fantome")
            interface(c, pv, jeu.heros(c, "paladin"))
            c = c.convert("RGB")
            c.save(f".work/parchemins_{aspect}_{nom}.png")
            c.save(os.path.join(ICI, "img", f"{aspect}_{nom}.webp"), quality=90, method=6)
    w, h, g = 960, 490, 12
    b = Image.new("RGB", (3 * w + 4 * g, 3 * (h + 44) + g), (22, 15, 17))
    d = ImageDraw.Draw(b)
    for j, (a, t) in enumerate(zip(ASPECTS, ("A. Parchemins près de lui", "B. Parchemins fantômes", "C. Un rouleau chacun"))):
        for i, ((nom, _, _), m) in enumerate(zip(MOMENTS, ("1 Contrat", "3 Contrats", "6 Contrats"))):
            x, y = g + i * (w + g), j * (h + 44)
            b.paste(Image.open(f".work/parchemins_{a}_{nom}.png").crop((480, 0, 480 + w, h)), (x, y + 44))
            d.text((x + 4, y + 22), f"{t} — {m}", font=dc.font(28), fill=(241, 230, 220), anchor="lm")
    b.save(".work/parchemins_planche.png")
    print("9 maquettes")


if __name__ == "__main__":
    main()
