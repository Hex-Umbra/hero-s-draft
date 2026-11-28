"""La grille fine x1 : une figure generee, detouree par son masque, ramenee a sa taille de sprite.

    python creature_grille.py <figure.png> <masque.png> <sprite.aseprite> --hauteur H [--couleurs 24] [--pieds R] [--sans-ombre]

Un pixel d'art vaut un pixel d'ecran en 1080p (decision du proprietaire du 27/11/2026). La figure est
rognee sur son masque (comfy_masque.py, BiRefNet), puis reduite a H pixels de haut : chaque pixel du
sprite prend la moyenne des pixels de la creature qu'il couvre (le fond ne compte pas), et l'alpha est tranche a 128. La palette est
la palette propre de la creature (creature_layers.own_palette), 24 couleurs par defaut, chaque pixel prenant
la plus proche en Lab. Aucun nettoyage, aucune passe de nettete : la grille fine garde le detail.

Le sprite a deux calques : Ombre, une ellipse aplatie de la couleur la plus sombre sous les pieds, et
Creature. Le canevas tient la creature et son ombre, avec MARGE pixels sous la ligne de sol : le jeu lit
le sol a MARGE pixels du bas du canevas, le centre au milieu de sa largeur.

Les pieds sont la rangee la plus basse de la silhouette ; --pieds R les donne, en rangee du sprite, quand
une arme ou une queue descend plus bas qu'eux. Ecrit aussi .work/<nom>_grille.png, le sprite a plat, et
affiche sa taille, ses couleurs et ses traits d'un pixel de large.
"""
import argparse
import math
import os

from PIL import Image, ImageChops

from aseprite_io import work
from creature_layers import _lab, own_palette, write

MARGE = 12  # les pixels du canevas sous la ligne de sol : la place de l'ombre
BORD = 4  # les pixels laisses de chaque cote de la creature et au-dessus d'elle
SHADOW = "Ombre"
CREATURE = "Créature"


def snap(figure, mask, height, colours):
    """La figure sur la grille fine : (image RGB, alpha, palette)."""
    im = Image.open(figure).convert("RGB")
    m = Image.open(mask).convert("L").resize(im.size).point(lambda a: 255 if a > 128 else 0)
    box = m.getbbox()
    assert box, f"{mask} : le masque est vide"
    rgb, m = im.crop(box), m.crop(box)
    w = max(1, round(rgb.width * height / rgb.height))
    # La moyenne ne compte que les pixels de la creature : le fond ne deteint pas sur son bord.
    cover = m.resize((w, height), Image.BOX)
    sums = [ImageChops.multiply(ch, m).resize((w, height), Image.BOX) for ch in rgb.split()]
    small = Image.new("RGB", (w, height))
    px, cv, sp = small.load(), cover.load(), [s.load() for s in sums]
    for y in range(height):
        for x in range(w):
            k = cv[x, y]
            if k:
                px[x, y] = tuple(min(255, round(s[x, y] * 255 / k)) for s in sp)
    alpha = cover.point(lambda a: 255 if a >= 128 else 0)
    al = alpha.load()
    cells = [(x, y) for y in range(height) for x in range(w) if al[x, y]]
    palette = own_palette([px[c] for c in cells], final=colours)
    labs = [_lab(v) for v in palette]
    memo = {}
    for c in cells:
        v = px[c]
        if v not in memo:
            lv = _lab(v)
            memo[v] = palette[min(range(len(palette)), key=lambda i: math.dist(lv, labs[i]))]
        px[c] = memo[v]
    return small, alpha, palette


def shadow_cells(alpha, feet_row):
    """L'ombre posee par le code : une ellipse aplatie sous ce qui repose au sol, un peu plus large que l'appui."""
    al = alpha.load()
    feet = [x for y in range(max(0, feet_row - 4), feet_row + 1) for x in range(alpha.width) if al[x, y]]
    cx, cy = (min(feet) + max(feet)) / 2 + 0.5, feet_row + 0.5
    rx, ry = 0.674 * ((max(feet) - min(feet)) / 2 + 12), 0.674 * 6.4
    return cx, cy, rx, ry


def thin_pixels(alpha):
    """Les pixels opaques sans voisin opaque a gauche et a droite, ou en haut et en bas : un trait d'un pixel."""
    al = alpha.load()
    w, h = alpha.size

    def on(x, y):
        return 0 <= x < w and 0 <= y < h and al[x, y]
    return sum(1 for y in range(h) for x in range(w) if al[x, y] and
               ((not on(x - 1, y) and not on(x + 1, y)) or (not on(x, y - 1) and not on(x, y + 1))))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("figure")
    ap.add_argument("masque")
    ap.add_argument("sprite", help="le sprite a ecrire, en .aseprite")
    ap.add_argument("--hauteur", type=int, required=True, help="la hauteur de la creature, en pixels d'art (= pixels d'ecran en 1080p)")
    ap.add_argument("--couleurs", type=int, default=24, help="la palette propre, apres la fusion des plus proches (24 par defaut)")
    ap.add_argument("--pieds", type=int, help="la rangee des pieds dans la creature, si une arme ou une queue descend plus bas")
    ap.add_argument("--sans-ombre", action="store_true", help="un calque Ombre vide : pour une creature qui ne touche pas le sol")
    a = ap.parse_args()

    small, alpha, palette = snap(a.figure, a.masque, a.hauteur, a.couleurs)
    feet_row = a.hauteur - 1 if a.pieds is None else a.pieds
    cx, cy, rx, ry = shadow_cells(alpha, feet_row)
    left = min(0, math.floor(cx - rx) - 1)
    right = max(small.width, math.ceil(cx + rx) + 1)
    below = a.hauteur - 1 - feet_row
    if below >= MARGE:
        raise SystemExit(f"la creature descend de {below} pixels sous ses pieds : le canevas n'en garde que {MARGE - 1}")
    W = right - left + 2 * BORD
    H = BORD + feet_row + 1 + MARGE
    ox, oy = BORD - left, BORD  # le sol tombe a MARGE pixels du bas

    dark = min(palette, key=lambda v: _lab(v)[0])
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sp = shadow.load()
    if not a.sans_ombre:
        for gy in range(H):
            for gx in range(W):
                x, y = gx - ox, gy - oy
                if math.hypot((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry) < 1:
                    sp[gx, gy] = dark + (255,)
    body = small.convert("RGBA")
    body.putalpha(alpha)
    creature = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    creature.alpha_composite(body, (ox, oy))

    name = os.path.splitext(os.path.basename(a.sprite))[0]
    write(name + "_grille", [(SHADOW, shadow), (CREATURE, creature)], a.sprite, (SHADOW, CREATURE), palette)
    flat = Image.alpha_composite(shadow, creature)
    flat.save(work(f"{name}_grille.png"))
    print(f"{a.sprite} : {W} x {H}, la creature {small.width} x {a.hauteur}, {len(palette)} couleurs, "
          f"sol a {MARGE} pixels du bas ; {thin_pixels(alpha)} pixels en trait d'un pixel de large")


if __name__ == "__main__":
    main()
