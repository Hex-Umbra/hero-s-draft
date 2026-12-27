"""Le Premier Heros transforme, l'attaque a l'epee avec ses vrais sprites : le repos, la preparation, la frappe.

    python creature_premier_heros_attaque.py <attaque.webp>

L'epee monte par l'exterieur (creature_premier_heros_montee.py) pendant que les ailes s'ouvrent, puis se tient,
une etoile a sa pointe ; geante le temps d'une image, elle annonce le coup. La frappe tombe d'un trait : des fils de mouvement aux cinq
couleurs, un flash d'une image, puis une secousse qui s'eteint, un anneau au sol et des eclats.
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
CIBLE = 640                                          # la rangee ou le coup touche le heros

# pose, ouverture des ailes, duree, et les effets : arc de l'epee (de, a), lueur a la pointe, fils (de, a), traits de vitesse,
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
FILM[-1][3]["lueur"] = 1.2                           # l'epee arrive en haut : l'etoile s'allume
FILM += [("preparation", o, d, dict(lueur=e)) for o, d, e in ETOILE]
FILM += [("preparation", 1.1, GEANTE, dict(geante=True)),
         ("frappe", -.1, 40, dict(fils=(0, .8), traits=1)),
         ("frappe", -.45, 50, dict(fils=(0, 1), traits=2, flash=1, choc=0)),
         ("frappe", -.45, 140, dict(fils=(.1, 1), traits=1, choc=1, secousse=(0, 22))),
         ("frappe", -.45, 40, dict(fils=(.35, 1), choc=2, secousse=(-11, -16))),
         ("frappe", -.45, 40, dict(fils=(.6, 1), choc=3, secousse=(9, 12))),
         ("frappe", -.45, 40, dict(fils=(.8, 1), choc=4, secousse=(-6, -8))),
         ("frappe", -.45, 40, dict(choc=5, secousse=(4, 5))), ("frappe", -.45, 40, dict(choc=6, secousse=(-2, -3))),
         ("frappe", -.45, 40, dict(choc=7, secousse=(0, 2))), ("frappe", -.45, 750), ("transforme", -.2, 80)]


def dessus(c, dessin):
    """Un effet dessine a demi-taille puis double : ses bords restent en pixels francs."""
    g = Image.new("RGBA", (c.width // 2, c.height // 2), (0, 0, 0, 0))
    dessin(ImageDraw.Draw(g))
    c.alpha_composite(g.resize(c.size, Image.NEAREST))


def fils(c, fx, fy, de, a, devant):
    """Les fils de mouvement : ils partent serres du haut de l'epee levee et s'ouvrent en venant vers le joueur."""
    hasard = random.Random(7)

    def dessin(d):
        for i in range(26):
            e, y0, y1 = (i - 12.5) / 12.5 + hasard.uniform(-.05, .05), hasard.uniform(20, 170), hasard.uniform(40, 190)
            gros, retard, trou = hasard.choice((.7, .9, 1.7)), hasard.uniform(0, .3), hasard.uniform(.3, .9)
            ton = tr.BLANC if i % 6 == 5 else COULEURS[i * 5 // 26]
            if (i in (3, 8, 18, 23)) != devant:            # peu de fils devant, et aucun sur le corps ni la lame
                continue
            n = 44
            for k in range(round(n * min(1, de + retard)), round(n * a)):
                if abs(k / n - trou) < .05:
                    continue
                q = []
                for u, cote in ((k / n, -1), ((k + 1) / n, -1), ((k + 1) / n, 1), (k / n, 1)):
                    x = fx + e * (16 + 250 * u ** 1.9)
                    y = y0 + (fy + y1 - y0) * u ** 1.25
                    q.append(((x + cote * gros * (.3 + 1.7 * u)) / 2, y / 2))
                d.polygon(q, fill=ton + (255,))
    dessus(c, dessin)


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
        if f:
            fils(c, fx, fy, *f, False)

    def devant(c, fx, fy):
        if effets.get("flash"):
            eclair(c)
        if f:
            fils(c, fx, fy, *f, True)
        if choc is not None:
            anneau(c, fx, choc)
            if choc < 6:
                fr.impact(c, fx, CIBLE, choc)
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
