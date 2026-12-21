"""Le puits du Gardien du gouffre, la porte des Enfers, dessiné par le code à la taille du jeu.

Une margelle de pierre au sol, trois anneaux de fer riveté qui ferment le
puits, un îlot de pierre au centre, qui porte le boss et ne tombe jamais.
À chaque cran, l'anneau le plus proche du centre tombe et le feu s'élargit.
Un pixel d'art par pixel de 1080p, tous les calques sur le même canevas,
tous derrière la créature.

    python creature_gardien_gouffre_puits.py <dossier de sortie>

Écrit les calques, du fond vers l'avant : `puits_margelle.png`,
`puits_feu.png`, `puits_fut.png` (le pied de l'îlot), `puits_anneau_<n>.png`
(de 3, le plus grand, à 1, le plus proche du centre), `puits_flammes_<cran>.png`
(1 à 3, les langues qui montent du bord lointain), `puits_ilot.png` ; puis `puits_cran_<n>.png` (0 à 3), les quatre états
assemblés. Les pieds du boss se posent au centre de l'îlot, que la commande
affiche.
"""
import argparse
import math
import os
import random

from PIL import Image

RX, RY = 310, 70                    # l'ouverture du puits
RAYONS = (.36, .57, .78, 1.0)       # l'îlot, puis le bord de chaque anneau
MARGE_X, MARGE_Y = 46, 14           # la margelle, autour de l'ouverture
HAUT = 90                           # la place des flammes, au-dessus
W, H = 2 * (RX + MARGE_X) + 8, HAUT + 2 * (RY + MARGE_Y) + 16
CX, CY = W // 2, HAUT + RY + MARGE_Y
PROFOND = 20                        # la surface du feu, sous le bord
FER_EP = 6                          # l'épaisseur visible d'un anneau

NOIR = (16, 13, 15)
FER = ((30, 26, 28), (46, 41, 42), (62, 56, 56), (84, 76, 73), (118, 108, 101))
ROUILLE = ((70, 38, 26), (104, 56, 33))
PIERRE = ((38, 34, 36), (62, 56, 56), (84, 77, 74), (106, 98, 92), (134, 124, 114))
FEU = ((74, 18, 14), (132, 34, 16), (192, 62, 18), (232, 112, 26), (250, 168, 48), (255, 222, 120))


def bruit(graine):
    """Un bruit de valeurs, lissé, entre 0 et 1."""
    r = random.Random(graine)
    t = [r.random() for _ in range(4096)]

    def v(i, j):
        return t[(i * 57 + j * 131 + (i * j) % 17) % 4096]

    def n(x, y):
        i, j = math.floor(x), math.floor(y)
        u, w = x - i, y - j
        u, w = u * u * (3 - 2 * u), w * w * (3 - 2 * w)
        return (v(i, j) * (1 - u) + v(i + 1, j) * u) * (1 - w) + (v(i, j + 1) * (1 - u) + v(i + 1, j + 1) * u) * w
    return n


def polaire(x, y, dy=0):
    u, v = (x - CX) / RX, (y - CY - dy) / RY
    return math.hypot(u, v), math.atan2(v, u)


def calque(ton):
    """Un calque : ton(x, y) rend une couleur, ou None pour le vide."""
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    p = im.load()
    for y in range(H):
        for x in range(W):
            c = ton(x, y)
            if c:
                p[x, y] = c + (255,)
    return im


def margelle():
    n = bruit(3)
    blocs = 26

    def ton(x, y):
        u, v = (x - CX) / (RX + MARGE_X), (y - CY) / (RY + MARGE_Y)
        dehors = math.hypot(u, v)
        k, a = polaire(x, y)
        if k <= 1:                                      # la paroi lointaine, éclairée par le feu
            if polaire(x, y, PROFOND)[0] <= 1:
                return NOIR
            joint = (a * blocs / math.tau) % 1 < .05
            return FEU[0] if joint else FEU[1] if n(x / 7, y / 4) > .55 else (96, 40, 26)
        if dehors > 1:                                  # l'épaisseur de la pierre, côté joueur
            if math.hypot(u, (y - CY - 8) / (RY + MARGE_Y)) <= 1 and y > CY:
                return PIERRE[0] if (a * blocs / math.tau) % 1 > .05 else NOIR
            return None
        if (a * blocs / math.tau) % 1 < .035:
            return PIERRE[0]
        if k < 1.018:
            return PIERRE[4]
        if dehors > .982:
            return PIERRE[4] if math.sin(a) < .3 else PIERRE[3]
        i = 2 + (n(x / 9, y / 4) > .62) - (n(x / 5 + 40, y / 3) > .74)
        return PIERRE[i]
    return calque(ton)


def feu():
    n, m = bruit(8), bruit(9)

    def ton(x, y):
        k, _ = polaire(x, y, PROFOND)
        if polaire(x, y)[0] > 1 or k > 1:
            return None
        g = .6 * n(x / 34, (y - CY) / 9) + .4 * m(x / 13 + 9, (y - CY) / 4)
        veine = 1 - abs(g - .5) * 7                     # des veines claires dans la croûte sombre
        t = max(veine, .5 - k * .25 + (g - .5))
        i = 1 + (t > .3) + (t > .5) + (t > .72) + (t > .92)
        return FEU[max(0, i - (k > .95))]
    return calque(ton)


def anneau(n_):
    """L'anneau n (1, le plus proche du centre) : des plaques rivetées, l'arête claire en haut à gauche."""
    k0, k1 = RAYONS[n_ - 1], RAYONS[n_]
    n = bruit(20 + n_)
    plaques = (10, 14, 18)[n_ - 1]
    decal = n_ * .31

    def dedans(x, y, dy=0):
        k, _ = polaire(x, y, dy)
        return k0 < k <= k1

    def ton(x, y):
        k, a = polaire(x, y)
        if not dedans(x, y):
            for d in range(1, FER_EP + 1):              # la tranche, vue sur le bord intérieur lointain
                if dedans(x, y - d) and polaire(x, y)[0] <= k0:
                    return FER[1] if d < 3 else FER[0] if d < FER_EP else NOIR
            return None
        larg = (k1 - k0) * RX
        bi, be = (k - k0) * RX, (k1 - k) * RX           # la distance aux deux bords, en pixels de large
        part = (a * plaques / math.tau + decal) % 1
        arc = part * math.tau / plaques * k * RX        # la distance au joint, le long de l'anneau
        lum = -math.sin(a) * .5 - math.cos(a) * .5      # la lumière vient du haut à gauche
        if be < 3 or arc < 2.4:
            return NOIR
        if bi < 4:
            return FER[4] if math.sin(a) > -.2 else FER[3]
        if be < 7:
            return FER[3] if lum > 0 else FER[1]
        if arc < 5:
            return FER[3]
        for f in (.25, .75):                            # deux rivets par plaque et par bord
            for r0 in (k0 + (k1 - k0) * .24, k1 - (k1 - k0) * .24):
                b = (math.floor(a * plaques / math.tau + decal) + f - decal) * math.tau / plaques
                dx, dy = x - CX - math.cos(b) * r0 * RX, y - CY - math.sin(b) * r0 * RY
                q = (dx / 4.2) ** 2 + (dy / 2.6) ** 2
                if q <= 1:
                    return FER[4] if dx + dy * 1.4 < -.6 else FER[3]
                if q <= 2.1:
                    return FER[0]
        if abs(bi - larg / 2) < 2:                      # la gorge, au milieu
            return FER[0]
        t = n(x / 8, y / 3.5)
        if t > .74:
            return ROUILLE[1 if n(x / 3, y / 2) > .5 else 0]
        return FER[1 + (t > .3) + (lum > .35 and t > .42)]
    return calque(ton)


def ilot(fut):
    """Le dessus de l'îlot, ou son fût, que les anneaux cachent tant qu'ils tiennent."""
    n = bruit(41)
    k0 = RAYONS[0] - .012
    fond = PROFOND + 4

    def ton(x, y):
        k, a = polaire(x, y)
        if k <= k0:
            if fut:
                return None
            r = (k0 - k) * RX
            if r < 3:
                return PIERRE[4] if math.sin(a) < .4 else PIERRE[3]
            fente = abs(n(x / 16, y / 6) - .5)
            if fente < .018:
                return PIERRE[0]
            t = n(x / 9 + 30, y / 4)
            return PIERRE[1 + (t > .3) + (t > .7)]
        for d in range(1, fond if fut else 1):          # le fût de pierre, qui plonge dans le feu
            if y > CY and polaire(x, y - d)[0] <= k0:
                if d > fond - 5 + 3 * math.sin(x * .4):
                    return FEU[3]
                if d > fond - 10 + 4 * n(x / 6, 3):
                    return FEU[1]
                return PIERRE[0] if n(x / 7, y / 9) < .62 else PIERRE[1]
        return None
    return calque(ton)


def flammes(cran):
    """Les langues de feu, dressées sur le bord lointain de l'ouverture."""
    r = random.Random(50 + cran)
    k = RAYONS[cran]
    ht = (0, 24, 40, 60)[cran]
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    p = im.load()
    langues = []
    a = math.pi + .12
    while a < math.tau - .12:
        langues.append((a, r.choice((.35, .5, .7, 1)) * r.uniform(.85, 1.1) * ht * (.55 + .45 * math.sin(a - math.pi)), r.uniform(8, 15), r.uniform(0, 6)))
        a += r.uniform(11, 27) / (k * RX)
    for c, (kl, kh) in enumerate(((1, 1), (.72, .74), (.46, .5), (.24, .28))):
        for a, h, l, ph in langues:
            bx, by = CX + math.cos(a) * k * RX * .96, CY + PROFOND * .7 + math.sin(a) * k * RY * .96
            for d in range(int(h * kh) + 4):
                u = d / (h * kh + 4)
                demi = l * kl * (1 - u) ** .85 * (1 + .2 * math.sin(u * 6 + ph))
                cx = bx + 5 * math.sin(u * 3.4 + ph) * u
                for x in range(round(cx - demi), round(cx + demi) + 1):
                    y = round(by) - d
                    if 0 <= x < W and 0 <= y < H:
                        p[x, y] = FEU[1 + c] + (255,)
    return im


def assembler(calques, cran):
    im = calques['margelle'].copy()
    im.alpha_composite(calques['feu'])
    im.alpha_composite(calques['fut'])
    for i in (3, 2, 1):
        if i > cran:
            im.alpha_composite(calques[f'anneau_{i}'])
    if cran:
        im.alpha_composite(calques[f'flammes_{cran}'])
    im.alpha_composite(calques['ilot'])
    return im


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('sortie')
    a = ap.parse_args()
    os.makedirs(a.sortie, exist_ok=True)
    calques = {'margelle': margelle(), 'feu': feu(), 'fut': ilot(True), 'ilot': ilot(False)}
    for i in (1, 2, 3):
        calques[f'anneau_{i}'] = anneau(i)
        calques[f'flammes_{i}'] = flammes(i)
    for nom, im in calques.items():
        im.save(os.path.join(a.sortie, f'puits_{nom}.png'))
    for cran in range(4):
        assembler(calques, cran).save(os.path.join(a.sortie, f'puits_cran_{cran}.png'))
    print(f'canevas {W} x {H}, centre de l\'îlot en ({CX}, {CY}), {len(calques)} calques, 4 états')


if __name__ == '__main__':
    main()
