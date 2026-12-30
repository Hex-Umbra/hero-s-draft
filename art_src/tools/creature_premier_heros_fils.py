"""Les fils du Recommencement saisissent le vieux Premier Heros (M125), juste avant de le soulever.

    python creature_premier_heros_fils.py <dossier>        (saisie.webp)

Les cinq fils sortent du trou, ondulent comme des tentacules, puis se branchent un par un dans son dos (demande du
proprietaire, 27/12/2026) : le vert et le rouge aux epaules, le bleu et le violet aux jambes, l'orange a la tete, du cote
de l'aile et de la branche de l'etoile de meme couleur. Seul leur mouvement tient du tentacule : ils restent fins, et une
fois branches ils sont droits, toujours derriere lui.
"""
import argparse
import math
import multiprocessing
import os

from PIL import Image, ImageDraw

import creature_arc as arc
import creature_premier_heros as ph
import creature_premier_heros_attaque as at
import creature_premier_heros_bouclier as bo
import creature_premier_heros_etourdi as et
import creature_premier_heros_frappe as fr
import creature_premier_heros_transforme as tr
import decor_controle as dc
import decor_gabarit as dg

N = 48                                               # les segments d'un fil
# dans l'ordre de at.COULEURS (vert, bleu, orange, rouge, violet) : la direction ou il sort du trou, en degres, et sa longueur libre
LIBRES = ((-160, 270), (-140, 250), (179, 300), (156, 260), (128, 230))
ASSIS = ((68, 58), (56, 172), (112, 14), (163, 58), (160, 172))    # les attaches, dans le sprite du vieil homme assis
AXE = 112
ORDRE = (0, 3, 1, 4, 2)                              # les epaules, les jambes, la tete en dernier
SORTIE, SAISIE, ECART, FIN, PAS = 500, 2300, 620, 6600, 60
RECUL, JET = 200, 180                                # il s'arme, puis il frappe


def doux(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def libre(i, t, part):
    """Un tentacule qui ondule hors du trou ; `part`, ce qui en est sorti."""
    sens, long = LIBRES[i]
    x, y = et.trou(i)
    pts = [(x, y)]
    for k in range(N):
        s = k / N
        a = sens + 62 * s ** .8 * math.sin(math.tau * 1.05 * s - t * .0052 + i * 1.7) + 95 * s ** 3 * math.sin(t * .0037 + i * 2.3)
        x, y = x + math.cos(math.radians(a)) * long * part / N, y + math.sin(math.radians(a)) * long * part / N
        pts.append((x, y))
    return pts


def branche(i, a, onde=0.0, t=0):
    """Tout droit du trou a son attache, derriere lui ; `onde`, la corde qui vibre un instant apres le choc."""
    x, y = et.trou(i)
    return [(x + (a[0] - x) * k / N, y + (a[1] - y) * k / N + onde * math.sin(math.tau * 2 * k / N) * math.cos(t * .05)) for k in range(N + 1)]


def dessiner(c, traces, flux=None):
    """Les fils, a dessiner avant le corps ; `flux` y fait courir la lumiere vers lui."""
    def dessin(d):
        for i, (ton, pts) in enumerate(zip(at.COULEURS, traces)):
            for k, (p, q) in enumerate(zip(pts, pts[1:])):
                vif = flux is not None and (k / N * 3 - flux + i * .37) % 1 < .3
                d.line([(p[0] / 2, p[1] / 2), (q[0] / 2, q[1] / 2)], fill=(tr.BLANC if vif and k % 4 < 2 else ton) + (255,), width=3 if vif else 1)
    at.dessus(c, dessin)


def eclat(c, a, ton, age):
    """Le choc du branchement, derriere lui : une etoile courte dans la couleur du fil."""
    def dessin(d):
        for k in range(12):
            g, loin = math.tau * k / 12 + .2, (34 if k % 2 else 52) * (1 - age * .16)
            x, y = a[0] / 2 + math.cos(g) * loin * .5, a[1] / 2 + math.sin(g) * loin * .5
            u, v = -math.sin(g) * (3 - age * .6), math.cos(g) * (3 - age * .6)
            d.polygon([(a[0] / 2 + u, a[1] / 2 + v), (x, y), (a[0] / 2 - u, a[1] / 2 - v)], fill=(tr.BLANC if age == 0 else ton) + (255,))
    at.dessus(c, dessin)


def teindre(corps, lieu, ton, force, rayon=30):
    """La couleur du fil gagne le corps autour de l'attache, en trois paliers francs."""
    z = Image.new("L", corps.size, 0)
    d = ImageDraw.Draw(z)
    for r, v in ((1, .3), (.66, .6), (.33, 1)):
        d.ellipse([lieu[0] - rayon * r, lieu[1] - rayon * r, lieu[0] + rayon * r, lieu[1] + rayon * r], fill=round(255 * min(1, force * v)))
    p = Image.composite(Image.new("RGBA", corps.size, ton + (255,)), corps, z)
    p.putalpha(corps.getchannel("A"))
    return p


def pencher(corps, dx):
    """Le haut du corps tire de `dx` pixels, les pieds au sol."""
    if not round(dx):
        return corps
    out = Image.new("RGBA", corps.size, (0, 0, 0, 0))
    bande = 8
    for y in range(0, corps.height, bande):
        part = corps.crop((0, y, corps.width, min(corps.height, y + bande)))
        v = round(dx * max(0, 1 - y / (corps.height * .7)))
        out.paste(part, (v, y))
    return out


def vue(plan):
    """`attaches` et `axe` : ou les fils se branchent dans ce sprite, et son axe."""
    t, sprite, attaches, axe = plan
    c = dg.load(ph.DECOR).convert("RGBA")
    fx, fy = arc.feet(2)
    ox, oy = fx - axe, fy - (sprite.height - 13)
    corps, traces, eclats, dx, sec = sprite, [()] * 5, [], 0.0, (0, 0)
    for rang, i in enumerate(ORDRE):
        sorti = doux((t - SORTIE - rang * 130) / 800)
        if not sorti:
            continue
        a = ox + attaches[i][0], oy + attaches[i][1]
        age = t - (SAISIE + rang * ECART)            # depuis qu'il s'arme
        f = libre(i, t, sorti * (1 - .3 * doux(age / RECUL)) if age < RECUL else .7)
        if age < RECUL:
            traces[i] = f
            continue
        u = min(1, (age - RECUL) / JET) ** 2
        choc = age - RECUL - JET
        g = branche(i, a, 7 * math.exp(-choc / 90) if 0 <= choc < 300 else 0, t)
        traces[i] = [(p[0] + (q[0] - p[0]) * u, p[1] + (q[1] - p[1]) * u) for p, q in zip(f, g)]
        if choc >= 0:
            n = choc // PAS
            corps = teindre(corps, attaches[i], at.COULEURS[i], max(.0, .85 - n * .13), 20 if i == 2 else 30)
            if n < 5:
                eclats.append((a, at.COULEURS[i], n))
                dx += (-1, -1, 0, 1, 1)[i] * 4 * (1, .7, .2, -.3, 0)[n]
                fort = 5 if i == 2 else 3
                sec = ((fort, 0), (-fort, 1), (1, 0), (0, 0), (0, 0))[n]
    fin = SAISIE + 4 * ECART + RECUL + JET + 300
    dessiner(c, traces, (t - fin) / 330 if t >= fin else None)
    for e in eclats:
        eclat(c, *e)
    c.alpha_composite(pencher(corps, dx), (ox, oy))
    arc.hero(c, ph.HEROS)
    s = c.copy()
    s.paste(c, sec)
    return s.convert("RGB")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier")
    a = ap.parse_args()
    sprite = dc.flat(os.path.join(fr.DOSSIER, "premier_heros_assis.aseprite"), "fils_assis")
    temps = list(range(0, FIN, PAS))
    with multiprocessing.Pool(6) as salle:
        film = salle.map(vue, [(t, sprite, ASSIS, AXE) for t in temps], chunksize=2)
    bo.ecrire(os.path.join(a.dossier, "saisie.webp"), film, [PAS] * len(temps))
