"""La fin du Premier Heros transforme (demande du proprietaire, 27/12/2026) : a genoux, le dialogue, puis la poussiere.

    python creature_premier_heros_fin.py <dossier>        (fin.webp)

Le dernier coup le met a genoux ; les cinq fils cassent un par un, et chaque lieu s'eteint avec le sien ; il parle ; puis il
s'effrite des bords vers le coeur, et sa poussiere part en fumee vers le haut a droite de l'ecran.
"""
import argparse
import functools
import math
import multiprocessing
import os
import random

from PIL import Image, ImageChops, ImageDraw, ImageFilter

import creature_arc as arc
import creature_premier_heros as ph
import creature_premier_heros_ailes as ai
import creature_premier_heros_attaque as at
import creature_premier_heros_bouclier as bo
import creature_premier_heros_etourdi as et
import creature_premier_heros_frappe as fr
import creature_premier_heros_reveil as rv
import creature_premier_heros_transforme as tr
import decor_controle as dc
from aseprite_io import read_layers

G = 2                                                # un grain, en pixels du jeu
EFFRITE, VOL = 2600, 1900                            # le temps qu'il met a s'effriter, et la vie d'un grain, en ms
PAS = 60
CENDRE = ((58, 56, 68), (92, 90, 104), (134, 132, 146), (176, 174, 186))
CASSE, ENTRE = 1500, 430                             # le premier fil casse, puis un toutes les ENTRE ms
PARLE = CASSE + 5 * ENTRE + 500
PART = PARLE + 3000
FIN = PART + EFFRITE + VOL + 700


def silhouette(corps, x, y):
    """Tout ce qui partira en poussiere, sur une toile de l'ecran : les ailes eteintes et le corps."""
    im = Image.new("RGBA", (1920, 1080), (0, 0, 0, 0))
    rv.pose(im, rv.ailes(1, 0), x + et.COEUR_G[0] - ai.RX, y + et.COEUR_G[1] - ai.RY)
    rv.pose(im, corps, x, y)
    return im


@functools.lru_cache(1)
def grains():
    """Les grains : leur place, leur couleur, l'instant ou ils se detachent et leur vol. Les bords partent d'abord, le coeur en dernier."""
    im, cx, cy = CORPS
    p, h = im.load(), random.Random(11)
    x0, y0, x1, y1 = im.getbbox()
    bruit = {}
    out = []
    for gy in range(y0 // G, y1 // G + 1):
        for gx in range(x0 // G, x1 // G + 1):
            r, v, b, a = p[min(1919, gx * G), min(1079, gy * G)]
            if a < 128:
                continue
            case = gx // 5, gy // 4                  # des plaques se detachent ensemble
            n = bruit.setdefault(case, h.random())
            loin = min(1, math.hypot((gx * G - cx) / 330, (gy * G - cy) / 200))
            t = EFFRITE * min(1, max(0, .82 * (1 - loin) ** .8 + .13 * n + .05 * h.random()))
            out.append((gx, gy, (r, v, b), t, h.random(), h.random(), h.random()))
    return out


def fumee(taille, bouffees):
    """Les bouffees se fondent en volutes : trois paliers francs, plus sombres au coeur, plus claires sur le dessus."""
    dense = Image.new("L", taille, 0)
    for x, y, r, force in bouffees:
        x0, y0, n = round(x - 2 * r), round(y - 2 * r), max(4, round(4 * r))
        dense.paste(ImageChops.add(dense.crop((x0, y0, x0 + n, y0 + n)), bouffee(n).point(lambda v, f=force: round(v * f))), (x0, y0))
    im = Image.new("RGBA", taille, (0, 0, 0, 0))
    dessus = ImageChops.subtract(dense, ImageChops.offset(dense, 2, 5))
    for seuil, ton, voile in ((66, CENDRE[3], 120), (104, CENDRE[2], 160), (165, CENDRE[1], 195)):
        im.paste(ton + (voile,), (0, 0), dense.point(lambda v, q=seuil: 255 if v > q else 0))
    im.paste((206, 204, 214, 190), (0, 0), ImageChops.darker(dessus.point(lambda v: 255 if v > 15 else 0), dense.point(lambda v: 255 if v > 104 else 0)))
    return im


@functools.lru_cache(200)
def bouffee(n):
    """Une bouffee ronde, douce sur les bords."""
    im = Image.new("L", (n, n), 0)
    ImageDraw.Draw(im).ellipse([n * .25, n * .25, n * .75, n * .75], fill=70)
    return im.filter(ImageFilter.GaussianBlur(n * .09))


CORPS = []                                           # la silhouette et son coeur, prepares une fois par processus


def poussiere(c, t):
    """L'ecran `t` ms apres le debut de l'effritement."""
    corps = Image.new("RGBA", (c.width // G, c.height // G), (0, 0, 0, 0))
    vol = corps.copy()
    pc, dv = corps.load(), ImageDraw.Draw(vol)
    bouffees = []
    for gx, gy, ton, depart, a, b, s in grains():
        age = t - depart
        if age < 0:
            k = max(0, 1 + age / 260)                # il devient cendre avant de partir
            pc[gx, gy] = tuple(round(u + (w - u) * k * .8) for u, w in zip(ton, CENDRE[int(a * 4)])) + (255,)
            continue
        u = age / (VOL * (.65 + .55 * b))
        if u >= 1 or a > .85:                        # le reste se perd en route
            continue
        # le vent : d'abord il s'arrache, puis il file en s'elargissant
        file = 520 * u ** 1.55 * (.75 + .6 * s)
        g = math.radians(-31 + 20 * (b - .5) + 9 * math.sin(gx * .06 + gy * .05 + t * .002))
        x = gx + file * math.cos(g) + 5 * math.sin(age * .006 + gy * .16) * min(1, u * 5)
        y = gy + file * math.sin(g) + 5 * math.cos(age * .005 + gx * .13) * min(1, u * 5)
        eclat = s > .955
        teinte = at.COULEURS[int(a / .85 * 5) % 5] if eclat else CENDRE[min(3, int(a / .85 * 3 + u * 1.4))]
        if b < .085:                                 # une bouffee de fumee l'accompagne
            bouffees.append((x, y, (3 + 17 * u ** .6) * (.6 + .8 * s), min(1, u * 7) * (1 - u) ** .7))
        q = (1 if a < .2 else 0) * (u < .5)
        dv.rectangle([round(x), round(y), round(x) + q, round(y) + q], fill=teinte + (round(255 * min(1, 2.4 * (1 - u))),))
    c.alpha_composite(corps.resize(c.size, Image.NEAREST))
    c.alpha_composite(fumee(corps.size, bouffees).resize(c.size, Image.NEAREST))
    c.alpha_composite(vol.resize(c.size, Image.NEAREST))


def fil(d, i, x, y, age, t):
    """Un fil : tendu (age None), ou casse depuis `age` ms : un bout claque et rentre dans le trou, l'autre tombe et palit."""
    ton = at.COULEURS[i]
    a, b = (x + (i - 2) * 13, y + abs(i - 2) * 5), (et.FISSURE[0] + (i - 2) * 9, et.FISSURE[1])
    if age is None:
        d.line([(a[0] / 2, a[1] / 2), (b[0] / 2, b[1] / 2)], fill=ton + (255,), width=1)
        return
    rup = .52 + .06 * (i % 3)                        # ou il a casse, depuis le dos
    k = min(1, age / 520)
    if k < 1:                                        # le bout du haut rentre dans le trou en fouettant
        pts = []
        for j in range(31):
            s = 1 - (1 - rup) * (1 - k ** 1.6) * (1 - j / 30)
            w = 26 * (1 - j / 30) * math.sin(j * .55 - age * .03 + i) * min(1, k * 4)
            pts.append(((a[0] + (b[0] - a[0]) * s + w * .5) / 2, (a[1] + (b[1] - a[1]) * s - w) / 2))
        d.line(pts, fill=ton + (255,), width=1)
    sol = arc.feet(2)[1] + 8 + 5 * i
    q = min(1, age / 640) ** 2
    pale = min(1, max(0, (age - 300) / 1200))
    reste = 1 - min(1, max(0, (t - PART) / 900))     # il part avec lui
    pts = []
    for j in range(41):
        s = j / 40
        tx, ty = a[0] + (b[0] - a[0]) * s * rup, a[1] + (b[1] - a[1]) * s * rup
        gx, gy = a[0] + (30 + 190 * s) * (1 if i > 1 else .8) + 12 * i, min(sol, a[1] + 900 * s ** 1.2) + 5 * math.sin(s * 9 + i * 2)
        pts.append(((tx + (gx - tx) * q) / 2, (ty + (gy - ty) * q) / 2))
    if reste > 0:
        gris = tuple(round(v + (w - v) * .7 * pale) for v, w in zip(ton, (150, 154, 166)))
        d.line(pts[:max(2, round(41 * reste))], fill=gris + (255,), width=1)


def rupture(c, i, x, y, age):
    """L'eclat au point de rupture."""
    ax, ay = x + (i - 2) * 13, y + abs(i - 2) * 5
    rup = .52 + .06 * (i % 3)
    px, py = ax + (et.FISSURE[0] + (i - 2) * 9 - ax) * rup, ay + (et.FISSURE[1] - ay) * rup
    at.lueur(c, px, py, (2.6, 1.8, .9)[age])


def bulle(c, t):
    """La place du dialogue : le jeu y ecrira son texte."""
    fx, fy = arc.feet(2)

    def dessin(d):
        x, y = (fx - 330) / 2, (fy - 262) / 2
        for m, ton in ((2, (24, 22, 34)), (0, (244, 242, 236))):
            d.rectangle([x - m, y - m, x + 96 + m, y + 34 + m], fill=ton + (255,))
            d.polygon([(x + 74 - m, y + 34), (x + 92 + m, y + 34), (x + 98 + m, y + 46 + m)], fill=ton + (255,))
        for k in range(3):
            if (t // 260) % 4 > k:
                d.rectangle([x + 32 + 14 * k, y + 15, x + 35 + 14 * k, y + 18], fill=(24, 22, 34, 255))
    at.dessus(c, dessin)


def vue(plan):
    t, debout, genou, ombre = plan
    c, fx, fy = rv.fond_et_pieds()
    x, y = fx - 5 - et.COEUR_G[0], fy - (genou.height - ai.MARGE - 1)
    sec, chute = (0, 0), t - 600
    casses = [None] * 5
    for rang, i in enumerate((4, 3, 2, 1, 0)):       # l'ordre inverse de ses couleurs
        if t >= CASSE + rang * ENTRE:
            casses[i] = t - CASSE - rang * ENTRE
            if casses[i] < 3 * PAS:
                sec = ((4, -2), (-3, 1), (1, 0))[casses[i] // PAS]
    lieux = sum(a is None for a in casses)
    if chute < 0:                                    # debout, le dernier coup arrive
        nom, k = "debout", 0
    elif chute < 2 * PAS:
        nom, k = "plie", .3
    else:
        nom, k = "genou", min(1, .5 + (chute - 2 * PAS) / 400)
        if chute < 6 * PAS:
            sec = ((0, 16), (-5, -9), (3, 6), (0, -2))[(chute - 2 * PAS) // PAS]
    if nom == "debout":
        im, ix, iy = debout[1], fx - debout[1].width // 2, fy - (debout[1].height - ai.MARGE - 1)
        dos = iy + ai.DOS[1]
        rv.pose(c, debout[0], ix, iy)
        if 420 <= t < 600:
            sec = ((8, -4), (-6, 3), (3, -1))[(t - 420) // PAS]
    elif nom == "plie":
        im, ix, iy = et.plie(True), round(fx - (512 + fr.OX) * fr.ECHELLE), round(fy + 1 - (fr.SOL + 7 + fr.OY) * fr.ECHELLE)
        dos = round(fy - (fr.SOL - 395 - 170) * fr.ECHELLE)
    else:
        dos = y + et.COEUR_G[1]
        n = round((1 - math.cos(math.tau * max(0, t - PARLE) / 2200)) * .95) if t < PART else 0
        im, ix, iy = et.respire(rv.allume(genou, lieux, True), n), x, y
    part = t - PART
    if nom == "genou":
        o = ombre.copy()
        if part > 0:
            q = max(0, 1 - part / EFFRITE)
            o.putalpha(o.getchannel("A").point(lambda v: round(v * q)))
        rv.pose(c, o, x, y)
    fils = Image.new("RGBA", (960, 540), (0, 0, 0, 0))
    d = ImageDraw.Draw(fils)
    for i in range(5):
        fil(d, i, fx, dos - 14, casses[i], t)
    c.alpha_composite(fils.resize(c.size, Image.NEAREST))
    if part < 0:
        rv.pose(c, rv.ailes(k, lieux), fx - 5 - ai.RX, dos - ai.RY)
        rv.pose(c, im, ix, iy)
    else:
        if not CORPS:
            CORPS.extend((silhouette(rv.allume(genou, 0, True), x, y), x + et.COEUR_G[0], y + et.COEUR_G[1]))
        if part < EFFRITE:
            force = min(1, part / 500)
        else:
            force = max(0, 1 - (part - EFFRITE) / 500)
        poussiere(c, part)
        if part < EFFRITE + 240:                     # le coeur part en dernier
            at.lueur(c, x + et.COEUR_G[0], y + et.COEUR_G[1], .5 + .9 * force * (1 + .15 * math.sin(part * .02)))
        elif part < EFFRITE + 900:
            q = (part - EFFRITE - 240) / 660
            at.lueur(c, x + et.COEUR_G[0] + 1150 * q ** 1.6, y + et.COEUR_G[1] - 560 * q ** 1.6, 1.3 * (1 - .6 * q))
    if nom != "debout" and chute < 8 * PAS and chute >= 2 * PAS:
        et.poussiere(c, fx, fy, chute // PAS - 2)
    for i, a in enumerate(casses):
        if a is not None and a < 3 * PAS:
            rupture(c, i, fx, dos - 14, a // PAS)
    if 420 <= t < 720:
        fr.impact(c, fx, dos + 10, (t - 420) // PAS)
    arc.hero(c, ph.HEROS)
    if PARLE + 200 <= t < PART - 250:
        bulle(c, t - PARLE)
    if t == 420:
        at.eclair(c)
    s = c.copy()
    s.paste(c, sec)
    return s.convert("RGB")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier")
    ap.add_argument("--images", type=int, nargs="+", metavar="MS", help="seulement ces instants, en PNG")
    a = ap.parse_args()
    debout = tuple(im for _, im in read_layers(ai.SPRITE, "fin_debout"))
    ombre, genou = (im for _, im in read_layers(et.GENOU, "fin_genou"))
    temps = [t // PAS * PAS for t in a.images] if a.images else list(range(0, FIN, PAS))
    with multiprocessing.Pool(6) as salle:
        film = salle.map(vue, [(t, debout, genou, ombre) for t in temps], chunksize=1 if a.images else 4)
    if a.images:
        for t, im in zip(temps, film):
            im.save(os.path.join(a.dossier, f"fin_{t:05}.png"))
        raise SystemExit
    bo.ecrire(os.path.join(a.dossier, "fin.webp"), film, [PAS] * len(temps))
    print(len(temps), "images,", FIN, "ms")
