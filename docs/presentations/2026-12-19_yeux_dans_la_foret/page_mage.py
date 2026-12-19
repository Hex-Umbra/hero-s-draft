"""La Mage tourne une page : les images du geste, dessinées par le code sur la grille du sprite.

Le livre est ouvert en V, vu du côté de sa couverture : une feuille part de la moitié du fond, se dresse
au-dessus du livre, puis se couche de notre côté. La main du fond la pousse et revient à sa place.

    python page_mage.py planche.png        # la planche de contrôle, agrandie
"""
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ICI = Path(__file__).parent
# Les couleurs du sprite, rien d'autre.
CLAIR, MOYEN, SOMBRE = (243, 201, 125), (174, 124, 85), (121, 82, 71)
BRUN, NOIR, ROUGE, PRUNE, ORANGE = (45, 19, 20), (26, 6, 9), (128, 48, 55), (88, 31, 68), (218, 113, 32)

PLI = ((56, 105), (83, 118))        # la pliure du livre, cachée derrière la couverture
AVANT, HAUT = (9, 3), (-1, -27)     # vers nous, et vers le haut, en pixels du sprite
OUVERTURE = 40                      # degrés entre chaque moitié du livre et la verticale
EPAULE = (93, 105)                  # d'où sort l'avant-bras du fond
REPOS = (79, 97)                    # le bout des doigts au repos

# Une ligne par image de 0,1 s : angle de la feuille (0 au fond, 1 couchée de notre côté), retard du bord libre, main.
# main : 'r' au repos, 'f' sur la feuille, ou un point du retour.
IMAGES = [
    (None, 0, (78, 95)),            # les doigts se lèvent
    (.10, -.10, 'f'),
    (.23, -.26, 'f'),
    (.38, -.36, 'f'),
    (.53, -.40, 'f'),
    (.68, -.34, 'f'),
    (.81, -.14, (77, 87)),          # la main lâche, la feuille tombe seule
    (.90, .06, (79, 92)),
    (.97, .03, (80, 95)),
]


def point(u, v, angle, retard):
    """Un point de la feuille : u le long de la pliure, v de la pliure au bord libre."""
    x = PLI[0][0] + (PLI[1][0] - PLI[0][0]) * u
    y = PLI[0][1] + (PLI[1][1] - PLI[0][1]) * u
    base = angle + .10 * (u - .6)   # le coin tenu par la main part en premier
    longueur = .62 + .38 * math.sin(math.pi * min(max(base, 0), 1))
    pas = 12
    for i in range(round(v * pas)):  # la feuille se courbe : son bord libre traîne derrière
        a = base + retard * (i / pas)
        t = math.radians(-OUVERTURE + 2 * OUVERTURE * a)
        x += longueur / pas * (AVANT[0] * math.sin(t) / math.sin(math.radians(OUVERTURE)) + HAUT[0] * math.cos(t))
        y += longueur / pas * (AVANT[1] * math.sin(t) / math.sin(math.radians(OUVERTURE)) + HAUT[1] * math.cos(t))
    return x, y - 2.2 * v * math.sin(math.pi * u)  # le papier bombe un peu en son milieu


def devant(x, y):
    """La moitié du livre tournée vers nous (couverture, tranche) et la main qui la tient : elles cachent la feuille."""
    haut = [(55, 100), (60, 97), (62, 93), (64, 91), (67, 91), (69, 92), (72, 94), (74, 96), (77, 97), (80, 99),
            (84, 102), (88, 104), (96, 105)]
    if x < haut[0][0] or x > haut[-1][0]:
        return x > haut[-1][0]
    for (x0, y0), (x1, y1) in zip(haut, haut[1:]):
        if x0 <= x <= x1:
            return y >= y0 + (y1 - y0) * (x - x0) / (x1 - x0)


def image(fig, angle, retard, main):
    im = fig.copy()
    p = im.load()
    # La main du fond quitte la tranche : on rend le fond, et la tranche sous les doigts.
    for x in range(76, 90):
        for y in range(94, 104):
            if not devant(x, y):
                p[x, y] = (0, 0, 0, 0)
            elif p[x, y][3] == 0 or p[x, y][:3] in (CLAIR, ORANGE, ROUGE, PRUNE, (0, 0, 0)) or (x < 83 and y < 101):
                p[x, y] = (*MOYEN, 255)
    couche = Image.new('RGBA', im.size)
    d = ImageDraw.Draw(couche)
    if main == 'f':
        main = point(.72, 1, angle, retard)
    mx, my = round(main[0]), round(main[1])
    # L'avant-bras : la manche sombre, son liseré prune en haut.
    n = max(abs(EPAULE[0] - mx), abs(EPAULE[1] - my))
    for i in range(2, n + 1):
        x, y = round(mx + (EPAULE[0] - mx) * i / n), round(my + (EPAULE[1] - my) * i / n)
        for k, c in enumerate((PRUNE if i % 3 else ROUGE, BRUN, BRUN, NOIR)):
            d.point((x, y - 1 + k), (*c, 255))
    # La feuille, par petits quadrilatères, éclairée selon sa pente.
    if angle is not None:
        for j in range(12):
            for i in range(14):
                u0, u1, v0, v1 = i / 14, (i + 1) / 14, j / 12, (j + 1) / 12
                q = [point(u, v, angle, retard) for u, v in ((u0, v0), (u1, v0), (u1, v1), (u0, v1))]
                a = angle + retard * v0
                teinte = CLAIR if a < .62 and u0 < .80 else MOYEN
                if a > .86:
                    teinte = MOYEN if u0 < .55 else SOMBRE
                d.polygon(q, fill=(*teinte, 255))
        # Le bord libre et les deux petits côtés, un ton plus bas.
        for c, uv in ((SOMBRE, [(1, v / 12) for v in range(13)]), (MOYEN, [(u / 14, 1) for u in range(15)])):
            d.line([point(u, v, angle, retard) for u, v in uv], fill=(*c, 255))
        # Quelques lignes d'écriture sur la face claire.
        if .2 < angle < .62:
            for v in (.50, .64, .78):
                for k in range(3, 11):
                    if (k * 7 + round(v * 50)) % 5:
                        d.point(point(k / 14 + .02, v, angle, retard), (*MOYEN, 255))
    # Le bout des doigts : les phalanges au-dessus du bord, les doigts plus sombres posés sur la page.
    for j, ligne in enumerate(('.ccc.', 'ccccm', 'oomos', 'o.o..' if angle is not None else '.....')):
        for i, c in enumerate(ligne):
            if c != '.':
                d.point((mx - 2 + i, my - 2 + j), (*{'c': CLAIR, 'm': MOYEN, 'o': ORANGE, 's': SOMBRE}[c], 255))
    q = couche.load()
    seuls = [(x, y) for x in range(45, 97) for y in range(60, 110) if q[x, y][3]
             and sum(q[x + i, y + j][3] > 0 for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))) < 2]
    for x, y in seuls:
        q[x, y] = (0, 0, 0, 0)
    for x in range(im.width):
        for y in range(im.height):
            if q[x, y][3] and x < 97 and (not devant(x, y) or (p[x, y][3] == 0 and x < 90 and y < 105)):
                p[x, y] = q[x, y]
    return im


def images(fig):
    return [image(fig, *i) for i in IMAGES]


if __name__ == '__main__':
    fig = Image.open(ICI / 'img' / 'mage_assise.png').convert('RGBA')
    toutes = [fig, *images(fig)]
    z, boite = 6, (40, 68, 120, 126)
    w, h = (boite[2] - boite[0]) * z, (boite[3] - boite[1]) * z
    planche = Image.new('RGB', (w * 4 + 18, (h + 6) * math.ceil(len(toutes) / 4)), (60, 66, 78))
    for i, im in enumerate(toutes):
        c = im.crop(boite).resize((w, h), 0)
        planche.paste(c, ((w + 6) * (i % 4), (h + 6) * (i // 4)), c)
    planche.save(sys.argv[1])
