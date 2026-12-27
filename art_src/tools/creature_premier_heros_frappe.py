"""Le Premier Heros transforme, l'attaque a l'epee : l'elan puis la frappe, en esquisse, par la figure articulee.

    python creature_premier_heros_frappe.py <dossier> [--pose elan|frappe] [--boucle | --guide]

La figure validee se decoupe en pieces (bras arme, avant-bras, main et garde, bras libre, buste, cheveux, bas du corps),
qui tournent chacune autour de son articulation. Tout le geste reste dans l'axe du boss (demande du proprietaire,
27/12/2026) : la main monte devant le corps, l'epee pointee vers le joueur et donc raccourcie, puis s'abat droit devant.
A la frappe, les eclats s'ecartent et s'allongent ; les ailes s'ouvrent a l'elan. C'est un guide a repeindre, pas une image finie : les raccords se voient.
"""
import argparse
import functools
import math
import multiprocessing
import os

from PIL import Image, ImageChops, ImageDraw, ImageFilter

import creature_arc as arc
import creature_premier_heros as ph
import creature_premier_heros_ailes as ai
import creature_premier_heros_transforme as tr
import decor_gabarit as dg

DOSSIER = os.path.dirname(ai.SPRITE)
ECHELLE = 330 / 1449
L, H, OX, OY = 2100, 3000, 540, 640                  # la toile, et la place de la figure dessus
GUIDE, E_GUIDE = (1024, 1536), .755                  # la toile de la generation, et l'echelle de la figure dessus
SOL = 1497                                           # la rangee des pieds, dans la figure
EPAULE, COUDE, POIGNET, LIBRE, HANCHE, TETE = (370, 335), (335, 540), (282, 745), (665, 330), (512, 640), (512, 240)
PIECES = dict(
    haut=[(350, 283), (322, 320), (322, 398), (312, 430), (310, 515), (300, 550), (330, 578), (362, 545), (386, 480), (395, 445),
          (394, 400), (402, 345), (415, 310), (395, 283)],
    avant=[(312, 500), (292, 545), (276, 580), (273, 640), (268, 700), (260, 750), (300, 752), (303, 710), (325, 650), (362, 585),
           (364, 535), (340, 515)],
    main=[(262, 735), (255, 780), (243, 820), (258, 865), (214, 868), (214, 903), (362, 903), (362, 866), (300, 868), (300, 852),
          (320, 852), (327, 815), (318, 780), (302, 740)],
    libre=[(655, 283), (690, 305), (698, 345), (692, 395), (704, 430), (705, 500), (727, 545), (740, 620), (744, 690), (754, 760),
           (757, 838), (735, 882), (705, 900), (676, 872), (690, 860), (678, 848), (690, 790), (715, 750), (712, 700), (690, 640),
           (660, 597), (655, 545), (636, 480), (627, 440), (640, 395), (632, 345), (622, 305)],
)
# mx, my : ou va le poignet, le coude se place seul ; `plie`, de quel cote il sort (-1 quand la main monte, 1 quand elle frappe) ; `main`, l'angle
# de l'epee, 0 vers le bas et -180 vers le haut ; k_lame, sa taille, petite quand elle pointe vers le joueur
REPOS = dict(mx=282, my=745, plie=-1, main=0, libre=0, buste=0, cheveux=0, bas=0, k_bras=1, k_lame=1, vide=1, ailes=0, devant=0)
POSES = dict(
    repos=REPOS,
    monte=dict(mx=296, my=395, plie=-1, main=-70, libre=-5, buste=0, cheveux=0, bas=8, k_bras=.94, k_lame=.42, vide=1, ailes=.35, devant=1),
    elan=dict(mx=500, my=44, plie=-1, main=-178, libre=-13, buste=-1, cheveux=0, bas=-14, k_bras=1, k_lame=.7, vide=1, ailes=1, devant=1),
    # au passage, l'epee pointe vers le joueur
    passe=dict(mx=520, my=300, plie=-1, main=4, libre=-20, buste=0, cheveux=0, bas=24, k_bras=.95, k_lame=.8, vide=1, ailes=.4, devant=1),
    frappe=dict(mx=505, my=770, plie=1, main=4, libre=-30, buste=1, cheveux=0, bas=66, k_bras=1.2, k_lame=1.5, vide=2.4, ailes=-.45, devant=1),
)


@functools.lru_cache(1)
def pieces():
    f = Image.open(os.path.join(DOSSIER, "premier_heros_transforme_figure.png")).convert("RGB")
    m = Image.open(os.path.join(DOSSIER, "premier_heros_transforme_masque.png")).convert("L").point(lambda v: 255 if v > 127 else 0)
    ImageDraw.Draw(m).polygon([(200, 906), (362, 906), (362, 1500), (200, 1500)], fill=0)       # la lame se redessine
    g = f.convert("L").point(lambda v: 255 if v > 118 else 0).filter(ImageFilter.MinFilter(9)).filter(ImageFilter.MaxFilter(13))
    ImageDraw.Draw(g).rectangle([0, 730, g.width, g.height], fill=0)
    P, reste = {}, m.copy()
    for nom, contour in PIECES.items():
        z = Image.new("L", f.size, 0)
        ImageDraw.Draw(z).polygon(contour, fill=255)
        z = ImageChops.darker(ImageChops.darker(z, m), g.point(lambda v: 255 - v) if nom != "main" else z)
        P[nom] = z
        reste = ImageChops.subtract(reste, z)
    # les cheveux de derriere, refermes sous le corps
    cote = Image.new("L", f.size, 255)
    ImageDraw.Draw(cote).rectangle([438, 0, 585, 735], fill=0)
    poils = ImageChops.darker(ImageChops.darker(g, m), cote)
    fond, pf, pp = Image.new("RGB", f.size, (196, 198, 200)), Image.new("L", f.size, 0), poils.load()
    d = ImageDraw.Draw(pf)
    for y in range(215, 720):
        r = [x for x in range(f.width) if pp[x, y]]
        if r:
            d.line([(r[0], y), (r[-1], y)], fill=255)
    fond.paste(f, (0, 0), ImageChops.darker(poils, f.convert("L").point(lambda v: 255 if v > 125 else 0)))
    reste = ImageChops.subtract(reste, poils)
    # le contour des anciens bras : un trait fin, qui saute hors du tronc
    net = ImageChops.darker(reste, reste.filter(ImageFilter.MinFilter(9)).filter(ImageFilter.MaxFilter(13)))
    tronc = Image.new("L", f.size, 0)
    ImageDraw.Draw(tronc).rectangle([425, 0, 600, 1536], fill=255)
    ImageDraw.Draw(tronc).rectangle([0, 880, 1024, 1536], fill=255)
    reste = Image.composite(reste, net, tronc)
    haut, bas = reste.copy(), reste.copy()
    # la taille : le tissu reste au bas du corps, le buste glisse dessous
    ceinture = [(0, 0), (1024, 0), (1024, 640), (640, 640), (600, 600), (500, 612), (420, 575), (395, 552), (380, 560), (0, 640)]
    z = Image.new("L", f.size, 0)
    ImageDraw.Draw(z).polygon(ceinture, fill=255)
    bas = ImageChops.subtract(bas, z)
    ImageDraw.Draw(haut).rectangle([0, 690, 1024, 1536], fill=0)
    sortie = {}
    for nom, (im, z) in dict(cheveux=(fond, pf), buste=(f, haut), bas=(f, bas), **{n: (f, P[n]) for n in PIECES}).items():
        t = Image.new("RGBA", (L, H), (0, 0, 0, 0))
        t.paste(im, (OX, OY), z)
        sortie[nom] = t
    return sortie


def tourne(im, pivot, vers, angle, k=1.0):
    """La piece tournee de `angle` autour de `pivot`, agrandie de k, son pivot porte en `vers`."""
    a = math.radians(angle)
    c, s = math.cos(a) / k, math.sin(a) / k
    px, py = pivot[0] + OX, pivot[1] + OY
    vx, vy = vers[0] + OX, vers[1] + OY
    return im.transform(im.size, Image.AFFINE, (c, s, px - c * vx - s * vy, -s, c, py + s * vx - c * vy), Image.NEAREST)


def porte(p, pivot, vers, angle, k=1.0):
    a = math.radians(angle)
    x, y = (p[0] - pivot[0]) * k, (p[1] - pivot[1]) * k
    return vers[0] + x * math.cos(a) - y * math.sin(a), vers[1] + x * math.sin(a) + y * math.cos(a)


def lame(toile, bouge, k, vide):
    """Les cinq eclats, dans le repere de la main ; `vide` les ecarte le long de l'axe."""
    for i, (c, e, a) in enumerate(tr.ECLATS):
        cont = [(u * k + (vide - 1) * 15 * (i + .4) * k, v * k) for u, v in tr.eclat(i)]
        pts = [(x + OX, y + OY) for x, y in map(bouge, tr.pose(cont, e * k, a))]
        x0, y0 = (round(min(p[n] for p in pts)) - 12 for n in (0, 1))
        x1, y1 = (round(max(p[n] for p in pts)) + 12 for n in (0, 1))
        z = Image.new("L", (x1 - x0, y1 - y0), 0)    # une petite toile par eclat : les filtres coutent cher
        ImageDraw.Draw(z).polygon([(x - x0, y - y0) for x, y in pts], fill=255)
        toile.paste(tr.fonce(c, .3) + (255,), (x0, y0), z)
        toile.paste(c + (255,), (x0, y0), z.filter(ImageFilter.MinFilter(7)))
        toile.paste(tr.BLANC + (255,), (x0, y0), z.filter(ImageFilter.MinFilter(17)))


def figure(q):
    P, toile = pieces(), Image.new("RGBA", (L, H), (0, 0, 0, 0))
    h = (HANCHE[0], HANCHE[1] + q["bas"])
    b = q["buste"]

    def buste(p):
        return porte(p, HANCHE, h, b)
    toile.alpha_composite(tourne(P["cheveux"], TETE, buste(TETE), b + q["cheveux"]))
    # le bas du corps s'ecrase vers le sol : les pieds ne bougent pas
    f = (SOL - HANCHE[1]) / (SOL - h[1])
    bas = P["bas"].transform((L, H), Image.AFFINE, (1, 0, 0, 0, f, (SOL + OY) * (1 - f)), Image.NEAREST)
    libre = tourne(P["libre"], LIBRE, buste(LIBRE), b + q["libre"])

    ep = buste(EPAULE)
    k, am = q["k_bras"], q["main"]
    po = (q["mx"], q["my"])
    l1, l2 = math.dist(EPAULE, COUDE) * k, math.dist(COUDE, POIGNET) * k
    dx, dy = po[0] - ep[0], po[1] - ep[1]
    n = min(math.hypot(dx, dy), l1 + l2 - .01)
    t = math.atan2(dy, dx)
    po = (ep[0] + n * math.cos(t), ep[1] + n * math.sin(t))
    u = (l1 * l1 - l2 * l2 + n * n) / (2 * n)
    v = math.sqrt(max(0, l1 * l1 - u * u)) * q["plie"]
    co = (ep[0] + u * math.cos(t) - v * math.sin(t), ep[1] + u * math.sin(t) + v * math.cos(t))

    def cap(a, b):
        return math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
    ah, aa = cap(ep, co) - cap(EPAULE, COUDE), cap(co, po) - cap(COUDE, POIGNET)
    bras = Image.new("RGBA", (L, H), (0, 0, 0, 0))
    lame(bras, lambda p: porte(p, POIGNET, po, am, k), q["k_lame"], q["vide"])
    bras.alpha_composite(tourne(P["haut"], EPAULE, ep, ah, k))
    d = ImageDraw.Draw(bras)
    for (x, y), r in ((ep, 46 * k if q["plie"] < 0 and q["my"] < 200 else 1), (co, 27 * k), (po, 17 * k)):   # les articulations, pour fermer les raccords
        d.ellipse([x + OX - r, y + OY - r, x + OX + r, y + OY + r], fill=(34, 37, 42, 255))
    bras.alpha_composite(tourne(P["avant"], COUDE, co, aa, k))
    bras.alpha_composite(tourne(P["main"], POIGNET, po, am, k))
    toile.alpha_composite(libre)
    if not q["devant"]:
        toile.alpha_composite(bras)
    toile.alpha_composite(tourne(P["buste"], HANCHE, h, b))
    toile.alpha_composite(bas)
    if q["devant"]:
        toile.alpha_composite(bras)
    return toile


def entre(a, b, k):
    return {n: a[n] + (b[n] - a[n]) * k if n != "devant" else max(a[n], b[n]) for n in a}


def les_ailes(k, temps=None):
    """Entre le manteau (0) et l'eventail (1) ; sous zero, elles se rabattent davantage."""
    im = Image.new("RGBA", (ai.L, ai.H), (0, 0, 0, 0))
    m = lambda a, b: tuple(m(x, y) for x, y in zip(a, b)) if isinstance(a, (tuple, list)) else a + (b - a) * k
    for i, (a, b) in enumerate(zip(ai.VARIANTES["manteau"], ai.VARIANTES["eventail"])):
        yeux = [(t, v, a[7][j][2]) for j, (t, v, _) in enumerate(m(a[7], b[7]))]
        im.alpha_composite(ai.aile(a[0], *(m(x, y) for x, y in zip(a[1:6], b[1:6])), a[6], yeux, 11 + 7 * i, temps))
    return im


def trainee(c, haut, bas, force):
    """La chute de l'epee, vue de face et derriere le corps : cinq filets droits, serres en haut, ouverts en bas."""
    g = Image.new("RGBA", (c.width // 2, c.height // 2), (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    for i, (coul, _, _) in enumerate(tr.ECLATS):
        n, e = 40, (i - 2)
        y1 = bas[1] - 34 * abs(e)
        for k in range(round(n * (1 - force)), n):
            for large, ton in ((9, coul), (4, tr.BLANC)):
                pts = []
                for u, cote in ((k / n, -1), ((k + 1) / n, -1), ((k + 1) / n, 1), (k / n, 1)):
                    x = haut[0] + (bas[0] - haut[0]) * u + e * (14 + 34 * math.sin(u * math.pi * .62))
                    pts.append(((x + cote * large * u ** 1.3) / 2, (haut[1] + (y1 - haut[1]) * u) / 2))
                d.polygon(pts, fill=ton + (255,))
    c.alpha_composite(g.resize(c.size, Image.NEAREST))


def impact(c, x, y, age):
    """Des eclats des cinq couleurs, qui jaillissent du point touche."""
    g = Image.new("RGBA", (c.width // 2, c.height // 2), (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    for i in range(16):
        a = math.radians(200 + 140 * i / 15 + 11 * math.sin(i * 5))
        r = (26 + 17 * age) * (1 + .5 * math.sin(i * 2.3))
        px, py = (x + r * math.cos(a)) / 2, (y + r * .8 * math.sin(a) + 5 * age * age) / 2
        t = max(0, 6.5 - age) * (1.2 if i % 3 == 0 else .8)
        ux, uy = math.cos(a) * t, math.sin(a) * t
        d.polygon([(px - ux, py - uy), (px - uy * .5, py + ux * .5), (px + ux, py + uy), (px + uy * .5, py - ux * .5)],
                  fill=(tr.BLANC if i % 4 == 0 else tr.ECLATS[i % 5][0]) + (255,))
    c.alpha_composite(g.resize(c.size, Image.NEAREST))


def guide(q, avance=0.0):
    """La figure seule sur le gris de la generation, sans ailes ni lame, a repeindre ; `avance` grandit la jambe de devant."""
    f = figure(dict(q, vide=1, k_lame=.001))
    if avance:
        z = Image.new("L", f.size, 0)
        ImageDraw.Draw(z).polygon([(x + OX, y + OY) for x, y in ((512, 960), (650, 960), (650, 1536), (488, 1536), (488, 1425), (512, 1400))], fill=255)
        jambe = Image.new("RGBA", f.size, (0, 0, 0, 0))
        jambe.paste(f, (0, 0), ImageChops.darker(z, f.getchannel("A")))
        f.paste((0, 0, 0, 0), (0, 0), jambe.getchannel("A"))
        f.alpha_composite(tourne(jambe, (560, 1000), (560, 1000), 0, 1 + avance))
    g = Image.new("RGBA", f.size, (128, 128, 128, 255))
    g.alpha_composite(f)
    lg, ht = GUIDE[0] / E_GUIDE, GUIDE[1] / E_GUIDE
    x, bas = OX + 512 - lg / 2, OY + 1620
    return g.convert("RGB").transform(GUIDE, Image.AFFINE, (1 / E_GUIDE, 0, x, 0, 1 / E_GUIDE, bas - ht), Image.BICUBIC)


def scene(q, voisins=True, balai=0, choc=None, secousse=(0, 0)):
    f = figure(q)
    w, h = round(L * ECHELLE), round(H * ECHELLE)
    p = Image.new("RGBA", f.size, (0, 0, 0, 0))      # couleurs premultipliees, puis contour net
    p.paste(f, (0, 0), f)
    p = p.convert("RGBa").resize((w, h), Image.BOX).convert("RGBA")
    p.putalpha(p.getchannel("A").point(lambda v: 255 if v > 127 else 0))
    c = dg.load(ph.DECOR).convert("RGBA")
    fx, fy = arc.feet(2)
    gx, gy = round(fx - (512 + OX) * ECHELLE), round(fy + 1 - (SOL + 7 + OY) * ECHELLE)
    dos = porte((512, 395), HANCHE, (HANCHE[0], HANCHE[1] + q["bas"]), q["buste"])
    al = les_ailes(q["ailes"])
    x, y = round(gx + (dos[0] + OX) * ECHELLE - ai.RX), round(gy + (dos[1] + OY) * ECHELLE - ai.RY)
    o = Image.new("RGBA", (260, 40), (0, 0, 0, 0))
    ImageDraw.Draw(o).ellipse([60, 8, 200, 31], fill=(10, 11, 18, 110))
    c.alpha_composite(o, (fx - 130, fy - 20))
    c.alpha_composite(al, (x, max(0, y)), (0, max(0, -y)))
    if balai:
        trainee(c, (fx, 70), (fx, fy + (150 if q["vide"] > 1 else -120)), balai)
    c.alpha_composite(p, (gx, max(0, gy)), (0, max(0, -gy)))
    seul = c.crop((fx - 260, 20, fx + 260, 620))
    if voisins:
        ph.invoque(c, "gobelin", 1)
        ph.invoque(c, "squelette", 3)
        arc.hero(c, ph.HEROS)
        if choc is not None:
            impact(c, fx, 640, choc)
    if secousse != (0, 0):
        c = ImageChops.offset(c, *secousse)
    return c.convert("RGB"), seul.resize((seul.width * 2, seul.height * 2), Image.NEAREST).convert("RGB")


def film():
    """Le geste, en images de 50 ms : l'elan se prend lentement, la frappe tombe en deux images, le retour est lent."""
    R, M, E, P, F = (POSES[n] for n in ("repos", "monte", "elan", "passe", "frappe"))
    v = [dict(q=R)] * 3
    v += [dict(q=entre(R, M, (k / 4) ** 1.5)) for k in range(1, 5)] + [dict(q=entre(M, E, 1 - (1 - k / 5) ** 2)) for k in range(1, 6)]
    v += [dict(q=dict(E, bas=E["bas"] - 3 * k, my=E["my"] - 3 * k)) for k in range(1, 5)]
    v += [dict(q=P, balai=.9), dict(q=dict(F, vide=1.3), balai=1, choc=0), dict(q=F, balai=.6, choc=1, secousse=(0, 10)),
          dict(q=F, balai=.3, choc=2, secousse=(3, -7))]
    v += [dict(q=dict(F, vide=2.5), choc=c, secousse=o) for c, o in ((3, (-2, 5)), (4, (0, -3)), (5, (0, 2)), (None, (0, 0)), (None, (0, 0)))]
    X = dict(M, mx=400, my=610, plie=.6, main=-6, k_lame=.9)          # le retour redescend devant le corps
    return v + [dict(q=entre(F, X, k / 4)) for k in range(1, 5)] + [dict(q=entre(X, R, k / 5)) for k in range(1, 5)]


def vue(a):
    return scene(**a)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier")
    ap.add_argument("--pose", choices=POSES)
    ap.add_argument("--boucle", action="store_true")
    ap.add_argument("--guide", action="store_true", help="les deux poses sur fond gris, a repeindre en img2img")
    a = ap.parse_args()
    if a.guide:
        for nom, avance in (("elan", 0), ("frappe", .16)):
            guide(POSES[nom], avance).save(os.path.join(a.dossier, f"premier_heros_{nom}_base.png"))
        raise SystemExit
    if a.boucle:
        tout = film()
        plan = [v for k, v in enumerate(tout) if v not in tout[:k]]            # une image tenue ne se rend qu'une fois
        with multiprocessing.Pool(max(1, min(8, os.cpu_count() // 2))) as salle:
            vues = salle.map(vue, plan, chunksize=1)
        vues = [vues[plan.index(v)] for v in tout]
        for j, suite in enumerate(("arene", "gros_plan")):
            f = [v[j] for v in vues]
            f[0].save(os.path.join(a.dossier, f"frappe_{suite}.webp"), save_all=True, append_images=f[1:], duration=[1200] + [50] * (len(f) - 1), loop=0,
                      lossless=True, method=1)
        print(len(tout), "images")
        raise SystemExit
    for nom in [a.pose] if a.pose else ("elan", "frappe"):
        ecran, seul = scene(POSES[nom])
        ecran.save(os.path.join(a.dossier, f"{nom}_arene.png"))
        seul.save(os.path.join(a.dossier, f"{nom}_gros_plan.png"))
