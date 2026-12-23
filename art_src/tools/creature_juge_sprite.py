"""Le sprite du Juge des damnes, et sa tete pour la carte du monde.

    python creature_juge_sprite.py <prefixe des figures> <hauteur> <sprite.aseprite>
    python creature_juge_sprite.py tete <tete devant le trone.png> <tete.png>

<prefixe>_figure.png et _masque.png donnent un .aseprite, les calques Ombre et Corps. La palette est
celle que le proprietaire a validee, fixee ici.

« tete » detache du trone la tete exportee par export_jeu.py : la pierre est la seule matiere beige qui touche
le bord. Un lisere clair cerne les cornes, noires sur le fond sombre du rond de la carte.
"""
import math
import sys

from PIL import Image, ImageDraw, ImageFilter

from creature_cerbere_tetes import reduire
from creature_grille import BORD, MARGE, foot_shadow
from creature_layers import _lab, write

# la palette validee par le proprietaire : la mediane seule jaunissait les cheveux et perdait le violet des yeux
PALETTE = [(v >> 16, v >> 8 & 255, v & 255) for v in (
    0x040405, 0x0b1018, 0x151010, 0x201a17, 0x151b22, 0x2a1625, 0x1f252d, 0x2b2621, 0x37312a, 0x2b303d,
    0x4a2a3f, 0x4a4035, 0x394149, 0x674444, 0x6e5230, 0x5c5548, 0x4e5469, 0x6f6858, 0x682c9e, 0x8c6a65,
    0xa17e49, 0x837e6c, 0x747c8f, 0x979487, 0xcead6f, 0xb1ab96, 0xb254f0, 0xa5b1be, 0xd0ccbb, 0xf1f0e8,
)]


def sprite(prefixe, hauteur, sortie):
    masque = Image.open(f"{prefixe}_masque.png").convert("L").point(lambda v: 255 * (v > 128))
    boite, h = masque.getbbox(), int(hauteur)
    l = round((boite[2] - boite[0]) * h / (boite[3] - boite[1]))
    cases = reduire(f"{prefixe}_figure.png", masque, boite, (l, h))
    labs, memo = [_lab(v) for v in PALETTE], {}

    def proche(v):
        if v not in memo:
            lv = _lab(v)
            memo[v] = PALETTE[min(range(len(PALETTE)), key=lambda i: math.dist(lv, labs[i]))]
        return memo[v] + (255,)
    W, H = l + 2 * BORD, BORD + h + MARGE
    corps = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    for (x, y), v in cases.items():
        corps.putpixel((x + BORD, y + BORD), proche(v))
    sombre = min(PALETTE, key=lambda v: _lab(v)[0])
    ombre = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    for x, y, a in foot_shadow(corps.getchannel("A")):
        if 0 <= x < W and y < H:
            ombre.putpixel((x, y), sombre + (a,))
    calques = [("Ombre", ombre), ("Corps", corps)]
    write("juge_grille", calques, sortie, [n for n, _ in calques], PALETTE)
    plat = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    for _, im in calques:
        plat.alpha_composite(im)
    plat.save(".work/juge_grille.png")
    print(f"{sortie} : {W} x {H}, le corps {l} x {h}, {len(PALETTE)} couleurs")


LISERE, COTE = (150, 160, 190), (92, 100, 130)               # le bord eclaire des cornes, puis l'autre
CORNES = 52                                                  # au-dessus de cette ligne de la tete, le noir est a elles


def tete(entree, sortie):
    im = Image.open(entree).convert("RGBA")
    w, h = im.size
    px = im.load()

    def pierre(x, y):
        return px[x, y][0] - px[x, y][2] >= 10

    def clair(x, y):
        return sum(px[x, y][:3]) > 300
    m = Image.new("L", (w, h))
    m.putdata([0 if pierre(x, y) else 255 for y in range(h) for x in range(w)])
    # une ouverture retire les fissures et les eclats de la pierre
    o = m.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MaxFilter(3))
    c = Image.composite(m, Image.new("L", (w, h)), o)
    for y in range(h):                                       # on garde les grandes taches : cornes, cheveux, costume
        for x in range(w):
            if c.getpixel((x, y)) == 255:
                ImageDraw.floodfill(c, (x, y), 128)
                n = c.histogram()[128]
                c = c.point(lambda v: (64 if n > 200 else 0) if v == 128 else v)
    c = c.point(lambda v: 255 * (v == 64))
    for _ in range(9):                                       # les pointes des meches reviennent, de proche en proche
        d = c.filter(ImageFilter.MaxFilter(3))
        for y in range(9, h):
            for x in range(w):
                if d.getpixel((x, y)) and not pierre(x, y) and clair(x, y):
                    c.putpixel((x, y), 255)
    bord = Image.new("L", (w + 2, h + 1), 0)                 # le visage, beige lui aussi, est un trou : il revient
    bord.paste(c, (1, 1))
    ImageDraw.floodfill(bord, (0, 0), 77)
    c = bord.crop((1, 1, w + 1, h + 1)).point(lambda v: 0 if v == 77 else 255)
    for y in range(h // 3):                                  # au-dessus du front, le beige est encore de la pierre
        for x in range(w):
            if pierre(x, y) and px[x, y][0] < 200:
                c.putpixel((x, y), 0)
    im.putalpha(c)

    def vide(x, y):
        return 0 <= x < w and 0 <= y < h and not c.getpixel((x, y))
    for y in range(CORNES):
        for x in range(w):
            if c.getpixel((x, y)) and sum(px[x, y][:3]) < 200:
                if vide(x - 1, y) or vide(x, y - 1):
                    im.putpixel((x, y), LISERE + (255,))
                elif vide(x + 1, y) or vide(x, y + 1):
                    im.putpixel((x, y), COTE + (255,))
    im.save(sortie)
    print(f"{sortie} : {w} x {h}")


if __name__ == "__main__":
    if len(sys.argv) == 4 and sys.argv[1] == "tete":
        sys.exit(tete(*sys.argv[2:]))
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    sprite(*sys.argv[1:])
