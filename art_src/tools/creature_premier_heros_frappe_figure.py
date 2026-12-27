"""Le Premier Heros transforme, la frappe : ses fissures en cinq couleurs, et son epee de tranche, abattue devant lui.

    python creature_premier_heros_frappe_figure.py <figure brute> <son masque> <figure retouchee> <masque retouche>

La graine 554714 tenait une large lame de face : elle s'efface, le pagne se referme dessous, et l'epee revient par son
tranchant, pointee vers le joueur : petite a la garde, grosse a la pointe, ses deux biseaux visibles.
"""
from PIL import Image, ImageChops, ImageDraw, ImageFilter

import creature_premier_heros_preparation_figure as pf
import creature_premier_heros_transforme as tr

K, PIED = 1.0, 1431                                  # l'echelle du corps par rapport au repos, et la rangee des pieds
COEUR, GARDE = (520, 438), (492, 908)
FUITE, LONG = .62, 552                                # la fuite de la perspective, et la longueur de la lame a l'ecran
FISSURES = [
    (tr.VERT, 13, 4, [COEUR, (470, 424), (412, 406)]), (tr.VERT, 10, 4, [COEUR, (480, 456), (434, 473)]),
    (tr.ORANGE, 12, 4, [COEUR, (472, 396), (436, 350)]), (tr.ORANGE, 11, 4, [COEUR, (523, 395), (536, 350)]),
    (tr.ROUGE, 13, 4, [COEUR, (565, 398), (602, 350)]), (tr.ROUGE, 11, 4, [COEUR, (575, 453), (630, 468)]),
    (tr.BLEU, 13, 4, [COEUR, (485, 486), (446, 533)]), (tr.BLEU, 11, 4, [COEUR, (519, 500), (521, 565), (517, 640)]),
    (tr.VIOLET, 13, 5, [COEUR, (560, 482), (612, 534)]), (tr.VIOLET, 8, 5, [(686, 776), (703, 818), (703, 862), (712, 908)]),
]
LAME = [(460, 916), (516, 916), (520, 1050), (530, 1360), (512, 1450), (484, 1390), (470, 1140)]


def recul(u):
    """Combien la lame grossit au point u de sa longueur : la garde est loin, la pointe tout pres du joueur."""
    return 1 / (1 - FUITE * min(1, max(0, u / 583)))


def vers_le_joueur(u, w):
    """La lame pointe vers le joueur (demande du proprietaire, 27/12/2026) : elle n'est plus parallele a l'ecran."""
    fond = (recul(u) - 1) / (recul(583) - 1)
    return GARDE[0] + 20 * fond + w, GARDE[1] + 12 + LONG * fond


def retoucher(im, masque):
    im, masque = im.copy(), masque.point(lambda a: 255 if a > 127 else 0)
    zone = Image.new("L", im.size, 0)
    ImageDraw.Draw(zone).polygon(LAME, fill=255)
    # le pagne se referme : la lame prend son reflet dans le tissu a sa droite, la garde les plis juste dessous
    z, px = zone.load(), im.load()
    for y in range(916, 1170):
        rang = [x for x in range(455, 535) if z[x, y]]
        for x in rang:
            px[x, y] = px[2 * rang[-1] + 2 - x, min(y, 1098)]
    for y in range(888, 922):
        for x in range(398, 572):
            if not (476 < x < 510 and y < 905):
                px[x, y] = px[x, y + 34]
    d = ImageDraw.Draw(masque)
    d.polygon(LAME, fill=0)
    d.polygon([(455, 910), (530, 910), (530, 1112), (516, 1124), (504, 1112), (492, 1168), (482, 1120), (468, 1126)], fill=255)

    # les cheveux, d'un gris vert, redeviennent neutres ; puis sans les meches en pointilles
    gris = im.convert("L")
    clair = gris.point(lambda a: 255 if a > 110 else 0)
    haut = Image.new("L", im.size, 0)
    ImageDraw.Draw(haut).rectangle([0, 0, 1024, 820], fill=255)
    im.paste(gris.convert("RGB"), (0, 0), ImageChops.darker(clair, haut))
    net = masque.filter(ImageFilter.MinFilter(9)).filter(ImageFilter.MaxFilter(13))
    d = ImageDraw.Draw(haut)
    d.polygon([(330, 300), (720, 300), (850, 900), (300, 900)], fill=0)        # les doigts gardent leur dessin
    masque = Image.composite(ImageChops.darker(masque, net), masque, haut)
    corps = masque.copy()
    ImageDraw.floodfill(corps, (512, 600), 128)
    masque.paste(0, (0, 0), corps.point(lambda a: 255 if a == 255 else 0))

    d = ImageDraw.Draw(im)
    d.ellipse([COEUR[0] - 24, COEUR[1] - 24, COEUR[0] + 24, COEUR[1] + 24], fill=(24, 26, 31))
    pf.poitrine(im, FISSURES, COEUR, K)
    d.polygon([(486, 243), (502, 249), (501, 256), (488, 254)], fill=tr.BLANC)
    d.polygon([(533, 252), (548, 243), (549, 254), (536, 257)], fill=tr.BLANC)
    tr.trait(d, [(519, 212), (519, 238)], tr.BLANC, 6)
    pf.tranche(im, masque, vers_le_joueur, lambda u: 17 * recul(u), biseaux=True)
    pf.garde(im, masque, *GARDE, 25)
    return im, masque


if __name__ == "__main__":
    pf.commande(__doc__, retoucher, COEUR, PIED, K, -.45)
