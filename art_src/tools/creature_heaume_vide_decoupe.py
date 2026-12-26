"""Le Heaume vide, eclate : l'armure entiere de la graine 755487, decoupee en neuf pieces ecartees les unes des autres.

    python creature_heaume_vide_decoupe.py <figure brute> <son masque> <figure eclatee> <masque eclate>

Aucune image generee n'a separe ses pieces (tour 1, 0 sur 6) : la decoupe s'en charge (accord du proprietaire du
26/12/2026). Chaque piece est un polygone, releve sur la figure ; la maille entre les pieces disparait, le col se
creuse de noir, les mouchetures blanches du fer s'effacent, et le dessin des pieces ne change pas.
"""
import argparse

from PIL import Image, ImageChops, ImageDraw, ImageFilter

FOND = (160, 163, 156)
TOILE, ORIGINE = (1440, 1400), (80, 100)
PIECES = [  # le nom, l'ecart, le contour ; de l'arriere vers l'avant ; les contours sont a 1,5 fois la figure, depuis (300, 30)
    ("jupe", (0, 26), [(350, 745), (520, 800), (665, 745), (738, 850), (722, 1145), (630, 1145), (600, 1130), (590, 1330), (560, 1510), (440, 1440), (440, 1140), (235, 1150), (250, 960), (300, 830)]),
    ("jambe gauche", (-8, 0), [(330, 1272), (425, 1285), (446, 1330), (444, 1430), (395, 1600), (405, 1690), (400, 1804), (205, 1804), (260, 1640), (268, 1480), (235, 1370), (275, 1295)]),
    ("jambe droite", (8, 0), [(604, 1290), (690, 1272), (728, 1290), (750, 1480), (752, 1660), (820, 1804), (620, 1804), (612, 1660), (592, 1480), (582, 1400)]),
    ("cuirasse", (0, -6), [(346, 338), (372, 300), (380, 275), (640, 275), (648, 300), (672, 338), (636, 380), (618, 430), (622, 480), (650, 528), (682, 545), (698, 580), (704, 620), (698, 665), (682, 705), (656, 742), (590, 770), (520, 790), (440, 770), (366, 742), (340, 705), (326, 665), (320, 620), (326, 580), (342, 545), (376, 526), (400, 480), (404, 430), (388, 380)]),
    ("epaule gauche", (-34, -22), [(312, 292), (402, 430), (396, 480), (378, 512), (330, 538), (272, 535), (262, 594), (150, 590), (160, 430), (190, 415)]),
    ("epaule droite", (34, -22), [(700, 292), (850, 420), (870, 585), (780, 594), (748, 530), (690, 538), (645, 515), (622, 480), (618, 420), (640, 375)]),
    ("bras et lanterne", (-42, 22), [(122, 628), (302, 705), (300, 790), (212, 1000), (232, 1050), (218, 1112), (168, 1118), (168, 1245), (222, 1290), (205, 1460), (95, 1460), (74, 1290), (132, 1240), (132, 1112), (66, 1080), (48, 935), (102, 925), (88, 710)]),
    ("bras et bouclier", (46, 22), [(715, 725), (765, 650), (860, 622), (908, 625), (940, 720), (1000, 780), (1075, 870), (1075, 970), (1058, 1200), (1000, 1450), (880, 1680), (770, 1490), (738, 1200), (722, 866), (880, 862), (745, 808)]),
    ("heaume", (0, -94), [(400, 40), (615, 40), (612, 250), (596, 268), (586, 300), (510, 364), (432, 300), (422, 268), (404, 250)]),
]


def lire(x, y):
    return 300 + x / 1.5, 30 + y / 1.5


COL = (*lire(388, 252), *lire(632, 318))  # l'ouverture du col, une ellipse


def nettoyer(im):
    """Efface les mouchetures blanches du fer ; le regard, les losanges et les vitres, larges, restent."""
    blanc = im.convert("L").point(lambda v: 255 if v > 150 else 0)
    large = blanc.filter(ImageFilter.MinFilter(9)).filter(ImageFilter.MaxFilter(17))
    points = ImageChops.subtract(blanc, large).filter(ImageFilter.MaxFilter(5))
    out = im.copy()
    out.paste(im.filter(ImageFilter.MedianFilter(13)), (0, 0), ImageChops.subtract(points, large))
    vitre = (355, 895, 445, 975)  # le haut des vitres, peint en beige : au blanc comme le reste
    r, _, b = out.crop(vitre).split()
    out.paste((255, 255, 255), vitre[:2], r.point(lambda v: 255 if v > 190 else 0))
    return out


def eclater(im, masque):
    im = nettoyer(im)
    col = Image.new("L", im.size, 0)
    ImageDraw.Draw(col).ellipse(COL, fill=255)
    figure, silhouette = Image.new("RGB", TOILE, FOND), Image.new("L", TOILE, 0)
    for nom, (dx, dy), contour in PIECES:
        m = Image.new("L", im.size, 0)
        ImageDraw.Draw(m).polygon([lire(*p) for p in contour], fill=255)
        m, source = ImageChops.multiply(m, masque), im
        if nom == "cuirasse":
            source = im.copy()
            # le creux descend jusqu'ou etait le menton du heaume
            menton = Image.new("L", im.size, 0)
            ImageDraw.Draw(menton).polygon([lire(*p) for p in [(395, 290), (625, 290), (600, 320), (510, 374), (420, 320)]], fill=255)
            creux = ImageChops.lighter(col, menton)
            source.paste((8, 8, 10), (0, 0), creux)
            m = ImageChops.lighter(m, creux)
        figure.paste(source, (ORIGINE[0] + dx, ORIGINE[1] + dy), m)
        silhouette.paste(255, (ORIGINE[0] + dx, ORIGINE[1] + dy), m)
    return figure, silhouette



if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for a in ("figure", "masque", "sortie", "sortie_masque"):
        ap.add_argument(a)
    a = ap.parse_args()
    im = Image.open(a.figure).convert("RGB")
    f, m = eclater(im, Image.open(a.masque).convert("L").resize(im.size).point(lambda v: 255 if v > 128 else 0))
    f.save(a.sortie)
    m.save(a.sortie_masque)
