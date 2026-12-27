"""Les ailes d'ombre du Premier Heros : cinq langues dechirees, une par lieu, semees d'yeux, dessinees par le code.

    python creature_premier_heros_ailes.py <dossier> [--variante manteau|eventail|brisees] [--boucle]

Le manteau est la forme au repos (choix du proprietaire, 27/12/2026). `--boucle` ecrit son mouvement : les ailes se
balancent, la pointe en retard sur l'attache, et les yeux clignent chacun leur tour.

Chaque aile prolonge la fissure de sa couleur : la Foret et les Enfers en haut, le Cimetiere et les Abysses en bas, le
Donjon au milieu. Elles sont d'encre presque noire ; la couleur ne vit que sur leurs bords et dans leurs yeux. Le dessin
est fait directement a la taille du jeu, sur son propre calque, et le corps se pose devant.
"""
import argparse
import functools
import math
import multiprocessing
import os
import random

from PIL import Image, ImageDraw

import creature_arc as arc
import creature_premier_heros as ph
import decor_controle as dc
import decor_gabarit as dg
from creature_grille import MARGE
from creature_premier_heros_transforme import BLEU, ORANGE, ROUGE, VERT, VIOLET

SPRITE = os.path.join(arc.ART, "sprites", "premier_heros", "boss", "premier_heros_transforme.aseprite")
DOS = (78, 80)                                       # le milieu du dos, dans le sprite
L, H, RX, RY = 680, 560, 340, 280                    # la toile des ailes, et le dos dessus

# une aile : couleur, attache, deux points de passage, pointe (depuis le dos), largeur, cote dechire, yeux (long, travers, taille)
VARIANTES = dict(
    eventail=[
        (ORANGE, (4, -6), (34, -60), (-22, -110), (26, -168), 27, 1, [(.52, 0, 6), (.74, 2, 4)]),
        (VERT, (-14, -8), (-70, -84), (-128, -112), (-202, -96), 36, -1, [(.40, 0, 7), (.60, -3, 5), (.78, 1, 4)]),
        (ROUGE, (14, -8), (72, -84), (128, -116), (206, -104), 36, 1, [(.38, 0, 7), (.58, 3, 5), (.77, 0, 4)]),
        (BLEU, (-12, 8), (-84, -6), (-132, 34), (-176, 118), 33, -1, [(.42, 0, 6), (.63, -2, 5), (.81, 0, 4)]),
        (VIOLET, (12, 8), (84, -6), (134, 30), (182, 112), 33, 1, [(.44, 0, 6), (.65, 2, 5), (.82, 0, 4)]),
    ],
    manteau=[
        (ORANGE, (0, -10), (-40, -76), (28, -104), (-8, -150), 24, 1, [(.55, 0, 6), (.76, 0, 4)]),
        (VERT, (-12, -8), (-86, -96), (-150, -30), (-168, 88), 40, -1, [(.36, 0, 7), (.56, -4, 6), (.76, 0, 4)]),
        (ROUGE, (12, -8), (88, -96), (152, -30), (172, 88), 40, 1, [(.36, 0, 7), (.57, 4, 6), (.77, 0, 4)]),
        (BLEU, (-10, 10), (-70, 0), (-104, 100), (-112, 214), 34, -1, [(.46, 0, 6), (.66, -2, 5), (.83, 0, 4)]),
        (VIOLET, (10, 10), (70, 0), (106, 100), (120, 214), 34, 1, [(.46, 0, 6), (.67, 2, 5), (.84, 0, 4)]),
    ],
    brisees=[
        (ORANGE, (8, -8), (66, -64), (78, -128), (54, -176), 28, 1, [(.50, 0, 6), (.72, 0, 5)]),
        (VERT, (-12, -10), (-44, -96), (-104, -140), (-158, -166), 34, -1, [(.42, 0, 7), (.64, -2, 5), (.82, 0, 4)]),
        (ROUGE, (14, -4), (92, -66), (158, -58), (222, -14), 36, 1, [(.38, 0, 7), (.58, 2, 5), (.78, 0, 4)]),
        (BLEU, (-14, 4), (-92, -30), (-160, -10), (-196, 62), 34, -1, [(.40, 0, 7), (.61, -2, 5), (.80, 0, 4)]),
        (VIOLET, (10, 12), (64, 22), (104, 96), (150, 196), 32, 1, [(.46, 0, 6), (.66, 2, 5), (.84, 0, 4)]),
    ],
)
ENCRES = [(10, 11, 18), (17, 18, 28), (26, 28, 42)]


def mele(a, b, k):
    return tuple(round(x + (y - x) * k) for x, y in zip(a, b))


def aile(couleur, p0, p1, p2, p3, large, cote, yeux, graine, temps=None, ferme=False):
    """Une langue d'ombre : le long d'une courbe, un bord lisse et tendu, un bord dechire en lanieres.

    `temps`, de 0 a 1, est la place dans la boucle ; sans lui, l'aile est au repos. `ferme` clot ses yeux."""
    im = Image.new("RGBA", (L, H), (0, 0, 0, 0))
    px, hasard = im.load(), random.Random(graine)
    tour = 2 * math.pi * (temps or 0)
    if temps is not None:                            # chaque point tourne autour de l'attache, la pointe en retard
        def bat(p, retard, force):
            a = math.radians(force) * math.sin(tour - retard - graine * .13) * cote
            x, y = p[0] - p0[0], p[1] - p0[1]
            return p0[0] + x * math.cos(a) - y * math.sin(a), p0[1] + x * math.sin(a) + y * math.cos(a)
        p1, p2, p3 = bat(p1, 0, 2.2), bat(p2, .7, 3.6), bat(p3, 1.4, 5.2)

    def courbe(t):
        u = 1 - t
        c = [u ** 3 * a + 3 * u * u * t * b + 3 * u * t * t * c + t ** 3 * d for a, b, c, d in zip(p0, p1, p2, p3)]
        g = [3 * u * u * (b - a) + 6 * u * t * (c - b) + 3 * t * t * (d - c) for a, b, c, d in zip(p0, p1, p2, p3)]
        n = math.hypot(*g) or 1
        return RX + c[0], RY + c[1], -g[1] / n, g[0] / n
    # les lanieres du bord dechire : ou elles finissent, et leur longueur
    bouts, t = [], .16
    while t < .97:
        bouts.append((t, hasard.uniform(.55, 1.25)))
        t += hasard.uniform(.075, .125)
    stries = [hasard.uniform(.15, .75) for _ in range(80)]
    accrocs = [(hasard.uniform(.34, .86), hasard.uniform(.05, .5), hasard.uniform(.006, .012), hasard.uniform(.05, .11)) for _ in range(5)]
    pas = 1100
    for i in range(pas + 1):
        t = i / pas
        x, y, nx, ny = courbe(t)
        corps = large * min(1, .28 + 2.6 * t) * (1 - t ** 2.4) ** .8
        lisse = corps * .62
        avant = [b for b in bouts if b[0] >= t]
        if avant:                                    # une laniere s'allonge jusqu'a son bout, puis la suivante repart
            b, force = avant[0]
            debut = max([q[0] for q in bouts if q[0] < t], default=0)
            f = max(0, t - debut) / (b - debut)
            dechire = corps * (.46 + .85 * force * f ** 1.7)
        else:
            f = 0
            dechire = corps * .46
        for k in range(round(-lisse * 2), round(dechire * 2) + 1):
            v = k / 2
            q, r = round(x + nx * v * cote), round(y + ny * v * cote)
            if not (0 <= q < L and 0 <= r < H):
                continue
            g = v / max(1, dechire)
            if any(((t - a) / la) ** 2 + ((g - b) / lb) ** 2 < 1 for a, b, la, lb in accrocs):
                continue
            s = stries[int(v / 3 + 40) % 80]
            nervure = g > -.25 and abs(f - (.42 + .5 * max(0, g))) < .085            # une par laniere, jusqu'a son bout
            sous_bord = -lisse + 3 < v < -lisse + 5.5 and t > .06
            if nervure or sous_bord:
                px[q, r] = mele(ENCRES[2], couleur, .10 + .22 * t) + (255,)
            elif s > .52 and s * .5 < t < s * .5 + .34 and int(v) % 3 == 0:
                px[q, r] = mele(ENCRES[2], couleur, .07) + (255,)
            else:
                px[q, r] = mele(ENCRES[1] if v < corps * .1 else ENCRES[0], couleur, .07) + (255,)
    # les lambeaux detaches, au bout
    d = ImageDraw.Draw(im)
    for j in range(7):
        t = hasard.uniform(.62, 1)
        x, y, nx, ny = courbe(t)
        e = (large * (1 - t) + hasard.uniform(9, 24) + (3 * math.sin(tour + j * 1.7) if temps is not None else 0)) * cote
        x, y, a, b = x + nx * e, y + ny * e, hasard.randint(2, 6), hasard.randint(1, 3)
        d.polygon([(x - a, y), (x, y - b), (x + a, y + b), (x, y + b)], fill=ENCRES[0] + (255,))
    # le bord : la couleur du lieu, sourde pres du dos, vive vers la pointe
    al = im.getchannel("A").load()
    bx, by = RX + p0[0], RY + p0[1]
    loin = math.hypot(p3[0] - p0[0], p3[1] - p0[1])
    bord = [(x, y) for y in range(1, H - 1) for x in range(1, L - 1)
            if al[x, y] and not (al[x - 1, y] and al[x + 1, y] and al[x, y - 1] and al[x, y + 1])]
    rang = set(bord)
    for x, y in bord:
        k = min(1, math.hypot(x - bx, y - by) / loin)
        px[x, y] = mele(ENCRES[1], couleur, .12 + .8 * k ** 1.3) + (255,)
        for a, b in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):       # un second rang, plus sombre
            if al[a, b] and (a, b) not in rang:
                px[a, b] = mele(ENCRES[0], couleur, .05 + .3 * k) + (255,)
    # les yeux : une amande en travers de l'aile, l'iris de la couleur, la pupille fendue
    for j, (t, v, r) in enumerate(yeux):
        ouvert = 0 if ferme else 1
        if temps is not None and not ferme:                        # un clignement par boucle, a un moment propre a chaque oeil
            ecart = abs((temps - (graine * .37 + j * .29)) % 1 - .5)
            ouvert = 0 if ecart < .018 else .5 if ecart < .042 else 1
        x, y, nx, ny = courbe(t)
        x, y = round(x + nx * v), round(y + ny * v)
        for b in range(-r, r + 1):
            for a in range(-2 * r, 2 * r + 1):
                f = abs(b) / (.62 * r * max(.12, ouvert) * max(0.001, 1 - (a / (1.75 * r)) ** 2)) if abs(a) < 1.75 * r else 9
                if f <= 1.55 and abs(b) <= r:
                    c = ENCRES[0]
                    if f <= 1 and not ouvert:
                        c = mele(ENCRES[1], couleur, .6)
                    elif f <= 1:
                        e = math.hypot(a, b)
                        c = ENCRES[0] if abs(a) < max(1, r * .22) else mele(couleur, (255, 255, 255), .45) if e < r * .62 \
                            else couleur if e < r * .95 else (238, 240, 246)
                    if 0 <= x + a < L and 0 <= y + b < H:
                        px[x + a, y + b] = c + (255,)
    return im


def ailes(nom, temps=None):
    im = Image.new("RGBA", (L, H), (0, 0, 0, 0))
    for k, a in enumerate(VARIANTES[nom]):
        im.alpha_composite(aile(*a, graine=11 + 7 * k, temps=temps))
    return im


def arene(corps, ail):
    c = dg.load(ph.DECOR).convert("RGBA")
    fx, fy = arc.feet(2)
    x, y = fx - corps.width // 2, fy - (corps.height - MARGE - 1)
    c.alpha_composite(ail, (x + (corps.width - 167) // 2 + DOS[0] - RX, max(0, y + DOS[1] - RY)), (0, max(0, RY - y - DOS[1])))
    c.alpha_composite(corps, (x, y))
    seul = c.crop((fx - 260, 20, fx + 260, 560))
    ph.invoque(c, "gobelin", 1)
    ph.invoque(c, "squelette", 3)
    arc.hero(c, ph.HEROS)
    return c, seul


IMAGES, DUREE = 40, 100                              # la boucle : quarante images d'un dixieme de seconde


def image(corps, nom, k):
    ecran, seul = arene(corps, ailes(nom, k / IMAGES))
    return ecran.convert("RGB"), seul.resize((seul.width * 2, seul.height * 2), Image.NEAREST).convert("RGB")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier")
    ap.add_argument("--variante", choices=VARIANTES)
    ap.add_argument("--boucle", action="store_true")
    a = ap.parse_args()
    if a.boucle:
        nom = a.variante or "manteau"
        with multiprocessing.Pool(max(1, min(8, os.cpu_count() // 2))) as salle:
            vues = salle.map(functools.partial(image, dc.flat(SPRITE, "ailes_boucle"), nom), range(IMAGES))
        for j, suite in enumerate(("arene", "gros_plan")):
            film = [v[j] for v in vues]
            film[0].save(os.path.join(a.dossier, f"ailes_{nom}_{suite}_boucle.webp"), save_all=True, append_images=film[1:],
                         duration=DUREE, loop=0, lossless=True, method=2)
        raise SystemExit
    for nom in [a.variante] if a.variante else VARIANTES:
        ail = ailes(nom)
        ail.save(os.path.join(a.dossier, f"ailes_{nom}.png"))
        ecran, seul = arene(dc.flat(SPRITE, f"ailes_{nom}"), ail)
        ecran.convert("RGB").save(os.path.join(a.dossier, f"ailes_{nom}_arene.png"))
        seul.resize((seul.width * 2, seul.height * 2), Image.NEAREST).convert("RGB").save(os.path.join(a.dossier, f"ailes_{nom}_gros_plan.png"))
        print(nom, ail.getbbox())
