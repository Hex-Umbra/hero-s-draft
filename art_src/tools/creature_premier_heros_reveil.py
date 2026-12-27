"""Le Premier Heros transforme se releve, a la fin de son etourdissement (M117).

    python creature_premier_heros_reveil.py <dossier> [--pose]     (reveil.webp, reveil_cocon.webp ; --pose, le sprite a genoux qui se rallume)

Ce n'est pas lui qui se releve : le Recommencement le remet debout. Ses fils se retendent, la lumiere redescend, chaque
lieu rallume ses fissures, son eclat d'epee et son aile, puis le coeur ; les fils le tirent en l'air comme une marionnette
et le reposent lentement. Sous le bouclier, c'est le cocon entier qui se dresse.
"""
import argparse
import colorsys
import functools
import math
import multiprocessing
import os

from PIL import Image, ImageDraw

import creature_arc as arc
import creature_premier_heros as ph
import creature_premier_heros_ailes as ai
import creature_premier_heros_attaque as at
import creature_premier_heros_bouclier as bo
import creature_premier_heros_etourdi as et
import creature_premier_heros_frappe as fr
import creature_premier_heros_transforme as tr
import decor_controle as dc
import decor_gabarit as dg
from aseprite_io import read_layers

TEINTES = [colorsys.rgb_to_hsv(*(v / 255 for v in c))[0] for c in at.COULEURS]
VIOLET = 4


def allume(im, lieux, coeur=False):
    """Le sprite a genoux, les fissures et les eclats d'epee des premiers `lieux` rallumes, puis le coeur."""
    im = im.copy()
    px, (cx, cy) = im.load(), et.COEUR_G
    for y in range(im.height):
        for x in range(im.width):
            r, v, b, a = px[x, y]
            if a < 255:
                continue
            t, s, w = colorsys.rgb_to_hsv(r / 255, v / 255, b / 255)
            if s > .34 and w > .2:
                i = min(range(5), key=lambda i: min(abs(t - TEINTES[i]), 1 - abs(t - TEINTES[i])))
                if i in (1, VIOLET):                 # la grille a rapproche ces deux tons : leur place les distingue
                    i = VIOLET if (x > cx and y < 150) or y > 192 or x > 100 else 1
                if i < lieux:
                    if i == VIOLET:
                        r, v, b = (round(q * w * .56 + f * .44) for q, f in zip(at.COULEURS[VIOLET], (30, 32, 40)))
                    px[x, y] = tuple(min(255, max(0, round((c - .5 * f) / .5 * 1.05))) for c, f in zip((r, v, b), (30, 32, 40))) + (255,)
            elif coeur and math.hypot(x - cx, y - cy) < 8 and .26 < w < .6:
                px[x, y] = tr.BLANC + (255,)
    return im


# les ailes d'un seraphin, tendues vers le haut et les cotes (demande du proprietaire, 27/12/2026) ; dans l'ordre des VARIANTES
DIVINES = [((0, -10), (-16, -84), (18, -146), (0, -214)), ((-12, -8), (-66, -34), (-172, -62), (-186, -208)), ((12, -8), (66, -34), (172, -62), (186, -208)),
           ((-10, 10), (-90, 34), (-238, 34), (-292, -92)), ((10, 10), (90, 34), (238, 34), (292, -92))]


@functools.lru_cache(2)
def ailes(k, lieux, divin=0):
    """Les ailes, d'a terre (1) au manteau (0), puis en eventail (-1) ; celles des premiers `lieux` ont repris vie.
    `divin` les tend vers le haut et les cotes."""
    im = Image.new("RGBA", (ai.L, ai.H), (0, 0, 0, 0))
    for i, (a, b, t, d) in enumerate(zip(ai.VARIANTES["manteau"], ai.VARIANTES["eventail"], et.TERRE, DIVINES)):
        vit = at.COULEURS.index(a[0]) < lieux
        p = bo.mele(bo.mele(a[1:5], t if k > 0 else b[1:5], abs(k)), d, divin)
        if k == 1 and vit:                           # elle tressaille en se rallumant
            p = [p[0], (p[1][0], p[1][1] - 10), (p[2][0], p[2][1] - 16), (p[3][0], p[3][1] - 9)]
        im.alpha_composite(ai.aile(a[0] if vit else ai.mele(a[0], (70, 74, 88), .6), *p, bo.mele(a[5], b[5], max(0, -k)) + 6 * divin, a[6], a[7], 11 + 7 * i, None, not vit))
    return im


def gloire(c, x, y, force, tour):
    """La lumiere derriere lui : l'arene s'assombrit, des rayons tournent lentement, un nimbe aux cinq couleurs se referme."""
    c.alpha_composite(Image.new("RGBA", c.size, at.ENCRE + (round(105 * force),)))

    def rayons(d):
        for k in range(20):
            t, l, g = math.tau * (k + tour * .12) / 20, (900, 560)[k % 2] * force, (.075, .045)[k % 2]
            pts = [(0, 0), (.45, -g), (1, 0), (.45, g)]     # chaque rayon s'elargit, puis finit en pointe
            d.polygon([((x + l * q * math.cos(t + e)) / 2, (y + l * q * math.sin(t + e)) / 2) for q, e in pts], fill=(255, 246, 220, (84, 54)[k % 2]))
    at.dessus(c, rayons)

    def nimbe(d):
        hy = y - 52                                  # autour de la tete
        for i, ton in enumerate(at.COULEURS):
            t = 72 * i - 90 + 6 * tour
            for r, l, teinte in ((84, 5, tr.BLANC), (84, 2, ton), (70, 1, ton)):
                d.arc([(x - r) / 2, (hy - r) / 2, (x + r) / 2, (hy + r) / 2], t, t + 62 * force, fill=teinte + (255,), width=l)
            a = math.radians(t + 67)
            for r0, r1, g, teinte in ((86, 112, 5, tr.BLANC), (88, 106, 3, ton)):
                d.polygon([((x + r1 * math.cos(a)) / 2, (hy + r1 * math.sin(a)) / 2)] +
                          [((x + r0 * math.cos(a) + e * g * math.sin(a)) / 2, (hy + r0 * math.sin(a) - e * g * math.cos(a)) / 2) for e in (-1, 1)], fill=teinte + (255,))
    if force > .5:
        at.dessus(c, nimbe)


def onde(c, x, y, age):
    """L'onde aux cinq couleurs, a plat au sol, quand ses pieds le touchent."""
    r, l = 70 + 74 * age, max(0, 13 - 2 * age)

    def dessin(d):
        for k in range(45):
            if (k + age) % 4:
                t = 8 * k
                d.arc([(x - r) / 2, (y - r * .24) / 2, (x + r) / 2, (y + r * .24) / 2], t, t + 8, fill=at.COULEURS[k // 9] + (255,), width=max(1, l // 2))
    if l:
        at.dessus(c, dessin)


# suspendu au bout des fils (demande du proprietaire, 27/12/2026) : hauteur, balancement, duree, et les ailes qui se tendent
# vers le ciel
SUSPENDU = [(46, 0, 60, .3), (45, 1, 55, .7), (44, 3, 60, 1.07), (42, 4, 110, 1), (43, 3, 110, .97), (45, -1, 110, 1), (44, -3, 110, .97), (43, -2, 110, 1), (44, 0, 110, .98)]
# puis ils le reposent lentement (demande du proprietaire, 27/12/2026) : la part de la descente, qui part et finit en douceur
DESCENTE = [(1 - math.cos(math.pi * j / 12)) / 2 for j in range(1, 12)]
PAS = 75

# figure, hauteur au-dessus du sol, ailes, lieux rallumes, duree, et les effets : fils (mou, force), coeur, balance, divin, onde, poussiere, secousse
FILM = [("genou", round((1 - math.cos(math.tau * k / 6)) * .95), 1, 0, 130, dict(fils=(1, 0))) for k in range(6)]
FILM += [("genou", 0, 1, 0, 50, dict(fils=(.5, 0))), ("genou", 2, 1, 0, 60, dict(fils=(0, 0), secousse=(5, -5))), ("genou", 1, 1, 0, 60, dict(fils=(.04, 0), secousse=(-2, 2)))]
FILM += [("genou", 0, 1, 0, 70, dict(fils=(0, 1)))] * 2
FILM += [("genou", 1 - j, 1, n, 55, dict(fils=(0, 1))) for n in range(1, 6) for j in range(2)]
FILM += [("genou", 1, 1, 5, 60, dict(fils=(0, 1), coeur=2.2)), ("genou", 2, 1, 5, 90, dict(fils=(0, 1), coeur=1.4))]
FILM += [("plie", 0, .55, 5, 50, dict(fils=(0, 1), poussiere=1)), ("debout", 20, .1, 5, 50, dict(fils=(0, 1), poussiere=2)), ("debout", 40, -.4, 5, 60, dict(fils=(0, 1), poussiere=3)),
         *(("debout", h, -.8 - .06 * (j % 3), 5, ms, dict(fils=(0, 1), balance=b, divin=v, **(dict(coeur=1.2) if j < 2 else {}))) for j, (h, b, ms, v) in enumerate(SUSPENDU)),
         *(("debout", round(44 * (1 - d)), -.8 + .3 * d, 5, PAS, dict(fils=(0, 1), balance=round(2 * math.sin(3 * d)), divin=1 - .8 * d)) for d in DESCENTE)]
# ses pieds touchent le sol : l'onde part sans secousse, les fils se relachent
FILM += [("debout", 0, -.5 + .1 * min(5, j), 5, 60, dict(fils=(.05 * j, 0), divin=max(0, .15 - .05 * j), onde=j, **(dict(poussiere=3 + j) if j < 4 else {}))) for j in range(7)]
FILM += [("debout", 0, 0, 5, 900)]


def fond_et_pieds():
    return dg.load(ph.DECOR).convert("RGBA"), *arc.feet(2)


def pose(c, im, x, y):
    c.alpha_composite(im, (x, max(0, y)), (0, max(0, -y)))


def fini(c, e, invoques):
    if invoques:
        ph.invoque(c, "gobelin", 1)
        ph.invoque(c, "squelette", 3)
    arc.hero(c, ph.HEROS)
    t = c.copy()
    t.paste(c, e.get("secousse", (0, 0)))
    return t.convert("RGB")


def vue(plan):
    """A decouvert : ses invoques sont morts."""
    i, (nom, haut, k, lieux, _, *reste), (ombre, corps), genou = plan
    e = reste[0] if reste else {}
    c, fx, fy = fond_et_pieds()
    if "onde" in e:
        onde(c, fx, fy - 4, e["onde"])
    if nom == "genou":
        p, x, y = et.respire(allume(genou, lieux, "coeur" in e), haut), fx - 5 - et.COEUR_G[0], fy - (genou.height - ai.MARGE - 1)
        dos = y + et.COEUR_G[1] - haut
    elif nom == "plie":
        p, x, y = et.plie(True), round(fx - (512 + fr.OX) * fr.ECHELLE), round(fy + 1 - (fr.SOL + 7 + fr.OY) * fr.ECHELLE)
        dos = round(fy - (fr.SOL - 395 - 170) * fr.ECHELLE)
    else:
        p, x, y = corps, fx - corps.width // 2, fy - (corps.height - ai.MARGE - 1) - haut
        dos = y + ai.DOS[1]
    bx, divin = e.get("balance", 0), e.get("divin", 0)
    x += bx
    if divin:
        gloire(c, fx - 5 + bx, dos, min(1, divin), i)
    if nom != "genou":                               # l'ombre reste au sol quand il s'eleve
        pose(c, ombre, fx - ombre.width // 2, fy - (ombre.height - ai.MARGE - 1))
    pose(c, ailes(k, lieux, divin), fx - 5 + bx - ai.RX, dos - ai.RY)
    if "fils" in e:
        et.fils(c, et.noeuds(nom, x, y, haut if nom == "genou" else 0), *e["fils"], -i)     # la lumiere redescend vers lui
    pose(c, p, x, y)
    if "poussiere" in e:
        et.poussiere(c, fx, fy, e["poussiere"])
    if "coeur" in e:
        at.lueur(c, fx - 5 + bx, dos + (0 if nom == "genou" else 14), e["coeur"])
    return fini(c, e, False)


# sous le bouclier : le cocon dresse (0 a genoux, 1 debout), hauteur, souffle, eclat, place dans la boucle, duree, effets
COCON = [(0, 0, .03 * math.sin(math.tau * k / 24), 0, k / 24, 90, dict(fils=(0, 0))) for k in range(16, 24)]
COCON += [(0, 0, -.06, 0, 0, 60, dict(fils=(0, 0), secousse=(5, -5))), (0, 0, .03, 0, 0, 60, dict(fils=(0, 0), secousse=(-2, 2)))]
COCON += [(0, 0, .035 * (j % 2), .05 * (j % 2), 0, 60, dict(fils=(0, 1))) for j in range(8)]
COCON += [(-.06, 0, .06, 0, 0, 80, dict(fils=(0, 1))), (.35, 6, -.05, 0, 0, 45, dict(fils=(0, 1), poussiere=1)), (.85, 26, -.09, 0, 0, 45, dict(fils=(0, 1), poussiere=2)),
          *((1.05 + .03 * (j % 2), h - 10, -.08, 0, 0, ms, dict(fils=(0, 1), balance=b, **(dict(poussiere=3 + j) if j < 4 else {}))) for j, (h, b, ms, _) in enumerate(SUSPENDU)),
          *((1.05 - .05 * d, round(34 * (1 - d)), -.08 + .08 * d, 0, 0, PAS, dict(fils=(0, 1), balance=round(2 * math.sin(3 * d)))) for d in DESCENTE)]
COCON += [(1, 0, (.03, .02, .01, 0, 0, 0, 0)[j], 0, 0, 60, dict(fils=(0, 0), onde=j, **(dict(poussiere=3 + j) if j < 4 else {}))) for j in range(7)]
COCON += [(1, 0, .03 * math.sin(math.tau * k / 24), 0, k / 24, 90, dict(fils=(0, 0))) for k in range(12)]


def vue_cocon(plan):
    """Sous le bouclier : un invoque vit encore, le cocon se dresse sans s'ouvrir."""
    i, (t, haut, souffle, eclat, temps, _, e), hauteurs = plan
    c, fx, fy = fond_et_pieds()
    if "onde" in e:
        onde(c, fx, fy - 4, e["onde"])
    bo.COCON["reveil"] = l, h, cy = bo.mele(bo.COCON["genou"], bo.COCON["debout"], t)
    g, d = (h - ai.MARGE - 1 - v for h, v in zip(hauteurs, (et.COEUR_G[1], ai.DOS[1])))
    dos = round(fy - g - (d - g) * t) - haut
    r, bx = 1 - haut / 110, e.get("balance", 0)
    o = Image.new("RGBA", (240, 40), (0, 0, 0, 0))
    ImageDraw.Draw(o).ellipse([120 - 88 * r, 20 - 14 * r, 120 + 88 * r, 20 + 14 * r], fill=(10, 11, 18, 110))
    pose(c, o, fx - 125, fy - 18)
    pose(c, bo.ailes("reveil", 1, temps, souffle, eclat), fx - 5 + bx - ai.RX, dos - ai.RY)
    et.fils(c, et.faisceau(fx - 5 + bx, round(dos + cy - h * 1.04)), *e["fils"], -i)
    if "poussiere" in e:
        et.poussiere(c, fx, fy, e["poussiere"])
    return fini(c, e, True)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier")
    ap.add_argument("--pose", action="store_true", help="le sprite a genoux, rallume lieu apres lieu, sans l'animation")
    a = ap.parse_args()
    genou = dc.flat(et.GENOU, "reveil_genou")
    if a.pose:
        planche = Image.new("RGBA", (genou.width * 7, genou.height), (170, 174, 182, 255))
        for n in range(7):
            planche.alpha_composite(allume(genou, min(n, 5), n == 6), (genou.width * n, 0))
        planche.resize((planche.width * 2, planche.height * 2), Image.NEAREST).convert("RGB").save(os.path.join(a.dossier, "reveil_pose.png"))
        raise SystemExit
    debout = tuple(im for _, im in read_layers(ai.SPRITE, "reveil_debout"))
    hauteurs = genou.height, debout[1].height
    with multiprocessing.Pool(6) as salle:
        f = salle.map_async(vue, [(i, p, debout, genou) for i, p in enumerate(FILM)], chunksize=1)
        g = salle.map_async(vue_cocon, [(i, p, hauteurs) for i, p in enumerate(COCON)], chunksize=1)
        f, g = f.get(), g.get()
    bo.ecrire(os.path.join(a.dossier, "reveil.webp"), f, [p[4] for p in FILM])
    bo.ecrire(os.path.join(a.dossier, "reveil_cocon.webp"), g, [p[5] for p in COCON])
