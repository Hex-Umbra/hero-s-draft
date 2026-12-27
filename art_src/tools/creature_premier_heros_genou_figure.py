"""Le Premier Heros transforme, a genoux : ses fissures eteintes, ses cheveux neutres, son epee en eclats plantee au sol.

    python creature_premier_heros_genou_figure.py <figure brute> <son masque> <figure retouchee> <masque retouche>

La graine 739051, repeinte a 0.8 (choix du proprietaire, 27/12/2026) : plus massive que debout, pour ses genoux. Affiche
la hauteur a donner a la grille.
"""
import argparse

from PIL import Image, ImageChops, ImageDraw, ImageFilter

import creature_premier_heros_transforme as tr

PIED = 982                                           # la rangee des genoux, au sol
COEUR, GARDE, SOL = (510, 396), (232, 492), 958      # l'eclat du coeur ; le depart de la lame, et ou elle entre dans le sol
K_LAME = .86
FISSURES = [
    (tr.ORANGE, 11, 4, [COEUR, (507, 330), (516, 270), (514, 212)]), (tr.ORANGE, 8, 4, [(507, 330), (530, 300), (548, 262)]),
    (tr.VERT, 11, 4, [COEUR, (484, 384), (452, 366)]), (tr.VERT, 9, 4, [COEUR, (482, 424), (456, 438)]),
    (tr.ROUGE, 11, 4, [COEUR, (540, 382), (582, 352)]), (tr.ROUGE, 9, 4, [COEUR, (546, 414), (580, 420)]),
    (tr.BLEU, 12, 4, [COEUR, (496, 446), (478, 500), (486, 552)]), (tr.VIOLET, 12, 4, [COEUR, (532, 452), (542, 506), (530, 556)]),
    (tr.VIOLET, 8, 4, [(634, 822), (650, 862), (644, 900), (658, 940)]),
]


def eteinte(c, k=.56):
    return tuple(round(a + (b - a) * k) for a, b in zip(c, (30, 32, 40)))


def retoucher(im, masque):
    im, masque = im.copy(), masque.point(lambda a: 255 if a > 127 else 0)
    gris = im.convert("L")
    # les cheveux, d'un blanc verdatre, redeviennent neutres ; la pierre, trop grise, reprend le noir des autres poses
    clair = gris.point(lambda a: 255 if a > 128 else 0)
    zone = Image.new("L", im.size, 0)
    ImageDraw.Draw(zone).polygon([(350, 0), (700, 0), (700, 232), (660, 260), (660, 650), (375, 650), (375, 240), (350, 205)], fill=255)
    cheveux = ImageChops.darker(clair, zone).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(3))
    sombre = Image.merge("RGB", [gris.point([min(255, round((a ** 1.28) / (255 ** .28) * .84 + b)) for a in range(256)]) for b in (0, 1, 4)])
    im = Image.composite(gris.convert("RGB"), sombre, cheveux)

    # sans les meches trop fines, qui sortiraient en pointilles, ni leurs miettes
    net = masque.filter(ImageFilter.MinFilter(9)).filter(ImageFilter.MaxFilter(13))
    haut = Image.new("L", im.size, 0)
    ImageDraw.Draw(haut).rectangle([335, 0, 690, 600], fill=255)
    masque = Image.composite(ImageChops.darker(masque, net), masque, haut)
    d = ImageDraw.Draw(masque)
    d.polygon([(204, 498), (256, 498), (268, 1000), (204, 1000)], fill=0)      # la lame s'en va
    d.polygon([(256, 890), (326, 908), (298, 936), (272, 957), (256, 970)], fill=0)       # le pagne finit en pointe a cote d'elle
    d.rectangle([380, 452, 403, 500], fill=0)        # deux miettes de cheveux a la taille
    d.rectangle([634, 466, 650, 502], fill=0)
    corps = masque.copy()
    ImageDraw.floodfill(corps, (512, 700), 128)
    masque.paste(0, (0, 0), corps.point(lambda a: 255 if a == 255 else 0))

    # les fissures passent sous les cheveux
    peint = im.copy()
    d = ImageDraw.Draw(peint)
    for c, l0, l1, p in FISSURES:
        tr.fissure(d, p, l0, l1, tr.fonce(eteinte(c)), 6)
    for c, l0, l1, p in FISSURES:
        tr.fissure(d, p, l0, l1, eteinte(c), 0)
    ox, oy = tr.poitrine((400, 1100))[0]
    for part, ton in ((.86, (8, 9, 11)), (.62, (104, 108, 120))):
        d.polygon([(COEUR[0] + (x - ox) * part, COEUR[1] + (y - oy) * part) for x, y in tr.COEUR], fill=ton)
    im = Image.composite(im, peint, cheveux)

    # les cinq eclats, plantes : la pointe est sous le sol
    ux, uy = tr.POINTE[0] - tr.GARDE[0], tr.POINTE[1] - tr.GARDE[1]
    n = (ux * ux + uy * uy) ** .5
    ux, uy = ux / n, uy / n

    def ici(p):                                      # de l'axe de l'epee au repos a la verticale d'ici
        x, y = p[0] - tr.GARDE[0], p[1] - tr.GARDE[1]
        return GARDE[0] + (x * uy - y * ux) * K_LAME, GARDE[1] + (x * ux + y * uy) * K_LAME
    dehors = Image.new("L", im.size, 0)
    ImageDraw.Draw(dehors).rectangle([0, 0, 1024, SOL], fill=255)
    for i, (c, e, a) in enumerate(tr.ECLATS):
        c = eteinte(c, .42)
        forme = Image.new("L", im.size, 0)
        ImageDraw.Draw(forme).polygon([ici(p) for p in tr.pose(tr.eclat(i), e, a)], fill=255)
        forme = ImageChops.darker(forme, dehors)
        masque = ImageChops.lighter(masque, forme)
        im.paste(tr.fonce(c, .3), (0, 0), forme)
        im.paste(c, (0, 0), forme.filter(ImageFilter.MinFilter(7)))
        dedans = forme.filter(ImageFilter.MinFilter(17))
        im.paste((226, 228, 232), (0, 0), dedans)
        t0, t1 = tr.CASSURES[i][0], tr.CASSURES[i + 1][0]
        ombre = Image.new("L", im.size, 0)
        ImageDraw.Draw(ombre).polygon([ici(p) for p in tr.pose([(t0 - 30, 0), (t0 - 30, tr.DEMI), (t1 + 30, tr.DEMI), (t1 + 30, 0)], e, a)], fill=255)
        im.paste((158, 164, 176), (0, 0), ImageChops.darker(ombre, dedans))
    return im, masque


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for q in ("figure", "masque", "sortie", "masque_sortie"):
        ap.add_argument(q)
    a = ap.parse_args()
    im, m = retoucher(Image.open(a.figure).convert("RGB"), Image.open(a.masque).convert("L"))
    im.save(a.sortie)
    m.save(a.masque_sortie)
    _, y0, _, y1 = m.getbbox()
    print("--hauteur", round((y1 - y0) * 330 / 1449))
