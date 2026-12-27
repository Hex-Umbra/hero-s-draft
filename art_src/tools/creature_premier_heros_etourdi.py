"""Le Premier Heros transforme, etourdi pendant deux tours : a genoux.

    python creature_premier_heros_etourdi.py <dossier> [--pose]     (etourdi.webp ; --pose, l'esquisse de la pose, etourdi_pose.png)
    python creature_premier_heros_etourdi.py <dossier> --guide      (premier_heros_genou_base.png, a repeindre : sans couleurs)

Le Recommencement a use ses forces : ses fils aspirent les couleurs du boss vers la fissure, puis se relachent. Il tombe a genoux, la tete basse, appuye sur son epee plantee, les fissures
eteintes. L'animation prend les sprites valides, debout et a genoux ; l'image de la chute vient de la figure articulee.
L'esquisse (`--pose`, `--guide`) a servi de depart a la repeinte : son buste, ses bras et son epee viennent de la meme figure.
"""
import argparse
import functools
import math
import multiprocessing
import os

from PIL import Image, ImageChops, ImageDraw

import creature_arc as arc
import creature_premier_heros as ph
import creature_premier_heros_ailes as ai
import creature_premier_heros_attaque as at
import creature_premier_heros_frappe as fr
import creature_premier_heros_transforme as tr
import decor_controle as dc
import decor_gabarit as dg

CHUTE = 440                                          # de combien le buste descend, dans la figure
NOIR, CORPS, CLAIR = (8, 9, 11), (28, 30, 35), (56, 60, 68)
CHEVEUX = [(120, 124, 130), (176, 180, 184), (214, 216, 216), (238, 238, 232)]


def eteint(im):
    """Les couleurs perdent leur eclat ; le blanc et l'encre ne bougent pas."""
    _, s, v = im.convert("RGB").convert("HSV").split()
    vif = ImageChops.darker(s.point(lambda a: 255 if a > 90 else 0), v.point(lambda a: 255 if a > 70 else 0))
    sombre = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, (30, 32, 40)), .58)
    r = im.copy()
    r.paste(sombre, (0, 0), ImageChops.darker(vif, im.getchannel("A")))
    return r


def membre(d, points, corps=CORPS, clair=CLAIR):
    for marge, ton, dx in ((6, NOIR, 0), (0, corps, 0), (-.42, clair, -.3)):
        for (x0, y0, r0), (x1, y1, r1) in zip(points, points[1:]):
            for k in range(41):
                t = k / 40
                r = r0 + (r1 - r0) * t
                x, y = x0 + (x1 - x0) * t + dx * r + fr.OX, y0 + (y1 - y0) * t + dx * r + fr.OY
                r = r + marge if marge >= 0 else r * -marge
                d.ellipse([x - r, y - r, x + r, y + r], fill=ton + (255,))


def meche(d, a, t, b, large, ton):
    haut, bas = [], []
    for k in range(25):
        u = k / 24
        x, y = ((1 - u) ** 2 * a[n] + 2 * u * (1 - u) * t[n] + u * u * b[n] for n in (0, 1))
        dx, dy = (2 * (1 - u) * (t[n] - a[n]) + 2 * u * (b[n] - t[n]) for n in (0, 1))
        n, e = math.hypot(dx, dy) or 1, large / 2 * math.sin(math.pi * (.16 + .84 * u)) ** .8
        haut.append((x - dy / n * e + fr.OX, y + dx / n * e + fr.OY))
        bas.append((x + dy / n * e + fr.OX, y - dx / n * e + fr.OY))
    d.polygon(haut + bas[::-1], fill=ton + (255,))


def tete(toile, x, y):
    """La tete penchee, vue par le dessus du crane : la raie au milieu, les cheveux qui tombent devant le visage."""
    d = ImageDraw.Draw(toile)

    def b(cx, cy, rx, ry, ton):
        d.ellipse([x + cx - rx + fr.OX, y + cy - ry + fr.OY, x + cx + rx + fr.OX, y + cy + ry + fr.OY], fill=ton + (255,))
    b(0, 62, 58, 78, NOIR)                           # le visage, dans l'ombre
    b(0, 60, 50, 70, CORPS)
    for c in (-1, 1):                                # les paupieres closes
        d.line([(x + c * 14 + fr.OX, y + 78 + fr.OY), (x + c * 40 + fr.OX, y + 72 + fr.OY)], fill=(120, 126, 136, 255), width=5)
    b(0, 0, 92, 86, CHEVEUX[0])
    b(0, -3, 86, 80, CHEVEUX[2])
    for c in (-1, 1):
        for k, (bout, tire, large) in enumerate((((104, 330), (128, 90), 56), ((74, 372), (112, 120), 50), ((46, 318), (92, 110), 42), ((20, 262), (66, 84), 30), ((128, 262), (142, 60), 44))):
            for part, ton in ((1.18, CHEVEUX[0]), (1, CHEVEUX[1 + k % 2]), (.34, CHEVEUX[3])):
                meche(d, (x + c * 8 * k * .5, y - 70), (x + c * tire[0], y + tire[1] - 60), (x + c * bout[0] + 6 * k * (c < 0), y + bout[1] - 20 * (c > 0)), large * part, ton)
    for k in range(-3, 4):                           # la frange, devant le front
        for part, ton in ((1.3, CHEVEUX[0]), (1, CHEVEUX[1 + k % 2])):
            meche(d, (x + k * 5, y - 60), (x + k * 15, y + 20), (x + k * 11 + 5, y + 118 - 9 * abs(k) + 16 * (k % 2)), 19 * part, ton)
    for k in range(-5, 6):                           # le crane, en stries depuis la raie
        meche(d, (x + k * 2, y - 82), (x + k * 22, y - 66), (x + k * 17, y + 26 - abs(k) * 2), 9, CHEVEUX[(0, 3)[k % 2]])


def pose(souffle=0):
    """La figure a genoux ; `souffle`, de 0 a 1, souleve un peu le buste."""
    P, toile = fr.pieces(), Image.new("RGBA", (fr.L, fr.H), (0, 0, 0, 0))
    d = ImageDraw.Draw(toile)
    chute = CHUTE - 9 * souffle

    def h(p):
        return p[0], p[1] + chute
    # les cheveux de derriere retombent contre le dos
    for c in (-1, 1):
        for k, (tx, ty, bx, by, large) in enumerate(((190, 330, 236, 640, 66), (150, 380, 206, 735, 74), (110, 420, 160, 800, 78), (60, 420, 100, 760, 80), (214, 270, 292, 520, 40))):
            for part, ton in ((1.12, CHEVEUX[0]), (.94, (160, 164, 170) if k % 2 else (146, 150, 156)), (.22, CHEVEUX[1])):
                meche(d, h((512 + c * 40, 250)), h((512 + c * tx, ty)), h((512 + c * bx, by)), large * part, ton)
    # le pagne en flaque, puis les cuisses, vers le joueur
    d.polygon([(px + fr.OX, py + fr.OY) for px, py in ((372, 1230), (322, 1400), (276, 1468), (300, 1480), (340, 1472), (352, 1497), (420, 1484), (512, 1496), (600, 1484), (664, 1497),
               (690, 1470), (742, 1482), (764, 1462), (716, 1400), (664, 1230))], fill=NOIR + (255,))
    for c, x in ((-1, 412), (1, 616)):
        membre(d, [(512 + c * 66, 1270, 70), (x, 1392, 84)], (15, 21, 24), (24, 32, 36))       # la cuisse, sous le tissu
        for k in range(6):                           # les plis, tendus par le genou
            y = 1262 + 25 * k
            q = [(512 + c * (6 + 3 * k) + c * t * 16, y + 46 * (t / 9) ** 1.6 - 10 * math.sin(math.pi * t / 9)) for t in range(10)]
            for dy, ton, large in ((0, NOIR, 7), (7, (46, 58, 62), 3)):
                d.line([(a + fr.OX, b + dy + fr.OY) for a, b in q], fill=ton + (255,), width=large)
        membre(d, [(x + c * 6, 1424, 58), (x + c * 8, 1436, 56)])                               # le genou nu
        for q in (((-40, -14), (-14, -34), (18, -32), (42, -8)), ((-14, -34), (-20, 4), (2, 26), (26, 2), (18, -32)), ((2, 26), (0, 50)), ((-20, 4), (-48, 18)), ((26, 2), (48, 20))):
            d.line([(x + c * 7 + a + fr.OX, 1430 + b + fr.OY) for a, b in q], fill=NOIR + (255,), width=5)
        d.line([(x + c * 7 - 8 + fr.OX, 1416 + fr.OY), (x + c * 7 - 2 + fr.OX, 1436 + fr.OY)], fill=(120, 126, 136, 255), width=6)
        for k in range(7):                           # la frange du pagne, autour du genou
            fx = x + (k - 3) * 25
            d.polygon([(fx - 13 + fr.OX, 1378 + abs(k - 3) * 9 + fr.OY), (fx + 13 + fr.OX, 1378 + abs(k - 3) * 9 + fr.OY), (fx + 3 * (k % 3 - 1) + fr.OX, 1404 + abs(k - 3) * 15 + 9 * (k % 2) + fr.OY)], fill=(12, 17, 20, 255))
    # le buste, sans sa tete, tasse sur lui-meme
    buste, bas = P["buste"].copy(), P["bas"].copy()
    d2 = ImageDraw.Draw(buste)
    d2.rectangle([0, 0, fr.L, 262 + fr.OY], fill=(0, 0, 0, 0))
    d2.rectangle([706 + fr.OX, 0, fr.L, fr.H], fill=(0, 0, 0, 0))
    toile.alpha_composite(fr.tourne(P["libre"], fr.LIBRE, h((652, 352)), -9))
    toile.alpha_composite(fr.tourne(buste, fr.HANCHE, h((512, 652)), 0, .97))
    zone = Image.new("L", bas.size, 0)
    bord = [(330, 760), (380, 800), (412, 782), (440, 836), (470, 812), (500, 880), (528, 836), (560, 866), (590, 806), (620, 826), (650, 776), (700, 790)]
    ImageDraw.Draw(zone).polygon([(x + fr.OX, y + fr.OY) for x, y in [(330, 500)] + bord + [(700, 500)]], fill=255)
    bas.putalpha(ImageChops.darker(bas.getchannel("A"), zone))
    k, xc = 1.1, 512 + fr.OX
    toile.alpha_composite(bas.transform(bas.size, Image.AFFINE, (1 / k, 0, xc - xc / k, 0, 1, -chute), Image.NEAREST))
    # le bras arme : la main sur la garde, l'epee plantee
    ep, po = h((372, 356)), (236, 905)
    l1, l2 = math.dist(fr.EPAULE, fr.COUDE), math.dist(fr.COUDE, fr.POIGNET)
    dx, dy = po[0] - ep[0], po[1] - ep[1]
    n, t = math.hypot(dx, dy), math.atan2(dy, dx)
    u = (l1 * l1 - l2 * l2 + n * n) / (2 * n)
    v = math.sqrt(max(0, l1 * l1 - u * u))
    v = -v if u * math.sin(t) - v * math.cos(t) > u * math.sin(t) + v * math.cos(t) else v
    co = ep[0] + u * math.cos(t) - v * math.sin(t), ep[1] + u * math.sin(t) + v * math.cos(t)

    def cap(a, b):
        return math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
    fr.lame(toile, lambda p: fr.porte(p, fr.POIGNET, po, 3), 1, 1)
    ImageDraw.Draw(toile).rectangle([0, fr.SOL - 14 + fr.OY, 330 + fr.OX, fr.H], fill=(0, 0, 0, 0))      # la pointe est sous le sol
    toile.alpha_composite(fr.tourne(P["haut"], fr.EPAULE, ep, cap(ep, co) - cap(fr.EPAULE, fr.COUDE)))
    for (x, y), r in ((ep, 40), (co, 27), (po, 17)):
        d.ellipse([x + fr.OX - r, y + fr.OY - r, x + fr.OX + r, y + fr.OY + r], fill=(34, 37, 42, 255))
    toile.alpha_composite(fr.tourne(P["avant"], fr.COUDE, co, cap(co, po) - cap(fr.COUDE, fr.POIGNET)))
    toile.alpha_composite(fr.tourne(P["main"], fr.POIGNET, po, 3))
    toile = eteint(toile)
    for part, ton in ((1.1, NOIR), (.72, (96, 100, 112))):      # le coeur ne brule plus
        ImageDraw.Draw(toile).polygon([(512 + (x - 512) * part + fr.OX, h((0, 652))[1] + (415 + (y - 415) * part - 640) * .97 + fr.OY) for x, y in tr.COEUR], fill=ton + (255,))
    tete(toile, *h((506, 232)))
    return toile


# les ailes a terre : attache, deux points de passage, pointe, depuis le dos ; dans l'ordre des VARIANTES
TERRE = [((0, -10), (44, -84), (118, -40), (126, 96)), ((-12, -8), (-104, -92), (-130, 128), (-262, 132)), ((12, -8), (96, -78), (150, 138), (270, 146)),
         ((-10, 10), (-66, 20), (-78, 168), (-196, 172)), ((10, 10), (62, 26), (92, 176), (206, 178))]
FISSURE = (1306, 150)                                # d'ou pendent les fils du Recommencement
# ou ils le tiennent, dans chaque sprite (demande du proprietaire, 27/12/2026), dans l'ordre de at.COULEURS : le vert et le
# rouge aux epaules, le bleu et le violet aux jambes, l'orange a la tete
ATTACHES = dict(genou=((50, 50), (66, 180), (88, 14), (130, 50), (120, 180)), debout=((44, 64), (62, 215), (76, 14), (112, 64), (96, 215)),
                plie=((212, 258), (224, 400), (248, 208), (276, 258), (258, 400)))


def trou(i):
    """Le point du trou d'ou sort le fil `i`."""
    return FISSURE[0] + (i - 2) * 7, FISSURE[1] + (i % 2) * 14


def noeuds(nom, x, y, souffle=0):
    """Les cinq attaches a l'ecran, le sprite `nom` pose en (x, y) ; le souffle ne leve pas les jambes."""
    return [(x + a, y + b - (0 if i in (1, 4) else souffle)) for i, (a, b) in enumerate(ATTACHES[nom])]


def faisceau(x, y):
    """Les cinq fils noues au meme endroit : le sommet du cocon."""
    return [(x + (i - 2) * 13, y + abs(i - 2) * 5) for i in range(5)]


@functools.lru_cache(4)
def ailes(k, temps):
    """Du manteau (0) aux ailes effondrees (1) : elles palissent, leurs yeux se ferment."""
    im = Image.new("RGBA", (ai.L, ai.H), (0, 0, 0, 0))
    for i, (a, t) in enumerate(zip(ai.VARIANTES["manteau"], TERRE)):
        p = [tuple(u + (v - u) * k for u, v in zip(q, z)) for q, z in zip(a[1:5], t)]
        im.alpha_composite(ai.aile(ai.mele(a[0], (70, 74, 88), .6 * k), *p, a[5], a[6], a[7], 11 + 7 * i, temps, k > .5))
    return im


GENOU = os.path.join(fr.DOSSIER, "premier_heros_genou.aseprite")
COEUR_G = (86, 83)                                   # le coeur, dans le sprite a genoux


def respire(im, n):
    """Le sprite a genoux, la poitrine soulevee de n pixels : les hanches, l'epee et la main posee dessus ne bougent pas."""
    if not n:
        return im
    haut = im.crop((0, 0, im.width, 134))
    ImageDraw.Draw(haut).rectangle([0, 0, 44, 134], fill=(0, 0, 0, 0))
    r = im.copy()
    vide = Image.new("RGBA", (im.width - 45, 134 - 2 * n), (0, 0, 0, 0))
    r.paste(vide, (45, 0))
    r.alpha_composite(haut, (0, 0), (0, n))
    return r


@functools.lru_cache(2)
def plie(vif=False):
    """L'image de la chute, par la figure articulee, a la taille du jeu ; `vif`, avec ses couleurs, pour le reveil."""
    f = fr.figure(dict(fr.REPOS, bas=170, my=915, buste=5, cheveux=6))
    f = f if vif else eteint(f)
    p = Image.new("RGBA", f.size, (0, 0, 0, 0))
    p.paste(f, (0, 0), f)
    p = p.convert("RGBa").resize((round(fr.L * fr.ECHELLE), round(fr.H * fr.ECHELLE)), Image.BOX).convert("RGBA")
    p.putalpha(p.getchannel("A").point(lambda v: 255 if v > 127 else 0))
    return p


def fils(c, ancres, mou, force, temps):
    """Les cinq fils du Recommencement, de leurs attaches a la fissure : tendus, des eclats y remontent ; mous, ils tombent au sol."""
    def dessin(d):
        for i, ton in enumerate(at.COULEURS):
            a, b = ancres[i], trou(i)
            m = (a[0] + b[0]) / 2 + (i - 2) * 26 * mou, (a[1] + b[1]) / 2 + mou * (330 + 34 * i)
            pts = []
            for k in range(61):
                t = k / 60
                px, py = ((1 - t) ** 2 * a[n] + 2 * t * (1 - t) * m[n] + t * t * b[n] for n in (0, 1))
                pts.append((px / 2, min(py, 498 + 9 * i + 5 * math.sin(k * .5 + i)) / 2))
            for (p, q), k in zip(zip(pts, pts[1:]), range(60)):
                eclat = force and (k / 60 * 3 - temps * .5 + i * .37) % 1 < .3
                d.line([p, q], fill=(tr.BLANC if eclat and k % 4 < 2 else ai.mele(ton, (92, 96, 110), .5 * mou)) + (255,), width=3 if eclat else 1)
    at.dessus(c, dessin)


def poussiere(c, x, y, age):
    """Le choc des genoux : des eclats clairs s'ecartent au ras du sol."""
    def dessin(d):
        for k in range(22):
            t = math.tau * k / 22
            r, g = 62 + age * (24 + 7 * (k % 3)), max(0, 15 - 2.4 * age) * (1, .7, .5)[k % 3]
            px, py = x + r * 1.25 * math.cos(t), y + r * .3 * math.sin(t) - (9 - age) * age * (.4 + .3 * (k % 2))
            if g > 1:
                d.polygon([((px + u * g) / 2, (py + v * g * .7) / 2) for u, v in ((-1, .2), (-.3, -1), (.8, -.5), (1, .4), (0, 1))], fill=((168, 174, 194), (204, 208, 220))[k % 2] + (255,))
    at.dessus(c, dessin)


# figure, souffle, ailes (0 debout, 1 a terre), duree, et les effets : fils (mou, force), poussiere, secousse
FILM = [("repos", 0, 0, 800)]
FILM += [("eteint" if i in (3, 6, 8, 9) else "repos", 0, .04 * (i % 2), 65, dict(fils=(.02 + .02 * (i % 2), 1))) for i in range(10)]
FILM += [("eteint", 0, .08, 160, dict(fils=(.1, 0))), ("plie", 0, .25, 70, dict(fils=(.3, 0))),
         ("genou", 0, .5, 60, dict(fils=(.55, 0), poussiere=0, secousse=(0, 16))), ("genou", 0, .75, 50, dict(fils=(.8, 0), poussiere=1, secousse=(-5, -9)))]
FILM += [("genou", 0, min(1, .92 + .08 * i), 50, dict(fils=(1, 0), poussiere=2 + i, secousse=s)) for i, s in enumerate(((3, 6), (-2, -3), (0, 1), (0, 0)))]
FILM += [("genou", round((1 - math.cos(math.tau * k / 12)) * .95), 1, 150, dict(fils=(1, 0))) for k in range(24)]


def vue(plan):
    i, (nom, souffle, k, _, *reste), debout, genou = plan
    e = reste[0] if reste else {}
    c = dg.load(ph.DECOR).convert("RGBA")
    fx, fy = arc.feet(2)
    if nom == "genou":
        p, x = respire(genou, souffle), fx - 5 - COEUR_G[0]
    elif nom == "plie":
        p, x = plie(), round(fx - (512 + fr.OX) * fr.ECHELLE)
    else:
        p, x = debout if nom == "repos" else eteint(debout), fx - debout.width // 2
    y = round(fy + 1 - (fr.SOL + 7 + fr.OY) * fr.ECHELLE) if nom == "plie" else fy - (p.height - ai.MARGE - 1)
    if nom == "plie":
        o = Image.new("RGBA", (200, 40), (0, 0, 0, 0))
        ImageDraw.Draw(o).ellipse([30, 8, 170, 32], fill=(10, 11, 18, 110))
        c.alpha_composite(o, (fx - 100, fy - 20))
    dos = dict(genou=y + COEUR_G[1] - souffle, plie=round(fy - (fr.SOL - 395 - 170) * fr.ECHELLE)).get(nom, y + ai.DOS[1])
    yo = dos - ai.RY
    c.alpha_composite(ailes(k, None), (fx - 5 - ai.RX, max(0, yo)), (0, max(0, -yo)))
    if "fils" in e:
        fils(c, noeuds("genou" if nom == "genou" else "plie" if nom == "plie" else "debout", x, y, souffle), *e["fils"], i)
    c.alpha_composite(p, (x, max(0, y)), (0, max(0, -y)))
    if "poussiere" in e:
        poussiere(c, fx, fy, e["poussiere"])
    ph.invoque(c, "gobelin", 1)
    ph.invoque(c, "squelette", 3)
    arc.hero(c, ph.HEROS)
    t = c.copy()
    t.paste(c, e.get("secousse", (0, 0)))
    return t.convert("RGB")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier")
    ap.add_argument("--pose", action="store_true", help="l'esquisse de la pose, sans l'animation")
    ap.add_argument("--guide", action="store_true", help="la pose sans couleurs, sur le gris de la generation")
    a = ap.parse_args()
    im = pose() if a.guide or a.pose else None
    if a.guide:
        g = Image.new("RGBA", im.size, (128, 128, 128, 255))
        g.alpha_composite(im)
        g.convert("L").crop((fr.OX, 512 + fr.OY, fr.OX + 1024, 1536 + fr.OY)).convert("RGB").save(os.path.join(a.dossier, "premier_heros_genou_base.png"))
        raise SystemExit
    if a.pose:
        fond = Image.new("RGBA", im.size, (120, 126, 134, 255))
        fond.alpha_composite(im)
        fond.crop((fr.OX, 420 + fr.OY, fr.OX + 1024, 1536 + fr.OY)).convert("RGB").save(os.path.join(a.dossier, "etourdi_pose.png"))
        raise SystemExit
    debout, genou = dc.flat(ai.SPRITE, "etourdi_debout"), dc.flat(GENOU, "etourdi_genou")
    with multiprocessing.Pool(6) as salle:
        f = salle.map(vue, [(i, p, debout, genou) for i, p in enumerate(FILM)], chunksize=1)
    f[0].save(os.path.join(a.dossier, "etourdi.webp"), save_all=True, append_images=f[1:], duration=[p[3] for p in FILM], loop=0, lossless=True, method=1)
