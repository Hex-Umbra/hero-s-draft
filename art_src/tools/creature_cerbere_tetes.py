"""Les tetes du Cerbere, decoupees de sa figure, et le corps aux cous tranches qu'elles cachent.

    python creature_cerbere_tetes.py montage <figure.png> <code sans tetes.png> <montage.png>
    python creature_cerbere_tetes.py corps <figure.png> <repeinte.png> <corps.png>
    python creature_cerbere_tetes.py sprite <prefixe des figures> <hauteur> <sprite.aseprite> [sans quelles tetes ...]

« montage » pose sous les trois tetes le corps du code sans elles (creature_cerbere.py --sans, cale sur
la figure) : c'est l'image de depart de la repeinte. « corps » ne reprend de la repeinte que ce que les
tetes cachent : ailleurs, le corps est la figure, au pixel pres. Tetes posees, on retrouve donc la figure.
« sprite » met le tout sur la grille fine (creature_grille.py) : <prefixe>_figure.png, _masque.png, _corps.png et
_corps_masque.png donnent un .aseprite dont chaque tete, son ombre, le corps et la sienne sont des calques, tous
sur le meme canevas et la meme palette. Les ombres ne se recouvrent pas : celle d'une tete complete celle du
corps, et part avec elle. Avec des noms de tetes en plus, elles manquent : c'est l'apercu d'un cou tranche.
Les zones sont en pixels de la figure (1408 x 1216) ; leur bord interieur est la coupe, le long des fissures.
"""
import math
import os
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from creature_grille import BORD, MARGE
from creature_layers import _lab, own_palette, write

COULEURS = 28
# les ombres, en part de la largeur de la bete : le centre, sa hauteur au-dessus du bas, les deux rayons
OMBRES = {"corps": (.468, .060, .345, .060), "hurleuse": (.150, .068, .150, .032), "veilleuse": (.468, .100, .230, .046),
          "mordeuse": (.850, .055, .145, .034)}
CLAIR, DENSE = 80, 155


TETES = {
    "hurleuse": [(330, 570), (350, 556), (366, 572), (392, 552), (408, 558), (430, 526), (452, 520), (470, 484), (496, 468),
                 (508, 430), (532, 416), (540, 396), (584, 330), (584, 290), (579, 280), (420, 200), (180, 150), (90, 200), (80, 540), (250, 500)],
    "veilleuse": [(580, 20), (580, 280), (584, 290), (584, 428), (604, 442), (628, 462), (656, 468), (682, 477), (712, 470), (746, 478), (780, 464),
                  (802, 452), (838, 440), (838, 20)],
    "mordeuse": [(930, 350), (948, 490), (936, 512), (940, 546), (922, 574), (932, 606), (918, 640), (934, 674), (930, 706),
                 (954, 730), (985, 742), (1008, 758), (1048, 766), (1092, 800), (1124, 836), (1150, 876), (1192, 892),
                 (1205, 960), (1270, 960), (1340, 700), (1340, 560), (1200, 480), (1150, 350)],
}


def zone(taille, nom):
    m = Image.new("L", taille, 0)
    ImageDraw.Draw(m).polygon(TETES[nom], fill=255)
    return m


def toutes(taille):
    m = Image.new("L", taille, 0)
    for nom in TETES:
        m = ImageChops.lighter(m, zone(taille, nom))
    return m


def montage(figure, code, sortie):
    im, c = Image.open(figure).convert("RGB"), Image.open(code).convert("RGB")
    im.paste(c, (0, 0), toutes(im.size))
    im.save(sortie)


def corps(figure, repeinte, sortie):
    """Le fondu se fait vers l'interieur des zones : hors d'elles, pas un pixel ne change."""
    im, r = Image.open(figure).convert("RGB"), Image.open(repeinte).convert("RGB")
    m = toutes(im.size)
    doux = ImageChops.multiply(m, m.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.GaussianBlur(1.5)))
    im.paste(r, (0, 0), doux)
    im.save(sortie)


def reduire(image, masque, boite, taille):
    """Comme creature_grille.snap : la moyenne des seuls pixels de la creature, l'alpha tranche."""
    im, m = Image.open(image).convert("RGB").crop(boite), masque.crop(boite)
    couvre = m.resize(taille, Image.BOX)
    sommes = [ImageChops.multiply(c, m).resize(taille, Image.BOX).load() for c in im.split()]
    cv = couvre.load()
    return {(x, y): tuple(min(255, round(c[x, y] * 255 / cv[x, y])) for c in sommes)
            for y in range(taille[1]) for x in range(taille[0]) if cv[x, y] >= 128}


def ombres(l, sol, largeur):
    """{calque: {case: alpha}} : le corps d'abord, puis ce que chaque tete ajoute autour, sans doublon."""
    def dans(x, y, e, k=1.0):
        cx, haut, rx, ry = (v * l for v in e)
        return math.hypot((x + .5 - cx) / (rx * k), (y + .5 - (sol + 6 - haut)) / (ry * k)) < 1
    cases = [(x, y) for y in range(sol - round(.15 * l), sol + MARGE) for x in range(-BORD, largeur + BORD)]
    pris, sortie = set(), {}
    for nom, e in OMBRES.items():
        sortie[nom] = {c: DENSE if nom == "corps" and dans(*c, e, .74) else CLAIR for c in cases if c not in pris and dans(*c, e)}
        pris |= set(sortie[nom])
    return sortie


def sprite(prefixe, hauteur, sortie, *sans):
    def masque(nom):
        return Image.open(f"{prefixe}_{nom}.png").convert("L").point(lambda v: 255 * (v > 128))
    mf, mc = masque("masque"), masque("corps_masque")
    boite, h = mf.getbbox(), int(hauteur)
    taille = (round((boite[2] - boite[0]) * h / (boite[3] - boite[1])), h)
    figure, corps_ = reduire(f"{prefixe}_figure.png", mf, boite, taille), reduire(f"{prefixe}_corps.png", mc, boite, taille)
    palette = own_palette(list(figure.values()) + [v for c, v in corps_.items() if figure.get(c) != v], final=COULEURS)
    labs, memo = [_lab(v) for v in palette], {}

    def proche(v):
        if v not in memo:
            lv = _lab(v)
            memo[v] = palette[min(range(len(palette)), key=lambda i: math.dist(lv, labs[i]))]
        return memo[v] + (255,)
    W, H = taille[0] + 2 * BORD, BORD + h + MARGE

    def calque(cases):
        im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        for (x, y), v in cases.items():
            im.putpixel((x + BORD, y + BORD), v)
        return im
    sombre = min(palette, key=lambda v: _lab(v)[0])
    tetes = {n: zone(mf.size, n).crop(boite).resize(taille, Image.BOX).load() for n in TETES}
    calques = [(f"Ombre {n}", calque({c: sombre + (a,) for c, a in o.items()}))
               for n, o in ombres(taille[0], h - 1, taille[0]).items() if n not in sans]
    calques.append(("Corps", calque({c: proche(v) for c, v in corps_.items()})))
    for n, z in tetes.items():
        if n not in sans:
            calques.append((n.capitalize(), calque({c: proche(v) for c, v in figure.items() if z[c] >= 128})))
    nom = os.path.splitext(os.path.basename(sortie))[0]
    write(nom + "_grille", calques, sortie, [n for n, _ in calques], palette)
    plat = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    for _, im in calques:
        plat.alpha_composite(im)
    plat.save(f".work/{nom}_grille.png")
    print(f"{sortie} : {W} x {H}, la bete {taille[0]} x {h}, {len(palette)} couleurs")


if __name__ == "__main__":
    commandes = {"montage": montage, "corps": corps, "sprite": sprite}
    if len(sys.argv) < 5 or sys.argv[1] not in commandes:
        sys.exit(__doc__)
    commandes[sys.argv[1]](*sys.argv[2:])
