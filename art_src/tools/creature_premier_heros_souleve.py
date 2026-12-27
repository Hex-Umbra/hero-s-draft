"""Le vieux Premier Heros souleve par les fils (M125) : deux poses en esquisse, a repeindre.

    python creature_premier_heros_souleve.py <dossier>        (souleve.png, cambre.png, et les memes dans l'arene)
    python creature_premier_heros_souleve.py <dossier> --guide   (premier_heros_<pose>_base.png, a repeindre)

Le guide n'a ni cornes, ni epee brisee, ni fissures : le code les repose apres la repeinte.

Les pieces viennent de la figure assise validee : tete, epaules, bras, jambieres, bottes, cornes, epee. Le torse, les
cuisses et la cape, caches quand il est assis, sont dessines par le code. Souleve, il pend, inerte ; cambre, la puissance
entre par sa poitrine : la tete part en arriere, les cinq pieces d'armure se detachent, les fissures s'ouvrent.
"""
import argparse
import math
import os
import random

from PIL import Image, ImageChops, ImageDraw

import creature_arc as arc
import creature_premier_heros as ph
import creature_premier_heros_attaque as at
import creature_premier_heros_etourdi as et
import creature_premier_heros_frappe as fr
import creature_premier_heros_transforme as tr
import decor_gabarit as dg

L, H, OX, OY = 1500, 1900, 174, 130                  # la toile, et la figure assise dessus
ECHELLE = 240 / 1190                                 # celle du vieil homme assis
ENCRE, CUIR, CUIR2, DRAP, DRAP2 = (12, 11, 14), (52, 43, 40), (82, 68, 60), (18, 32, 42), (38, 62, 76)
PEAU, PEAU1, PEAU2, PEAU3 = (166, 116, 82), (196, 146, 104), (124, 80, 58), (84, 50, 40)
# une piece : son contour dans la figure assise, et son pivot
PIECES = dict(
    tete=([(442, 300), (452, 200), (498, 128), (560, 113), (622, 140), (652, 220), (664, 310), (640, 335), (622, 410), (592, 430), (572, 505), (552, 505), (518, 460), (498, 405), (468, 340)], (555, 420)),
    col=([(308, 312), (400, 250), (455, 215), (650, 215), (700, 240), (815, 312), (700, 440), (672, 560), (500, 572), (450, 480)], (555, 420)),
    bras_d=([(268, 370), (310, 320), (385, 322), (472, 455), (445, 487), (432, 560), (372, 600), (352, 698), (322, 660), (304, 610), (303, 560), (285, 480)], (372, 360)),
    bras_g=([(666, 440), (720, 350), (782, 303), (852, 372), (836, 480), (818, 610), (796, 668), (745, 590), (678, 520)], (758, 360)),
    avant_d=([(368, 640), (388, 582), (470, 570), (512, 588), (512, 655), (440, 668)], (380, 620)),
    avant_g=([(600, 590), (680, 574), (750, 580), (752, 660), (660, 668), (606, 650)], (745, 620)),
    main=([(505, 612), (530, 580), (590, 578), (611, 610), (600, 668), (560, 672), (520, 650)], (512, 622)),
    jambe_d=([(252, 925), (385, 930), (424, 1000), (430, 1190), (412, 1232), (290, 1232), (310, 1180), (300, 1090), (264, 1000)], (330, 920)),
    jambe_g=([(756, 925), (878, 918), (884, 1000), (850, 1060), (842, 1232), (712, 1232), (690, 1180), (690, 1010)], (790, 920)),
    botte_d=([(250, 1262), (300, 1215), (412, 1205), (412, 1312), (250, 1313)], (330, 1212)),
    botte_g=([(700, 1262), (728, 1212), (842, 1215), (856, 1262), (855, 1313), (704, 1313)], (785, 1212)),
    genou_d=([(305 + 66 * math.cos(math.tau * k / 24), 836 + 86 * math.sin(math.tau * k / 24)) for k in range(24)], (305, 836)),
    genou_g=([(811 + 54 * math.cos(math.tau * k / 24), 858 + 68 * math.sin(math.tau * k / 24)) for k in range(24)], (811, 858)),
    corne_d=([(402, 156), (342, 165), (322, 215), (335, 272), (385, 335), (430, 378), (470, 366), (450, 330), (415, 288), (375, 225), (370, 182)], (440, 370)),
    corne_g=([(702, 156), (746, 164), (780, 200), (776, 252), (755, 282), (704, 262), (746, 225), (740, 185)], (735, 275)),
    lame=([(452, 727), (655, 727), (655, 762), (580, 766), (579, 1180), (550, 1306), (527, 1180), (525, 766), (452, 764)], (552, 745)),
    pommeau=([(526, 548), (552, 522), (578, 548), (570, 578), (534, 578)], (552, 560)),
)


def source():
    im = Image.open(os.path.join(fr.DOSSIER, "premier_heros_assis_figure.png")).convert("RGB")
    im.putalpha(Image.open(os.path.join(fr.DOSSIER, "premier_heros_assis_masque.png")).convert("L").point(lambda v: 255 if v > 127 else 0))
    return im


class Figure:
    def __init__(self):
        self.src, self.im = source(), Image.new("RGBA", (L, H), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def piece(self, nom, vers, angle=0.0, kx=1.0, ky=1.0, miroir=False, ferme=None, coupe=None):
        """Pose la piece, son pivot en `vers`, tournee de `angle` degres (positif vers la droite de l'ecran en bas)."""
        contour, (px, py) = PIECES[nom]
        s = self.src.copy()
        z = Image.new("L", s.size, 0)
        ImageDraw.Draw(z).polygon(contour, fill=255)
        if coupe:                                    # une moitie de la lame seulement
            ImageDraw.Draw(z).rectangle(coupe, fill=0)
        s.putalpha(ImageChops.darker(s.getchannel("A"), z))
        a = math.radians(angle)
        ca, sa, m = math.cos(a), math.sin(a), -1 if miroir else 1
        x, y = vers[0] + OX, vers[1] + OY
        # de la toile vers la source
        t = (ca / kx * m, -sa / kx * m, px + (-x * ca + y * sa) / kx * m, sa / ky, ca / ky, py + (-x * sa - y * ca) / ky)
        p = s.convert("RGBa").transform((L, H), Image.AFFINE, t, Image.BILINEAR).convert("RGBA")
        p.putalpha(p.getchannel("A").point(lambda v: 255 if v > 127 else 0))
        if ferme:
            p = ferme(p)
        self.im.alpha_composite(p)

    def forme(self, pts, ton, bord=7):
        q = [(x + OX, y + OY) for x, y in pts]
        self.d.polygon(q, fill=ton)
        if bord:
            self.d.line(q + q[:2], fill=ENCRE, width=bord, joint="curve")

    def traits(self, lignes, ton, l=5):
        for p in lignes:
            self.d.line([(x + OX, y + OY) for x, y in p], fill=ton, width=l, joint="curve")

    def membre(self, a, b, la, lb, ton, clair):
        """Une cuisse de toile : un fuseau, ses plis, son cote eclaire."""
        n = math.hypot(b[0] - a[0], b[1] - a[1])
        ux, uy = (b[0] - a[0]) / n, (b[1] - a[1]) / n

        def p(t, v):
            l = la + (lb - la) * t + 10 * math.sin(math.pi * t)
            return a[0] + ux * n * t - uy * v * l, a[1] + uy * n * t + ux * v * l
        self.forme([p(t / 8, 1) for t in range(9)] + [p(t / 8, -1) for t in range(8, -1, -1)], ton)
        self.forme([p(t / 8, .72) for t in range(1, 8)] + [p(t / 8, .2) for t in range(7, 0, -1)], clair, 0)
        self.traits([[p(t, -.7), p(t + .08, .1), p(t + .05, .75)] for t in (.2, .42, .64, .84)], ENCRE, 4)

    def cape(self, bord, plis):
        self.forme(bord, DRAP)
        for (x0, y0), (x1, y1), l in plis:
            n = 6
            self.forme([(x0 + (x1 - x0) * k / n - l * k / n, y0 + (y1 - y0) * k / n) for k in range(n + 1)] +
                       [(x0 + (x1 - x0) * k / n + l * k / n, y0 + (y1 - y0) * k / n) for k in range(n, -1, -1)], DRAP2, 0)


def dechire(x0, x1, y, n, long, graine):
    """Un bas de tissu dechire, de gauche a droite."""
    h = random.Random(graine)
    pts = []
    for k in range(n):
        a, b = x0 + (x1 - x0) * k / n, x0 + (x1 - x0) * (k + 1) / n
        pts += [(a, y + h.uniform(-14, 14)), ((a + b) / 2 + h.uniform(-9, 9), y + long * h.uniform(.45, 1))]
    return pts + [(x1, y)]


def sans_tete(p):
    """Le col, ou la tete assise est remplacee par l'ombre de la cape."""
    z = Image.new("L", p.size, 0)
    ImageDraw.Draw(z).polygon([(x + OX, y + OY) for x, y in SOUS_TETE], fill=255)
    p.paste(DRAP + (255,), (0, 0), ImageChops.darker(z, p.getchannel("A")))
    return p


SOUS_TETE = PIECES["tete"][0]


def torse(f, y0, y1, epaule, taille, cx=555):
    """La cotte de cuir et sa plaque de fer, une ceinture de chaine."""
    f.forme([(cx - epaule, y0), (cx + epaule, y0), (cx + epaule * .92, (y0 + y1) / 2), (cx + taille, y1), (cx - taille, y1), (cx - epaule * .92, (y0 + y1) / 2)], CUIR)
    f.forme([(cx - epaule * .62, y0 + 20), (cx - 8, y0 + 34), (cx - 8, y1 - 70), (cx - taille * .72, y1 - 60), (cx - epaule * .74, (y0 + y1) / 2)], CUIR2, 4)
    f.traits([[(cx + 6, y0 + 20), (cx + 6, y1 - 20)]] + [[(cx + 20, y0 + k), (cx + epaule * .74, y0 + k - 22)] for k in range(90, round(y1 - y0) - 40, 62)], ENCRE, 5)
    f.forme([(cx - taille - 10, y1 - 34), (cx + taille + 10, y1 - 34), (cx + taille + 14, y1 + 14), (cx - taille - 14, y1 + 14)], (30, 26, 28))
    for k in range(9):
        x = cx - taille + (k + .5) * 2 * taille / 9
        f.d.ellipse([x + OX - 15, y1 + OY - 24 + 5 * (k % 2), x + OX + 15, y1 + OY + 2 + 5 * (k % 2)], outline=(176, 84, 30), width=7)


def bout(a, angle, long):
    """Le bout d'un segment qui pend de `a`, ecarte de la verticale de `angle` degres."""
    return a[0] + long * math.sin(math.radians(angle)), a[1] + long * math.cos(math.radians(angle))


def bras(f, cote, epaule, haut, bas, main, k=1.0):
    """Un bras entier : l'angle du haut, celui de l'avant-bras et celui de la main, depuis la verticale. Rend le poignet."""
    coude = bout(epaule, haut, 250 * k)
    poignet = bout(coude, bas, 138 * k)
    g = cote == "g"
    f.membre(bout(epaule, haut, 120 * k), coude, 56 * k, 44 * k, CUIR, CUIR2)
    f.piece("main", poignet, main - 90, 1.05 * k, 1.05 * k)
    f.piece("avant_" + cote, coude, bas + (90 if g else -90), k, k)
    f.piece("bras_" + cote, epaule, haut + (-3 if g else 6), k, k)
    return poignet


def jambe(f, cote, hanche, genou, bas, k=1.0, kb=1.0, pied=1.5):
    f.membre(hanche, genou, 84, 60, CUIR, CUIR2)
    f.piece("jambe_" + cote, genou, bas, k, k * kb)
    cheville = bout(genou, bas, 288 * k * kb)
    f.piece("botte_" + cote, cheville, bas, k * .92, k * pied)
    f.piece("genou_" + cote, (genou[0], genou[1] - 8), 0, k, k)


def souleve(guide=False):
    """Il pend, inerte : la tete tombe, les bras pendent des epaules tirees vers le haut, la pointe des pieds vers le sol."""
    f = Figure()
    f.cape([(400, 300), (710, 300), (850, 560), (880, 1000)] + [(x, y) for x, y in reversed(dechire(215, 905, 1330, 8, 130, 4))] + [(235, 1000), (262, 560)],
           [((330, 560), (285, 1300), 34), ((800, 560), (840, 1300), 30), ((440, 900), (420, 1320), 26), ((680, 900), (700, 1330), 26)])
    jambe(f, "g", (632, 800), (668, 1085), -5)
    jambe(f, "d", (478, 800), (452, 1115), 3)
    f.forme([(405, 740), (705, 740), (738, 960)] + list(reversed(dechire(372, 745, 985, 7, 90, 9))) + [(378, 960)], (62, 51, 49))
    f.traits([[(470, 780), (440, 980)], [(555, 780), (556, 1010)], [(640, 780), (668, 985)]], ENCRE, 5)
    torse(f, 380, 745, 185, 142)
    poignet = bras(f, "d", (362, 338), -13, -4, -2)
    bras(f, "g", (756, 330), 15, 3, 6)
    f.piece("col", (555, 412), 0, ferme=sans_tete)
    if not guide:
        f.piece("corne_g", (735, 265), 0)
        f.piece("corne_d", (440, 362), 0)
    # l'epee pend au bout de la main, la pointe vers le sol
    x, y = bout(poignet, -2, 52)
    f.forme([(x - 13, y - 60), (x + 13, y - 60), (x + 13, y + 70), (x - 13, y + 70)], (66, 44, 34), 5)
    f.piece("pommeau", (x, y - 64), 0)
    f.piece("lame", (x, y + 66), 2, 1, .92)
    f.piece("main", poignet, -92, 1.05, 1.05)
    f.piece("tete", (572, 462), -15, 1, .97)
    return f.im


def cambre(guide=False):
    """La puissance entre par la poitrine : le buste en avant, la tete en arriere, les bras et les jambes trainent derriere."""
    f = Figure()
    f.cape([(430, 330), (690, 330), (900, 470), (1130, 800)] + list(reversed(dechire(640, 1190, 1130, 6, 170, 3))) + [(560, 1000)] + list(reversed(dechire(-80, 480, 1150, 6, 170, 6))) + [(-20, 800), (220, 470)],
           [((330, 520), (40, 1110), 46), ((400, 620), (270, 1130), 36), ((790, 520), (1080, 1100), 46), ((720, 620), (850, 1110), 36)])
    jambe(f, "g", (618, 850), (640, 1120), -9, .9, .72, 1.75)
    jambe(f, "d", (492, 850), (455, 1150), 7, .9, .72, 1.75)
    f.forme([(420, 800), (690, 800), (770, 985)] + list(reversed(dechire(330, 780, 1010, 8, 110, 12))) + [(340, 985)], (62, 51, 49))
    f.traits([[(480, 840), (410, 1010)], [(555, 840), (556, 1050)], [(630, 840), (704, 1015)]], ENCRE, 5)
    # la tete renversee : la chevelure pend derriere
    h = random.Random(5)
    for ton, l in ((ENCRE, 30), ((92, 96, 104), 20), ((156, 160, 168), 7)):
        h.seed(5)
        for k in range(11):
            x = 556 + (k - 5) * 25
            f.traits([[(556 + (k - 5) * 17, 215), (x + (k - 5) * 5, 320), (x + (k - 5) * 9 + h.uniform(-12, 12), 430 + h.uniform(0, 70))]], ton, l)
    torse(f, 392, 805, 206, 128)
    for m in (-1, 1):                                # la cape glisse sur les epaules
        f.forme([(556 + m * a, b) for a, b in ((56, 330), (130, 372), (196, 392), (222, 440), (150, 436), (70, 440))], DRAP)
    # la cotte eclate : la peau nue, les cotes ecartees, le ventre creuse
    f.forme([(420, 418), (500, 440), (556, 452), (612, 440), (692, 418), (716, 500), (690, 560), (706, 610), (650, 668), (636, 742), (604, 712), (580, 776), (552, 730), (520, 770), (504, 700), (468, 716), (462, 654), (404, 612), (424, 560), (398, 500)], PEAU, 8)
    f.forme([(446, 470), (540, 476), (540, 556), (480, 574), (436, 530)], PEAU1, 0)
    f.forme([(572, 476), (664, 470), (674, 530), (630, 574), (572, 556)], PEAU1, 0)
    f.forme([(500, 640), (556, 604), (612, 640), (596, 730), (556, 744), (516, 730)], PEAU2, 0)
    f.traits([[(430, 540), (484, 582), (546, 564)], [(682, 540), (628, 582), (566, 564)], [(556, 460), (556, 600)], [(430, 610), (486, 654), (556, 600), (626, 654), (682, 610)],
              [(434, 580), (486, 618), (530, 594)], [(678, 580), (626, 618), (582, 594)]], PEAU3, 6)
    bras(f, "d", (356, 420), -46, -64, -80, .96)
    bras(f, "g", (756, 420), 46, 64, 80, .96)
    # la gorge s'offre, la barbe pointe vers le haut
    f.forme([(500, 300), (612, 300), (626, 400), (668, 436), (556, 470), (444, 436), (486, 400)], PEAU)
    f.traits([[(520, 336), (546, 450)], [(592, 336), (566, 450)]], PEAU2, 8)
    f.piece("tete", (556, 330), 0, 1.0, .56, ferme=renverse)
    if guide:
        return f.im
    # les cornes se detachent
    f.piece("corne_d", (318, 298), -24)
    f.piece("corne_g", (828, 246), 26)
    fendre(f)
    epee_brisee(f)
    return f.im


def epee_brisee(f):
    """L'epee lui echappe, l'agrafe a saute : ses deux moities flottent."""
    f.piece("lame", (30, 890), -10, coupe=[440, 940, 670, 1320])
    f.piece("lame", (4, 960), -4, coupe=[440, 700, 670, 940])
    f.forme([(36, 762), (62, 768), (40, 880), (14, 874)], (66, 44, 34), 5)
    f.piece("pommeau", (54, 752), -10)


def renverse(p):
    """Les yeux blancs, sans pupille, et la bouche ouverte."""
    d = ImageDraw.Draw(p)
    x0, y0 = 556 + OX, 330 + OY
    for cote in (-1, 1):
        x, y = x0 - 4 + cote * 35, y0 - 82
        d.polygon([(x - 21, y), (x - 6, y - 10), (x + 16, y - 7), (x + 21, y + 2), (x, y + 9)], fill=tr.BLANC + (255,), outline=ENCRE + (255,))
    d.ellipse([x0 - 28, y0 - 47, x0 + 22, y0 - 14], fill=ENCRE + (255,))
    return p


def fendre(f, c=(556, 566), traces=None):
    """Les fissures aux cinq couleurs, ouvertes depuis le coeur."""
    traces = traces or [(tr.VERT, [c, (470, 530), (398, 476), (330, 452)]), (tr.ORANGE, [c, (552, 500), (572, 442), (556, 392)]), (tr.ROUGE, [c, (640, 520), (716, 478), (786, 448)]),
              (tr.BLEU, [c, (520, 640), (478, 716), (486, 800)]), (tr.VIOLET, [c, (600, 640), (634, 722), (622, 806)])]
    for plus, l in ((8, None), (0, 1)):
        for ton, p in traces:
            tr.fissure(f.d, [(x + OX, y + OY) for x, y in p], 17, 6, ton if l else tr.fonce(ton), plus, .6 if l else 0)
    q = [(c[0] + OX + r * math.cos(math.tau * k / 16), c[1] + OY + r * 1.2 * math.sin(math.tau * k / 16)) for k in range(16) for r in ((56, 20)[k % 2],)]
    f.d.polygon(q, fill=tr.BLANC)


def jeu(im):
    """La figure a la taille du jeu, pour l'esquisse seulement : la vraie grille viendra apres la repeinte."""
    p = im.convert("RGBa").resize((round(L * ECHELLE), round(H * ECHELLE)), Image.BOX).convert("RGBA")
    a = p.getchannel("A").point(lambda v: 255 if v > 127 else 0)
    p = p.convert("RGB").quantize(128, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGBA")
    p.putalpha(a)
    return p


def arene(im, haut, force):
    """Au-dessus du sol, les fils tendus jusqu'aux epaules et aux poignets."""
    p = jeu(im)
    c = dg.load(ph.DECOR).convert("RGBA")
    fx, fy = arc.feet(2)
    o = Image.new("RGBA", (200, 40), (0, 0, 0, 0))
    ImageDraw.Draw(o).ellipse([36, 9, 164, 31], fill=(10, 11, 18, 100))
    c.alpha_composite(o, (fx - 100, fy - 20))
    x, y = round(fx - (556 + OX) * ECHELLE), fy - haut - p.getbbox()[3]
    et.fils(c, et.faisceau(fx, round(y + (360 + OY) * ECHELLE)), 0, force, 3)
    c.alpha_composite(p, (x, max(0, y)), (0, max(0, -y)))
    arc.hero(c, ph.HEROS)
    return c.convert("RGB")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("dossier")
    ap.add_argument("--guide", action="store_true", help="les deux poses a repeindre, sans cornes, epee brisee ni fissures")
    a = ap.parse_args()
    if a.guide:
        for nom, pose, x, l in (("souleve", souleve, 152, 1152), ("cambre", cambre, 58, 1344)):
            g = Image.new("RGBA", (L, H), (128, 128, 128, 255))
            g.alpha_composite(pose(True))
            g.crop((x, 240, x + l, 240 + 1472)).convert("RGB").save(os.path.join(a.dossier, f"premier_heros_{nom}_base.png"))
        raise SystemExit
    for nom, pose, haut, force in (("souleve", souleve, 52, 0), ("cambre", cambre, 66, 1)):
        im = pose()
        fond = Image.new("RGBA", im.size, (128, 128, 128, 255))
        fond.alpha_composite(im)
        fond.convert("RGB").save(os.path.join(a.dossier, nom + ".png"))
        arene(im, haut, force).save(os.path.join(a.dossier, nom + "_arene.png"))
        print(nom, im.getbbox(), "au jeu :", jeu(im).getbbox())
