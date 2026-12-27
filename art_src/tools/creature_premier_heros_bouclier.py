"""Le Premier Heros transforme sous son bouclier (M116) : ses cinq ailes se referment sur lui comme un cocon.

    python creature_premier_heros_bouclier.py <dossier> [--pose]        (bouclier_genou.webp, bouclier_debout.webp ; --pose, le cocon seul)
    python creature_premier_heros_bouclier.py <dossier> --autour <attaque.webp> <sort.webp>        (cocon_attaque.webp, cocon_sort.webp)

Tant qu'un invoque vit, rien ne blesse le boss (idee du proprietaire, 27/12/2026). Les fils du Recommencement se retendent
et tirent les ailes autour de lui ; les yeux veillent au dehors, un coup glisse dessus, puis le cocon se rouvre.
Debout, il s'ouvre le temps d'une attaque et se referme aussitot (choix du proprietaire, 27/12/2026) : `--autour` encadre les
films valides de l'epee et du sort, repris image pour image.
"""
import argparse
import math
import multiprocessing
import os
import random

from PIL import Image, ImageDraw

import creature_arc as arc
import creature_premier_heros as ph
import creature_premier_heros_ailes as ai
import creature_premier_heros_attaque as at
import creature_premier_heros_etourdi as et
import creature_premier_heros_transforme as tr
import decor_controle as dc
import decor_gabarit as dg

# le cocon, en parts de sa demi-largeur et de sa demi-hauteur ; dans l'ordre des VARIANTES, puis la largeur de l'aile,
# ses yeux, et son rang, du fond vers l'avant
FERMEES = [
    (((-.06, -1.04), (.26, -.55), (-.24, -.10), (.10, .50)), 27, [(.34, 0, 8), (.56, 0, 7), (.75, 0, 5)], 4),
    (((.12, -1.06), (-.72, -.92), (-.86, .30), (.42, .86)), 58, [(.34, 2, 8), (.52, 4, 7), (.70, 4, 5)], 3),
    (((-.12, -1.06), (.72, -.92), (.86, .30), (-.42, .86)), 58, [(.34, -2, 8), (.52, -4, 7), (.70, -4, 5)], 2),
    (((-.30, -.62), (-.92, -.10), (-.80, .92), (.22, 1.06)), 56, [(.56, -6, 6), (.72, 0, 5)], 1),
    (((.30, -.62), (.92, -.10), (.80, .92), (-.22, 1.06)), 56, [(.56, 6, 6), (.72, 0, 5)], 0),
]
COCON = dict(genou=(96, 110, 20), debout=(92, 168, 74))      # demi-largeur, demi-hauteur, et le milieu sous le coeur


def mele(a, b, k):
    return tuple(mele(x, y, k) for x, y in zip(a, b)) if isinstance(a, (tuple, list)) else a + (b - a) * k


def ailes(pose, k, temps, souffle=0.0, eclat=0.0):
    """Les ailes, de leur place (0) au cocon ferme (1) ; `souffle` le gonfle, `eclat` le fait virer au blanc."""
    im = Image.new("RGBA", (ai.L, ai.H), (0, 0, 0, 0))
    l, h, cy = COCON[pose]
    l, h = l * (1 + souffle), h * (1 + souffle * .5)
    if k > .9:                                       # dedans, il fait noir : rien du corps ne se voit entre les ailes
        ImageDraw.Draw(im).ellipse([ai.RX - l * .62, ai.RY + cy - h * .86, ai.RX + l * .62, ai.RY + cy + h * .9], fill=ai.ENCRES[0] + (255,))
    for i in sorted(range(5), key=lambda i: FERMEES[i][3]):
        v, (f, large, yeux, _) = ai.VARIANTES["manteau"][i], FERMEES[i]
        depart = et.TERRE[i] if pose == "genou" else v[1:5]
        p = mele(depart, [(x * l, cy + y * h) for x, y in f], k)
        # elle s'ouvre large avant de se refermer
        e = math.sin(math.pi * k) * (0 if i == 0 else 60)
        p = [(x + math.copysign(e * (0, .6, 1, .7)[n], v[4][0]), y - e * (0, .8, .8, .5)[n]) for n, (x, y) in enumerate(p)]
        ton = v[0] if pose == "debout" else ai.mele(v[0], (70, 74, 88), .6 * (1 - k))
        im.alpha_composite(ai.aile(ton, *p, mele(v[5], large, k), v[6], yeux if k > .5 else v[7], 11 + 7 * i, temps, pose == "genou" and k < .5))
    if k > .9:                                       # et les accrocs des ailes ne laissent pas voir le decor
        dehors = im.getchannel("A").point(lambda v: 255 if v else 0)
        ImageDraw.floodfill(dehors, (0, 0), 128)
        im.paste(ai.ENCRES[0] + (255,), (0, 0), dehors.point(lambda v: 255 if v == 0 else 0))
    if eclat:
        blanc = Image.new("RGBA", im.size, tr.BLANC + (255,))
        a = im.getchannel("A")
        im = Image.blend(im, blanc, eclat)
        im.putalpha(a)
    return im


def fils(c, ancres, tire):
    """Les cinq fils du Recommencement, de son corps jusqu'au sommet du cocon."""
    for i, ton in enumerate(at.COULEURS):
        a, b = et.trou(i), ancres[i]
        m = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2 + 8 + 9 * i + 150 * (1 - tire)
        pts = [tuple(((1 - t) ** 2 * a[n] + 2 * t * (1 - t) * m[n] + t * t * b[n]) / 2 for n in (0, 1)) for t in (k / 40 for k in range(41))]
        at.dessus(c, lambda d: d.line(pts, fill=ton + (255,), width=1))


def choc(c, x, y, age):
    """Le coup arrete : un eclat sur les ailes, des etincelles aux cinq couleurs, et une onde."""
    hasard = random.Random(9)

    def dessin(d):
        r = 60 + 46 * age
        if age < 5:
            for n, t in enumerate(range(0, 360, 24)):
                d.arc([(x - r) / 2, (y - r) / 2, (x + r) / 2, (y + r) / 2], t + 9 * age, t + 9 * age + 14, fill=at.COULEURS[n % 5] + (255,), width=max(1, 4 - age))
        if age < 2:
            q = [((x + (64 - 16 * age) * (1 if k % 2 else .3) * math.cos(math.tau * k / 16)) / 2, (y + (64 - 16 * age) * (1 if k % 2 else .3) * math.sin(math.tau * k / 16)) / 2) for k in range(16)]
            d.polygon(q, fill=tr.BLANC + (255,), outline=at.ENCRE + (255,))
        for k in range(18):
            t, v, g = hasard.uniform(0, math.tau), hasard.uniform(14, 38), max(0, 7 - age)
            px, py = x + v * (age + 1) * math.cos(t), y + v * (age + 1) * math.sin(t) * .8 + 2.4 * age * age
            d.polygon([((px + u * g) / 2, (py + w * g) / 2) for u, w in ((0, -1), (.7, 0), (0, 1), (-.7, 0))], fill=at.COULEURS[k % 5] + (255,))
    at.dessus(c, dessin)


def coup(c, x, y, part):
    """Le coup du heros : un croissant blanc qui file vers le boss."""
    hx, hy = at.HEROS[0], at.HEROS[1] - 90
    px, py = hx + (x - hx) * part, hy + (y - hy) * part

    def dessin(d):
        haut = [((px + 62 * math.cos(a)) / 2, (py - 40 * math.sin(a)) / 2) for a in (math.pi * k / 16 for k in range(17))]
        bas = [((px + 58 * math.cos(a)) / 2, (py + 6 - 20 * math.sin(a)) / 2) for a in (math.pi * k / 16 for k in range(17))]
        d.polygon(haut + bas[::-1], fill=tr.BLANC + (255,), outline=at.ENCRE + (255,))
    at.dessus(c, dessin)


BOUCLE = 24


CLAQUE = [dict(k=1, souffle=-.07, ms=60, secousse=(0, 5)), dict(k=1, souffle=.03, ms=60, secousse=(0, -2)), dict(k=1, ms=60)]
# autour d'une attaque : le cocon se tasse, s'ouvre d'un coup ; puis il se referme plus vite encore qu'au debut
AVANT = [dict(k=1, souffle=-.05, ms=80), dict(k=.84, ms=40, secousse=(0, -4)), dict(k=.5, ms=40, secousse=(0, 3)), dict(k=.2, ms=50), dict(k=.05, ms=70)]
APRES = [dict(k=.1, ms=60), dict(k=.32, ms=45), dict(k=.62, ms=40), dict(k=.86, ms=40)] + CLAQUE


def ronde(n0, n):
    return [dict(k=1, temps=((n0 + j) % BOUCLE) / BOUCLE, souffle=.03 * math.sin(math.tau * (n0 + j) / BOUCLE), ms=90) for j in range(n)]


def film():
    """Les images : la part de fermeture, la place dans la boucle, le souffle, l'eclat, la duree."""
    f = [dict(k=0, ms=650)] + [dict(k=k, ms=m) for k, m in ((.08, 90), (.2, 70), (.4, 55), (.62, 50), (.84, 45))]
    f += CLAQUE + ronde(0, BOUCLE) + [dict(k=1, ms=45, coup=p) for p in (.25, .7)]
    f += [dict(k=1, ms=90 if n == 0 else 50, choc=n, souffle=s, eclat=e, secousse=q)
          for n, (s, e, q) in enumerate(((-.10, .26, (0, -8)), (-.06, .1, (4, 5)), (.03, 0, (-3, -3)), (-.01, 0, (1, 2)), (0, 0, (0, 0)), (0, 0, (0, 0))))]
    f += ronde(0, BOUCLE)
    return f + [dict(k=k, ms=m) for k, m in ((.9, 70), (.7, 55), (.45, 55), (.2, 70), (.06, 90))]


def vue(plan):
    pose, i, e, sprite = plan
    c = dg.load(ph.DECOR).convert("RGBA")
    fx, fy = arc.feet(2)
    k = e["k"]
    if pose == "genou":
        p, x, dy = sprite, fx - 5 - et.COEUR_G[0], et.COEUR_G[1]
    else:
        p, x, dy = sprite, fx - sprite.width // 2, ai.DOS[1]
    y = fy - (p.height - ai.MARGE - 1)
    dos = y + dy
    l, h, cy = COCON[pose]
    a = ailes(pose, k, e.get("temps"), e.get("souffle", 0), e.get("eclat", 0))
    corps = lambda: c.alpha_composite(p, (x, max(0, y)), (0, max(0, -y)))
    if k > .9:                                       # ferme, le corps ne se voit plus : une ombre sous le cocon
        o = Image.new("RGBA", (240, 40), (0, 0, 0, 0))
        ImageDraw.Draw(o).ellipse([32, 6, 208, 34], fill=(10, 11, 18, 110))
        c.alpha_composite(o, (fx - 125, fy - 18))
    elif k >= .5:
        corps()
    c.alpha_composite(a, (fx - 5 - ai.RX, max(0, dos - ai.RY)), (0, max(0, ai.RY - dos)))
    noeuds = et.noeuds(pose, x, y)                   # en se fermant, le cocon rassemble les fils a son sommet
    if k > 0:
        sommet = [(fx - 5 + (n - 2) * 9, dos + cy - h * 1.04 + 2 * (n - 2) ** 2) for n in range(5)]
        fils(c, [mele(a, b, k) for a, b in zip(noeuds, sommet)], min(1, 2 * k))
    elif pose == "genou":
        et.fils(c, noeuds, 1, 0, i)
    if k < .5:                                       # tant qu'il est ouvert, ils passent derriere lui
        corps()
    ph.invoque(c, "gobelin", 1)
    ph.invoque(c, "squelette", 3)
    arc.hero(c, ph.HEROS)
    bx, by = fx - 5, dos + cy + 34
    if "coup" in e:
        coup(c, bx, by, e["coup"])
    if "choc" in e:
        choc(c, bx, by, e["choc"])
    t = c.copy()
    t.paste(c, e.get("secousse", (0, 0)))
    return t.convert("RGB")


def lire(chemin):
    """Les images et les durees d'un film."""
    with Image.open(chemin) as f:
        for i in range(f.n_frames):
            f.seek(i)
            im = f.convert("RGB")
            yield im, f.info["duration"]


def ecrire(chemin, vues, durees):
    vues[0].save(chemin, save_all=True, append_images=vues[1:], duration=durees, loop=0, lossless=True, method=0)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier")
    ap.add_argument("--pose", action="store_true", help="le cocon ferme seul, dans les deux poses")
    ap.add_argument("--autour", nargs=2, metavar=("ATTAQUE", "SORT"), help="le cocon debout qui s'ouvre et se referme autour de ces deux films")
    a = ap.parse_args()
    sprites = dict(genou=dc.flat(et.GENOU, "bouclier_genou"), debout=dc.flat(ai.SPRITE, "bouclier_debout"))
    if a.pose:
        for pose, s in sprites.items():
            vue((pose, 0, dict(k=1), s)).save(os.path.join(a.dossier, f"cocon_{pose}.png"))
        raise SystemExit
    if a.autour:
        debut, fin = ronde(12, 12) + AVANT, APRES + ronde(0, 12)
        with multiprocessing.Pool(6) as salle:
            v = salle.map(vue, [("debout", i, e, sprites["debout"]) for i, e in enumerate(debut + fin)], chunksize=1)
        for nom, chemin in zip(("attaque", "sort"), a.autour):
            milieu = list(lire(chemin))[1:]          # sans sa premiere image, une longue pose au repos
            ecrire(os.path.join(a.dossier, f"cocon_{nom}.webp"), v[:len(debut)] + [m for m, _ in milieu] + v[len(debut):],
                   [e["ms"] for e in debut] + [d for _, d in milieu] + [e["ms"] for e in fin])
        raise SystemExit
    # la boucle du cocon revient deux fois : chaque image ne se calcule qu'une
    plan = list({(pose, repr(e)): (pose, i, e, s) for pose, s in sprites.items() for i, e in enumerate(film())}.values())
    with multiprocessing.Pool(6) as salle:
        vues = salle.map(vue, plan, chunksize=1)
    for pose in sprites:
        faites = {repr(p[2]): v for v, p in zip(vues, plan) if p[0] == pose}
        f = [faites[repr(e)] for e in film()]
        ecrire(os.path.join(a.dossier, f"bouclier_{pose}.webp"), f, [e["ms"] for e in film()])
