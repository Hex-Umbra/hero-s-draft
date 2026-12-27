"""Le Premier Heros transforme lance son sort : ses ailes se rejoignent devant lui et nourrissent une boule de flammes.

    python creature_premier_heros_sort.py <dossier>             (sort.webp)

Le corps garde sa pose de repos : ce sont les ailes qui preparent le sort (demande du proprietaire, 27/12/2026). Elles
s'ouvrent, puis leurs pointes viennent devant le buste, ou grossit une boule de flammes aux cinq couleurs. L'effet reprend
la construction de l'attaque a l'epee : des fils, une image d'impact, une
secousse. L'image d'impact est un oeil immense, qui s'ouvre a l'instant ou la boule touche le heros et explose.
"""
import argparse
import functools
import math
import multiprocessing
import os
import random

from PIL import Image, ImageChops, ImageDraw

import creature_arc as arc
import creature_premier_heros as ph
import creature_premier_heros_ailes as ai
import creature_premier_heros_attaque as at
import creature_premier_heros_transforme as tr
import decor_controle as dc
import decor_gabarit as dg

FOYER = (0, 32)                                      # la boule, depuis le milieu du dos : devant le buste, sous le visage
# les pointes tournees vers le foyer : attache, deux points de passage, pointe ; dans l'ordre des VARIANTES
JOINTES = [((0, -10), (-52, -150), (6, -215), (3, -84)), ((-12, -8), (-190, -205), (-235, -120), (-30, 16)), ((12, -8), (190, -205), (235, -120), (30, 16)),
           ((-10, 10), (-215, 30), (-235, 120), (-24, 48)), ((10, 10), (215, 30), (235, 120), (24, 48))]


def mele(a, b, k):
    return tuple(mele(x, y, k) for x, y in zip(a, b)) if isinstance(a, (tuple, list)) else a + (b - a) * k


@functools.lru_cache(2)
def ailes(ouvre, joint, temps):
    """Les ailes entieres, puis leur seconde moitie seule, celle qui passe devant le corps."""
    tout, devant = (Image.new("RGBA", (ai.L, ai.H), (0, 0, 0, 0)) for _ in range(2))
    for i, (a, b, j) in enumerate(zip(ai.VARIANTES["manteau"], ai.VARIANTES["eventail"], JOINTES)):
        p = mele(mele(a[1:5], b[1:5], ouvre), j, joint)
        large = mele(a[5], b[5], ouvre) * (1 - .3 * joint)      # jointes, elles s'effilent comme des griffes
        cote = -a[6] if joint > .5 else a[6]             # repliees, leur bord dechire se tourne vers l'exterieur, en epines
        im = ai.aile(a[0], *p, large, cote, a[7], 11 + 7 * i, temps)
        tout.alpha_composite(im)
        zone = Image.new("L", im.size, 0)
        d = ImageDraw.Draw(zone)
        for k in range(50, 101):
            t = k / 100
            u, r = 1 - t, large * 1.5 * (1 - t ** 2.4) ** .8 + 9
            x, y = (o + u ** 3 * e + 3 * u * u * t * f + 3 * u * t * t * g + t ** 3 * h for o, e, f, g, h in zip((ai.RX, ai.RY), *p))
            d.ellipse([x - r, y - r, x + r, y + r], fill=255)
        im.putalpha(ImageChops.darker(im.getchannel("A"), zone))
        devant.alpha_composite(im)
    return tout, devant


def langue(d, x, y, angle, base, long, temps, graine, ton, dresse=1.0):
    """Une langue de feu, posee en (x, y) : elle part vers `angle`, puis se redresse (`dresse`) et ondule."""
    g, r = [], []
    for k in range(9):
        t = k / 8
        px = x + long * t * (math.cos(angle) * (1 - .55 * t * dresse)) + long * .13 * math.sin(temps * 1.5 + graine - 4 * t) * t
        py = y + long * t * (math.sin(angle) * (1 - .55 * t * dresse)) - long * .62 * t * t * dresse
        g.append((px, py))
        r.append(base * (1 - t) ** .8 * (1 + .25 * math.sin(math.pi * t)))
    haut, bas = [], []
    for k, (px, py) in enumerate(g):
        (ax, ay), (bx, by) = g[max(0, k - 1)], g[min(8, k + 1)]
        n = math.hypot(bx - ax, by - ay) or 1
        haut.append(((px - (by - ay) / n * r[k]) / 2, (py + (bx - ax) / n * r[k]) / 2))
        bas.append(((px + (by - ay) / n * r[k]) / 2, (py - (bx - ax) / n * r[k]) / 2))
    d.polygon(haut + bas[::-1], fill=ton + (255,))


def clair(ton, k):
    return tuple(round(v + (255 - v) * k) for v in ton)


def boule(c, x, y, r, temps):
    """La boule de flammes : les cinq couleurs tournent autour d'un coeur blanc, bordees d'encre."""
    n = 20

    def dessin(d):
        for part, gros, ton in ((1.12, 1.35, None), (.9, 1, 0), (.5, .6, .35)):
            e = r * (1.06 if ton is None else .97 if ton == 0 else .76)
            for k in range(n):
                a = math.tau * k / n + temps * .16
                long = r * part * (.85 + .45 * math.sin(temps * 1.9 + k * 2.4) + .15 * max(0, -math.sin(a)))
                langue(d, x + e * .72 * math.cos(a), y + e * .72 * math.sin(a), a, r * .27 * gros, long, temps, k * 1.7,
                       at.ENCRE if ton is None else clair(at.COULEURS[k * 5 // n], ton))
            for i, couleur in enumerate(at.COULEURS):
                a = 72 * i + math.degrees(temps * .16) - 9
                d.pieslice([(x - e) / 2, (y - e) / 2, (x + e) / 2, (y + e) / 2], a, a + 73, fill=(at.ENCRE if ton is None else clair(couleur, ton)) + (255,))
        for q, ton in ((.62, tr.BLANC), (.54, at.ENCRE)):     # le coeur : un trou d'encre dentele, borde de blanc
            pts = [(x + r * q * (1 + .16 * (-1) ** k) * math.cos(math.tau * k / 18 - temps * .3), y + r * q * (1 + .16 * (-1) ** k) * math.sin(math.tau * k / 18 - temps * .3)) for k in range(18)]
            d.polygon([(a / 2, b / 2) for a, b in pts], fill=ton + (255,))
        fente = r * (.07 + .03 * math.sin(temps * 2))         # une fente de lumiere, comme la pupille de l'oeil qui vient
        d.polygon([(x / 2, (y - r * .42) / 2), ((x + fente) / 2, y / 2), (x / 2, (y + r * .42) / 2), ((x - fente) / 2, y / 2)], fill=tr.BLANC + (255,))
    at.dessus(c, dessin)


def jets(c, dos, r, temps):
    """Le feu quitte la pointe de chaque aile et rejoint la boule, puis des braises montent."""
    x, y = dos[0] + FOYER[0], dos[1] + FOYER[1]
    tons = [a[0] for a in ai.VARIANTES["manteau"]]

    def dessin(d):
        for i, (j, ton) in enumerate(zip(JOINTES, tons)):
            if not i:                                 # la pointe du haut est au-dessus du visage, qui reste visible
                continue
            px, py = dos[0] + j[3][0], dos[1] + j[3][1]
            for k in range(4):
                t = (k / 4 + temps * .23) % 1
                q = 7 * (1 - .45 * t)
                for g, teinte in ((1.5, at.ENCRE), (1, ton)):
                    langue(d, px + (x - px) * t, py + (y - py) * t, math.atan2(py - y, px - x), q * g * .6, q * g * 2, temps, k, teinte)
        hasard = random.Random(5)
        for k in range(16):
            a, t = hasard.uniform(-1, 1), (hasard.random() + temps * .09) % 1
            q = 3.4 * (1 - t)
            bx, by = x + a * r * 1.3 + 8 * math.sin(temps + k), y - r * .4 - t * (60 + r * 1.6)
            d.polygon([((bx + u * q) / 2, (by + v * q * 1.6) / 2) for u, v in ((0, -1), (1, 0), (0, 1), (-1, 0))], fill=at.COULEURS[k % 5] + (255,))
    at.dessus(c, dessin)


def oeil(d, x, y, l, h, bord=None):
    """L'oeil des ailes : une amande blanche, un iris d'epines noires et colorees, une fente."""
    def amande(l, h):
        haut = [(x + l * (k / 20 - 1), y - h * math.sin(math.pi * k / 40) ** 1.25) for k in range(41)]
        return haut + [(a, 2 * y - b) for a, b in reversed(haut)]
    if bord:
        d.polygon(amande(l + bord * 3, h + bord), fill=at.COULEURS[4] + (255,))
    d.polygon(amande(l, h), fill=tr.BLANC + (255,))
    r = min(l * .46, h * .92)
    if r > 60:                                        # les veines noires, des coins vers l'iris
        for cote in (-1, 1):
            for k, pente in enumerate((-.42, -.16, .12, .4)):
                q = [(x + cote * (l * .93 - (l * .93 - r * 1.12) * m / 5), y + pente * h * (m / 5) ** .8 + (-1) ** m * h * .025 * (m % 5 > 0)) for m in range(6)]
                d.line(q, fill=at.ENCRE + (255,), width=3 - k % 2)
    n = 60 if r > 60 else 20                          # l'iris : des epines noires et colorees tournees vers la pupille
    for k in range(n):
        t, pas = math.tau * k / n, math.pi / n * 1.15
        fond = r * (.36, .62, .5, .7)[k % 4]
        d.polygon([(x + r * math.cos(t - pas), y + r * math.sin(t - pas)), (x + fond * math.cos(t), y + fond * math.sin(t)),
                   (x + r * math.cos(t + pas), y + r * math.sin(t + pas))], fill=(at.COULEURS[k * 5 // n] if k % 2 else at.ENCRE) + (255,))
    d.ellipse([x - r, y - r, x + r, y + r], outline=at.ENCRE + (255,), width=max(2, round(r / 22)))
    d.polygon([(x, y - r * .96), (x + r * .13, y), (x, y + r * .96), (x - r * .13, y)], fill=at.ENCRE + (255,))


def regard(c):
    """L'image d'impact : le decor passe a l'encre et l'oeil s'ouvre au milieu de l'ecran, derriere les personnages."""
    sombre = c.convert("L").point(lambda v: 255 if v < 78 else 0)
    c.paste(at.ENCRE + (255,), (0, 0, *c.size))
    c.paste((58, 48, 96, 255), (0, 0), sombre)

    def dessin(d):
        x, y = c.width / 4, c.height / 4
        for k in range(26):                           # les cils : des eclats qui rayonnent
            t = math.tau * (k + .5) / 26
            u, v = math.cos(t), math.sin(t)
            r0, r1 = 1 / math.hypot(u / 455, v / 215), 1 / math.hypot(u / (620 if k % 2 else 520), v / (330 if k % 2 else 262))
            d.polygon([(x + r0 * u - 7 * v, y + r0 * v + 7 * u), (x + r1 * u, y + r1 * v), (x + r0 * u + 7 * v, y + r0 * v - 7 * u)],
                      fill=at.COULEURS[k * 5 // 26] + (255,))
        oeil(d, x, y, 430, 205, 9)
    at.dessus(c, dessin)


def torsade(c, x, y, de, a):
    """Les fils : cinq brins de couleur qui s'enroulent de la boule de flammes jusqu'au heros."""
    hx, hy = at.HEROS
    ux, uy = hx - x, hy - y
    n = math.hypot(ux, uy)

    def dessin(d):
        for i, ton in enumerate(at.COULEURS):
            for brin, (large, tour) in enumerate(((3.4, 0), (1.4, .5))):
                points = []
                for k in range(61):
                    t = k / 60
                    if not de <= t <= a:
                        continue
                    w = (14 + 52 * math.sin(math.pi * t)) * math.sin(t * 7 + math.tau * i / 5 + tour)
                    points.append(((x + ux * t - uy / n * w, y + uy * t + ux / n * w), large * (.4 + 1.2 * t)))
                for ((x0, y0), l0), ((x1, y1), l1) in zip(points, points[1:]):
                    d.polygon([((x0 + uy / n * l0) / 2, (y0 - ux / n * l0) / 2), ((x1 + uy / n * l1) / 2, (y1 - ux / n * l1) / 2),
                               ((x1 - uy / n * l1) / 2, (y1 + ux / n * l1) / 2), ((x0 - uy / n * l0) / 2, (y0 + ux / n * l0) / 2)],
                              fill=(tr.BLANC if brin and i % 2 else ton) + (255,))
    at.dessus(c, dessin)


def explosion(c, age):
    """La boule explose sur le heros : de longues langues de feu en couronne autour d'un eclat blanc, qui se creuse."""
    hx, hy = at.HEROS[0], at.HEROS[1] - 14

    def eclat(d, r, ton):
        q = [(r * (1 if k % 2 else .62) * (1 + .18 * math.sin(k * 2.7))) for k in range(28)]
        d.polygon([((hx + v * math.cos(math.tau * k / 28)) / 2, (hy + v * .86 * math.sin(math.tau * k / 28)) / 2) for k, v in enumerate(q)], fill=ton + (255,))

    def dessin(d):
        for gros, marge, ton in ((1, 16, None), (1, 0, 0), (.55, 0, .45)):
            for k in range(30):
                a = math.tau * k / 30 + .1 * math.sin(k * 3.1)
                r, long = (40, 70, 112)[age], (190, 260, 130)[age] * (.55 + .5 * math.sin(k * 2.4) ** 2)
                langue(d, hx + r * math.cos(a), hy + r * .86 * math.sin(a), a, (25, 30, 15)[age] * gros + marge * .5, long * (.6 if ton else 1) + marge * 1.4,
                       age, k * 1.7, at.ENCRE if ton is None else clair(at.COULEURS[k * 5 // 30], ton), .16)
        if age < 2:
            eclat(d, (74, 104)[age], at.ENCRE)
            eclat(d, (62, 92)[age], tr.BLANC)
    at.dessus(c, dessin)


def flammeches(c, age):
    """La boule eclate : des langues de feu partent en couronne et s'eteignent."""
    hx, hy = at.HEROS

    def dessin(d):
        for k in range(26):
            a = math.tau * k / 26 + .3 * (k % 3)
            r, g = 46 + age * (20 + 9 * (k % 4)), max(0, 19 - 2.4 * age) * (1, .7, .5)[k % 3]
            x, y = hx + r * math.cos(a), hy - 14 + r * .72 * math.sin(a) - age * age * .9
            for q, ton in ((1.45, at.ENCRE), (1, at.COULEURS[k % 5]), (.5, clair(at.COULEURS[k % 5], .6))) if g > 1 else ():
                langue(d, x, y, a, g * q, g * q * 3.4, age, k, ton)
    at.dessus(c, dessin)


# les ailes (ouvertes, jointes), duree, et les effets : charge (rayon), regard, fils (de, a), vol (part du trajet), explosion, flammeches, secousse
FILM = [(0, 0, 900), (.25, 0, 50), (.6, 0, 50), (.8, 0, 110), (.7, .35, 35), (.4, .75, 35), (.2, 1, 60)]
FILM += [(.2, 1, 65, dict(charge=min(38, 8 + 3 * i))) for i in range(11)]
FILM += [(.6, .6, 35, dict(fils=(0, .22), vol=.18, traits=1)),
         (.9, .1, 35, dict(fils=(0, .5), vol=.45, traits=1)),
         # un seul instant : la boule touche, elle explose, l'oeil s'ouvre
         (1, 0, 45, dict(fils=(.3, .9), explosion=0, regard=1)),
         (1, 0, 45, dict(explosion=1, regard=1, secousse=(0, 14))),
         (1, 0, 70, dict(explosion=2, choc=2, traits=2, secousse=(-12, -14)))]
FILM += [(.96 - .06 * i, 0, 45, dict(flammeches=3 + i, choc=3 + i, secousse=s)) for i, s in enumerate(((10, 10), (-6, -8), (4, 5), (-2, -2), (0, 1)))]
FILM += [(.5, 0, 60), (.3, 0, 60), (.12, 0, 60)]


def vue(plan):
    i, (ouvre, joint, _, *reste), corps = plan
    e = reste[0] if reste else {}
    c = dg.load(ph.DECOR).convert("RGBA")
    fx, fy = arc.feet(2)
    x, y = fx - corps.width // 2, fy - (corps.height - ai.MARGE - 1)
    dos = x + (corps.width - 167) // 2 + ai.DOS[0], y + ai.DOS[1]
    tout, avant = ailes(ouvre, joint, (i * .19) % 1 if "charge" in e else 0)
    ou = (dos[0] - ai.RX, max(0, dos[1] - ai.RY)), (0, max(0, ai.RY - dos[1]))
    c.alpha_composite(tout, *ou)
    if e.get("regard"):
        regard(c)
        c.alpha_composite(tout, *ou)
    c.alpha_composite(corps, (x, y))
    if joint:
        c.alpha_composite(avant, *ou)
    ph.invoque(c, "gobelin", 1)
    ph.invoque(c, "squelette", 3)
    arc.hero(c, ph.HEROS)
    x, y = dos[0] + FOYER[0], dos[1] + FOYER[1]
    if e.get("charge"):
        jets(c, dos, e["charge"], i)
        boule(c, x, y, e["charge"], i)
    if e.get("fils"):
        torsade(c, x, y, *e["fils"])
    if e.get("choc") is not None:
        at.anneau(c, at.HEROS[0], e["choc"])
    if e.get("vol"):
        boule(c, *mele((x, y), (at.HEROS[0], at.HEROS[1] - 14), e["vol"]), mele(38, 84, e["vol"]), i)
    if e.get("explosion") is not None:
        explosion(c, e["explosion"])
    if e.get("flammeches"):
        flammeches(c, e["flammeches"])
    t = c.copy()
    t.paste(c, e.get("secousse", (0, 0)))
    if e.get("traits"):
        at.traits(t, e["traits"])
    return t.convert("RGB")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier")
    a = ap.parse_args()
    corps = dc.flat(ai.SPRITE, "sort")
    with multiprocessing.Pool(6) as salle:
        f = salle.map(vue, [(i, p, corps) for i, p in enumerate(FILM)], chunksize=1)
    f[0].save(os.path.join(a.dossier, "sort.webp"), save_all=True, append_images=f[1:], duration=[p[2] for p in FILM], loop=0, lossless=True, method=1)
