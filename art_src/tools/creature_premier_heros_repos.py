"""Le Premier Heros transforme, au repos : la boucle de quatre secondes, tiree du sprite valide sans le redessiner.

    python creature_premier_heros_repos.py <dossier> [--image N]

Le sprite se separe en quatre couches : l'ombre, l'arriere des cheveux, les cinq eclats, le corps. Tout se deplace par
cases entieres, sans jamais fondre deux couleurs : la poitrine se souleve de deux cases, les cheveux ondulent, la pointe
en retard sur la tete, chaque eclat flotte a son rythme, et une onde claire part du coeur le long des fissures.
"""
import argparse
import functools
import math
import multiprocessing
import os

from PIL import Image, ImageDraw

import creature_premier_heros_ailes as ai
import creature_premier_heros_transforme as tr
import decor_controle as dc

ORIGINE, ECHELLE, BORD = (188, 55), 330 / 1449, 4    # la figure ramenee au sprite
COEUR = (78, 84)
AXE, SOUS = 78, (150, 152, 152)                      # l'axe du corps ; le gris des cheveux, sous le corps
IMAGES, DUREE = ai.IMAGES, ai.DUREE


def doux(a, b, x):
    k = min(1, max(0, (x - a) / (b - a)))
    return k * k * (3 - 2 * k)


def lots(cases):
    """Les taches d'un ensemble de cases, voisines par un bord ou par un coin."""
    reste, sortie = set(cases), []
    while reste:
        pile = [reste.pop()]
        lot = set(pile)
        while pile:
            x, y = pile.pop()
            for q in [(x + a, y + b) for a in (-1, 0, 1) for b in (-1, 0, 1)]:
                if q in reste:
                    reste.discard(q)
                    lot.add(q)
                    pile.append(q)
        sortie.append(lot)
    return sortie


def couches(im):
    l, h = im.size
    px = im.load()
    vide = lambda: Image.new("RGBA", im.size, (0, 0, 0, 0))
    # les eclats, par leur contour d'origine
    lab = Image.new("L", im.size, 0)
    d = ImageDraw.Draw(lab)
    for k, (c, e, a) in enumerate(tr.ECLATS):
        p = [((x - ORIGINE[0]) * ECHELLE + BORD, (y - ORIGINE[1]) * ECHELLE + BORD) for x, y in tr.pose(tr.eclat(k), e, a)]
        d.polygon(p, fill=k + 1)
    lab = lab.load()
    ombre, cheveux, corps, eclats = vide(), vide(), vide(), [vide() for _ in tr.ECLATS]
    centres = [(tr.CASSURES[k][0] + tr.CASSURES[k + 1][0]) / 2 for k in range(5)]
    centres = [((tr.GARDE[1] + t - ORIGINE[1]) * ECHELLE + BORD) for t in centres]
    epee = lambda x, y: x < 44 and y > 199
    # l'arriere des cheveux : les grandes plages claires et grises
    clair = {(x, y) for y in range(175) for x in range(l) if px[x, y][3] == 255 and sum(px[x, y][:3]) > 300
             and max(px[x, y][:3]) - min(px[x, y][:3]) < 30}
    poils = set().union(*[lot for lot in lots(clair) if len(lot) > 40])
    for y in range(h):
        rang = [x for x in range(l) if (x, y) in poils]
        for x in range(l):
            p = px[x, y]
            if not p[3]:
                continue
            if p[3] < 255:
                ombre.putpixel((x, y), p)
            elif epee(x, y):
                k = lab[x, y] or 1 + min(range(5), key=lambda k: abs(centres[k] - y))
                eclats[k - 1].putpixel((x, y), p)
            elif (x, y) in poils and abs(x - AXE) > 17:
                cheveux.putpixel((x, y), p)
            else:
                corps.putpixel((x, y), p)
                if rang and y > 45 and rang[0] < x < rang[-1]:
                    cheveux.putpixel((x, y), SOUS + (255,))
    # les miettes du corps suivent les cheveux, ou le premier eclat
    c = corps.load()
    taches = sorted(lots((x, y) for y in range(h) for x in range(l) if c[x, y][3]), key=len)
    for lot in taches[:-1]:
        for x, y in lot:
            (cheveux if y < 175 else eclats[0]).putpixel((x, y), c[x, y])
            c[x, y] = (0, 0, 0, 0)
    # l'ombre se referme derriere les pieds et l'epee
    o = ombre.load()
    tons = sorted({o[x, y] for y in range(h) for x in range(l) if o[x, y][3]}, key=lambda t: t[3])
    for y in range(h):
        for ton in tons:
            rang = [x for x in range(l) if o[x, y] == ton]
            for x in range(rang[0], rang[-1]) if rang else ():
                if not o[x, y][3] or tons.index(o[x, y]) < tons.index(ton):
                    o[x, y] = ton
    return ombre, cheveux, eclats, corps


def glisser(im, vers):
    """Chaque case va chercher sa couleur a cote : `vers(x, y)` donne l'ecart, en cases entieres."""
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    a, b = im.load(), out.load()
    for y in range(im.height):
        for x in range(im.width):
            dx, dy = vers(x, y)
            q, r = x - round(dx), y - round(dy)
            if 0 <= q < im.width and 0 <= r < im.height:
                b[x, y] = a[q, r]
    return out


def corps_anime(parts, temps):
    ombre, cheveux, eclats, corps = parts
    tour = 2 * math.pi * temps
    souffle = 2 * (.5 - .5 * math.cos(tour))
    im = ombre.copy()

    def meche(x, y):
        loin = doux(14, 80, abs(x - AXE)) * doux(25, 150, y)
        return 5.5 * loin * math.sin(tour - y * .028) + (1.5 * loin * (1 if x > AXE else -1)) * math.sin(tour * 2 - y * .05), \
            -souffle * (1 - doux(60, 150, y)) + 1.2 * loin * math.sin(tour - 1)
    large = Image.new("RGBA", (cheveux.width + 24, cheveux.height), (0, 0, 0, 0))
    large.alpha_composite(cheveux, (12, 0))
    toile = Image.new("RGBA", large.size, (0, 0, 0, 0))
    toile.alpha_composite(im, (12, 0))
    toile.alpha_composite(glisser(large, lambda x, y: meche(x - 12, y)))
    for k, e in enumerate(eclats):
        dx, dy = round(1.2 * math.sin(tour - k * 1.3)), round(2.2 * math.sin(tour - k * 1.1 - .6))
        toile.alpha_composite(e, (12 + dx, dy)) if dy >= 0 else toile.alpha_composite(e, (12 + dx, 0), (0, -dy))
    buste = glisser(corps, lambda x, y: (0, -souffle * (1 - doux(88, 142, y))))
    b = buste.load()                                 # l'onde : la lumiere quitte le coeur et suit les fissures
    for y in range(35, 215):
        for x in range(30, 130):
            c = b[x, y]
            if c[3] and max(c[:3]) - min(c[:3]) > 70:
                d = math.hypot(x - COEUR[0], y - COEUR[1])
                k = (d / 140 - temps * 2) % 1        # deux ondes par boucle
                f = .6 if k > .93 or k < .03 else .3 if k > .87 or k < .08 else 0
                b[x, y] = tuple(round(v + (255 - v) * f) for v in c[:3]) + (255,)
    toile.alpha_composite(buste, (12, 0))
    return toile


def image(parts, k):
    t = k / IMAGES
    ecran, seul = ai.arene(corps_anime(parts, t), ai.ailes("manteau", t))
    return ecran.convert("RGB"), seul.resize((seul.width * 2, seul.height * 2), Image.NEAREST).convert("RGB")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier")
    ap.add_argument("--image", type=int)
    a = ap.parse_args()
    parts = couches(dc.flat(ai.SPRITE, "repos"))
    if a.image is not None:
        image(parts, a.image)[1].save(os.path.join(a.dossier, f"repos_{a.image}.png"))
        raise SystemExit
    with multiprocessing.Pool(max(1, min(8, os.cpu_count() // 2))) as salle:
        vues = salle.map(functools.partial(image, parts), range(IMAGES))
    for j, suite in enumerate(("arene", "gros_plan")):
        film = [v[j] for v in vues]
        film[0].save(os.path.join(a.dossier, f"repos_{suite}.webp"), save_all=True, append_images=film[1:], duration=DUREE,
                     loop=0, lossless=True, method=2)
