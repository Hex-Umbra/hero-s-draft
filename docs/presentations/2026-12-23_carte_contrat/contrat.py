"""Les maquettes de la carte Contrat du Marchand d'ames : trois directions, trois Contrats, en grand et en main.

    python ../../docs/presentations/2026-12-23_carte_contrat/contrat.py     (depuis art_src/tools)

Ecrit img/<version>_<contrat>.webp (la carte), img/<version>_<levee|repos>.webp (l'ecran) et .work/contrat_planche.png.
La face de carte est celle retenue le 18/12 (noms.py : chatons, coin brule, nom en bas) ; l'arene et le parchemin sont
ceux de parchemins.py. Un pixel du dessin vaut un pixel du cadre. Les valeurs sont celles de M79 a l'acte 4.
C'est une maquette, pas le jeu.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(ICI, "..", "2026-12-23_parchemins_du_marchand"), os.path.join(ICI, "..", "2026-12-18_nom_des_cartes")]
import parchemins as Pa
import noms as N

P, C, U, FP = N.P, N.C, N.U, N.FP
OX, OY = N.MG, N.MG + N.EX                     # le coin de la carte, en pixels de cadre
OR = P.OR
POURPRE = [(40, 14, 40), (74, 30, 72), (112, 52, 104), (158, 88, 146)]
P.CADRES.append(dict(nom="Pourpre et or", t=4, contour=(18, 8, 20), rampe=POURPRE))
P.GEMME.append((196, 40, 48))
C.FOND["contrat"] = (46, 26, 50)
MARCHAND = 5
CONTRATS = {
    "force": ("FORCE", [("status:might", "+5", None)], "+5 Puissance", (250, 150, 50)),
    "mana": ("MANA", [("gain_mana", "+1 / tour", None)], "+1 mana par tour", (70, 200, 230)),
    "sang": ("SANG", [("heal", "+16", None)], "+16 PV", (235, 70, 80)),
}
OS = [(74, 74, 82), (124, 122, 128), (172, 168, 168), (214, 210, 204)]


def melange(a, b, t):
    return tuple(round(u + (v - u) * t) for u, v in zip(a, b))


def lueur(g, x, y, c, fond, rayons):
    for k, r in enumerate(rayons):
        g.rond(x, y, r, melange(fond, c, .16 + .16 * k), r * .9)


def plume(g, x, y, l, a):
    """Une plume noire, la pointe en (x, y), inclinee de `a` degres."""
    ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))

    def p(u, v):
        return x + u * ca - v * sa, y + u * sa + v * ca
    g.forme([p(l * .22, -1.2), p(l * .4, -4.4), p(l * .8, -4.6), p(l * 1.02, 0), p(l * .75, 3.6), p(l * .36, 2.8)], Pa.NOIR)
    g.forme([p(l * .28, -.8), p(l * .42, -3), p(l * .78, -3.2), p(l * .94, 0), p(l * .72, 2.2), p(l * .38, 1.6)], (66, 48, 84))
    g.forme([p(l * .4, -2.4), p(l * .76, -2.6), p(l * .9, -.4), p(l * .4, -.4)], (116, 88, 140))
    g.forme([p(0, -.4), p(l * .3, -1), p(l * .9, -.4), p(l * .9, .5), p(l * .3, 1), p(0, .4)], OR[2])


def scene_contrat(sorte):
    """A : le contrat pose sur le pupitre du Marchand, la plume et la bougie."""
    g = Pa.Dessin(60, 48)
    c, fond = CONTRATS[sorte][3], (30, 14, 34)
    g.boite(0, 0, 60, 48, fond)
    for x in range(0, 60, 12):
        g.boite(x, 0, x + 1, 36, (42, 20, 46))
    lueur(g, 30, 20, c, fond, (27, 21))
    g.boite(0, 37, 60, 48, (58, 32, 30))
    g.boite(0, 37, 60, 38.2, (104, 62, 46))
    g.boite(0, 43, 60, 44, (42, 22, 24))
    g.boite(5, 26, 10, 39, (226, 206, 170))         # la bougie
    g.boite(8, 26, 10, 39, (170, 136, 104))
    g.boite(3, 38, 12, 40.5, OR[1])
    g.forme([(7.5, 17), (10, 23), (7.5, 26), (5, 23)], (255, 170, 60))
    g.forme([(7.5, 20), (8.8, 23.4), (7.5, 25.4), (6.2, 23.4)], (255, 240, 170))
    Pa.feuille(g, 17, 7, 26, 32, Pa.PAPIER)
    Pa.symbole(g, sorte, 30, 21, 8)
    for y, l in ((31.6, 17), (34.6, 12)):
        g.boite(21, y, 21 + l, y + 1.1, Pa.PAPIER[1])
    plume(g, 38, 37, 25, -62)
    return g.rendu()


def scene_main(sorte):
    """C : la main grise du Marchand, paume ouverte, tend ce qu'il offre."""
    g = Pa.Dessin(60, 48)
    c, fond = CONTRATS[sorte][3], (30, 12, 30)
    g.boite(0, 0, 60, 48, fond)
    lueur(g, 30, 18, c, fond, (30, 23, 16))

    def doigt(pts, l=4.6):
        for w, col in ((l + 2.4, Pa.NOIR), (l, OS[1]), (l - 2.2, OS[2])):
            g.pal.add(col)
            q = [(x * Pa.K, y * Pa.K) for x, y in pts]
            g.d.line(q, fill=col, width=round(w * Pa.K), joint="curve")
            for x, y in q:
                e = w * Pa.K / 2
                g.d.ellipse((x - e, y - e, x + e, y + e), fill=col)
        for x, y in pts[1:-1]:
            g.rond(x, y, 1.1, OS[3])
    for k in (3, 2, 1, 0):                         # les quatre doigts, le plus loin d'abord
        doigt([(38 - k, 39 - 2.2 * k), (46 - k, 36 - 2.6 * k), (51 - 1.6 * k, 30 - 2.6 * k), (51 - 2.4 * k, 24.5 - 2.4 * k)], 3.8)
    g.forme([(10, 36), (20, 33.5), (34, 35.5), (43, 36), (41, 43), (30, 46), (16, 46.5), (8, 45)], Pa.NOIR)
    g.forme([(10, 37.4), (20, 35), (34, 37), (41.4, 37.4), (39.6, 42), (30, 44.6), (16, 45), (9, 44)], OS[1])
    g.forme([(12, 38), (20, 36), (33, 38), (39, 38.6), (30, 40.6), (17, 41)], OS[2])
    doigt([(18, 40), (14.5, 33), (17, 26)], 4.4)    # le pouce
    g.forme([(0, 29), (9, 33), (13, 40), (11, 48), (0, 48)], Pa.NOIR)
    g.forme([(0, 30.6), (8, 34.2), (11.6, 40.2), (9.8, 48), (0, 48)], OR[1])
    g.forme([(0, 33.4), (5.6, 36.2), (8.4, 41), (7, 48), (0, 48)], POURPRE[2])
    g.forme([(0, 39), (4, 42), (4, 48), (0, 48)], POURPRE[1])
    halo = {"force": 15, "mana": 12, "sang": 13}[sorte]
    for dx, dy in ((1.6, 0), (-1.6, 0), (0, 1.6), (0, -1.6)):
        avant, Pa.ENCRE = Pa.ENCRE, {k: Pa.NOIR for k in Pa.ENCRE}
        if sorte != "force":
            Pa.symbole(g, sorte, 30 + dx, 18 + dy, halo)
        Pa.ENCRE = avant
    avant, Pa.ENCRE = Pa.ENCRE, {k: v[3] for k, v in CONTRATS.items()}
    Pa.symbole(g, sorte, 30, 18, halo)
    Pa.ENCRE = avant
    return g.rendu()


def carte_cadre(sorte, scene):
    nom, gain, _, _ = CONTRATS[sorte]
    im = N.carte(dict(titre="CONTRAT DE " + nom, type="contrat", cout=0, usage=True, effets=lambda r: []), MARCHAND, scene(sorte), "bas")
    d = ImageDraw.Draw(im)
    P.effets(im, d, OX * FP + 70, OY * FP + 130, gain)
    P.effets(im, d, OX * FP + 70, OY * FP + 156, [("cost:hp", "−7 / tour", None)])
    return im


def carte_parchemin(sorte):
    """B : la carte est le contrat lui-meme, la ligne de signature encore vide."""
    nom, _, gain, _ = CONTRATS[sorte]
    g = Pa.Dessin(N.W + 2 * N.MG, N.H + 2 * OY)
    x, y = OX + 8, OY + 8
    Pa.feuille(g, x, y, 54, 84, Pa.PAPIER)
    Pa.symbole(g, sorte, OX + 35, OY + 41, 13)
    g.boite(x + 6, OY + 85, x + 38, OY + 86, Pa.PAPIER[0])
    for s in (-1, 1):
        g.forme([(x + 8 - 2.4 * s, OY + 78), (x + 9.2 - 2.4 * s, OY + 78), (x + 9.2 + 2.4 * s, OY + 83.5), (x + 8 + 2.4 * s, OY + 83.5)], (150, 24, 26))
    plume(g, x + 26, OY + 85, 25, -24)
    im = g.rendu()
    im = im.resize((im.width * FP * U, im.height * FP * U), Image.NEAREST)
    d = ImageDraw.Draw(im)
    cx, oy = (OX * FP + 70) * U, OY * FP

    def t(v, s, taille, c=(50, 24, 18), espace=0.3):
        C.texte_espace(d, cx, (oy + v) * U, s, C.f("seguibl.ttf", taille), c, espace)
    t(29.5, "CONTRAT DE", 7.5)
    t(38, nom, 13.5, espace=1)
    t(113, gain, 11)
    t(128, "−7 PV par tour", 11, (156, 14, 20))
    return im


VERSIONS = [("cadre", "A. Une carte, avec un contrat", lambda s: carte_cadre(s, scene_contrat)),
            ("parchemin", "B. La carte est le parchemin", carte_parchemin),
            ("main", "C. La main du Marchand", lambda s: carte_cadre(s, scene_main))]


def en_main(ecran, cartes, levee):
    """L'eventail de hand_geometry.dart, leve ou au repos."""
    s0 = 1.188 * 140 / (N.W * FP * U)
    if levee:
        rayon, cy, s = 1620, 1080 + 1620 - .1185 * 1080, s0
    else:
        rayon, cy, s = 1296, 1080 + 1296, s0 * .8
    for i, im in enumerate(cartes):
        im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
        a = (i - (len(cartes) - 1) / 2) * .08
        im = im.rotate(-math.degrees(a), resample=Image.BICUBIC, expand=True)
        calque = Image.new("RGBA", ecran.size, (0, 0, 0, 0))
        calque.paste(im, (round(960 + rayon * math.sin(a) - im.width / 2), round(cy - rayon * math.cos(a) - im.height / 2)))
        ecran.alpha_composite(calque)
    return ecran


def main():
    os.makedirs(os.path.join(ICI, "img"), exist_ok=True)
    autres = [N.carte(spec, r, N.Hh.dessin(c, r), "bas") for _, spec, r, c in (N.CARTES[k] for k in (5, 0, 1, 2, 3))]
    arene = Pa.fond()
    Pa.interface(arene, 354, Pa.jeu.heros(arene, "paladin"), main=False)
    pl = Image.new("RGB", (2480, 3 * 480 + 20), (22, 15, 17))
    d = ImageDraw.Draw(pl)
    for j, (cle, titre, f) in enumerate(VERSIONS):
        y = 10 + j * 480
        d.text((24, y + 24), titre, font=Pa.dc.font(30), fill=(241, 230, 220), anchor="lm")
        for k, s in enumerate(CONTRATS):
            im = f(s)
            im.resize((im.width // 2, im.height // 2), Image.BOX).save(os.path.join(ICI, "img", f"{cle}_{s}.webp"), lossless=True)
            e = 1.7 / U
            im = im.resize((round(im.width * e), round(im.height * e)), Image.LANCZOS)
            pl.paste(im, (14 + k * 268, y + 30), im)
        for k, levee in enumerate((True, False)):
            c = en_main(arene.copy(), autres + [f("force")], levee).convert("RGB")
            c.save(os.path.join(ICI, "img", f"{cle}_{'levee' if levee else 'repos'}.webp"), quality=90, method=6)
            c.save(f".work/contrat_{cle}_{'levee' if levee else 'repos'}.png")
            pl.paste(c.crop((560, 680, 1360, 1080)), (840 + k * 820, y + 50))
    pl.save(".work/contrat_planche.png")
    print("15 images")


if __name__ == "__main__":
    main()
