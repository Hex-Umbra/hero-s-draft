"""Les têtes du Berserker (il éternue) et du Paladin (il s'assoupit), posées par le code.

La tête est une pièce : on la soulève du sprite, on comble ce qu'elle cachait, puis on la repose décalée ou
inclinée. Chaque pixel reste un pixel du sprite, déplacé d'un nombre entier de cases ; seuls les paupières et
le fond de la bouche sont peints, aux couleurs du sprite.

    python gestes_tetes.py planche.png        # la planche de contrôle, agrandie
"""
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ICI = Path(__file__).parent
MARGE = 12  # la même que dans preparer_animation.py : la tête levée dépasse le haut du sprite


class Toile:
    """Le sprite agrandi de la marge, lu et écrit aux coordonnées du sprite."""

    def __init__(self, fig):
        self.im = Image.new('RGBA', (fig.width + 2 * MARGE, fig.height + 2 * MARGE))
        self.im.paste(fig, (MARGE, MARGE))
        self.p = self.im.load()

    def __setitem__(self, xy, couleur):
        self.p[xy[0] + MARGE, xy[1] + MARGE] = couleur


def masque(im, points, plein_au_dessus):
    """La pièce : le polygone, plus tout ce qui dépasse au-dessus de la ligne donnée."""
    m = Image.new('1', im.size)
    d = ImageDraw.Draw(m)
    d.polygon(points, fill=1)
    d.rectangle((0, 0, im.width, plein_au_dessus), fill=1)
    p, q = im.load(), m.load()
    return {(x, y) for x in range(im.width) for y in range(im.height) if q[x, y] and p[x, y][3]}


# ---------------------------------------------------------------- Le Berserker

TETE_B = [(103, 28), (103, 35), (100, 42), (92, 46), (91, 50), (97, 51), (95, 59), (102, 60), (103, 70), (106, 79),
          (110, 84), (116, 92), (120, 97), (130, 97), (132, 88), (138, 81), (141, 87), (145, 72), (144, 60), (151, 59),
          (152, 56), (147, 52), (152, 51), (152, 46), (146, 42), (142, 35), (142, 28)]
BOUCHE = 53  # la ligne entre la moustache et la lèvre : la mâchoire s'ouvre là

# dy : la tête monte (-) ou plonge (+) ; mach : ouverture de la bouche ; dx : de côté ; yeux fermés ou non.
POSES_B = dict(
    a=dict(dy=-1, mach=2), b=dict(dy=0, mach=1), c=dict(dy=-2, mach=4), d=dict(dy=-4, mach=6), e=dict(dy=-5, mach=7),
    jet=dict(dy=8, mach=6), jet2=dict(dy=10, mach=4), suit=dict(dy=7, mach=1), remonte=dict(dy=3, mach=0),
    ferme=dict(dy=0, mach=0), gauche=dict(dy=1, mach=0, dx=-2), droite=dict(dy=1, mach=0, dx=2))


def fondu(y, plein, fin):
    return min(max((fin - y) / (fin - plein), 0), 1)


def berserker(fig, dy, mach, dx=0):
    src, p = fig.load(), Toile(fig)
    tete = masque(fig, TETE_B, 30)
    # Sous la tête : l'ombre de la fourrure en haut, la peau ou la sangle voisine plus bas.
    for x, y in tete:
        if y < 37:
            p[x, y] = (0, 0, 0, 0)
        elif y < 78:
            p[x, y] = src[98, 41]
        else:
            g = next(i for i in range(1, 60) if (x - i, y) not in tete)
            r = next(i for i in range(1, 60) if (x + i, y) not in tete)
            p[x, y] = src[(x - g if g < r else x + r), y]
    visage = fig.copy()
    v = visage.load()
    peau, ombre, pli = src[116, 42], src[112, 41], src[106, 60]
    for x0, sens in ((112, 1), (126, -1)):  # les paupières serrées : un pli sombre sous le sourcil
        for i in range(6):
            x = x0 + i
            for y in (36, 37, 38, 39):
                v[x, y] = ombre if y > 36 else src[x, 35]
            creux = i if sens > 0 else 5 - i
            v[x, 39 if creux in (2, 3, 4) else 38] = pli
            v[x, 40] = peau
    for x0 in range(min(x for x, _ in tete), max(x for x, _ in tete) + 1):
        # Pour chaque colonne, où va chaque ligne de la tête ; puis la lecture inverse, sans trou.
        # Au milieu, la bouche s'ouvre d'un coup ; sur les côtés, la barbe s'étire peu à peu ; les mèches, pas du tout.
        loin = abs(x0 - 122.5)
        ouvre = mach * fondu(loin, 12, 27)
        coupe = loin < 7.5
        arrivee = []
        for y in range(100):
            part = (y >= BOUCHE) if coupe else 1 - fondu(y, 44, 64)
            arrivee.append(round(y + dy * fondu(y, 58, 97) + ouvre * part * fondu(y, 64, 97)))
        for y in range(-MARGE, 100):
            y0 = max((i for i in range(100) if arrivee[i] <= y), default=None)
            if y0 is None or (x0, y0) not in tete:
                continue
            p[x0 + dx, y] = v[x0, y0]
            if mach and coupe and y0 == BOUCHE - 1 and y > arrivee[y0]:  # le fond de la bouche, arrondi en bas
                t = (y - arrivee[y0]) / mach
                if loin < 7 - 3.5 * t * t:
                    p[x0 + dx, y] = src[122, 78] if t < .6 else src[124, 60]
                else:
                    p[x0 + dx, y] = v[x0, 56]
    return p.im


# ---------------------------------------------------------------- Le Paladin

TETE_P = [(62, 30), (66, 31), (71, 34), (80, 36), (84, 37), (87, 43), (91, 43), (94, 36), (96, 30)]
COU = (73, 34)

# L'inclinaison du heaume en degrés (+ vers le feu), et de combien il avance et s'enfonce.
POSES_P = dict(p1=(4, 0, 0), p2=(8, 1, 0), p3=(12, 1, 1), p4=(16, 2, 1), p5=(20, 2, 2), sursaut=(-6, -1, -1), retour=(-3, 0, 0))


def paladin(fig, angle, avance, descend):
    src, p = fig.load(), Toile(fig)
    tete = masque(fig, TETE_P, 29)
    for x, y in tete:
        p[x, y] = src[69, 32] if y >= 29 and 65 <= x <= 91 else (0, 0, 0, 0)  # l'ombre du col sous le heaume
    a = math.radians(angle)
    biais, pente = math.tan(a / 2), math.sin(a)
    # Trois glissements entiers font la rotation : chaque pixel garde sa couleur, aucun ne se perd.
    for x, y in tete:
        i, j = x - COU[0], y - COU[1]
        i -= round(biais * j)
        j += round(pente * i)
        i -= round(biais * j)
        p[i + COU[0] + avance, j + COU[1] + descend] = src[x, y]
    return p.im


def poses(nom, fig):
    if nom == 'berserker_assis':
        return {k: berserker(fig, **v) for k, v in POSES_B.items()}
    return {k: paladin(fig, *v) for k, v in POSES_P.items()}


if __name__ == '__main__':
    cases = []
    for nom, boite in (('berserker_assis', (90, 0, 180, 118)), ('paladin_adosse', (52, 0, 142, 82))):
        fig = Image.open(ICI / 'img' / f'{nom}.png').convert('RGBA')
        cases.append([im.crop(boite) for im in (Toile(fig).im, *poses(nom, fig).values())])
    z = 3
    planche = Image.new('RGB', (7 * 94 * z, (2 * 122 + 2 * 86) * z), (60, 66, 78))
    y = 0
    for ligne in cases:
        for i, c in enumerate(ligne):
            c = c.resize((c.width * z, c.height * z), 0)
            planche.paste(c, (i % 7 * 94 * z, y + i // 7 * (c.height + 12)), c)
        y += 2 * 122 * z
    planche.save(sys.argv[1])
