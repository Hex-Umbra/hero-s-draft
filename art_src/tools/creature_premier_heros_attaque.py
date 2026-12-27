"""Le Premier Heros transforme, l'attaque a l'epee avec ses vrais sprites : le repos, la preparation, la frappe.

    python creature_premier_heros_attaque.py <attaque.webp>

L'epee monte par l'exterieur (creature_premier_heros_montee.py) pendant que les ailes s'ouvrent, puis se tient,
une etoile a sa pointe ; geante le temps d'une image, elle annonce le coup. Cinq lames d'ombre naissent
autour du heros pendant la montee et flottent. L'image d'impact les efface, des fils de mouvement
partent de chacune, et au flash elles sont plantees dans le heros ; puis une secousse qui s'eteint, un anneau au sol et des eclats.
"""
import math
import multiprocessing
import os
import random
import sys
import tempfile

from PIL import Image, ImageDraw

import creature_premier_heros_frappe as fr
import creature_premier_heros_frappe_figure as ff
import creature_premier_heros_montee as mo
import creature_premier_heros_preparation_figure as pf
import creature_premier_heros_transforme as tr
from aseprite_io import read_layers

BASE = os.path.join(fr.DOSSIER, "premier_heros_")
POSES = {"transforme": ((511, 407), 1497, 1.0), "preparation": (pf.COEUR, pf.PIED, pf.K), "frappe": (ff.COEUR, ff.PIED, ff.K)}
ENCRE = (22, 24, 38)
COULEURS = [c for c, _, _ in tr.ECLATS]
# les cinq lames, de la pointe a la garde, un bord puis l'autre : les ronces de la Foret, la fleche du Cimetiere, le couperet
# du Donjon, la flamme des Enfers, le crochet des Abysses
LAMES = [
    ([(0, 0), (40, 10), (66, 27), (62, 11), (100, 12), (126, 30), (120, 12), (182, 12)], [(0, 0), (24, 8), (48, 24), (46, 10), (84, 11), (108, 28), (104, 12), (182, 12)]),
    ([(0, 0), (52, 20), (74, 8), (150, 9), (182, 14)], [(0, 0), (52, 20), (74, 8), (150, 9), (182, 14)]),
    ([(0, 0), (6, 24), (54, 27), (60, 17), (72, 27), (118, 25), (134, 12), (182, 12)], [(0, 0), (50, 9), (182, 11)]),
    ([(0, 0), (26, 13), (50, 6), (80, 21), (104, 8), (140, 23), (160, 10), (182, 13)], [(0, 0), (40, 4), (62, 17), (90, 5), (118, 22), (146, 8), (182, 13)]),
    ([(0, 26), (30, 22), (70, 24), (120, 18), (182, 13)], [(0, -26), (34, 2), (58, 20), (60, 6), (92, 22), (94, 9), (182, 13)]),
]
# leur place : l'angle autour du heros, la distance de la pointe, l'echelle, et ou elles se plantent
PLACES = [(-84, 245, 1, (-22, 14)), (-37, 240, 1, (-16, -22)), (0, 200, .8, (0, -40)), (37, 240, 1, (16, -20)), (84, 245, 1, (22, 18))]
HEROS = (946, 704)                                   # la poitrine du heros, que visent les epees
CIBLE = 640                                          # la rangee ou le coup touche le heros

# pose, ouverture des ailes, duree, et les effets : arc de l'epee (de, a), lueur a la pointe, les cinq epees, fils (de, a), traits de vitesse,
# flash, age du choc, secousse. Un nombre pour pose : une image de la montee.
# Le rythme est le « Lourd », choisi par le proprietaire (27/12/2026) : l'epee se tient longtemps, le choc se fige.
ARCS = {2: (0, 58), 3: (22, 111), 4: (58, 147), 5: (100, 172), 6: (135, 188), 7: (160, 182)}
# l'etoile au bout de l'epee levee (demande du proprietaire, 27/12/2026) : ouverture des ailes, duree, taille.
# Elle jaillit, puis scintille tant que l'epee se tient. Juste avant le coup, elle traverse l'ecran le temps d'une image
# d'impact (GEANTE, en millisecondes).
GEANTE = 50
ETOILE = [(1.03, 60, 2.4), (1, 60, 1.9), (1, 80, 1.4)] + [(1 + .01 * i, 90, (1.7, 1.2)[i % 2]) for i in range(6)] + [(1.07, 110, 1.7)]
FILM = [("transforme", 0, 900)]
FILM += [(i, m[3], m[4], dict(arc=ARCS[i]) if i in ARCS else {}) for i, m in enumerate(mo.IMAGES)]
for i in range(4, 9):                                # elles naissent pendant que l'epee du boss monte
    FILM[i][3]["epees"] = (1.5 * (i - 3),)
FILM[-1][3]["lueur"] = 1.2                           # l'epee arrive en haut : l'etoile s'allume
FILM += [("preparation", o, d, dict(lueur=e, epees=(9, i * .9))) for i, (o, d, e) in enumerate(ETOILE)]
FILM += [("preparation", 1.1, GEANTE, dict(geante=True)),
         ("frappe", -.1, 40, dict(fils=(0, .8), traits=1)),
         ("frappe", -.45, 50, dict(fils=(0, 1), traits=2, flash=1, choc=0, epees=(9, 0, True))),
         ("frappe", -.45, 140, dict(traits=1, choc=1, secousse=(0, 22), fils=(.1, 1), epees=(9, 0, True))),
         ("frappe", -.45, 40, dict(choc=2, secousse=(-11, -16), fils=(.35, 1), epees=(9, 0, True, 1))),
         ("frappe", -.45, 40, dict(choc=3, secousse=(9, 12), fils=(.6, 1), epees=(9, 0, True, 2))),
         ("frappe", -.45, 40, dict(choc=4, secousse=(-6, -8), fils=(.8, 1), epees=(9, 0, True, 3))),
         ("frappe", -.45, 40, dict(choc=5, secousse=(4, 5), epees=(9, 0, True, 4))), ("frappe", -.45, 40, dict(choc=6, secousse=(-2, -3))),
         ("frappe", -.45, 40, dict(choc=7, secousse=(0, 2))), ("frappe", -.45, 750), ("transforme", -.2, 80)]


def dessus(c, dessin):
    """Un effet dessine a demi-taille puis double : ses bords restent en pixels francs."""
    g = Image.new("RGBA", (c.width // 2, c.height // 2), (0, 0, 0, 0))
    dessin(ImageDraw.Draw(g))
    c.alpha_composite(g.resize(c.size, Image.NEAREST))


def fils(c, de, a):
    """Les fils de mouvement : ils partent de chaque lame, a la place ou elle flottait, et filent se planter dans le heros
    (demande du proprietaire, 27/12/2026). `de` et `a` disent quelle part du trajet se voit."""
    hasard = random.Random(7)

    def dessin(d):
        for i, ton in enumerate(COULEURS):
            angle, loin, gros, (px, py) = PLACES[i]
            t = math.radians(angle)
            u, v = math.sin(t), -math.cos(t)
            for k in range(7):
                depart, arrivee = loin + gros * hasard.uniform(10, 270), hasard.uniform(4, 60)
                ecart, large = gros * (k - 3) * 14 + hasard.uniform(-5, 5), hasard.choice((1.2, 1.8, 3.4))
                retard, trou = hasard.uniform(0, .2), hasard.uniform(.25, .8)
                teinte = tr.BLANC if k == 3 else ton
                n = 30
                for m in range(round(n * min(1, de + retard)), round(n * a)):
                    if abs(m / n - trou) < .05:
                        continue
                    q = []
                    for x, cote in ((m / n, -1), ((m + 1) / n, -1), ((m + 1) / n, 1), (m / n, 1)):
                        l, w = depart + (arrivee - depart) * x, ecart * (1 - .75 * x) + cote * large * (.3 + 1.2 * x)
                        q.append(((HEROS[0] + px * x + l * u - w * v) / 2, (HEROS[1] + py * x + l * v + w * u) / 2))
                    d.polygon(q, fill=teinte + (255,))
    dessus(c, dessin)


def epees(c, apparues, flotte=0, plantees=False, casse=0):
    """Cinq lames d'ombre, une par lieu, un oeil dans la garde comme sur les ailes (demande du proprietaire, 27/12/2026).
    Elles naissent l'une apres l'autre et flottent loin du heros, pointees sur lui ; `plantees`, elles sont deja dans son
    corps : leur chute ne se voit pas, l'image d'impact et les fils la masquent. `casse` les eparpille."""
    d = ImageDraw.Draw(c)
    for i, (ton, lame) in enumerate(zip(COULEURS, LAMES)):
        age = apparues - i
        if age <= 0:
            continue
        angle, loin, gros, (px, py) = PLACES[i]
        t = math.radians(angle)
        u, v = math.sin(t), -math.cos(t)
        loin = -34 if plantees else loin + 5 * math.sin(flotte + i * 2.1)
        coupe = 0 if not plantees else 40              # la pointe est dans le corps : elle ne se voit pas
        hx, hy = HEROS[0] + (px if plantees else 0), HEROS[1] + (py if plantees else 0)

        def pose(points, long=0, travers=0):
            return [(hx + (loin + max(a, coupe) * gros + long) * u - (b * gros + travers) * v,
                     hy + (loin + max(a, coupe) * gros + long) * v + (b * gros + travers) * u) for a, b in points]

        def piece(points, fond=ENCRE, bord=3):
            q = pose(points)
            d.polygon(q, fill=fond + (255,))
            d.line(q + q[:2], fill=ton + (255,), width=bord, joint="curve")
        if casse:                                     # des eclats noirs bordes de lumiere, qui s'ecartent et maigrissent
            g = max(0, 1 - casse / 5)
            for k in range(7):
                a, b = 50 + 34 * k, (-1, 1, .3)[k % 3]
                q = pose([(a - 24 * g, 3), (a + 4, 11 * g), (a + 20 * g, -2), (a - 2, -9 * g)], casse * (6 + 5 * k), casse * 13 * b)
                d.polygon(q, fill=(ENCRE if k % 3 else ton) + (255,))
                d.line(q + q[:1], fill=ton + (255,), width=2)
            continue
        if age < 2:                                   # d'abord une fente de lumiere
            for l, teinte in ((5, ton), (2, tr.BLANC)):
                d.polygon(pose([(0, 0), (120, l), (270, 0), (120, -l)]), fill=teinte + (255,))
            continue
        gauche, droite = lame
        piece([(196, 5), (244, 4), (244, -4), (196, -5)])
        piece([(240, 0), (250, 10), (282, 0), (250, -10)])
        piece(gauche + [(a, -b) for a, b in reversed(droite)])
        # la fissure de lumiere, au coeur de la lame
        fente = [(a, (-1) ** k * 3) for k, a in enumerate(range(34, 176, 16))]
        d.line(pose(fente), fill=ton + (255,), width=5)
        d.line(pose(fente), fill=tr.BLANC + (255,), width=2)
        # la garde : deux cornes tournees vers la pointe, puis l'oeil
        piece([(180, 0), (184, 15), (172, 34), (142, 50), (178, 48), (198, 30), (208, 0), (198, -30), (178, -48), (142, -50), (172, -34), (184, -15)])
        d.polygon(pose([(193, 21), (184, 0), (193, -21), (202, 0)]), fill=tr.BLANC + (255,))
        d.polygon(pose([(193, 10), (186, 0), (193, -10), (200, 0)]), fill=ton + (255,))
        d.line(pose([(187, 0), (199, 0)]), fill=ENCRE + (255,), width=3)
        for a, b, l in ((262, 20, 5), (228, -24, 6), (292, -9, 4)):
            d.polygon(pose([(a - 2 * l, b), (a, b + l), (a + l, b), (a, b - l)]), fill=ENCRE + (255,))


def arc(c, fx, fy, de, a):
    """L'arc de l'epee qui monte : un fil par eclat, qui s'amincit vers l'arriere. Les angles partent du bas, par la gauche."""
    x, y = fx - 32, fy - 262

    def dessin(d):
        for i, ton in enumerate(COULEURS):
            r, debut, n = 144 + 25 * i, de + (4 - i) * 3, 26
            for k in range(n):
                q = []
                for t, cote in ((k / n, -1), ((k + 1) / n, -1), ((k + 1) / n, 1), (k / n, 1)):
                    g, l = math.radians(debut + (a - debut) * t), r + cote * 3.2 * t
                    q.append(((x - l * math.sin(g)) / 2, (y + l * math.cos(g)) / 2))
                d.polygon(q, fill=ton + (255,))
    dessus(c, dessin)


def traits(c, force):
    """Les traits de vitesse, du bord de l'ecran vers son centre."""
    hasard = random.Random(3 + force)

    def dessin(d):
        for i in range(46):
            t = math.tau * (i + hasard.uniform(-.35, .35)) / 46
            if math.sin(t) < 0 and abs(math.cos(t)) < .2:      # rien au-dessus du boss
                continue
            r = 1 / max(abs(math.cos(t)) / 990, abs(math.sin(t)) / 560)
            r1, r0, l = r + 60, r * hasard.uniform(.62, .86) - 40 * force, hasard.uniform(4, 11)
            x, y = 960, 540
            p = [(x + r0 * math.cos(t), y + r0 * math.sin(t)),
                 (x + r1 * math.cos(t) - l * math.sin(t), y + r1 * math.sin(t) + l * math.cos(t)),
                 (x + r1 * math.cos(t) + l * math.sin(t), y + r1 * math.sin(t) - l * math.cos(t))]
            d.polygon([(a / 2, b / 2) for a, b in p], fill=(COULEURS[i % 5] if i % 3 == 0 else ENCRE) + (255,))
    dessus(c, dessin)


def anneau(c, fx, age):
    """L'onde du choc, a plat sur le sol, qui s'ouvre et s'amincit."""
    r, l = 50 + 62 * age, max(0, 13 - 2 * age)

    def dessin(d):
        for i, ton in enumerate(COULEURS):
            for k in range(9):
                t = math.degrees(math.tau * (i * 9 + k) / 45)
                if (k + age) % 4:
                    d.arc([(fx - r) / 2, (CIBLE + 20 - r * .3) / 2, (fx + r) / 2, (CIBLE + 20 + r * .3) / 2], t, t + 8, fill=ton + (255,), width=max(1, l // 2))
    if l:
        dessus(c, dessin)


def lueur(c, x, y, force):
    """L'etoile au bout de l'epee : quatre longues branches, et entre elles les autres couleurs quand elle est grande."""
    r = 20 * force

    def dessin(d):
        for i, ton in enumerate(COULEURS[:4]) if force > 1.8 else ():
            t, l = math.tau * (i + .5) / 4, r * .62
            u, v = math.cos(t), math.sin(t)
            d.polygon([((x + a * u - b * v) / 2, (y + a * v + b * u) / 2) for a, b in ((l * .45, 0), (l * .7, 4), (l, 0), (l * .7, -4))], fill=ton + (255,))
        for k, ton in ((1, COULEURS[4]), (.66, tr.BLANC)):
            p = []
            for i in range(8):
                q = r * k * (.17 if i % 2 else 1.3 if i == 2 else 1)
                q = min(q, (y - 3) * k) if i == 6 else q     # la branche du haut s'arrete au bord de l'ecran
                p.append(((x + q * math.cos(math.tau * i / 8)) / 2, (y + q * math.sin(math.tau * i / 8)) / 2))
            d.polygon(p, fill=ton + (255,))
    dessus(c, dessin)


def geante(c, x, y):
    """L'image d'impact : le decor passe a l'encre, et l'etoile, au milieu, touche les quatre bords de l'ecran."""
    sombre = c.convert("L").point(lambda v: 255 if v < 78 else 0)
    c.paste(ENCRE + (255,), (0, 0, *c.size))
    c.paste((58, 48, 96, 255), (0, 0), sombre)

    def dessin(d):
        for i, ton in enumerate(COULEURS[:4]):
            t = math.tau * (i + .5) / 4
            u, v = math.cos(t), math.sin(t)
            d.polygon([((x + a * u - b * v) / 2, (y + a * v + b * u) / 2) for a, b in ((235, 0), (330, 26), (560, 0), (330, -26))], fill=ton + (255,))
        for marge, ton in ((16, COULEURS[4]), (0, tr.BLANC)):
            p = []
            for i in range(8):
                q = 170 + marge if i % 2 else (1000 if i % 4 == 0 else 640) + 5 * marge
                p.append(((x + q * math.cos(math.tau * i / 8)) / 2, (y + q * math.sin(math.tau * i / 8)) / 2))
            d.polygon(p, fill=ton + (255,))
    dessus(c, dessin)


def eclair(c):
    """Le flash, une seule image : le decor vire au blanc, les creatures a l'encre."""
    gris = c.convert("L").point(lambda v: 255 if v > 78 else 0)
    f = Image.new("RGBA", c.size, (255, 255, 255, 255))
    f.paste(ENCRE + (255,), (0, 0), gris.point(lambda v: 255 - v))
    c.paste(f, (0, 0))


def vue(plan):
    pose, ailes, _, effets, sprite, masque = plan
    if isinstance(pose, int):                        # une image de la montee : le masque a sa marge
        coeur, pied, k = mo.POSES[mo.IMAGES[pose][0]][:3]
        coeur, pied = tuple(v + mo.MARGE for v in coeur), pied + mo.MARGE
    else:
        coeur, pied, k = POSES[pose]
    f, choc = effets.get("fils"), effets.get("choc")

    def derriere(c, fx, fy):
        if effets.get("geante"):
            geante(c, c.width // 2, c.height // 2)
        if effets.get("arc"):
            arc(c, fx, fy, *effets["arc"])

    def devant(c, fx, fy):
        if effets.get("flash"):
            eclair(c)
        if f:
            fils(c, *f)
        if choc is not None:
            anneau(c, fx, choc)
            if choc < 6:
                fr.impact(c, fx, CIBLE, choc)
        if effets.get("epees"):
            epees(c, *effets["epees"])
        if effets.get("lueur"):
            lueur(c, fx - (4 if isinstance(pose, int) else 12), 36, effets["lueur"])
    im, _ = pf.arene(sprite, masque, coeur, pied, 330 / 1449 / k, ailes, derriere, devant)
    dx, dy = effets.get("secousse", (0, 0))
    t = im.copy()                                    # les bords decouverts gardent l'image fixe
    t.paste(im, (dx, dy))
    if effets.get("traits"):                         # poses apres la secousse : ils tiennent au bord de l'ecran
        t = t.convert("RGBA")
        traits(t, effets["traits"])
    return t.convert("RGB")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as dossier:
        mo.tout(dossier)
        sprites = {}
        for n in POSES:
            ombre, corps = (im for _, im in read_layers(BASE + n + ".aseprite", "attaque_" + n))
            sprites[n] = Image.alpha_composite(ombre, corps), BASE + n + "_masque.png"
        for i in range(len(mo.IMAGES)):
            nom = os.path.join(dossier, f"montee_{i}")
            with Image.open(nom + ".png") as im:
                sprites[i] = im.convert("RGBA"), nom + "_masque.png"
        plans = [(p[0], p[1], p[2], p[3] if len(p) > 3 else {}, *sprites[p[0]]) for p in FILM]
        with multiprocessing.Pool(6) as salle:
            f = salle.map(vue, plans, chunksize=1)
    f[0].save(sys.argv[1], save_all=True, append_images=f[1:], duration=[p[2] for p in FILM], loop=0, lossless=True, method=1)
