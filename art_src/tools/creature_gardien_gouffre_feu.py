"""Les quatre niveaux de feu du Gardien du gouffre : une seule figure, le feu qui monte à chaque cran.

    python creature_gardien_gouffre_feu.py <figure.png> <masque.png> <sans_fouet.png> <fouet.png> <préfixe de sortie> --hauteur N

<figure.png> et <masque.png> sont ceux de `creature_grille.py`, qui donne la
grille fine. <sans_fouet.png> est la même figure, la cape finie sous la
lanière ; <fouet.png> est le masque de la lanière seule. Écrit
`<préfixe>_cran_<n>.aseprite` (0 à 3), trois calques : Ombre, Créature
(entière, sans la lanière) et Fouet. La silhouette et le corps sont les mêmes
sur les quatre ; seuls changent les tons du feu (côtes, yeux, fouet, trous de
la cape) et la braise qui remonte le bas de la cape. Le canevas est centré sur
les pieds, pas sur la créature et son fouet : le jeu pose le sprite par le
milieu de sa largeur.
"""
import argparse
import math
import random
from concurrent.futures import ThreadPoolExecutor

from PIL import Image, ImageChops

from aseprite_io import work
from creature_grille import BORD, CREATURE, MARGE, SHADOW, shadow_cells, snap
from creature_layers import _lab, write

FOUET = "Fouet"
# Sept tons du plus sombre au plus clair, pour chaque cran.
RAMPES = (
    ((44, 20, 18), (76, 26, 18), (112, 36, 20), (146, 50, 22), (176, 68, 26), (200, 92, 32), (222, 124, 44)),
    ((60, 24, 18), (106, 34, 20), (154, 54, 22), (194, 76, 24), (220, 110, 30), (234, 146, 42), (244, 182, 64)),
    ((74, 28, 16), (136, 42, 22), (188, 68, 24), (228, 94, 26), (244, 146, 34), (246, 182, 54), (250, 214, 86)),
    ((104, 30, 16), (178, 52, 20), (226, 84, 24), (248, 126, 30), (253, 178, 54), (255, 216, 104), (255, 244, 196)),
)
SEUILS = (40, 60, 90, 120, 150, 175)     # la clarté qui sépare les sept tons
BRAISE = (0, 5, 12, 22)                  # la hauteur de cape gagnée par la braise, en pixels
FRANGES = (.745, .915)                   # la part de la hauteur où pendent les lambeaux : sous les mains, au-dessus des pieds


def est_feu(c):
    return c[0] >= 70 and c[0] > 2.75 * c[2] and c[0] - c[1] > 20


def rang(c):
    l = (3 * c[0] + 6 * c[1] + c[2]) / 10
    return sum(l > s for s in SEUILS)


def corps_seul(sans, masque, fouet, forme, palette):
    """La créature sans la lanière, sur la même grille : (image RGB, alpha)."""
    rgb, m = Image.open(sans).convert("RGB"), Image.open(masque).convert("L").point(lambda a: 255 if a > 128 else 0)
    box = m.getbbox()
    dessous = ImageChops.subtract(m, Image.open(fouet).convert("L"))
    fond = rgb.getpixel((2, 2))
    ecart = Image.new("L", rgb.size)
    ecart.putdata([255 if sum(abs(p[i] - fond[i]) for i in range(3)) > 90 else 0 for p in rgb.get_flattened_data()])
    m = ImageChops.lighter(dessous, ImageChops.multiply(ecart, m)).crop(box)
    couvre = m.resize(forme, Image.BOX)
    sommes = [ImageChops.multiply(c, m).resize(forme, Image.BOX).load() for c in rgb.crop(box).split()]
    im, cv, labs, memo = Image.new("RGB", forme), couvre.load(), [_lab(v) for v in palette], {}
    px = im.load()
    for y in range(forme[1]):
        for x in range(forme[0]):
            if cv[x, y] >= 128:
                v = tuple(min(255, round(s[x, y] * 255 / cv[x, y])) for s in sommes)
                if v not in memo:
                    lv = _lab(v)
                    memo[v] = palette[min(range(len(palette)), key=lambda i: math.dist(lv, labs[i]))]
                px[x, y] = memo[v]
    return im, couvre.point(lambda a: 255 if a >= 128 else 0)


def rougir(im, cran):
    """Le feu d'un calque, aux tons du cran."""
    o = im.copy()
    p = o.load()
    for y in range(o.height):
        for x in range(o.width):
            c = p[x, y]
            if c[3] and est_feu(c):
                yeux = y < o.height * .2
                p[x, y] = RAMPES[max(cran, 2) if yeux else cran][rang(c)] + (255,)
    return o


def braise(im, cran, haut, bas):
    """La braise des franges : elle part du bord bas de chaque lambeau et remonte la cape."""
    if not BRAISE[cran]:
        return im
    r = random.Random(7)
    vague = [r.random() for _ in range(im.width + 8)]
    p, q = im.load(), im.copy()
    o = q.load()

    def cape(c):                             # la cape tire au bleu, le corps au brun
        return c[3] and c[2] >= c[0] - 3 and max(c[:3]) < 70
    for x in range(im.width):
        h = BRAISE[cran] * (.35 + .65 * vague[x // 2]) * (.6 + .4 * math.sin(x * .37))
        for y in range(int(haut), int(bas)):
            if not cape(p[x, y]) or p[x, y + 1][3]:
                continue
            d = 0                            # (x, y) est le bas d'un lambeau
            while d < h and y - d >= haut and p[x, y - d][3] and max(p[x, y - d][:3]) < 70:
                u = d / h
                if u < .85 or (x + d) % 2:
                    o[x, y - d] = RAMPES[cran][min(6, int((1 - u) * (3 + cran)) + (vague[x] > .7))] + (255,)
                d += 1
    return q


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("figure")
    ap.add_argument("masque")
    ap.add_argument("sans_fouet")
    ap.add_argument("fouet")
    ap.add_argument("prefixe")
    ap.add_argument("--hauteur", type=int, required=True)
    ap.add_argument("--couleurs", type=int, default=24)
    a = ap.parse_args()
    small, alpha, palette = snap(a.figure, a.masque, a.hauteur, a.couleurs)
    corps, forme = corps_seul(a.sans_fouet, a.masque, a.fouet, small.size, palette)
    cx, cy, rx, ry = shadow_cells(alpha, a.hauteur - 1)
    demi = math.ceil(max(cx, small.width - cx)) + BORD
    W, H = 2 * demi, BORD + a.hauteur + MARGE
    ox, oy = demi - round(cx), BORD
    sombre = min(palette, key=lambda v: _lab(v)[0])
    ombre = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    for y in range(H):
        for x in range(W):
            if math.hypot((x - ox + .5 - cx) / rx, (y - oy + .5 - cy) / ry) < 1:
                ombre.putpixel((x, y), sombre + (255,))
    # la lanière : les cases de son masque, réduites comme la figure
    m = Image.open(a.masque).convert("L").point(lambda v: 255 if v > 128 else 0)
    f = Image.open(a.fouet).convert("L").crop(m.getbbox()).resize(small.size, Image.BOX).load()
    al, fa = alpha.load(), forme.load()
    entier, creature, fouet = (Image.new("RGBA", (W, H), (0, 0, 0, 0)) for _ in range(3))
    for y in range(small.height):
        for x in range(small.width):
            if not al[x, y]:
                continue
            c = small.getpixel((x, y)) + (255,)
            entier.putpixel((x + ox, y + oy), c)
            if f[x, y] >= 128 or not fa[x, y]:
                fouet.putpixel((x + ox, y + oy), c)
                if fa[x, y]:
                    creature.putpixel((x + ox, y + oy), corps.getpixel((x, y)) + (255,))
            else:
                creature.putpixel((x + ox, y + oy), c)
    haut, bas = (oy + a.hauteur * k for k in FRANGES)

    def ecrire(cran):
        calques = [(SHADOW, ombre), (CREATURE, braise(rougir(creature, cran), cran, haut, bas)),
                   (FOUET, rougir(fouet, cran))]
        nom = f"gardien_gouffre_cran_{cran}"
        write(nom, calques, f"{a.prefixe}_cran_{cran}.aseprite", (SHADOW, CREATURE, FOUET), palette)
        plat = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        for _, im in calques:
            plat.alpha_composite(im)
        plat.save(work(f"{nom}_grille.png"))

    with ThreadPoolExecutor(4) as ex:
        list(ex.map(ecrire, range(4)))
    print(f"4 crans, {W} x {H}, la créature {small.width} x {a.hauteur}, centrée sur ses pieds")


if __name__ == "__main__":
    main()
