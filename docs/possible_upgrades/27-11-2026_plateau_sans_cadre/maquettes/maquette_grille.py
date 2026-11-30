"""Le test de la grille : une image generee, detouree, mise sur une grille et une palette simples, a la place d'un ennemi.

    set GRILLE_ECHELLE=1|2 ; set GRILLE_COULEURS=24
    python maquette_grille.py <tools_dir> <decor.aseprite> <sortie.png> <paladin_detoure.png> <figure.png> <masque.png> [hauteur]

La figure est ramenee a la hauteur du sprite livre (262 pixels d'ecran pour le Gobelin) : 131 cases de 2 pixels a l'echelle 2
(la densite du Gobelin livre), 262 cases de 1 pixel a l'echelle 1 (la grille fine). Chaque case prend la moyenne de
ses pixels, la palette est celle de la chaine (own_palette : la mediane, puis les accents gardes), l alpha est tranche net. Pas de nettoyage des pixels isoles,
pas de calques : c'est la mise sur la grille la plus simple, pas la chaine.
"""
import math
import os

from PIL import Image

import maquette_test as mt
from creature_layers import _lab, own_palette  # importable : maquette_test a mis les outils dans le chemin

SCALE = int(os.environ.get("GRILLE_ECHELLE", "1"))
COLORS = int(os.environ.get("GRILLE_COULEURS", "24"))


def snapped(path, mask_path, height):
    im = Image.open(path).convert("RGBA")
    m = Image.open(mask_path).convert("L").resize(im.size).point(lambda a: 255 if a > 128 else 0)
    box = m.getbbox()
    rgb, m = im.convert("RGB").crop(box), m.crop(box)
    art_h = height // SCALE
    art_w = round(rgb.width * art_h / rgb.height)
    small = rgb.resize((art_w, art_h), Image.BOX)
    alpha = m.resize((art_w, art_h), Image.BOX).point(lambda a: 255 if a >= 128 else 0)
    px, al = small.load(), alpha.load()
    cells = [(x, y) for y in range(art_h) for x in range(art_w) if al[x, y]]
    palette = own_palette([px[c] for c in cells], final=COLORS)  # la palette de la chaine : mediane, accents gardes
    labs = [_lab(v) for v in palette]
    memo = {}
    for c in cells:
        v = px[c]
        if v not in memo:
            lv = _lab(v)
            memo[v] = palette[min(range(len(palette)), key=lambda i: math.dist(lv, labs[i]))]
        px[c] = memo[v]
    small = small.convert("RGBA")
    small.putalpha(alpha)
    big = small.resize((art_w * SCALE, art_h * SCALE), Image.NEAREST)
    canvas = Image.new("RGBA", (max(256, big.width), 384), (0, 0, 0, 0))
    canvas.alpha_composite(big, ((canvas.width - big.width) // 2, 366 - big.height))
    return canvas, canvas.getchannel("A")


mt.figure = snapped

if __name__ == "__main__":
    mt.main()
