"""Le vieux Premier Heros souleve, puis cambre : les deux figures repeintes, retouchees et montees en sprites.

    python creature_premier_heros_souleve_figure.py [--arene DOSSIER]     (--arene : les sprites deja ecrits, dans l'arene du Vide)

Lit premier_heros_<pose>_figure_brute.png et _masque_brut.png, ecrit la figure, le masque et le sprite de chaque pose.
Souleve (graine 702649) : les yeux gris au lieu de jaunes, le trou de l'epauliere bouche, l'ecorce de la figure assise,
l'agrafe sur la lame. Cambre (graine 564058) : la ceinture rouillee au lieu de l'or, les restes de fond de la cape otes.
Les cornes, l'epee brisee et les fissures sont sur leurs propres calques : la scene les anime a part.
"""
import argparse
import math
import os

from PIL import Image, ImageChops, ImageDraw

import creature_arc as arc
import creature_grille as grille
import creature_premier_heros as ph
import creature_premier_heros_fils as fl
import creature_premier_heros_frappe as fr
import creature_premier_heros_souleve as so
import creature_premier_heros_transforme as tr
import decor_controle as dc
import decor_gabarit as dg
from creature_layers import _lab, own_palette, write

DX = dict(souleve=22, cambre=116)                    # de la figure assise vers la toile de la pose
DY = -110


def fichier(nom, quoi):
    return os.path.join(fr.DOSSIER, f"premier_heros_{nom}_{quoi}")


def pieces(nom, taille, dessine):
    """Un calque de pieces de la figure assise, a la place de la pose."""
    f = so.Figure()
    dessine(f)
    x, y = so.OX - DX[nom], so.OY - DY
    return f.im.crop((x, y, x + taille[0], y + taille[1]))


def teinter(im, zone, choix, change):
    """Change en HSV les pixels de la zone que `choix` retient."""
    z = im.crop(zone).convert("HSV")
    p = z.load()
    for y in range(z.height):
        for x in range(z.width):
            if choix(*p[x, y]):
                p[x, y] = change(*p[x, y])
    im.paste(z.convert("RGB"), zone[:2])


def souleve(im, masque):
    # les yeux : gris et fatigues, plus jaunes
    for zone in ((606, 152, 640, 176), (660, 160, 692, 180)):
        teinter(im, zone, lambda h, s, v: 18 <= h <= 48 and s > 110 and v > 90, lambda h, s, v: (140, 18, min(255, v + 10)))
    # le trou de l'epauliere : du fer pris juste au-dessus
    z = Image.new("L", im.size, 0)
    ImageDraw.Draw(z).ellipse([804, 256, 860, 312], fill=255)
    im.paste(ImageChops.offset(im, 0, 54), (0, 0), z)
    # un reste de fond entre les jambes, deux taches claires au bas de la cape
    d = ImageDraw.Draw(im)
    d.rectangle([612, 1240, 628, 1262], fill=(18, 32, 42))
    teinter(im, (850, 1090, 915, 1290), lambda h, s, v: v > 120, lambda h, s, v: (142, 120, 48))

    def ecorce(f):
        f.src = f.src.copy()
        z = Image.new("L", f.src.size, 0)
        zh, zs, _ = f.src.convert("RGB").convert("HSV").split()
        z.paste(ImageChops.multiply(zh.point(lambda v: 255 if 60 <= v <= 115 else 0), zs.point(lambda v: 255 if v > 60 else 0)))
        so.PIECES["ecorce"] = ([(262, 372), (310, 318), (386, 320), (478, 462), (442, 492), (398, 446), (330, 400), (272, 392)], (372, 380))
        f.piece("ecorce", (372, 330), 6, 1.12, 1.12)

    def agrafe(f):
        so.PIECES["agrafe"] = ([(516, 924), (584, 924), (584, 992), (516, 992)], (550, 958))
        f.piece("agrafe", (331 - DX["souleve"], 1010 - DY), 3, .92, .92)
    for dessine in (ecorce, agrafe):
        p = pieces("souleve", im.size, dessine)
        im.paste(p, (0, 0), p)
        masque.paste(255, (0, 0), p.getchannel("A"))
    return dict(derriere=[("Corne gauche", pieces("souleve", im.size, lambda f: f.piece("corne_g", (735, 268), 0)))],
                devant=[("Corne droite", pieces("souleve", im.size, lambda f: f.piece("corne_d", (440, 362), 0)))])


MILIEU = dict(souleve=78, cambre=130)                  # dans le sprite : l'axe du corps
# ou chaque fil se branche, derriere lui, dans l'ordre de at.COULEURS : epaule, jambe, tete, epaule, jambe
ATTACHES = dict(souleve=((30, 50), (56, 200), (86, 14), (118, 50), (96, 200)), cambre=((84, 62), (110, 205), (130, 24), (174, 62), (152, 205)))
COEUR = (665, 440)
FISSURES = [(tr.VERT, [COEUR, (596, 414), (548, 366), (478, 330), (420, 338)]), (tr.ORANGE, [COEUR, (650, 398), (672, 352), (656, 306), (668, 262)]),
            (tr.ROUGE, [COEUR, (738, 410), (792, 372), (852, 330), (916, 330)]), (tr.BLEU, [COEUR, (626, 498), (596, 540), (606, 602)]),
            (tr.VIOLET, [COEUR, (708, 496), (742, 540), (724, 592)])]


def cambre(im, masque):
    teinter(im, (490, 590, 880, 750), lambda h, s, v: 18 <= h <= 40 and s > 80, lambda h, s, v: (13, min(255, s + 25), round(v * .92)))
    # les restes de fond, clairs, dans les dechirures de la cape
    p, m = im.load(), masque.load()
    for x0, x1 in ((40, 535), (830, 1302)):
        for y in range(1000, 1230):
            for x in range(x0, x1):
                if max(p[x, y]) > 100:
                    m[x, y] = 0

    def fendre(f):
        def place(q):
            return q[0] - DX["cambre"], q[1] - DY
        so.fendre(f, place(COEUR), [(ton, [place(q) for q in t]) for ton, t in FISSURES])
    t = im.size
    return dict(derriere=[], devant=[("Fissures", pieces("cambre", t, fendre)), ("Corne droite", pieces("cambre", t, lambda f: f.piece("corne_d", (222, 336), -24))),
                                     ("Corne gauche", pieces("cambre", t, lambda f: f.piece("corne_g", (836, 240), 26))), ("Épée brisée", pieces("cambre", t, so.epee_brisee))])


def reduire(im, couleurs):
    """La grille fine du workflow (moyenne des seuls pixels peints, alpha tranche, palette en Lab), sur toute la toile."""
    t = round(im.width * so.ECHELLE), round(im.height * so.ECHELLE)
    p = im.convert("RGBa").resize(t, Image.BOX).convert("RGBA")
    a = p.getchannel("A").point(lambda v: 255 if v >= 128 else 0)
    px, al = p.load(), a.load()
    cases = [(x, y) for y in range(t[1]) for x in range(t[0]) if al[x, y]]
    palette = own_palette([px[c][:3] for c in cases], final=couleurs)
    labs, memo = [_lab(v) for v in palette], {}
    out = Image.new("RGBA", t, (0, 0, 0, 0))
    o = out.load()
    for c in cases:
        v = px[c][:3]
        if v not in memo:
            lv = _lab(v)
            memo[v] = palette[min(range(len(palette)), key=lambda i: math.dist(lv, labs[i]))]
        o[c] = memo[v] + (255,)
    return out, palette


def arene(nom, haut, flux):
    """Le sprite au-dessus du sol, tenu par les fils ; `haut`, les pixels entre ses pieds et le sol ; `flux`, la lumiere dans les fils."""
    p = dc.flat(fichier(nom, "sprite.aseprite").replace("_sprite", ""), "arene_" + nom)
    c = dg.load(ph.DECOR).convert("RGBA")
    fx, fy = arc.feet(2)
    o = Image.new("RGBA", (200, 40), (0, 0, 0, 0))
    ImageDraw.Draw(o).ellipse([36, 9, 164, 31], fill=(10, 11, 18, 100))
    c.alpha_composite(o, (fx - 100, fy - 20))
    milieu = MILIEU[nom]
    y = fy - haut - (p.height - grille.MARGE)
    x = fx - milieu
    fl.dessiner(c, [fl.branche(i, (x + px, y + py)) for i, (px, py) in enumerate(ATTACHES[nom])], flux)
    c.alpha_composite(p, (x, y))
    arc.hero(c, ph.HEROS)
    return c.convert("RGB")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--arene", metavar="DOSSIER")
    a = ap.parse_args()
    if a.arene:
        for nom, haut, flux in (("souleve", 52, None), ("cambre", 60, .4)):
            arene(nom, haut, flux).save(os.path.join(a.arene, nom + "_arene.png"))
        raise SystemExit
    for nom, retouche in (("souleve", souleve), ("cambre", cambre)):
        im = Image.open(fichier(nom, "figure_brute.png")).convert("RGB")
        masque = Image.open(fichier(nom, "masque_brut.png")).convert("L").point(lambda v: 255 if v > 127 else 0)
        calques = retouche(im, masque)
        im.save(fichier(nom, "figure.png"))
        masque.save(fichier(nom, "masque.png"))
        corps = im.convert("RGBA")
        corps.putalpha(masque)
        tout, palette = [], set()
        for titre, c, n in [(t, c, 10) for t, c in calques["derriere"]] + [(grille.CREATURE, corps, 32)] + [(t, c, 12) for t, c in calques["devant"]]:
            r, p = reduire(c, n)
            tout.append((titre, r))
            palette |= set(p)
        b = [r.getbbox() for _, r in tout]
        x0, y0, x1, y1 = min(q[0] for q in b) - grille.BORD, min(q[1] for q in b) - grille.BORD, max(q[2] for q in b) + grille.BORD, max(q[3] for q in b) + grille.MARGE
        tout = [(t, r.crop((x0, y0, x1, y1))) for t, r in tout]
        write(f"premier_heros_{nom}_grille", tout, fichier(nom, "sprite.aseprite").replace("_sprite", ""), tuple(t for t, _ in tout), sorted(palette))
        corps = dict(tout)[grille.CREATURE]
        print(nom, tout[0][1].size, "corps", corps.getbbox(), len(palette), "couleurs ;", ", ".join(t for t, _ in tout))
