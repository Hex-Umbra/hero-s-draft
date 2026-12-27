"""Le Premier Heros, boss final du Vide, en esquisse : trois poses, et les fils du Recommencement dans l'arene.

    python creature_premier_heros.py poses <dossier>    <pose>.png, sans ombre, puis <pose>_arene.png, sur le decor du Vide
    python creature_premier_heros.py tailles <dossier> [--pose tire]   la pose a trois tailles, cote a cote : tailles.png

Le dessin reprend les pieces de creature_vide.py ; chaque piece porte en plus sa matiere, donc sa couleur : un homme en
gris et en cuir, rapiece avec un reste de chacun des cinq lieux. Le corps se donne par ses articulations, x depuis le
milieu et y depuis le sol, en pixels d'ecran. Les fils se tracent sur la grille du decor, trois pixels d'ecran.
"""
import argparse
import math
import os
from concurrent.futures import ProcessPoolExecutor

from PIL import Image, ImageDraw

import creature_arc as arc
import decor_gabarit as dg
from creature_grille import MARGE
from creature_vide import BLANC, S, Fig, mele
from decor_matiere import bruit
from decor_vide import BLEU, ORANGE, ROUGE, VERT, VIOLET

ART = arc.ART
DECOR = os.path.join(ART, "decors", "void", "arene", "void_arene_statues.png")
HEROS = os.path.join(ART, "..", "assets", "data", "classes", "paladin", "combat.png")


def rampe(t):
    return [tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) for c in t.split()]


MATIERES = [rampe("14161f 23262f 363a45 505663 727986 9aa1ab"),          # 0, le fer use
            rampe("1b1412 2c1f1a 432f25 5e4433 7b5c44 9c7a5c"),          # 1, le cuir
            rampe("2a1d1c 4a3430 6d5047 8d6d5f ab8b79 c7ab96"),          # 2, la peau
            rampe("2a2c33 42454d 60636b 82858b a5a7aa c6c7c6"),          # 3, les cheveux gris
            *([mele(c, (44, 42, 46), .42) for c in r] for r in (VERT, BLEU, ORANGE, ROUGE, VIOLET))]   # 4 a 8, les cinq lieux, ternis
FER, CUIR, PEAU, CHEVEUX, FORET, CIMETIERE, DONJON, ENFERS, ABYSSES = range(9)
FILS = (VERT, BLEU, ORANGE, ROUGE, VIOLET)

# epaules, coudes, poignets, genoux, chevilles : (droite du personnage, a gauche de l'image), puis (gauche, a droite)
POSES = dict(
    tire=dict(penche=.10, bassin=(4, 160), tete=(-16, -8, .38), coudes=((-88, 300), (78, 206)), mains=((-70, 366), (96, 146)),
              genoux=((-36, 84), (40, 92)), pieds=((-58, 10), (52, 10)), arme=("main", 0, 2.92),
              fils=(("main", 0), ("main", 0), ("epaule", 1), ("coude", 0), ("nuque", 0))),
    suspendu=dict(penche=0, bassin=(0, 172), tete=(0, -16, .10), coudes=((-94, 300), (94, 300)), mains=((-106, 368), (106, 368)),
                  genoux=((-24, 98), (28, 102)), pieds=((-14, 18), (20, 22)), arme=("sol", 0, 0),
                  fils=(("main", 0), ("main", 0), ("main", 1), ("main", 1), ("nuque", 0))),
    debout=dict(penche=0, bassin=(0, 166), tete=(4, -4, -.14), coudes=((-80, 214), (78, 206)), mains=((-62, 156), (92, 146)),
                genoux=((-34, 88), (32, 88)), pieds=((-48, 10), (44, 10)), arme=("main", 0, -1.62),
                fils=(("epaule", 0), ("epaule", 1), ("main", 0), ("main", 1), ("nuque", 0))))


class Corps(Fig):
    """Une figure dont chaque piece garde sa matiere."""

    def __init__(self, w, h):
        super().__init__(w, h)
        self.m = Image.new("L", self.a.size, 0)
        self.q = FER

    def pose(self, m, *a, **k):
        super().pose(m, *a, **k)
        self.m.paste(self.q, (0, 0), m)

    def en(self, q):
        self.q = q
        return self


def rendre(f):
    v, a, o = (i.reduce(S) for i in (f.v, f.a, f.oeil))
    m = f.m.resize(a.size, Image.NEAREST)
    out = Image.new("RGBA", a.size, (0, 0, 0, 0))
    pv, pa, po, pm, px = v.load(), a.load(), o.load(), m.load(), out.load()
    for y in range(a.height):
        for x in range(a.width):
            if pa[x, y] < 128:
                continue
            r = MATIERES[pm[x, y]]
            tons = [mele((7, 8, 14), r[0], .4)] + list(r)
            t = max(0.0, (pv[x, y] / 255 - .22) * 1.45) + .16 * (bruit(x / 6, y / 8, 3) - .5)
            px[x, y] = (BLANC if po[x, y] > 110 else tons[max(0, min(6, int(t * 7)))]) + (255,)
    return out


def droite(a, b, t, e=0):
    """Le point a t de a vers b, decale de e sur le cote."""
    l = math.dist(a, b) or 1
    n = (-(b[1] - a[1]) / l, (b[0] - a[0]) / l)
    return a[0] + (b[0] - a[0]) * t + n[0] * e, a[1] + (b[1] - a[1]) * t + n[1] * e


def membre(f, a, b, la, lb, r=9, base=.42):
    """Un segment droit, large de la au depart et de lb a l'arrivee, aux bouts ronds."""
    n = 10
    P = [droite(a, b, k / n, la + (lb - la) * k / n) for k in range(n + 1)]
    P += [droite(a, b, k / n, -(la + (lb - la) * k / n)) for k in range(n, -1, -1)]
    f.pose(f.poly(P), r, base)


def epee(f, main, angle):
    """Une longue epee brisee et reforgee : la lame part de la main, dans la direction de l'angle."""
    c, s = math.cos(angle), math.sin(angle)

    def q(u, v):
        return main[0] + u * c - v * s, main[1] + u * s + v * c
    f.en(FER).pose(f.poly([q(12, -8), q(12, 8), q(74, 7), q(82, 3), q(128, 5), q(150, 0), q(128, -6), q(78, -6)]), 6, .56)
    f.trait([q(16, 0), q(126, 0)], 1.4, -.5, 1)
    f.en(DONJON).pose(f.poly([q(68, -9), q(68, 9), q(86, 7), q(86, -9)]), 5, .46)          # l'agrafe qui tient les deux moities
    f.en(CUIR).pose(f.poly([q(-26, -4), q(-26, 4), q(10, 4), q(10, -4)]), 4, .44)
    f.en(FER).pose(f.poly([q(6, -26), q(6, 26), q(13, 24), q(13, -24)]), 4, .5)
    f.pose(f.ell(*q(-29, 0), 6, 6), 4, .5)


def corps(nom):
    """Rend l'image, sans ombre, et les points ou s'attachent les fils."""
    P = POSES[nom]
    f = Corps(460, 480)
    bx, by = P["bassin"]
    ca, sa = math.cos(P["penche"]), math.sin(P["penche"])

    def t(x, y):                                     # le repere du buste : x depuis l'axe, y au-dessus du bassin
        return bx + x * ca + y * sa, by + y * ca - x * sa

    def T(L):
        return [t(*p) for p in L]
    ep = (t(-46, 94), t(46, 94))
    # la cape : le linceul du Cimetiere, en lambeaux
    bas = 34
    f.en(CIMETIERE).pose(f.poly([t(-44, 104), t(44, 104), (bx + 60, by - 20), (bx + 74, bas + 12), (bx + 56, bas + 30), (bx + 50, bas - 8),
                                 (bx + 30, bas + 22), (bx + 12, bas + 2), (bx - 8, bas + 26), (bx - 30, bas - 6), (bx - 44, bas + 24),
                                 (bx - 70, bas + 6), (bx - 58, by - 20)]), 20, .34)
    for k in range(-3, 4):
        f.trait([t(k * 11, 96), (bx + k * 17, bas + 30)], 2, -.45, 1)
    # les jambes : le cuir, une greve de fer, l'autre du Donjon
    for i, s in ((0, -1), (1, 1)):
        h, g, c = (bx + s * 18, by - 4), P["genoux"][i], P["pieds"][i]
        membre(f.en(CUIR), h, g, 19, 13, 10, .40)
        membre(f.en(FER if i else DONJON), g, c, 14, 9, 8, .44)
        f.pose(f.ell(*g, 13, 14), 8, .5)
        pend = 16 if nom == "suspendu" else 0        # la pointe du pied tombe quand il ne porte plus
        f.en(CUIR).pose(f.poly([(c[0] - 10, c[1] + 6), (c[0] + 10, c[1] + 6), (c[0] + 12 + s * 5, c[1] - 9 - pend * .5), (c[0] - 12 + s * 5, c[1] - 9 - pend * .5)]), 6, .42)
    # le buste : une cotte de cuir, une plaque de fer rapiecee
    f.en(CUIR).pose(f.poly(T([(-30, 12), (30, 12), (42, -48), (26, -36), (14, -60), (-2, -40), (-18, -62), (-28, -38), (-42, -50)])), 12, .40)
    f.pose(f.poly(T([(-44, 100), (44, 100), (40, 60), (28, 6), (-28, 6), (-40, 60)])), 20, .40)
    f.en(FER).pose(f.poly(T([(-40, 98), (30, 98), (36, 66), (14, 42), (-20, 38), (-38, 62)])), 18, .46)
    f.trait(T([(-4, 96), (-8, 42)]), 1.6, .4, 1)
    f.en(FORET).pose(f.poly(T([(10, 74), (38, 80), (36, 48), (18, 40)])), 7, .46)           # une plaque d'ecorce, cousue
    f.en(CUIR).pose(f.poly(T([(-31, 14), (31, 14), (31, 2), (-31, 2)])), 5, .5)
    f.en(DONJON).pose(f.poly(T([(-9, 17), (9, 17), (9, -1), (-9, -1)])), 4, .52)
    # les bras
    M = P["mains"]
    for i, s in ((1, 1), (0, -1)):
        e, c, m = ep[i], P["coudes"][i], M[i]
        membre(f.en(PEAU if i else CUIR), e, c, 13, 10, 8, .42)
        if P["arme"][0] == "main" and P["arme"][1] == i:
            epee(f, m, P["arme"][2])
        membre(f.en(FER if i == 0 else PEAU), c, m, 11, 7, 7, .44)
        if i:                                        # le bras gauche, pris par un lambeau des Abysses
            for k in range(5):
                a, b = droite(c, m, k * .2, 13), droite(c, m, k * .2 + .16, -13)
                f.en(ABYSSES).pose(f.tube([a, b], 4.4, 4), 4, .5)
        f.en(PEAU).pose(f.ell(*m, 9, 10), 6, .46)
        if P["arme"][0] == "main" and P["arme"][1] == i:
            f.trait([(m[0] - 8, m[1]), (m[0] + 8, m[1] + 1)], 1.3, -.6, 1)
    # les epaulieres : l'ecorce de la Foret a droite, la corne des Enfers a gauche
    for k in range(3):
        f.en(FORET).pose(f.ell(ep[0][0] - 3 - 3 * (2 - k), ep[0][1] - 5 + 8 * k, 27 - 4 * k, 17 - 2 * k, .4), 8, .42 + .04 * k)
    f.en(ENFERS).pose(f.ell(ep[1][0] + 3, ep[1][1] + 2, 25, 20, -.4), 10, .44)
    f.pose(f.tube([(ep[1][0] + 8, ep[1][1] + 10), (ep[1][0] + 34, ep[1][1] + 24), (ep[1][0] + 36, ep[1][1] + 54)], 9, 1), 5, .5)
    # la tete nue : cheveux et barbe trop longs, le regard blanc
    dx, dy, a = P["tete"]
    ox, oy = t(dx, 132 + dy)

    def u(x, y):
        return ox + x * math.cos(a) + y * math.sin(a), oy + y * math.cos(a) - x * math.sin(a)

    def U(L):
        return [u(*p) for p in L]
    membre(f.en(PEAU), t(0, 98), (ox, oy - 8), 11, 10, 6, .32)
    f.en(CHEVEUX).pose(f.poly(U([(-14, 27), (0, 32), (14, 27), (23, 10), (24, -18), (30, -46), (18, -36), (12, -8), (-12, -8), (-18, -40), (-29, -48), (-24, -14), (-22, 10)])), 10, .40)
    f.en(PEAU).pose(f.poly(U([(-15, 16), (15, 16), (16, -2), (9, -18), (-9, -18), (-16, -2)])), 9, .44)
    f.en(CHEVEUX).pose(f.poly(U([(-16, 0), (-7, -7), (7, -7), (16, 0), (15, -22), (7, -38), (3, -58), (-3, -44), (-9, -36), (-15, -22)])), 8, .44)
    f.pose(f.poly(U([(-17, 24), (0, 30), (17, 24), (19, 6), (11, 17), (2, 12), (-5, 18), (-12, 12), (-19, 4)])), 7, .46)
    for k in (-8, 0, 7):
        f.trait([u(k, -10), u(k * .5, -40)], 1.2, -.4, 1)
    for s in (-1, 1):
        f.regard(f.poly(U([(s * 3, 3), (s * 11, 6), (s * 11, 2), (s * 4, 0)])))
    points = dict(main=M, coude=P["coudes"], epaule=((ep[0][0] - 8, ep[0][1] + 12), (ep[1][0] + 4, ep[1][1] + 18)), nuque=(t(4, 104),))
    if P["arme"][0] == "sol":                        # l'epee tombee, plantee a cote de lui
        g = Corps(460, 480)
        epee(g, (-104, 132), -1.52)
        lame = rendre(g)
        im = rendre(f)
        lame.alpha_composite(im)
        im = lame
    else:
        im = rendre(f)
    return im, [points[q][i] for q, i in P["fils"]]


def fils(ecran, ancres, mou):
    """Cinq fils, un par lieu, de la fissure aux ancres ; ils passent devant le corps a leur attache seulement."""
    g = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    for k, (x, y) in enumerate(ancres):
        a, b = (424 + (k % 3) * 3, 14 + 11 * k), (x / 3, y / 3)
        n = 60
        L = [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n + 4 * mou * (i / n) * (1 - i / n)) for i in range(n + 1)]
        d.line([(round(p), round(q) + 1) for p, q in L], fill=(10, 11, 18, 255))
        d.line([(round(p), round(q)) for p, q in L], fill=FILS[k][2] + (255,))
        d.ellipse([round(b[0]) - 2, round(b[1]) - 1, round(b[0]) + 2, round(b[1]) + 2], fill=(10, 11, 18, 255))
        d.point([(round(b[0]), round(b[1])), (round(b[0]) - 1, round(b[1]))], fill=FILS[k][3] + (255,))
    return g.resize(ecran.size, Image.NEAREST)


def invoque(c, nom, place):
    im = arc.png(os.path.join(ART, "..", "assets", "data", "enemies", nom, "sprite.png"))
    fx, fy = arc.feet(place)
    o = Image.new("RGBA", (180, 26), (0, 0, 0, 0))
    ImageDraw.Draw(o).ellipse([20, 5, 160, 21], fill=(10, 11, 18, 120))
    c.alpha_composite(o, (fx - 90, fy - 13))
    c.alpha_composite(im, (fx - im.width // 2, fy - (im.height - MARGE - 1)))


def arene(im, ancres, mou, place=2):
    c = dg.load(DECOR).convert("RGBA")
    fx, fy = arc.feet(place)
    haut = fy - (im.height - MARGE - 1)
    ombre = Image.new("RGBA", (300, 40), (0, 0, 0, 0))
    ImageDraw.Draw(ombre).ellipse([40, 8, 260, 32], fill=(10, 11, 18, 120))
    c.alpha_composite(ombre, (fx - 150, fy - 20))
    ecran = [(fx + x, haut + im.height - MARGE - y) for x, y in ancres]
    f = fils(c, ecran, mou)
    c.alpha_composite(f)
    c.alpha_composite(im, (fx - im.width // 2, haut))
    devant = Image.new("L", c.size, 0)               # l'attache, au premier plan
    for x, y in ecran:
        ImageDraw.Draw(devant).ellipse([x - 16, y - 16, x + 16, y + 16], fill=255)
    c.paste(f, (0, 0), Image.composite(f.getchannel("A"), Image.new("L", c.size, 0), devant))
    invoque(c, "gobelin", 1)                         # deux invoques du tier 1, comme au debut du combat (M115)
    invoque(c, "squelette", 3)
    arc.hero(c, HEROS)
    return c


def tailles(dossier, pose):
    """La meme pose a trois tailles de corps, aux places 1, 2 et 3, sans les fils."""
    im, _ = corps(pose)
    c = dg.load(DECOR).convert("RGBA")
    for place, z in ((1, 1), (2, 1.2), (3, 1.4)):
        g = im.resize((round(im.width * z), round(im.height * z)), Image.LANCZOS if z != 1 else Image.NEAREST)
        fx, fy = arc.feet(place)
        c.alpha_composite(g, (fx - g.width // 2, max(0, fy - (g.height - round(MARGE * z) - 1))),
                          (0, max(0, -(fy - (g.height - round(MARGE * z) - 1)))))
        b = g.getbbox()
        print("place", place, ":", b[3] - b[1], "pixels, le haut a y =", fy - (g.height - round(MARGE * z) - 1) + b[1])
    arc.hero(c, HEROS)
    c.convert("RGB").save(os.path.join(dossier, "tailles.png"))


def _faire(q):
    nom, dossier = q
    im, ancres = corps(nom)
    b = im.getbbox()
    im.crop(b).save(os.path.join(dossier, f"{nom}.png"))
    arene(im, ancres, 34 if nom == "debout" else 4).convert("RGB").save(os.path.join(dossier, f"{nom}_arene.png"))
    return f"{nom} {b[2] - b[0]} x {b[3] - b[1]}"


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("quoi", choices=["poses", "tailles"])
    ap.add_argument("dossier")
    ap.add_argument("--pose", choices=POSES, default="tire")
    a = ap.parse_args()
    os.makedirs(a.dossier, exist_ok=True)
    if a.quoi == "tailles":
        tailles(a.dossier, a.pose)
    else:
        with ProcessPoolExecutor(len(POSES)) as b:
            print(*b.map(_faire, [(n, a.dossier) for n in POSES]), sep="\n")
