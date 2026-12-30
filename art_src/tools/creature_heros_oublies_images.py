"""Les images fixes des trois heritiers du Vide, tirees du portrait de leur classe, plus celles qu'ils partagent.

    python creature_heros_oublies_images.py [dossier des ennemis]     (par defaut, celui du jeu)

Pour chaque classe, ecrit dans le dossier de son heritier :

- head.png : sa tete sur la carte, ternie et tenue par les cinq fils (M168) ;
- taken.png : son portrait terni, tire vers l'encre, les yeux blancs, pour « Le prix » de l'ecran des scores (M176) ;
- sprite.png et sprite_shadow.png : ceux du Premier Heros, copies, puisque sa forme divine est la meme (M130).

Tout vient de sprites/heros/<classe>/<classe>.aseprite, sans son ombre. Les deux images valides sont celles des pages 2026-12-28_tete_du_heros_vainqueur
(<classe>_fils.png) et 2026-12-26_ecran_scores (<classe>_pris.png) ; le script s'arrete si un pixel s'en ecarte.
"""
import os
import shutil
import sys

from PIL import Image, ImageChops, ImageDraw

import creature_premier_heros_attaque as at
from aseprite_io import _visible, read_layers

ICI = os.path.dirname(os.path.abspath(__file__))
DEPOT = os.path.normpath(os.path.join(ICI, "..", ".."))
ENNEMIS = os.path.join(DEPOT, "assets", "data", "enemies")
PAGES = os.path.join(DEPOT, "docs", "presentations")
HERITIERS = dict(paladin="paladin_oublie", mage="mage_oubliee", berserker="berserker_oublie")

YEUX = dict(paladin=((110, 33), (123, 33)), mage=((102, 47), (113, 47)), berserker=((110, 51), (125, 51)))      # dans le portrait
# la tete : son coin et son cote dans le portrait
CADRES = dict(paladin=(79, 0, 78), mage=(63, 0, 88), berserker=(75, 2, 84))
# les fils de la tete, dans l'ordre de at.COULEURS : d'ou ils tombent, puis ou ils se perdent derriere elle
FILS = dict(
    paladin=((15.4, -4.3, 8, 62.7), (26.7, -1.5, 17.9, 66.9), (40, 0, 40, 20), (64.2, -.8, 70, 66.1), (52.8, -.5, 58.4, 62)),
    mage=((17.2, -1, 8, 74.4), (30.5, 0, 21, 70), (45, 0, 43, 20), (72.69, -1.28, 78.64, 74.69), (59.25, 0, 66, 68)),
    berserker=((16.5, 0, 11, 54), (29, 0, 22, 52), (43, 0, 42, 21), (69.2, -.4, 75.4, 70.5), (56.75, 0, 64, 72)))
SOMBRE = .45                                         # le bord d'un fil


def ternir(im, change):
    """`change` : la couleur ternie d'un pixel, depuis sa couleur, sa luminance et sa ligne."""
    out = im.copy()
    p = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = p[x, y]
            if a:
                p[x, y] = change((r, g, b), .30 * r + .59 * g + .11 * b, y) + (a,)
    return out


def tete(portrait, classe):
    x, y, cote = CADRES[classe]
    im = portrait.crop((x, y, x + cote, y + cote))
    if classe == "mage":                             # le bout de son baton, qui entrerait dans le cadre
        im.paste((0, 0, 0, 0), (0, 35, 12, cote))
    corps = ternir(im, lambda c, l, _: tuple(int((.28 * v + .72 * l) * t) for v, t in zip(c, (.86, .88, 1))))
    out = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(out)
    for ton, (x0, y0, x1, y1) in zip(at.COULEURS, FILS[classe]):
        pts = [(round(x0 + (x1 - x0) * (k / 20) ** 2), round(y0 + (y1 - y0) * k / 20)) for k in range(21)]
        d.line(pts, fill=tuple(int(v * SOMBRE) for v in ton) + (255,), width=4)
        d.line(pts, fill=ton + (255,), width=2)
    out.alpha_composite(corps)
    return out


def pris(portrait, classe):
    """Terni, tire vers l'encre, plus sombre vers le haut ou les fils le tiennent ; deux yeux blancs."""
    out = ternir(portrait, lambda c, l, y: tuple(round((v * .34 + l * .66) * (.60 + .18 * y / portrait.height) * .92 + t * .08) for v, t in zip(c, (20, 22, 46))))
    for x, y in YEUX[classe]:
        for dy in range(-1, 2):
            for dx in range(-2, 3):
                if abs(dx) + abs(dy) < 3:
                    out.putpixel((x + dx, y + dy), (255, 255, 255, 255))
    return out


def valider(im, *page):
    with Image.open(os.path.join(PAGES, *page)) as f:
        ecart = ImageChops.difference(_visible(im), _visible(f)).getbbox(alpha_only=False)
    assert ecart is None, f"{page[-1]} : un pixel s'ecarte de l'image validee, dans {ecart}"


def main():
    cible = sys.argv[1] if len(sys.argv) > 1 else ENNEMIS
    for classe, ennemi in HERITIERS.items():
        portrait = dict(read_layers(os.path.join(ICI, "..", "sprites", "heros", classe, classe + ".aseprite"), "heritier_" + classe))["Créature"]
        t, p = tete(portrait, classe), pris(portrait, classe)
        valider(t, "2026-12-28_tete_du_heros_vainqueur", "img", classe + "_fils.png")
        valider(p, "2026-12-26_ecran_scores", "img", classe + "_pris.png")
        dossier = os.path.join(cible, ennemi)
        os.makedirs(dossier, exist_ok=True)
        t.save(os.path.join(dossier, "head.png"), optimize=True)
        p.save(os.path.join(dossier, "taken.png"), optimize=True)
        for nom in ("sprite.png", "sprite_shadow.png"):
            shutil.copyfile(os.path.join(ENNEMIS, "premier_heros", nom), os.path.join(dossier, nom))
        print(f"{ennemi} : head.png {t.size}, taken.png {p.size}, identiques aux images validees ; sprite.png et sprite_shadow.png copies")


if __name__ == "__main__":
    main()
