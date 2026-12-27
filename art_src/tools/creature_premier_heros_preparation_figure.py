"""Le Premier Heros transforme, la preparation du coup : ses fissures en cinq couleurs, ses cheveux, son epee de tranche.

    python creature_premier_heros_preparation_figure.py <figure brute> <son masque> <figure retouchee> <masque retouche>

Les memes retouches que la forme au repos (creature_premier_heros_transforme.py), a l'echelle de cette image, ou le
corps est plus petit. Affiche la hauteur a donner a la grille pour que le corps garde la taille du repos.
"""
import argparse
import math

from PIL import Image, ImageChops, ImageDraw, ImageFilter

import creature_arc as arc
import creature_premier_heros as ph
import creature_premier_heros_ailes as ai
import creature_premier_heros_frappe as fr
import creature_premier_heros_transforme as tr
import decor_gabarit as dg

TETE, PIED = 559, 1497                               # le haut des cheveux et le bas du pied, dans l'image
K = (PIED - TETE) / 1449                             # l'echelle du corps, celui du repos mesurant 1449
GARDE = (480, 399)                                   # le depart de la lame, qui monte


def v(*p):                                           # releve sur un agrandissement x4, coin en (330, 540)
    return [(330 + x / 4, 540 + y / 4) for x, y in p]


FISSURES = [
    (tr.VERT, 13, 4, v((745, 940), (620, 962), (520, 958), (405, 930))), (tr.VERT, 9, 4, v((610, 960), (545, 890), (520, 800))),
    (tr.ORANGE, 11, 4, v((745, 930), (735, 830), (690, 740), (640, 690))), (tr.ORANGE, 11, 4, v((750, 900), (765, 815), (835, 705))),
    (tr.ROUGE, 13, 4, v((745, 950), (860, 935), (960, 890), (1035, 850), (1120, 760))), (tr.ROUGE, 9, 4, v((790, 900), (890, 790), (925, 735))),
    (tr.ROUGE, 8, 4, v((960, 890), (985, 1010))),
    (tr.BLEU, 13, 4, v((740, 950), (610, 1110), (490, 1245))), (tr.BLEU, 11, 4, v((738, 970), (725, 1160), (738, 1340), (725, 1480))),
    (tr.VIOLET, 13, 5, v((745, 960), (830, 1090), (890, 1190), (945, 1300))),
    (tr.VIOLET, 9, 5, [(607, 1022), (592, 1062), (578, 1110), (580, 1150)]),
]


# les cheveux de derriere : depart, point qui tire la courbe, bout, largeur, ton
MECHES = [((440, 820), (395, 940), (420, 1045), 50, 158), ((440, 780), (350, 880), (378, 1035), 56, 172), ((435, 740), (310, 830), (330, 1005), 54, 160),
          ((430, 710), (275, 780), (280, 950), 50, 174), ((425, 690), (240, 720), (215, 850), 42, 164),
          ((580, 800), (690, 930), (650, 1035), 50, 158), ((575, 750), (725, 880), (690, 1020), 54, 172), ((565, 710), (755, 820), (722, 985), 52, 160),
          ((560, 675), (770, 760), (755, 930), 48, 174), ((550, 640), (740, 700), (790, 850), 40, 164)]
COEUR = v((745, 940))[0]
YEUX = [v((668, 412), (690, 422), (708, 436), (672, 440)), v((772, 438), (794, 420), (820, 404), (818, 432))]


def meche(a, t, b, large):
    """Le contour d'une meche : une courbe large au milieu, effilee au bout."""
    haut, bas = [], []
    for k in range(33):
        u = k / 32
        x, y = ((1 - u) ** 2 * a[n] + 2 * u * (1 - u) * t[n] + u * u * b[n] for n in (0, 1))
        dx, dy = (2 * (1 - u) * (t[n] - a[n]) + 2 * u * (b[n] - t[n]) for n in (0, 1))
        n, e = (dx * dx + dy * dy) ** .5, large / 2 * math.sin(math.pi * (.1 + .9 * u)) ** .8
        haut.append((x - dy / n * e, y + dx / n * e))
        bas.append((x + dy / n * e, y - dx / n * e))
    return haut + bas[::-1]


def tranche(im, masque, ou, demi, biseaux=False):
    """L'epee vue par son tranchant (demande du proprietaire, 27/12/2026) : les cinq eclats, reduits a une arete claire
    entre deux lisieres de leur couleur, bordees de sombre pour se lire sur le ciel pale. `ou` place un point (long, travers) dans l'image, `demi` donne la demi-largeur.
    `biseaux` montre les deux pans de la lame, l'un a l'ombre : pour une lame qui vient vers le joueur."""
    d, dm = ImageDraw.Draw(im), ImageDraw.Draw(masque)
    for i, (c, e, _) in enumerate(tr.ECLATS):
        bord = [(tr.CASSURES[i + (k > 4)][0] + (u - tr.CASSURES[i + (k > 4)][0]) * .3, w / tr.DEMI)
                for k, (u, w) in enumerate(tr.eclat(i))]
        milieu = sum(u for u, _ in bord) / len(bord)
        parts = [(1, 1, tr.fonce(c, .3), 0), (.82, .95, c, 0), (.82, .95, tr.fonce(c, .62), 1), (.24, .9, tr.BLANC, 0)] if biseaux else [
            (1, 1, tr.fonce(c, .4), 0), (.74, .95, c, 0), (.32, .84, tr.BLANC, 0)]
        for part, court, ton, pan in parts:
            f = [ou(milieu + (u - milieu) * court, (max(0, w) if pan else w) * demi(u) * part + e * .2) for u, w in bord]
            if part == 1:
                dm.polygon(f, fill=255)
            d.polygon(f, fill=ton)
    for c, t, e, r in tr.MIETTES:
        m = [ou(u, w) for u, w in ((t - r, e * .6), (t, e * .6 + r * .8), (t + r * 1.2, e * .6), (t, e * .6 - r * .8))]
        dm.polygon(m, fill=255)
        d.polygon(m, fill=c)


def garde(im, masque, x, y, r):
    """La garde vue par le bout : le losange de son embout, seul, pointe vers le joueur."""
    d = ImageDraw.Draw(im)
    for part, tons in ((1, ((8, 9, 11),) * 4), (.8, ((176, 182, 190), (120, 126, 134), (52, 56, 62), (84, 90, 98))), (.3, ((14, 15, 18),) * 4)):
        q = [(x, y - r * part), (x + r * part, y), (x, y + r * part), (x - r * part, y)]
        if part == 1:
            ImageDraw.Draw(masque).polygon(q, fill=255)
        for k, ton in enumerate(tons):
            d.polygon([q[k - 1], q[k], (x, y)], fill=ton)


def poitrine(im, fissures, coeur, k):
    """Les fissures en cinq couleurs, puis l'eclat blanc du coeur."""
    d = ImageDraw.Draw(im)
    for c, l0, l1, p in fissures:
        tr.fissure(d, p, l0 * k, l1 * k, tr.fonce(c), 6 * k)
    for c, l0, l1, p in fissures:
        tr.fissure(d, p, l0 * k, l1 * k, c, 0, .6 if l0 > 10 else 0)
    ox, oy = tr.poitrine((400, 1100))[0]
    d.polygon([(coeur[0] + (x - ox) * k, coeur[1] + (y - oy) * k) for x, y in tr.COEUR], fill=tr.BLANC)


def retoucher(im, masque):
    im, masque = im.copy(), masque.point(lambda a: 255 if a > 127 else 0)
    d = ImageDraw.Draw(masque)
    for boite in ((440, 0, 520, 399), (398, 388, 463, 415), (497, 388, 562, 415)):      # la lame et les bras de la garde s'en vont
        d.rectangle(boite, fill=0)
    clair = ImageChops.darker(masque, im.convert("L").point(lambda a: 255 if a > 88 else 0))
    zone = Image.new("L", im.size, 0)
    ImageDraw.Draw(zone).polygon([(150, 600), (380, 655), (440, 900), (440, 1060), (150, 1060)], fill=255)
    ImageDraw.Draw(zone).polygon([(560, 560), (850, 600), (850, 1060), (600, 1060), (545, 700)], fill=255)
    im.paste(im.point([min(255, round(a * .62 + 97)) for a in range(256)] * 3), (0, 0), ImageChops.darker(clair, zone))
    # sans les meches en pointilles, puis la masse des cheveux dessous, en meches effilees
    net = masque.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(7))
    masque = Image.composite(ImageChops.darker(masque, net), masque, zone)
    fond = Image.new("L", im.size, 0)
    for depart, tire, bout, large, ton in MECHES:
        z = Image.new("L", im.size, 0)
        ImageDraw.Draw(z).polygon(meche(depart, tire, bout, large), fill=255)
        for t, forme in ((ton - 30, z), (ton, z.filter(ImageFilter.MinFilter(7)))):       # un bord sombre separe les meches
            im.paste((t, t + 2, t + 5), (0, 0), ImageChops.subtract(forme, masque))
        for part, t in ((.62, ton + 26), (.2, ton - 22), (-.3, ton + 34), (-.66, ton - 18)):    # les cheveux, en stries
            c = meche(depart, tire, bout, large * abs(part))
            c = (c[:33] if part > 0 else c[:32:-1])[3:29]
            trace = Image.new("L", im.size, 0)
            ImageDraw.Draw(trace).line(c, fill=255, width=4)
            im.paste((t, t + 2, t + 4), (0, 0), ImageChops.subtract(ImageChops.darker(trace, z), masque))
        fond = ImageChops.lighter(fond, z)
    masque = ImageChops.lighter(masque, fond)
    corps = masque.copy()
    ImageDraw.floodfill(corps, (512, 800), 128)
    masque.paste(0, (0, 0), corps.point(lambda a: 255 if a == 255 else 0))

    poitrine(im, FISSURES, COEUR, K)
    d = ImageDraw.Draw(im)
    for oeil in YEUX:
        d.polygon(oeil, fill=tr.BLANC)
    tr.trait(d, v((737, 308), (737, 390)), tr.BLANC, 4)

    tranche(im, masque, lambda u, w: (GARDE[0] + w * K, GARDE[1] - 8 - u * K), lambda u: 15)
    garde(im, masque, GARDE[0], 406, 21)
    return im, masque


def arene(sprite, masque, coeur, pied, ech, ouverture, derriere=None, devant=None):
    """La pose a sa place, son coeur dans l'axe des ailes, entre deux invoques et face au Paladin.
    `derriere` et `devant` dessinent des effets, sous le boss puis sur toute la scene."""
    c = dg.load(ph.DECOR).convert("RGBA")
    fx, fy = arc.feet(2)
    bord = sprite.getchannel("A").point(lambda a: 255 if a == 255 else 0).getbbox()[0]
    x = fx - round(bord + (coeur[0] - Image.open(masque).getbbox()[0]) * ech)
    y = fy + 13 - sprite.height                        # le sol est a 12 pixels du bas du canevas
    ya = round(fy - (pied - coeur[1]) * ech - ai.RY)
    c.alpha_composite(fr.les_ailes(ouverture), (fx - ai.RX, max(0, ya)), (0, max(0, -ya)))
    if derriere:
        derriere(c, fx, fy)
    c.alpha_composite(sprite, (x, max(0, y)), (0, max(0, -y)))
    seul = c.crop((fx - 260, 0, fx + 260, 600))
    ph.invoque(c, "gobelin", 1)
    ph.invoque(c, "squelette", 3)
    arc.hero(c, ph.HEROS)
    if devant:
        devant(c, fx, fy)
    return c.convert("RGB"), seul.resize((1040, 1200), Image.NEAREST).convert("RGB")


def commande(doc, retouche, coeur, pied, k, ouverture):
    ap = argparse.ArgumentParser(description=doc, formatter_class=argparse.RawDescriptionHelpFormatter)
    for q in ("figure", "masque", "sortie", "masque_sortie"):
        ap.add_argument(q)
    ap.add_argument("--arene", help="le sprite en .png, a poser dans l'arene ; <masque> est alors le masque retouche, "
                    "<sortie> l'ecran et <masque_sortie> le gros plan")
    a = ap.parse_args()
    if a.arene:
        ecran, gros = arene(Image.open(a.arene).convert("RGBA"), a.masque, coeur, pied, 330 / 1449 / k, ouverture)
        ecran.save(a.sortie)
        gros.save(a.masque_sortie)
        return
    im, m = retouche(Image.open(a.figure).convert("RGB"), Image.open(a.masque).convert("L"))
    im.save(a.sortie)
    m.save(a.masque_sortie)
    x0, y0, x1, y1 = m.getbbox()
    ech = 330 / 1449 / k
    print("--hauteur", round((y1 - y0) * ech), "--pieds", round((y1 - y0) * ech) - 1 - max(0, round((y1 - 1 - pied) * ech)))


if __name__ == "__main__":
    commande(__doc__, retoucher, COEUR, PIED, K, 1)
