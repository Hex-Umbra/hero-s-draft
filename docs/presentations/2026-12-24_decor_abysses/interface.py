"""L'interface du combat, simplifiee, sur un fond transparent : img/i_groupe.webp et img/i_reflet.webp.

    python ../../docs/presentations/2026-12-24_decor_abysses/interface.py     (depuis art_src/tools)

Les traits viennent des maquettes de la balance du Juge, et leurs places du jeu. C'est une maquette, pas le jeu.
"""
import math
import os
import sys

from PIL import Image, ImageDraw

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.getcwd(), os.path.join(ICI, "..", "2026-12-23_balance_du_juge")]
import maquettes as mq
from creature_arc import feet, png

ENNEMIS = os.path.join(mq.REPO, "assets", "data", "enemies")
GROUPE = (("elementaire_foudre", 150, "14"), ("golem_moine", 210, "22"), ("liche_mineure", 240, "18"), ("elementaire_givre", 160, "9"), ("chevalier_spectral", 130, "16"))


def intention(d, x, y, s):
    d.rounded_rectangle((x - 40, y - 17, x + 40, y + 17), 9, fill=(13, 10, 20, 235), outline=(232, 92, 70, 255), width=2)
    d.line((x - 26, y + 8, x - 11, y - 8), fill=(240, 190, 170, 255), width=4)
    d.line((x - 27, y - 1, x - 17, y + 9), fill=(240, 190, 170, 255), width=3)
    mq.texte(d, (x + 13, y), s, 21)


def commun(c):
    d = ImageDraw.Draw(c)
    mq.barre(d, 850, 572, 220, 24, .8, "86 / 108")
    for x in (765, 1155):
        d.ellipse((x - 40, 780, x + 40, 860), fill=(24, 20, 30, 255), outline=(217, 164, 65, 255), width=3)
    for x, r, t, col in ((465, 70, "3/3", (38, 92, 190)), (1455, 60, "Fin", (120, 40, 34))):
        d.ellipse((x - r, 1000 - r, x + r, 1000 + r), fill=col + (255,), outline=(217, 190, 130, 255), width=4)
        mq.texte(d, (x, 1000), t, 30)
    r = 1.5 * 1080 * .8
    for i, n in enumerate(("concentration", "frappe", "pacte", "sang", "eclat")):
        a = (i - 2) * .08
        im = Image.open(os.path.join(mq.CARTES, n + ".webp")).convert("RGBA").resize((133, 202), Image.LANCZOS)
        im = im.rotate(-math.degrees(a), resample=Image.BICUBIC, expand=True)
        y = round(1080 + r - r * math.cos(a) - im.height / 2)
        c.alpha_composite(im.crop((0, 0, im.width, min(im.height, 1080 - y))), (round(960 + r * math.sin(a) - im.width / 2), y))
    return d


def main():
    c = Image.new("RGBA", (1920, 1080), (0, 0, 0, 0))
    d = commun(c)
    for i, (nom, pv, coup) in enumerate(GROUPE):
        s = png(os.path.join(ENNEMIS, nom, "sprite.png"))
        x, y = feet(i)
        tete = y - s.getchannel("A").getbbox()[3] + s.getchannel("A").getbbox()[1]
        mq.barre(d, x - 85, tete - 34, 170, 22, .7, f"{round(pv * .7)} / {pv}")
        intention(d, x, tete - 58, coup)
    c.save(os.path.join(ICI, "img", "i_groupe.webp"), quality=90)
    c = Image.new("RGBA", (1920, 1080), (0, 0, 0, 0))
    d = commun(c)
    mq.barre(d, 660, 28, 600, 28, .84, "322 / 384")
    mq.texte(d, (960, 14), "Le Reflet", 20, (255, 236, 179))
    intention(d, 960, 84, "8")
    c.save(os.path.join(ICI, "img", "i_reflet.webp"), quality=90)


if __name__ == "__main__":
    main()
