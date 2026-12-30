"""La transformation du Premier Heros (M125), une fois les cinq fils branches.

    python creature_premier_heros_transformation.py <dossier> [--pierres]   (transformation.webp ; --pierres, son siege vide)

Les fils se tendent et il releve la tete ; ils l'arrachent a ses pierres, qui restent au sol ; cinq decharges descendent
une par une, et chacune ouvre une fissure de sa couleur ; la derniere image d'impact le transforme et pulverise les pierres ;
il redescend lentement, comme au reveil.
"""
import argparse
import colorsys
import math
import multiprocessing
import os
import random

from PIL import Image, ImageChops, ImageDraw

import creature_arc as arc
import creature_premier_heros as ph
import creature_premier_heros_ailes as ai
import creature_premier_heros_attaque as at
import creature_premier_heros_bouclier as bo
import creature_premier_heros_etourdi as et
import creature_premier_heros_fils as fl
import creature_premier_heros_frappe as fr
import creature_premier_heros_reveil as rv
import creature_premier_heros_souleve as so
import creature_premier_heros_souleve_figure as sf
import creature_premier_heros_transforme as tr
import decor_controle as dc
import decor_gabarit as dg
from aseprite_io import read_layers

# les pierres visibles sous lui, dans la figure assise (premier_heros_assis_figure.png)
PIERRES = [[(120, 850), (200, 800), (232, 815), (226, 880), (218, 975), (196, 985), (120, 960)],
           [(90, 1110), (150, 1030), (222, 1020), (232, 1080), (238, 1160), (222, 1200), (180, 1222), (90, 1222)],
           [(452, 1200), (478, 1136), (512, 1134), (528, 1160), (528, 1274), (440, 1286)], [(564, 1160), (590, 1160), (590, 1196), (566, 1200)],
           [(562, 1262), (578, 1240), (604, 1186), (636, 1184), (676, 1196), (684, 1282), (562, 1290)],
           [(818, 1240), (822, 1196), (870, 1188), (896, 1240), (890, 1268), (852, 1266)], [(922, 1160), (1000, 1150), (1090, 1170), (1090, 1225), (1040, 1244), (1000, 1236), (960, 1212)]]
# les rochers de son siege, qu'il cachait : centre, demi-largeur, demi-hauteur, graine, du fond vers l'avant
ROCHERS = [(62, 176, 27, 25, 4), (160, 182, 28, 22, 9), (112, 172, 36, 28, 2), (28, 210, 20, 25, 5), (188, 218, 26, 19, 8),
           (66, 217, 29, 24, 1), (150, 219, 29, 23, 6), (108, 222, 27, 20, 3), (84, 235, 11, 7, 7), (132, 236, 13, 7, 10)]
# quand les fils l'arrachent, les trois du fond s'eboulent : leur nouveau centre
EBOULES = [(48, 214), (172, 212), (112, 207)]
GRIS = ((14, 14, 17), (40, 40, 44), (62, 62, 66), (86, 87, 91), (118, 120, 124), (156, 158, 160))
YEUX = ((527, 246), (580, 246))
COEUR = (130, 88)                                    # le coeur de l'etoile, dans le sprite cambre
SOL = 76                                             # la hauteur ou ils le tiennent


def rocher(im, cx, cy, rx, ry, graine):
    """Un rocher a facettes, eclaire du haut a gauche, cerne d'encre."""
    r = random.Random(graine)
    bord = [(cx + rx * math.cos(g) * k, cy + ry * math.sin(g) * k) for g, k in ((math.tau * (j + r.uniform(-.25, .25)) / 9, r.uniform(.86, 1.06)) for j in range(9))]
    m = cx + r.uniform(-.25, .15) * rx, cy - r.uniform(.1, .3) * ry      # l'arete ou les facettes se rejoignent
    z = Image.new("L", im.size, 0)
    ImageDraw.Draw(z).polygon(bord, fill=255)
    t = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(t)
    for p, q in zip(bord, bord[1:] + bord[:1]):
        nx, ny = (p[0] + q[0]) / 2 - m[0], (p[1] + q[1]) / 2 - m[1]
        clair = (-.45 * nx / rx - ny / ry) / 1.1
        d.polygon([m, p, q], fill=GRIS[4 if clair > .62 else 3 if clair > .25 else 2 if clair > -.35 else 1] + (255,))
        if clair > .3:
            d.line([(p[0] * .93 + m[0] * .07, p[1] * .93 + m[1] * .07), (q[0] * .93 + m[0] * .07, q[1] * .93 + m[1] * .07)], fill=GRIS[5] + (255,))
    for _ in range(int(rx * ry / 24)):               # le grain
        x, y = round(cx + r.uniform(-.9, .9) * rx), round(cy + r.uniform(-.8, .9) * ry)
        if z.getpixel((min(im.width - 1, max(0, x)), min(im.height - 1, max(0, y)))):
            c = t.getpixel((x, y))[:3]
            k = max(1, min(4, GRIS.index(c) + r.choice((-1, 1)))) if c in GRIS else 2
            d.line([(x, y), (x + r.randint(1, 4), y)], fill=GRIS[k] + (255,))
    x, y = m                                         # une fente part de l'arete
    while rx > 15 and y < cy + ry * .6:
        n = x + r.uniform(-3, 4), y + r.uniform(3, 6)
        d.line([(x, y), n], fill=GRIS[0] + (255,))
        x, y = n
    t.putalpha(z)
    ImageDraw.Draw(t).line(bord + [bord[0]], fill=GRIS[0] + (255,), width=2)
    im.alpha_composite(t)


def preparer():
    """Le corps assis sans ses pierres, sa tete, le siege vide, et les deux poses soulevees, fissures a part ; puis, par pose,
    l'axe du corps et les attaches des fils, et le coeur du corps cambre."""
    assis = dc.flat(os.path.join(fr.DOSSIER, "premier_heros_assis.aseprite"), "transfo_assis")
    b, s = so.source().getchannel("A").getbbox(), assis.getchannel("A").getbbox()

    def place(p):
        return s[0] + (p[0] - b[0]) * (s[2] - s[0]) / (b[2] - b[0]), s[1] + (p[1] - b[1]) * (s[3] - s[1]) / (b[3] - b[1])
    z = Image.new("L", assis.size, 0)
    for p in PIERRES:
        ImageDraw.Draw(z).polygon([place(q) for q in p], fill=255)
    corps = Image.new("RGBA", assis.size, (0, 0, 0, 0))
    for nom, c in read_layers(os.path.join(fr.DOSSIER, "premier_heros_assis.aseprite"), "transfo_assis_calques"):
        if nom != "Ombre":
            corps.alpha_composite(c)
    corps.putalpha(ImageChops.subtract(corps.getchannel("A"), z))
    sieges = []
    for k in (0, .25, .65, 1):
        siege = Image.new("RGBA", assis.size, (0, 0, 0, 0))
        b0 = 176 + 34 * k
        ImageDraw.Draw(siege).polygon([(50, b0), (175, b0 + 2), (200, 220), (180, 238), (40, 236), (30, 214)], fill=GRIS[0] + (255,))
        for (cx, cy, *q), (ex, ey) in zip(ROCHERS, EBOULES + [q[:2] for q in ROCHERS[3:]]):
            rocher(siege, cx + (ex - cx) * k, cy + (ey - cy) * k, *q)
        sieges.append(siege)
    tete = Image.new("L", assis.size, 0)
    ImageDraw.Draw(tete).polygon([place(q) for q in so.PIECES["tete"][0]], fill=255)
    t = corps.copy()
    t.putalpha(ImageChops.darker(corps.getchannel("A"), tete))
    cambre = read_layers(sf.fichier("cambre", "sprite.aseprite").replace("_sprite", ""), "transfo_cambre")
    return dict(entier=assis, assis=corps, tete=t, yeux=[tuple(round(v) for v in place(q)) for q in YEUX], sieges=sieges,
                souleve=dc.flat(sf.fichier("souleve", "sprite.aseprite").replace("_sprite", ""), "transfo_souleve"), cambre=cambre,
                axes=dict(sf.MILIEU, assis=fl.AXE), attaches=dict(sf.ATTACHES, assis=fl.ASSIS), coeur=COEUR)


def fendu(calques, n):
    """Le corps cambre, les fissures des `n` premiers lieux ouvertes, dans l'ordre des decharges."""
    im = Image.new("RGBA", calques[0][1].size, (0, 0, 0, 0))
    for nom, c in calques:
        if nom == "Fissures":
            c = c.copy()
            p = c.load()
            for y in range(c.height):
                for x in range(c.width):
                    if p[x, y][3]:
                        t, s, _ = colorsys.rgb_to_hsv(*(v / 255 for v in p[x, y][:3]))
                        i = min(range(5), key=lambda i: min(abs(t - rv.TEINTES[i]), 1 - abs(t - rv.TEINTES[i])))
                        if (fl.ORDRE.index(i) >= n) if s > .25 else n == 0:
                            p[x, y] = (0, 0, 0, 0)
        im.alpha_composite(c)
    return im


def decharge(c, pts, ton, s):
    """La decharge qui descend le long d'un fil : une comete, sa pointe blanche et sa longue trainee."""
    def dessin(d):
        for large, teinte in ((5, ton), (2.6, tr.BLANC)):
            for j in range(60, -1, -1):
                k = s * fl.N - j * .3
                if k >= 0:
                    a, b = pts[min(fl.N, int(k))], pts[min(fl.N, int(k) + 1)]
                    x, y = a[0] + (b[0] - a[0]) * (k % 1), a[1] + (b[1] - a[1]) * (k % 1)
                    r = large * (1 - j / 61) ** 1.4 * (.6 if j < 2 else 1)
                    d.rectangle([round(x / 2 - r), round(y / 2 - r), round(x / 2 + r), round(y / 2 + r)], fill=teinte + (255,))
    at.dessus(c, dessin)


def debris(c, x, y, age):
    """Les pierres pulverisees s'ecartent du choc."""
    r = random.Random(3)

    def dessin(d):
        for _ in range(34):
            g, v, t, w = r.uniform(-math.pi, 0), r.uniform(30, 62), r.uniform(4, 15) * max(0, 1 - age / 9), r.random() * 6
            px, py = x + math.cos(g) * v * (age + 1) * 1.3, min(y + 14, y - 40 + math.sin(g) * v * (age + 1) * .8 + 5.5 * age * age)
            if t > 1:
                pts = [((px + t * math.cos(w + age * .5 + k * 1.57)) / 2, (py + t * .8 * math.sin(w + age * .5 + k * 1.57)) / 2) for k in range(4)]
                d.polygon(pts, fill=GRIS[r.choice((1, 2, 3, 4))] + (255,), outline=GRIS[0] + (255,))
    at.dessus(c, dessin)


# pose, hauteur, duree, effets : tete (pixels), yeux, sol (objet, x, y depuis les pieds), dx, tremble, decharge (rang, place), touche (rang, age), fissures, coeur, gloire, secousse
FILM = [("assis", 0, 60, {}) for _ in range(8)]
FILM += [("assis", 0, 60, dict(dx=(-1, 1)[k % 2])) for k in range(4)]                                  # les fils tirent
FILM += [("assis", 0, 90, dict(tete=1)), ("assis", 0, 90, dict(tete=2)), ("assis", 0, 90, dict(tete=3, yeux=1)), *[("assis", 0, 75, dict(tete=3, yeux=1)) for _ in range(7)]]
FILM += [("assis", h, 55, dict(tete=3, yeux=1, dx=(-1, 1)[k % 2])) for k, h in enumerate((1, 3, 2, 5, 4, 7))]
FILM += [("souleve", 24, 45, dict(eboule=0, poussiere=0, secousse=(0, -8))), ("souleve", 60, 45, dict(eboule=1, poussiere=1, secousse=(0, 5))), ("souleve", 86, 55, dict(eboule=2, poussiere=2, secousse=(0, -2)))]
FILM += [("souleve", SOL + round(8 * math.exp(-k / 5) * math.cos(k * .9)), 80, dict(dx=round(3 * math.sin(k * .55) * math.exp(-k / 14)), **(dict(poussiere=3 + k) if k < 4 else {}))) for k in range(16)]
for rang, (trajet, tenue, ms) in enumerate(((5, 7, 60), (4, 5, 55), (4, 4, 50), (3, 3, 50), (3, 3, 45))):
    monte = SOL + 3 * rang
    FILM += [("cambre" if rang else "souleve", monte, ms, dict(decharge=(rang, (k + 1) / trajet), fissures=rang, coeur=.5 * rang, gloire=.09 * rang)) for k in range(trajet)]
    FILM += [("cambre", monte + (5, 7, 5, 4, 3, 3, 3)[k], ms, dict(touche=(rang, k), fissures=rang + 1, coeur=(1.9, 1.3, .9)[min(2, k)] + .3 * rang, gloire=.09 * (rang + 1),
              secousse=((4 + rang, -3 - rang), (-3 - rang, 2 + rang), (2, 0), (-1, 0), (0, 0), (0, 0), (0, 0))[k])) for k in range(tenue)]
# tout converge : les cinq fils decharges a la fois, le coeur enfle
FILM += [("cambre", SOL + 13 + k // 2, 50, dict(toutes=((k * .34) % 1, (k * .34 + .5) % 1), fissures=5, coeur=2.4 + .75 * k, gloire=.45 + .04 * k, dx=(-1, 1)[k % 2], secousse=((-1) ** k * (2 + k // 2), k % 3 - 1))) for k in range(10)]
FILM += [("impact", 0, 150, {}), ("eclair", SOL + 17, 50, {})]
# la forme transformee, suspendue puis posee par les fils, comme au reveil
HAUT = 58
FILM += [("apres", 0, ms, ("debout", HAUT + h - 44, -.8 - .06 * (j % 3), 5, ms, dict(fils=(0, 1), balance=b, divin=v, **(dict(coeur=2.4 - .5 * j) if j < 3 else {}),
          **(dict(secousse=((9, -7), (-6, 5), (4, -2), (-2, 1))[j]) if j < 4 else {})))) for j, (h, b, ms, v) in enumerate(rv.SUSPENDU + rv.SUSPENDU[3:])]
FILM += [("apres", 0, rv.PAS, ("debout", round(HAUT * (1 - d)), -.8 + .3 * d, 5, rv.PAS, dict(fils=(0, 1), balance=round(2 * math.sin(3 * d)), divin=1 - .8 * d)))
         for d in ((1 - math.cos(math.pi * j / 16)) / 2 for j in range(1, 16))]
FILM += [("apres", 0, p[4], p) for p in rv.FILM[-8:]]


def vue(plan):
    i, (pose, haut, _, e), art, debout, age = plan
    if pose == "apres":
        im = rv.vue((i, e, debout, None)).convert("RGBA")
        fx, fy = arc.feet(2)
        if age < 9:
            debris(im, fx, fy, age)
        return im.convert("RGB")
    c, fx, fy = rv.fond_et_pieds()
    quoi = pose if pose in ("assis", "souleve") else "cambre"
    attaches, axe, tete = art["attaches"][quoi], art["axes"][quoi], e.get("tete", 0)
    if pose == "assis":
        corps = art["assis" if haut else "entier"].copy()
        if tete:
            corps.alpha_composite(art["tete"], (0, 0), (0, tete))
        for x, y in art["yeux"] if e.get("yeux") else ():
            ImageDraw.Draw(corps).line([(x - 1, y - tete), (x + 1, y - tete)], fill=tr.BLANC + (255,))
    else:
        corps = art["souleve"] if pose == "souleve" else fendu(art["cambre"], e.get("fissures", 5))
    ox, oy = fx - axe + e.get("dx", 0), fy - haut - (corps.height - (13 if pose == "assis" else ai.MARGE))
    fils = [fl.branche(k, (ox + x, oy + y)) for k, (x, y) in enumerate(attaches)]
    coeur = ox + art["coeur"][0], oy + art["coeur"][1]
    if e.get("gloire"):
        rv.gloire(c, fx, coeur[1], e["gloire"], i)
    if haut:                                         # ce qu'il laisse au sol
        if "sieges" in art:
            s = art["sieges"][0 if pose == "assis" else e.get("eboule", 3)]
            rv.pose(c, s, fx - art["axes"]["assis"], fy - (s.height - 13))
        for nom, x, y in e.get("sol", ()):
            rv.pose(c, art["objets"][nom], fx + x, fy + y)
    fl.dessiner(c, fils, i * .25)
    if "decharge" in e:
        k = fl.ORDRE[e["decharge"][0]]
        decharge(c, fils[k], at.COULEURS[k], e["decharge"][1])
    for q in e.get("toutes", ()):
        for k in range(5):
            decharge(c, fils[k], at.COULEURS[k], q)
    if "touche" in e:
        k, t = fl.ORDRE[e["touche"][0]], e["touche"][1]
        corps = fl.teindre(corps, attaches[k], at.COULEURS[k], max(0, 1 - .22 * t), 46)
        if t < 4:
            fl.eclat(c, (ox + attaches[k][0], oy + attaches[k][1]), at.COULEURS[k], t)
    rv.pose(c, corps, ox, oy)
    if "poussiere" in e:
        et.poussiere(c, fx, fy, e["poussiere"])
    if e.get("coeur"):
        at.lueur(c, *coeur, e["coeur"])
    if pose == "impact":
        arc.hero(c, ph.HEROS)
        at.geante(c, 960, 540)
        return c.convert("RGB")
    if pose == "eclair":
        arc.hero(c, ph.HEROS)
        at.eclair(c)
        return c.convert("RGB")
    return rv.fini(c, e, False)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier")
    ap.add_argument("--pierres", action="store_true")
    a = ap.parse_args()
    art = preparer()
    if a.pierres:
        vues = art["sieges"][0], art["sieges"][3], art["assis"]
        o = Image.new("RGBA", (vues[0].width * 3, 256), (200, 204, 212, 255))
        for k, v in enumerate(vues):
            o.alpha_composite(v, (v.width * k, 0))
        o.resize((o.width * 3, o.height * 3), Image.NEAREST).convert("RGB").save(os.path.join(a.dossier, "transfo_pierres.png"))
        raise SystemExit
    debout = tuple(im for _, im in read_layers(ai.SPRITE, "transfo_debout"))
    premier = next(k for k, p in enumerate(FILM) if p[0] == "apres")
    with multiprocessing.Pool(6) as salle:
        film = salle.map(vue, [(k, p, art, debout, k - premier) for k, p in enumerate(FILM)], chunksize=1)
    bo.ecrire(os.path.join(a.dossier, "transformation.webp"), film, [p[2] for p in FILM])
    print(len(FILM), "images,", sum(p[2] for p in FILM), "ms")
