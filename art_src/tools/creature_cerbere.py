"""Le Cerbere, dessine par le code : un seul volume, de face, dont les tetes et leurs cous se retirent.

    python creature_cerbere.py <sortie.png> [--sans hurleuse veilleuse mordeuse] [--facteur 0.5] [--esquisse]

--sans retire des tetes : le cou s'arrete alors sur sa coupe lumineuse, deja modelee dessous. --esquisse pose la bete
en grand sur le fond uni du generateur, en 1408 x 1216 : l'image de depart d'une repeinte par ComfyUI. Le rendu est
celui de creature_code.py ; une unite vaut un pixel du sprite.
"""
import argparse
import math
import os

from PIL import Image

import creature_code
from creature_code import Creature, Masse, bruit, bruit2, cap, ell, ramp, rendre

NOMS = ("hurleuse", "veilleuse", "mordeuse")
RECUL = 75          # toute la bete reculee : le rayon part de z = 190

# la roche : huit tons de bleu nuit violace, puis trois de lumiere
PIERRE = ramp("0b0a18 16142c 232044 322e5e 443f7a 5a5596 7772b4 9d99d0 1f8f9e 4fe0e6 c8fffb")
LAVANDE = ramp("201a30 352e48 54496c 756a8e 978cae b8afca d6d0e2")
ROCHE = PIERRE + LAVANDE
CYAN = ramp("0c3a52 14788c 2cb8c8 6cf0ee d8fffc")
IVOIRE = ramp("2a2024 6b5a4c a99272 dccaa0 f8f0d2")
ROUGE = ramp("1c0a14 4a1424 7c2434 a83c46")
PRUNE = ramp("200c1c 55203c 8c3858 bc6078")
NEZ = ramp("06060e 14142a 2c2c4c 6c6c94")


def plaque(x, y, z, t):
    """(distance au bord, hasard de la plaque, position dans la plaque) : un pavage de Voronoi, de maille t."""
    x, y, z = x / t, y / t, z / t
    i, j, k = math.floor(x), math.floor(y), math.floor(z)
    a = b = 9.0
    pa = None
    for u in (i - 1, i, i + 1):
        for v in (j - 1, j, j + 1):
            for w in (k - 1, k, k + 1):
                q = u * 73856093 ^ v * 19349663 ^ w * 83492791
                q = (q * 2654435761) & 0xffffffff
                c = (u + .1 + .8 * (q & 1023) / 1023, v + .1 + .8 * (q >> 10 & 1023) / 1023, w + .1 + .8 * (q >> 20 & 1023) / 1023)
                d = math.dist((x, y, z), c)
                if d < a:
                    a, b, pa = d, a, (c, (q >> 7 & 255) / 255)
                elif d < b:
                    b = d
    c, h = pa
    return (b - a) * t, h, (x - c[0], y - c[1], z - c[2])


def peau(taille, seuil, clair=None, ton=1.0):
    """La roche en plaques ; clair(x, y, z, ns) dit ou elle laisse place a la peau lisse. Une seule rampe pour les deux."""
    n = len(ROCHE) - 1

    def f(v, x, y, z, ns, l):
        xb, yb = x + 5 * (bruit(x * .05, y * .05, z * .05) - .5), y + 5 * (bruit(x * .05 + 9, y * .05, z * .05) - .5)
        if clair:
            c = clair(x, y, z + RECUL, ns) + .22 * (bruit(x * .07, y * .07, z * .07) - .5)
            if c > 0:
                v = v * 1.12 + .10 * (bruit2(x * .05, y * .02, z * .05) - .5)
                if abs((y + .12 * abs(x) + 12 * bruit(x * .02, y * .03, z * .03)) % 19 - 9) < .8 and bruit(x * .05, y * .05, 3) > .40:
                    v -= .15                                 # les plis de la gorge
                return (11 + (0 if c < .035 else max(0, min(6, v * 6.6)))) / n
        bord, h, (u, w, _) = plaque(xb, yb, z, taille)
        feu = bruit2(x * .014 + 4, y * .014, z * .014)
        if bord < 1.9:
            if feu > seuil and bord < 1.25 and v > .06:
                return (10 if feu > seuil + .12 and bord < .6 else 9 if bord < .9 else 8) / n
            return 0
        v = v * .84 * ton + .10 * (h - .5) + .16 * (w * .8 - u * .5)    # chaque plaque a son ton et son arete eclairee
        if bord < 4.5:
            v += .07 if w * .8 - u * .5 > .1 else -.06
        return max(0, min(7, v * 7.4)) / n
    return f


def poitrail(x, y, z, ns):
    return (1 - math.hypot(x / (30 + .30 * max(0, min(110, y - 120))), (y - 208) / 98)) * .8 if ns[2] > 0 else -1


def gorge(x, y, z, ns):
    return -.62 * ns[1] + .72 * ns[2] - .62


def lumiere(v, x, y, z, ns, l):
    return .42 + .5 * max(0, ns[2]) ** 1.5 + .25 * (bruit2(x * .08, y * .08, z * .08) - .5)


def repere(origine, lacet, tangage, roulis, k, long=1.0):
    """Le repere d'une tete : s vers la gauche de l'ecran a droite, u vers le haut du crane, f vers le bout du museau."""
    cl, sl, ct, st, cr, sr = (g(a) for a in (lacet, tangage, roulis) for g in (math.cos, math.sin))

    def p(s, u, f):
        f = f if f < 40 else 40 + (f - 40) * long
        s, u = s * cr - u * sr, s * sr + u * cr
        u, f = u * ct + f * st, f * ct - u * st
        s, f = s * cl + f * sl, f * cl - s * sl
        return (origine[0] + k * s, origine[1] + k * u, origine[2] + k * f)
    return p


def tete(origine, lacet, tangage, roulis, k, bee, langue=False, oreille=0.0, long=1.0):
    """Une tete, faite de capsules pour tourner en bloc. bee : l'ouverture de la gueule ; oreille : couchee en arriere."""
    p = repere(origine, lacet, tangage, roulis, k, long)
    cb, sb = math.cos(bee), math.sin(bee)

    def j(s, u, f, part=1.0):
        """Un point de la machoire, qui tourne autour de sa charniere."""
        c, q = (cb, sb) if part == 1 else (math.cos(bee * part), math.sin(bee * part))
        u, f = u + 20, f - 14
        return p(s, u * c - f * q - 20, f * c + u * q + 14)

    def c(a, b, ra, rb=None):
        return cap(a, b, ra * k, (ra if rb is None else rb) * k)
    C = (-1, 1)
    bout_ = 104 + 10 / long                                  # la truffe, au ras du museau
    crane = [c(p(0, 2, -18), p(0, 6, 16), 42, 35), c(p(0, 8, 30), p(0, -2, 104), 23, 16)]
    crane += [c(p(e * 31, 34, 32), p(e * 6, 20, 54), 10, 8) for e in C] + [c(p(e * 27, -10, 6), p(e * 17, -10, 46), 23, 17) for e in C]
    crane += [c(p(e * 10, -7, 50), p(e * 10, -9, 104), 17, 14) for e in C]
    ore, dedans = [], []
    for e in C:
        bout = p(e * (42 + 10 * oreille), 100 - 48 * oreille, -14 - 58 * oreille)
        ore += [c(p(e * 22, 32, -4), bout, 11, 1.5), c(p(e * 38, 22, -4), bout, 12, 1.5)]
        dedans.append(c(p(e * 31, 36, 7), p(e * (40 + 8 * oreille), 84 - 36 * oreille, -4 - 46 * oreille), 9.5, 1.2))
    mach = [c(j(e * 20, -30, 12), j(e * 10, -30, 92), 14, 10) for e in C] + [c(j(-6, -31, 95), j(6, -31, 95), 10.5)]
    yeux = [c(p(e * 25, 13, 47), p(e * 15, 5, 57), 8.2, 5.8) for e in C]
    crocs = [c(p(e * 14, -18, 104), p(e * 15, -43 if bee > .2 else -35, 107), 5.2, .8) for e in C]
    bas = [c(j(e * 11, -26, 96), j(e * 13, -3 if bee > .2 else -8, 101), 4.6, .7) for e in C] if bee > .2 else []
    if bee > .2:
        for n, f in enumerate((34, 49, 64, 79, 91)):
            crocs += [c(p(e * 20, -18, f), p(e * 20, -31 - 3 * (n % 2), f + 1), 4.4, .7) for e in C]
            bas += [c(j(e * 15, -25, f - 4), j(e * 16, -13 + 2 * (n % 2), f - 3), 4, .7) for e in C]
        crocs += [c(p(s, -20, 113), p(s, -28, 114), 3, .7) for s in (-5, 5)]
        bas += [c(j(s, -25, 103), j(s, -16, 104), 2.8, .7) for s in (-5, 5)]
    M = [Masse("roche_t", crane + ore, 7 * k), Masse("roche_t", mach, 6 * k), Masse("rouge", dedans, 1), Masse("oeil", yeux, 1),
         Masse("ivoire", crocs + bas, .5), Masse("nez", [c(p(-7, 5, bout_), p(7, 5, bout_), 8), c(p(0, 0, bout_), p(0, -8, bout_), 4.5, 2.5)], 4 * k)]
    if bee > .2:
        M.append(Masse("cyan", [c(j(0, -20, 14, .5), j(0, -20, 46, .5), 21, 15), c(p(0, -16, 30), p(0, -17, 96), 13, 8), c(j(0, -24, 30), j(0, -25, 86), 12, 8)], 5 * k))
    if langue:
        a, b = j(0, -14, 50), j(4, -11, 104)
        d = (b[0] + 10 * math.sin(lacet), b[1] - 26, b[2] + 8 * math.cos(lacet))
        M.append(Masse("prune", [cap(a, b, 9 * k, 8.5 * k), cap(b, d, 8.5 * k, 7 * k), cap(d, (d[0] - 3, d[1] - 24, d[2] - 3), 7 * k, 3 * k)], 5))
    return M


def segment(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


# le cou : sa base dans le poitrail, sa coupe, la nuque ; ses rayons
COUS = {"hurleuse": ((-60, 232, 24), (-116, 292, 34), (-150, 330, 38), 56, 44),
        "veilleuse": ((2, 250, 4), (6, 318, 16), (8, 366, 16), 58, 43),
        "mordeuse": ((66, 214, 44), (128, 230, 66), (166, 234, 80), 58, 46)}
TETES = {"hurleuse": dict(origine=(-150, 348, 46), lacet=-1.05, tangage=.62, roulis=.05, k=1.0, bee=.80, langue=True, oreille=.70),
         "veilleuse": dict(origine=(8, 380, 30), lacet=0, tangage=-.30, roulis=0, k=1.10, bee=0, long=.86),
         "mordeuse": dict(origine=(172, 238, 92), lacet=.72, tangage=-.04, roulis=-.04, k=1.14, bee=.74, langue=True, oreille=.30)}


def cou(nom, tetee):
    """(les masses du moignon, les masses du haut du cou) : la coupe suit un bord dechire."""
    a, m, b, ra, rb = COUS[nom]
    ax = [m[i] - a[i] for i in range(3)]
    l = math.hypot(*ax)
    ax = [q / l for q in ax]
    rm = (ra + rb) / 2

    def au(x, y, z):
        return (x - m[0]) * ax[0] + (y - m[1]) * ax[1] + (z + RECUL - m[2]) * ax[2]
    loin = segment(a, m, 1.25)
    bas = [Masse("roche_c", [cap(a, loin, ra, rm)], 4, coupe=lambda x, y, z: au(x, y, z) + 9 * (bruit(x * .09, y * .09, z * .09) - .5)),
           Masse("cyan", [cap(a, loin, rm * .8, rm * .86)], 2, coupe=lambda x, y, z: au(x, y, z) - 2 + 5 * (bruit(x * .16, y * .16, z * .16) - .5)),
           Masse("ivoire", [cap(a, tuple(m[i] + ax[i] * 7 for i in range(3)), 11, 11)], 2, coupe=lambda x, y, z: au(x, y, z) - 9)]
    if not tetee:
        return bas, []
    d = segment(a, m, .86)
    return bas, [Masse("roche_c", [cap(d, m, rm + 3, rm + 1), cap(m, b, rm + 1, rb)], 6)]


def patte(x, z, e, k=1.0):
    """Une patte avant : l'epaule, le coude, le poignet, quatre doigts et leurs griffes. e : le cote."""
    f = [cap((x * .84, 226, z * .3), (x * 1.10, 142, z * .5 - 12), 56, 40 * k), ell((x * 1.02, 196, z * .4 + 14), (44, 46, 40)),
         cap((x * 1.10, 142, z * .5 - 12), (x * 1.03, 56, z), 36 * k, 23 * k), cap((x * 1.03, 56, z), (x * 1.02, 30, z + 12), 25 * k, 27 * k)]
    g = []
    for n, dx in enumerate((-33, -11, 11, 33)):
        av = 40 - abs(dx) * .42
        q = (x * 1.02 + dx * .8 * k, 26, z + 12)
        r = (q[0] + dx * .30, 17, z + 12 + av * k)
        f += [cap(q, r, 14 * k, 13 * k), ell(r, (12.5 * k, 14 * k, 13 * k))]
        g.append(cap((r[0], 17, r[2] + 9), (r[0] + dx * .10, 0, r[2] + 34 * k), 6.6 * k, .8))
    return [Masse("roche", f, 8), Masse("ivoire", g, .5)]


def cerbere(sans=()):
    torse = [cap((0, 218, 8), (0, 214, -70), 84, 74), ell((-78, 226, 2), (62, 66, 58)), ell((78, 218, 6), (62, 64, 58)), ell((0, 258, -18), (92, 44, 60))]
    torse += [ell((-44, 208, 46), (54, 56, 46)), ell((44, 204, 44), (54, 56, 46)), cap((0, 200, 52), (0, 146, 40), 46, 22)]
    M = [Masse("roche_p", torse, 24)]
    M += patte(-122, 84, -1, 1.14) + patte(126, 22, 1, 1.04)
    for e in (-1, 1):                                        # l'arriere-train, derriere
        M += [Masse("roche_f", [cap((e * 96, 176, -78), (e * 168, 112, -60), 58, 38), cap((e * 168, 112, -60), (e * 178, 54, -88), 30, 21), cap((e * 178, 54, -88), (e * 182, 18, -76), 21, 20)]
                    + [cap((e * 184 + d, 16, -72), (e * 184 + d * 1.2, 12, -50), 11, 10) for d in (-17, 0, 17)], 9),
              Masse("ivoire", [cap((e * 184 + d * 1.2, 12, -43), (e * 184 + d * 1.25, 1, -30), 4.4, .7) for d in (-17, 0, 17)], .5)]
    for n in NOMS:
        b, h = cou(n, n not in sans)
        M += b + h
        if n not in sans:
            M += tete(**TETES[n])
    for m in M:                                              # tout recule d'un bloc
        m.f = [f[:3] + (f[3] - RECUL,) + f[4:] for f in m.f]
        m.c = (m.c[0], m.c[1], m.c[2] - RECUL)
    R = {"roche": (ROCHE, peau(34, .53)), "roche_p": (ROCHE, peau(34, .53, poitrail)), "roche_c": (ROCHE, peau(27, .53, gorge)),
         "roche_t": (ROCHE, peau(20, .56, ton=1.06)), "roche_f": (ROCHE, peau(30, .60, ton=.66)), "cyan": (CYAN, lumiere),
         "oeil": (CYAN, lambda v, x, y, z, ns, l: .45 + .5 * max(0, ns[2]) ** 2), "ivoire": (IVOIRE, lambda v, x, y, z, ns, l: v * 1.2 + .12),
         "rouge": (ROUGE, lambda v, x, y, z, ns, l: v * 1.1), "prune": (PRUNE, lambda v, x, y, z, ns, l: v * 1.15 + .08), "nez": (NEZ, lambda v, x, y, z, ns, l: v)}
    return Creature(M, R, tangage=.10, lacet=0, echelle=.93)


# le nom porte les tetes retirees : les processus de rendu reconstruisent la bete par son nom
for n in range(8):
    s = tuple(t for i, t in enumerate(NOMS) if n >> i & 1)
    creature_code.CREATURES["cerbere" + "".join("-" + t for t in s)] = lambda s=s: cerbere(s)


def esquisse(im, sortie, fond=(150, 152, 156), taille=(1408, 1216)):
    im = im.crop(im.getbbox())
    k = min((taille[0] - 90) / im.width, (taille[1] - 90) / im.height)
    im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    t = Image.new("RGBA", taille, fond + (255,))
    t.alpha_composite(im, ((taille[0] - im.width) // 2, taille[1] - 50 - im.height))
    t.convert("RGB").save(sortie)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sortie")
    ap.add_argument("--sans", nargs="*", default=[], choices=NOMS)
    ap.add_argument("--facteur", type=float, default=1)
    ap.add_argument("--esquisse", action="store_true")
    a = ap.parse_args()
    im, _ = rendre("cerbere" + "".join("-" + t for t in NOMS if t in a.sans), a.facteur)
    if a.esquisse:
        esquisse(im, a.sortie)
    else:
        im.save(a.sortie)
        print(os.path.basename(a.sortie), im.getchannel("A").getbbox())
