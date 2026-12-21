"""L'arme de l'Arbaletrier : Z-Image ne sait pas dessiner une arbalete, le code la pose.

  python creature_arbaletrier_arme.py arme <figure brute.png> <figure.png>
      Sur l'image generee, un homme qui tient un arc a l'horizontale des deux poings : l'arc et sa
      corde s'effacent, et l'arbalete se dessine en travers, derriere les poings, sur une grille de
      4 pixels (celle que la figure peint). L'insigne devient un trou de serrure, le bas du carquois
      est raccourci.
  python creature_arbaletrier_arme.py masque <figure.png> <masque.png>
      Vide l'interieur de l'etrier, que BiRefNet garde avec la creature.
  python creature_arbaletrier_arme.py centrer <sprite.aseprite>
      Elargit le canevas du cote court : le jeu pose un sprite par le milieu, et l'arme deporte
      l'homme. Le milieu devient celui de l'ombre, donc des pieds."""
import sys

from PIL import Image, ImageDraw

from aseprite_io import read_layers
from creature_layers import write

G = 4                                        # la case peinte de la figure, en pixels
AXE = 209                                    # le fut, en cases depuis le haut
FOND = (101, 101, 99)
POINGS = ((324, 427), (646, 746))            # les colonnes des deux poings, en pixels
MANCHES = ((318, 404), (662, 756))
NOIR = (18, 14, 18, 255)
BOIS_F, BOIS_S, BOIS_M, BOIS_C = (62, 40, 28, 255), (86, 56, 38, 255), (112, 76, 50, 255), (140, 98, 64, 255)
FER_F, FER_M, FER_C = (62, 70, 82, 255), (136, 148, 160, 255), (214, 222, 228, 255)
CORDE, LIGATURE = (222, 212, 184, 255), (196, 176, 132, 255)


PEAU = {"n": (34, 16, 16), "h": (246, 206, 160), "c": (220, 164, 124), "m": (178, 120, 92),
        "d": (138, 86, 68), "f": (98, 58, 50), "o": (255, 232, 206)}
# la main qui porte, en cases : la paume dessous, quatre doigts aux ongles visibles, a mi-hauteur du fut
DOIGTS = (82, 207, """
......nnnn.nnnn.......
.nnnnnhhhhnhhhhn......
nhhhhnhoohnhoohnnnnn..
nhoohnhoohnhoohnhhhhn.
nhoohnccccnccccnhoohn.
nccccnccccnccccnhoohn.
nccmdnccmdnccmdnccmdn.
ndmmdnmmmdnmmmdnmmmdn.
ncccmncccmncccmncccmn.
ncccmncccmncccmncccmn.
nccmdnccmdnccmdnccmdn.
nmmmmdmmmmdmmmmdmmmdn.
nmmmmmmmmmmmmmmmmmddn.
.ndmmmmmmmmmmmmmmddn..
.nddmmmmmmmmmmmddfn...
..nfdddddddddddffn....
...nnfffffffffnnn.....
.....nnnnnnnnn........""")
POUCE = (80, 200, """
..nnnnnnn.....
.nhhhhhhcnnn..
nhooohcccccmnn
nhooohccccmmmn
.nccccccmmmddn
..ncccmmmmddn.
...nnnnnnnnn..""")


def contour(im):
    """Le calque, cerne d'une case noire."""
    w, h = im.size
    s = im.getchannel("A").load()
    o = Image.new("RGBA", im.size, (0, 0, 0, 0))
    q = o.load()
    for y in range(h):
        for x in range(w):
            if not s[x, y] and any(0 <= x + i < w and 0 <= y + j < h and s[x + i, y + j]
                                   for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                q[x, y] = NOIR
    o.alpha_composite(im)
    return o


def arbalete(taille):
    """L'arbalete en cases, le nez a gauche : etrier, fut et crosse, arc d'acier, corde, carreau."""
    calques = []

    def calque():
        im = Image.new("RGBA", taille, (0, 0, 0, 0))
        calques.append(im)
        return ImageDraw.Draw(im)
    c = AXE
    e = calque()                             # l'etrier
    e.ellipse([14, c - 10, 36, c + 10], outline=FER_M, width=2)
    e.line([(18, c - 8), (27, c - 10)], fill=FER_C)
    e.rectangle([31, c - 12, 40, c + 12], fill=(0, 0, 0, 0))
    e = calque()                             # le fut jusqu'au poing, puis la crosse, presque droite
    e.rectangle([29, c - 4, 83, c + 4], fill=BOIS_M)
    e.rectangle([29, c - 4, 83, c - 3], fill=BOIS_C)
    e.line([(29, c + 3), (83, c + 3)], fill=BOIS_S)
    e.line([(29, c + 4), (83, c + 4)], fill=BOIS_F)
    for x in range(186, 220):
        t = (x - 186) / 33
        haut, bas = c - 4 + round(t), c + 4 + round(2 * max(0, t - .4) / .6)
        e.line([(x, haut), (x, bas)], fill=BOIS_M)
        e.line([(x, haut), (x, haut + 1)], fill=BOIS_C)
        e.line([(x, bas - 1), (x, bas)], fill=BOIS_F)
        e.point((x, bas - 2), fill=BOIS_S)
    for x, y, n in ((40, 1, 12), (56, -1, 14), (190, 1, 9), (202, -1, 12)):
        e.line([(x, c + y), (x + n, c + y)], fill=BOIS_S)
    e.rectangle([217, c - 4, 221, c + 6], fill=FER_M)
    e.line([(217, c - 4), (217, c + 6)], fill=FER_C)
    e.line([(221, c - 4), (221, c + 6)], fill=FER_F)
    e = calque()                             # l'arc d'acier, ses pointes tirees vers l'homme
    demi = 34
    for k in range(-demi, demi + 1):
        t = abs(k) / demi
        x, ep = 34 + round(15 * t ** 1.8), 3 if t < .45 else 2 if t < .85 else 1
        e.line([(x - ep, c + k), (x + ep, c + k)], fill=FER_M)
        e.point((x - ep, c + k), fill=FER_C)
        if ep > 1:
            e.point((x - ep + 1, c + k), fill=FER_C)
        e.point((x + ep, c + k), fill=FER_F)
    e.rectangle([29, c - 6, 38, c + 6], fill=BOIS_S)
    for y in (-5, -2, 1, 4):
        e.line([(29, c + y), (38, c + y)], fill=LIGATURE)
    e, noix = calque(), 74                   # la corde, bandee jusqu'a la noix
    for s in (-1, 1):
        e.line([(48, c + s * (demi - 2)), (noix, c + s)], fill=CORDE, width=2)
    e = calque()                             # le carreau aux plumes rouges, et la noix
    e.line([(20, c - 1), (noix, c - 1)], fill=(206, 190, 150, 255))
    e.line([(20, c), (noix, c)], fill=(150, 130, 96, 255))
    e.polygon([(10, c), (17, c - 4), (21, c - 1), (21, c), (17, c + 3)], fill=FER_C)
    e.line([(12, c + 1), (18, c + 2)], fill=FER_F)
    for x in range(58, 71):
        e.line([(x, c - 3 if x > 60 else c - 2), (x, c - 2)], fill=(150, 34, 44, 255))
        e.line([(x, c + 1), (x, c + 2 if x > 60 else c + 1)], fill=(104, 22, 36, 255))
    e.rectangle([noix - 1, c - 3, noix + 3, c + 3], fill=FER_M)
    e.line([(noix - 1, c - 3), (noix + 3, c - 3)], fill=FER_C)
    e.line([(noix - 1, c + 3), (noix + 3, c + 3)], fill=FER_F)
    tout = Image.new("RGBA", taille, (0, 0, 0, 0))
    for im in calques:
        tout.alpha_composite(contour(im))
    return tout


def insigne(taille, x, y):
    """L'ecusson de fer au trou de serrure, le signe de la prison."""
    im = Image.new("RGBA", taille, (0, 0, 0, 0))
    e = ImageDraw.Draw(im)
    e.polygon([(x + i, y + j) for i, j in ((-6, -8), (6, -8), (7, -6), (7, 3), (4, 8), (0, 10), (-4, 8), (-7, 3), (-7, -6))], fill=FER_M)
    e.line([(x - 6, y - 8), (x + 6, y - 8)], fill=FER_C)
    e.line([(x - 7, y - 6), (x - 7, y + 3)], fill=FER_C)
    e.line([(x + 7, y - 5), (x + 7, y + 3), (x + 4, y + 8), (x + 1, y + 10)], fill=FER_F)
    e.rectangle([x - 2, y - 5, x + 2, y - 1], fill=NOIR)
    e.rectangle([x - 1, y - 6, x + 1, y], fill=NOIR)
    e.polygon([(x - 1, y), (x + 1, y), (x + 2, y + 5), (x - 2, y + 5)], fill=NOIR)
    return contour(im)


def main_dessous(f, src):
    """La main droite de l'homme porte le fut par-dessous, paume ouverte : le poing peint s'efface, la
    manche descend derriere le bois, les doigts remontent devant et le pouce passe par-dessus."""
    p = f.load()
    g, d = 312, 430                          # les colonnes touchees
    for y in range(853, 878):                # sous le fut : le bord de la veste, repris de plus bas
        for x in range(g, d):
            p[x, y] = src[x, 1757 - y]
    for y in range(774, 820):                # au-dessus : l'ombre sous la ceinture, puis la manche
        for x in range(405, d):
            p[x, y] = src[x, y] if y < 779 else src[432, y] if y > 792 else (24, 12, 18)
        for x in range(g, 405):
            p[x, y] = src[x, 748 + (y - 748) * 29 // 71]
        for x in range(g, 320):              # le bord de la manche
            p[x, y] = FOND if x < 316 else NOIR[:3]
    e = ImageDraw.Draw(f)
    fut = [(-4, BOIS_C), (-3, BOIS_C), (-2, BOIS_M), (-1, BOIS_M), (0, BOIS_M), (1, BOIS_M), (2, BOIS_M), (3, BOIS_S), (4, BOIS_F)]
    for k, c in fut:
        e.rectangle([g, (AXE + k) * G, d, (AXE + k) * G + G - 1], fill=c[:3])
    e.rectangle([g, (AXE - 5) * G, d, (AXE - 5) * G + G - 1], fill=NOIR[:3])
    e.rectangle([g, (AXE + 5) * G, d, (AXE + 5) * G + G - 1], fill=NOIR[:3])
    for y in range(816, 858):                # a droite de la main, le fut peint, plus mince
        for x in range(372, d + 1):          # le raccord se cache sous le pouce
            if y < 854:
                p[x, y] = src[436, y] if y > 819 else p[x, 815] if x > 404 else src[x, 748 + (y - 748) * 29 // 71]
            else:
                p[x, y] = src[x, 1757 - y]
    for x0, y0, dessin in (DOIGTS, POUCE):
        for j, ligne in enumerate(dessin.strip().splitlines()):
            for i, c in enumerate(ligne):
                if c != ".":
                    x, y = (x0 + i) * G, (y0 + j) * G
                    e.rectangle([x, y, x + G - 1, y + G - 1], fill=PEAU[c])


def arme(brute, sortie):
    origine = Image.open(brute).convert("RGB")
    f = origine.copy()
    p, src = f.load(), origine.load()
    # la corde de l'arc, au travers du corps : chaque colonne reprend ce qui l'entoure
    for x in range(252, 815):
        manche = any(a <= x <= b for a, b in MANCHES)
        for y in range(774, 793):
            p[x, y] = src[x, 771] if manche else src[x, 772 if y < 782 else 793]
        if any(a + 6 <= x <= b - 5 for a, b in MANCHES):
            for y in range(789, 793):        # le bord de la manchette, au-dessus du poing
                p[x, y] = (30, 30, 30)
    d = ImageDraw.Draw(f)
    d.rectangle([0, 770, 277, 862], fill=FOND)
    d.rectangle([800, 770, f.width - 1, 862], fill=FOND)
    for y in range(880, 1040):               # le bas du carquois, trop long
        for x in range(743, 900):
            if (x - 700) * .68 + (y - 870) * .73 > 92:
                p[x, y] = FOND
    cases = (f.width // G, f.height // G)
    im = arbalete(cases).resize(f.size, Image.NEAREST)
    m = im.getchannel("A")
    trou = m.load()
    for a, b in POINGS:                      # les poings passent devant
        for y in range(780, 880):
            for x in range(a, b):
                r, g, bl = src[x, y]
                if r > 95 and r - bl > 38 and r > g * 1.18 or 796 < y < 876 and a + 3 < x < b - 4:
                    trou[x, y] = 0
    f.paste(im.convert("RGB"), (0, 0), m)
    ecu = insigne(cases, 143, 136).resize(f.size, Image.NEAREST)
    f.paste(ecu.convert("RGB"), (0, 0), ecu.getchannel("A"))
    main_dessous(f, src)
    p = f.load()
    for a, b in POINGS[1:]:                  # deux taches de sang sur les poings
        for y in range(790, 850):
            for x in range(a + 2, b):
                if p[x, y][0] - p[x, y][1] > 75:
                    p[x, y] = (232, 178, 140)
    f.save(sortie)


def masque(figure, chemin):
    f, m = Image.open(figure).convert("RGB").load(), Image.open(chemin).convert("L")
    q, n = m.load(), 0
    for y in range(AXE * G - 60, AXE * G + 60):
        for x in range(40, 160):
            if f[x, y] == FOND and q[x, y]:
                q[x, y] = 0
                n += 1
    m.save(chemin)
    print(f"{n} pixels de fond retires du masque, dans l'etrier")


def centrer(chemin):
    calques = read_layers(chemin, "arbaletrier_centrer")
    x0, _, x1, _ = calques[0][1].getbbox()
    w, h = calques[0][1].size
    demi = max((x0 + x1) // 2, w - (x0 + x1) // 2)
    dx = demi - (x0 + x1) // 2
    neufs = []
    for nom, im in calques:
        o = Image.new("RGBA", (2 * demi, h), (0, 0, 0, 0))
        o.alpha_composite(im, (dx, 0))
        neufs.append((nom, o))
    palette = sorted({c[:3] for _, im in neufs for _, c in im.getcolors(1 << 20) if c[3]})
    write("arbaletrier_centre", neufs, chemin, tuple(n for n, _ in neufs), palette)
    print(f"{chemin} : {2 * demi} x {h}, centre sur les pieds")


if __name__ == "__main__":
    {"arme": arme, "masque": masque, "centrer": centrer}[sys.argv[1]](*sys.argv[2:])
